part of '../sheet.dart';

class _ShadSheetState extends State<ShadSheet> with TickerProviderStateMixin {
  AnimationController? _animationController;
  final dragHandleMaterialState = <WidgetState>{};
  final GlobalKey childKey = GlobalKey(debugLabel: 'ShadSheet child');
  static const Curve legacyDecelerate = Cubic(0, 0, 0.2, 1);

  // Non-null only when the state created its own controller; null means the
  // caller supplied one via `widget.controller`.
  ShadSheetController? ownedController;
  AnimationController? snapController;
  double? dragStartSizeRatio;
  double? dragStartPointer;
  // Whether the one-shot listener wiring / theme seed has run.
  bool sizeControllerReady = false;

  // The controller used this frame: caller-supplied, else the one we own.
  ShadSheetController get sizeController =>
      widget.controller ?? ownedController!;

  bool get ownsController => widget.controller == null;

  void initSizeController() {
    if (ownsController) {
      ownedController ??= ShadSheetController();
    }
    sizeController
      ..addListener(handleSizeChanged)
      .._animateDelegate = animateSheetTo;
    sizeControllerReady = true;
  }

  // Resolves the initial size via widget prop → themed value → hard default.
  double resolveSeedSize() {
    final themedInitialSize = ShadTheme.of(context).sheetTheme.initialSize;
    return widget.initialSize ?? themedInitialSize ?? 0.5;
  }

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

