// #194: the pure-Dart AST entrypoint.
//
// This file imports ONLY `package:zuraffa_ast/zuraffa_ast.dart` (plus the
// pure-Dart `test` package): it proves the v8 AST runs under `dart test` with
// no Flutter SDK in the dependency graph.
import 'package:test/test.dart';
import 'package:zuraffa_ast/zuraffa_ast.dart';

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

    test('rejects malformed ids', () {
      for (final bad in ['single', '.a.b', 'a..b', 'a. b', 'a.b.']) {
        expect(() => ContractId.parse(bad), throwsArgumentError, reason: bad);
      }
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

    test('reports every wire defect instead of throwing', () {
      final violations = <WireViolation>[];
      expect(IntentTemplate.fromWire('nope', '/action', violations), isNull);
      expect(violations.single.path, '/action');
      expect(violations.single.code, 'invalid_intent_template');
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

    test('fails closed on an unknown key', () {
      expect(
        () => catalog.resolve(const LocalizationKey('missing')),
        throwsStateError,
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
      expect(
        guard.attributes({'brand': 'Acme', 'color': 'red'}),
        {'brand': 'Acme'},
      );
    });

    Matcher violatesWith(String reason) => throwsA(
      isA<ProjectionViolation>().having(
        (violation) => violation.reason,
        'reason',
        reason,
      ),
    );

    test('audit rejects a cyclic wire document instead of hanging', () {
      final cyclic = <String, Object?>{'text': 'ok'};
      cyclic['self'] = cyclic;
      expect(
        () => guard.audit(cyclic),
        violatesWith('cyclic document structure'),
      );
    });

    test('audit accepts a shared subtree that is not a cycle', () {
      final shared = <String, Object?>{'text': 'ok'};
      expect(
        () => guard.audit(<String, Object?>{'first': shared, 'second': shared}),
        returnsNormally,
      );
    });

    test('audit enforces a maximum nesting depth', () {
      Object? deep = 'leaf';
      for (var i = 0; i < 1000; i++) {
        deep = <String, Object?>{'child': deep};
      }
      expect(
        () => guard.audit(<String, Object?>{'root': deep}),
        violatesWith('document nesting exceeds the audit depth limit'),
      );
    });

    test('a violation never echoes the rejected secret', () {
      const secret = 'password=hunter2';
      try {
        guard.audit(<String, Object?>{'text': secret});
        fail('expected the audit to reject the secret');
      } on ProjectionViolation catch (violation) {
        expect(violation.reason, 'forbidden content: a secret assignment');
        expect(violation.reason, isNot(contains('hunter2')));
        expect(violation.toString(), isNot(contains('hunter2')));
      }
    });

    test('audit rejects a secret assignment', () {
      expect(
        () => guard.audit(<String, Object?>{'text': 'api_key=sk-live-123'}),
        violatesWith('forbidden content: a secret assignment'),
      );
    });

    test('text and audit accept words that merely start with on', () {
      expect(guard.text('online=true', field: 'title'), 'online=true');
      expect(guard.text('One = two', field: 'title'), 'One = two');
      expect(
        () => guard.audit(<String, Object?>{'x': 'online=true', 'y': 'one=1'}),
        returnsNormally,
      );
    });

    test('text rejects nested scripting markup', () {
      expect(
        () => guard.text('<scr<script>ipt>alert(1)', field: 'title'),
        throwsA(isA<ProjectionViolation>()),
      );
    });

    test('text rejects iframe, svg and inline event handlers', () {
      for (final payload in <String>[
        '<iframe src="https://evil.test">',
        '<svg onload="alert(1)">',
        'onerror=alert(1)',
      ]) {
        expect(
          () => guard.text(payload, field: 'title'),
          throwsA(isA<ProjectionViolation>()),
          reason: payload,
        );
      }
    });
  });

  group('WireResult', () {
    test('models success and failure as a closed result', () {
      const ok = WireOk<int>(7);
      expect(ok.isOk, isTrue);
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
    });
  });

  group('UiScreenPatchFrame (contract-addressed leaf patch)', () {
    UiScreenDocument document() => UiScreenDocument.fromTrusted(
      screenId: 'screen.one',
      title: 'One',
      schemaVersion: 8,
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

    test('an op naming no node throws', () {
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
    });

    test('round-trips its wire form', () {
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
      final decoded = UiScreenPatchFrame.fromWire(frame.toWire());
      expect(decoded, isA<WireOk<UiScreenPatchFrame>>());
      expect(decoded.valueOrNull!.revision, 2);
    });
  });
}
