import 'dart:async';
import 'dart:math' as math;

import 'package:boxy/boxy.dart';
import 'package:collection/collection.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:zuraffa_ui/src/components/toast.dart';
import 'package:zuraffa_ui/src/theme/components/sonner.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';
import 'package:zuraffa_ui/src/utils/animate.dart';
import 'package:zuraffa_ui/src/utils/motion.dart';
import 'package:zuraffa_ui/src/utils/mouse_area.dart';
import 'package:zuraffa_ui/src/utils/responsive.dart';

part 'sonner/sonner_state.dart';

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

/// Renders the layout of the toasts, stacking them when animation is at 0, and
/// arranging them like in a column when animation is at 1.
///
/// The [collapsedGap] is the gap between toasts when they are stacked, and the
/// [expandedGap] is the gap between toasts when they expanded.
class SonnerBoxy extends BoxyDelegate {
  SonnerBoxy({
    required this.animation,
    this.collapsedGap = 16,
    this.expandedGap = 8,
  }) : super(relayout: animation);

  final Animation<double> animation;
  // Gap between toasts in expanded state
  final double expandedGap;
  // Gap between toasts in collapsed state
  final double collapsedGap;

  @override
  Size layout() {
    if (children.isEmpty) return Size.zero;

    // Step 1: Calculate the intrinsic sizes of all children
    final widths = <double>[];
    final heights = <double>[];
    for (final child in children) {
      final width = child.render.getMaxIntrinsicWidth(double.infinity);
      widths.add(width);
      final height = child.render.getMaxIntrinsicHeight(width);
      heights.add(height);
    }

    // Step 2: Determine the max width of the layout
    final maxWidth = math.max(
      widths.reduce(math.max),
      constraints.maxWidth,
    );

    final frontToastHeight = heights.last;

    // Step 3: Layout children with height normalization in collapsed mode
    // When collapsed, all toasts should match the front toast's height
    // to create a uniform stacked appearance.
    for (var i = 0; i < children.length; i++) {
      final child = children[i];
      final naturalHeight = heights[i];
      final isFrontToast = i == children.length - 1;

      // Interpolate height: collapsed uses front toast height, expanded uses
      // natural height
      final targetHeight = isFrontToast
          ? naturalHeight
          : frontToastHeight +
                (naturalHeight - frontToastHeight) * animation.value;

      child.layout(
        constraints.copyWith(
          minHeight: targetHeight,
          maxHeight: targetHeight,
        ),
      );
    }

    final totalHeightExpanded =
        heights.fold<double>(0, (a, b) => a + b) +
        expandedGap * (heights.length - 1);
    // Calculate collapsed height (when all toasts are stacked)
    final totalHeightCollapsed =
        frontToastHeight + (heights.length - 1) * collapsedGap;

    // Interpolate between collapsed and expanded height based on animation
    final currentHeight =
        totalHeightCollapsed +
        (totalHeightExpanded - totalHeightCollapsed) * animation.value;

    // Step 4: Position the children based on the animation value
    final numChildren = children.length;

    for (final (i, child) in children.indexed) {
      double targetY;

      if (i == numChildren - 1) {
        targetY = currentHeight - frontToastHeight;
      } else {
        final expandedY =
            heights.sublist(0, i).fold<double>(0, (a, b) => a + b) +
            expandedGap * i;
        final collapsedY =
            currentHeight -
            frontToastHeight -
            (numChildren - 1 - i) * collapsedGap;
        targetY = collapsedY + (expandedY - collapsedY) * animation.value;
      }
      targetY = math.max(0, targetY);
      child.position(Offset(0, targetY));
    }

    // Step 5: Return the total size of the layout
    return Size(maxWidth, currentHeight);
  }
}
