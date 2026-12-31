// ZUI-013: the v8 async-boundary and native-slot renderers.
//
// Every assertion runs on the rendered surface: an AsyncSlice binding drives
// loading -> ready -> failed transitions (plus the refresh indicator and the
// retry affordance), a registered slot mounts the host's native widget with
// its typed params and contract id, and an unregistered slot renders the
// diagnosed fallback instead of crashing.
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/boundary/ui_screen_boundary_parser.dart';
import 'package:zuraffa_ui/src/components/progress.dart';
import 'package:zuraffa_ui/src/dispatch/ui_action_dispatcher.dart';
import 'package:zuraffa_ui/src/registry/zfa_widget_registry.dart';
import 'package:zuraffa_ui/src/theme/data.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';
import 'package:zuraffa_ui/src/widgets/async_slot/slot_node_builder.dart';
import 'package:zuraffa_ui/src/widgets/ui_screen_renderer.dart';

final class _Owner {}

final class _TestController
    extends ZfaController<Object, ZorphyIntentBase, Object> {
  _TestController() : _state = ZfaSignal<Object>(Object(), Object());

  final ZfaSignal<Object> _state;

  @override
  ZfaSignal<Object> get state => _state;

  @override
  Future<Result<Object?, AppFailure>> dispatch(
    ZorphyIntentBase intent,
    ZfaContext ctx,
  ) async => throw UnimplementedError();

  @override
  void dispose() {}
}

final class _ReloadIntent implements ZorphyIntentBase {
  const _ReloadIntent();

  String intentDigest() => 'reload';
}

final class _RecordingIntentController
    extends ZfaController<Object, ZorphyIntentBase, Object> {
  _RecordingIntentController() : _state = ZfaSignal<Object>(Object(), 0);

  final ZfaSignal<Object> _state;

  final List<ZorphyIntentBase> dispatched = <ZorphyIntentBase>[];

  @override
  ZfaSignal<Object> get state => _state;

  @override
  Future<Result<Object?, AppFailure>> dispatch(
    ZorphyIntentBase intent,
    ZfaContext ctx,
  ) async {
    dispatched.add(intent);
    return const Result<Object?, AppFailure>.ok(null);
  }

  @override
  void dispose() {}
}

/// A controller whose dispatch fails for every intent — drives the retry
/// affordance's `UiActionFailed` path (the current code only surfaces
/// `UiActionRejected`).
final class _FailingRecordingController
    extends ZfaController<Object, ZorphyIntentBase, Object> {
  _FailingRecordingController() : _state = ZfaSignal<Object>(Object(), 0);

  final ZfaSignal<Object> _state;

  final List<ZorphyIntentBase> dispatched = <ZorphyIntentBase>[];

  @override
  ZfaSignal<Object> get state => _state;

  @override
  Future<Result<Object?, AppFailure>> dispatch(
    ZorphyIntentBase intent,
    ZfaContext ctx,
  ) async {
    dispatched.add(intent);
    return Result<Object?, AppFailure>.err(
      AppFailure.network(message: 'reload failed'),
    );
  }

  @override
  void dispose() {}
}

ZfaIntentDecoder _reloadDecoder = (payload) {
  if (payload['kind'] != 'reload') {
    return BoundaryErr<ZorphyIntentBase>(
      targetType: 'ZorphyIntentBase',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/kind',
          expected: 'reload',
          actual: '${payload['kind']}',
        ),
      ],
    );
  }
  return const BoundaryOk<ZorphyIntentBase>(_ReloadIntent());
};

DisplayUiNode _text(String contractId, String text) =>
    ZfaTextNode.fromTrusted(contractId: contractId, text: text);

AsyncBoundaryUiNode _asyncBoundary({
  String bind = 'domain:/listIds',
  UiNode? loadingNode,
  UiNode? errorNode,
  UiNode? contentNode,
  Map<String, Object?>? retryIntent,
}) => AsyncBoundaryUiNode.fromTrusted(
  contractId: 'async.products',
  bind: bind,
  loadingNode: loadingNode ?? _text('async.loading', 'loading'),
  errorNode: errorNode,
  contentNode: contentNode ?? _text('async.content', 'content'),
  retryIntent: retryIntent,
);

UiScreenDocument _document(UiNode root) => UiScreenDocument.fromTrusted(
  screenId: 'home',
  title: 'Home',
  schemaVersion: 1,
  root: root,
  initialLocalParams: const <String, Object?>{},
);

