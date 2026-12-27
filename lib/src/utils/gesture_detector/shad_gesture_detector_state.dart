part of '../gesture_detector.dart';

class _ShadGestureDetectorState extends State<ShadGestureDetector> {
  bool hovered = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reset the hover state when another route covers this widget. A hover
    // started by a tap (see [ShadHoverStrategies]) has no pointer that can
    // exit the widget, so without this it would survive the navigation and be
    // restored, eg showing a tooltip again, once the route is displayed again.
    //
    // [ModalRoute.isCurrentOf] covers the routes pushed on the same navigator,
    // including the non-opaque ones such as a dialog, while [TickerMode]
    // covers the opaque routes pushed on a parent navigator, because the
    // overlay disables the tickers of the entries it hides. Both are read
    // unconditionally so that both dependencies are registered.
    final isCurrent = ModalRoute.isCurrentOf(context) ?? true;
    final tickersEnabled = TickerMode.valuesOf(context).enabled;
    if ((isCurrent && tickersEnabled) || !hovered) return;
    // Resolved here because [ShadTheme.of] must not be called from a
    // post-frame callback.
    final hoverStrategies =
        widget.hoverStrategies ?? ShadTheme.of(context).hoverStrategies;
    // Deferred because the listeners may rebuild widgets outside of this
    // subtree, eg the overlay of a tooltip, which is not allowed during a
    // build. The state is cleared inside the callback so that it never
    // disagrees with what the listeners were told.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      hovered = false;
      widget.onHoverChange?.call(false);
      hoverStrategies.onHoverChange?.call(false);
    });
  }

  // See https://github.com/nank1ro/flutter-shadcn-ui/issues/319
  Offset correctGlobalPosition(BuildContext context, Offset globalPosition) {
    // Get the root navigator's overlay (screen coordinates)
    final rootNavigator = Navigator.maybeOf(context, rootNavigator: true);
    final rootOverlay = rootNavigator?.overlay;
    if (rootOverlay == null) return globalPosition;

    // Get the shell navigator's overlay (nearest Navigator)
    final shellNavigator = Navigator.maybeOf(context);
    final shellOverlay = shellNavigator?.overlay;
    if (shellOverlay == null || shellOverlay == rootOverlay) {
      return globalPosition;
    }

    final shellRenderObject = shellOverlay.context.findRenderObject();
    if (shellRenderObject is! RenderBox) {
      return globalPosition;
    }

    final shellOffset = shellRenderObject.localToGlobal(Offset.zero);
    final correctedPosition = globalPosition - shellOffset;

    return correctedPosition;
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final configuration = ScrollConfiguration.of(context);

    final effectiveHoverStrategies =
        widget.hoverStrategies ?? theme.hoverStrategies;
    final gestures = <Type, GestureRecognizerFactory>{};
    final gestureSettings = MediaQuery.maybeGestureSettingsOf(context);

    void setHover(ShadHoverStrategy strategy) {
      final presentInHover = effectiveHoverStrategies.hover.contains(strategy);
      final presentInUnhover = effectiveHoverStrategies.unhover.contains(
        strategy,
      );

      // Toggle the hover state if the strategy is present in both hover and
      // unhover sets.
      if (presentInHover && presentInUnhover) {
        hovered = !hovered;
        widget.onHoverChange?.call(hovered);
        effectiveHoverStrategies.onHoverChange?.call(hovered);
        return;
      }

      if (presentInHover) {
        widget.onHoverChange?.call(true);
        effectiveHoverStrategies.onHoverChange?.call(true);
        hovered = true;
      } else if (presentInUnhover) {
        widget.onHoverChange?.call(false);
        effectiveHoverStrategies.onHoverChange?.call(false);
        hovered = false;
      }
    }

    void effectiveOnTapDown(TapDownDetails d) {
      setHover(ShadHoverStrategy.onTapDown);
      final correctedGlobalPosition = correctGlobalPosition(
        context,
        d.globalPosition,
      );
      widget.onTapDown?.call(
        d.copyWith(globalPosition: correctedGlobalPosition),
      );
    }

    void effectiveOnTap() {
      setHover(ShadHoverStrategy.onTap);
      widget.onTap?.call();
    }

    void effectiveOnTapOutside(PointerDownEvent event) {
      setHover(ShadHoverStrategy.onTapOutside);
      widget.onTapOutside?.call();
    }

    void effectiveOnSecondaryTapDown(TapDownDetails d) {
      final correctedGlobalPosition = correctGlobalPosition(
        context,
        d.globalPosition,
      );
      widget.onSecondaryTapDown?.call(
        d.copyWith(globalPosition: correctedGlobalPosition),
      );
    }

    void effectiveOnSecondaryTapUp(TapUpDetails d) {
      final correctedGlobalPosition = correctGlobalPosition(
        context,
        d.globalPosition,
      );
      widget.onSecondaryTapUp?.call(
        d.copyWith(globalPosition: correctedGlobalPosition),
      );
    }

    void effectiveOnSecondaryTapCancel() {
      widget.onSecondaryTapCancel?.call();
    }

    void effectiveOnSecondaryTap() {
      widget.onSecondaryTap?.call();
    }

    void effectiveOnTapUp(TapUpDetails d) {
      setHover(ShadHoverStrategy.onTapUp);
      final correctedGlobalPosition = correctGlobalPosition(
        context,
        d.globalPosition,
      );
      widget.onTapUp?.call(d.copyWith(globalPosition: correctedGlobalPosition));
    }

    void effectiveOnTapCancel() {
      setHover(ShadHoverStrategy.onTapCancel);
      widget.onTapCancel?.call();
    }

    void effectiveOnDoubleTapDown(TapDownDetails d) {
      setHover(ShadHoverStrategy.onDoubleTapDown);
      final correctedGlobalPosition = correctGlobalPosition(
        context,
        d.globalPosition,
      );
      widget.onDoubleTapDown?.call(
        d.copyWith(globalPosition: correctedGlobalPosition),
      );
    }

    void effectiveOnDoubleTapCancel() {
      setHover(ShadHoverStrategy.onDoubleTapCancel);
      widget.onDoubleTapCancel?.call();
    }

    void effectiveOnLongPressStart(LongPressStartDetails d) {
      setHover(ShadHoverStrategy.onLongPressStart);
      final correctedGlobalPosition = correctGlobalPosition(
        context,
        d.globalPosition,
      );
      widget.onLongPressStart?.call(
        d.copyWith(globalPosition: correctedGlobalPosition),
      );
    }

    void effectiveOnLongPressCancel() {
      setHover(ShadHoverStrategy.onLongPressCancel);
      widget.onLongPressCancel?.call();
    }

    void effectiveOnLongPressUp() {
      setHover(ShadHoverStrategy.onLongPressUp);
      widget.onLongPressUp?.call();
    }

    void effectiveOnLongPressDown(LongPressDownDetails d) {
      setHover(ShadHoverStrategy.onLongPressDown);
      final correctedGlobalPosition = correctGlobalPosition(
        context,
        d.globalPosition,
      );
      widget.onLongPressDown?.call(
        d.copyWith(globalPosition: correctedGlobalPosition),
      );
    }

    void effectiveOnLongPressEnd(LongPressEndDetails d) {
      setHover(ShadHoverStrategy.onLongPressEnd);
      final correctedGlobalPosition = correctGlobalPosition(
        context,
        d.globalPosition,
      );
      widget.onLongPressEnd?.call(
        d.copyWith(globalPosition: correctedGlobalPosition),
      );
    }

    gestures[TapGestureRecognizer] =
        GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
          () => TapGestureRecognizer(
            debugOwner: this,
            supportedDevices: widget.supportedDevices,
          ),
          (TapGestureRecognizer instance) {
            instance
              ..onTapDown = effectiveOnTapDown
              ..onTapUp = effectiveOnTapUp
              ..onTap = effectiveOnTap
              ..onTapCancel = effectiveOnTapCancel
              ..onSecondaryTapDown = effectiveOnSecondaryTapDown
              ..onSecondaryTapUp = effectiveOnSecondaryTapUp
              ..onSecondaryTap = effectiveOnSecondaryTap
              ..onSecondaryTapCancel = effectiveOnSecondaryTapCancel
              ..gestureSettings = gestureSettings
              ..supportedDevices = widget.supportedDevices;
          },
        );

    if (widget.onDoubleTap != null ||
        widget.onDoubleTapDown != null ||
        widget.onDoubleTapCancel != null) {
      gestures[DoubleTapGestureRecognizer] =
          GestureRecognizerFactoryWithHandlers<DoubleTapGestureRecognizer>(
            () => DoubleTapGestureRecognizer(
              debugOwner: this,
              supportedDevices: widget.supportedDevices,
            ),
            (DoubleTapGestureRecognizer instance) {
              instance
                ..onDoubleTapDown = effectiveOnDoubleTapDown
                ..onDoubleTap = widget.onDoubleTap
                ..onDoubleTapCancel = effectiveOnDoubleTapCancel
                ..gestureSettings = gestureSettings
                ..supportedDevices = widget.supportedDevices;
            },
          );
    }

    if (widget.onLongPressDown != null ||
        widget.onLongPressCancel != null ||
        widget.onLongPress != null ||
        widget.onLongPressStart != null ||
        widget.onLongPressMoveUpdate != null ||
        widget.onLongPressUp != null ||
        widget.onLongPressEnd != null) {
      gestures[LongPressGestureRecognizer] =
          GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
            () => LongPressGestureRecognizer(
              duration:
                  widget.longPressDuration ??
                  effectiveHoverStrategies.longPressDuration ??
                  kLongPressTimeout,
              debugOwner: this,
              supportedDevices: widget.supportedDevices,
            ),
            (LongPressGestureRecognizer instance) {
              instance
                ..onLongPressDown = effectiveOnLongPressDown
                ..onLongPressCancel = effectiveOnLongPressCancel
                ..onLongPress = widget.onLongPress
                ..onLongPressStart = effectiveOnLongPressStart
                ..onLongPressMoveUpdate = widget.onLongPressMoveUpdate
                ..onLongPressUp = effectiveOnLongPressUp
                ..onLongPressEnd = effectiveOnLongPressEnd
                ..gestureSettings = gestureSettings
                ..supportedDevices = widget.supportedDevices;
            },
          );
    }

    if (widget.onForcePressStart != null ||
        widget.onForcePressPeak != null ||
        widget.onForcePressUpdate != null ||
        widget.onForcePressEnd != null) {
      gestures[ForcePressGestureRecognizer] =
          GestureRecognizerFactoryWithHandlers<ForcePressGestureRecognizer>(
            () => ForcePressGestureRecognizer(
              debugOwner: this,
              supportedDevices: widget.supportedDevices,
              startPressure: widget.forceStartPressure,
              peakPressure: widget.forcePeakPressure,
            ),
            (ForcePressGestureRecognizer instance) {
              instance
                ..onStart = widget.onForcePressStart
                ..onPeak = widget.onForcePressPeak
                ..onUpdate = widget.onForcePressUpdate
                ..onEnd = widget.onForcePressEnd
                ..gestureSettings = gestureSettings
                ..supportedDevices = widget.supportedDevices;
            },
          );
    }

    if (widget.onPanDown != null ||
        widget.onPanStart != null ||
        widget.onPanUpdate != null ||
        widget.onPanEnd != null ||
        widget.onPanCancel != null) {
      gestures[PanGestureRecognizer] =
          GestureRecognizerFactoryWithHandlers<PanGestureRecognizer>(
            () => PanGestureRecognizer(
              debugOwner: this,
              supportedDevices: widget.supportedDevices,
            ),
            (PanGestureRecognizer instance) {
              instance
                ..onDown = widget.onPanDown
                ..onStart = widget.onPanStart
                ..onUpdate = widget.onPanUpdate
                ..onEnd = widget.onPanEnd
                ..onCancel = widget.onPanCancel
                ..dragStartBehavior = widget.dragStartBehavior
                ..multitouchDragStrategy = configuration
                    .getMultitouchDragStrategy(context)
                ..gestureSettings = gestureSettings
                ..supportedDevices = widget.supportedDevices;
            },
          );
    }

    return TapRegion(
      onTapOutside: effectiveOnTapOutside,
      groupId: widget.groupId,
      child: MouseRegion(
        cursor: widget.cursor,
        onEnter: (_) {
          if (hovered) return;
          hovered = true;
          widget.onHoverChange?.call(true);
          effectiveHoverStrategies.onHoverChange?.call(true);
        },
        onExit: (_) {
          if (!hovered) return;
          hovered = false;
          widget.onHoverChange?.call(false);
          effectiveHoverStrategies.onHoverChange?.call(false);
        },
        child: RawGestureDetector(
          gestures: gestures,
          behavior: widget.behavior,
          excludeFromSemantics: widget.excludeFromSemantics,
          child: widget.child,
        ),
      ),
    );
  }
}
