// #196: the v8 trust boundary runs pure-Dart, without the Flutter SDK.
//
// Ported from zuraffa_ui's test/boundary/ui_screen_boundary_parser_test.dart
// and test/schema/ui_screen_schema_validation_test.dart: every assertion runs
// on the public boundary surface with `package:test` only.
//
// #535: every bare `expect(result.isOk, ...)` is replaced by a typed helper
// that asserts the exact diagnostic `code` + JSON-pointer `path` (failure) or
// the decoded root's exact `nodeType`/`contractId`/child count (success), so a
// wrong diagnostic code or pointer can no longer pass.
import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_ast/zuraffa_ast.dart';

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
  String? reason,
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

UiScreenDocument _document({
  int schemaVersion = UiScreenSchemaVersion.current,
}) {
  return UiScreenDocument.fromTrusted(
    screenId: 'home',
    title: 'Home',
    schemaVersion: schemaVersion,
    root: const ZfaTextNode.fromTrusted(
      contractId: 'display.title',
      text: 'Hello',
    ),
    initialLocalParams: const <String, Object?>{},
  );
}

Map<String, Object?> _wire({Object? schemaVersion}) => <String, Object?>{
  'screenId': 'home',
  'title': 'Home',
  'schemaVersion': schemaVersion,
  'root': <String, Object?>{
    'nodeType': 'zfa_text_node',
    'contractId': 'display.title',
    'text': 'Hello',
  },
  'initialLocalParams': <String, Object?>{},
};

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
        path: '/root/children[1]/contractId',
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
        path: '/root/items[1]/contractId',
      );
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

    test('malformed percent escapes in a store-query binding are rejected', () {
      for (final expression in <String>[
        'store-query:Product?%ZZ=1',
        'store-query:Product?where=%ZZ',
        'store-query:Product?sort=%ZZ',
      ]) {
        final result = _parser.parse(
          _raw(
            root: ZfaTextNode.fromTrusted(
              contractId: 'display.text',
              visibleWhen: expression,
            ),
          ),
        );

        _expectSingleViolation(
          result,
          code: 'invalid_binding_uri',
          path: '/root/visibleWhen',
          reason: expression,
        );
      }
    });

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
      // /root plus 36 /children[0] segments. Pinned exactly — a depth-boundary
      // change must fail this.
      final depthPath = '/root${List.filled(36, '/children[0]').join()}';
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
        path: '/root/children[499]',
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

    // #231: maxNodes counts only maps carrying 'nodeType'; a hostile payload
    // of nested non-nodeType containers multiplies past that counter, so the
    // guard also carries a total-visited budget. 200 maps x 200 entries x
    // (list + 2 leaves) is ~120k visited values, well over the default cap.
    test('a non-nodeType payload bomb hits the total-visited cap', () {
      final result = _parser.parse(
        _raw(
          initialLocalParams: <String, Object?>{
            'props': <Object?>[
              for (var i = 0; i < 200; i++)
                <String, Object?>{
                  for (var j = 0; j < 200; j++) 'k$j': <Object?>[j, j + 1],
                },
            ],
          },
        ),
      );

      // The guard aborts at the first budget breach; that exact pointer is
      // pinned so a traversal/budget regression cannot slip through.
      _expectSingleViolation(
        result,
        code: 'max_payload_size_exceeded',
        path: '/initialLocalParams/props[83]/k162[1]',
      );
    });

    test('the total-visited cap is configurable', () {
      const parser = UiScreenBoundaryParser(maxVisitedValues: 20);
      final result = parser.parse(
        _raw(
          initialLocalParams: <String, Object?>{
            for (var i = 0; i < 30; i++) 'k$i': i,
          },
        ),
      );

      _expectSingleViolation(
        result,
        code: 'max_payload_size_exceeded',
        path: '/initialLocalParams/k11',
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

      _expectSingleViolation(result, code: 'cyclic_reference', path: '/root');
    });
  });
  group('UiScreenBoundaryParser version negotiation', () {
    test('current and legacy documents decode', () {
      for (final version in <int>[1, 8]) {
        final result = _parser.parse(_wire(schemaVersion: version));
        _expectRoot(
          result,
          nodeType: 'zfa_text_node',
          contractId: 'display.title',
          childCount: 0,
          reason: 'schemaVersion $version',
        );
        expect(
          switch (result) {
            BoundaryOk<UiScreenDocument>(:final value) => value.schemaVersion,
            BoundaryErr<UiScreenDocument>() => -1,
          },
          version,
        );
      }
    });

    test('a future version is rejected before node construction', () {
      final result = _parser.parse(_wire(schemaVersion: 999));
      final violations = _violations(result);
      expect(violations.map((v) => v.path), contains('/schemaVersion'));
      expect(
        violations.map((v) => v.code),
        contains('unsupported_schema_version'),
      );
    });

    test('a non-integer version is rejected', () {
      for (final raw in <Object?>['8', 8.0, true]) {
        final violations = _violations(
          _parser.parse(_wire(schemaVersion: raw)),
        );
        expect(
          violations.map((v) => v.code),
          contains('invalid_schema_version'),
          reason: '$raw',
        );
      }
    });

    test('validate rejects an out-of-range typed document', () {
      expect(_parser.validate(_document()), isEmpty);
      expect(
        _parser.validate(_document(schemaVersion: 9)).map((v) => v.code),
        contains('unsupported_schema_version'),
      );
      expect(
        _parser.validate(_document(schemaVersion: 0)).map((v) => v.code),
        contains('unsupported_schema_version'),
      );
    });
  });

  // #475: compound visibleWhen/enabledWhen expressions must validate every
  // embedded binding URI token, not just a leading scheme. The false positive
  // (`ui:/name == "a~2"` rejected as a malformed `ui:` URI) and the false
  // negative (`true && bad:/x` passing silently) are the bug.
  group('compound binding expressions (#475)', () {
    test('ui:/name == "a~2" is accepted (quoted string ignored)', () {
      final result = _parser.parse(
        _raw(
          root: const ZfaTextNode.fromTrusted(
            contractId: 'display.text',
            visibleWhen: 'ui:/name == "a~2"',
          ),
        ),
      );
      _expectRoot(
        result,
        nodeType: 'zfa_text_node',
        contractId: 'display.text',
        childCount: 0,
      );
    });

    test('ui:/flag && domain:/ready is accepted', () {
      final result = _parser.parse(
        _raw(
          root: const ZfaTextNode.fromTrusted(
            contractId: 'display.text',
            visibleWhen: 'ui:/flag && domain:/ready',
          ),
        ),
      );
      _expectRoot(
        result,
        nodeType: 'zfa_text_node',
        contractId: 'display.text',
        childCount: 0,
      );
    });

    test('ui:/label == "http://example.com" is accepted (URL in quotes)', () {
      final result = _parser.parse(
        _raw(
          root: const ZfaTextNode.fromTrusted(
            contractId: 'display.text',
            visibleWhen: 'ui:/label == "http://example.com"',
          ),
        ),
      );
      _expectRoot(
        result,
        nodeType: 'zfa_text_node',
        contractId: 'display.text',
        childCount: 0,
      );
    });

    test('true && bad:/x is rejected as an unknown binding scheme', () {
      final result = _parser.parse(
        _raw(
          root: const ZfaTextNode.fromTrusted(
            contractId: 'display.text',
            visibleWhen: 'true && bad:/x',
          ),
        ),
      );

      _expectSingleViolation(
        result,
        code: 'unknown_binding_scheme',
        path: '/root/visibleWhen',
      );
    });

    test('true && store:Bad is rejected as an invalid binding URI', () {
      final result = _parser.parse(
        _raw(
          root: InteractiveUiNode.fromTrusted(
            contractId: 'interactive.button',
            enabled: true,
            enabledWhen: 'true && store:Bad',
          ),
        ),
      );

      _expectSingleViolation(
        result,
        code: 'invalid_binding_uri',
        path: '/root/enabledWhen',
      );
    });

    test('a ternary expression a ? b : c is accepted (not a URI)', () {
      final result = _parser.parse(
        _raw(
          root: const ZfaTextNode.fromTrusted(
            contractId: 'display.text',
            visibleWhen: 'a ? b : c',
          ),
        ),
      );
      _expectRoot(
        result,
        nodeType: 'zfa_text_node',
        contractId: 'display.text',
        childCount: 0,
      );
    });

    test('a template span a: 1 is accepted (expression, not a scheme)', () {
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
  });
}
