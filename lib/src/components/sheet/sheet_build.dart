part of '../sheet.dart';

// Builds the [ShadSheet] tree: resolves the theme/widget values, applies
// safe-area handling, and composes the dialog, the optional drag wrapper
// and the expandable composite. Logic identical to the former method.
Widget _buildSheet(_ShadSheetState state, BuildContext context) {
  final theme = ShadTheme.of(context);
  final side = ShadSheetInheritedWidget.of(context);
  final mSize = MediaQuery.sizeOf(context);

  // Reduced motion: the sheet opens and closes without travelling.
  state.animationController
    ..duration = zfaMotionDuration(context, state.widget.enterDuration)
    ..reverseDuration = zfaMotionDuration(context, state.widget.exitDuration);

  final effectiveExpandCrossSide =
      state.widget.expandCrossSide ?? theme.sheetTheme.expandCrossSide ?? true;

  final effectiveRadius =
      state.widget.radius ?? theme.sheetTheme.radius ?? BorderRadius.zero;

  final effectiveBackgroundColor =
      state.widget.backgroundColor ??
      theme.sheetTheme.backgroundColor ??
      theme.colorScheme.background;

  final effectiveExpandActionsWhenTiny =
      state.widget.expandActionsWhenTiny ??
      theme.sheetTheme.expandActionsWhenTiny ??
      true;

  final defaultConstraints = switch (side) {
    ShadSheetSide.top ||
    ShadSheetSide.bottom => BoxConstraints(minWidth: mSize.width),
    ShadSheetSide.left ||
    ShadSheetSide.right => BoxConstraints(minHeight: mSize.height),
  };

  final defaultCrossAxisAlignment = switch (side) {
    ShadSheetSide.top || ShadSheetSide.bottom => CrossAxisAlignment.stretch,
    ShadSheetSide.left || ShadSheetSide.right => CrossAxisAlignment.start,
  };

  final defaultMainAxisAlignment = switch (side) {
    ShadSheetSide.top || ShadSheetSide.bottom => MainAxisAlignment.start,
    ShadSheetSide.left || ShadSheetSide.right => MainAxisAlignment.end,
  };

  final effectiveMainAxisAlignment =
      state.widget.mainAxisAlignment ??
      theme.sheetTheme.mainAxisAlignment ??
      defaultMainAxisAlignment;

  final effectiveCrossAxisAlignment =
      state.widget.crossAxisAlignment ??
      theme.sheetTheme.crossAxisAlignment ??
      defaultCrossAxisAlignment;

  var effectiveConstraints =
      state.widget.constraints ??
      theme.sheetTheme.constraints ??
      (effectiveExpandCrossSide ? defaultConstraints : null);

  if (effectiveExpandCrossSide) {
    effectiveConstraints = effectiveConstraints?.enforce(defaultConstraints);
  }

  final effectiveBorder =
      state.widget.border ??
      theme.sheetTheme.border ??
      Border.all(color: theme.colorScheme.border);

  final effectiveShadows = state.widget.shadows ?? theme.sheetTheme.shadows;

  final effectiveRemoveBorderRadiusWhenTiny =
      state.widget.removeBorderRadiusWhenTiny ??
      theme.sheetTheme.removeBorderRadiusWhenTiny;
  final effectivePadding = state.widget.padding ?? theme.sheetTheme.padding;

  final effectiveGap = state.widget.gap ?? theme.sheetTheme.gap;

  final effectiveTitleStyle =
      state.widget.titleStyle ?? theme.sheetTheme.titleStyle;

  final effectiveDescriptionStyle =
      state.widget.descriptionStyle ?? theme.sheetTheme.descriptionStyle;

  final effectiveCloseIcon =
      state.widget.closeIcon ?? theme.sheetTheme.closeIcon;

  final effectiveCloseIconData =
      state.widget.closeIconData ?? theme.sheetTheme.closeIconData;

  final effectiveCloseIconPosition =
      state.widget.closeIconPosition ?? theme.sheetTheme.closeIconPosition;

  final effectiveActionsAxis =
      state.widget.actionsAxis ?? theme.sheetTheme.actionsAxis;

  final effectiveActionsMainAxisSize =
      state.widget.actionsMainAxisSize ?? theme.sheetTheme.actionsMainAxisSize;

  final effectiveActionsMainAxisAlignment =
      state.widget.actionsMainAxisAlignment ??
      theme.sheetTheme.actionsMainAxisAlignment;

  final effectiveActionsVerticalDirection =
      state.widget.actionsVerticalDirection ??
      theme.sheetTheme.actionsVerticalDirection;

  final effectiveTitleTextAlign =
      state.widget.titleTextAlign ?? theme.sheetTheme.titleTextAlign;

  final effectiveDescriptionTextAlign =
      state.widget.descriptionTextAlign ??
      theme.sheetTheme.descriptionTextAlign;

  final effectiveScrollable =
      state.widget.scrollable ?? theme.sheetTheme.scrollable ?? true;

  final effectiveScrollPadding =
      state.widget.scrollPadding ??
      theme.sheetTheme.scrollPadding ??
      MediaQuery.viewInsetsOf(context);

  final effectiveUseSafeArea =
      state.widget.useSafeArea ?? theme.sheetTheme.useSafeArea ?? true;

  final effectiveTitlePinned =
      state.widget.titlePinned ?? theme.sheetTheme.titlePinned ?? false;

  final effectiveDescriptionPinned =
      state.widget.descriptionPinned ??
      theme.sheetTheme.descriptionPinned ??
      false;

  final effectiveActionsPinned =
      state.widget.actionsPinned ?? theme.sheetTheme.actionsPinned ?? true;

  final effectiveExpandable =
      state.widget.expandable ?? theme.sheetTheme.expandable ?? false;

  // Anchor + side safe-area insets, merged into the dialog's content
  // padding (below) and into the close-icon position so content clears
  // hardware affordances. Applied for both expandable and non-expandable
  // paths, so the sheet's background paints behind the status bar / notch
  // / gesture bar instead of leaving a barrier-colored gap (#685). The
  // free-edge inset for expandable sheets is handled separately in
  // [buildExpandable] (it depends on the live drag size).
  final safeAreaInsets = effectiveUseSafeArea
      ? state.expandableSafeAreaInsets(side, effectiveExpandCrossSide)
      : EdgeInsets.zero;

  // ShadDialog falls back to its dialog theme padding, then
  // EdgeInsets.all(24), when padding is null; mirror that whole chain so
  // ShadDialogTheme.padding isn't bypassed, then merge safeAreaInsets.
  final dialogTheme = theme.primaryDialogTheme;
  const dialogDefaultPadding = EdgeInsets.all(24);
  final effectivePaddingWithSafeArea = EdgeInsets.zero
      .add(effectivePadding ?? dialogTheme.padding ?? dialogDefaultPadding)
      .add(safeAreaInsets);

  // Mirrors ShadDialog's default close-icon position so it shifts with the
  // safe-area insets merged into the padding above.
  final ShadPosition? adjustedCloseIconPosition;
  if (effectiveUseSafeArea) {
    final base =
        effectiveCloseIconPosition ??
        dialogTheme.closeIconPosition ??
        ShadPosition.directional(
          top: 8,
          end: 8,
          textDirection: Directionality.of(context),
        );
    adjustedCloseIconPosition = _shiftPosition(base, safeAreaInsets);
  } else {
    adjustedCloseIconPosition = effectiveCloseIconPosition;
  }

  Widget shadDialog = ShadDialog(
    key: state.childKey,
    title: state.widget.title,
    description: state.widget.description,
    alignment: effectiveExpandable
        ? side.toInnerExpandableAlignment()
        : side.toAlignment(),
    constraints: effectiveConstraints,
    actions: state.widget.actions,
    radius: effectiveExpandable ? BorderRadius.zero : effectiveRadius,
    closeIcon: effectiveCloseIcon,
    closeIconData: effectiveCloseIconData,
    closeIconPosition: adjustedCloseIconPosition,
    backgroundColor: effectiveExpandable
        ? const Color(0x00000000)
        : effectiveBackgroundColor,
    expandActionsWhenTiny: effectiveExpandActionsWhenTiny,
    padding: effectivePaddingWithSafeArea,
    gap: effectiveGap,
    actionsAxis: effectiveActionsAxis,
    actionsMainAxisSize: effectiveActionsMainAxisSize,
    actionsMainAxisAlignment: effectiveActionsMainAxisAlignment,
    actionsVerticalDirection: effectiveActionsVerticalDirection,
    border: effectiveExpandable
        ? Border.all(color: const Color(0x00000000), width: 0)
        : effectiveBorder,
    shadows: effectiveExpandable ? const <BoxShadow>[] : effectiveShadows,
    removeBorderRadiusWhenTiny: effectiveRemoveBorderRadiusWhenTiny,
    titleStyle: effectiveTitleStyle,
    descriptionStyle: effectiveDescriptionStyle,
    titleTextAlign: effectiveTitleTextAlign,
    descriptionTextAlign: effectiveDescriptionTextAlign,
    crossAxisAlignment: effectiveCrossAxisAlignment,
    mainAxisAlignment: effectiveMainAxisAlignment,
    scrollable: effectiveScrollable,
    scrollPadding: effectiveScrollPadding,
    // Safe area handled above (merged into padding, plus an outer inset
    // for expandable sheets) so the background paints behind system UI;
    // ShadDialog's own SafeArea would leave that gap barrier-colored.
    useSafeArea: false,
    titlePinned: effectiveTitlePinned,
    descriptionPinned: effectiveDescriptionPinned,
    actionsPinned: effectiveActionsPinned,
    child: state.widget.child,
  );

  // Isolate the dialog's internal scroll view from the ambient
  // PrimaryScrollController; a shared controller crashes the Scrollbar
  // ("attached to more than one ScrollPosition") during snap animations
  // (issue #655). No-op when ShadDialog has `scrollable: false`.
  if (effectiveExpandable) {
    shadDialog = PrimaryScrollController.none(child: shadDialog);
  }

  var child = effectiveExpandable
      ? _buildExpandable(
          state,
          context,
          shadDialog,
          side,
          radius: effectiveRadius,
          backgroundColor: effectiveBackgroundColor,
          border: effectiveBorder,
          shadows: effectiveShadows,
          useSafeArea: effectiveUseSafeArea,
        )
      : shadDialog;

  if (state.effectiveDraggable) {
    final effectiveDisabledScrollControlMaxRatio =
        state.widget.disabledScrollControlMaxRatio ??
        theme.sheetTheme.disabledScrollControlMaxRatio ??
        9 / 16;

    final effectiveMinFlingVelocity =
        state.widget.minFlingVelocity ??
        theme.sheetTheme.minFlingVelocity ??
        700;

    final effectiveCloseProgressThreshold =
        state.widget.closeProgressThreshold ??
        theme.sheetTheme.closeProgressThreshold ??
        0.5;

    // Expandable forces isScrollControlled to bypass the 9/16 cap.
    final effectiveIsScrollControlled =
        effectiveExpandable || state.widget.isScrollControlled;

    child = ShadSheetGestureDetector(
      onDragStart: state.handleDragStart,
      onDragUpdate: (details) => state.handleDragUpdate(details, side),
      onDragEnd: (details) => state.handleDragEnd(
        details,
        side: side,
        minFlingVelocity: effectiveMinFlingVelocity,
        closeProgressThreshold: effectiveCloseProgressThreshold,
      ),
      side: side,
      child: AnimatedBuilder(
        animation: state.animationController,
        builder: (context, child) {
          final animationValue = _ShadSheetState.legacyDecelerate.transform(
            state.animationController.view.value,
          );
          return ShadSheetLayoutWithSizeListener(
            animationValue: animationValue,
            onChildSizeChanged: (_) {},
            scrollControlDisabledMaxRatio:
                effectiveDisabledScrollControlMaxRatio,
            isScrollControlled: effectiveIsScrollControlled,
            side: side,
            child: child,
          );
        },
        child: child,
      ),
    );
  }

  return child;
}

