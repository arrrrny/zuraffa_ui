// ZUI-007: the declarative intent dispatch trust boundary.
//
// Every assertion runs on the public dispatch surface: template references
// interpolate to typed values (never stringified and re-parsed), intent
// decoders are the `fromWire` boundary, and a duplicate tap while an intent
// is in flight dispatches nothing.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_ui/src/dispatch/ui_action_dispatcher.dart';
import 'package:zuraffa_ui/src/dispatch/ui_action_template.dart';

const _contractId = 'products.row.delete_btn';

UiActionContext _context() => const UiActionContext(
  item: {
    'id': 'p-1',
    'qty': 3,
    'address': {'city': 'Istanbul'},
  },
  ui: {'deleteReason': 'duplicate', 'a/b': 'escaped'},
  store: {
    'cart': {
      'active': true,
      'skus': ['a', 'b'],
    },
  },
  param: {'flag': true, 'sku': 'SKU-9'},
);

/// A value-typed intent: two instances built from the same kind + payload
/// digest equal, exactly like a generated `@ZorphyIntent` value type.
final class _TestIntent implements ZfaIntent {
  _TestIntent(this.kind, this.payload);

  @override
  final String kind;

  final Map<String, Object?> payload;

  @override
  String intentDigest() => '$kind:${payload['productId']}';

  @override
  String toString() => 'TestIntent($kind, $payload)';
}

/// The registered `DeleteProductIntent.fromWire` boundary decoder.
ZorphyBoundaryResult<ZfaIntent> _deleteProductFromWire(
  Map<String, Object?> payload,
) {
  final productId = payload['productId'];
  if (productId is! String || productId.isEmpty) {
    return BoundaryErr<ZfaIntent>(
      targetType: 'DeleteProductIntent',
      violations: [
        FieldViolation(
          path: '/productId',
          expected: 'non-empty String',
          actual: productId == null ? 'null' : '${productId.runtimeType}',
        ),
      ],
    );
  }
  return BoundaryOk<ZfaIntent>(_TestIntent('delete_product', payload));
}

/// Records dispatches and mirrors a controller's in-flight bookkeeping.
final class _RecordingController implements ZfaIntentController {
  _RecordingController({this.gate});

  final Completer<void>? gate;
  final Set<String> _inFlight = <String>{};
  final List<({ZfaIntent intent, String sourceContractId})> dispatches = [];

  void markInFlight(String digest) => _inFlight.add(digest);

  @override
  Set<String> get inFlightIntentDigests => Set<String>.unmodifiable(_inFlight);

  @override
  Future<void> dispatch(
    ZfaIntent intent, {
    required String sourceContractId,
  }) async {
    final digest = intent.intentDigest();
    _inFlight.add(digest);
    dispatches.add((intent: intent, sourceContractId: sourceContractId));
    try {
      final waiting = gate;
      if (waiting != null) {
        await waiting.future;
      }
    } finally {
      _inFlight.remove(digest);
    }
  }
}

