part of '../sheet.dart';

class ShadSheet extends StatefulWidget {
  /// {@macro ShadSheet}
  const ShadSheet({
    super.key,
    this.title,
    this.description,
    this.child,
    this.actions = const [],
    this.constraints,
    this.expandCrossSide,
    this.closeIcon,
    this.closeIconData,
    this.closeIconPosition,
    this.radius,
    this.backgroundColor,
    this.expandActionsWhenTiny,
    this.padding,
    this.gap,
    this.actionsAxis,
    this.actionsMainAxisSize,
    this.actionsMainAxisAlignment,
    this.actionsVerticalDirection,
    this.border,
    this.shadows,
    this.removeBorderRadiusWhenTiny,
    this.titleStyle,
    this.descriptionStyle,
    this.titleTextAlign,
    this.descriptionTextAlign,
    this.mainAxisAlignment,
    this.crossAxisAlignment,
    this.scrollable,
    this.scrollPadding,
    this.draggable,
    this.onClosing,
    this.onDragStart,
    this.onDragEnd,
    this.animationController,
    this.isScrollControlled = false,
    this.minFlingVelocity,
    this.closeProgressThreshold,
    this.enterDuration = const Duration(milliseconds: 250),
    this.exitDuration = const Duration(milliseconds: 200),
    this.disabledScrollControlMaxRatio,
    this.useSafeArea,
    this.titlePinned,
    this.descriptionPinned,
    this.actionsPinned,
    this.expandable,
    this.initialSize,
    this.minSize,
    this.maxSize,
    this.snap,
    this.snapSizes,
    this.snapAnimationDuration,
    this.snapAnimationCurve,
    this.snapFlingVelocity,
    this.dragHandle,
    this.dragHandleBuilder,
    this.showDragHandle,
    this.dragHandleExtent,
    this.onSizeChanged,
    this.controller,
  }) : assert(
         initialSize == null || (initialSize >= 0.0 && initialSize <= 1.0),
         'initialSize must be in [0.0, 1.0]',
       ),
       assert(
         minSize == null || (minSize >= 0.0 && minSize <= 1.0),
         'minSize must be in [0.0, 1.0]',
       ),
       assert(
         maxSize == null || (maxSize >= 0.0 && maxSize <= 1.0),
         'maxSize must be in [0.0, 1.0]',
       ),
       assert(
         minSize == null || maxSize == null || minSize <= maxSize,
         'minSize must be <= maxSize',
       ),
       assert(
         initialSize == null || minSize == null || initialSize >= minSize,
         'initialSize must be >= minSize',
       ),
       assert(
         initialSize == null || maxSize == null || initialSize <= maxSize,
         'initialSize must be <= maxSize',
       );

  /// Default open-transition duration for sheets shown via [showShadSheet].
  /// Matches Material's `BottomSheet` enter timing. Override per call via
  /// `animateIn`, or globally via `ShadSheetTheme.animateIn`.
  static const defaultEnterDuration = Duration(milliseconds: 250);

  /// Default close-transition duration for sheets shown via [showShadSheet].
  /// Matches Material's `BottomSheet` exit timing. Override per call via
  /// `animateOut`, or globally via `ShadSheetTheme.animateOut`.
  static const defaultExitDuration = Duration(milliseconds: 200);

  /// Default easing for the open/close transitions of sheets shown via
  /// [showShadSheet]. M3 `emphasizedDecelerate` token — recommended by the
  /// Material 3 motion spec for sheets and dialogs entering view.
  static const defaultAnimationCurve = Cubic(0.05, 0.7, 0.1, 1);

  /// {@template ShadSheet.title}
  /// The title widget of the sheet, typically displayed at the top.
  /// {@endtemplate}
  final Widget? title;

  /// {@template ShadSheet.description}
  /// The description widget, providing more context under the title.
  /// {@endtemplate}
  final Widget? description;

  /// {@template ShadSheet.child}
  /// The main content of the sheet.
  /// {@endtemplate}
  final Widget? child;

  /// {@template ShadSheet.actions}
  /// List of action widgets, typically buttons, displayed at the bottom or side
  /// of the sheet.
  /// {@endtemplate}
  final List<Widget> actions;

  /// {@template ShadSheet.constraints}
  /// Constraints for the sheet's size.
  /// {@endtemplate}
  final BoxConstraints? constraints;

