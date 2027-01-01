// ZUI-002: the UiScreenDocument trust boundary.
//
// Every assertion runs on the public boundary surface: `parse` never throws,
// every failure is a `FieldViolation` with a machine-readable JSON pointer and
// `code`, and the error card never renders raw payload values.
//
// #535: every bare `expect(result.isOk, ...)` is replaced by a typed helper
// that asserts the exact diagnostic `code` + JSON-pointer `path` (failure) or
// the decoded root's exact `nodeType`/`contractId`/child count (success), so a
// wrong diagnostic code or pointer can no longer pass.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/boundary/ui_boundary_error_card.dart';
import 'package:zuraffa_ui/src/boundary/ui_screen_boundary_parser.dart';
import 'package:zuraffa_ui/src/theme/data.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';

const _parser = UiScreenBoundaryParser();

UiNode _display(String contractId) =>
    ZfaTextNode.fromTrusted(contractId: contractId, text: contractId);

Map<String, Object?> _raw({
  UiNode? root,
  int schemaVersion = 1,
  Map<String, Object?>? initialLocalParams,
}) => <String, Object?>{
  'screenId': 'home',
  'title': 'Home',
  'schemaVersion': schemaVersion,
  'root': (root ?? _display('display.text')).toWire(),
  'initialLocalParams': initialLocalParams ?? <String, Object?>{},
};

List<FieldViolation> _violations(
  ZorphyBoundaryResult<UiScreenDocument> result,
) => switch (result) {
  BoundaryOk<UiScreenDocument>() => const <FieldViolation>[],
  final BoundaryErr<UiScreenDocument> error => error.violations,
};

/// The one violation of a failing boundary result, asserting its exact
/// machine-readable `code` (nullable for a plain shape mismatch) and exact
/// JSON-pointer `path`. No `contains`, so a wrong code or pointer fails.
/// Replaces a bare `expect(result.isOk, isFalse)`.
FieldViolation _expectSingleViolation(
  ZorphyBoundaryResult<UiScreenDocument> result, {
  required String? code,
  required String path,
}) {
  final violations = _violations(result);
  expect(violations, hasLength(1), reason: 'expected exactly one violation');
  expect(violations.single.code, code, reason: 'violation code');
  expect(violations.single.path, path, reason: 'violation path');
  return violations.single;
}

/// The decoded root's exact wire `nodeType`, `contractId`, and child count —
/// replaces a bare `expect(result.isOk, isTrue)`.
void _expectRoot(
  ZorphyBoundaryResult<UiScreenDocument> result, {
  required String nodeType,
  required String contractId,
  required int childCount,
  String? reason,
}) {
  final root = switch (result) {
    BoundaryOk<UiScreenDocument>(:final value) => value.root,
    final BoundaryErr<UiScreenDocument> error => fail(
      'expected a decode, got: '
      '${error.violations.map((v) => '${v.code} ${v.path}').join(', ')}'
      '${reason == null ? '' : ' ($reason)'}',
    ),
  };
  final wire = root.toWire();
  expect(wire['nodeType'], nodeType, reason: 'root nodeType');
  expect(root.contractId, contractId, reason: 'root contractId');
  final children = wire['children'];
  expect(
    children is List ? children.length : 0,
    childCount,
    reason: 'root child count',
  );
}

