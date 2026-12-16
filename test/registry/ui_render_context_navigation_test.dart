// ZUI-33-02: the optional ZfaNavigationPort reaches every render entry point.
//
// Every assertion runs on the rendered surface: a `navigate` button tap under
// `fromDocument`, `fromWire`, `live` and the slice-preview host reaches the
// injected port, and a tree rendered without a port still never throws.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/components/button.dart';
import 'package:zuraffa_ui/src/dispatch/ui_action_dispatcher.dart';
import 'package:zuraffa_ui/src/slice_preview/slice_preview_host.dart';
import 'package:zuraffa_ui/src/slice_preview/slice_preview_resolver.dart';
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
  final List<({String method, String? name, Map<String, String> path})> calls =
      [];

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

  Future<Result<void, AppFailure>> _record(
    String method,
    String? name, {
    Map<String, String> pathParameters = const <String, String>{},
  }) async {
    calls.add((method: method, name: name, path: pathParameters));
    return const Result<void, AppFailure>.ok(null);
  }

  @override
  Future<Result<void, AppFailure>> goNamed(
    String name, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required ZfaContext context,
  }) => _record('go', name, pathParameters: pathParameters);

  @override
  Future<Result<void, AppFailure>> goNamedScoped(
    String name, {
    String windowId = 'main',
    String? tabId,
    String? profileId,
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required ZfaContext context,
  }) => _record('go', name, pathParameters: pathParameters);

  @override
  Future<Result<void, AppFailure>> openDeepLink(
    Uri uri, {
    required ZfaContext context,
  }) => _record('deepLink', uri.toString());

  @override
  Future<Result<void, AppFailure>> pushNamed(
    String name, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required ZfaContext context,
  }) => _record('push', name, pathParameters: pathParameters);

  @override
  Future<Result<void, AppFailure>> replaceNamed(
    String name, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required ZfaContext context,
  }) => _record('replace', name, pathParameters: pathParameters);

  @override
  Future<Result<void, AppFailure>> pop(ZfaContext context) =>
      _record('pop', null);

  @override
  Future<void> dispose() async {}
}

ZfaStore _store() => ZfaStore(registry: ZfaTypeRegistry());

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
  group('navigation is carried by the render context', () {
    testWidgets('fromDocument reaches the port', (tester) async {
      final navigation = _RecordingNavigation();
      await tester.pumpWidget(
        _harness(
          UiScreenRenderer.fromDocument(
            _document(),
            controller: _TestController(),
            store: _store(),
            actions: _dispatcher(),
            navigation: navigation,
          ),
        ),
      );

      await _tapGo(tester);

      expect(navigation.calls.single.method, 'go');
      expect(navigation.calls.single.name, 'product');
      expect(navigation.calls.single.path, <String, String>{'id': 'p-1'});
    });

    testWidgets('fromWire reaches the port', (tester) async {
      final navigation = _RecordingNavigation();
      await tester.pumpWidget(
        _harness(
          UiScreenRenderer.fromWire(
            _document().toWire(),
            controller: _TestController(),
            store: _store(),
            actions: _dispatcher(),
            navigation: navigation,
          ),
        ),
      );

      await _tapGo(tester);

      expect(navigation.calls.single.name, 'product');
    });

    testWidgets('live reaches the port', (tester) async {
      final navigation = _RecordingNavigation();
      final store = _store()..upsert(UiScreenDocument.descriptor, _document());
      await tester.pumpWidget(
        _harness(
          UiScreenRenderer.live(
            screenId: 'home',
            controller: _TestController(),
            store: store,
            actions: _dispatcher(),
            navigation: navigation,
          ),
        ),
      );
      await tester.pump();

      await _tapGo(tester);

      expect(navigation.calls.single.name, 'product');
    });

    testWidgets('SlicePreviewHost reaches the port', (tester) async {
      final navigation = _RecordingNavigation();
      final document = _document();
      final resolution = SlicePreviewResolution(
        routes: <String, SlicePreviewResolvedRoute>{
          'home': SlicePreviewResolvedRoute(
            path: 'home',
            document: document,
            documentHash: 'hash',
            contractIds: const <String>['interactive.button'],
          ),
        },
        diagnostics: const [],
      );
      await tester.pumpWidget(
        SlicePreviewHost(
          resolution: resolution,
          route: 'home',
          controller: _TestController(),
          store: _store(),
          actions: _dispatcher(),
          navigation: navigation,
        ),
      );

      await _tapGo(tester);

      expect(navigation.calls.single.name, 'product');
    });

    testWidgets('a missing port never throws on tap', (tester) async {
      await tester.pumpWidget(
        _harness(
          UiScreenRenderer.fromDocument(
            _document(),
            controller: _TestController(),
            store: _store(),
            actions: _dispatcher(),
          ),
        ),
      );

      await _tapGo(tester);

      expect(tester.takeException(), isNull);
    });
  });
}
