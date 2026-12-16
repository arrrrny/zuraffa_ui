// The render context is one value in the app's scope stack, not a parallel
// mechanism: a renderer resolves the runtime container and the navigation
// port from ZfaScope, mounts the context it renders with through ZfaScope,
// and an explicit constructor argument still wins over the ambient scope.
// The runtime container can also be the source of the store a context reads.
// Aligns UiRenderContext with zuraffa_flutter's ZfaScope bridge (issue #186).
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/components/button.dart';
import 'package:zuraffa_ui/src/dispatch/ui_action_dispatcher.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';
import 'package:zuraffa_ui/src/registry/zfa_widget_registry.dart';
import 'package:zuraffa_ui/src/theme/data.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';
import 'package:zuraffa_ui/src/widgets/ui_screen_renderer.dart';

/// The smallest real controller: navigation never reaches it.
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
  ) async => throw StateError('a navigation intent reached the controller');

  @override
  void dispose() {}
}

/// A [ZfaNavigationPort] that records every named navigation.
final class _RecordingNavigation implements ZfaNavigationPort {
  final List<({String method, String? name})> calls = [];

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

  Future<Result<void, AppFailure>> _record(String method, String? name) async {
    calls.add((method: method, name: name));
    return const Result<void, AppFailure>.ok(null);
  }

  @override
  Future<Result<void, AppFailure>> goNamed(
    String name, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required ZfaContext context,
  }) => _record('go', name);

  @override
  Future<Result<void, AppFailure>> pushNamed(
    String name, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required ZfaContext context,
  }) => _record('push', name);

  @override
  Future<Result<void, AppFailure>> replaceNamed(
    String name, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required ZfaContext context,
  }) => _record('replace', name);

  @override
  Future<Result<void, AppFailure>> goNamedScoped(
    String name, {
    String windowId = 'main',
    String? tabId,
    String? profileId,
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required ZfaContext context,
  }) => _record('goScoped', name);

  @override
  Future<Result<void, AppFailure>> openDeepLink(
    Uri uri, {
    required ZfaContext context,
  }) => _record('deepLink', uri.toString());

  @override
  Future<Result<void, AppFailure>> pop(ZfaContext context) =>
      _record('pop', null);

  @override
  Future<void> dispose() async {}
}

ZfaStore _store() => ZfaStore(registry: ZfaTypeRegistry());

ZfaContainer _container() => ZfaContainer(
  registry: ZfaTypeRegistry(),
  store: null,
  outboxStorage: InMemoryOutboxStorage(),
  reactionBus: ZfaReactionBus(),
);

/// A container whose registry knows one type, so [ZfaContainer.requireStore]
/// resolves instead of refusing a pre-bootstrap container.
ZfaContainer _containerFor(ZfaStore store) => ZfaContainer(
  registry: ZfaTypeRegistry()..register(UiScreenDocument.descriptor),
  store: store,
  outboxStorage: InMemoryOutboxStorage(),
  reactionBus: ZfaReactionBus(),
);

UiRenderContext _context({
  ZfaContainer? runtime,
  ZfaNavigationPort? navigation,
}) => UiRenderContext(
  controller: _TestController(),
  store: _store(),
  registry: ZfaWidgetRegistry.defaultRegistry(),
  navigation: navigation,
  runtime: runtime,
);

UiScreenDocument _document() => UiScreenDocument.fromTrusted(
  screenId: 'home',
  title: 'Home',
  schemaVersion: 1,
  root: InteractiveUiNode.fromTrusted(
    contractId: 'interactive.button',
    enabled: true,
    interactiveType: 'button',
    label: 'Go',
    onTapIntent: <String, Object?>{
      'kind': 'navigate',
      'name': 'product',
      'pathParameters': <String, Object?>{'id': 'p-1'},
    },
  ),
  initialLocalParams: const <String, Object?>{},
);

UiScreenDocument _textDocument() => UiScreenDocument.fromTrusted(
  screenId: 'home',
  title: 'Home',
  schemaVersion: 1,
  root: const ZfaTextNode.fromTrusted(
    contractId: 'display.title',
    text: 'Hello',
  ),
  initialLocalParams: const <String, Object?>{},
);

UiActionDispatcher _dispatcher() => UiActionDispatcher(
  codecs: ZfaIntentCodecRegistry(),
  controller: _TestController(),
);

Widget _harness(Widget child) => ShadTheme(
  data: ShadThemeData(),
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: MediaQuery(
      data: const MediaQueryData(size: Size(400, 600)),
      child: Overlay(
        initialEntries: <OverlayEntry>[
          OverlayEntry(builder: (context) => child),
        ],
      ),
    ),
  ),
);

Future<void> _tapGo(WidgetTester tester) async {
  await tester.tap(find.byType(ShadButton));
  await tester.pump();
}

