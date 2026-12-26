// ZuraffaApp derives the text direction of its boot/error slots and of the
// violation banner from the ambient Directionality, the scoped market or the
// locale language instead of hardcoding LTR (#219), and exposes an optional
// market to the whole subtree through ZfaMarketScope.
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/zuraffa_ui.dart';

const _arabicMarket = ZfaMarketContext(
  languageTag: 'ar-SA',
  countryCode: 'SA',
  currencyCode: 'SAR',
  timeZoneId: 'Asia/Riyadh',
  isRtl: true,
);

const _hebrewMarket = ZfaMarketContext(
  languageTag: 'he-IL',
  countryCode: 'IL',
  currencyCode: 'ILS',
  timeZoneId: 'Asia/Jerusalem',
  isRtl: true,
);

const _englishMarket = ZfaMarketContext(
  languageTag: 'en-US',
  countryCode: 'US',
  currencyCode: 'USD',
  timeZoneId: 'America/New_York',
  isRtl: false,
);

Future<Result<ZuraffaBootstrap, AppFailure>> _boot() {
  return ZuraffaBootstrap.run(
    descriptors: const <ZorphyEntityDescriptor>[],
    persistence: const ZfaPersistenceDescriptor.inMemory(),
  );
}

void main() {
  group('boot slots', () {
    testWidgets('loading follows the arabic market direction', (tester) async {
      final gate = Completer<Result<ZuraffaBootstrap, AppFailure>>();
      late TextDirection seen;
      await tester.pumpWidget(
        ZuraffaApp(
          market: _arabicMarket,
          bootstrap: () => gate.future,
          loadingBuilder: (_) => Builder(
            builder: (context) {
              seen = Directionality.of(context);
              return const Text('booting');
            },
          ),
          home: const Text('ready'),
        ),
      );
      await tester.pump();

      expect(find.text('booting'), findsOneWidget);
      expect(seen, TextDirection.rtl);

      gate.complete(await _boot());
      await tester.pumpAndSettle();
    });

    testWidgets('error follows the hebrew market direction', (tester) async {
      late TextDirection seen;
      await tester.pumpWidget(
        ZuraffaApp(
          market: _hebrewMarket,
          bootstrap: () => Future.syncValue(
            Err(AppFailure.timeout(message: 'runtime did not start')),
          ),
          errorBuilder: (context, failure, retry) => Builder(
            builder: (context) {
              seen = Directionality.of(context);
              return const Text('failed');
            },
          ),
          home: const Text('ready'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('failed'), findsOneWidget);
      expect(seen, TextDirection.rtl);
    });

    testWidgets('loading inherits an ambient directionality', (tester) async {
      final gate = Completer<Result<ZuraffaBootstrap, AppFailure>>();
      late TextDirection seen;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: ZuraffaApp(
            bootstrap: () => gate.future,
            loadingBuilder: (_) => Builder(
              builder: (context) {
                seen = Directionality.of(context);
                return const Text('booting');
              },
            ),
            home: const Text('ready'),
          ),
        ),
      );
      await tester.pump();

      expect(seen, TextDirection.rtl);

      gate.complete(await _boot());
      await tester.pumpAndSettle();
    });

    testWidgets('loading falls back to the locale language', (tester) async {
      final gate = Completer<Result<ZuraffaBootstrap, AppFailure>>();
      late TextDirection seen;
      await tester.pumpWidget(
        ZuraffaApp(
          locale: const Locale('ar', 'SA'),
          bootstrap: () => gate.future,
          loadingBuilder: (_) => Builder(
            builder: (context) {
              seen = Directionality.of(context);
              return const Text('booting');
            },
          ),
          home: const Text('ready'),
        ),
      );
      await tester.pump();

      expect(seen, TextDirection.rtl);

      gate.complete(await _boot());
      await tester.pumpAndSettle();
    });

    testWidgets('loading defaults to LTR when nothing declares a direction', (
      tester,
    ) async {
      final gate = Completer<Result<ZuraffaBootstrap, AppFailure>>();
      late TextDirection seen;
      await tester.pumpWidget(
        ZuraffaApp(
          bootstrap: () => gate.future,
          loadingBuilder: (_) => Builder(
            builder: (context) {
              seen = Directionality.of(context);
              return const Text('booting');
            },
          ),
          home: const Text('ready'),
        ),
      );
      await tester.pump();

      expect(seen, TextDirection.ltr);

      gate.complete(await _boot());
      await tester.pumpAndSettle();
    });
  });

  group('market scope', () {
    testWidgets('scopes the market for the boot slots and the app', (
      tester,
    ) async {
      final gate = Completer<Result<ZuraffaBootstrap, AppFailure>>();
      ZfaMarketContext? loadingMarket;
      ZfaMarketContext? homeMarket;
      await tester.pumpWidget(
        ZuraffaApp(
          market: _arabicMarket,
          bootstrap: () => gate.future,
          loadingBuilder: (_) => Builder(
            builder: (context) {
              loadingMarket = ZfaMarketScope.maybeOf(context);
              return const SizedBox();
            },
          ),
          home: Builder(
            builder: (context) {
              homeMarket = ZfaMarketScope.maybeOf(context);
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pump();

      expect(loadingMarket, equals(_arabicMarket));

      gate.complete(await _boot());
      await tester.pumpAndSettle();

      expect(homeMarket, equals(_arabicMarket));
    });

    testWidgets('screen renders RTL for the arabic locale', (tester) async {
      late TextDirection seenDirection;
      late ZfaMarketContext? seenMarket;
      await tester.pumpWidget(
        ZuraffaApp(
          market: _arabicMarket,
          locale: const Locale('ar', 'SA'),
          supportedLocales: const [Locale('ar', 'SA'), Locale('en', 'US')],
          home: Builder(
            builder: (context) {
              seenDirection = Directionality.of(context);
              seenMarket = ZfaMarketScope.maybeOf(context);
              return const Text('ready');
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('ready'), findsOneWidget);
      expect(seenDirection, TextDirection.rtl);
      expect(seenMarket, equals(_arabicMarket));
    });
  });

  group('violation banner', () {
    testWidgets('follows the scoped market direction', (tester) async {
      final bus = ZfaAuditBus()
        ..report(
          ZfaContractViolation(code: 'test.banner', message: 'boom'),
        );
      addTearDown(bus.dispose);

      await tester.pumpWidget(
        ZfaMarketScope(
          market: _hebrewMarket,
          child: ZfaViolationChrome(bus: bus, child: const SizedBox()),
        ),
      );

      expect(find.text('Zfa contract violation (1)'), findsOneWidget);
      final directionality = tester.widget<Directionality>(
        find.byType(Directionality),
      );
      expect(directionality.textDirection, TextDirection.rtl);
    });
  });

  group('priority', () {
    testWidgets('the market outranks the locale for the boot slots', (
      tester,
    ) async {
      final gate = Completer<Result<ZuraffaBootstrap, AppFailure>>();
      late TextDirection seen;
      await tester.pumpWidget(
        ZuraffaApp(
          market: _englishMarket,
          locale: const Locale('ar', 'SA'),
          bootstrap: () => gate.future,
          loadingBuilder: (_) => Builder(
            builder: (context) {
              seen = Directionality.of(context);
              return const Text('booting');
            },
          ),
          home: const Text('ready'),
        ),
      );
      await tester.pump();

      expect(
        seen,
        TextDirection.ltr,
        reason: 'the market direction is checked before the locale language',
      );

      gate.complete(await _boot());
      await tester.pumpAndSettle();
    });

    testWidgets('an ambient directionality outranks the market', (
      tester,
    ) async {
      final gate = Completer<Result<ZuraffaBootstrap, AppFailure>>();
      late TextDirection seen;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: ZuraffaApp(
            market: _englishMarket,
            bootstrap: () => gate.future,
            loadingBuilder: (_) => Builder(
              builder: (context) {
                seen = Directionality.of(context);
                return const Text('booting');
              },
            ),
            home: const Text('ready'),
          ),
        ),
      );
      await tester.pump();

      expect(
        seen,
        TextDirection.rtl,
        reason: 'an inherited directionality is never overridden by the market',
      );

      gate.complete(await _boot());
      await tester.pumpAndSettle();
    });
  });

  group('shell direction', () {
    testWidgets('the market directs the shell when no locale is given', (
      tester,
    ) async {
      late TextDirection seen;
      await tester.pumpWidget(
        ZuraffaApp(
          market: _arabicMarket,
          home: Builder(
            builder: (context) {
              seen = Directionality.of(context);
              return const Text('ready');
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        seen,
        TextDirection.rtl,
        reason: 'an RTL market must reach the shell, not only the boot slots',
      );
    });

    testWidgets('an explicit locale outranks the market for the shell', (
      tester,
    ) async {
      final gate = Completer<Result<ZuraffaBootstrap, AppFailure>>();
      late TextDirection bootSeen;
      late TextDirection shellSeen;
      await tester.pumpWidget(
        ZuraffaApp(
          market: _arabicMarket,
          locale: const Locale('en', 'US'),
          bootstrap: () => gate.future,
          loadingBuilder: (_) => Builder(
            builder: (context) {
              bootSeen = Directionality.of(context);
              return const Text('booting');
            },
          ),
          home: Builder(
            builder: (context) {
              shellSeen = Directionality.of(context);
              return const Text('ready');
            },
          ),
        ),
      );
      await tester.pump();

      expect(bootSeen, TextDirection.rtl);

      gate.complete(await _boot());
      await tester.pumpAndSettle();

      expect(
        shellSeen,
        TextDirection.ltr,
        reason: 'the app language decision owns the shell direction',
      );
    });
  });

  group('router shell', () {
    const marketDerivedLocaleTestName =
        'router shell a market-derived locale keeps the market '
        'shell direction (#1234)';
    testWidgets(marketDerivedLocaleTestName, (tester) async {
      late TextDirection seenDirection;
      await tester.pumpWidget(
        ZuraffaApp.router(
          market: _arabicMarket,
          locale: const Locale('ar', 'SA'),
          routerConfig: RouterConfig<Object>(
            routerDelegate: _ProbeRouterDelegate(
              onRouteBuilt: (context) {
                seenDirection = Directionality.of(context);
              },
            ),
            backButtonDispatcher: RootBackButtonDispatcher(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('routed'), findsOneWidget);
      expect(
        seenDirection,
        TextDirection.rtl,
        reason:
            'an explicit locale equal to the market language still lets the '
            'market own the shell direction',
      );
    });

    testWidgets('scopes the market for the routed subtree', (tester) async {
      ZfaMarketContext? routedMarket;
      await tester.pumpWidget(
        ZuraffaApp.router(
          market: _arabicMarket,
          routerConfig: RouterConfig<Object>(
            routerDelegate: _ProbeRouterDelegate(
              onRouteBuilt: (context) {
                routedMarket = ZfaMarketScope.maybeOf(context);
              },
            ),
            backButtonDispatcher: RootBackButtonDispatcher(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('routed'), findsOneWidget);
      expect(routedMarket, equals(_arabicMarket));
    });
  });
}

/// A minimal router delegate owning one page, so the router construction path
/// is exercised without a router dependency.
class _ProbeRouterDelegate extends RouterDelegate<Object> with ChangeNotifier {
  _ProbeRouterDelegate({required this.onRouteBuilt});

  final void Function(BuildContext context) onRouteBuilt;

  @override
  Object get currentConfiguration => 0;

  @override
  Widget build(BuildContext context) {
    return Navigator(
      pages: [_ProbeRouterPage(onBuilt: onRouteBuilt)],
      onDidRemovePage: (_) {},
    );
  }

  @override
  Future<void> setNewRoutePath(Object configuration) async {}

  @override
  Future<bool> popRoute() async => false;
}

class _ProbeRouterPage extends Page<void> {
  const _ProbeRouterPage({required this.onBuilt})
    : super(key: const ValueKey('probe-router-page'));

  final void Function(BuildContext context) onBuilt;

  @override
  Route<void> createRoute(BuildContext context) {
    return PageRouteBuilder<void>(
      settings: this,
      pageBuilder: (context, _, _) => Builder(
        builder: (context) {
          onBuilt(context);
          return const Text('routed');
        },
      ),
    );
  }
}
