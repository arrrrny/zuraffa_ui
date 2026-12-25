part of '../dialog.dart';

/// {@template ShadDialogRoute}
/// A custom dialog route that allows specifying a `reverseTransitionDuration`.
/// {@macro flutter.widgets.ModalRoute.barrierDismissible}
///
/// Used internally by [showShadDialog].
/// {@endtemplate}
class ShadDialogRoute<T> extends PopupRoute<T> {
  /// {@macro ShadDialogRoute}
  ShadDialogRoute({
    required this.pageBuilder,
    this.barrierDismissible = true,
    this.barrierLabel,
    this.barrierColor = const Color(0x80000000),
    this.transitionDuration = const Duration(milliseconds: 200),
    this.reverseTransitionDuration = const Duration(milliseconds: 200),
    this.transitionBuilder,
    this.anchorPoint,
    this.opaque = false,
    super.settings,
  });

  final WidgetBuilder pageBuilder;

  @override
  final bool barrierDismissible;

  @override
  final String? barrierLabel;

  @override
  final Color? barrierColor;

  @override
  final Duration transitionDuration;

  @override
  final Duration reverseTransitionDuration;

  final RouteTransitionsBuilder? transitionBuilder;

  final Offset? anchorPoint;

  @override
  final bool opaque;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return Builder(builder: pageBuilder);
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (transitionBuilder != null) {
      return transitionBuilder!(context, animation, secondaryAnimation, child);
    }
    return FadeTransition(
      opacity: animation,
      child: child,
    );
  }
}

/// Displays a [ShadDialog] as a modal dialog with animation.
///
/// Shows a dialog with customizable barrier and animation properties, returning
/// a [Future] with the result when the dialog is dismissed.
Future<T?> showShadDialog<T>({
  /// The build context in which to show the dialog.
  required BuildContext context,

  /// The builder function to create the dialog content.
  required WidgetBuilder builder,

  /// Whether the dialog can be dismissed by tapping outside the barrier.
  /// Defaults to true.
  bool barrierDismissible = true,

  /// The color of the barrier behind the dialog.
  /// Defaults to a semi-transparent black (0xcc000000).
  Color barrierColor = const Color(0xcc000000),

  /// The accessibility label for the barrier.
  /// Defaults to an empty string.
  String barrierLabel = '',

  /// Whether to use the root navigator for routing.
  /// Defaults to true.
  bool useRootNavigator = true,

  /// Optional route settings for navigation.
  RouteSettings? routeSettings,

  /// The anchor point for positioning the dialog.
  Offset? anchorPoint,

  /// The animation effects when the dialog appears.
  /// Defaults to fade and scale-in if not specified.
  List<Effect<Object?>>? animateIn,

  /// The animation effects when the dialog disappears.
  /// Defaults to fade and scale-out if not specified.
  List<Effect<Object?>>? animateOut,

  /// The variant of the dialog to display.
  /// Defaults to [ShadDialogVariant.primary].
  ShadDialogVariant variant = ShadDialogVariant.primary,

  /// Whether the route occludes the routes behind it.
  /// When false, [MediaQuery.viewInsetsOf] from the host scaffold will be
  /// available in the dialog context, allowing keyboard-aware content.
  /// Defaults to true (standard dialog behavior).
  bool opaque = false,
}) {
  final theme = ShadTheme.of(context);
  final effectiveDialogTheme = switch (variant) {
    ShadDialogVariant.primary => theme.primaryDialogTheme,
    ShadDialogVariant.alert => theme.alertDialogTheme,
  };

  final effectiveAnimateIn =
      animateIn ??
      effectiveDialogTheme.animateIn ??
      const [
        FadeEffect(),
        ScaleEffect(begin: Offset(.95, .95), end: Offset(1, 1)),
      ];

  final effectiveAnimateOut =
      animateOut ??
      effectiveDialogTheme.animateOut ??
      const [
        FadeEffect(begin: 1, end: 0),
        ScaleEffect(begin: Offset(1, 1), end: Offset(.95, .95)),
      ];

  /// Returns the maximum duration(including delay) from
  /// the list of [Effect]s.
  Duration maxCompletionDuration(List<Effect<Object?>> effects) {
    if (effects.isEmpty) return Duration.zero;

    return effects.fold<Duration>(
      Duration.zero, // start with zero
      (max, effect) {
        final effectTotal =
            (effect.delay ?? Duration.zero) +
            (effect.duration ?? Animate.defaultDuration);
        return effectTotal > max ? effectTotal : max;
      },
    );
  }

  return Navigator.of(context, rootNavigator: useRootNavigator).push(
    ShadDialogRoute(
      pageBuilder: builder,
      barrierColor: barrierColor,
      barrierDismissible: barrierDismissible,
      barrierLabel: barrierLabel,
      anchorPoint: anchorPoint,
      settings: routeSettings,
      opaque: opaque,
      // Reduced motion collapses the travel to zero: the route still opens
      // and closes, it just does not animate.
      transitionDuration: zfaMotionDuration(
        context,
        maxCompletionDuration(effectiveAnimateIn),
      ),
      reverseTransitionDuration: zfaMotionDuration(
        context,
        maxCompletionDuration(effectiveAnimateOut),
      ),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        if (animation.status == AnimationStatus.completed) {
          return child;
        }
        final animateIn = animation.status == AnimationStatus.forward;
        return ShadAnimate(
          effects: animateIn ? effectiveAnimateIn : effectiveAnimateOut,
          child: child,
        );
      },
    ),
  );
}

/// Variants available for the [ShadDialog] widget.
enum ShadDialogVariant {
  primary,
  alert,
}
