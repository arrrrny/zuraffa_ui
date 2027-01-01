import 'dart:collection';

import 'package:zorphy_annotation/zorphy_annotation.dart';

import 'package:zuraffa_ast/src/ast/ui_node.dart';
import 'package:zuraffa_ast/src/ast/ui_node_traversal.dart';
import 'package:zuraffa_ast/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ast/src/binding/zfa_binding_uri.dart';
import 'package:zuraffa_ast/src/migration/ui_schema_version.dart';
import 'package:zuraffa_ast/src/utils/json_pointer.dart';
import 'package:zuraffa_ast/src/utils/template_span.dart';

/// Validates untrusted `UiScreenDocument` wire JSON at the v8 trust boundary.
///
/// [parse] wraps [UiScreenDocument.fromWire] (which never throws and reports
/// every schema violation as a [FieldViolation]) with the structural
/// invariants the zorphy codec cannot know about:
///
/// * raw-payload guards (depth, node count, collection size, cycles) run
///   BEFORE the recursive decode, so hostile input yields a bounded
///   violation instead of a stack overflow or memory exhaustion;
/// * `schemaVersion` is checked before any node is constructed;
/// * every decoded node's `contractId` is non-empty and unique across the
///   whole document;
/// * binding URIs (`store:`, `store-query:`, `ui:`, `domain:`, `local:`)
///   carried by expression, bind and template fields parse cleanly through
///   [ZfaBindingUri], the single strict parser for the binding grammar.
///
/// Every failure is a [BoundaryErr] carrying [FieldViolation]s with
/// machine-readable JSON-pointer paths and `code`s; the parser never throws
/// on malformed input and never returns a partial document.
class UiScreenBoundaryParser {
  /// Creates a parser.
  ///
  /// The limits mirror the v7 `ShadNodeParser` defaults so both wire
  /// generations bound hostile input the same way.
  const UiScreenBoundaryParser({
    this.maxDepth = 32,
    this.maxNodes = 500,
    this.maxCollectionSize = 200,
    this.maxVisitedValues = 50000,
    this.currentSchemaVersion = UiScreenSchemaVersion.current,
    this.minimumSchemaVersion = UiScreenSchemaVersion.minimum,
    this.mode = ZorphyWireMode.tolerant,
  });

  /// Maximum decoded node depth, forwarded to the codec.
  ///
  /// The raw-JSON guard does not share this budget: raw JSON costs roughly
  /// two container levels per layout level (a node map and its children
  /// list), so it runs on the derived [maxRawDepth] instead.
  final int maxDepth;

  /// Maximum raw-JSON container depth (document root = 0) enforced by the
  /// pre-decode guard.
  ///
  /// Derived from [maxDepth] so one knob keeps the raw and node-level limits
  /// in step: a tree the codec accepts at [maxDepth] node levels is not
  /// rejected earlier for raw container nesting.
  int get maxRawDepth => maxDepth * 2 + 8;

  /// Maximum number of nodes (`nodeType` objects) in the raw payload.
  final int maxNodes;

  /// Maximum entries of any raw map, or items of any raw list.
  final int maxCollectionSize;

  /// Maximum total raw values (containers and leaves) the pre-decode guard
  /// visits before aborting the walk.
  ///
  /// [maxNodes] only counts maps carrying `nodeType`, so a hostile payload of
  /// nested non-`nodeType` containers could otherwise multiply up to
  /// `maxCollectionSize^maxRawDepth` visited values. This budget bounds the
  /// product the other limits cannot.
  final int maxVisitedValues;

  /// The newest `schemaVersion` this runtime understands.
  final int currentSchemaVersion;

  /// The oldest `schemaVersion` this runtime still reads.
  ///
  /// Documents stamped with an older version are read through the same
  /// additive node vocabulary; see [UiScreenSchemaVersion] for the policy.
  final int minimumSchemaVersion;

  /// The zorphy wire mode forwarded to the codec.
  final ZorphyWireMode mode;

