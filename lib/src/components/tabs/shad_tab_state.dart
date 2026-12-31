part of '../tabs.dart';

class _ShadTabState<T> extends State<ShadTab<T>> {
  FocusNode? _focusNode;

  FocusNode get focusNode => widget.focusNode ?? _focusNode!;

  late bool focused = focusNode.hasFocus;

  @override
  void initState() {
    super.initState();
    if (widget.focusNode == null) _focusNode = FocusNode();
    focusNode.addListener(focusNodeListener);
  }

  @override
  void didUpdateWidget(covariant ShadTab<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _focusNode)?.removeListener(focusNodeListener);
      if (oldWidget.focusNode == null) {
        // The internal node is no longer in use: it is ours to dispose.
        _focusNode?.dispose();
        _focusNode = null;
      }
      if (widget.focusNode == null) {
        _focusNode = FocusNode();
      }
      focusNode.addListener(focusNodeListener);
    }
  }

  @override
  void dispose() {
    focusNode.removeListener(focusNodeListener);
    _focusNode?.dispose();
    super.dispose();
  }

  void focusNodeListener() {
    setState(() => focused = focusNode.hasFocus);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final inherited =
        context.watch<ShadTabsState<Object?>>() as ShadTabsState<T>;

    void onMayChanged() {
      final hasChanged = inherited.controller.select(widget.value);
      if (hasChanged) {
        inherited.widget.onChanged?.call(widget.value);
      }
    }

    final tabsTheme = theme.tabsTheme;

    final defaultWidth = inherited.scrollable ? null : double.infinity;
    final effectiveWidth = widget.width ?? tabsTheme.tabWidth ?? defaultWidth;
    final effectiveBackgroundColor =
        widget.backgroundColor ??
        tabsTheme.tabBackgroundColor ??
        const Color(0x00000000);

    final effectiveSelectedBackgroundColor =
        widget.selectedBackgroundColor ??
        tabsTheme.tabSelectedBackgroundColor ??
        theme.colorScheme.background;

    final effectiveHoverBackgroundColor =
        widget.hoverBackgroundColor ??
        tabsTheme.tabHoverBackgroundColor ??
        effectiveBackgroundColor;

    final effectiveSelectedHoverBackgroundColor =
        widget.selectedHoverBackgroundColor ??
        tabsTheme.tabSelectedHoverBackgroundColor ??
        effectiveSelectedBackgroundColor;

    final effectivePadding =
        widget.padding ??
        tabsTheme.tabPadding ??
        const EdgeInsets.symmetric(horizontal: 12, vertical: 6);

    final effectiveForegroundColor =
        widget.foregroundColor ??
        tabsTheme.tabForegroundColor ??
        theme.colorScheme.foreground;

    final effectiveSelectedForegroundColor =
        widget.selectedForegroundColor ??
        tabsTheme.tabSelectedForegroundColor ??
        effectiveForegroundColor;

    final effectiveShadows = widget.shadows ?? tabsTheme.tabShadows;
    final effectiveSelectedShadows =
        widget.selectedShadows ??
        tabsTheme.tabSelectedShadows ??
        ShadShadows.sm;

    final effectiveMainAxisAlignment =
        widget.mainAxisAlignment ?? tabsTheme.tabMainAxisAlignment;
    final effectiveCrossAxisAlignment =
        widget.crossAxisAlignment ?? tabsTheme.tabCrossAxisAlignment;
    final effectiveHoverStrategies =
        widget.hoverStrategies ?? tabsTheme.tabHoverStrategies;

    final effectiveTextDecoration =
        widget.textDecoration ?? tabsTheme.tabTextDecoration;
    final effectiveHoverTextDecoration =
        widget.hoverTextDecoration ?? tabsTheme.tabHoverTextDecoration;
    final effectiveGradient = widget.gradient ?? tabsTheme.tabGradient;
    final effectiveSize = widget.size ?? tabsTheme.tabSize;
    final effectiveHoverForegroundColor =
        widget.hoverForegroundColor ?? tabsTheme.tabHoverForegroundColor;
    final effectiveCursor = widget.cursor ?? tabsTheme.tabCursor;
    final effectivePressedBackgroundColor =
        widget.pressedBackgroundColor ?? tabsTheme.tabPressedBackgroundColor;
    final effectivePressedForegroundColor =
        widget.pressedForegroundColor ?? tabsTheme.tabPressedForegroundColor;

    final effectiveTextStyle =
        widget.textStyle ?? tabsTheme.tabTextStyle ?? theme.textTheme.small;

    Widget tab = ListenableBuilder(
      listenable: inherited.controller,
      builder: (context, _) {
        final selected = inherited.controller.selected == widget.value;
        final isFirstTab = inherited.orderedValues.first == widget.value;
        final isLastTab = inherited.orderedValues.last == widget.value;

        final defaultDecoration = switch (theme.disableSecondaryBorder) {
          true => ShadDecoration(
            border: ShadBorder.all(
              radius: BorderRadius.circular(2),
              width: 0,
              padding: const EdgeInsets.all(2),
            ),
            focusedBorder: ShadBorder.all(
              width: 2,
              radius: BorderRadius.circular(2),
              color: theme.colorScheme.ring,
            ),
          ),
          false => ShadDecoration(
            border: ShadBorder.all(radius: BorderRadius.circular(2), width: 0),
            secondaryBorder: ShadBorder.all(
              width: 0,
              radius: BorderRadius.circular(2),
              padding: EdgeInsetsDirectional.fromSTEB(
                isFirstTab ? 4 : 2,
                4,
                isLastTab ? 4 : 2,
                4,
              ),
            ),
            secondaryFocusedBorder: ShadBorder.all(
              width: 2,
              radius: theme.radius,
              padding: EdgeInsetsDirectional.fromSTEB(
                isFirstTab ? 2 : 0,
                2,
                isLastTab ? 2 : 0,
                2,
              ),
              color: theme.colorScheme.ring,
            ),
          ),
        };

        final effectiveDecoration = defaultDecoration
            .merge(
              selected
                  ? tabsTheme.tabSelectedDecoration ?? tabsTheme.tabDecoration
                  : tabsTheme.tabDecoration,
            )
            .merge(widget.decoration);

        return ShadButton.secondary(
          canRequestFocus: selected,
          leading: widget.leading,
          trailing: widget.trailing,
          focusNode: focusNode,
          height: widget.preferredSize.height,
          width: effectiveWidth,
          backgroundColor: selected
              ? effectiveSelectedBackgroundColor
              : effectiveBackgroundColor,
          hoverBackgroundColor: selected
              ? effectiveSelectedHoverBackgroundColor
              : effectiveHoverBackgroundColor,
          padding: effectivePadding,
          decoration: effectiveDecoration,
          foregroundColor: selected
              ? effectiveSelectedForegroundColor
              : effectiveForegroundColor,
          shadows: selected ? effectiveSelectedShadows : effectiveShadows,
          onPressed: () {
            onMayChanged();
            widget.onPressed?.call();
          },
          enabled: widget.enabled,
          onLongPress: widget.onLongPress,
          size: effectiveSize,
          cursor: effectiveCursor,
          hoverForegroundColor: effectiveHoverForegroundColor,
          autofocus: widget.autofocus,
          pressedBackgroundColor: effectivePressedBackgroundColor,
          pressedForegroundColor: effectivePressedForegroundColor,
          gradient: effectiveGradient,
          textDecoration: effectiveTextDecoration,
          hoverTextDecoration: effectiveHoverTextDecoration,
          statesController: widget.statesController,
          mainAxisAlignment: effectiveMainAxisAlignment,
          crossAxisAlignment: effectiveCrossAxisAlignment,
          hoverStrategies: effectiveHoverStrategies,
          onHoverChange: widget.onHoverChange,
          onTapDown: widget.onTapDown,
          onTapUp: widget.onTapUp,
          onTapCancel: widget.onTapCancel,
          onLongPressStart: widget.onLongPressStart,
          onLongPressCancel: widget.onLongPressCancel,
          onLongPressUp: widget.onLongPressUp,
          onLongPressDown: widget.onLongPressDown,
          onLongPressEnd: widget.onLongPressEnd,
          onDoubleTap: widget.onDoubleTap,
          onDoubleTapDown: widget.onDoubleTapDown,
          onDoubleTapCancel: widget.onDoubleTapCancel,
          longPressDuration: widget.longPressDuration,
          onFocusChange: (focused) {
            if (focused) onMayChanged();
          },
          child: DefaultTextStyle.merge(
            style: effectiveTextStyle,
            child: widget.child,
          ),
        );
      },
    );

    if (!inherited.scrollable) {
      tab = Expanded(flex: widget.flex, child: tab);
    }

    return tab;
  }
}