void main() {
  group('UiScreenBoundaryParser.parse', () {
    test('a valid document decodes to a UiScreenDocument', () {
      final result = _parser.parse(
        _raw(
          root: ZfaColumnNode.fromTrusted(
            contractId: 'layout.page',
            children: [_display('display.title')],
          ),
        ),
      );

      _expectRoot(
        result,
        nodeType: 'zfa_column_node',
        contractId: 'layout.page',
        childCount: 1,
      );
      expect(result.valueOrNull, isA<UiScreenDocument>());
      expect(result.valueOrNull!.screenId, 'home');
      expect(result.valueOrNull!.root, isA<LayoutUiNode>());
      expect(result.valueOrNull!.toWire()['root'], isNotNull);
    });

    test(
      'malformed JSON types are reported as FieldViolations, never thrown',
      () {
        final result = _parser.parse(<String, Object?>{
          'screenId': 'home',
          'title': 'Home',
          'schemaVersion': 1,
          'root': 42,
          'initialLocalParams': <String, Object?>{},
        });

        // A plain shape mismatch carries a null code and the offending path.
        _expectSingleViolation(result, code: null, path: '/root');
      },
    );

    test('an unknown nodeType is a field violation at /root/nodeType', () {
      final result = _parser.parse(<String, Object?>{
        'screenId': 'home',
        'title': 'Home',
        'schemaVersion': 1,
        'root': <String, Object?>{'nodeType': 'mystery_node'},
        'initialLocalParams': <String, Object?>{},
      });

      _expectSingleViolation(result, code: null, path: '/root/nodeType');
    });

    test('duplicate contractIds are rejected with the exact path', () {
      final result = _parser.parse(
        _raw(
          root: ZfaColumnNode.fromTrusted(
            contractId: 'layout.page',
            children: [_display('display.same'), _display('display.same')],
          ),
        ),
      );

      final duplicate = _expectSingleViolation(
        result,
        code: 'duplicate_contract_id',
        path: '/root/children/1/contractId',
      );
      expect(duplicate.expected, 'unique contractId');
      expect(duplicate.actual, contains('duplicate'));
    });

    test('duplicate contractIds are detected across collection items', () {
      final result = _parser.parse(
        _raw(
          root: CollectionUiNode.fromTrusted(
            contractId: 'collection.list',
            items: [_display('display.same'), _display('display.same')],
          ),
        ),
      );

      _expectSingleViolation(
        result,
        code: 'duplicate_contract_id',
        path: '/root/items/1/contractId',
      );
    });

    test('a cyclic reference inside a list element uses an RFC 6901 path', () {
      // The raw guard reports the cycle with the list index as an RFC 6901
      // token (/0), not bracket notation ([0]).
      final cyclic = <String, Object?>{'self': null};
      cyclic['self'] = cyclic; // deliberate cycle for the guard
      final result = _parser.parse(<String, Object?>{
        'screenId': 'home',
        'title': 'Home',
        'schemaVersion': 1,
        'root': <String, Object?>{
          'nodeType': 'layout',
          'contractId': 'layout.page',
          'children': <Object?>[cyclic],
        },
        'initialLocalParams': <String, Object?>{},
      });

      final paths = _violations(result).map((v) => v.path).toList();
      expect(
        paths,
        anyElement(contains('/root/children/0/self')),
        reason:
            'list index in a violation path must be RFC 6901 (/0), '
            'not bracket notation ([0])',
      );
      expect(paths, isNot(anyElement(contains('/root/children[0]/self'))));
    });

    test('an empty contractId is rejected', () {
      final result = _parser.parse(_raw(root: _display('')));

      _expectSingleViolation(
        result,
        code: 'empty_contract_id',
        path: '/root/contractId',
      );
    });

    test('a malformed binding URI is rejected on visibleWhen', () {
      final result = _parser.parse(
        _raw(
          root: const ZfaTextNode.fromTrusted(
            contractId: 'display.text',
            visibleWhen: 'store:',
          ),
        ),
      );

      _expectSingleViolation(
        result,
        code: 'invalid_binding_uri',
        path: '/root/visibleWhen',
      );
    });

    test('a malformed binding URI is rejected on enabledWhen', () {
      final result = _parser.parse(
        _raw(
          root: InteractiveUiNode.fromTrusted(
            contractId: 'interactive.button',
            enabled: true,
            enabledWhen: 'store:',
          ),
        ),
      );

      _expectSingleViolation(
        result,
        code: 'invalid_binding_uri',
        path: '/root/enabledWhen',
      );
    });

    test('well-formed binding URIs and plain expressions pass', () {
      for (final expression in <String>[
        'store:User/user-1/name',
        'store-query:Product?where=%7B%22sku%22%3A%22a%22%7D',
        'ui:cart.total',
        'domain:order.id',
        'user.signedIn',
      ]) {
        final result = _parser.parse(
          _raw(
            root: ZfaTextNode.fromTrusted(
              contractId: 'display.text',
              visibleWhen: expression,
            ),
          ),
        );

        _expectRoot(
          result,
          nodeType: 'zfa_text_node',
          contractId: 'display.text',
          childCount: 0,
          reason: expression,
        );
      }
    });

    test(
      'an unknown binding scheme is rejected naming the field and scheme',
      () {
        final result = _parser.parse(
          _raw(
            root: const ZfaTextNode.fromTrusted(
              contractId: 'display.bound',
              visibleWhen: 'javascript:alert(1)',
            ),
          ),
        );

        final unknown = _expectSingleViolation(
          result,
          code: 'unknown_binding_scheme',
          path: '/root/visibleWhen',
        );
        expect(unknown.actual, contains('javascript'));
      },
    );

    test('a malformed bind is rejected', () {
      final result = _parser.parse(
        _raw(
          root: const ZfaTextNode.fromTrusted(
            contractId: 'display.bound',
            bind: 'http://example.com/value',
          ),
        ),
      );

      _expectSingleViolation(
        result,
        code: 'unknown_binding_scheme',
        path: '/root/bind',
      );
    });

    test('a malformed compareAtBind is rejected', () {
      final result = _parser.parse(
        _raw(
          root: const ZfaPriceTagNode.fromTrusted(
            contractId: 'display.price',
            compareAtBind: 'store:',
          ),
        ),
      );

      _expectSingleViolation(
        result,
        code: 'invalid_binding_uri',
        path: '/root/compareAtBind',
      );
    });

    test('a malformed interactive bind is rejected', () {
      final result = _parser.parse(
        _raw(
          root: InteractiveUiNode.fromTrusted(
            contractId: 'interactive.input',
            enabled: true,
            bind: 'ui:bad~2escape',
          ),
        ),
      );

      _expectSingleViolation(
        result,
        code: 'invalid_binding_uri',
        path: '/root/bind',
      );
    });

    test('a malformed template span is rejected', () {
      final result = _parser.parse(
        _raw(
          root: const ZfaTextNode.fromTrusted(
            contractId: 'display.template',
            template: r'Price: ${store:}',
          ),
        ),
      );

      _expectSingleViolation(
        result,
        code: 'invalid_binding_uri',
        path: '/root/template',
      );
    });

    test('an unterminated template span is rejected', () {
      final result = _parser.parse(
        _raw(
          root: const ZfaTextNode.fromTrusted(
            contractId: 'display.template',
            template: r'Price: ${store:Product/sku-1/price',
          ),
        ),
      );

      _expectSingleViolation(
        result,
        code: 'invalid_template_span',
        path: '/root/template',
      );
    });

    test('a well-formed template span passes', () {
      final result = _parser.parse(
        _raw(
          root: const ZfaTextNode.fromTrusted(
            contractId: 'display.template',
            template: r'Price: ${store:Product/sku-1/price}',
          ),
        ),
      );

      _expectRoot(
        result,
        nodeType: 'zfa_text_node',
        contractId: 'display.template',
        childCount: 0,
      );
    });

    test('a brace inside a template span is not counted', () {
      // The renderer ends a span at the first `}` (template_span.dart), so
      // `${'{'}` is the closed span `'{'` there. A hand-counted brace scan
      // reads the `{` as nesting and reports the span unterminated.
      final result = _parser.parse(
        _raw(
          root: const ZfaTextNode.fromTrusted(
            contractId: 'display.template',
            template: r"Price: ${'{'}",
          ),
        ),
      );

      _expectRoot(
        result,
        nodeType: 'zfa_text_node',
        contractId: 'display.template',
        childCount: 0,
      );
    });

    test('an expression span with a colon is not an unknown scheme', () {
      // A template span is an expression first: `a:` is not a binding
      // scheme, so it is left to the expression engine.
      final result = _parser.parse(
        _raw(
          root: const ZfaTextNode.fromTrusted(
            contractId: 'display.template',
            template: r'${a: 1}',
          ),
        ),
      );

      _expectRoot(
        result,
        nodeType: 'zfa_text_node',
        contractId: 'display.template',
        childCount: 0,
      );
    });

    test('a depth bomb yields one bounded violation, not a stack overflow', () {
      var node = _display('display.leaf');
      for (var i = 0; i < 40; i++) {
        node = ZfaColumnNode.fromTrusted(
          contractId: 'layout.$i',
          children: <UiNode>[node],
        );
      }

      final result = _parser.parse(_raw(root: node));

      // Exact pointer the default parser reports for the depth-limit node:
      // /root plus 36 /children/0 segments. Pinned exactly — a depth-boundary
      // change must fail this.
      final depthPath = '/root${List.filled(36, '/children/0').join()}';
      _expectSingleViolation(
        result,
        code: 'max_depth_exceeded',
        path: depthPath,
      );
    });

    test('a node-count bomb yields one bounded violation', () {
      const parser = UiScreenBoundaryParser(maxCollectionSize: 1000);
      final result = parser.parse(
        _raw(
          root: ZfaColumnNode.fromTrusted(
            contractId: 'layout.page',
            children: <UiNode>[
              for (var i = 0; i < 600; i++) _display('display.$i'),
            ],
          ),
        ),
      );

      _expectSingleViolation(
        result,
        code: 'max_nodes_exceeded',
        path: '/root/children/499',
      );
    });

    test('an oversized collection yields one bounded violation', () {
      final result = _parser.parse(
        _raw(
          root: CollectionUiNode.fromTrusted(
            contractId: 'collection.list',
            items: <UiNode>[
              for (var i = 0; i <= 200; i++) _display('display.$i'),
            ],
          ),
        ),
      );

      _expectSingleViolation(
        result,
        code: 'max_collection_size_exceeded',
        path: '/root/items',
      );
    });

    test('a future schemaVersion is rejected before node construction', () {
      final result = _parser.parse(<String, Object?>{
        'screenId': 'home',
        'title': 'Home',
        'schemaVersion': 999,
        'root': 'not-a-node',
        'initialLocalParams': <String, Object?>{},
      });

      _expectSingleViolation(
        result,
        code: 'unsupported_schema_version',
        path: '/schemaVersion',
      );
      expect(
        _violations(result).map((v) => v.path),
        isNot(contains('/root')),
        reason: 'node construction must not start for an unsupported version',
      );
    });

    test('a cyclic raw payload is rejected instead of looping forever', () {
      final cyclic = <String, Object?>{
        'screenId': 'home',
        'title': 'Home',
        'schemaVersion': 1,
        'initialLocalParams': <String, Object?>{},
      };
      cyclic['root'] = cyclic;

      final result = _parser.parse(cyclic);

      _expectSingleViolation(
        result,
        code: 'cyclic_reference',
        path: '/root',
      );
    });
  });

  group('UiBoundaryErrorCard', () {
    Future<void> pump(WidgetTester tester, Widget card) {
      return tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(),
            child: card,
          ),
        ),
      );
    }

    testWidgets('renders the path, expectation and code of every violation', (
      tester,
    ) async {
      await pump(
        tester,
        const UiBoundaryErrorCard(
          violations: <FieldViolation>[
            FieldViolation(
              path: '/root/children[1]/contractId',
              expected: 'unique contractId',
              actual: 'duplicate "display.text"',
              code: 'duplicate_contract_id',
            ),
          ],
        ),
      );

      expect(find.text('/root/children[1]/contractId'), findsOneWidget);
      expect(find.textContaining('unique contractId'), findsOneWidget);
      expect(find.textContaining('duplicate_contract_id'), findsOneWidget);
    });

    testWidgets('never renders a raw secret from the actual value', (
      tester,
    ) async {
      const secret = 'ghp_abcdefghijklmnopqrstuvwxyz012345';
      await pump(
        tester,
        const UiBoundaryErrorCard(
          violations: <FieldViolation>[
            FieldViolation(
              path: '/root/style/foreground',
              expected: 'theme token',
              actual: 'String ("$secret")',
            ),
          ],
        ),
      );

      expect(find.textContaining(secret), findsNothing);
      expect(find.textContaining('***'), findsOneWidget);
    });

    testWidgets('empty violations render a non-crashing card', (tester) async {
      await pump(
        tester,
        const UiBoundaryErrorCard(violations: <FieldViolation>[]),
      );

      expect(find.byType(UiBoundaryErrorCard), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('details are hidden when showDetails is false', (tester) async {
      await pump(
        tester,
        const UiBoundaryErrorCard(
          showDetails: false,
          violations: <FieldViolation>[
            FieldViolation(
              path: '/root/contractId',
              expected: 'non-empty contractId',
              actual: 'empty string',
            ),
          ],
        ),
      );

      expect(find.text('/root/contractId'), findsNothing);
      expect(find.textContaining('hidden'), findsOneWidget);
    });

    testWidgets('resolves its colors from the theme in dark mode', (
      tester,
    ) async {
      final data = ShadThemeData(brightness: Brightness.dark);
      final scheme = data.colorScheme;
      await tester.pumpWidget(
        ShadTheme(
          data: data,
          child: const Directionality(
            textDirection: TextDirection.ltr,
            child: MediaQuery(
              data: MediaQueryData(),
              child: UiBoundaryErrorCard(
                violations: <FieldViolation>[
                  FieldViolation(
                    path: '/root/bind',
                    expected: 'binding URI',
                    actual: 'unknown scheme',
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      final decorated = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(UiBoundaryErrorCard),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      final decoration = decorated.decoration as BoxDecoration;
      expect(decoration.color, isNot(const Color(0xFFFFF1F0)));
      expect(
        decoration.color,
        Color.alphaBlend(
          scheme.destructive.withValues(alpha: 0.08),
          scheme.background,
        ),
      );
      expect((decoration.border! as Border).left.color, scheme.destructive);
      final title = tester.widget<Text>(
        find.textContaining('UI boundary error'),
      );
      expect(title.style?.color, scheme.destructive);
    });

    testWidgets('caps the rendered violations and reports the remainder', (
      tester,
    ) async {
      await pump(
        tester,
        UiBoundaryErrorCard(
          maxViolations: 2,
          violations: <FieldViolation>[
            for (var i = 0; i < 5; i++)
              FieldViolation(
                path: '/root/children[$i]',
                expected: 'node',
                actual: 'bad',
              ),
          ],
        ),
      );

      expect(find.text('/root/children[0]'), findsOneWidget);
      expect(find.text('/root/children[2]'), findsNothing);
      expect(find.textContaining('3 more'), findsOneWidget);
    });
  });

  group('redactBoundaryActual', () {
    test('masks token-looking runs and bearer credentials', () {
      const secret = 'abcdefghijklmnopqrstuvwxyz012345';
      expect(redactBoundaryActual('token $secret'), isNot(contains(secret)));
      expect(
        redactBoundaryActual('Bearer $secret'),
        isNot(contains(secret)),
      );
    });

    test('truncates long values', () {
      final redacted = redactBoundaryActual('x' * 500);
      expect(redacted.length, lessThanOrEqualTo(161));
    });
  });
}