void main() {
  group('UiRenderContext rides ZfaScope', () {
    testWidgets('mount exposes the context to the subtree', (tester) async {
      final context = _context();
      UiRenderContext? seen;
      await tester.pumpWidget(
        context.mount(
          Builder(
            builder: (buildContext) {
              seen = UiRenderContext.maybeOf(buildContext);
              return const SizedBox();
            },
          ),
        ),
      );

      expect(seen, same(context));
    });

    testWidgets('maybeOf answers null outside a scope', (tester) async {
      UiRenderContext? seen;
      await tester.pumpWidget(
        Builder(
          builder: (buildContext) {
            seen = UiRenderContext.maybeOf(buildContext);
            return const SizedBox();
          },
        ),
      );

      expect(seen, isNull);
    });

    testWidgets('of throws outside a scope', (tester) async {
      await tester.pumpWidget(
        Builder(
          builder: (buildContext) {
            expect(() => UiRenderContext.of(buildContext), throwsFlutterError);
            return const SizedBox();
          },
        ),
      );
    });
  });

  group('the render context reads the runtime scope', () {
    testWidgets('ZfaScope<ZfaContainer> reaches UiRenderContext.runtime', (
      tester,
    ) async {
      final container = _container();
      await tester.pumpWidget(
        _harness(
          ZfaScope<ZfaContainer>(
            value: container,
            child: UiScreenRenderer.fromDocument(
              _document(),
              controller: _TestController(),
              store: _store(),
            ),
          ),
        ),
      );

      final scope = tester.widget<ZfaScope<UiRenderContext>>(
        find.byType(ZfaScope<UiRenderContext>),
      );
      expect(scope.value.runtime, same(container));
    });
  });

  group('the render context reads the navigation scope', () {
    testWidgets('fromDocument navigates through ZfaScope<ZfaNavigationPort>', (
      tester,
    ) async {
      final navigation = _RecordingNavigation();
      await tester.pumpWidget(
        _harness(
          ZfaScope<ZfaNavigationPort>(
            value: navigation,
            child: UiScreenRenderer.fromDocument(
              _document(),
              controller: _TestController(),
              store: _store(),
              actions: _dispatcher(),
            ),
          ),
        ),
      );

      await _tapGo(tester);

      expect(navigation.calls.single.name, 'product');
    });

    testWidgets('live navigates through ZfaScope<ZfaNavigationPort>', (
      tester,
    ) async {
      final navigation = _RecordingNavigation();
      final store = _store()..upsert(UiScreenDocument.descriptor, _document());
      await tester.pumpWidget(
        _harness(
          ZfaScope<ZfaNavigationPort>(
            value: navigation,
            child: UiScreenRenderer.live(
              screenId: 'home',
              controller: _TestController(),
              store: store,
              actions: _dispatcher(),
            ),
          ),
        ),
      );
      await tester.pump();

      await _tapGo(tester);

      expect(navigation.calls.single.name, 'product');
    });

    testWidgets('an explicit port wins over the scope', (tester) async {
      final scoped = _RecordingNavigation();
      final explicit = _RecordingNavigation();
      await tester.pumpWidget(
        _harness(
          ZfaScope<ZfaNavigationPort>(
            value: scoped,
            child: UiScreenRenderer.fromDocument(
              _document(),
              controller: _TestController(),
              store: _store(),
              actions: _dispatcher(),
              navigation: explicit,
            ),
          ),
        ),
      );

      await _tapGo(tester);

      expect(scoped.calls, isEmpty);
      expect(explicit.calls.single.name, 'product');
    });
  });

  group('UiRenderContext through ZfaScope', () {
    testWidgets('maybeOf is null outside a scope and of reports the miss', (
      tester,
    ) async {
      await tester.pumpWidget(
        _harness(
          Builder(
            builder: (context) {
              expect(UiRenderContext.maybeOf(context), isNull);
              expect(() => UiRenderContext.of(context), throwsFlutterError);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
    });

    testWidgets('the renderer mounts the context it renders with', (
      tester,
    ) async {
      UiRenderContext? mounted;
      final store = _store();
      final registry = ZfaWidgetRegistry()
        ..register<ZfaTextNode>(
          (context, node) => Builder(
            builder: (inner) {
              mounted = UiRenderContext.maybeOf(inner);
              return Text(node.text ?? '');
            },
          ),
        );

      await tester.pumpWidget(
        _harness(
          UiScreenRenderer.fromDocument(
            _textDocument(),
            controller: _TestController(),
            store: store,
            registry: registry,
          ),
        ),
      );

      expect(find.text('Hello'), findsOneWidget);
      expect(mounted, isNotNull);
      expect(
        identical(mounted!.store, store),
        isTrue,
        reason: 'the mounted context is the one the tree was rendered with',
      );
    });

    testWidgets('fromContainer takes the store from the runtime container', (
      tester,
    ) async {
      final store = _store();
      final container = _containerFor(store);
      final context = UiRenderContext.fromContainer(
        container,
        controller: _TestController(),
        registry: ZfaWidgetRegistry.defaultRegistry(),
      );

      expect(identical(context.store, store), isTrue);
      expect(
        identical(context.store, container.requireStore()),
        isTrue,
        reason: 'the context and the runtime share one store',
      );
    });
  });
}