void main() {
  late ZfaStore store;
  late ZfaDomainState domainState;
  late ZfaBindingResolver resolver;
  late ZfaSignal<Object?> listIds;
  late ZfaWidgetRegistry registry;
  late _Owner owner;

  setUp(() {
    store = ZfaStore(
      registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
        UiScreenDocument.descriptor,
      ]),
    );
    owner = _Owner();
    domainState = ZfaDomainState();
    listIds = ZfaSignal<Object?>(owner, const AsyncSlice<Object?>.loading());
    domainState.register('/listIds', listIds);
    resolver = ZfaBindingResolver(
      owner: owner,
      store: store,
      domainState: domainState,
    );
    registry = ZfaWidgetRegistry.defaultRegistry();
  });

  Future<void> pump(
    WidgetTester tester,
    UiNode root, {
    UiActionDispatcher? actions,
  }) async {
    await tester.pumpWidget(
      ShadTheme(
        data: ShadThemeData(),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(),
            child: UiScreenRenderer.fromDocument(
              _document(root),
              controller: _TestController(),
              store: store,
              registry: registry,
              resolver: resolver,
              actions: actions,
            ),
          ),
        ),
      ),
    );
  }

  group('AsyncBoundaryUiNode wire contract', () {
    test('round-trips its bind, templates and retry intent', () {
      final node = _asyncBoundary(
        errorNode: _text('async.error', 'failed'),
        retryIntent: const <String, Object?>{'kind': 'reload'},
      );

      final decoded = UiNode.fromWire(node.toWire());

      expect(decoded.isOk, isTrue, reason: '${node.toWire()}');
      expect(decoded.valueOrNull, node);
      expect(decoded.valueOrNull, isA<AsyncBoundaryUiNode>());
      final boundary = decoded.valueOrNull! as AsyncBoundaryUiNode;
      expect(boundary.bind, 'domain:/listIds');
      expect(boundary.contentNode, _text('async.content', 'content'));
      expect(boundary.retryIntent, <String, Object?>{'kind': 'reload'});
      expect(node.toWire()['nodeType'], 'async_boundary_ui_node');
    });

    test('the boundary parser walks the async templates', () {
      final document = _document(
        AsyncBoundaryUiNode.fromTrusted(
          contractId: 'async.root',
          bind: 'domain:/listIds',
          loadingNode: _text('dup.contract', 'loading'),
          contentNode: _text('dup.contract', 'content'),
        ),
      );

      final result = const UiScreenBoundaryParser().parse(document.toWire());

      // Pin the walk being tested: the failure must be the duplicate the
      // template traversal found (loadingNode is visited first, so the
      // duplicate is reported on contentNode), not any parse failure.
      expect(result, isA<BoundaryErr<UiScreenDocument>>());
      final violations = (result as BoundaryErr<UiScreenDocument>).violations;
      expect(violations, hasLength(1));
      expect(violations.single.code, 'duplicate_contract_id');
      expect(violations.single.path, '/root/contentNode/contractId');
    });

    test('the boundary parser accepts a well-formed async document', () {
      final document = _document(_asyncBoundary());
      final result = const UiScreenBoundaryParser().parse(document.toWire());

      expect(result.isOk, isTrue);
    });

    test('rejects a mistyped bind at the boundary', () {
      final wire = _asyncBoundary().toWire()..['bind'] = 7;

      final decoded = UiNode.fromWire(wire);

      expect(decoded.isOk, isFalse);
    });
  });

  group('ZfaAsyncBoundaryNode', () {
    testWidgets('switches loading -> ready -> failed from the AsyncSlice', (
      tester,
    ) async {
      await pump(
        tester,
        _asyncBoundary(
          errorNode: _text('async.error', 'failed'),
        ),
      );

      expect(find.text('loading'), findsOneWidget);

      listIds.value = const AsyncSlice<Object?>.ready(
        data: <Object?>[1, 2],
        // AsyncSlice.ready requires isRefreshing; the redirect target
        // defaults it, so avoid_redundant_argument_values misfires here.
        // ignore: avoid_redundant_argument_values
        isRefreshing: false,
      );
      await tester.pump();

      expect(find.text('content'), findsOneWidget);
      expect(find.text('loading'), findsNothing);

      listIds.value = AsyncSlice<Object?>.failed(
        failure: AppFailure.network(message: 'offline'),
      );
      await tester.pump();

      expect(find.text('failed'), findsOneWidget);
      expect(find.text('content'), findsNothing);
    });

    testWidgets('idle renders the loading template', (tester) async {
      listIds.value = const AsyncSlice<Object?>.idle();

      await pump(tester, _asyncBoundary());

      expect(find.text('loading'), findsOneWidget);
    });

    testWidgets('shows the top refresh indicator while isRefreshing', (
      tester,
    ) async {
      listIds.value = const AsyncSlice<Object?>.ready(
        data: <Object?>[1],
        // AsyncSlice.ready requires isRefreshing; the redirect target
        // defaults it, so avoid_redundant_argument_values misfires here.
        // ignore: avoid_redundant_argument_values
        isRefreshing: false,
      );
      await pump(tester, _asyncBoundary());

      expect(find.byType(ShadProgress), findsNothing);

      listIds.value = const AsyncSlice<Object?>.ready(
        data: <Object?>[1],
        isRefreshing: true,
      );
      await tester.pump();

      expect(find.byType(ShadProgress), findsOneWidget);
      expect(find.text('content'), findsOneWidget);
    });

    testWidgets('a missing domain slice renders a diagnosed error', (
      tester,
    ) async {
      await pump(tester, _asyncBoundary(bind: 'domain:/missing'));

      expect(find.textContaining('no domain slice registered'), findsOneWidget);
    });

    testWidgets('the default error card retries through the dispatcher', (
      tester,
    ) async {
      final controller = _RecordingIntentController();
      final dispatcher = UiActionDispatcher(
        codecs: ZfaIntentCodecRegistry(
          decoders: <String, ZfaIntentDecoder>{'reload': _reloadDecoder},
        ),
        controller: controller,
      );
      listIds.value = AsyncSlice<Object?>.failed(
        failure: AppFailure.network(message: 'offline'),
      );

      await pump(
        tester,
        _asyncBoundary(retryIntent: const <String, Object?>{'kind': 'reload'}),
        actions: dispatcher,
      );

      expect(find.textContaining('offline'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      await tester.pump();

      expect(controller.dispatched, hasLength(1));
      expect(controller.dispatched.single, isA<_ReloadIntent>());
    });

    testWidgets('the retry affordance surfaces a rejected dispatch', (
      tester,
    ) async {
      final controller = _RecordingIntentController();
      final dispatcher = UiActionDispatcher(
        // No decoder for `reload`: the retry intent is rejected at the
        // boundary and its violations must be shown, not dropped.
        codecs: ZfaIntentCodecRegistry(),
        controller: controller,
      );
      listIds.value = AsyncSlice<Object?>.failed(
        failure: AppFailure.network(message: 'offline'),
      );

      await pump(
        tester,
        _asyncBoundary(retryIntent: const <String, Object?>{'kind': 'reload'}),
        actions: dispatcher,
      );

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(controller.dispatched, isEmpty);
      expect(find.textContaining('/kind'), findsOneWidget);
    });

    testWidgets('the retry affordance surfaces a failed dispatch', (
      tester,
    ) async {
      final controller = _FailingRecordingController();
      final dispatcher = UiActionDispatcher(
        codecs: ZfaIntentCodecRegistry(
          decoders: <String, ZfaIntentDecoder>{'reload': _reloadDecoder},
        ),
        controller: controller,
      );
      listIds.value = AsyncSlice<Object?>.failed(
        failure: AppFailure.network(message: 'offline'),
      );

      await pump(
        tester,
        _asyncBoundary(retryIntent: const <String, Object?>{'kind': 'reload'}),
        actions: dispatcher,
      );

      await tester.tap(find.text('Retry'));
      await tester.pump();

      expect(controller.dispatched, hasLength(1));
      expect(find.textContaining('reload failed'), findsOneWidget);
    });
  });

  group('SlotUiNode and ZfaSlotNode', () {
    test('round-trips typed slot params', () {
      final node = SlotUiNode.fromTrusted(
        contractId: 'slot.webview',
        slotName: 'zikzak.webview',
        slotParams: <String, Object?>{
          'url': 'https://example.com',
          'height': 320,
        },
      );

      final decoded = UiNode.fromWire(node.toWire());

      expect(decoded.isOk, isTrue, reason: '${node.toWire()}');
      expect(decoded.valueOrNull, node);
      final slot = decoded.valueOrNull! as SlotUiNode;
      expect(slot.slotParams, <String, Object?>{
        'url': 'https://example.com',
        'height': 320,
      });
      expect(slot.stringParam('url'), 'https://example.com');
      expect(slot.doubleParam('height'), 320);
      expect(slot.stringParam('missing'), isNull);
    });

    testWidgets('mounts the registered native slot with params and contract', (
      tester,
    ) async {
      Map<String, Object?>? receivedParams;
      String? receivedContract;
      registry.registerSlot('zikzak.webview', (context, node) {
        receivedParams = node.slotParams;
        receivedContract = node.contractId;
        return Text('webview:${node.stringParam('url')}');
      });

      await pump(
        tester,
        SlotUiNode.fromTrusted(
          contractId: 'slot.webview',
          slotName: 'zikzak.webview',
          slotParams: <String, Object?>{'url': 'https://example.com'},
        ),
      );

      expect(find.text('webview:https://example.com'), findsOneWidget);
      expect(receivedParams, <String, Object?>{
        'url': 'https://example.com',
      });
      expect(receivedContract, 'slot.webview');
    });

    testWidgets('an unregistered slot renders the diagnosed fallback', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      try {
        await pump(
          tester,
          SlotUiNode.fromTrusted(
            contractId: 'slot.missing',
            slotName: 'not.registered',
            slotParams: <String, Object?>{'url': 'https://example.com'},
          ),
        );

        expect(find.byType(ZfaUnknownSlot), findsOneWidget);
        expect(find.textContaining('Unknown native slot'), findsOneWidget);
        expect(
          find.bySemanticsLabel(RegExp('Unknown native slot')),
          findsOneWidget,
        );
      } finally {
        semantics.dispose();
      }
    });
  });

  test('the async/slot builders are reflection-free', () {
    for (final path in <String>[
      'lib/src/widgets/async_slot/async_boundary_node_builder.dart',
      'lib/src/widgets/async_slot/slot_node_builder.dart',
    ]) {
      final source = File(path).readAsStringSync();
      expect(source.contains('dart:mirrors'), isFalse, reason: path);
      expect(source.contains('noSuchMethod'), isFalse, reason: path);
      expect(source.contains('dart:ffi'), isFalse, reason: path);
    }
  });
}
