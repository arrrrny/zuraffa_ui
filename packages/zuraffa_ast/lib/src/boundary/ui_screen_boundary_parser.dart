import 'dart:collection';

import 'package:zorphy_annotation/zorphy_annotation.dart';

import 'package:zuraffa_ast/src/ast/ui_node.dart';
import 'package:zuraffa_ast/src/ast/ui_node_traversal.dart';
import 'package:zuraffa_ast/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ast/src/binding/zfa_binding_uri.dart';
import 'package:zuraffa_ast/src/migration/ui_schema_version.dart';
import 'package:zuraffa_ast/src/utils/json_pointer.dart';
import 'package:zuraffa_ast/src/utils/template_span.dart';

part 'ui_screen_boundary_parser_private.dart';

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