  /// {@template ShadSheet.expandCrossSide}
  /// Whether to expand the sheet to the full width/height of the screen along the cross axis.
  /// {@endtemplate}
  final bool? expandCrossSide;

  /// {@template ShadSheet.closeIcon}
  /// Custom close icon widget.
  /// {@endtemplate}
  final Widget? closeIcon;

  /// {@template ShadSheet.closeIconData}
  /// Icon data for the default close icon.
  /// {@endtemplate}
  final IconData? closeIconData;

  /// {@template ShadSheet.closeIconPosition}
  /// Position of the close icon.
  /// {@endtemplate}
  final ShadPosition? closeIconPosition;

  /// {@template ShadSheet.radius}
  /// Border radius of the sheet.
  /// {@endtemplate}
  final BorderRadius? radius;

  /// {@template ShadSheet.backgroundColor}
  /// Background color of the sheet.
  /// {@endtemplate}
  final Color? backgroundColor;

  /// {@template ShadSheet.expandActionsWhenTiny}
  /// Whether to expand actions to full width when the screen is tiny.
  /// {@endtemplate}
  final bool? expandActionsWhenTiny;

  /// {@template ShadSheet.padding}
  /// Padding around the content of the sheet.
  ///
  /// When [useSafeArea] is true, the sheet merges the relevant safe-area
  /// insets into this padding before passing it to the underlying
  /// [ShadDialog], for both expandable and non-expandable sheets. This
  /// lets the sheet's own background cover the notch / home-indicator
  /// / gesture bar instead of leaving a gap where the barrier color
  /// shows through, while content stays inset; widget inspectors that
  /// read the dialog's padding at runtime will see the merged value,
  /// not the raw value set here.
  /// {@endtemplate}
  final EdgeInsetsGeometry? padding;

  /// {@template ShadSheet.gap}
  /// Vertical gap between title, description, child, and actions.
  /// {@endtemplate}
  final double? gap;

  /// {@template ShadSheet.actionsAxis}
  /// Axis for arranging actions.
  /// {@endtemplate}
  final Axis? actionsAxis;

  /// {@template ShadSheet.actionsMainAxisSize}
  /// Main axis size for actions.
  /// {@endtemplate}
  final MainAxisSize? actionsMainAxisSize;

  /// {@template ShadSheet.actionsMainAxisAlignment}
  /// Main axis alignment for actions.
  /// {@endtemplate}
  final MainAxisAlignment? actionsMainAxisAlignment;

  /// {@template ShadSheet.actionsVerticalDirection}
  /// Vertical direction for actions.
  /// {@endtemplate}
  final VerticalDirection? actionsVerticalDirection;

  /// {@template ShadSheet.border}
  /// Border of the sheet.
  /// {@endtemplate}
  final BoxBorder? border;

  /// {@template ShadSheet.shadows}
  /// List of shadows for the sheet.
  /// {@endtemplate}
  final List<BoxShadow>? shadows;

  /// {@template ShadSheet.removeBorderRadiusWhenTiny}
  /// Whether to remove border radius when the screen is tiny.
  /// {@endtemplate}
  final bool? removeBorderRadiusWhenTiny;

  /// {@template ShadSheet.titleStyle}
  /// Style for the title text.
  /// {@endtemplate}
  final TextStyle? titleStyle;

  /// {@template ShadSheet.descriptionStyle}
  /// Style for the description text.
  /// {@endtemplate}
  final TextStyle? descriptionStyle;

  /// {@template ShadSheet.titleTextAlign}
  /// Text alignment for the title.
  /// {@endtemplate}
  final TextAlign? titleTextAlign;

  /// {@template ShadSheet.descriptionTextAlign}
  /// Text alignment for the description.
  /// {@endtemplate}
  final TextAlign? descriptionTextAlign;

  /// {@template ShadSheet.mainAxisAlignment}
  /// Main axis alignment for the sheet's content.
  /// {@endtemplate}
  final MainAxisAlignment? mainAxisAlignment;

  /// {@template ShadSheet.crossAxisAlignment}
  /// Cross axis alignment for the sheet's content.
  /// {@endtemplate}
  final CrossAxisAlignment? crossAxisAlignment;

  /// {@template ShadSheet.scrollable}
  /// Whether the sheet's content is scrollable.
  /// {@endtemplate}
  final bool? scrollable;

