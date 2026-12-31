part of '../slider.dart';

class _ShadSliderState extends State<ShadSlider>
    with ShadFocusNodeOwnerMixin<ShadSlider> {
  final _controllerResource = OwnedResource<ShadSliderController>(
    disposer: (c) => c.dispose(),
  );

  ShadSliderController get _c => _controllerResource.resource!;

  @override
  FocusNode? get externalFocusNode => widget.focusNode;

  // The slider reads the focused flag from ShadFocusable and does not rebuild
  // on focus changes; it only needs ownership bookkeeping, so the mixin
  // reconciles the internal node without attaching a listener.
  @override
  bool get observesFocusChanges => false;

  @override
  void initState() {
    super.initState(); // mixin creates the owned focus node
    _controllerResource.adopt(
      widget.controller,
      () => ShadSliderController(initialValue: widget.initialValue!),
    );
  }

  @override
  void didUpdateWidget(covariant ShadSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Re-adopting reuses the live owned controller across rebuilds (preserving
    // #517: an external controller is never disposed) and rebinds on change.
    _controllerResource.adopt(
      widget.controller,
      () => ShadSliderController(initialValue: widget.initialValue!),
    );
    syncFocusNodeOwner(oldWidget.focusNode);
  }

  @override
  void dispose() {
    // Never disposes an external controller (issue #517); the mixin detaches
    // and disposes only the owned focus node.
    _controllerResource.disposeIfOwned();
    super.dispose();
  }

  void _updateSliderValue(double newValue) {
    final effectiveMin = widget.min ?? 0;
    final effectiveMax = widget.max ?? 1;
    var clampedValue = newValue.clamp(effectiveMin, effectiveMax);

    if (widget.divisions != null) {
      final step = (effectiveMax - effectiveMin) / widget.divisions!;
      clampedValue =
          ((clampedValue - effectiveMin) / step).round() * step + effectiveMin;
    }

    if (clampedValue != _c.value) {
      _c.value = clampedValue;
      widget.onChanged?.call(clampedValue);
    }
  }

  void _handleTrackTap(Offset localPosition, BoxConstraints constraints) {
    final effectiveMin = widget.min ?? 0;
    final effectiveMax = widget.max ?? 1;
    final newValue =
        effectiveMin +
        (localPosition.dx / constraints.maxWidth) *
            (effectiveMax - effectiveMin);
    _updateSliderValue(newValue);
  }

  void _handleTrackPan(Offset localPosition, BoxConstraints constraints) {
    final effectiveMin = widget.min ?? 0;
    final effectiveMax = widget.max ?? 1;
    final newValue =
        effectiveMin +
        (localPosition.dx / constraints.maxWidth) *
            (effectiveMax - effectiveMin);
    _updateSliderValue(newValue);
  }

  bool _handleKeyEvent(KeyEvent event) {
    if (!widget.enabled ||
        (event is! KeyDownEvent && event is! KeyRepeatEvent)) {
      return false;
    }

    final effectiveMin = widget.min ?? 0;
    final effectiveMax = widget.max ?? 1;
    final range = effectiveMax - effectiveMin;

    double increment;
    if (widget.divisions != null && widget.divisions! > 0) {
      increment = range / widget.divisions!;
    } else {
      increment = range * 0.01; // 1% of range for smooth movement
    }

    if (HardwareKeyboard.instance.isShiftPressed) {
      increment *= 10;
    }

    var newValue = _c.value;

    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowLeft:
      case LogicalKeyboardKey.arrowDown:
        newValue -= increment;
      case LogicalKeyboardKey.arrowRight:
      case LogicalKeyboardKey.arrowUp:
        newValue += increment;
      default:
        return false;
    }

    _updateSliderValue(newValue);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    final effectiveMouseCursor =
        widget.mouseCursor ??
        theme.sliderTheme.mouseCursor ??
        SystemMouseCursors.click;
    final effectiveDisabledMouseCursor =
        widget.disabledMouseCursor ??
        theme.sliderTheme.disabledMouseCursor ??
        SystemMouseCursors.forbidden;

    final effectiveMin = widget.min ?? theme.sliderTheme.min ?? 0;
    final effectiveMax = widget.max ?? theme.sliderTheme.max ?? 1;

    final effectiveThumbColor =
        widget.thumbColor ??
        theme.sliderTheme.thumbColor ??
        theme.colorScheme.background;

    final effectiveThumbBorderColor =
        widget.thumbBorderColor ??
        theme.sliderTheme.thumbBorderColor ??
        theme.colorScheme.primary;

    final effectiveDisabledThumbColor =
        widget.disabledThumbColor ??
        theme.sliderTheme.disabledThumbColor ??
        theme.colorScheme.background;

    final effectiveDisabledThumbBorderColor =
        widget.disabledThumbBorderColor ??
        theme.sliderTheme.disabledThumbBorderColor ??
        theme.colorScheme.primary.withValues(alpha: .5);

    final effectiveThumbBorder = widget.enabled
        ? effectiveThumbBorderColor
        : effectiveDisabledThumbBorderColor;

    final effectiveActiveTrackColor =
        widget.activeTrackColor ??
        theme.sliderTheme.activeTrackColor ??
        theme.colorScheme.primary;

    final effectiveInactiveTrackColor =
        widget.inactiveTrackColor ??
        theme.sliderTheme.inactiveTrackColor ??
        theme.colorScheme.secondary;

    final effectiveDisabledActiveTrackColor =
        widget.disabledActiveTrackColor ??
        theme.sliderTheme.disabledActiveTrackColor ??
        theme.colorScheme.primary.withValues(alpha: .5);

    final effectiveDisabledInactiveTrackColor =
        widget.disabledInactiveTrackColor ??
        theme.sliderTheme.disabledInactiveTrackColor ??
        theme.colorScheme.secondary.withValues(alpha: .5);

    final effectiveTrackHeight =
        widget.trackHeight ?? theme.sliderTheme.trackHeight ?? 8;

    final effectiveThumbRadius =
        widget.thumbRadius ?? theme.sliderTheme.thumbRadius ?? 10.0;

    final effectiveAllowedInteraction =
        widget.allowedInteraction ?? ShadSliderInteraction.tapAndSlide;

    // Focus ring configuration
    const focusRingBorderWidth = 2.0;
    const focusRingPadding = 2.0;
    const thumbBorderWidth = 2.0;

    // Division marks configuration
    const divisionMarkWidth = 2.0;
    const divisionMarkHeight = 6.0;
    const divisionMarkOffset = 1.0;
    const divisionMarkBorderRadius = 1.0;

    // Track border radius
    const activeTrackBorderRadius = 8.0;

    // Calculate total additional space needed when focused
    const focusRingTotalSpace = (focusRingBorderWidth + focusRingPadding) * 2;

    return ValueListenableBuilder(
      valueListenable: _c,
      builder: (context, value, child) {
        return Semantics(
          slider: true,
          label:
              widget.semanticFormatterCallback?.call(value) ?? value.toString(),
          value:
              widget.semanticFormatterCallback?.call(value) ?? value.toString(),
          child: ShadFocusable(
            canRequestFocus: widget.enabled,
            focusNode: focusNode,
            onKeyEvent: (node, event) {
              return _handleKeyEvent(event)
                  ? KeyEventResult.handled
                  : KeyEventResult.ignored;
            },
            builder: (context, focused, child) {
              return ValueListenableBuilder(
                valueListenable: _c,
                builder: (context, value, child) {
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      assert(
                        constraints.hasBoundedWidth,
                        'ShadSlider requires a bounded width',
                      );
                      // Calculate the effective width available for the track
                      final effectiveTrackWidth = constraints.maxWidth;
                      final trackColor = widget.enabled
                          ? effectiveInactiveTrackColor
                          : effectiveDisabledInactiveTrackColor;
                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          // Track: tap/slide handling per interaction mode
                          Semantics(
                            label:
                                widget.semanticFormatterCallback?.call(value) ??
                                value.toString(),
                            child: ShadGestureDetector(
                              cursor: widget.enabled
                                  ? effectiveMouseCursor
                                  : effectiveDisabledMouseCursor,
                              onTapDown:
                                  widget.enabled &&
                                      (effectiveAllowedInteraction ==
                                              ShadSliderInteraction
                                                  .tapAndSlide ||
                                          effectiveAllowedInteraction ==
                                              ShadSliderInteraction.tapOnly)
                                  ? (details) {
                                      final box =
                                          context.findRenderObject()!
                                              as RenderBox;
                                      final localPosition = box.globalToLocal(
                                        details.globalPosition,
                                      );
                                      _handleTrackTap(
                                        localPosition,
                                        constraints,
                                      );
                                    }
                                  : null,
                              onPanUpdate:
                                  widget.enabled &&
                                      (effectiveAllowedInteraction ==
                                              ShadSliderInteraction
                                                  .tapAndSlide ||
                                          effectiveAllowedInteraction ==
                                              ShadSliderInteraction.slideOnly)
                                  ? (details) {
                                      final box =
                                          context.findRenderObject()!
                                              as RenderBox;
                                      final localPosition = box.globalToLocal(
                                        details.globalPosition,
                                      );
                                      _handleTrackPan(
                                        localPosition,
                                        constraints,
                                      );
                                    }
                                  : null,
                              onPanStart: widget.enabled
                                  ? (details) => widget.onChangeStart?.call(
                                      _c.value,
                                    )
                                  : null,
                              onPanEnd: widget.enabled
                                  ? (details) => widget.onChangeEnd?.call(
                                      _c.value,
                                    )
                                  : null,
                              child: Stack(
                                children: [
                                  // whole track
                                  SizedBox(
                                    width: effectiveTrackWidth,
                                    height: effectiveTrackHeight,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        borderRadius: theme.radius,
                                        color: trackColor,
                                      ),
                                    ),
                                  ),
                                  // active track
                                  SizedBox(
                                    width:
                                        effectiveTrackWidth *
                                        ((effectiveMax - effectiveMin) == 0
                                                ? 0.0
                                                : ((value - effectiveMin) /
                                                      (effectiveMax -
                                                          effectiveMin)))
                                            .clamp(0.0, 1.0),
                                    height: effectiveTrackHeight,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(
                                            activeTrackBorderRadius,
                                          ),
                                          bottomLeft: Radius.circular(
                                            activeTrackBorderRadius,
                                          ),
                                        ),
                                        color: widget.enabled
                                            ? effectiveActiveTrackColor
                                            : effectiveDisabledActiveTrackColor,
                                      ),
                                    ),
                                  ),
                                  // division marks
                                  if (widget.divisions != null &&
                                      widget.divisions! > 0)
                                    ...List.generate(widget.divisions! + 1, (
                                      index,
                                    ) {
                                      final position =
                                          index / widget.divisions!;
                                      return Positioned(
                                        left:
                                            position * effectiveTrackWidth -
                                            divisionMarkOffset,
                                        top:
                                            (effectiveTrackHeight -
                                                divisionMarkHeight) /
                                            2,
                                        child: Container(
                                          width: divisionMarkWidth,
                                          height: divisionMarkHeight,
                                          decoration: BoxDecoration(
                                            color: widget.enabled
                                                ? theme.colorScheme.border
                                                : theme.colorScheme.border
                                                      .withValues(
                                                        alpha: 0.5,
                                                      ),
                                            borderRadius: BorderRadius.circular(
                                              divisionMarkBorderRadius,
                                            ),
                                          ),
                                        ),
                                      );
                                    }),
                                ],
                              ),
                            ),
                          ),
                          // thumb
                          Positioned(
                            left:
                                (((effectiveMax - effectiveMin) == 0
                                            ? 0.0
                                            : ((value - effectiveMin) /
                                                      (effectiveMax -
                                                          effectiveMin)) *
                                                  constraints.maxWidth) -
                                        effectiveThumbRadius -
                                        (focused ? focusRingTotalSpace / 2 : 0))
                                    .clamp(
                                      -(effectiveThumbRadius +
                                          (focused
                                              ? focusRingTotalSpace / 2
                                              : 0)),
                                      constraints.maxWidth -
                                          effectiveThumbRadius -
                                          (focused
                                              ? focusRingTotalSpace / 2
                                              : 0),
                                    ),
                            top:
                                (effectiveTrackHeight -
                                        effectiveThumbRadius * 2) /
                                    2 -
                                (focused ? focusRingTotalSpace / 2 : 0),
                            child: Semantics(
                              label:
                                  widget.semanticFormatterCallback?.call(
                                    value,
                                  ) ??
                                  value.toString(),
                              value:
                                  widget.semanticFormatterCallback?.call(
                                    value,
                                  ) ??
                                  value.toString(),
                              child: SizedBox(
                                width:
                                    effectiveThumbRadius * 2 +
                                    (focused ? focusRingTotalSpace : 0),
                                height:
                                    effectiveThumbRadius * 2 +
                                    (focused ? focusRingTotalSpace : 0),
                                child: ShadGestureDetector(
                                  cursor: widget.enabled
                                      ? effectiveMouseCursor
                                      : effectiveDisabledMouseCursor,
                                  onPanUpdate:
                                      widget.enabled &&
                                          (effectiveAllowedInteraction ==
                                                  ShadSliderInteraction
                                                      .tapAndSlide ||
                                              effectiveAllowedInteraction ==
                                                  ShadSliderInteraction
                                                      .slideOnly ||
                                              effectiveAllowedInteraction ==
                                                  ShadSliderInteraction
                                                      .slideThumb)
                                      ? (details) {
                                          final box =
                                              context.findRenderObject()!
                                                  as RenderBox;
                                          final localPosition = box
                                              .globalToLocal(
                                                details.globalPosition,
                                              );
                                          _handleTrackPan(
                                            localPosition,
                                            constraints,
                                          );
                                        }
                                      : null,
                                  onPanStart: widget.enabled
                                      ? (details) => widget.onChangeStart?.call(
                                          _c.value,
                                        )
                                      : null,
                                  onPanEnd: widget.enabled
                                      ? (details) => widget.onChangeEnd?.call(
                                          _c.value,
                                        )
                                      : null,
                                  child: focused
                                      ? Container(
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: widget.enabled
                                                ? effectiveThumbColor
                                                : effectiveDisabledThumbColor,
                                            border: Border.all(
                                              color: theme.colorScheme.ring,
                                              width: focusRingBorderWidth,
                                            ),
                                          ),
                                          child: Container(
                                            margin: const EdgeInsets.all(
                                              focusRingPadding,
                                            ),
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: widget.enabled
                                                  ? effectiveThumbColor
                                                  : effectiveDisabledThumbColor,
                                              border: Border.all(
                                                color: effectiveThumbBorder,
                                                width: thumbBorderWidth,
                                              ),
                                            ),
                                          ),
                                        )
                                      : Container(
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: widget.enabled
                                                ? effectiveThumbColor
                                                : effectiveDisabledThumbColor,
                                            border: Border.all(
                                              color: effectiveThumbBorder,
                                              width: thumbBorderWidth,
                                            ),
                                          ),
                                        ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}
