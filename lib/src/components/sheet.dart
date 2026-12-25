import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:zuraffa_ui/src/components/dialog.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';
import 'package:zuraffa_ui/src/utils/motion.dart';
import 'package:zuraffa_ui/src/utils/position.dart';
part '../presentation/controllers/sheet_controller.dart';
part 'sheet/sheet_widget.dart';
part 'sheet/sheet_state.dart';
part 'sheet/sheet_build.dart';
part 'sheet/sheet_widgets.dart';

/// Shows a [ShadSheet], which is a modal bottom sheet implementation.
///
/// Returns a [Future] that resolves to the value (if any) that the sheet is
/// closed with.
Future<T?> showShadSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  ShadSheetSide? side,
  Color? backgroundColor,
  String barrierLabel = '',
  ShapeBorder? shape,
  Color barrierColor = const Color(0xcc000000),
  bool useRootNavigator = false,
  bool isDismissible = true,
  RouteSettings? routeSettings,
  Offset? anchorPoint,
  List<Effect<Object?>>? animateIn,
  List<Effect<Object?>>? animateOut,

  /// Whether the route occludes the routes behind it.
  /// When false, [MediaQuery.viewInsetsOf] from the host scaffold will be
  /// available in the sheet context, allowing keyboard-aware content.
  /// Defaults to false.
  bool? opaque = false,
}) {
  final theme = ShadTheme.of(context);
  final effectiveSide = side ?? theme.sheetTheme.side ?? ShadSheetSide.bottom;
  final defaultAnimateIn = switch (effectiveSide) {
    ShadSheetSide.top => const SlideEffect(
      begin: Offset(0, -1),
      end: Offset.zero,
      duration: ShadSheet.defaultEnterDuration,
      curve: ShadSheet.defaultAnimationCurve,
    ),
    ShadSheetSide.bottom => const SlideEffect(
      begin: Offset(0, 1),
      end: Offset.zero,
      duration: ShadSheet.defaultEnterDuration,
      curve: ShadSheet.defaultAnimationCurve,
    ),
    ShadSheetSide.left => const SlideEffect(
      begin: Offset(-1, 0),
      end: Offset.zero,
      duration: ShadSheet.defaultEnterDuration,
      curve: ShadSheet.defaultAnimationCurve,
    ),
    ShadSheetSide.right => const SlideEffect(
      begin: Offset(1, 0),
      end: Offset.zero,
      duration: ShadSheet.defaultEnterDuration,
      curve: ShadSheet.defaultAnimationCurve,
    ),
  };

  final effectiveAnimateIn =
      animateIn ?? theme.sheetTheme.animateIn ?? [defaultAnimateIn];

  final defaultAnimateOut = switch (effectiveSide) {
    ShadSheetSide.top => const SlideEffect(
      begin: Offset.zero,
      end: Offset(0, -1),
      duration: ShadSheet.defaultExitDuration,
      curve: ShadSheet.defaultAnimationCurve,
    ),
    ShadSheetSide.bottom => const SlideEffect(
      begin: Offset.zero,
      end: Offset(0, 1),
      duration: ShadSheet.defaultExitDuration,
      curve: ShadSheet.defaultAnimationCurve,
    ),
    ShadSheetSide.left => const SlideEffect(
      begin: Offset.zero,
      end: Offset(-1, 0),
      duration: ShadSheet.defaultExitDuration,
      curve: ShadSheet.defaultAnimationCurve,
    ),
    ShadSheetSide.right => const SlideEffect(
      begin: Offset.zero,
      end: Offset(1, 0),
      duration: ShadSheet.defaultExitDuration,
      curve: ShadSheet.defaultAnimationCurve,
    ),
  };

  final effectiveAnimateOut =
      animateOut ?? theme.sheetTheme.animateOut ?? [defaultAnimateOut];

  return showShadDialog(
    context: context,
    opaque: opaque ?? false,
    builder: (context) {
      final viewInsets = MediaQuery.viewInsetsOf(context);
      final padding = switch (effectiveSide) {
        ShadSheetSide.bottom => EdgeInsets.only(bottom: viewInsets.bottom),
        ShadSheetSide.top => EdgeInsets.only(top: viewInsets.top),
        ShadSheetSide.left => EdgeInsets.only(left: viewInsets.left),
        ShadSheetSide.right => EdgeInsets.only(right: viewInsets.right),
      };
      final hasInset = padding != EdgeInsets.zero;
      return AnimatedPadding(
        duration: const Duration(milliseconds: 200),
        curve: Curves.linearToEaseOut,
        padding: padding,
        child: MediaQuery.removeViewInsets(
          context: context,
          removeBottom: hasInset,
          removeTop: hasInset,
          removeLeft: hasInset,
          removeRight: hasInset,
          child: ShadSheetInheritedWidget(
            side: effectiveSide,
            child: builder(context),
          ),
        ),
      );
    },
    barrierColor: barrierColor,
    barrierLabel: barrierLabel,
    barrierDismissible: isDismissible,
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
    anchorPoint: anchorPoint,
    animateIn: effectiveAnimateIn,
    animateOut: effectiveAnimateOut,
  );
}