  /// {@template ShadSheet.scrollPadding}
  /// Padding for scrollable content.
  /// {@endtemplate}
  final EdgeInsetsGeometry? scrollPadding;

  /// {@template ShadSheet.draggable}
  /// Whether the sheet is draggable, allowing dismissal by dragging.
  /// Defaults to false.
  /// {@endtemplate}
  final bool? draggable;

  /// {@template ShadSheet.isScrollControlled}
  /// Whether the sheet is scroll controlled, allowing it to expand to full
  /// screen if content is taller.
  /// Defaults to false.
  /// {@endtemplate}
  final bool isScrollControlled;

  /// {@template ShadSheet.onClosing}
  /// Called when the sheet begins to close.
  ///
  /// A sheet might be prevented from closing (e.g., by user
  /// interaction) even after this callback is called. For this reason, this
  /// callback might be call multiple times for a given sheet.
  /// {@endtemplate}
  final VoidCallback? onClosing;

  /// {@template ShadSheet.onDragStart}
  /// Called when the user begins dragging the sheet vertically, if
  /// [draggable] is true.
  ///
  /// Would typically be used to change the sheet animation curve so
  /// that it tracks the user's finger accurately.
  /// {@endtemplate}
  final SheetDragStartHandler? onDragStart;

  /// {@template ShadSheet.onDragEnd}
  /// Called when the user stops dragging the sheet, if [draggable]
  /// is true.
  ///
  /// Would typically be used to reset the sheet animation curve, so
  /// that it animates non-linearly. Called before [onClosing] if the
  /// sheet is closing.
  /// {@endtemplate}
  final SheetDragEndHandler? onDragEnd;

  /// {@template ShadSheet.animationController}
  /// The animation controller that controls the sheet's entrance and
  /// exit animations.
  ///
  /// The Sheet widget will manipulate the position of this animation, it
  /// is not just a passive observer.
  /// {@endtemplate}
  final AnimationController? animationController;

  /// {@template ShadSheet.minFlingVelocity}
  /// The minimum velocity to initiate a fling.
  ///
  /// Defaults to 700.
  /// {@endtemplate}
  final double? minFlingVelocity;

  /// {@template ShadSheet.closeProgressThreshold}
  /// The threshold for determining whether the sheet is closing.
  ///
  /// Defaults to 0.5.
  /// {@endtemplate}
  final double? closeProgressThreshold;

  /// {@template ShadSheet.enterDuration}
  /// The duration of the sheet's entrance animation.
  ///
  /// Defaults to 250ms.
  /// {@endtemplate}
  final Duration enterDuration;

  /// {@template ShadSheet.exitDuration}
  /// The duration of the sheet's exit animation.
  ///
  /// Defaults to 200ms.
  /// {@endtemplate}
  final Duration exitDuration;

  /// {@template ShadSheet.disabledScrollControlMaxRatio}
  /// The maximum ratio of the sheet's height when is not scroll controlled.
  /// Defaults to 9/16. Has no effect when [draggable] is false.
  /// {@endtemplate}
  final double? disabledScrollControlMaxRatio;

  /// {@macro ShadDialog.useSafeArea}
  final bool? useSafeArea;

  /// {@macro ShadDialog.titlePinned}
  final bool? titlePinned;

  /// {@macro ShadDialog.descriptionPinned}
  final bool? descriptionPinned;

  /// {@macro ShadDialog.actionsPinned}
  final bool? actionsPinned;

  /// {@template ShadSheet.expandable}
  /// Whether the sheet is expandable/resizable by dragging the handle.
  /// When true, a drag handle is shown and the sheet can be resized.
  /// Defaults to false.
  /// {@endtemplate}
  final bool? expandable;

  /// {@template ShadSheet.initialSize}
  /// The initial size of the sheet as a fraction of screen height (vertical
  /// sides) or screen width (horizontal sides). Defaults to 0.5.
  ///
  /// When a [controller] is supplied, this value is ignored — the controller
  /// is the single source of truth for size and is not mutated on mount or
  /// on prop updates.
  /// {@endtemplate}
  final double? initialSize;

  /// {@template ShadSheet.minSize}
  /// The minimum size the sheet can be dragged to. Defaults to 0.25.
  /// {@endtemplate}
  final double? minSize;

