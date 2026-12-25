part of '../app.dart';

/// Describes how [Scrollable] widgets behave for [ShadApp]s.
///
/// {@macro flutter.widgets.scrollBehavior}
///
/// When using the desktop platform, if the [Scrollable] widget scrolls in the
/// [Axis.vertical], a [Scrollbar] is applied.
///
/// See also:
///
///  * [ScrollBehavior], the default scrolling behavior extended by this class.
/// By default we will use [CupertinoScrollbar] for iOS and macOS platforms
/// for windows and Linux [Scrollbar]
/// for Android and Fuchsia we will return the child
class ShadScrollBehavior extends ScrollBehavior {
  /// Creates a ShadScrollBehavior that decorates [Scrollable]s with
  /// [Scrollbar]s based on the current platform and provided
  /// [ScrollableDetails].
  const ShadScrollBehavior();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    switch (axisDirectionToAxis(details.direction)) {
      case Axis.horizontal:
        return child;
      case Axis.vertical:
        switch (getPlatform(context)) {
          case TargetPlatform.macOS:
          case TargetPlatform.iOS:
            return CupertinoScrollbar(
              controller: details.controller,
              child: child,
            );
          case TargetPlatform.linux:
          case TargetPlatform.windows:
            return Scrollbar(
              controller: details.controller,
              child: child,
            );
          case TargetPlatform.android:
          case TargetPlatform.fuchsia:
            return child;
        }
    }
  }
}

/// {@template ShadAppBuilder}
/// The builder for an `*App` instance.
///
/// Must be placed in the builder of the `*App` widget.
/// {@endtemplate}
class ShadAppBuilder extends StatelessWidget {
  /// {@macro ShadAppBuilder}
  const ShadAppBuilder({
    super.key,
    this.builder,
    this.child,
    this.backgroundColor,
  });

  final TransitionBuilder? builder;
  final Widget? child;

  /// {@template ShadAppBuilder.backgroundColor}
  /// The background color of the page, defaults to
  /// `ShadTheme.of(context).colorScheme.background`.
  /// {@endtemplate}
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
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
    return Builder(
      builder: (BuildContext context) {
        // The reason for wrapping the [child] with `ShadToaster` and
        // `ShadSonner`
        // is to ensures that any `InheritedWidget`s introduced by the [builder]
        // (such as `Directionality`) are inherited by the toaster and sonner.
        final effectiveChild = child != null
            ? ShadToaster(child: ShadSonner(child: child!))
            : child;
        return ColoredBox(
          color:
              backgroundColor ?? ShadTheme.of(context).colorScheme.background,
          child: builder?.call(context, effectiveChild) ?? effectiveChild,
        );
      },
    );
  }
}

TextTheme applyGoogleFontToTextTheme(
  TextTheme textTheme, {
  GoogleFontBuilder? googleFontBuilder,
}) {
  if (googleFontBuilder == null) return textTheme;
  return TextTheme(
    displayLarge: GoogleFontTextStyle(
      (textTheme.displayLarge ?? const TextStyle()).omitFamilyAndPackage,
      builder: googleFontBuilder,
      overrideFamilyWithBuilder: true,
    ),
    displayMedium: GoogleFontTextStyle(
      (textTheme.displayMedium ?? const TextStyle()).omitFamilyAndPackage,
      builder: googleFontBuilder,
      overrideFamilyWithBuilder: true,
    ),
    displaySmall: GoogleFontTextStyle(
      (textTheme.displaySmall ?? const TextStyle()).omitFamilyAndPackage,
      builder: googleFontBuilder,
      overrideFamilyWithBuilder: true,
    ),
    headlineLarge: GoogleFontTextStyle(
      (textTheme.headlineLarge ?? const TextStyle()).omitFamilyAndPackage,
      builder: googleFontBuilder,
      overrideFamilyWithBuilder: true,
    ),
    headlineMedium: GoogleFontTextStyle(
      (textTheme.headlineMedium ?? const TextStyle()).omitFamilyAndPackage,
      builder: googleFontBuilder,
      overrideFamilyWithBuilder: true,
    ),
    headlineSmall: GoogleFontTextStyle(
      (textTheme.headlineSmall ?? const TextStyle()).omitFamilyAndPackage,
      builder: googleFontBuilder,
      overrideFamilyWithBuilder: true,
    ),
    titleLarge: GoogleFontTextStyle(
      (textTheme.titleLarge ?? const TextStyle()).omitFamilyAndPackage,
      builder: googleFontBuilder,
      overrideFamilyWithBuilder: true,
    ),
    titleMedium: GoogleFontTextStyle(
      (textTheme.titleMedium ?? const TextStyle()).omitFamilyAndPackage,
      builder: googleFontBuilder,
      overrideFamilyWithBuilder: true,
    ),
    titleSmall: GoogleFontTextStyle(
      (textTheme.titleSmall ?? const TextStyle()).omitFamilyAndPackage,
      builder: googleFontBuilder,
      overrideFamilyWithBuilder: true,
    ),
    bodyLarge: GoogleFontTextStyle(
      (textTheme.bodyLarge ?? const TextStyle()).omitFamilyAndPackage,
      builder: googleFontBuilder,
      overrideFamilyWithBuilder: true,
    ),
    bodyMedium: GoogleFontTextStyle(
      (textTheme.bodyMedium ?? const TextStyle()).omitFamilyAndPackage,
      builder: googleFontBuilder,
      overrideFamilyWithBuilder: true,
    ),
    bodySmall: GoogleFontTextStyle(
      (textTheme.bodySmall ?? const TextStyle()).omitFamilyAndPackage,
      builder: googleFontBuilder,
      overrideFamilyWithBuilder: true,
    ),
    labelLarge: GoogleFontTextStyle(
      (textTheme.labelLarge ?? const TextStyle()).omitFamilyAndPackage,
      builder: googleFontBuilder,
      overrideFamilyWithBuilder: true,
    ),
    labelMedium: GoogleFontTextStyle(
      (textTheme.labelMedium ?? const TextStyle()).omitFamilyAndPackage,
      builder: googleFontBuilder,
      overrideFamilyWithBuilder: true,
    ),
    labelSmall: GoogleFontTextStyle(
      (textTheme.labelSmall ?? const TextStyle()).omitFamilyAndPackage,
      builder: googleFontBuilder,
      overrideFamilyWithBuilder: true,
    ),
  );
}
