part of '../sheet.dart';

class _ShadSheetState extends State<ShadSheet>
    with TickerProviderStateMixin, _ShadSheetStateHelpers {
  static const Curve legacyDecelerate = Cubic(0, 0, 0.2, 1);

  // Non-null only when the state created its own controller; null means the
  // caller supplied one via `widget.controller`.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // One-shot init; later dependency changes leave a user-dragged size alone.
    if (!sizeControllerReady) {
      initSizeController();
      if (ownsController) {
        ownedController!._size = resolveSeedSize();
      }
    }
  }

  @override
  void didUpdateWidget(ShadSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      // Detach from the outgoing controller before rewiring the new one.
      final outgoing = oldWidget.controller ?? ownedController;
      outgoing?._animateDelegate = null;
      outgoing?.removeListener(handleSizeChanged);
      if (oldWidget.controller == null) {
        ownedController?.dispose();
        ownedController = null;
      }
      sizeControllerReady = false;
      initSizeController();
      if (ownsController) {
        ownedController!._size = resolveSeedSize();
      }
    } else if (widget.initialSize != oldWidget.initialSize &&
        dragStartSizeRatio == null &&
        ownsController) {
      // Caller-owned controllers are the single source of truth, so only
      // re-seed one we own.
      ownedController!.jumpTo(resolveSeedSize());
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final side = ShadSheetInheritedWidget.of(context);
    final mSize = MediaQuery.sizeOf(context);

    // Reduced motion: the sheet opens and closes without travelling.
    animationController
      ..duration = zfaMotionDuration(context, widget.enterDuration)
      ..reverseDuration = zfaMotionDuration(context, widget.exitDuration);

    final effectiveExpandCrossSide =
        widget.expandCrossSide ?? theme.sheetTheme.expandCrossSide ?? true;

    final effectiveRadius =
        widget.radius ?? theme.sheetTheme.radius ?? BorderRadius.zero;

    final effectiveBackgroundColor =
        widget.backgroundColor ??
        theme.sheetTheme.backgroundColor ??
        theme.colorScheme.background;

    final effectiveExpandActionsWhenTiny =
        widget.expandActionsWhenTiny ??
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
        widget.mainAxisAlignment ??
        theme.sheetTheme.mainAxisAlignment ??
        defaultMainAxisAlignment;

    final effectiveCrossAxisAlignment =
        widget.crossAxisAlignment ??
        theme.sheetTheme.crossAxisAlignment ??
        defaultCrossAxisAlignment;

    var effectiveConstraints =
        widget.constraints ??
        theme.sheetTheme.constraints ??
        (effectiveExpandCrossSide ? defaultConstraints : null);

    if (effectiveExpandCrossSide) {
      effectiveConstraints = effectiveConstraints?.enforce(defaultConstraints);
    }

    final effectiveBorder =
        widget.border ??
        theme.sheetTheme.border ??
        Border.all(color: theme.colorScheme.border);

    final effectiveShadows = widget.shadows ?? theme.sheetTheme.shadows;

    final effectiveRemoveBorderRadiusWhenTiny =
        widget.removeBorderRadiusWhenTiny ??
        theme.sheetTheme.removeBorderRadiusWhenTiny;
    final effectivePadding = widget.padding ?? theme.sheetTheme.padding;

    final effectiveGap = widget.gap ?? theme.sheetTheme.gap;

    final effectiveTitleStyle =
        widget.titleStyle ?? theme.sheetTheme.titleStyle;

    final effectiveDescriptionStyle =
        widget.descriptionStyle ?? theme.sheetTheme.descriptionStyle;

    final effectiveCloseIcon = widget.closeIcon ?? theme.sheetTheme.closeIcon;

    final effectiveCloseIconData =
        widget.closeIconData ?? theme.sheetTheme.closeIconData;

    final effectiveCloseIconPosition =
        widget.closeIconPosition ?? theme.sheetTheme.closeIconPosition;

    final effectiveActionsAxis =
        widget.actionsAxis ?? theme.sheetTheme.actionsAxis;

    final effectiveActionsMainAxisSize =
        widget.actionsMainAxisSize ?? theme.sheetTheme.actionsMainAxisSize;

    final effectiveActionsMainAxisAlignment =
        widget.actionsMainAxisAlignment ??
        theme.sheetTheme.actionsMainAxisAlignment;

    final effectiveActionsVerticalDirection =
        widget.actionsVerticalDirection ??
        theme.sheetTheme.actionsVerticalDirection;

    final effectiveTitleTextAlign =
        widget.titleTextAlign ?? theme.sheetTheme.titleTextAlign;

    final effectiveDescriptionTextAlign =
        widget.descriptionTextAlign ?? theme.sheetTheme.descriptionTextAlign;

    final effectiveScrollable =
        widget.scrollable ?? theme.sheetTheme.scrollable ?? true;

    final effectiveScrollPadding =
        widget.scrollPadding ??
        theme.sheetTheme.scrollPadding ??
        MediaQuery.viewInsetsOf(context);

    final effectiveUseSafeArea =
        widget.useSafeArea ?? theme.sheetTheme.useSafeArea ?? true;

    final effectiveTitlePinned =
        widget.titlePinned ?? theme.sheetTheme.titlePinned ?? false;

    final effectiveDescriptionPinned =
        widget.descriptionPinned ?? theme.sheetTheme.descriptionPinned ?? false;

    final effectiveActionsPinned =
        widget.actionsPinned ?? theme.sheetTheme.actionsPinned ?? true;

    final effectiveExpandable =
        widget.expandable ?? theme.sheetTheme.expandable ?? false;

    // Anchor + side safe-area insets, merged into the dialog's content
    // padding (below) and into the close-icon position so content clears
    // hardware affordances. Applied for both expandable and non-expandable
    // paths, so the sheet's background paints behind the status bar / notch
    // / gesture bar instead of leaving a barrier-colored gap (#685). The
    // free-edge inset for expandable sheets is handled separately in
    // [buildExpandable] (it depends on the live drag size).
    final safeAreaInsets = effectiveUseSafeArea
        ? expandableSafeAreaInsets(side, effectiveExpandCrossSide)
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
      key: childKey,
      title: widget.title,
      description: widget.description,
      alignment: effectiveExpandable
          ? side.toInnerExpandableAlignment()
          : side.toAlignment(),
      constraints: effectiveConstraints,
      actions: widget.actions,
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
      child: widget.child,
    );

    // Isolate the dialog's internal scroll view from the ambient
    // PrimaryScrollController; a shared controller crashes the Scrollbar
    // ("attached to more than one ScrollPosition") during snap animations
    // (issue #655). No-op when ShadDialog has `scrollable: false`.
    if (effectiveExpandable) {
      shadDialog = PrimaryScrollController.none(child: shadDialog);
    }

    var child = effectiveExpandable
        ? buildExpandable(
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

    if (effectiveDraggable) {
      final effectiveDisabledScrollControlMaxRatio =
          widget.disabledScrollControlMaxRatio ??
          theme.sheetTheme.disabledScrollControlMaxRatio ??
          9 / 16;

      final effectiveMinFlingVelocity =
          widget.minFlingVelocity ?? theme.sheetTheme.minFlingVelocity ?? 700;

      final effectiveCloseProgressThreshold =
          widget.closeProgressThreshold ??
          theme.sheetTheme.closeProgressThreshold ??
          0.5;

      // Expandable forces isScrollControlled to bypass the 9/16 cap.
      final effectiveIsScrollControlled =
          effectiveExpandable || widget.isScrollControlled;

      child = ShadSheetGestureDetector(
        onDragStart: handleDragStart,
        onDragUpdate: (details) => handleDragUpdate(details, side),
        onDragEnd: (details) => handleDragEnd(
          details,
          side: side,
          minFlingVelocity: effectiveMinFlingVelocity,
          closeProgressThreshold: effectiveCloseProgressThreshold,
        ),
        side: side,
        child: AnimatedBuilder(
          animation: animationController,
          builder: (context, child) {
            final animationValue = legacyDecelerate.transform(
              animationController.view.value,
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
  Widget buildExpandable(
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

    final effectiveInitialSize = resolveSeedSize();
    final effectiveMinSize = widget.minSize ?? theme.sheetTheme.minSize ?? 0.25;
    final effectiveMaxSize = widget.maxSize ?? theme.sheetTheme.maxSize ?? 1.0;
    final effectiveSnap = widget.snap ?? theme.sheetTheme.snap ?? false;
    final effectiveSnapSizes =
        widget.snapSizes ??
        theme.sheetTheme.snapSizes ??
        (effectiveSnap
            ? [effectiveMinSize, effectiveInitialSize, effectiveMaxSize]
            : null);
    final effectiveSnapAnimationDuration =
        widget.snapAnimationDuration ??
        theme.sheetTheme.snapAnimationDuration ??
        const Duration(milliseconds: 250);
    final effectiveSnapAnimationCurve =
        widget.snapAnimationCurve ??
        theme.sheetTheme.snapAnimationCurve ??
        Curves.easeInOut;
    final effectiveSnapFlingVelocity =
        widget.snapFlingVelocity ?? theme.sheetTheme.snapFlingVelocity ?? 700;
    final effectiveShowDragHandle =
        widget.showDragHandle ?? theme.sheetTheme.showDragHandle ?? true;
    final effectiveDragHandleColor =
        theme.sheetTheme.dragHandleColor ?? theme.colorScheme.border;
    final effectiveDragHandleWidth = theme.sheetTheme.dragHandleWidth ?? 36.0;
    final effectiveDragHandleHeight = theme.sheetTheme.dragHandleHeight ?? 4.0;
    final effectiveDragHandleExtent =
        widget.dragHandleExtent ?? theme.sheetTheme.dragHandleExtent ?? 56.0;
    final effectiveDragHandleRadius =
        theme.sheetTheme.dragHandleRadius ?? BorderRadius.circular(2);

    // Constrain the composite (handle + dialog) so the total always equals
    // `size * screenDim`, regardless of which handle the consumer supplies.
    final compositePx =
        sizeController.size * (isVertical ? mSize.height : mSize.width);

    // Precedence: builder (side-aware) > static widget > default pill.
    final handleWidget =
        widget.dragHandleBuilder?.call(context, side) ??
        widget.dragHandle ??
        (effectiveShowDragHandle
            ? _buildDefaultHandlePill(
                side: side,
                isVertical: isVertical,
                width: effectiveDragHandleWidth,
                height: effectiveDragHandleHeight,
                color: effectiveDragHandleColor,
                radius: effectiveDragHandleRadius,
              )
            : const SizedBox.shrink());

    void onStart(DragStartDetails d) => handleResizeDragStart(d, side);
    void onUpdate(DragUpdateDetails d) => handleResizeDragUpdate(
      d,
      side: side,
      mSize: mSize,
      minSize: effectiveMinSize,
      maxSize: effectiveMaxSize,
    );
    void onEnd(DragEndDetails d) => handleResizeDragEnd(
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

    // childKey stays on ShadDialog so childHeight measures the content, not
    // the composite (needed by the draggable-dismiss velocity math).
    // SizedBox.expand fills the composite's cross axis (the Column/Row
    // centers its children).
    final dialogWithStrip = SizedBox.expand(
      child: bodyDragStrip == null
          ? shadDialog
          : Stack(
              children: [
                Positioned.fill(child: shadDialog),
                _positionedBodyStrip(side: side, child: bodyDragStrip),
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
        ? expandableOuterInsets(side, mSize)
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
    if (!effectiveDraggable) {
      child = Align(alignment: side.toEdgeAlignment(), child: child);
    }
    return child;
  }

  // Anchor + side safe-area insets (home indicator, side gutters); the guard
  // for `useSafeArea` lives at the call site.
  //
  // Cross-axis insets (left/right for bottom/top, top/bottom for left/right)
  // only apply when expandCrossSide is true — that's what actually stretches
  // the sheet to those screen edges (via effectiveConstraints.enforce in
  // build()). A maxWidth/maxHeight check here doesn't work: enforce()
  // overrides it back to the full cross-axis size whenever expandCrossSide
  // is true, so a merely-narrow constraint doesn't mean the sheet is
  // actually narrow.
}

/// {@template ShadSheetGestureDetector}
/// A [GestureDetector] specifically for [ShadSheet] to handle drag gestures for
/// dismissal.
/// {@endtemplate}
