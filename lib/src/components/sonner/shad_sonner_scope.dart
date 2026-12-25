part of '../sonner.dart';

///
/// Allows descendants to access the toaster state via [ShadSonner.of] or
/// [ShadSonner.maybeOf] for showing and hiding toasts.
class ShadSonnerScope extends InheritedWidget {
  /// Creates a scope widget that holds the [ShadSonnerState] and child.
  const ShadSonnerScope({
    super.key,
    required super.child,
    required this.shadMessengerState,
  });

  /// The [ShadSonnerState] instance managing toast display.
  final ShadSonnerState shadMessengerState;

  @override
  bool updateShouldNotify(ShadSonnerScope oldWidget) =>
      shadMessengerState != oldWidget.shadMessengerState;
}

/// A widget that manages and displays toasts within the widget tree.
///
/// The [ShadSonner] widget acts as a provider for toast notifications,
/// displaying them as overlays on top of its child widget. It uses an
/// [InheritedWidget] to allow descendants to access its state and show toasts
/// via [ShadSonner.of].
class ShadSonner extends StatefulWidget {
  /// Creates a toaster widget that wraps the provided child.
  const ShadSonner({
    super.key,
    required this.child,
    this.visibleToastsAmount,
    this.alignment,
    this.padding,
    this.expandedGap,
    this.collapsedGap,
    this.scaleFactor,
    this.animationDuration,
    this.animationCurve,
  });

  /// The widget below the toaster in the tree, over which toasts are displayed.
  /// Typically the main app content.
  final Widget child;

  /// {@template ShadSonner.visible_toasts_amount}
  /// The maximum number of toasts that can be displayed at once.
  ///
  /// Defaults to 3 if not provided. Non-positive values are tolerated:
  /// showing a toast never reads an empty list.
  /// {@endtemplate}
  final int? visibleToastsAmount;

  /// {@template ShadSonner.alignment}
  /// The alignment of the toasts within the widget.
  ///
  /// Defaults to [Alignment.bottomRight] if not provided.
  /// {@endtemplate}
  final AlignmentGeometry? alignment;

  /// {@template ShadSonner.padding}
  /// The padding around the toasts.
  ///
  /// Defaults to [EdgeInsets.all(16)] if not provided.
  /// {@endtemplate}
  final EdgeInsetsGeometry? padding;

  /// {@template ShadSonner.expandedGap}
  /// The gap between toasts in the expanded state.
  ///
  /// Defaults to 8.0 if not provided.
  /// {@endtemplate}
  final double? expandedGap;

  /// {@template ShadSonner.collapsedGap}
  /// The gap between toasts in the collapsed state.
  ///
  /// Defaults to 16.0 if not provided.
  /// {@endtemplate}
  final double? collapsedGap;

  /// {@template ShadSonner.scaleFactor}
  /// The scale factor for the toasts when they are collapsed.
  /// The scale factor is applied to the width and height of the toasts.
  /// The most recent toast will have no scale factor.
  /// The second toast will be scaled to `0.95` if the `scaleFactor` is `0.05`
  /// (1 - 0.05).
  /// The third toast will be scaled to `0.90` if the `scaleFactor` is `0.05`
  /// (1 - 0.05 * 2).
  ///
  /// Defaults to 0.05 if not provided.
  /// {@endtemplate}
  final double? scaleFactor;

  /// {@template ShadSonner.animationDuration}
  /// The duration of the animation when showing and hiding toasts.
  ///
  /// Defaults to 300 milliseconds if not provided.
  /// {@endtemplate}
  final Duration? animationDuration;

  /// {@template ShadSonner.animationCurve}
  /// The curve used for the animation when showing and hiding toasts.
  ///
  /// Defaults to [Cubic(0.215, 0.61, 0.355, 1)] if not provided.
  /// {@endtemplate}
  final Curve? animationCurve;

  @override
  State<ShadSonner> createState() => ShadSonnerState();

  /// Retrieves the [ShadSonnerState] from the nearest [ShadSonner] ancestor.
  ///
  /// Throws a [FlutterError] if no [ShadSonner] is found in the widget tree.
  static ShadSonnerState of(BuildContext context) {
    final provider = maybeOf(context);
    if (provider == null) {
      throw FlutterError(
        '''Could not find ShadSonner InheritedWidget in the ancestor widget tree.''',
      );
    }
    return provider;
  }

  /// Attempts to retrieve the [ShadSonnerState] from the nearest [ShadSonner]
  /// ancestor.
  ///
  /// Returns null if no [ShadSonner] is found, allowing optional access.
  static ShadSonnerState? maybeOf(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ShadSonnerScope>();
    return scope?.shadMessengerState;
  }
}

class ToastInfo {
  ToastInfo({
    required this.id,
    required this.toast,
    required this.controller,
    this.visible = true,
    this.temporarelyHide = false,
  });

  final Object id;
  final ShadToast toast;
  final AnimationController controller;
  bool visible;
  bool temporarelyHide;
  Timer? timer;
}
