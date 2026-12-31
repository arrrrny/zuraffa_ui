// ZuraffaApp must not drop capabilities of the wrapped ShadApp: the desktop
// props (shortcuts, actions, localization delegates, scroll behavior,
// restoration scope, background color) are forwarded unchanged on both the
// navigator and the router construction paths.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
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

  group('auditBus swap disposal (#489)', () {
    testWidgets(
      'swapping auditBus to an external bus disposes the internal bus',
      (tester) async {
        final external = _SpyBus();
        addTearDown(external.dispose);

        bool bannerPresent() =>
            find.textContaining('Zfa contract violation').evaluate().isNotEmpty;

        await tester.pumpWidget(_appWithBus(null));
        await tester.pumpAndSettle();
        await _pushUnnamedAndPop(tester);
        expect(
          bannerPresent(),
          isTrue,
        ); // the internal bus recorded a violation

        // swap to an empty external bus: the chrome follows it, no banner
        await tester.pumpWidget(_appWithBus(external));
        await tester.pumpAndSettle();
        expect(bannerPresent(), isFalse);

        // the external bus still receives route events and is never disposed
        await _pushUnnamedAndPop(tester);
        expect(external.violations.value.length, 1);
        expect(external.disposeCount, 0);
        expect(bannerPresent(), isTrue);

        // swap back to internal: a fresh bus, no stale violation carried over
        await tester.pumpWidget(_appWithBus(null));
        await tester.pumpAndSettle();
        expect(bannerPresent(), isFalse);
        expect(external.disposeCount, 0);
      },
    );
  });

  group('ZfaViolationChrome SafeArea + clear', () {
    testWidgets(
      'clears the top padding via SafeArea and clears violations on dismiss',
      (tester) async {
        final bus = ZfaAuditBus()
          ..report(ZfaContractViolation(code: 'test.clear', message: 'boom'));
        addTearDown(bus.dispose);

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(padding: EdgeInsets.only(top: 48)),
            child: SizedBox(
              width: 400,
              height: 200,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: ZfaViolationChrome(
                  bus: bus,
                  child: const Text('content'),
                ),
              ),
            ),
          ),
        );

        // the banner sits below the 48px top inset (SafeArea)
        final bannerTop = tester
            .getTopLeft(find.text('Zfa contract violation (1)'))
            .dy;
        expect(bannerTop, greaterThanOrEqualTo(48));

        // the clear control dismisses the violations and hides the banner
        await tester.tap(find.byKey(const ValueKey('zfa-violation-clear')));
        await tester.pumpAndSettle();
        expect(bus.violations.value, isEmpty);
        expect(find.byKey(const ValueKey('zfa-violation-clear')), findsNothing);
        expect(find.text('content'), findsOneWidget);
      },
    );
  });
}

/// A spy [ZfaAuditBus] that records whether the app disposed it, so a test can
/// prove an externally supplied bus is never disposed by [ZuraffaApp].
class _SpyBus extends ZfaAuditBus {
  int disposeCount = 0;

  @override
  void dispose() {
    disposeCount++;
    super.dispose();
  }
}

/// Pushes an unnamed route so the route-contract observer records a violation
/// on whatever bus [ZuraffaApp] is currently using, then pops back.
class _PushUnnamedRoute extends StatelessWidget {
  const _PushUnnamedRoute();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: Text('pushed')),
          ),
        ),
        child: const Text('push unnamed'),
      ),
    );
  }
}

ZuraffaApp _appWithBus(ZfaAuditBus? auditBus) =>
    ZuraffaApp(auditBus: auditBus, home: const _PushUnnamedRoute());

Future<void> _pushUnnamedAndPop(WidgetTester tester) async {
  final navigator = Navigator.of(
    tester.element(find.byType(_PushUnnamedRoute)),
  );
  await tester.tap(find.text('push unnamed'));
  await tester.pumpAndSettle();
  navigator.pop();
  await tester.pumpAndSettle();
}
