// ZUI-007: the declarative intent dispatch trust boundary.
//
// Every assertion runs on the public dispatch surface: template references
// interpolate to typed values (never stringified and re-parsed), intent
// decoders are the `fromWire` boundary, and a duplicate tap while an intent
// is in flight dispatches nothing.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/dispatch/ui_action_dispatcher.dart';
import 'package:zuraffa_ui/src/dispatch/ui_action_template.dart';

const _contractId = 'products.row.delete_btn';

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

/// A value-typed intent carrying the generated members of a `@ZorphyIntent`:
/// [intentDigest] is derived from the intent's meaning, never its identity.
final class _TestIntent implements ZorphyIntentBase {
  _TestIntent(this.kind, this.payload);

  final String kind;

  final Map<String, Object?> payload;

  String intentDigest() => '$kind:${payload['productId']}';

  @override
  String toString() => 'TestIntent($kind, $payload)';
}

/// An intent whose only identity is the generated canonical-wire digest:
/// `==`, `hashCode` and `toString` stay identity-based on purpose, so a
/// digest implementation that reached for any of them could not match two
/// instances carrying the same meaning.
final class _IdentityIntent implements ZorphyIntentBase {
  _IdentityIntent(this.intentName, this.fields);

  final String intentName;

  final Map<String, Object?> fields;

  String intentDigest() => ZorphyIntentDigest.compute(intentName, fields);
}

/// An intent that implements the marker but carries no generated digest.
///
/// `ZorphyIntentBase` carries no members: the digest is the opt-in
/// `ZorphyIntentDigestible` capability, and the base-typed call is the
/// `ZorphyIntentDigestCall` extension. The no-digest case is therefore spelled
/// through `noSuchMethod`: the extension's dynamic dispatch throws
/// `NoSuchMethodError`, exactly what a pre-3.8 marker without the generated
/// member did at runtime.
final class _BareIntent implements ZorphyIntentBase {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// The registered `DeleteProductIntent.fromWire` boundary decoder.
ZorphyBoundaryResult<ZorphyIntentBase> _deleteProductFromWire(
  Map<String, Object?> payload,
) {
  final productId = payload['productId'];
  if (productId is! String || productId.isEmpty) {
    return BoundaryErr<ZorphyIntentBase>(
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
  return BoundaryOk<ZorphyIntentBase>(_TestIntent('delete_product', payload));
}

/// Records dispatches through the kernel controller contract.
final class _RecordingController
    extends ZfaController<Object, ZorphyIntentBase, Object> {
  _RecordingController({this.gate, this.failure})
    : _state = ZfaSignal<Object>(Object(), 0);

  final Completer<void>? gate;
  final AppFailure? failure;
  final ZfaSignal<Object> _state;
  final List<({ZorphyIntentBase intent, String? sourceContractId})> dispatches =
      [];

  @override
  ZfaSignal<Object> get state => _state;

  @override
  Future<Result<Object?, AppFailure>> dispatch(
    ZorphyIntentBase intent,
    ZfaContext ctx,
  ) async {
    dispatches.add((
      intent: intent,
      sourceContractId: ctx.metadata['sourceContractId'] as String?,
    ));
    final waiting = gate;
    if (waiting != null) {
      await waiting.future;
    }
    final rejected = failure;
    if (rejected != null) return Result<Object?, AppFailure>.err(rejected);
    return const Result<Object?, AppFailure>.ok(null);
  }

  @override
  void dispose() {}
}

UiActionDispatcher _dispatcher(_RecordingController controller) =>
    UiActionDispatcher(
      codecs: ZfaIntentCodecRegistry()
        ..register('delete_product', _deleteProductFromWire),
      controller: controller,
    );

/// A controller that records the dispatch and then throws — the "host
/// controller is buggy" case the issue reports. It never answers a [Result];
/// the exception has to be contained by the dispatcher.
final class _ThrowingController extends _RecordingController {
  @override
  Future<Result<Object?, AppFailure>> dispatch(
    ZorphyIntentBase intent,
    ZfaContext ctx,
  ) async {
    dispatches.add((
      intent: intent,
      sourceContractId: ctx.metadata['sourceContractId'] as String?,
    ));
    throw StateError('controller boom');
  }
}

/// A navigation port whose every hop throws, standing in for a router that
/// throws instead of answering a typed [Result]. The state members are never
/// reached before the hop throws, so they carry a minimal constant state.
final class _ThrowingNavPort implements ZfaNavigationPort {
  @override
  ZfaRouteState get currentState => const ZfaRouteState(
    location: '/x',
    path: '/x',
    matchedLocation: '/x',
  );

  @override
  List<ZfaRouteState> get windowStates => const <ZfaRouteState>[];

  @override
  Stream<ZfaRouteState> get stateStream => const Stream<ZfaRouteState>.empty();

  Future<Result<void, AppFailure>> _throw() async =>
      throw StateError('router boom');

  @override
  Future<Result<void, AppFailure>> goNamed(
    String name, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required ZfaContext context,
  }) => _throw();

  @override
  Future<Result<void, AppFailure>> pushNamed(
    String name, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required ZfaContext context,
  }) => _throw();

  @override
  Future<Result<void, AppFailure>> replaceNamed(
    String name, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required ZfaContext context,
  }) => _throw();