  /// {@template ShadSheet.maxSize}
  /// The maximum size the sheet can be dragged to. Defaults to 1.0.
  /// {@endtemplate}
  final double? maxSize;

  /// {@template ShadSheet.snap}
  /// Whether the sheet snaps to stops after a drag. Defaults to false.
  /// {@endtemplate}
  final bool? snap;

  /// {@template ShadSheet.snapSizes}
  /// The size stops the sheet snaps to. Defaults to
  /// [minSize, initialSize, maxSize] when null.
  /// {@endtemplate}
  final List<double>? snapSizes;

  /// {@template ShadSheet.snapAnimationDuration}
  /// Duration of the snap animation. Defaults to 250ms.
  /// {@endtemplate}
  final Duration? snapAnimationDuration;

  /// {@template ShadSheet.snapAnimationCurve}
  /// Curve of the snap animation. Defaults to [Curves.easeInOut].
  /// {@endtemplate}
  final Curve? snapAnimationCurve;

  /// {@template ShadSheet.snapFlingVelocity}
  /// Minimum velocity (px/s) in the resize axis to treat a drag release as a
  /// fling. Flings always target [maxSize] or [minSize], ignoring [snapSizes],
  /// so reaching the full screen requires [maxSize] to be `1.0`. Applies even
  /// when [snap] is false.
  ///
  /// Defaults to 700.
  /// {@endtemplate}
  final double? snapFlingVelocity;

  /// {@template ShadSheet.dragHandle}
  /// Custom widget to use as the drag handle. When null, a default pill is
  /// shown (only when [expandable] is true and [showDragHandle] is true).
  ///
  /// Use [dragHandleBuilder] instead when the handle needs to adapt to
  /// the sheet [ShadSheetSide] (e.g. a horizontal pill for top/bottom and
  /// a vertical pill for left/right).
  /// {@endtemplate}
  final Widget? dragHandle;

  /// {@template ShadSheet.dragHandleBuilder}
  /// Side-aware builder for the drag handle. Takes precedence over
  /// [dragHandle] when non-null. Return the fully-rendered handle widget,
  /// including any padding or orientation logic your design needs — the
  /// sheet wraps whatever you return in the resize gesture detector.
  ///
  /// Runs on every rebuild (including drag-triggered ticks while the
  /// user is resizing), so keep the returned subtree cheap to build.
  /// {@endtemplate}
  final ShadSheetDragHandleBuilder? dragHandleBuilder;

  /// {@template ShadSheet.showDragHandle}
  /// Whether to show the drag handle. Defaults to true when [expandable] is
  /// true.
  /// {@endtemplate}
  final bool? showDragHandle;

  /// {@template ShadSheet.dragHandleExtent}
  /// Extra draggable extent along the sheet's drag axis that overlays the
  /// sheet-adjacent edge of the body, in logical pixels.
  ///
  /// When non-zero, the top strip of a bottom sheet (or the corresponding
  /// edge of top/left/right sheets) also triggers resize — so the user can
  /// grab the visual top of the sheet (title area) instead of having to
  /// hit the small pill. Descendant widgets still receive tap events
  /// because the overlay uses translucent hit-testing; only drags are
  /// captured by the resize detector.
  ///
  /// Falls back to the theme value, then to 56 logical pixels. Set to 0
  /// to disable the body-edge drag region and limit resize to the pill.
  ///
  /// When combined with [draggable] = true, drags that start inside this
  /// strip resize the sheet rather than dismiss it. Users must drag from
  /// below the strip (or from below the title) to dismiss. Set a smaller
  /// extent, or 0, if dismissal from the top is important for your UX.
  /// {@endtemplate}
  final double? dragHandleExtent;

  /// {@template ShadSheet.onSizeChanged}
  /// Called whenever the sheet size changes.
  /// {@endtemplate}
  final ValueChanged<double>? onSizeChanged;

  /// {@template ShadSheet.controller}
  /// Controller for programmatic size control. A private one is created
  /// automatically if not provided.
  ///
  /// When supplied, [initialSize] is ignored; the controller is the
  /// single source of truth for size and is not mutated on mount or on
  /// prop updates.
  /// {@endtemplate}
  final ShadSheetController? controller;

  @override
  State<ShadSheet> createState() => _ShadSheetState();
}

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
