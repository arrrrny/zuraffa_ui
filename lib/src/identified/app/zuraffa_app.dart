import 'package:intl/intl.dart' show Bidi;
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/app.dart';
import 'package:zuraffa_ui/src/identified/contract/skin_contract_kit.dart';
import 'package:zuraffa_ui/src/identified/theme/zfa_theme.dart';
import 'package:zuraffa_ui/src/registry/zfa_theme_scope.dart';

part 'zuraffa_app/_impl.dart';

/// The certified app shell of the skin lane.
///
/// Wraps [ShadApp] and mounts the skin contract infrastructure by default,
/// in one place:
///
/// - the route-contract observer ([ZuraffaRouteObserver]) appended to the
///   user's [navigatorObservers];
/// - the shared [ZfaAuditBus] driving both the observer and the chrome;
/// - the violation chrome ([ZfaViolationChrome]) overlaid on the navigator
///   through [builder] — disable it with [showViolationChrome];
/// - a [ScaffoldMessenger] above the navigator, so Material feedback APIs
///   (`showSnackBar`, undo bars) resolve for every widget under the shell
///   (the wrapped [ShadApp] mounts none of its own);
/// - theme, toaster and sonner through the wrapped [ShadApp] (the engine
///   mounts `ShadToaster` and `ShadSonner` inside its own builder chain).
///
/// This is the wiring the 006-login-skin pilot assembled by hand in
/// `main_skin.dart`; here it is the default.
///
/// ```dart
/// ZuraffaApp(
///   theme: ZfaThemeData(brightness: Brightness.dark),
///   home: const SkinShell(),
/// )
/// ```
class ZuraffaApp extends StatefulWidget with ZfaContract {
  /// Creates a certified app shell.
  const ZuraffaApp({
    super.key,
    this.home,
    this.routes = const {},
    this.initialRoute,
    this.navigatorKey,
    this.onGenerateRoute,
    this.onUnknownRoute,
    this.title = '',
    this.theme,
    this.darkTheme,
    this.themeMode,
    this.locale,
    this.supportedLocales = const [Locale('en', 'US')],
    this.market,
    this.debugShowCheckedModeBanner = false,
    this.navigatorObservers = const [],
    this.builder,
    this.materialThemeBuilder,
    this.shortcuts,
    this.actions,
    this.localizationsDelegates,
    this.scrollBehavior,
    this.restorationScopeId,
    this.backgroundColor,
    this.showViolationChrome = true,
    this.auditBus,
    this.contractEnabled = true,
    this.runtime,
    this.navigation,
    this.bootstrap,
    this.loadingBuilder,
    this.errorBuilder,
  }) : routeInformationProvider = null,
       routeInformationParser = null,
       routerDelegate = null,
       backButtonDispatcher = null,
       routerConfig = null;