  @override
  Future<Result<void, AppFailure>> goNamedScoped(
    String name, {
    String windowId = 'main',
    String? tabId,
    String? profileId,
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required ZfaContext context,
  }) => _throw();

  @override
  Future<Result<void, AppFailure>> openDeepLink(
    Uri uri, {
    required ZfaContext context,
  }) => _throw();

  @override
  Future<Result<void, AppFailure>> pop(ZfaContext context) => _throw();

  @override
  Future<void> dispose() async {}
}

UiActionTemplateOk _ok(UiActionTemplateResult result) {
  expect(result, isA<UiActionTemplateOk>());
  return result as UiActionTemplateOk;
}

List<FieldViolation> _violations(UiActionTemplateResult result) {
  expect(result, isA<UiActionTemplateViolations>());
  return (result as UiActionTemplateViolations).violations;
}

UiActionRejected _rejected(UiActionOutcome outcome) {
  expect(outcome, isA<UiActionRejected>());
  return outcome as UiActionRejected;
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
        expect((call.intent as _TestIntent).kind, 'delete_product');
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

      final rejected = _rejected(outcome);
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

      final rejected = _rejected(outcome);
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

      final rejected = _rejected(outcome);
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

      final rejected = _rejected(outcome);
      expect(rejected.violations.single.code, 'decoder_threw');
      expect(controller.dispatches, isEmpty);
    });

    test('a controller that throws is contained as UiActionFailed', () async {
      final controller = _ThrowingController();
      final dispatcher = _dispatcher(controller);

      // Must not rethrow: a throwing controller leaks today, the fix returns
      // UiActionFailed carrying the error as an AppFailure.
      final outcome = await dispatcher.dispatch(
        {'kind': 'delete_product', 'productId': 'p-1'},
        context: _context(),
        sourceContractId: _contractId,
      );

      final failed = outcome as UiActionFailed;
      expect(failed.intent, isA<_TestIntent>());
      expect(failed.failure, isA<AppFailure>());
      expect(controller.dispatches, hasLength(1));
      // The in-flight flag is released even though the controller threw.
      expect(dispatcher.inFlightIntentDigests, isEmpty);
    });

    test(
      'a navigation port that throws is contained as UiActionNavigationFailed',
      () async {
        final dispatcher = _dispatcher(_RecordingController());
        final port = _ThrowingNavPort();

        // Must not rethrow: a throwing router leaks today, the fix returns
        // UiActionNavigationFailed carrying the error as an AppFailure.
        final outcome = await dispatcher.dispatch(
          {'kind': 'navigate', 'mode': 'push', 'name': '/detail'},
          context: _context(),
          sourceContractId: _contractId,
          navigation: port,
        );

        final failed = outcome as UiActionNavigationFailed;
        expect(failed.mode, 'push');
        expect(failed.name, '/detail');
        expect(failed.failure, isA<AppFailure>());
        expect(dispatcher.inFlightIntentDigests, isEmpty);
      },
    );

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

    test('the dispatcher publishes the digests it is executing', () async {
      final gate = Completer<void>();
      final controller = _RecordingController(gate: gate);
      final dispatcher = _dispatcher(controller);
      const raw = {'kind': 'delete_product', 'productId': 'p-1'};
      final digest = _TestIntent(
        'delete_product',
        {'productId': 'p-1'},
      ).intentDigest();

      final first = dispatcher.dispatch(
        raw,
        context: _context(),
        sourceContractId: _contractId,
      );
      expect(dispatcher.inFlightIntentDigests, {digest});

      gate.complete();
      await first;
      expect(dispatcher.inFlightIntentDigests, isEmpty);
    });

    test('the in-flight revision changes on every start and finish', () async {
      final gate = Completer<void>();
      final controller = _RecordingController(gate: gate);
      final dispatcher = _dispatcher(controller);

      expect(dispatcher.inFlightRevision.value, 0);

      final first = dispatcher.dispatch(
        {'kind': 'delete_product', 'productId': 'p-1'},
        context: _context(),
        sourceContractId: _contractId,
      );
      expect(dispatcher.inFlightRevision.value, 1);

      gate.complete();
      await first;
      expect(dispatcher.inFlightRevision.value, 2);
    });

    test('a typed controller failure is surfaced, not discarded', () async {
      final failure = AppFailure.network(message: 'offline');
      final controller = _RecordingController(failure: failure);
      final dispatcher = _dispatcher(controller);

      final outcome = await dispatcher.dispatch(
        {'kind': 'delete_product', 'productId': 'p-1'},
        context: _context(),
        sourceContractId: _contractId,
      );

      expect(outcome, isA<UiActionFailed>());
      expect((outcome as UiActionFailed).failure, same(failure));
    });

    test('a marker without the generated digest does not throw', () {
      final bare = _BareIntent();

      expect(intentDigestOf(bare), '$bare');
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

      expect(violations.single.path, '/lines[0]/sku');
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

  group('ZfaIntentCodecRegistry', () {
    test('registerAll, kinds, canDecode and unregister track the map', () {
      final registry = ZfaIntentCodecRegistry();
      expect(registry.kinds, isEmpty);

      registry.registerAll({
        'a': _deleteProductFromWire,
        'b': _deleteProductFromWire,
      });
      expect(registry.kinds, {'a', 'b'});
      expect(registry.canDecode('a'), isTrue);
      expect(registry.decoderFor('a'), isNotNull);

      registry.unregister('a');
      expect(registry.canDecode('a'), isFalse);
      expect(registry.kinds, {'b'});
      expect(registry.decoderFor('a'), isNull);
    });
  });

  group('UiActionDispatcher (review follow-ups)', () {
    test('intentDigestOf is the value-based default and names null', () {
      expect(intentDigestOf(null), 'null');
      expect(intentDigestOf('same'), intentDigestOf('same'));
      expect(intentDigestOf(7), intentDigestOf(7));
    });

    test('two different intents in flight are not falsely blocked', () async {
      final gate = Completer<void>();
      final controller = _RecordingController(gate: gate);
      final dispatcher = _dispatcher(controller);

      final first = dispatcher.dispatch(
        {'kind': 'delete_product', 'productId': 'p-1'},
        context: _context(),
        sourceContractId: _contractId,
      );
      final second = dispatcher.dispatch(
        {'kind': 'delete_product', 'productId': 'p-2'},
        context: _context(),
        sourceContractId: _contractId,
      );

      expect(controller.dispatches, hasLength(2));
      gate.complete();
      expect(await first, isA<UiActionDispatched>());
      expect(await second, isA<UiActionDispatched>());
    });

    test('isEnabled does not re-decode the same raw map and context', () {
      var decodes = 0;
      final dispatcher = UiActionDispatcher(
        codecs: ZfaIntentCodecRegistry()
          ..register('delete_product', (payload) {
            decodes++;
            return _deleteProductFromWire(payload);
          }),
        controller: _RecordingController(),
      );
      final raw = {'kind': 'delete_product', 'productId': 'p-1'};
      final context = _context();

      expect(dispatcher.isEnabled(raw, context), isTrue);
      expect(dispatcher.isEnabled(raw, context), isTrue);
      expect(decodes, 1);

      final other = UiActionContext(
        item: {...context.item, 'id': 'p-2'},
      );
      dispatcher.isEnabled(raw, other);
      expect(decodes, 2);
    });

    test('keeps every live preparation cached, not just the last', () {
      var decodes = 0;
      final dispatcher = UiActionDispatcher(
        codecs: ZfaIntentCodecRegistry()
          ..register('delete_product', (payload) {
            decodes++;
            return _deleteProductFromWire(payload);
          }),
        controller: _RecordingController(),
      );
      final rawA = {'kind': 'delete_product', 'productId': 'p-1'};
      final rawB = {'kind': 'delete_product', 'productId': 'p-2'};
      final contextA = _context();
      final contextB = UiActionContext(item: {...contextA.item, 'id': 'p-2'});

      dispatcher.isEnabled(rawA, contextA);
      dispatcher.isEnabled(rawB, contextB);
      dispatcher.isEnabled(rawA, contextA);
      dispatcher.isEnabled(rawB, contextB);

      expect(decodes, 2);
    });

    test('two equal intents made from different instances digest equal', () {
      final first = _IdentityIntent('delete_product', {'productId': 'p-1'});
      final second = _IdentityIntent('delete_product', {'productId': 'p-1'});

      expect(identical(first, second), isFalse);
      expect(
        intentDigestOf(first),
        ZorphyIntentDigest.compute('delete_product', {'productId': 'p-1'}),
      );
      expect(intentDigestOf(first), intentDigestOf(second));
    });

    test('10 interactive bindings evaluate once each per render pass', () {
      var decodes = 0;
      final dispatcher = UiActionDispatcher(
        codecs: ZfaIntentCodecRegistry()
          ..register('delete_product', (payload) {
            decodes++;
            return _deleteProductFromWire(payload);
          }),
        controller: _RecordingController(),
      );
      final raws = <Map<String, Object?>>[
        for (var i = 0; i < 10; i++)
          {'kind': 'delete_product', 'productId': 'p-$i'},
      ];
      final contexts = <UiActionContext>[
        for (var i = 0; i < 10; i++) UiActionContext(item: {'id': 'p-$i'}),
      ];

      dispatcher.beginFrame();
      // Interleave the per-node asks (enabled, then spinner/violations): a
      // cache with fewer slots than bindings re-decodes the evicted ones.
      for (var i = 0; i < 10; i++) {
        expect(dispatcher.isEnabled(raws[i], contexts[i]), isTrue);
      }
      for (var i = 0; i < 10; i++) {
        expect(dispatcher.intentFor(raws[i], contexts[i]), isNotNull);
      }

      expect(decodes, 10);
    });

    test('a new render pass starts with no preparations', () {
      var decodes = 0;
      final dispatcher = UiActionDispatcher(
        codecs: ZfaIntentCodecRegistry()
          ..register('delete_product', (payload) {
            decodes++;
            return _deleteProductFromWire(payload);
          }),
        controller: _RecordingController(),
      );
      final raw = {'kind': 'delete_product', 'productId': 'p-1'};
      final context = _context();

      dispatcher.isEnabled(raw, context);
      dispatcher.isEnabled(raw, context);
      expect(decodes, 1);

      dispatcher.beginFrame();
      dispatcher.isEnabled(raw, context);
      expect(decodes, 2);
    });
  });

  group('UiActionDispatcher.dispose', () {
    test('dispose() is idempotent: a second call does not throw', () {
      final dispatcher = _dispatcher(_RecordingController());

      dispatcher.dispose();

      expect(dispatcher.dispose, returnsNormally);
    });

    test('dispose() releases the in-flight revision signal once created', () {
      final dispatcher = _dispatcher(_RecordingController());
      // Touch the getter so the lazy signal is created before disposing.
      final revision = dispatcher.inFlightRevision;
      expect(revision.value, 0);

      dispatcher.dispose();

      // The released signal must no longer be readable or writable...
      expect(() => revision.value, throwsStateError);
      // ...and the getter hands back a fresh, usable signal afterwards.
      final fresh = dispatcher.inFlightRevision;
      expect(fresh, isNot(same(revision)));
      expect(fresh.value, 0);
    });

    test(
      'dispose() clears in-flight pending and lets a running dispatch settle',
      () async {
        final gate = Completer<void>();
        final controller = _RecordingController(gate: gate);
        final dispatcher = _dispatcher(controller);
        final raw = {'kind': 'delete_product', 'productId': 'p-1'};
        final context = _context();

        final pending = dispatcher.dispatch(
          raw,
          context: context,
          sourceContractId: _contractId,
        );
        final intent = dispatcher.intentFor(raw, context);
        if (intent == null) {
          fail('intentFor returned null for a resolvable action');
        }
        expect(
          dispatcher.isInFlight(intent),
          isTrue,
        ); // in flight: still pending

        dispatcher.dispose();

        // The pending entry is gone the moment dispose runs, even though the
        // underlying dispatch has not settled yet.
        expect(dispatcher.isInFlight(intent), isFalse);

        gate.complete();
        expect(await pending, isA<UiActionDispatched>());
        expect(dispatcher.inFlightIntentDigests, isEmpty);
      },
    );
  });
}