UiActionDispatcher _dispatcher(_RecordingController controller) =>
    UiActionDispatcher(
      codecs: ZfaIntentCodecRegistry()
        ..register('delete_product', _deleteProductFromWire),
      controller: controller,
    );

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
      final payload = (result as UiActionTemplateOk).payload;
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

      final payload =
          (template.resolve(_context()) as UiActionTemplateOk).payload;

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

      final payload =
          (template.resolve(_context()) as UiActionTemplateOk).payload;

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

      final payload =
          (template.resolve(_context()) as UiActionTemplateOk).payload;

      expect(payload['label'], 'Delete p-1 x3');
    });

    test('an embedded compound value is a type-mismatch violation', () {
      const template = UiActionTemplate({'label': r'city ${item.address}'});

      final violations =
          (template.resolve(_context()) as UiActionTemplateViolations)
              .violations;

      final violation = violations.single;
      expect(violation.path, '/label');
      expect(violation.code, 'interpolation_type_mismatch');
    });

    test('an unbound reference is a violation at the payload path', () {
      const template = UiActionTemplate({'productId': r'${item.missing}'});

      final violations =
          (template.resolve(_context()) as UiActionTemplateViolations)
              .violations;

      final violation = violations.single;
      expect(violation.path, '/productId');
      expect(violation.code, 'unbound_reference');
      expect(violation.actual, contains('item.missing'));
    });

    test('a JSON pointer escapes ~ and / tokens', () {
      const template = UiActionTemplate({'v': r'${ui:/a~1b}'});

      final payload =
          (template.resolve(_context()) as UiActionTemplateOk).payload;

      expect(payload['v'], 'escaped');
    });

    test('a malformed reference is a violation, never a throw', () {
      const template = UiActionTemplate({'v': r'${item.id'});

      final violations =
          (template.resolve(_context()) as UiActionTemplateViolations)
              .violations;

      expect(violations.single.path, '/v');
      expect(violations.single.code, 'malformed_reference');
    });

    test('an unknown namespace is a violation', () {
      const template = UiActionTemplate({'v': r'${domain:/x}'});

      final violations =
          (template.resolve(_context()) as UiActionTemplateViolations)
              .violations;

      expect(violations.single.code, 'unknown_reference_namespace');
    });

    test('every violation is collected, not just the first', () {
      const template = UiActionTemplate({
        'a': r'${item.nope}',
        'b': r'${ui:/nope}',
      });

      final violations =
          (template.resolve(_context()) as UiActionTemplateViolations)
              .violations;

      expect(violations.map((v) => v.path), ['/a', '/b']);
    });
  });

  group('UiActionDispatcher.dispatch', () {
    test(
      'interpolates, decodes through fromWire and dispatches with the '
      'contract id',
      () async {
        final controller = _RecordingController();
        final dispatcher = _dispatcher(controller);

        final outcome = await dispatcher.dispatch(
          {
            'kind': 'delete_product',
            'productId': r'${item.id}',
            'reason': r'${ui:/deleteReason}',
          },
          context: _context(),
          sourceContractId: _contractId,
        );

        expect(outcome, isA<UiActionDispatched>());
        final call = controller.dispatches.single;
        expect(call.sourceContractId, _contractId);
        expect(call.intent.kind, 'delete_product');
        final payload = (call.intent as _TestIntent).payload;
        expect(payload['productId'], 'p-1');
        expect(payload['reason'], 'duplicate');
      },
    );

    test('a fromWire boundary error dispatches nothing', () async {
      final controller = _RecordingController();
      final dispatcher = _dispatcher(controller);

      final outcome = await dispatcher.dispatch(
        {'kind': 'delete_product', 'productId': r'${item.qty}'},
        context: _context(),
        sourceContractId: _contractId,
      );

      final rejected = outcome as UiActionRejected;
      expect(rejected.violations.single.path, '/productId');
      expect(controller.dispatches, isEmpty);
    });

    test('an unknown intent kind dispatches nothing', () async {
      final controller = _RecordingController();
      final dispatcher = _dispatcher(controller);

      final outcome = await dispatcher.dispatch(
        {'kind': 'no_such_kind'},
        context: _context(),
        sourceContractId: _contractId,
      );

      final rejected = outcome as UiActionRejected;
      expect(rejected.violations.single.path, '/kind');
      expect(rejected.violations.single.code, 'unknown_intent_kind');
      expect(controller.dispatches, isEmpty);
    });

    test('a missing kind dispatches nothing', () async {
      final controller = _RecordingController();
      final dispatcher = _dispatcher(controller);

      final outcome = await dispatcher.dispatch(
        {'productId': 'p-1'},
        context: _context(),
        sourceContractId: _contractId,
      );

      final rejected = outcome as UiActionRejected;
      expect(rejected.violations.single.path, '/kind');
      expect(rejected.violations.single.code, 'missing_intent_kind');
      expect(controller.dispatches, isEmpty);
    });

    test('a template violation dispatches nothing', () async {
      final controller = _RecordingController();
      final dispatcher = _dispatcher(controller);

      final outcome = await dispatcher.dispatch(
        {'kind': 'delete_product', 'productId': r'${item.missing}'},
        context: _context(),
        sourceContractId: _contractId,
      );

      expect(outcome, isA<UiActionRejected>());
      expect(controller.dispatches, isEmpty);
    });

    test('a throwing fromWire is contained as a violation', () async {
      final controller = _RecordingController();
      final dispatcher = UiActionDispatcher(
        codecs: ZfaIntentCodecRegistry()
          ..register('boom', (_) => throw StateError('boom')),
        controller: controller,
      );

      final outcome = await dispatcher.dispatch(
        {'kind': 'boom'},
        context: _context(),
        sourceContractId: _contractId,
      );

      final rejected = outcome as UiActionRejected;
      expect(rejected.violations.single.code, 'decoder_threw');
      expect(controller.dispatches, isEmpty);
    });

    test('a duplicate tap while the intent is in flight is blocked', () async {
      final gate = Completer<void>();
      final controller = _RecordingController(gate: gate);
      final dispatcher = _dispatcher(controller);
      const raw = {'kind': 'delete_product', 'productId': 'p-1'};

      final first = dispatcher.dispatch(
        raw,
        context: _context(),
        sourceContractId: _contractId,
      );
      final second = await dispatcher.dispatch(
        raw,
        context: _context(),
        sourceContractId: _contractId,
      );

      expect(second, isA<UiActionBlockedInFlight>());
      expect(controller.dispatches, hasLength(1));
      expect(dispatcher.isEnabled(raw, _context()), isFalse);

      gate.complete();
      expect(await first, isA<UiActionDispatched>());
      expect(dispatcher.isEnabled(raw, _context()), isTrue);
    });

    test('the in-flight guard keys on the digest, not the instance', () async {
      final gate = Completer<void>();
      final controller = _RecordingController(gate: gate);
      final dispatcher = _dispatcher(controller);
      const raw = {'kind': 'delete_product', 'productId': 'p-1'};

      final first = dispatcher.dispatch(
        raw,
        context: _context(),
        sourceContractId: _contractId,
      );
      // A separately built intent with the same value digest.
      final second = await dispatcher.dispatch(
        Map<String, Object?>.of(raw),
        context: _context(),
        sourceContractId: _contractId,
      );

      expect(second, isA<UiActionBlockedInFlight>());
      expect(controller.dispatches, hasLength(1));

      gate.complete();
      await first;
    });

    test('a digest the controller reports in flight is blocked', () async {
      final controller = _RecordingController();
      final dispatcher = _dispatcher(controller);
      const raw = {'kind': 'delete_product', 'productId': 'p-1'};
      final intent = _TestIntent('delete_product', {'productId': 'p-1'});
      controller.markInFlight(intent.intentDigest());

      final outcome = await dispatcher.dispatch(
        raw,
        context: _context(),
        sourceContractId: _contractId,
      );

      expect(outcome, isA<UiActionBlockedInFlight>());
      expect(controller.dispatches, isEmpty);
    });
  });
}
