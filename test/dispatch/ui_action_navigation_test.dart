// ZUI-33-02: declarative navigation through the host's ZfaNavigationPort.
//
// Every assertion runs on the dispatch surface: a wire-safe `navigate` intent
// reaches the port by name with String parameters, a missing port is a typed
// BoundaryViolationFailure outcome (never a throw), and a malformed payload is
// rejected with FieldViolations before anything navigates.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/dispatch/ui_action_dispatcher.dart';
import 'package:zuraffa_ui/src/dispatch/ui_action_template.dart';

const String _contractId = 'layout.scaffold.bottom_nav';

/// One recorded port call, so a test can assert the exact wire-safe inputs.
final class _NavCall {
  const _NavCall(
    this.method,
    this.name,
    this.pathParameters,
    this.queryParameters,
  );

  final String method;
  final String? name;
  final Map<String, String> pathParameters;
  final Map<String, String> queryParameters;

  @override
  String toString() =>
      '_NavCall($method, $name, $pathParameters, $queryParameters)';
}

/// A [ZfaNavigationPort] that records calls and optionally refuses them.
final class _RecordingNavigation implements ZfaNavigationPort {
  _RecordingNavigation({this.failure, this.gate});

  /// When set, every call answers an [Err] carrying this failure.
  final AppFailure? failure;

  /// When set, a call records itself and then waits for the gate, so a test
  /// can observe the dispatcher while the navigation is in flight.
  final Completer<void>? gate;

  final List<_NavCall> calls = <_NavCall>[];

  bool disposed = false;

  @override
  ZfaRouteState get currentState => ZfaRouteState.fromTrusted(
    location: '/',
    path: '/',
    matchedLocation: '/',
  );

  @override
  List<ZfaRouteState> get windowStates => <ZfaRouteState>[currentState];

  @override
  Stream<ZfaRouteState> get stateStream => const Stream<ZfaRouteState>.empty();

  Future<Result<void, AppFailure>> _answer(
    String method,
    String? name,
    Map<String, String> pathParameters,
    Map<String, String> queryParameters,
  ) async {
    calls.add(_NavCall(method, name, pathParameters, queryParameters));
    final gate = this.gate;
    if (gate != null) await gate.future;
    final failure = this.failure;
    if (failure != null) return Result<void, AppFailure>.err(failure);
    return const Result<void, AppFailure>.ok(null);
  }

  @override
  Future<Result<void, AppFailure>> goNamed(
    String name, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required ZfaContext context,
  }) => _answer('go', name, pathParameters, queryParameters);

  @override
  Future<Result<void, AppFailure>> goNamedScoped(
    String name, {
    String windowId = 'main',
    String? tabId,
    String? profileId,
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required ZfaContext context,
  }) => _answer('go', name, pathParameters, queryParameters);

  @override
  Future<Result<void, AppFailure>> openDeepLink(
    Uri uri, {
    required ZfaContext context,
  }) => _answer(
    'deepLink',
    uri.toString(),
    const <String, String>{},
    const <String, String>{},
  );

  @override
  Future<Result<void, AppFailure>> pushNamed(
    String name, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required ZfaContext context,
  }) => _answer('push', name, pathParameters, queryParameters);

  @override
  Future<Result<void, AppFailure>> replaceNamed(
    String name, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required ZfaContext context,
  }) => _answer('replace', name, pathParameters, queryParameters);

  @override
  Future<Result<void, AppFailure>> pop(ZfaContext context) =>
      _answer('pop', null, const <String, String>{}, const <String, String>{});

  @override
  Future<void> dispose() async {
    disposed = true;
  }
}

/// A controller that must never run for a navigation action.
final class _NeverController
    extends ZfaController<Object, ZorphyIntentBase, Object> {
  _NeverController() : _state = ZfaSignal<Object>(Object(), Object());

  final ZfaSignal<Object> _state;

  @override
  ZfaSignal<Object> get state => _state;

  @override
  Future<Result<Object?, AppFailure>> dispatch(
    ZorphyIntentBase intent,
    ZfaContext ctx,
  ) async => throw StateError('a navigation intent reached the controller');

  @override
  void dispose() {}
}

