// #196: declarative action templates resolve pure-Dart, without Flutter.
//
// Ported from zuraffa_ui's test/dispatch/ui_action_dispatcher_test.dart: the
// template assertions run against `package:zuraffa_ast` with `package:test`.
import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_ast/zuraffa_ast.dart';

UiActionContext _context() => const UiActionContext(
  item: {
    'id': 'p-1',
    'qty': 3,
    'maybe': null,
    'address': {'city': 'Istanbul'},
  },
  ui: {'deleteReason': 'duplicate', 'a/b': 'escaped', 'a~b': 'tilde'},
  store: {
    'cart': {
      'active': true,
      'skus': ['a', 'b'],
    },
  },
  param: {
    'flag': true,
    'sku': 'SKU-9',
    'tags': ['x', 'y'],
  },
);
UiActionTemplateOk _ok(UiActionTemplateResult result) {
  expect(result, isA<UiActionTemplateOk>());
  return result as UiActionTemplateOk;
}

List<FieldViolation> _violations(UiActionTemplateResult result) {
  expect(result, isA<UiActionTemplateViolations>());
  return (result as UiActionTemplateViolations).violations;
}

void main() {
  group('UiActionTemplate.resolve', () {
    test('interpolates every namespace and preserves typed values', () {
      const template = UiActionTemplate({
        'kind': 'delete_product',
        'productId': r'${item.id}',
        'quantity': r'${item.qty}',
        'reason': r'${ui:/deleteReason}',
        'fromStore': r'${store:/cart/skus}',
        'flag': r'${param.flag}',
      });

      final result = template.resolve(_context());

      expect(result, isA<UiActionTemplateOk>());
      final payload = _ok(result).payload;
      expect(payload['productId'], 'p-1');
      expect(payload['quantity'], 3, reason: 'int stays an int');
      expect(payload['reason'], 'duplicate');
      expect(payload['fromStore'], ['a', 'b'], reason: 'List stays a List');
      expect(payload['flag'], isTrue);
    });

    test('nested maps and lists keep their structure', () {
      const template = UiActionTemplate({
        'meta': {
          'ids': [r'${item.id}', 7],
        },
        'lines': [
          {'sku': r'${param.sku}'},
        ],
      });

      final payload = _ok(template.resolve(_context())).payload;

      expect(payload['meta'], {
        'ids': ['p-1', 7],
      });
      expect(payload['lines'], [
        {'sku': 'SKU-9'},
      ]);
    });

    test('non-string values pass through untouched', () {
      const template = UiActionTemplate({
        'count': 2,
        'ok': false,
        'nothing': null,
        'ratio': 1.5,
        'list': [1, 'two'],
      });

      final payload = _ok(template.resolve(_context())).payload;

      expect(payload, {
        'count': 2,
        'ok': false,
        'nothing': null,
        'ratio': 1.5,
        'list': [1, 'two'],
      });
    });

    test('embedded references stringify scalars', () {
      const template = UiActionTemplate({
        'label': r'Delete ${item.id} x${item.qty}',
      });

      final payload = _ok(template.resolve(_context())).payload;

      expect(payload['label'], 'Delete p-1 x3');
    });

    test('an embedded compound value is a type-mismatch violation', () {
      const template = UiActionTemplate({'label': r'city ${item.address}'});

      final violations = _violations(template.resolve(_context()));

      final violation = violations.single;
      expect(violation.path, '/label');
      expect(violation.code, 'interpolation_type_mismatch');
    });

    test('an unbound reference is a violation at the payload path', () {
      const template = UiActionTemplate({'productId': r'${item.missing}'});

      final violations = _violations(template.resolve(_context()));

      final violation = violations.single;
      expect(violation.path, '/productId');
      expect(violation.code, 'unbound_reference');
      expect(violation.actual, contains('item.missing'));
    });

    test('a JSON pointer escapes ~ and / tokens', () {
      const template = UiActionTemplate({'v': r'${ui:/a~1b}'});

      final payload = _ok(template.resolve(_context())).payload;

      expect(payload['v'], 'escaped');
    });

    test('a malformed reference is a violation, never a throw', () {
      const template = UiActionTemplate({'v': r'${item.id'});

      final violations = _violations(template.resolve(_context()));

      expect(violations.single.path, '/v');
      expect(violations.single.code, 'malformed_reference');
    });

    test('an unknown namespace is a violation', () {
      const template = UiActionTemplate({'v': r'${domain:/x}'});

      final violations = _violations(template.resolve(_context()));

      expect(violations.single.code, 'unknown_reference_namespace');
    });

    test('every violation is collected, not just the first', () {
      const template = UiActionTemplate({
        'a': r'${item.nope}',
        'b': r'${ui:/nope}',
      });

      final violations = _violations(template.resolve(_context()));

      expect(violations.map((v) => v.path), ['/a', '/b']);
    });
  });
  group('UiActionTemplate.resolve (review follow-ups)', () {
    test('nested payload paths are JSON pointers', () {
      const template = UiActionTemplate({
        'lines': [
          {'sku': r'${item.missing}'},
        ],
      });

      final violations = _violations(template.resolve(_context()));

      expect(violations.single.path, '/lines/0/sku');
    });

    test('a cyclic payload inside a list uses an RFC 6901 path', () {
      final cyclic = <String, Object?>{'self': null};
      cyclic['self'] = cyclic; // deliberate cycle for the raw guard
      final template = UiActionTemplate(<String, Object?>{
        'lines': <Object?>[cyclic],
      });

      final paths = _violations(
        template.resolve(_context()),
      ).map((v) => v.path).toList();
      expect(
        paths,
        anyElement((String p) => p == '/lines/0/self'),
        reason: 'list index in a guard path must be RFC 6901 (/0), not [0]',
      );
      expect(paths, isNot(anyElement(contains('/lines[0]/self'))));
      expect(
        paths,
        isNot(anyElement(contains('//'))),
        reason: 'no empty RFC 6901 token (//key) may appear in a path',
      );
    });

    test('a map key with / escapes to ~1 in the path (not //key)', () {
      const template = UiActionTemplate({
        'x': <String, Object?>{'a/b': r'${item.missing}'},
      });

      final paths = _violations(
        template.resolve(_context()),
      ).map((v) => v.path).toList();
      expect(paths, anyElement(contains('/x/a~1b')));
      expect(paths, isNot(anyElement(contains('/x/a//b'))));
    });

    test('a ~0 pointer token unescapes to ~', () {
      const template = UiActionTemplate({'v': r'${ui:/a~0b}'});

      expect(_ok(template.resolve(_context())).payload['v'], 'tilde');
    });

    test('a numeric dot segment indexes a param list', () {
      const template = UiActionTemplate({'v': r'${param.tags.1}'});

      expect(_ok(template.resolve(_context())).payload['v'], 'y');
    });

    test('a lone reference preserves null', () {
      const template = UiActionTemplate({'v': r'${item.maybe}'});

      final payload = _ok(template.resolve(_context())).payload;

      expect(payload.containsKey('v'), isTrue);
      expect(payload['v'], isNull);
    });

    test('an embedded null contributes no text', () {
      const template = UiActionTemplate({'v': r'x${item.maybe}y'});

      expect(_ok(template.resolve(_context())).payload['v'], 'xy');
    });

    test(r'$${ escapes a literal ${', () {
      const template = UiActionTemplate({'v': r'Cost $${x} USD'});

      expect(_ok(template.resolve(_context())).payload['v'], r'Cost ${x} USD');
    });

    test('a cyclic payload is a bounded violation, never a stack overflow', () {
      final cyclic = <String, Object?>{};
      cyclic['self'] = cyclic;

      final violations = _violations(
        UiActionTemplate(cyclic).resolve(_context()),
      );

      expect(violations.single.code, 'cyclic_reference');
    });

    test('a payload past the depth budget is rejected', () {
      final deep = <String, Object?>{};
      var cursor = deep;
      for (var i = 0; i < 40; i++) {
        final next = <String, Object?>{};
        cursor['n'] = next;
        cursor = next;
      }

      final violations = _violations(
        UiActionTemplate(deep).resolve(_context()),
      );

      expect(violations.single.code, 'max_depth_exceeded');
    });

    test('a payload past the collection budget is rejected', () {
      const template = UiActionTemplate({
        'lines': [1, 2, 3],
      }, maxCollectionSize: 2);

      final violations = _violations(template.resolve(_context()));

      expect(violations.single.code, 'max_collection_size_exceeded');
    });

    test('a whitespace-padded pointer target resolves like the tight one', () {
      const template = UiActionTemplate({'v': r'${ui: /deleteReason}'});

      expect(_ok(template.resolve(_context())).payload['v'], 'duplicate');
    });
  });

  group('UiActionTemplate.resolve local namespace', () {
    test(r'resolves ${local:/...} from localParams by JSON pointer', () {
      const template = UiActionTemplate({
        'kind': 'open',
        'id': r'${local:/itemId}',
        'label': r'item ${local:/name}',
      });

      final ok = _ok(
        template.resolve(
          const UiActionContext(
            localParams: {'itemId': 'p-9', 'name': 'widget'},
          ),
        ),
      );

      expect(ok.payload['id'], 'p-9');
      expect(ok.payload['label'], 'item widget');
    });

    test(r'rejects ${local:noLeadingSlash} with malformed_reference', () {
      const template = UiActionTemplate({
        'kind': 'open',
        'id': r'${local:noSlash}',
      });

      final violations = _violations(template.resolve(const UiActionContext()));

      expect(violations.map((v) => v.code), contains('malformed_reference'));
    });

    test(
      r'trims whitespace around the pointer: ${local: /itemId} resolves',
      () {
        const template = UiActionTemplate({
          'kind': 'open',
          'id': r'${local: /itemId}',
        });

        final ok = _ok(
          template.resolve(
            const UiActionContext(
              localParams: {'itemId': 'p-3'},
            ),
          ),
        );

        expect(ok.payload['id'], 'p-3');
      },
    );

    test(
      r'rejects an empty local pointer ${local:} with malformed_reference',
      () {
        const template = UiActionTemplate({
          'kind': 'open',
          'id': r'${local:}',
        });

        final violations = _violations(
          template.resolve(const UiActionContext()),
        );

        expect(violations.map((v) => v.code), contains('malformed_reference'));
      },
    );

    test(
      'reports an unbound local key as unbound_reference, not a silent null',
      () {
        const template = UiActionTemplate({
          'kind': 'open',
          'id': r'${local:/missing}',
        });

        final violations = _violations(
          template.resolve(const UiActionContext()),
        );

        expect(violations.map((v) => v.code), contains('unbound_reference'));
      },
    );
  });
}