  /// Creates a certified app shell for a router-based application.
  ///
  /// Accepts the same router inputs [ShadApp.router] accepts and forwards them
  /// unchanged, so an application loses no capability by adopting the shell.
  /// At least one of [routerConfig] or [routerDelegate] must be non-null —
  /// those are the inputs `ShadApp` itself routes on; a provider/parser or
  /// back-button dispatcher alone is rejected by the constructor assert,
  /// because `ShadApp` would fall into its navigator path and crash on the
  /// shell's nulled `home`/`navigatorObservers`.
  ///
  /// The shell mounts a [ScaffoldMessenger] above the router and wraps the app
  /// in the violation chrome, exactly like the navigator constructor. The
  /// audit bus is created (or reused from [auditBus]).
  ///
  /// Route-push auditing: `RouterConfig` carries no navigator observers (an
  /// SDK constraint), so the shell cannot attach its [ZuraffaRouteObserver] to
  /// a navigator it does not own. To audit routes in a router application, add
  /// the observer to your delegate's own navigator:
  ///
  /// ```dart
  /// final kit = SkinContractKit();
  /// ZuraffaApp.router(
  ///   routerConfig: myRouterConfig,
  ///   auditBus: kit.bus,
  ///   // in your delegate's navigator: observers: [kit.observer],
  /// )
  /// ```
  const ZuraffaApp.router({
    super.key,
    this.routeInformationProvider,
    this.routeInformationParser,
    this.routerDelegate,
    this.backButtonDispatcher,
    this.routerConfig,
    this.title = '',
    this.theme,
    this.darkTheme,
    this.themeMode,
    this.locale,
    this.supportedLocales = const [Locale('en', 'US')],
    this.market,
    this.debugShowCheckedModeBanner = false,
    this.builder,
    this.materialThemeBuilder,
    this.shortcuts,
    this.actions,
    this.localizationsDelegates,
    this.scrollBehavior,
    this.restorationScopeId,
    this.backgroundColor,
    this.showViolationChrome = true,
    this.auditBus,
    this.contractEnabled = true,
    this.runtime,
    this.navigation,
    this.bootstrap,
    this.loadingBuilder,
    this.errorBuilder,
  }) : home = null,
       routes = const {},
       initialRoute = null,
       navigatorKey = null,
       onGenerateRoute = null,
       onUnknownRoute = null,
       navigatorObservers = const [],
       assert(
         routerDelegate != null || routerConfig != null,
         'ZuraffaApp.router requires a router delegate: pass routerConfig or '
         'routerDelegate — the engine app takes its router path only when '
         'one of those is present; a dispatcher/provider-only configuration '
         'would otherwise crash in the navigator path.',
       );

  /// The home widget of the app.
  final Widget? home;

  /// The named routes of the app.
  final Map<String, WidgetBuilder> routes;

  /// The initial route name of the app.
  final String? initialRoute;

  /// The navigator key of the app.
  final GlobalKey<NavigatorState>? navigatorKey;

  /// Called when a named route is not defined in [routes].
  final RouteFactory? onGenerateRoute;

  /// Called when [onGenerateRoute] fails to build a route.
  final RouteFactory? onUnknownRoute;

  /// The router inputs, forwarded to [ShadApp.router] unchanged.
  ///
  /// Null on the navigator construction path.
  final RouteInformationProvider? routeInformationProvider;
  final RouteInformationParser<Object>? routeInformationParser;
  final RouterDelegate<Object>? routerDelegate;
  final BackButtonDispatcher? backButtonDispatcher;
  final RouterConfig<Object>? routerConfig;

  /// The title of the app.
  final String title;

  /// The light [ZfaThemeData] of the app.
  final ZfaThemeData? theme;

  /// The dark [ZfaThemeData] of the app.
  final ZfaThemeData? darkTheme;

  /// The theme mode of the app.
  final ThemeMode? themeMode;

  /// The locale of the app.
  final Locale? locale;

  /// The supported locales of the app.
  final Iterable<Locale> supportedLocales;

  /// The market the app renders for, scoped for the whole subtree.
  ///
  /// When supplied, a [ZfaMarketScope] is mounted above the boot slots and
  /// the shell, so the loading and error surfaces plus every screen resolve
  /// the same [ZfaMarketContext] through [ZfaMarketScope.of] /
  /// [ZfaMarketScope.maybeOf].
  /// The market is also the direction source for surfaces that render above
  /// the app's own [Directionality]: an RTL market boots RTL instead of a
  /// pinned LTR. When [locale] is null it directs the shell subtree too;
  /// an explicit [locale] keeps the direction it resolves to.
  ///
  /// Null leaves the subtree on an ambient [ZfaMarketScope], when the host
  /// mounts one.
  final ZfaMarketContext? market;

  /// Whether to show the debug checked mode banner.
  final bool debugShowCheckedModeBanner;

  /// The user's navigator observers, merged with the contract observer.
  final List<NavigatorObserver> navigatorObservers;

  /// The user's app builder, preserved inside the violation chrome.
  final TransitionBuilder? builder;

  /// The user's Material theme hook, forwarded to the wrapped app. Runs after
  /// the shell's own Material derivation, so the consumer wins.
  final ThemeData Function(BuildContext context, ThemeData theme)?
  materialThemeBuilder;

  /// The app-level keyboard shortcuts, forwarded to the wrapped app.
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// The app-level intent actions, forwarded to the wrapped app.
  final Map<Type, Action<Intent>>? actions;

