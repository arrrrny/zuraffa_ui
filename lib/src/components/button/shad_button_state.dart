part of '../button.dart';

class _ShadButtonState extends State<ShadButton> {
  ShadStatesController? _statesController;
  FocusNode? _focusNode;

  ShadStatesController get statesController =>
      widget.statesController ?? _statesController!;

  FocusNode get focusNode => widget.focusNode ?? _focusNode!;

  @override
  void initState() {
    super.initState();
    if (widget.statesController == null) {
      _statesController = ShadStatesController();
    }
    if (widget.focusNode == null) _focusNode = FocusNode();
    statesController.update(ShadState.disabled, !widget.enabled);
    focusNode.addListener(onFocusChange);
  }

  @override
  void didUpdateWidget(covariant ShadButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled) {
      statesController.update(ShadState.disabled, !widget.enabled);
    }
    if (oldWidget.statesController != widget.statesController) {
      if (oldWidget.statesController == null) {
        // The internal controller is no longer in use: it is ours to dispose.
        _statesController?.dispose();
        _statesController = null;
      }
      if (widget.statesController == null) {
        _statesController = ShadStatesController();
      }
      statesController
        ..update(ShadState.disabled, !widget.enabled)
        ..update(
          ShadState.focused,
          (widget.focusNode ?? _focusNode)?.hasFocus ?? false,
        );
    }
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _focusNode)?.removeListener(onFocusChange);
      if (oldWidget.focusNode == null) {
        // The internal node is no longer in use: it is ours to dispose.
        _focusNode?.dispose();
        _focusNode = null;
      }
      if (widget.focusNode == null) {
        _focusNode = FocusNode();
      }
      focusNode.addListener(onFocusChange);
      statesController.update(ShadState.focused, focusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    _statesController?.dispose();
    focusNode.removeListener(onFocusChange);
    _focusNode?.dispose();
    super.dispose();
  }

  void onFocusChange() {
    statesController.update(ShadState.focused, focusNode.hasFocus);
  }

  ShadButtonTheme buttonTheme(ShadThemeData theme) {
    return switch (widget.variant) {
      ShadButtonVariant.primary => theme.primaryButtonTheme,
      ShadButtonVariant.destructive => theme.destructiveButtonTheme,
      ShadButtonVariant.secondary => theme.secondaryButtonTheme,
      ShadButtonVariant.ghost => theme.ghostButtonTheme,
      ShadButtonVariant.outline => theme.outlineButtonTheme,
      ShadButtonVariant.link => theme.linkButtonTheme,
    };
  }

  ShadButtonSizeTheme sizeTheme(
    ShadThemeData theme,
    ShadButtonSize size,
  ) {
    switch (size) {
      case ShadButtonSize.sm:
        return buttonTheme(theme).sizesTheme?.sm ?? theme.buttonSizesTheme.sm!;
      case ShadButtonSize.lg:
        return buttonTheme(theme).sizesTheme?.lg ?? theme.buttonSizesTheme.lg!;
      case ShadButtonSize.regular:
        return buttonTheme(theme).sizesTheme?.regular ??
            theme.buttonSizesTheme.regular!;
    }
  }

  double defaultHeightForSize(ShadThemeData theme, ShadButtonSize size) {
    return sizeTheme(theme, size).height;
  }

  double height(ShadThemeData theme) {
    if (widget.height != null) return widget.height!;
    if (buttonTheme(theme).height != null) {
      return buttonTheme(theme).height!;
    }
    if (widget.size != null) {
      return defaultHeightForSize(theme, widget.size!);
    }
    return defaultHeightForSize(
      theme,
      buttonTheme(theme).size ?? ShadButtonSize.regular,
    );
  }

  double? defaultWidthForSize(ShadThemeData theme, ShadButtonSize size) {
    return sizeTheme(theme, size).width;
  }

  double? width(ShadThemeData theme) {
    if (widget.width != null) return widget.width!;
    if (buttonTheme(theme).width != null) {
      return buttonTheme(theme).width!;
    }
    if (widget.size != null) {
      return defaultWidthForSize(theme, widget.size!);
    }
    return defaultWidthForSize(
      theme,
      buttonTheme(theme).size ?? ShadButtonSize.regular,
    );
  }

  EdgeInsetsGeometry defaultPaddingForSize(
    ShadThemeData theme,
    ShadButtonSize size,
  ) {
    return sizeTheme(theme, size).padding;
  }

  EdgeInsetsGeometry padding(ShadThemeData theme) {
    if (widget.padding != null) return widget.padding!;
    if (widget.size != null) {
      return defaultPaddingForSize(theme, widget.size!);
    }
    return defaultPaddingForSize(
      theme,
      buttonTheme(theme).size ?? ShadButtonSize.regular,
    );
  }

  Color? background(ShadThemeData theme) {
    return widget.backgroundColor ?? buttonTheme(theme).backgroundColor;
  }

  Color? hoverBackground(ShadThemeData theme) {
    return widget.hoverBackgroundColor ??
        buttonTheme(theme).hoverBackgroundColor;
  }

  Color foreground(ShadThemeData theme) {
    if (widget.foregroundColor != null) return widget.foregroundColor!;

    final btnThemeForegroundColor = buttonTheme(theme).foregroundColor;
    assert(
      btnThemeForegroundColor != null,
      'Button foregroundColor is null in ShadButtonTheme',
    );
    return buttonTheme(theme).foregroundColor!;
  }

  Color hoverForeground(ShadThemeData theme) {
    if (widget.hoverForegroundColor != null) {
      return widget.hoverForegroundColor!;
    }
    final btnThemeHoverForegroundColor = buttonTheme(
      theme,
    ).hoverForegroundColor;
    assert(
      btnThemeHoverForegroundColor != null,
      'Button hoverForegroundColor is null in ShadButtonTheme',
    );
    return buttonTheme(theme).hoverForegroundColor!;
  }

  Color pressedBackgroundColor(ShadThemeData theme) {
    return widget.pressedBackgroundColor ??
        buttonTheme(theme).pressedBackgroundColor!;
  }

  Color pressedForegroundColor(ShadThemeData theme) {
    return widget.pressedForegroundColor ??
        buttonTheme(theme).pressedForegroundColor!;
  }

  TextDecoration? textDecoration(
    ShadThemeData theme, {
    required bool hovered,
  }) {
    if (hovered) {
      return widget.hoverTextDecoration ??
          buttonTheme(theme).hoverTextDecoration;
    }
    return widget.textDecoration ?? buttonTheme(theme).textDecoration;
  }

  MouseCursor cursor(ShadThemeData theme) {
    if (widget.cursor != null) return widget.cursor!;
    return (widget.enabled
        ? buttonTheme(theme).cursor ?? SystemMouseCursors.click
        : MouseCursor.defer);
  }

  Gradient? gradient(ShadThemeData theme) {
    return widget.gradient ?? buttonTheme(theme).gradient;
  }

  List<BoxShadow>? shadows(ShadThemeData theme) {
    return widget.shadows ?? buttonTheme(theme).shadows;
  }

  void onTap() {
    if (widget.onPressed == null) return;
    widget.onPressed!();
  }

  @override
  Widget build(BuildContext context) {
    assert(debugCheckHasShadTheme(context));
    final theme = ShadTheme.of(context);
    final iconTheme = IconTheme.of(context);

    final hasPressedBackgroundColor =
        widget.pressedBackgroundColor != null ||
        buttonTheme(theme).pressedBackgroundColor != null;
    final hasPressedForegroundColor =
        widget.pressedForegroundColor != null ||
        buttonTheme(theme).pressedForegroundColor != null;

    final effectiveDecoration =
        (buttonTheme(theme).decoration ?? const ShadDecoration()).merge(
          widget.decoration,
        );

    final effectiveMainAxisAlignment =
        widget.mainAxisAlignment ??
        buttonTheme(theme).mainAxisAlignment ??
        MainAxisAlignment.center;

    final effectiveCrossAxisAlignment =
        widget.crossAxisAlignment ??
        buttonTheme(theme).crossAxisAlignment ??
        CrossAxisAlignment.center;

    final effectiveLongPressDuration =
        widget.longPressDuration ?? buttonTheme(theme).longPressDuration;

    final effectiveHoverStrategies =
        widget.hoverStrategies ??
        buttonTheme(theme).hoverStrategies ??
        theme.hoverStrategies;

    final effectiveTextDirection =
        widget.textDirection ?? buttonTheme(theme).textDirection;

    final effectiveGap = widget.gap ?? buttonTheme(theme).gap ?? 8;

    final effectiveExpands =
        widget.expands ?? buttonTheme(theme).expands ?? false;

    final effectiveCanRequestFocus = widget.canRequestFocus ?? widget.enabled;

    final keyboardTriggers = <ShortcutActivator>[
      const SingleActivator(LogicalKeyboardKey.enter),
      const SingleActivator(LogicalKeyboardKey.space),
    ];

    final effectiveTextStyle =
        widget.textStyle ??
        buttonTheme(theme).textStyle ??
        theme.textTheme.small;

    final effectiveWidth = width(theme) ?? 0;
    final effectiveHeight = height(theme);

    return CallbackShortcuts(
      bindings: {
        for (final trigger in keyboardTriggers)
          trigger: () {
            if (!widget.enabled) return;
            onTap();
          },
      },
      child: ValueListenableBuilder(
        valueListenable: statesController,
        builder: (context, states, _) {
          final pressed = states.contains(ShadState.pressed);
          final hovered = states.contains(ShadState.hovered);
          final enabled = !states.contains(ShadState.disabled);

          final effectiveBackgroundColor = hasPressedBackgroundColor && pressed
              ? pressedBackgroundColor(theme)
              : hovered
              ? hoverBackground(theme)
              : background(theme);

          final effectiveForegroundColor = hasPressedForegroundColor && pressed
              ? pressedForegroundColor(theme)
              : hovered
              ? hoverForeground(theme)
              : foreground(theme);

          final updatedDecoration = effectiveDecoration.copyWith(
            color: effectiveBackgroundColor,
            gradient: gradient(theme),
            shadows: shadows(theme),
          );

          var child = widget.child;

          if (widget.child != null && effectiveExpands) {
            child = Expanded(child: widget.child!);
          }

          return IconTheme(
            data: iconTheme.copyWith(color: effectiveForegroundColor),
            child: DefaultTextStyle(
              style: effectiveTextStyle.copyWith(
                color: effectiveForegroundColor,
                decoration: textDecoration(
                  theme,
                  hovered: hovered,
                ),
                decorationColor: foreground(theme),
                decorationStyle: TextDecorationStyle.solid,
              ),
              textAlign: TextAlign.center,
              child: Semantics(
                container: true,
                button: true,
                focusable: enabled,
                enabled: enabled,
                child: Opacity(
                  opacity: enabled ? 1 : .5,
                  child: AbsorbPointer(
                    absorbing: !enabled,
                    child: ShadFocusable(
                      canRequestFocus: effectiveCanRequestFocus,
                      autofocus: widget.autofocus,
                      focusNode: focusNode,
                      onFocusChange: widget.onFocusChange,
                      builder: (context, focused, child) => ShadDecorator(
                        decoration: updatedDecoration,
                        focused: focused,
                        // The label must live on the tappable node itself: a
                        // container-only label leaves the gesture detector's
                        // tap node unlabeled and fails the labeled tap-target
                        // guideline (#628). Unlabeled buttons are untouched.
                        child: widget.semanticLabel == null
                            ? child
                            : Semantics(
                                label: widget.semanticLabel,
                                button: true,
                                child: child,
                              ),
                      ),
                      child: ShadGestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onHoverChange: (value) {
                          statesController.update(ShadState.hovered, value);
                          widget.onHoverChange?.call(value);
                        },
                        hoverStrategies: effectiveHoverStrategies,
                        cursor: cursor(theme),
                        onLongPress: widget.onLongPress,
                        onTap: widget.onPressed == null ? null : onTap,
                        onTapDown: (details) {
                          statesController.update(ShadState.pressed, true);
                          widget.onTapDown?.call(details);
                        },
                        onTapUp: (details) {
                          statesController.update(ShadState.pressed, false);
                          widget.onTapUp?.call(details);
                        },
                        onTapCancel: () {
                          statesController.update(ShadState.pressed, false);
                          widget.onTapCancel?.call();
                        },
                        onSecondaryTapDown: (details) {
                          widget.onSecondaryTapDown?.call(details);
                        },
                        onSecondaryTapUp: (details) {
                          widget.onSecondaryTapUp?.call(details);
                        },
                        onSecondaryTapCancel: () {
                          widget.onSecondaryTapCancel?.call();
                        },
                        onDoubleTap: widget.onDoubleTap,
                        onDoubleTapDown: widget.onDoubleTapDown,
                        onDoubleTapCancel: widget.onDoubleTapCancel,
                        onLongPressCancel: widget.onLongPressCancel,
                        onLongPressEnd: widget.onLongPressEnd,
                        onLongPressUp: widget.onLongPressUp,
                        onLongPressDown: widget.onLongPressDown,
                        onLongPressStart: widget.onLongPressStart,
                        longPressDuration: effectiveLongPressDuration,
                        child: SelectionContainer.disabled(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minWidth: effectiveWidth,
                              // When the width is 0 or null, we set maxWidth to
                              // infinity to allow the button to size itself
                              // based on its child.
                              maxWidth: effectiveWidth == 0
                                  ? double.infinity
                                  : effectiveWidth,
                              minHeight: effectiveHeight,
                              // When the height is 0, we set maxHeight to
                              // infinity to allow the button to size itself
                              // based on its child.
                              maxHeight: effectiveHeight == 0
                                  ? double.infinity
                                  : effectiveHeight,
                            ),
                            child: Padding(
                              padding: padding(theme),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: effectiveCrossAxisAlignment,
                                mainAxisAlignment: effectiveMainAxisAlignment,
                                textDirection: effectiveTextDirection,
                                children: [
                                  if (widget.leading != null) widget.leading!,
                                  // A long label must wrap inside the
                                  // button instead of overflowing its Row.
                                  if (widget.child != null)
                                    Flexible(child: child!),
                                  if (widget.trailing != null) widget.trailing!,
                                ].separatedBy(SizedBox(width: effectiveGap)),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
