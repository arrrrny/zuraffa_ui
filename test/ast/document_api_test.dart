// #167: the public v8 document/node/patch wire API.
//
// This file imports ONLY `package:zuraffa_ui/ast.dart` (plus the test
// package): every primitive the issue asks a scraper-family package to reuse
// must be reachable without a private `src/` import.
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_ui/ast.dart';

void main() {
  group('ContractId', () {
    test('parses a dotted hierarchical id', () {
      final id = ContractId.parse('zikzak.shell.navigation.rail');
      expect(id.value, 'zikzak.shell.navigation.rail');
      expect(id.segments, ['zikzak', 'shell', 'navigation', 'rail']);
      expect(id.namespace, 'zikzak');
      expect(id.isKebabCase, isTrue);
    });

    test('builds an encoded id from typed identity parts', () {
      final id = ContractId.of(
        namespace: 'dws',
        screen: 'listing grid',
        role: 'text',
        identity: const ['seller/a.b', 42],
      );
      expect(id.segments.first, 'dws');
      expect(id.segments, hasLength(5));
      // A dot inside a part is escaped, so it can never forge a segment.
      expect(id.segments[3], contains('%2E'));
      expect(ContractId.parse(id.value), id);
      expect(id.isKebabCase, isFalse);
    });

    test('child and contains describe the hierarchy', () {
      final parent = ContractId.parse('app.screen');
      final child = parent.child('button');
      expect(child.value, 'app.screen.button');
      expect(parent.contains(child), isTrue);
      expect(child.contains(parent), isFalse);
      expect(parent.contains(parent), isTrue);
    });

    test('rejects malformed ids', () {
      for (final bad in ['single', '.a.b', 'a..b', 'a. b', 'a.b.']) {
        expect(
          () => ContractId.parse(bad),
          throwsArgumentError,
          reason: bad,
        );
      }
    });

    test('orders by canonical value', () {
      final ids = [
        ContractId.parse('b.x'),
        ContractId.parse('a.z'),
        ContractId.parse('a.y'),
      ]..sort();
      expect(ids.map((id) => id.value), ['a.y', 'a.z', 'b.x']);
    });
  });

  group('IntentTemplate', () {
    test('round-trips through its wire map', () {
      final template = IntentTemplate('refresh', const {
        'force': true,
        'page': 2,
      });
      final wire = template.toWire();
      expect(wire, {'intent': 'refresh', 'force': true, 'page': 2});

      final violations = <WireViolation>[];
      final decoded = IntentTemplate.fromWire(wire, '/action', violations);
      expect(violations, isEmpty);
      expect(decoded, template);
    });

    test('rejects an argument that would overwrite the template name', () {
      expect(
        () => IntentTemplate('refresh', const {'intent': 'delete'}),
        throwsArgumentError,
      );
    });

    test('reports every wire defect instead of throwing', () {
      final violations = <WireViolation>[];
      expect(IntentTemplate.fromWire('nope', '/action', violations), isNull);
      expect(violations.single.path, '/action');
      expect(violations.single.code, 'invalid_intent_template');

      violations.clear();
      expect(
        IntentTemplate.fromWire({'page': 1}, '/action', violations),
        isNull,
      );
      expect(violations.single.path, '/action/intent');
      expect(violations.single.code, 'missing_intent_name');

      violations.clear();
      expect(
        IntentTemplate.fromWire(
          {'intent': 'x', 'bad': Object()},
          '/action',
          violations,
        ),
        isNull,
      );
      expect(violations.single.code, 'invalid_intent_argument');
    });
  });

  group('LocalizationKey and LocalizationCatalog', () {
    const catalog = LocalizationCatalog({
      'listing.grid.availability': '{count} in stock',
      'listing.title': 'Listings',
    });

    test('resolves a key with its named arguments', () {
      expect(
        catalog.resolve(
          const LocalizationKey('listing.grid.availability'),
          {'count': 3},
        ),
        '3 in stock',
      );
      expect(catalog.contains(const LocalizationKey('listing.title')), isTrue);
    });

    test('fails closed on an unknown key or a missing argument', () {
      expect(
        () => catalog.resolve(const LocalizationKey('missing')),
        throwsStateError,
      );
      expect(
        () => catalog.resolve(
          const LocalizationKey('listing.grid.availability'),
        ),
        throwsArgumentError,
      );
    });
  });

  group('ProjectionGuard', () {
    const guard = ProjectionGuard(allowedAttributeKeys: {'brand'});

    test('strips markup and redacts PII and credentials', () {
      expect(
        guard.text('<b>hello</b> a@b.co', field: 'title'),
        'hello [redacted-email]',
      );
      expect(
        guard.text('Authorization: Bearer abc.def', field: 'title'),
        '[redacted-credential]',
      );
      // The whole header value is a secret, not just its first token.
      expect(
        guard.text(
          'Authorization: Basic dXNlcjpwYXNzd29yZA==',
          field: 'title',
        ),
        '[redacted-credential]',
      );
      expect(
        guard.text('cookie: a=1; b=2', field: 'title'),
        '[redacted-credential]',
      );
      expect(
        guard.text(
          'set-cookie: session=abc123; Path=/; HttpOnly',
          field: 'title',
        ),
        '[redacted-credential]',
      );
    });

    test('keeps only scheme, host, port and path of a URL', () {
      expect(
        guard.url('https://x.test/p?session=1#frag', field: 'src'),
        'https://x.test/p',
      );
      expect(
        () => guard.url('javascript:alert(1)', field: 'src'),
        throwsA(isA<ProjectionViolation>()),
      );
    });

    test('allowlists attribute keys', () {
      expect(
        guard.attributes({'brand': 'Acme', 'color': 'red'}),
        {'brand': 'Acme'},
      );
    });

    test('audits a finished document and refuses forbidden content', () {
      expect(
        () => guard.audit({
          'root': {'contractId': 'x', 'cookie': 'session=1'},
        }),
        throwsA(isA<ProjectionViolation>()),
      );
      expect(
        () => guard.audit({
          'root': {'contractId': 'x', 'text': 'mail me at a@b.co'},
        }),
        throwsA(isA<ProjectionViolation>()),
      );
      // Structural identity is exempt from the content scan.
      guard.audit({
        'root': {'contractId': 'app.screen', 'nodeType': 'x'},
      });
    });
  });

  group('WireResult', () {
    test('models success and failure as a closed result', () {
      const ok = WireOk<int>(7);
      expect(ok.isOk, isTrue);
      expect(ok.valueOrNull, 7);
      expect(ok.getOrThrow(), 7);

      final err = WireErr<int>([
        const WireViolation(
          path: '/x',
          expected: 'int',
          actual: 'String',
          code: 'invalid_type',
        ),
      ]);
      expect(err.isOk, isFalse);
      expect(err.valueOrNull, isNull);
      expect(err.getOrThrow, throwsStateError);
      expect(err.violations.single.toString(), contains('/x'));
    });

    test('recognizes JSON-safe values', () {
      expect(
        isJsonSafe({
          'a': [1, true, null, 'x'],
        }),
        isTrue,
      );
      expect(isJsonSafe(double.nan), isFalse);
      expect(isJsonSafe(Object()), isFalse);
      expect(isJsonSafe({1: 'non-string key'}), isFalse);
    });
  });

  group('UiScreenPatchFrame (contract-addressed leaf patch)', () {
    UiScreenDocument document() => UiScreenDocument.fromTrusted(
      screenId: 'screen.one',
      title: 'One',
      schemaVersion: UiScreenSchemaVersion.current,
      root: ZfaColumnNode.fromTrusted(
        contractId: 'layout.column',
        children: [
          const ZfaTextNode.fromTrusted(
            contractId: 'display.text',
            text: 'hello',
          ),
        ],
      ),
      initialLocalParams: const <String, Object?>{},
    );

    test('applies a leaf op by contract id and keeps the rest', () {
      final frame = UiScreenPatchFrame(
        revision: 3,
        ops: [
          const UiPatchOp.set(
            contractId: 'display.text',
            field: 'text',
            value: 'goodbye',
          ),
        ],
      );
      final patched = frame.apply(document());
      final column = patched.root as ZfaColumnNode;
      expect((column.children.single as ZfaTextNode).text, 'goodbye');
      expect(patched.screenId, 'screen.one');
      expect(patched.title, 'One');
    });

    test('an op naming no node or no settable field throws', () {
      expect(
        () => UiScreenPatchFrame(
          revision: 1,
          ops: [
            const UiPatchOp.set(
              contractId: 'missing.node',
              field: 'text',
              value: 'x',
            ),
          ],
        ).apply(document()),
        throwsA(isA<UiPatchTargetMissing>()),
      );
      expect(
        () => UiScreenPatchFrame(
          revision: 1,
          ops: [
            const UiPatchOp.set(
              contractId: 'display.text',
              field: 'notAField',
              value: 'x',
            ),
          ],
        ).apply(document()),
        throwsA(isA<UiPatchFieldNotSettable>()),
      );
    });

    List<WireViolation> violationsOf<T>(WireResult<T> result) =>
        (result as WireErr<T>).violations;

    test('round-trips its wire form and enforces the protocol invariants', () {
      final frame = UiScreenPatchFrame(
        revision: 2,
        ops: [
          const UiPatchOp.set(
            contractId: 'display.text',
            field: 'text',
            value: 'bye',
          ),
        ],
      );
      final wire = frame.toWire();
      expect(wire[UiScreenPatchFrame.protocolVersionKey], 1);
      expect(wire[UiScreenPatchFrame.revisionKey], 2);

      final decoded = UiScreenPatchFrame.fromWire(wire);
      expect(decoded, isA<WireOk<UiScreenPatchFrame>>());
      expect(decoded.valueOrNull!.revision, 2);

      final badProtocol = UiScreenPatchFrame.fromWire(
        {...wire, UiScreenPatchFrame.protocolVersionKey: 99},
      );
      expect(badProtocol, isA<WireErr<UiScreenPatchFrame>>());
      expect(
        violationsOf(badProtocol).single.code,
        'unsupported_protocol_version',
      );

      final badRevision = UiScreenPatchFrame.fromWire({
        ...wire,
        UiScreenPatchFrame.revisionKey: -1,
      });
      expect(badRevision, isA<WireErr<UiScreenPatchFrame>>());
      expect(violationsOf(badRevision).single.code, 'invalid_revision');

      final empty = UiScreenPatchFrame.fromWire({
        ...wire,
        UiScreenPatchFrame.opsKey: <Object?>[],
      });
      expect(empty, isA<WireErr<UiScreenPatchFrame>>());
      expect(violationsOf(empty).single.code, 'empty_patch');

      final duplicate = UiScreenPatchFrame.fromWire({
        ...wire,
        UiScreenPatchFrame.opsKey: [
          (wire[UiScreenPatchFrame.opsKey]! as List).single,
          (wire[UiScreenPatchFrame.opsKey]! as List).single,
        ],
      });
      expect(duplicate, isA<WireErr<UiScreenPatchFrame>>());
      expect(violationsOf(duplicate).single.code, 'duplicate_patch_leaf');
    });
  });

  group('UiScreenLivePatchFrame (zorphy document patch)', () {
    test('wraps a document patch with live-protocol metadata', () {
      final frame = UiScreenLivePatchFrame(
        revision: 1,
        patch: UiScreenDocumentPatch().withTitle('Patched'),
      );
      expect(frame.isEmpty, isFalse);
      final wire = frame.toWire();
      expect(wire[UiScreenLivePatchFrame.protocolVersionKey], 1);
      expect(wire[UiScreenLivePatchFrame.revisionKey], 1);
      expect(frame.changedPaths, contains('/title'));
      expect(
        UiScreenLivePatchFrame.decode(wire),
        isA<UiScreenLivePatchFrame>(),
      );
    });
  });
}