  /// The localization delegates, forwarded to the wrapped app.
  final Iterable<LocalizationsDelegate<Object?>>? localizationsDelegates;

  /// The scroll behavior, forwarded to the wrapped app.
  ///
  /// When null the wrapped app's own default is used.
  final ScrollBehavior? scrollBehavior;

  /// The restoration scope id, forwarded to the wrapped app.
  final String? restorationScopeId;

  /// The app background color, forwarded to the wrapped app.
  final Color? backgroundColor;

  /// Whether the violation chrome is visible.
  ///
  /// Defaults to `true`. When `false` the observer still records violations
  /// into the audit bus — only the banner is hidden.
  final bool showViolationChrome;

  /// The shared audit bus.
  ///
  /// When null, the app creates its own. Pass a bus to inspect or clear the
  /// violations from tests or tooling.
  final ZfaAuditBus? auditBus;

  /// Boots the runtime this app renders against, when supplied.
  ///
  /// With a bootstrap the shell is mounted inside a [ZuraffaAppRunner]: the
  /// runner owns the boot lifecycle ([loadingBuilder] while it runs,
  /// [errorBuilder] with a retry on failure), and the booted [ZfaContainer]
  /// and [ZuraffaBootstrap] are scoped for the app subtree through
  /// [ZfaScope] — the same runtime seam `zuraffa_flutter` mounts, so an app
  /// composes one runtime + UI stack instead of two parallel ones.
  ///
  /// Null keeps the shell standalone: it renders immediately with no runtime
  /// scope, which is what a widget test or a slice preview wants.
  final Future<Result<ZuraffaBootstrap, AppFailure>> Function()? bootstrap;

  /// Rendered while [bootstrap] runs. Defaults to the runner's own loading.
  final WidgetBuilder? loadingBuilder;

  /// Rendered when [bootstrap] fails; the callback retries the bootstrap.
  /// Defaults to the runner's own error surface.
  final Widget Function(BuildContext, AppFailure, VoidCallback)? errorBuilder;

  @override
  String get contractId => 'zfa.app';

  @override
  final bool contractEnabled;

  /// The zuraffa runtime container scoped for the UI subtree.
  ///
  /// Pass the container a `ZuraffaAppRunner` bootstrapped
  /// (`bootstrap.container`) when this shell is mounted as its builder: the
  /// shell then exposes it through [ZfaScope], so a `UiRenderContext` and
  /// every widget under it share ONE runtime instead of a parallel one
  /// (arrrrny/zuraffa_ui#186).
  final ZfaContainer? runtime;

  /// The host's navigation capability, scoped for the UI subtree.
  ///
  /// A `UiRenderContext` under this shell resolves it as its `navigation`
  /// port when the renderer was not handed one explicitly.
  final ZfaNavigationPort? navigation;

  @override
  State<ZuraffaApp> createState() => _ZuraffaAppState();
}

/// The violation chrome mounted by [ZuraffaApp].
///
/// Listens to the audit bus; while it holds violations and [enabled] is true,
/// a banner is overlaid at the top of the wrapped [child].
class ZfaViolationChrome extends StatelessWidget {
  /// Creates the chrome wrapping [child].
  const ZfaViolationChrome({
    super.key,
    required this.bus,
    this.enabled = true,
    required this.child,
  });

  /// The audit bus listened to.
  final ZfaAuditBus bus;

  /// Whether the banner is shown when violations exist.
  final bool enabled;

  /// The wrapped app content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ZfaSignalBuilder<List<ZfaContractViolation>>(
      signal: bus.violations,
      builder: (context, violations) {
        if (!enabled || violations.isEmpty) {
          return child;
        }
        final chrome = Stack(
          children: [
            Positioned.fill(child: child),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: _ZfaViolationBanner(violations: violations),
            ),
          ],
        );
        if (Directionality.maybeOf(context) != null) {
          return chrome;
        }
        // The chrome may sit above any Directionality; resolve one from the
        // market or the locale so the banner renders in the right direction.
        return Directionality(
          textDirection: _textDirectionFor(context),
          child: chrome,
        );
      },
    );
  }
}
