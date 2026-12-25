part of 'package:zuraffa_ui/src/components/item.dart';

class _ShadItemState extends State<ShadItem> {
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
    statesController
      ..update(ShadState.disabled, !widget.enabled)
      ..update(ShadState.focused, focusNode.hasPrimaryFocus);
    focusNode.addListener(onFocusChange);
  }

  @override
  void didUpdateWidget(covariant ShadItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled) {
      statesController.update(ShadState.disabled, !widget.enabled);
    }
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _focusNode)?.removeListener(onFocusChange);
      if (widget.focusNode == null) {
        _focusNode?.dispose();
        _focusNode = FocusNode();
      }
      focusNode.addListener(onFocusChange);
      statesController.update(ShadState.focused, focusNode.hasPrimaryFocus);
    }
    // The gesture detector is removed when the item stops being
    // interactive, so it can't report the pointer leaving anymore.
    if (oldWidget.onPressed != null && widget.onPressed == null) {
      statesController
        ..update(ShadState.hovered, false)
        ..update(ShadState.pressed, false);
    }
  }

  @override
  void dispose() {
    _statesController?.dispose();
    focusNode.removeListener(onFocusChange);
    _focusNode?.dispose();
    super.dispose();
  }

  // Only the item's own focus counts, otherwise focusing one of the actions
  // would paint the focus ring around the whole item.
  void onFocusChange() {
    final focused = focusNode.hasPrimaryFocus;
    if (statesController.value.contains(ShadState.focused) == focused) return;
    statesController.update(ShadState.focused, focused);
    widget.onFocusChange?.call(focused);
  }

  ShadItemTheme variantTheme(ShadThemeData theme) {
    return switch (widget.variant) {
      ShadItemVariant.primary => theme.primaryItemTheme,
      ShadItemVariant.outline => theme.outlineItemTheme,
      ShadItemVariant.muted => theme.mutedItemTheme,
    };
  }

  @override
  Widget build(BuildContext context) {
    assert(debugCheckHasShadTheme(context));
    final theme = ShadTheme.of(context);

    // Widget parameters are applied to the provided theme, so that the
    // building blocks (title, description, ...) can read them too.
    final itemTheme = variantTheme(theme).copyWith(
      titleStyle: widget.titleStyle,
      descriptionStyle: widget.descriptionStyle,
      descriptionMaxLines: widget.descriptionMaxLines,
      contentSpacing: widget.contentSpacing,
    );

    final effectiveSize = widget.size ?? itemTheme.size ?? ShadItemSize.regular;
    final effectivePadding =
        widget.padding ??
        itemTheme.padding ??
        switch (effectiveSize) {
          ShadItemSize.regular => const EdgeInsets.all(16),
          ShadItemSize.sm => const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        };
    final effectiveGap =
        widget.gap ??
        itemTheme.gap ??
        switch (effectiveSize) {
          ShadItemSize.regular => 16.0,
          ShadItemSize.sm => 10.0,
        };

    final effectiveDecoration = (itemTheme.decoration ?? const ShadDecoration())
        .merge(widget.decoration);
    final effectiveBackgroundColor =
        widget.backgroundColor ?? itemTheme.backgroundColor;
    final effectiveHoverBackgroundColor =
        widget.hoverBackgroundColor ??
        itemTheme.hoverBackgroundColor ??
        effectiveBackgroundColor;

    final hasDescription = widget.description != null;

    var media = widget.media;
    if (media != null && hasDescription) {
      // Like the web version, the media is aligned to the top of the content
      // and nudged down to line up with the title when there is a
      // description.
      media = Transform.translate(offset: const Offset(0, 2), child: media);
    }

    final hasContent =
        widget.title != null || hasDescription || widget.child != null;

    Widget? content;
    if (hasContent) {
      content = ShadItemContent(
        children: [
          if (widget.title != null) ShadItemTitle(child: widget.title!),
          if (hasDescription) ShadItemDescription(child: widget.description!),
          ?widget.child,
        ],
      );
    }

    final effectiveTextDirection =
        widget.textDirection ?? itemTheme.textDirection;

    Widget item = Padding(
      padding: effectivePadding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: effectiveGap,
        children: [
          ?widget.header,
          if (media != null || content != null || widget.actions != null)
            _ShadItemRow(
              gap: effectiveGap,
              textDirection:
                  effectiveTextDirection ?? Directionality.of(context),
              alignMediaToTop: hasDescription,
              media: media,
              content: content,
              actions: widget.actions,
            ),
          ?widget.footer,
        ],
      ),
    );

    item = ShadProvider<ShadItemTheme>(
      data: itemTheme,
      notifyUpdate: (oldWidget) => oldWidget.data != itemTheme,
      child: item,
    );

    if (effectiveTextDirection != null) {
      item = Directionality(textDirection: effectiveTextDirection, child: item);
    }

    if (widget.onPressed == null) {
      return ShadDecorator(
        decoration: effectiveDecoration.copyWith(
          color: effectiveBackgroundColor,
        ),
        child: item,
      );
    }

    return ValueListenableBuilder(
      valueListenable: statesController,
      builder: (context, states, child) {
        final hovered = states.contains(ShadState.hovered);
        final focused = states.contains(ShadState.focused);
        final enabled = !states.contains(ShadState.disabled);

        return Semantics(
          container: true,
          button: !widget.link,
          link: widget.link,
          focusable: enabled,
          enabled: enabled,
          child: ShadDisabled(
            disabled: !enabled,
            child: ShadFocusable(
              canRequestFocus: enabled,
              descendantsAreFocusable: enabled,
              autofocus: widget.autofocus,
              focusNode: focusNode,
              onKeyEvent: onKeyEvent,
              builder: (context, _, child) => ShadDecorator(
                decoration: effectiveDecoration.copyWith(
                  color: hovered
                      ? effectiveHoverBackgroundColor
                      : effectiveBackgroundColor,
                ),
                focused: focused,
                child: child,
              ),
              child: child,
            ),
          ),
        );
      },
      child: ShadGestureDetector(
        behavior: HitTestBehavior.opaque,
        cursor: widget.cursor ?? itemTheme.cursor ?? SystemMouseCursors.click,
        onHoverChange: (value) {
          statesController.update(ShadState.hovered, value);
          widget.onHoverChange?.call(value);
        },
        onTap: onPressed,
        onTapDown: (_) => statesController.update(ShadState.pressed, true),
        onTapUp: (_) => statesController.update(ShadState.pressed, false),
        onTapCancel: () => statesController.update(ShadState.pressed, false),
        child: item,
      ),
    );
  }

  void onPressed() {
    if (!widget.enabled) return;
    widget.onPressed?.call();
  }

  // Keys that a focused action doesn't handle bubble up to the item: they
  // must neither activate it nor be swallowed, so ancestors still get them.
  KeyEventResult onKeyEvent(FocusNode node, KeyEvent event) {
    if (!node.hasPrimaryFocus) return KeyEventResult.ignored;
    final activators = [
      const SingleActivator(LogicalKeyboardKey.enter),
      if (!widget.link) const SingleActivator(LogicalKeyboardKey.space),
    ];
    final keyboard = HardwareKeyboard.instance;
    if (!activators.any((activator) => activator.accepts(event, keyboard))) {
      return KeyEventResult.ignored;
    }
    onPressed();
    return KeyEventResult.handled;
  }
}
