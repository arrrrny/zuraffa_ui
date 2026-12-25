// ZuraffaApp must not drop capabilities of the wrapped ShadApp: the desktop
// props (shortcuts, actions, localization delegates, scroll behavior,
// restoration scope, background color) are forwarded unchanged on both the
// navigator and the router construction paths.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_ui/zfa.dart';
// The certified barrel is the surface under test.
// ignore: unnecessary_import
import 'package:zuraffa_ui/zuraffa_ui.dart';

final class _TestRouteInformationParser extends RouteInformationParser<Object> {
  @override
  Future<Object> parseRouteInformation(
    RouteInformation routeInformation,
  ) async => Object();

  @override
  RouteInformation? restoreRouteInformation(Object configuration) =>
      RouteInformation(uri: Uri.parse('/'));
}

final class _TestRouterDelegate extends RouterDelegate<Object>
    with ChangeNotifier {
  @override
  Object? get currentConfiguration => null;

  @override
  Widget build(BuildContext context) => const SizedBox();

  @override
  Future<void> setNewRoutePath(Object configuration) async {}

  @override
  Future<bool> popRoute() async => false;
}

void main() {
  final shortcuts = <ShortcutActivator, Intent>{
    const SingleActivator(LogicalKeyboardKey.keyK): const ActivateIntent(),
  };
  final actions = <Type, Action<Intent>>{
    ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => null),
  };
  final delegates = <LocalizationsDelegate<dynamic>>[
    DefaultWidgetsLocalizations.delegate,
  ];
  const scrollBehavior = ShadScrollBehavior();
  const background = Color(0xFF112233);

  void expectForwarded(ShadApp app) {
    expect(app.shortcuts, same(shortcuts));
    expect(app.actions, same(actions));
    expect(app.localizationsDelegates, same(delegates));
    expect(app.scrollBehavior, same(scrollBehavior));
    expect(app.restorationScopeId, 'scope');
    expect(app.backgroundColor, background);
  }

  testWidgets('the navigator constructor forwards every desktop prop', (
    tester,
  ) async {
    await tester.pumpWidget(
      ZuraffaApp(
        home: const SizedBox(),
        shortcuts: shortcuts,
        actions: actions,
        localizationsDelegates: delegates,
        scrollBehavior: scrollBehavior,
        restorationScopeId: 'scope',
        backgroundColor: background,
      ),
    );

    expectForwarded(tester.widget<ShadApp>(find.byType(ShadApp)));
  });

  testWidgets('the router constructor forwards every desktop prop', (
    tester,
  ) async {
    await tester.pumpWidget(
      ZuraffaApp.router(
        routerConfig: RouterConfig<Object>(
          routerDelegate: _TestRouterDelegate(),
          routeInformationParser: _TestRouteInformationParser(),
          routeInformationProvider: PlatformRouteInformationProvider(
            initialRouteInformation: RouteInformation(uri: Uri.parse('/')),
          ),
        ),
        shortcuts: shortcuts,
        actions: actions,
        localizationsDelegates: delegates,
        scrollBehavior: scrollBehavior,
        restorationScopeId: 'scope',
        backgroundColor: background,
      ),
    );

    expectForwarded(tester.widget<ShadApp>(find.byType(ShadApp)));
  });
}
