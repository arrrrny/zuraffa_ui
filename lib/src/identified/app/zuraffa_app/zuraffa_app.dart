part of '../zuraffa_app.dart';

class _ZuraffaAppState extends State<ZuraffaApp> {
  ZfaAuditBus? _createdBus;
  late ZuraffaRouteObserver _observer = ZuraffaRouteObserver(bus: _bus);

  ZfaAuditBus get _bus => widget.auditBus ?? (_createdBus ??= ZfaAuditBus());

  @override
  void didUpdateWidget(covariant ZuraffaApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.auditBus != oldWidget.auditBus) {
      // The observer is built around one bus; rebind it to the new one so the
      // route events keep reaching the bus the app actually uses. When the
      // switch is from the internally created bus to an externally supplied
      // one, dispose the internal bus: the caller owns the external bus now,
      // and the internal one is ours to release (#489).
      if (widget.auditBus != null && _createdBus != null) {
        _createdBus!.dispose();
        _createdBus = null;
      }
      _observer = ZuraffaRouteObserver(bus: _bus);
    }
  }

  @override
  void dispose() {
    _createdBus?.dispose();
    _createdBus = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shell = _buildShell();
    final bootstrap = widget.bootstrap;
    final Widget app;
    if (bootstrap == null) {
      app = shell;
    } else {
      app = ZuraffaAppRunner(
        bootstrap: bootstrap,
        // The slots mount above the shell, so the app supplies the one
        // ambient widget plain content needs before a WidgetsApp exists.
        loading: widget.loadingBuilder == null
            ? null
            : (context) => Directionality(
                textDirection: _textDirection(context),
                child: widget.loadingBuilder!(context),
              ),
        error: widget.errorBuilder == null
            ? null
            : (context, failure, retry) => Directionality(
                textDirection: _textDirection(context),
                child: widget.errorBuilder!(context, failure, retry),
              ),
        builder: (context, bootstrap) => ZfaScope<ZuraffaBootstrap>(
          value: bootstrap,
          child: ZfaScope<ZfaContainer>(
            value: bootstrap.container,
            child: shell,
          ),
        ),
      );
    }
    final market = widget.market;
    if (market == null) {
      return app;
    }
    return ZfaMarketScope(market: market, child: app);
  }

  /// The text direction a boot slot renders in.
  ///
  /// The slots sit above the shell's own [Directionality], so the ambient one
  /// is usually absent there: the market (scoped or given) decides, then the
  /// locale language.
  TextDirection _textDirection(BuildContext context) {
    return _textDirectionFor(
      context,
      market: widget.market,
      locale: widget.locale,
    );
  }

  Widget _buildShell() {
    final usesRouter =
        widget.routeInformationProvider != null ||
        widget.routeInformationParser != null ||
        widget.routerDelegate != null ||
        widget.backButtonDispatcher != null ||
        widget.routerConfig != null;
    if (usesRouter) {
      return _scoped(
        ShadApp.router(
          routeInformationProvider: widget.routeInformationProvider,
          routeInformationParser: widget.routeInformationParser,
          routerDelegate: widget.routerDelegate,
          backButtonDispatcher: widget.backButtonDispatcher,
          routerConfig: widget.routerConfig,
          title: widget.title,
          theme: widget.theme,
          darkTheme: widget.darkTheme,
          themeMode: widget.themeMode,
          locale: widget.locale,
          supportedLocales: widget.supportedLocales,
          debugShowCheckedModeBanner: widget.debugShowCheckedModeBanner,
          materialThemeBuilder: widget.materialThemeBuilder,
          shortcuts: widget.shortcuts,
          actions: widget.actions,
          localizationsDelegates: widget.localizationsDelegates,
          scrollBehavior: widget.scrollBehavior ?? const ShadScrollBehavior(),
          restorationScopeId: widget.restorationScopeId,
          backgroundColor: widget.backgroundColor,
          builder: _shellBuilder,
        ),
      );
    }
    return _scoped(
      ShadApp(
        home: widget.home,
        routes: widget.routes,
        initialRoute: widget.initialRoute,
        navigatorKey: widget.navigatorKey,
        onGenerateRoute: widget.onGenerateRoute,
        onUnknownRoute: widget.onUnknownRoute,
        title: widget.title,
        theme: widget.theme,
        darkTheme: widget.darkTheme,
        themeMode: widget.themeMode,
        locale: widget.locale,
        supportedLocales: widget.supportedLocales,
        debugShowCheckedModeBanner: widget.debugShowCheckedModeBanner,
        materialThemeBuilder: widget.materialThemeBuilder,
        shortcuts: widget.shortcuts,
        actions: widget.actions,
        localizationsDelegates: widget.localizationsDelegates,
        scrollBehavior: widget.scrollBehavior ?? const ShadScrollBehavior(),
        restorationScopeId: widget.restorationScopeId,
        backgroundColor: widget.backgroundColor,
        navigatorObservers: [...widget.navigatorObservers, _observer],
        builder: _shellBuilder,
      ),
    );
  }

  /// Wraps the shell's navigator content in the messenger and the chrome.
  Widget _shellBuilder(BuildContext context, Widget? child) {
    final inner = widget.builder?.call(context, child) ?? child;
    return ScaffoldMessenger(
      child: _marketDirection(
        ZfaViolationChrome(
          bus: _bus,
          enabled: widget.showViolationChrome,
          // The shell's content renders UiNodes, whose styles resolve through
          // this scope; mount the default one here, where the wrapped
          // ShadApp's theme is in scope.
          child: ZfaThemeScope.inherit(
            context,
            inner ?? const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }

  /// Applies the market's direction to the shell subtree.
  ///
  /// The wrapped [ShadApp] resolves its own [Directionality] from
  /// [ZuraffaApp.locale]/[ZuraffaApp.supportedLocales], so a market alone never
  /// reaches the content.
  /// When the app supplies a market and no explicit locale, the market is the
  /// app's declared rendering market and owns the direction. An explicit locale
  /// equal to the market's language still lets the market own the direction
  /// (the consumer passes `locale` to forward the market's own language, which
  /// must not demote the shell to LTR). A genuinely different explicit locale
  /// stays the app's own language decision and keeps the direction it
  /// resolves to.
  Widget _marketDirection(Widget child) {
    final market = widget.market;
    if (market == null) {
      return child;
    }
    final locale = widget.locale;
    final marketLanguage = market.languageTag.split(RegExp('[-_]')).first;
    final localeOverridesMarket =
        locale != null && locale.languageCode != marketLanguage;
    if (localeOverridesMarket) {
      // a different explicit locale owns the shell direction
      return child;
    }
    return Directionality(
      textDirection: market.isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: child,
    );
  }

  /// Mounts the runtime bridges this shell was handed around [app].
  ///
  /// [ZfaScope] is the channel the UI subtree reads, not the scope
  /// `ZuraffaAppRunner` mounts internally: the runner owns a private container
  /// scope, and `ZuraffaAppRunner.containerOf` reads only that. When the shell
  /// boots through `bootstrap`, `build` mounts the runner's bootstrapped
  /// container in [ZfaScope] for the subtree; pass `bootstrap.container` as
  /// `runtime` when composing the two by hand, so the UI and the runtime stack
  /// resolve the same container.
  Widget _scoped(Widget app) {
    final navigation = widget.navigation;
    final runtime = widget.runtime;
    var scoped = app;
    if (navigation != null) {
      scoped = ZfaScope<ZfaNavigationPort>(value: navigation, child: scoped);
    }
    if (runtime != null) {
      scoped = ZfaScope<ZfaContainer>(value: runtime, child: scoped);
    }
    return scoped;
  }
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
        final banner = SafeArea(
          bottom: false,
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  width: double.infinity,
                  child: _ZfaViolationBanner(violations: violations),
                ),
              ),
              IconButton(
                key: const ValueKey('zfa-violation-clear'),
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xCCB3261E),
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.close),
                onPressed: bus.clear,
              ),
            ],
          ),
        );
        final chrome = Stack(
          children: [
            Positioned.fill(child: child),
            Positioned(top: 0, left: 0, right: 0, child: banner),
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