// Builds the resizable composite (drag handle + dialog) for expandable
// mode. Only called when `expandable` is true; reads the expandable-only
// theme/widget values itself and reuses the decoration resolved in build().
Widget _buildExpandable(
  _ShadSheetState state,
  BuildContext context,
  Widget shadDialog,
  ShadSheetSide side, {
  required BorderRadius radius,
  required Color backgroundColor,
  required BoxBorder border,
  required List<BoxShadow>? shadows,
  required bool useSafeArea,
}) {
  final theme = ShadTheme.of(context);
  final mSize = MediaQuery.sizeOf(context);
  final isVertical = side.isVertical;

  final effectiveInitialSize = state.resolveSeedSize();
  final effectiveMinSize =
      state.widget.minSize ?? theme.sheetTheme.minSize ?? 0.25;
  final effectiveMaxSize =
      state.widget.maxSize ?? theme.sheetTheme.maxSize ?? 1.0;
  final effectiveSnap = state.widget.snap ?? theme.sheetTheme.snap ?? false;
  final effectiveSnapSizes =
      state.widget.snapSizes ??
      theme.sheetTheme.snapSizes ??
      (effectiveSnap
          ? [effectiveMinSize, effectiveInitialSize, effectiveMaxSize]
          : null);
  final effectiveSnapAnimationDuration =
      state.widget.snapAnimationDuration ??
      theme.sheetTheme.snapAnimationDuration ??
      const Duration(milliseconds: 250);
  final effectiveSnapAnimationCurve =
      state.widget.snapAnimationCurve ??
      theme.sheetTheme.snapAnimationCurve ??
      Curves.easeInOut;
  final effectiveSnapFlingVelocity =
      state.widget.snapFlingVelocity ??
      theme.sheetTheme.snapFlingVelocity ??
      700;
  final effectiveShowDragHandle =
      state.widget.showDragHandle ?? theme.sheetTheme.showDragHandle ?? true;
  final effectiveDragHandleColor =
      theme.sheetTheme.dragHandleColor ?? theme.colorScheme.border;
  final effectiveDragHandleWidth = theme.sheetTheme.dragHandleWidth ?? 36.0;
  final effectiveDragHandleHeight = theme.sheetTheme.dragHandleHeight ?? 4.0;
  final effectiveDragHandleExtent =
      state.widget.dragHandleExtent ??
      theme.sheetTheme.dragHandleExtent ??
      56.0;
  final effectiveDragHandleRadius =
      theme.sheetTheme.dragHandleRadius ?? BorderRadius.circular(2);

  // Constrain the composite (handle + dialog) so the total always equals
  // `size * screenDim`, regardless of which handle the consumer supplies.
  final compositePx =
      state.sizeController.size * (isVertical ? mSize.height : mSize.width);

  // Precedence: builder (side-aware) > static widget > default pill.
  final handleWidget =
      state.widget.dragHandleBuilder?.call(context, side) ??
      state.widget.dragHandle ??
      (effectiveShowDragHandle
          ? state._buildDefaultHandlePill(
              side: side,
              isVertical: isVertical,
              width: effectiveDragHandleWidth,
              height: effectiveDragHandleHeight,
              color: effectiveDragHandleColor,
              radius: effectiveDragHandleRadius,
            )
          : const SizedBox.shrink());

  void onStart(DragStartDetails d) => state.handleResizeDragStart(d, side);
  void onUpdate(DragUpdateDetails d) => state.handleResizeDragUpdate(
    d,
    side: side,
    mSize: mSize,
    minSize: effectiveMinSize,
    maxSize: effectiveMaxSize,
  );
  void onEnd(DragEndDetails d) => state.handleResizeDragEnd(
    d,
    side: side,
    snap: effectiveSnap,
    snapSizes: effectiveSnapSizes,
    minSize: effectiveMinSize,
    maxSize: effectiveMaxSize,
    duration: effectiveSnapAnimationDuration,
    curve: effectiveSnapAnimationCurve,
    snapFlingVelocity: effectiveSnapFlingVelocity,
  );

  final resizeHandle = ShadSheetResizeHandle(
    side: side,
    onDragStart: onStart,
    onDragUpdate: onUpdate,
    onDragEnd: onEnd,
    child: handleWidget,
  );

  // Translucent strip extending the drag zone onto the body's sheet-adjacent
  // edge. Raw GestureDetector (not a second ShadSheetResizeHandle) so
  // find.byType stays unique; translucent so descendant taps still land.
  final bodyDragStrip = effectiveDragHandleExtent > 0
      ? GestureDetector(
          behavior: HitTestBehavior.translucent,
          onVerticalDragStart: isVertical ? onStart : null,
          onVerticalDragUpdate: isVertical ? onUpdate : null,
          onVerticalDragEnd: isVertical ? onEnd : null,
          onHorizontalDragStart: isVertical ? null : onStart,
          onHorizontalDragUpdate: isVertical ? null : onUpdate,
          onHorizontalDragEnd: isVertical ? null : onEnd,
          child: SizedBox(
            width: isVertical ? double.infinity : effectiveDragHandleExtent,
            height: isVertical ? effectiveDragHandleExtent : double.infinity,
          ),
        )
      : null;

  // state.childKey stays on ShadDialog so childHeight measures the content, not
  // the composite (needed by the draggable-dismiss velocity math).
  // SizedBox.expand fills the composite's cross axis (the Column/Row
  // centers its children).
  final dialogWithStrip = SizedBox.expand(
    child: bodyDragStrip == null
        ? shadDialog
        : Stack(
            children: [
              Positioned.fill(child: shadDialog),
              state._positionedBodyStrip(side: side, child: bodyDragStrip),
            ],
          ),
  );

  final composite = switch (side) {
    ShadSheetSide.bottom => Column(
      children: [
        resizeHandle,
        Expanded(child: dialogWithStrip),
      ],
    ),
    ShadSheetSide.top => Column(
      children: [
        Expanded(child: dialogWithStrip),
        resizeHandle,
      ],
    ),
    ShadSheetSide.left => Row(
      children: [
        Expanded(child: dialogWithStrip),
        resizeHandle,
      ],
    ),
    ShadSheetSide.right => Row(
      children: [
        resizeHandle,
        Expanded(child: dialogWithStrip),
      ],
    ),
  };

  // Free-edge inset outside the composite keeps the handle and body strip
  // reachable below the notch; the DecoratedBox wraps it so the background
  // still paints behind the notch.
  final outerInsets = useSafeArea
      ? state.expandableOuterInsets(side, mSize)
      : EdgeInsets.zero;
  final paddedComposite = outerInsets == EdgeInsets.zero
      ? composite
      : Padding(padding: outerInsets, child: composite);

  Widget child = SizedBox(
    height: isVertical ? compositePx : null,
    width: isVertical ? null : compositePx,
    child: DecoratedBox(
      key: const ValueKey('shad_sheet_expandable_fill'),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: radius,
        border: border,
        boxShadow: shadows,
      ),
      child: paddedComposite,
    ),
  );

  // Align the shrinkwrapped composite to its edge (toEdgeAlignment centers
  // left/right sheets). Skipped when draggable: ShadSheetLayoutWithSizeListener
  // positions via absolute offsets and would conflict with Align.
  if (!state.effectiveDraggable) {
    child = Align(alignment: side.toEdgeAlignment(), child: child);
  }
  return child;
}