  void handleSizeChanged() {
    setState(() {});
    widget.onSizeChanged?.call(sizeController.size);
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
  void dispose() {
    sizeController._animateDelegate = null;
    sizeController.removeListener(handleSizeChanged);
    ownedController?.dispose();
    snapController?.dispose();
    _animationController?.dispose();
    super.dispose();
  }

  AnimationController get animationController =>
      widget.animationController ??
      (_animationController ??= AnimationController(
        duration: widget.enterDuration,
        reverseDuration: widget.exitDuration,
        debugLabel: 'ShadSheet',
        vsync: this,
        value: 1,
      ));

  double get childHeight {
    final renderBox = childKey.currentContext!.findRenderObject()! as RenderBox;
    return renderBox.size.height;
  }

  double get childWidth {
    final renderBox = childKey.currentContext!.findRenderObject()! as RenderBox;
    return renderBox.size.width;
  }

  /// The sheet extent the drag moves along: height for a top/bottom sheet,
  /// width for a left/right one.
  double _dragExtent(ShadSheetSide side) =>
      side.isVertical ? childHeight : childWidth;

  void handleDragStart(DragStartDetails details) {
    setState(() {
      dragHandleMaterialState.add(WidgetState.dragged);
    });
    widget.onDragStart?.call(details);
  }

  bool get effectiveDraggable => widget.draggable ?? false;

  bool get dismissUnderway =>
      animationController.status == AnimationStatus.reverse;

  void handleDragUpdate(DragUpdateDetails details, ShadSheetSide side) {
    if (dismissUnderway) {
      return;
    }

    // A left/right sheet travels along the width, so the drag delta is a
    // fraction of the sheet's WIDTH there, not its height.
    final extent = _dragExtent(side);
    switch (side) {
      case ShadSheetSide.bottom:
        animationController.value -= details.primaryDelta! / extent;
      case ShadSheetSide.top:
        animationController.value += details.primaryDelta! / extent;
      case ShadSheetSide.left:
        animationController.value += details.primaryDelta! / extent;
      case ShadSheetSide.right:
        animationController.value -= details.primaryDelta! / extent;
    }
  }

  void handleDragEnd(
    DragEndDetails details, {
    required ShadSheetSide side,
    required double minFlingVelocity,
    required double closeProgressThreshold,
  }) {
    if (dismissUnderway) {
      return;
    }
    setState(() {
      dragHandleMaterialState.remove(WidgetState.dragged);
    });
    var isClosing = false;
    // The fling is read on the axis the sheet travels: a left/right sheet is
    // dragged horizontally, so its velocity is `dx`, not `dy`.
    final axisVelocity = side.isVertical
        ? details.velocity.pixelsPerSecond.dy
        : details.velocity.pixelsPerSecond.dx;
    final velocity = side == ShadSheetSide.top || side == ShadSheetSide.left
        ? axisVelocity
        : -axisVelocity;

    if (velocity.abs() > minFlingVelocity) {
      final flingVelocity = velocity / _dragExtent(side);
      if (animationController.value > 0.0) {
        animationController.fling(velocity: flingVelocity);
      }
      if (flingVelocity < 0.0) {
        isClosing = true;
      }
    } else if (animationController.value < closeProgressThreshold) {
      if (animationController.value > 0.0) {
        animationController.fling(velocity: -1);
      }
      isClosing = true;
    } else {
      animationController.forward();
    }

    widget.onDragEnd?.call(
      details,
      isClosing: isClosing,
    );

    if (isClosing) {
      if (widget.onClosing != null) {
        widget.onClosing!();
      } else {
        Navigator.of(context).pop();
      }
    }
  }

  // +1 where increasing pointer coordinate grows the sheet, -1 otherwise.
  double _growthSign(ShadSheetSide side) => switch (side) {
    ShadSheetSide.bottom => -1,
    ShadSheetSide.top => 1,
    ShadSheetSide.left => 1,
    ShadSheetSide.right => -1,
  };

  void handleResizeDragStart(DragStartDetails details, ShadSheetSide side) {
    dragStartSizeRatio = sizeController.size;
    dragStartPointer = side.isVertical
        ? details.globalPosition.dy
        : details.globalPosition.dx;
    // Cancel any in-flight snap animation so the drag controls the sheet.
    snapController?.stop();
  }

  void handleResizeDragUpdate(
    DragUpdateDetails details, {
    required ShadSheetSide side,
    required Size mSize,
    required double minSize,
    required double maxSize,
  }) {
    if (dragStartSizeRatio == null || dragStartPointer == null) return;
    final isVertical = side.isVertical;
    final pointer = isVertical
        ? details.globalPosition.dy
        : details.globalPosition.dx;
    final pixelDelta = pointer - dragStartPointer!;
    final screenDim = isVertical ? mSize.height : mSize.width;
    final ratioDelta = pixelDelta / screenDim;
    final signed = ratioDelta * _growthSign(side);
    final next = (dragStartSizeRatio! + signed).clamp(minSize, maxSize);
    sizeController._setSize(next);
  }

  void handleResizeDragEnd(
    DragEndDetails details, {
    required ShadSheetSide side,
    required bool snap,
    required List<double>? snapSizes,
    required double minSize,
    required double maxSize,
    required Duration duration,
    required Curve curve,
    required double snapFlingVelocity,
  }) {
    final isVertical = side.isVertical;
    final rawVelocity = isVertical
        ? details.velocity.pixelsPerSecond.dy
        : details.velocity.pixelsPerSecond.dx;
    final growingVelocity = rawVelocity * _growthSign(side);

    double? target;
    if (growingVelocity.abs() >= snapFlingVelocity) {
      // Ignore snapSizes so a fling cannot overshoot maxSize; reaching 1.0
      // therefore requires maxSize == 1.0. Activates even when snap=false.
      target = growingVelocity > 0 ? maxSize : minSize;
    } else if (snap && snapSizes != null) {
      final current = sizeController.size;
      target = snapSizes.reduce(
        (a, b) => (a - current).abs() < (b - current).abs() ? a : b,
      );
    }

    if (target != null) {
      unawaited(animateSheetTo(target, duration, curve));
    }

    dragStartSizeRatio = null;
    dragStartPointer = null;
  }

  // The single place that animates the sheet size. Drives the snap
  // AnimationController; a drag can cancel it mid-flight via
  // [handleResizeDragStart], in which case the size stays where the drag
  // takes over instead of jumping.
  Future<void> animateSheetTo(
    double size,
    Duration duration,
    Curve curve,
  ) async {
    snapController ??= AnimationController(vsync: this);
    final ctrl = snapController!..stop();
    final animation = CurvedAnimation(parent: ctrl, curve: curve);
    final tween = Tween<double>(begin: sizeController.size, end: size);
    void tick() => sizeController._setSize(tween.evaluate(animation));
    ctrl
      ..duration = duration
      ..value = 0
      ..addListener(tick);
    try {
      await ctrl.forward().orCancel;
    } on TickerCanceled {
      // Interrupted by a drag; leave the size where the drag takes over.
    } finally {
      ctrl.removeListener(tick);
      animation.dispose();
    }
  }

  // Pins the translucent body-edge overlay strip to the side adjacent
  // to the sheet's handle. Horizontal sides span full height; vertical
  // sides span full width. Abstraction keeps the four cases readable
  // and self-documenting.
  Widget _positionedBodyStrip({
    required ShadSheetSide side,
    required Widget child,
  }) {
    return switch (side) {
      ShadSheetSide.bottom => Positioned(
        top: 0,
        left: 0,
        right: 0,
        child: child,
      ),
      ShadSheetSide.top => Positioned(
        bottom: 0,
        left: 0,
        right: 0,
        child: child,
      ),
      ShadSheetSide.left => Positioned(
        top: 0,
        bottom: 0,
        right: 0,
        child: child,
      ),
      ShadSheetSide.right => Positioned(
        top: 0,
        bottom: 0,
        left: 0,
        child: child,
      ),
    };
  }

  Widget _buildDefaultHandlePill({
    required ShadSheetSide side,
    required bool isVertical,
    required double width,
    required double height,
    required Color color,
    required BorderRadius radius,
  }) {
    final pill = Container(
      key: const ValueKey('shad_sheet_drag_pill'),
      width: isVertical ? width : height,
      height: isVertical ? height : width,
      decoration: BoxDecoration(color: color, borderRadius: radius),
    );
    // Asymmetric padding: 28px on the outer edge + 12px on the
    // sheet-adjacent edge (+ 4px pill = 44px touch target). Keeps the
    // Apple HIG minimum tap area while pulling the pill visually close
    // to the sheet body.
    const outerPad = 28.0;
    const sheetPad = 12.0;
    final padding = switch (side) {
      ShadSheetSide.bottom => const EdgeInsets.only(
        top: outerPad,
        bottom: sheetPad,
      ),
      ShadSheetSide.top => const EdgeInsets.only(
        top: sheetPad,
        bottom: outerPad,
      ),
      ShadSheetSide.left => const EdgeInsets.only(
        left: sheetPad,
        right: outerPad,
      ),
      ShadSheetSide.right => const EdgeInsets.only(
        left: outerPad,
        right: sheetPad,
      ),
    };
    return Padding(
      padding: padding,
      child: Center(child: pill),
    );
  }

  // The sheet tree composition lives in sheet_build.dart as top-level
  // functions taking this state, so the state class stays under the
  // 600-LOC cap; the logic is unchanged.
  @override
  Widget build(BuildContext context) => _buildSheet(this, context);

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
  EdgeInsets expandableSafeAreaInsets(
    ShadSheetSide side,
    bool expandCrossSide,
  ) {
    final viewPadding = MediaQuery.paddingOf(context);
    final crossInset = expandCrossSide ? viewPadding : EdgeInsets.zero;
    return switch (side) {
      ShadSheetSide.bottom => EdgeInsets.only(
        bottom: viewPadding.bottom,
        left: crossInset.left,
        right: crossInset.right,
      ),
      ShadSheetSide.top => EdgeInsets.only(
        top: viewPadding.top,
        left: crossInset.left,
        right: crossInset.right,
      ),
      ShadSheetSide.left => EdgeInsets.only(
        top: crossInset.top,
        bottom: crossInset.bottom,
        left: viewPadding.left,
      ),
      ShadSheetSide.right => EdgeInsets.only(
        top: crossInset.top,
        bottom: crossInset.bottom,
        right: viewPadding.right,
      ),
    };
  }

  // Proportional free-edge inset that keeps the resize handle reachable below
  // the notch / Dynamic Island. Proportional (not gated at full size) so a
  // drag away from full size doesn't cause a hard layout jump.
  EdgeInsets expandableOuterInsets(ShadSheetSide side, Size mSize) {
    final viewPadding = MediaQuery.viewPaddingOf(context);
    final screenDim = side.isVertical ? mSize.height : mSize.width;
    final freeEdgeOffset = (1.0 - sizeController.size) * screenDim;
    return switch (side) {
      ShadSheetSide.bottom => EdgeInsets.only(
        top: (viewPadding.top - freeEdgeOffset).clamp(0.0, viewPadding.top),
      ),
      ShadSheetSide.top => EdgeInsets.only(
        bottom: (viewPadding.bottom - freeEdgeOffset).clamp(
          0.0,
          viewPadding.bottom,
        ),
      ),
      ShadSheetSide.left => EdgeInsets.only(
        right: (viewPadding.right - freeEdgeOffset).clamp(
          0.0,
          viewPadding.right,
        ),
      ),
      ShadSheetSide.right => EdgeInsets.only(
        left: (viewPadding.left - freeEdgeOffset).clamp(0.0, viewPadding.left),
      ),
    };
  }
}
