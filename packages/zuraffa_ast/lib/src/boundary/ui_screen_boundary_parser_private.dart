part of 'ui_screen_boundary_parser.dart';

/// A binding-URI token outside string literals: a scheme, a colon, and a
/// non-empty target that stops at expression delimiters. The negative
/// lookbehind keeps an identifier prefix (`xui:/name`) or an object key
/// (`foo:`) from being read as a URI; the target stops at whitespace and at
/// the boolean/comparison delimiters so a compound expression splits into
/// one token per binding URI.
final RegExp _bindingToken = RegExp(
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
bool _hasExpressionSyntax(String value) {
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
String _stripStringLiterals(String value) {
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
bool _looksLikeUriTarget(String target) =>
    target.startsWith('/') || target.contains('#');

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

/// Library-private extension holding the tree/guard cluster of
/// [UiScreenBoundaryParser], moved out of the root so the root stays
/// under the 600-LOC ceiling. Same library, so private members and
/// the root's imports resolve here unchanged.
extension _UiScreenBoundaryParserInternal on UiScreenBoundaryParser {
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
              !children.any((c) => identical(c, entry.value)))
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
}