/// Inherited widget to provide [ShadSheetSide] down the widget tree.
class ShadSheetInheritedWidget extends InheritedWidget {
  const ShadSheetInheritedWidget({
    super.key,
    required super.child,
    required this.side,
  });

  /// {@template ShadSheet.side}
  /// The side from which the sheet slides in.
  /// {@endtemplate}
  final ShadSheetSide side;

  /// Retrieves the [ShadSheetSide] from the nearest [ShadSheetInheritedWidget]
  /// ancestor.
  static ShadSheetSide of(BuildContext context) {
    final inherited =
        context
                .getElementForInheritedWidgetOfExactType<
                  ShadSheetInheritedWidget
                >()!
                .widget
            as ShadSheetInheritedWidget;
    return inherited.side;
  }

  @override
  bool updateShouldNotify(covariant InheritedWidget oldWidget) => false;
}

/// Enum representing the side from which the [ShadSheet] slides in.
enum ShadSheetSide {
  /// Sheet slides in from the top.
  top,

  /// Sheet slides in from the right.
  right,

  /// Sheet slides in from the bottom.
  bottom,

  /// Sheet slides in from the left.
  left;

  /// Whether the sheet slides along the vertical axis.
  bool get isVertical =>
      this == ShadSheetSide.top || this == ShadSheetSide.bottom;

  /// Converts the [ShadSheetSide] to an [Alignment].
  Alignment toAlignment() {
    return switch (this) {
      ShadSheetSide.top => Alignment.topCenter,
      ShadSheetSide.bottom => Alignment.bottomCenter,
      ShadSheetSide.left => Alignment.topLeft,
      ShadSheetSide.right => Alignment.topRight,
    };
  }

  /// Converts the [ShadSheetSide] to an edge-centered [Alignment]. Unlike
  /// [toAlignment], left/right return [Alignment.centerLeft]/[Alignment.centerRight]
  /// so a partial-size sheet sits vertically centered on its edge rather
  /// than at the corner.
  Alignment toEdgeAlignment() {
    return switch (this) {
      ShadSheetSide.top => Alignment.topCenter,
      ShadSheetSide.bottom => Alignment.bottomCenter,
      ShadSheetSide.left => Alignment.centerLeft,
      ShadSheetSide.right => Alignment.centerRight,
    };
  }

  /// Returns the alignment for the inner [ShadDialog] in expandable mode.
  ///
  /// Aligns the content cluster adjacent to the drag pill so there is no
  /// gap between the pill and the visible content area.
  Alignment toInnerExpandableAlignment() {
    return switch (this) {
      ShadSheetSide.bottom => Alignment.topCenter,
      ShadSheetSide.top => Alignment.bottomCenter,
      ShadSheetSide.left => Alignment.centerRight,
      ShadSheetSide.right => Alignment.centerLeft,
    };
  }
}

/// Builds the drag handle widget for [ShadSheet] expandable mode.
///
/// Receives the current [ShadSheetSide] so the handle can adapt its
/// shape or orientation to the sheet side. Returning a widget from
/// this builder replaces the default pill entirely.
typedef ShadSheetDragHandleBuilder =
    Widget Function(BuildContext context, ShadSheetSide side);

/// A callback for when the user begins dragging the sheet.
///
/// Used by [ShadSheet.onDragStart].
typedef SheetDragStartHandler = void Function(DragStartDetails details);

/// A callback for when the user stops dragging the sheet.
///
/// Used by [ShadSheet.onDragEnd].
typedef SheetDragEndHandler =
    void Function(
      DragEndDetails details, {
      required bool isClosing,
    });

// Shifts a [ShadPosition] by [insets], leaving null axes null so Positioned
// stays un-anchored on those axes.
ShadPosition _shiftPosition(ShadPosition base, EdgeInsets insets) {
  return ShadPosition(
    top: base.top != null ? base.top! + insets.top : null,
    bottom: base.bottom != null ? base.bottom! + insets.bottom : null,
    left: base.left != null ? base.left! + insets.left : null,
    right: base.right != null ? base.right! + insets.right : null,
  );
}
