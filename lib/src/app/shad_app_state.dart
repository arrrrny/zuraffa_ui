part of '../app.dart';

class _ShadAppState extends State<ShadApp> {
  final heroController = HeroController();

  bool get usesRouter =>
      widget.routerDelegate != null || widget.routerConfig != null;

  /// Combine the Localizations for Material, Cupertino with the ones
  /// contributed by the localizationsDelegates parameter, if any.
  ///
  /// The default value for the localizationsDelegates
  /// ```dart
  ///  DefaultMaterialLocalizations.delegate,
  ///  DefaultCupertinoLocalizations.delegate,
  ///  DefaultWidgetsLocalizations.delegate
  /// ```
  Iterable<LocalizationsDelegate<Object?>>
  get effectiveLocalizationsDelegates sync* {
    final localizationsDelegates = widget.localizationsDelegates;
    if (localizationsDelegates != null) {
      yield* localizationsDelegates;
    }
    yield GlobalShadLocalizations.delegate;
    yield* GlobalMaterialLocalizations.delegates;
    // material_ui is a fork of the Flutter material library and declares its
    // own [MaterialLocalizations] type. Widgets from package:flutter/material
    // (AppBar, Scaffold, tooltips, semantic labels) look up the SDK type, so
    // the SDK's delegate has to be in the implicit chain as well — without it
    // every such widget fails `debugCheckHasMaterialLocalizations` under
    // ShadApp. The SDK's GlobalMaterialLocalizations, not the English-only
    // DefaultMaterialLocalizations: the Localizations status check requires a
    // delegate for this type to support EVERY declared locale.
    // The SDK's MaterialLocalizations type is still what package:flutter/material
    // widgets look up; material_ui's delegate is a different type.
    // ignore: deprecated_member_use
    yield sdk_localizations.GlobalMaterialLocalizations.delegate;
  }