  /// The binding schemes a binding URI may use.
  ///
  /// Mirrors [ZfaBindingUri.schemes]; kept as a parser-level alias so callers
  /// of the boundary surface do not need the binding package.
  static const Set<String> bindingSchemes = ZfaBindingUri.schemes;

  /// Parses and validates [raw] into a [UiScreenDocument].
  ///
  /// Returns [BoundaryOk] with the decoded document, or [BoundaryErr] with
  /// every violation found. It never throws and never returns a partial
  /// document.
  ZorphyBoundaryResult<UiScreenDocument> parse(Map<String, Object?> raw) {
    final guards = _guardRawPayload(raw);
    if (guards.isNotEmpty) {
      return BoundaryErr<UiScreenDocument>(
        targetType: 'UiScreenDocument',
        violations: guards,
      );
    }
    final decoded = UiScreenDocument.fromWire(
      raw,
      mode: mode,
      maxDepth: maxDepth,
    );
    return decoded.fold(
      (document) {
        final structural = _validateTree(document);
        if (structural.isEmpty) {
          return BoundaryOk<UiScreenDocument>(document);
        }
        return BoundaryErr<UiScreenDocument>(
          targetType: 'UiScreenDocument',
          violations: structural,
        );
      },
      (error) => BoundaryErr<UiScreenDocument>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  /// Validates an in-memory [document] against the structural invariants
  /// [parse] enforces after decoding: `schemaVersion` is one this runtime
  /// speaks, every `contractId` is non-empty and unique across the document,
  /// and every binding URI parses.
  ///
  /// It is the no-wire-round-trip path for a caller that already holds a
  /// typed document (a live patch applied over a stored one): the same
  /// guarantees [parse] gives, without re-encoding the whole tree to JSON and
  /// decoding it again. Returns every violation found; an empty list means
  /// the document is valid.
  List<FieldViolation> validate(UiScreenDocument document) {
    final violations = <FieldViolation>[];
    final schemaVersion = document.schemaVersion;
    if (schemaVersion < minimumSchemaVersion ||
        schemaVersion > currentSchemaVersion) {
      violations.add(
        FieldViolation(
          path: UiScreenDocument.schemaVersionPointer,
          expected: UiScreenSchemaVersion.rangeDescription(
            minimumSchemaVersion,
            currentSchemaVersion,
          ),
          actual: '$schemaVersion',
          code: 'unsupported_schema_version',
        ),
      );
    }
    violations.addAll(_validateTree(document));
    return violations;
  }

  /// Bounded guards over the raw payload, run before any recursive decode.
  ///
  /// The walk is iterative and identity-tracked: a container already on the
  /// current path is a cycle, a container deeper than [maxDepth] is not
  /// descended into, and the first breach of [maxNodes] or
  /// [maxVisitedValues] aborts the walk.
  List<FieldViolation> _guardRawPayload(Map<String, Object?> raw) {
    final violations = <FieldViolation>[];

    final schemaVersion = raw['schemaVersion'];
    if (schemaVersion != null && schemaVersion is! int) {
      // A non-int (a JSON double such as 999.0, or a string) would slip past
      // the range check below and let the recursive decode run first.
      violations.add(
        FieldViolation(
          path: UiScreenDocument.schemaVersionPointer,
          expected: 'integer schemaVersion',
          actual: '${schemaVersion.runtimeType}',
          code: 'invalid_schema_version',
        ),
      );
    } else if (schemaVersion is int &&
        (schemaVersion < minimumSchemaVersion ||
            schemaVersion > currentSchemaVersion)) {
      violations.add(
        FieldViolation(
          path: UiScreenDocument.schemaVersionPointer,
          expected: UiScreenSchemaVersion.rangeDescription(
            minimumSchemaVersion,
            currentSchemaVersion,
          ),
          actual: '$schemaVersion',
          code: 'unsupported_schema_version',
        ),
      );
    }

    final onPath = HashSet<Object>.identity();
    final stack = <_RawFrame>[_RawFrame(raw, '', 0)];
    var nodeCount = 0;
    var visited = 0;
    while (stack.isNotEmpty) {
      final frame = stack.removeLast();
      if (frame.leaving) {
        onPath.remove(frame.value);
        continue;
      }
      visited++;
      if (visited > maxVisitedValues) {
        violations.add(
          FieldViolation(
            path: frame.path.isEmpty ? '/' : frame.path,
            expected: 'visited values <= $maxVisitedValues',
            actual: 'visited values $visited',
            code: 'max_payload_size_exceeded',
          ),
        );
        return violations;
      }
      final value = frame.value;
      final path = frame.path.isEmpty ? '/' : frame.path;
      if (value is! Map && value is! List) {
        continue;
      }
      if (onPath.contains(value)) {
        violations.add(
          FieldViolation(
            path: path,
            expected: 'acyclic payload',
            actual: 'cyclic reference',
            code: 'cyclic_reference',
          ),
        );
        continue;
      }
      if (frame.depth > maxRawDepth) {
        violations.add(
          FieldViolation(
            path: path,
            expected: 'raw depth <= $maxRawDepth',
            actual: 'depth ${frame.depth}',
            code: 'max_depth_exceeded',
          ),
        );
        continue;
      }
      onPath.add(value!);
      stack.add(_RawFrame(value, frame.path, frame.depth, leaving: true));
      if (value is Map) {
        if (value.length > maxCollectionSize) {
          violations.add(
            FieldViolation(
              path: path,
              expected: '<= $maxCollectionSize entries',
              actual: '${value.length} entries',
              code: 'max_collection_size_exceeded',
            ),
          );
          continue;
        }
        if (value.containsKey('nodeType')) {
          nodeCount++;
          if (nodeCount > maxNodes) {
            violations.add(
              FieldViolation(
                path: path,
                expected: 'nodes <= $maxNodes',
                actual: 'nodes $nodeCount',
                code: 'max_nodes_exceeded',
              ),
            );
            return violations;
          }
        }
        for (final entry in value.entries) {
          stack.add(
            _RawFrame(
              entry.value,
              '${frame.path}/${escapePointerToken('${entry.key}')}',
              frame.depth + 1,
            ),
          );
        }
      } else {
        final list = value as List;
        if (list.length > maxCollectionSize) {
          violations.add(
            FieldViolation(
              path: path,
              expected: '<= $maxCollectionSize items',
              actual: '${list.length} items',
              code: 'max_collection_size_exceeded',
            ),
          );
          continue;
        }
        for (var i = list.length - 1; i >= 0; i--) {
          stack.add(_RawFrame(list[i], '$path[$i]', frame.depth + 1));
        }
      }
    }
    return violations;
  }

  /// Structural invariants over the decoded node tree.
  List<FieldViolation> _validateTree(UiScreenDocument document) {
    final violations = <FieldViolation>[];
    final firstPathByContract = <String, String>{};
    final stack = <_NodeFrame>[_NodeFrame(document.root, '/root')];
    while (stack.isNotEmpty) {
      final frame = stack.removeLast();
      final node = frame.node;
      final path = frame.path;

      final contractId = node.contractId;
      if (contractId.trim().isEmpty) {
        violations.add(
          FieldViolation(
            path: '$path/contractId',
            expected: 'non-empty contractId',
            actual: 'empty string',
            code: 'empty_contract_id',
          ),
        );
      } else if (contractId != contractId.trim()) {
        // Keying on the raw id would make ' a' and 'a' distinct contracts;
        // reject the padding instead of silently accepting it.
        violations.add(
          FieldViolation(
            path: '$path/contractId',
            expected: 'contractId without surrounding whitespace',
            actual: 'padded contractId',
            code: 'invalid_contract_id',
          ),
        );
      } else {
        final first = firstPathByContract[contractId];
        if (first != null) {
          violations.add(
            FieldViolation(
              path: '$path/contractId',
              expected: 'unique contractId',
              actual: 'duplicate "$contractId" (first at $first)',
              code: 'duplicate_contract_id',
            ),
          );
        } else {
          firstPathByContract[contractId] = path;
        }
      }

      _checkBinding(node.visibleWhen, '$path/visibleWhen', violations);
      if (node is DisplayUiNode) {
        // A display leaf carries reactive bindings in dedicated fields, not
        // only in the expression strings. Each variant owns exactly the
        // binding fields its renderer reads.
        _checkBinding(node.bind, '$path/bind', violations);
        if (node is ZfaTextNode) {
          _checkTemplate(node.template, '$path/template', violations);
        }
        if (node is ZfaPriceTagNode) {
          _checkBinding(node.compareAtBind, '$path/compareAtBind', violations);
        }
      }
      if (node is LayoutUiNode) {
        _pushChildren(node, path, stack);
      } else if (node is CollectionUiNode) {
        _checkBinding(node.bind, '$path/bind', violations);
        _pushChildren(node, path, stack);
      } else if (node is AsyncBoundaryUiNode) {
        _checkBinding(node.bind, '$path/bind', violations);
        _pushChildren(node, path, stack);
      } else if (node is InteractiveUiNode) {
        _checkBinding(node.enabledWhen, '$path/enabledWhen', violations);
        _checkBinding(node.bind, '$path/bind', violations);
      }
    }
    return violations;
  }

  /// Pushes [node]'s children onto [stack] in the order the boundary walker
  /// must visit them: children document-order first, then a scaffold's
  /// deduplicated slots, a collection's row template after its items, and an
  /// async boundary's loading/error/content templates. Paths keep the original
  /// scheme (`/children[$i]`, `/items[$i]`, `/itemTemplate`, and the named
  /// slot/template paths) so violations stay machine-readable. The child list
  /// comes from the canonical `uiNodeChildren`, so deduplication and order
  /// cannot drift from the other walkers.
  void _pushChildren(UiNode node, String path, List<_NodeFrame> stack) {
    if (node is ZfaResponsiveScaffoldNode) {
      final children = node.children;
      final slotNames = <String, UiNode?>{
        'appBar': node.appBar,
        'body': node.body,
        'bottomBar': node.bottomBar,
        'drawer': node.drawer,
        'rail': node.rail,
      };
      // Slots are boundary-tree entries in their own right: a slot that
      // merely equals a child still carries its own contract id and must be
      // validated like any other node, so dedupe by identity only — `==`
      // would drop a slot that repeats a child's contract id and hide the
      // duplicate (issue #621). Children and slots are pushed reversed so
      // both visit in order, children first.
      final slotEntries = <MapEntry<String, UiNode>>[
        for (final entry in slotNames.entries)
          if (entry.value != null &&
              !children.any((c) => identical(c, entry.value!)))
            MapEntry<String, UiNode>(entry.key, entry.value!),
      ];
      for (var i = children.length - 1; i >= 0; i--) {
        stack.add(_NodeFrame(children[i], '$path/children[$i]'));
      }
      for (var i = slotEntries.length - 1; i >= 0; i--) {
        final entry = slotEntries[i];
        stack.add(_NodeFrame(entry.value, '$path/${entry.key}'));
      }
    } else if (node is LayoutUiNode) {
      final ordered = uiNodeChildren(node).toList();
      for (var i = ordered.length - 1; i >= 0; i--) {
        stack.add(_NodeFrame(ordered[i], '$path/children[$i]'));
      }
    } else if (node is CollectionUiNode) {
      final ordered = uiNodeChildren(node).toList();
      final items = node.items;
      for (var i = items.length - 1; i >= 0; i--) {
        stack.add(_NodeFrame(items[i], '$path/items[$i]'));
      }
      // The row template is part of the rendered tree: its bindings (the
      // inline `local:` row fields included) are validated like any other
      // node's, and its contract id joins the uniqueness check.
      if (ordered.length > items.length) {
        stack.add(_NodeFrame(ordered.last, '$path/itemTemplate'));
      }
    } else if (node is AsyncBoundaryUiNode) {
      final ordered = uiNodeChildren(node).toList();
      final names = <String, UiNode?>{
        'loadingNode': node.loadingNode,
        'errorNode': node.errorNode,
        'contentNode': node.contentNode,
      };
      // Push reversed so loading/error/content visit in document order;
      // every template is part of the rendered tree, so its nodes get the
      // same unique-contractId and binding checks as direct children.
      for (final child in ordered.reversed) {
        final name = names.entries
            .firstWhere(
              (e) => e.value != null && e.value == child,
              orElse: () => throw StateError(
                'unmapped async template: ${child.contractId}',
              ),
            )
            .key;
        stack.add(_NodeFrame(child, '$path/$name'));
      }
    }
    // DisplayUiNode / InteractiveUiNode / SlotUiNode are leaves: their child
    // list is empty, so there is nothing to push.
  }

  /// `scheme:` prefix of a binding URI; a plain expression has none.
  static final RegExp _schemePrefix = RegExp(r'^([A-Za-z][A-Za-z0-9+.\-]*):');

  /// Validates [expression] as a binding URI when it carries a URI scheme.
  ///
  /// A value with no scheme prefix (`user.signedIn`, `a ? b : c`) is a plain
  /// expression and is left to the expression engine. A value with a scheme
  /// prefix is parsed by [ZfaBindingUri], the same strict parser the runtime
  /// uses: an unknown scheme or a malformed URI is a violation naming the
  /// field (the path) and the scheme, never silently accepted.
  void _checkBinding(
    String? expression,
    String path,
    List<FieldViolation> violations,
  ) {
    if (expression == null) {
      return;
    }
    _checkBindingValue(expression, path, violations);
  }

  void _checkBindingValue(
    String value,
    String path,
    List<FieldViolation> violations, {
    bool isTemplateSpan = false,
  }) {
    final trimmed = value.trim();
    if (!_hasExpressionSyntax(trimmed)) {
      // A single binding token (or a bare template span like `store:`):
      // validate the whole string, exactly as the direct fast path did.
      final match = _schemePrefix.firstMatch(trimmed);
      if (match == null) {
        return;
      }
      _reportInvalidBinding(trimmed, match.group(1)!, path, violations);
      return;
    }
    // A compound expression: every binding URI token outside string literals
    // must validate. Quoted strings are stripped first so a URL or colon
    // inside one is never read as a binding.
    final scanned = _stripStringLiterals(trimmed);
    for (final match in _bindingToken.allMatches(scanned)) {
      final scheme = match.group(1)!;
      final target = match.group(2)!;
      if (!bindingSchemes.contains(scheme)) {
        // Inside a template span the expression engine owns plain keys, so a
        // non-scheme token is not a binding. Outside, only a URI-shaped target
        // (a leading path or a fragment) is a binding, not a plain object key.
        if (isTemplateSpan || !_looksLikeUriTarget(target)) continue;
      }
      _reportInvalidBinding('$scheme:$target', scheme, path, violations);
    }
  }

  /// Reports [candidate] when it is not a valid binding URI, using the scheme
  /// from its prefix: a known scheme that fails to parse is
  /// `invalid_binding_uri`, an unknown scheme is `unknown_binding_scheme`. A
  /// well-formed candidate is silent.
  void _reportInvalidBinding(
    String candidate,
    String scheme,
    String path,
    List<FieldViolation> violations,
  ) {
    final uri = ZfaBindingUri.parse(candidate);
    if (uri is! ZfaInvalidBindingUri) {
      return;
    }
    final known = bindingSchemes.contains(scheme);
    violations.add(
      FieldViolation(
        path: path,
        expected: known
            ? 'well-formed $scheme binding URI'
            : 'binding URI scheme (${bindingSchemes.join(', ')})',
        actual: known
            ? 'malformed $scheme binding URI: ${uri.reason}'
            : 'unknown binding scheme "$scheme"',
        code: known ? 'invalid_binding_uri' : 'unknown_binding_scheme',
      ),
    );
  }

  /// A binding-URI token outside string literals: a scheme, a colon, and a
  /// non-empty target that stops at expression delimiters. The negative
  /// lookbehind keeps an identifier prefix (`xui:/name`) or an object key
  /// (`foo:`) from being read as a URI; the target stops at whitespace and at
  /// the boolean/comparison delimiters so a compound expression splits into
  /// one token per binding URI.
  static final RegExp _bindingToken = RegExp(
    r'(?<![A-Za-z0-9_.\-/])([A-Za-z][A-Za-z0-9+.\-]*):([^\s()&|!=<>,?;]+)',
  );

  /// True when [value] is a compound expression rather than a single binding
  /// token: whitespace, a quoted string, or a boolean operator. A bare token
  /// (`store:Entity/key/field`) is fast-pathed whole.
  ///
  /// A bare ternary `?` is deliberately not a trigger: it is ambiguous with a
  /// `store-query:` query string (`Product?where=x`) and would otherwise
  /// truncate that standalone URI. `&&`/`||` cannot appear inside a binding
  /// URI (the target stops at them), so they are safe triggers.
  static bool _hasExpressionSyntax(String value) {
    if (value.isEmpty) return false;
    if (value.contains(' ') ||
        value.contains('\t') ||
        value.contains('\n') ||
        value.contains('\r')) {
      return true;
    }
    if (value.contains("'") || value.contains('"')) return true;
    return value.contains('&&') || value.contains('||');
  }

  /// Removes single- and double-quoted string literals (respecting `\` escapes)
  /// so their contents are never scanned as binding URIs. Each literal is
  /// replaced by a space so adjacent tokens are not joined across it.
  static String _stripStringLiterals(String value) {
    final buffer = StringBuffer();
    var index = 0;
    while (index < value.length) {
      final ch = value[index];
      if (ch == '"' || ch == "'") {
        buffer.write(' ');
        index++;
        while (index < value.length) {
          if (value[index] == r'\') {
            index += 2; // skip the escaped character (incl. \" or \')
            continue;
          }
          if (value[index] == ch) {
            index++;
            break;
          }
          index++;
        }
        continue;
      }
      buffer.write(ch);
      index++;
    }
    return buffer.toString();
  }

  /// True when an unknown-scheme target is URI-shaped (a leading path or a
  /// fragment) rather than a plain object-literal key.
  static bool _looksLikeUriTarget(String target) =>
      target.startsWith('/') || target.contains('#');

  /// Validates every `${…}` span of [template] as a binding or expression.
  ///
  /// An unterminated or empty span is rejected, and a span carrying a binding
  /// scheme is validated exactly like a dedicated binding field.
  void _checkTemplate(
    String? template,
    String path,
    List<FieldViolation> violations,
  ) {
    if (template == null) {
      return;
    }
    var cursor = 0;
    while (true) {
      final start = template.indexOf(r'${', cursor);
      if (start < 0) {
        return;
      }
      // The renderer's own grammar: a span ends at the first `}` and needs
      // one content character. Never count braces here, or the boundary and
      // the renderer disagree on `${'{'}` and `${foo({a: 1})}`.
      final match = templatePlaceholder.matchAsPrefix(template, start);
      if (match != null) {
        final span = match.group(1)!.trim();
        if (span.isEmpty) {
          violations.add(
            FieldViolation(
              path: path,
              expected: 'non-empty template span',
              actual: 'empty template span',
              code: 'invalid_template_span',
            ),
          );
        } else {
          _checkBindingValue(span, path, violations, isTemplateSpan: true);
        }
        cursor = match.end;
        continue;
      }
      final close = template.indexOf('}', start + 2);
      if (close < 0) {
        violations.add(
          FieldViolation(
            path: path,
            expected: r'closed ${…} template span',
            actual: 'unterminated template span',
            code: 'invalid_template_span',
          ),
        );
        return;
      }
      // `${}`: the renderer's grammar needs one content character.
      violations.add(
        FieldViolation(
          path: path,
          expected: 'non-empty template span',
          actual: 'empty template span',
          code: 'invalid_template_span',
        ),
      );
      cursor = close + 1;
    }
  }
}

class _RawFrame {
  const _RawFrame(this.value, this.path, this.depth, {this.leaving = false});

  final Object? value;
  final String path;
  final int depth;
  final bool leaving;
}

class _NodeFrame {
  const _NodeFrame(this.node, this.path);

  final UiNode node;
  final String path;
}