UiActionDispatcher _dispatcher() => UiActionDispatcher(
  codecs: ZfaIntentCodecRegistry(),
  controller: _NeverController(),
);

const UiActionContext _context = UiActionContext(
  item: <String, Object?>{'id': 'p-1'},
  param: <String, Object?>{'sku': 'SKU-9'},
);

void main() {
  group('UiActionDispatcher navigation', () {
    test('defaults to goNamed with wire-safe parameters', () async {
      final navigation = _RecordingNavigation();

      final outcome = await _dispatcher().dispatch(
        <String, Object?>{
          'kind': 'navigate',
          'name': 'product',
          'pathParameters': <String, Object?>{'id': r'${item.id}'},
          'queryParameters': <String, Object?>{'tab': 'info'},
        },
        context: _context,
        sourceContractId: _contractId,
        navigation: navigation,
      );

      expect(outcome, isA<UiActionNavigated>());
      final navigated = outcome as UiActionNavigated;
      expect(navigated.mode, 'go');
      expect(navigated.name, 'product');
      final call = navigation.calls.single;
      expect(call.method, 'go');
      expect(call.name, 'product');
      expect(call.pathParameters, <String, String>{'id': 'p-1'});
      expect(call.queryParameters, <String, String>{'tab': 'info'});
    });

    test('push, replace and pop reach their port methods', () async {
      final navigation = _RecordingNavigation();
      final dispatcher = _dispatcher();

      for (final mode in <String>['push', 'replace']) {
        await dispatcher.dispatch(
          <String, Object?>{'kind': 'navigate', 'mode': mode, 'name': 'cart'},
          context: _context,
          sourceContractId: _contractId,
          navigation: navigation,
        );
      }
      await dispatcher.dispatch(
        <String, Object?>{'kind': 'navigate', 'mode': 'pop'},
        context: _context,
        sourceContractId: _contractId,
        navigation: navigation,
      );

      expect(navigation.calls.map((call) => call.method), <String>[
        'push',
        'replace',
        'pop',
      ]);
      expect(navigation.calls.last.name, isNull);
    });

    test('a missing port is a BoundaryViolationFailure outcome', () async {
      final outcome = await _dispatcher().dispatch(
        <String, Object?>{'kind': 'navigate', 'name': 'product'},
        context: _context,
        sourceContractId: _contractId,
      );

      expect(outcome, isA<UiActionNavigationFailed>());
      final failed = outcome as UiActionNavigationFailed;
      expect(failed.mode, 'go');
      expect(failed.name, 'product');
      expect(failed.failure, isA<BoundaryViolationFailure>());
      final violation = failed.failure as BoundaryViolationFailure;
      expect(violation.code, 'navigation_unavailable');
      expect(violation.violations.single.path, '/navigation');
      expect(violation.violations.single.expected, 'ZfaNavigationPort');
    });

    test('a router refusal is surfaced with the router failure', () async {
      final refusal = AppFailure.network(message: 'route not found');
      final navigation = _RecordingNavigation(failure: refusal);

      final outcome = await _dispatcher().dispatch(
        <String, Object?>{'kind': 'navigate', 'mode': 'push', 'name': 'nope'},
        context: _context,
        sourceContractId: _contractId,
        navigation: navigation,
      );

      expect(outcome, isA<UiActionNavigationFailed>());
      final failed = outcome as UiActionNavigationFailed;
      expect(failed.failure, same(refusal));
    });

    test('a malformed payload is rejected before navigating', () async {
      final navigation = _RecordingNavigation();
      final dispatcher = _dispatcher();

      Future<List<FieldViolation>> violationsOf(
        Map<String, Object?> raw,
      ) async {
        final outcome = await dispatcher.dispatch(
          raw,
          context: _context,
          sourceContractId: _contractId,
          navigation: navigation,
        );
        expect(outcome, isA<UiActionRejected>());
        return (outcome as UiActionRejected).violations;
      }

      final missingName = await violationsOf(<String, Object?>{
        'kind': 'navigate',
      });
      expect(missingName.single.path, '/name');
      expect(missingName.single.code, 'invalid_navigation_name');

      final badMode = await violationsOf(<String, Object?>{
        'kind': 'navigate',
        'mode': 'teleport',
        'name': 'x',
      });
      expect(badMode.single.path, '/mode');
      expect(badMode.single.code, 'invalid_navigation_mode');

      final badParams = await violationsOf(<String, Object?>{
        'kind': 'navigate',
        'name': 'x',
        'pathParameters': <String, Object?>{
          'tags': <String>['a'],
        },
        'queryParameters': <String, Object?>{'filter': <String, Object?>{}},
      });
      expect(
        badParams.map((violation) => violation.path),
        <String>['/pathParameters/tags', '/queryParameters/filter'],
      );
      expect(
        badParams.every(
          (violation) => violation.code == 'invalid_navigation_parameters',
        ),
        isTrue,
      );
      expect(navigation.calls, isEmpty);
    });

    test('scalar parameters are stringified at the boundary', () async {
      final navigation = _RecordingNavigation();

      final outcome = await _dispatcher().dispatch(
        <String, Object?>{
          'kind': 'navigate',
          'name': 'product',
          'pathParameters': <String, Object?>{'id': 7},
          'queryParameters': <String, Object?>{'page': 2, 'tab': true},
        },
        context: _context,
        sourceContractId: _contractId,
        navigation: navigation,
      );

      expect(outcome, isA<UiActionNavigated>());
      final call = navigation.calls.single;
      expect(call.pathParameters, <String, String>{'id': '7'});
      expect(call.queryParameters, <String, String>{
        'page': '2',
        'tab': 'true',
      });
    });

    test('a duplicate navigation while in flight is blocked', () async {
      final gate = Completer<void>();
      final navigation = _RecordingNavigation(gate: gate);
      final dispatcher = _dispatcher();
      const raw = <String, Object?>{
        'kind': 'navigate',
        'mode': 'push',
        'name': 'cart',
      };

      final first = dispatcher.dispatch(
        raw,
        context: _context,
        sourceContractId: _contractId,
        navigation: navigation,
      );
      // A separately built template with the same value digest.
      final second = await dispatcher.dispatch(
        Map<String, Object?>.of(raw),
        context: _context,
        sourceContractId: _contractId,
        navigation: navigation,
      );

      expect(second, isA<UiActionNavigationBlockedInFlight>());
      expect(
        (second as UiActionNavigationBlockedInFlight).mode,
        'push',
      );
      expect(navigation.calls, hasLength(1));
      expect(dispatcher.isEnabled(raw, _context), isFalse);

      gate.complete();
      expect(await first, isA<UiActionNavigated>());
      expect(dispatcher.isEnabled(raw, _context), isTrue);
    });

    test('a navigation action stays enabled without a port', () {
      final dispatcher = _dispatcher();
      const raw = <String, Object?>{'kind': 'navigate', 'name': 'product'};

      expect(dispatcher.isEnabled(raw, _context), isTrue);
      expect(dispatcher.violationsFor(raw, _context), isEmpty);
      expect(dispatcher.intentFor(raw, _context), isNull);
    });

    test('a registered codec never sees the reserved kind', () async {
      var decodes = 0;
      final navigation = _RecordingNavigation();
      final dispatcher = UiActionDispatcher(
        codecs: ZfaIntentCodecRegistry()
          ..register('navigate', (_) {
            decodes++;
            return const BoundaryErr<ZorphyIntentBase>(
              targetType: 'ZorphyIntentBase',
              violations: <FieldViolation>[],
            );
          }),
        controller: _NeverController(),
      );

      final outcome = await dispatcher.dispatch(
        <String, Object?>{'kind': 'navigate', 'name': 'product'},
        context: _context,
        sourceContractId: _contractId,
        navigation: navigation,
      );

      expect(outcome, isA<UiActionNavigated>());
      expect(decodes, 0);
    });
  });
}