  @override
  void dispose() {
    heroController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: widget.scrollBehavior,
      child: HeroControllerScope(
        controller: heroController,
        child: ShadAnimatedTheme(
          data: theme(context),
          curve: widget.themeCurve,
          child: ShadMouseAreaSurface(
            child: ShadMouseCursorProvider(
              child: Builder(
                builder: _buildApp,
              ),
            ),
          ),
        ),
      ),
    );
  }

  ShadThemeData get effectiveLightTheme =>
      widget.theme ??
      ShadThemeData(
        colorScheme: const ShadSlateColorScheme.light(),
        brightness: Brightness.light,
      );

  ShadThemeData? get effectiveDarkTheme => widget.darkTheme;

  ShadThemeData theme(BuildContext context) {
    final mode = widget.themeMode ?? ThemeMode.system;
    final platformBrightness = MediaQuery.platformBrightnessOf(context);
    final useDarkStyle =
        mode == ThemeMode.dark ||
        (mode == ThemeMode.system && platformBrightness == Brightness.dark);

    final data = () {
      late ShadThemeData result;
      final lightTheme = effectiveLightTheme;
      if (useDarkStyle) {
        result = effectiveDarkTheme ?? lightTheme;
      } else {
        result = lightTheme;
      }
      return result;
    }();
    return data;
  }

  ThemeData materialTheme(BuildContext context) {
    final themeData = theme(context);
    var mTheme = ThemeData(
      fontFamily: themeData.textTheme.family,
      colorScheme: ColorScheme(
        brightness: themeData.brightness,
        primary: themeData.colorScheme.primary,
        onPrimary: themeData.colorScheme.primaryForeground,
        secondary: themeData.colorScheme.secondary,
        onSecondary: themeData.colorScheme.secondaryForeground,
        error: themeData.colorScheme.destructive,
        onError: themeData.colorScheme.destructiveForeground,
        surface: themeData.colorScheme.background,
        onSurface: themeData.colorScheme.foreground,
      ),
      scaffoldBackgroundColor: themeData.colorScheme.background,
      brightness: themeData.brightness,
      dividerTheme: DividerThemeData(
        color: themeData.separatorTheme.color ?? themeData.colorScheme.border,
        thickness: themeData.separatorTheme.thickness ?? 1,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: themeData.colorScheme.primary,
        selectionColor: themeData.colorScheme.selection,
        selectionHandleColor: themeData.colorScheme.primary,
      ),
      iconTheme: IconThemeData(
        size: 16,
        color: themeData.colorScheme.foreground,
      ),
      scrollbarTheme: ScrollbarThemeData(
        crossAxisMargin: 1,
        mainAxisMargin: 1,
        thickness: const WidgetStatePropertyAll(8),
        radius: const Radius.circular(999),
        thumbColor: WidgetStatePropertyAll(themeData.colorScheme.border),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: themeData.colorScheme.primary,
        contentTextStyle: TextStyle(
          color: themeData.colorScheme.primaryForeground,
        ),
        actionTextColor: themeData.colorScheme.primaryForeground,
        closeIconColor: themeData.colorScheme.primaryForeground,
      ),
    );
    mTheme = mTheme.copyWith(
      textTheme: applyGoogleFontToTextTheme(
        mTheme.textTheme,
        googleFontBuilder: themeData.textTheme.googleFontBuilder,
      ),
    );

    if (widget.materialThemeBuilder == null) {
      return mTheme;
    }
    return widget.materialThemeBuilder!(context, mTheme);
  }

  CupertinoThemeData cupertinoTheme(BuildContext context) {
    final themeData = theme(context);
    final cTheme = CupertinoThemeData(
      primaryColor: themeData.colorScheme.primary,
      primaryContrastingColor: themeData.colorScheme.primaryForeground,
      scaffoldBackgroundColor: themeData.colorScheme.background,
      barBackgroundColor: themeData.colorScheme.primary,
      brightness: themeData.brightness,
    );

    if (widget.cupertinoThemeBuilder == null) {
      return cTheme;
    }
    return widget.cupertinoThemeBuilder!(context, cTheme);
  }

  Widget _builder(BuildContext context, Widget? child) {
    return ShadAppBuilder(
      backgroundColor: widget.backgroundColor,
      builder: widget.builder,
      child: child,
    );
  }

  Widget _buildApp(BuildContext context) {
    final mTheme = materialTheme(context);
    final theme = ShadTheme.of(context);
    switch (widget.type) {
      case ShadAppType.shadcn:
        if (usesRouter) {
          return AnimatedTheme(
            data: mTheme,
            child: WidgetsApp.router(
              key: GlobalObjectKey(this),
              routeInformationProvider: widget.routeInformationProvider,
              routeInformationParser: widget.routeInformationParser,
              routerDelegate: widget.routerDelegate,
              routerConfig: widget.routerConfig,
              backButtonDispatcher: widget.backButtonDispatcher,
              onNavigationNotification: widget.onNavigationNotification,
              builder: _builder,
              title: widget.title,
              onGenerateTitle: widget.onGenerateTitle,
              color: widget.color ?? Colors.blue,
              locale: widget.locale,
              localeResolutionCallback: widget.localeResolutionCallback,
              localeListResolutionCallback: widget.localeListResolutionCallback,
              supportedLocales: widget.supportedLocales,
              showPerformanceOverlay: widget.showPerformanceOverlay,
              showSemanticsDebugger: widget.showSemanticsDebugger,
              debugShowCheckedModeBanner: widget.debugShowCheckedModeBanner,
              shortcuts: widget.shortcuts,
              actions: widget.actions,
              restorationScopeId: widget.restorationScopeId,
              localizationsDelegates: effectiveLocalizationsDelegates,
              textStyle: TextStyle(color: theme.colorScheme.foreground),
            ),
          );
        }

        return AnimatedTheme(
          data: mTheme,
          child: WidgetsApp(
            key: GlobalObjectKey(this),
            navigatorKey: widget.navigatorKey,
            navigatorObservers: widget.navigatorObservers!,
            home: widget.home,
            routes: widget.routes!,
            initialRoute: widget.initialRoute,
            onGenerateRoute: widget.onGenerateRoute,
            onGenerateInitialRoutes: widget.onGenerateInitialRoutes,
            onUnknownRoute: widget.onUnknownRoute,
            onNavigationNotification: widget.onNavigationNotification,
            builder: _builder,
            title: widget.title,
            onGenerateTitle: widget.onGenerateTitle,
            color: widget.color ?? Colors.blue,
            locale: widget.locale,
            localeResolutionCallback: widget.localeResolutionCallback,
            localeListResolutionCallback: widget.localeListResolutionCallback,
            supportedLocales: widget.supportedLocales,
            showPerformanceOverlay: widget.showPerformanceOverlay,
            showSemanticsDebugger: widget.showSemanticsDebugger,
            debugShowCheckedModeBanner: widget.debugShowCheckedModeBanner,
            shortcuts: widget.shortcuts,
            actions: widget.actions,
            restorationScopeId: widget.restorationScopeId,
            localizationsDelegates: effectiveLocalizationsDelegates,
            textStyle: TextStyle(color: theme.colorScheme.foreground),
            pageRouteBuilder:
                widget.pageRouteBuilder ??
                <T>(RouteSettings settings, WidgetBuilder builder) {
                  return MaterialPageRoute<T>(
                    settings: settings,
                    builder: builder,
                  );
                },
          ),
        );
      case ShadAppType.custom:
        return AnimatedTheme(
          data: mTheme,
          child: Builder(
            builder: (BuildContext context) {
              // Why are we surrounding a builder with a builder?
              //
              // The widget.builder may contain code that invokes
              // Theme.of(), which should return the theme we selected
              // above in AnimatedTheme. However, if we invoke
              // widget.builder() directly as the child of AnimatedTheme
              // then there is no Context separating them, and the
              // widget.builder() will not find the theme. Therefore, we
              // surround widget.builder with yet another builder so that
              // a context separates them and Theme.of() correctly
              // resolves to the theme we passed to AnimatedTheme.
              return widget.appBuilder!(context);
            },
          ),
        );
    }
  }
}
