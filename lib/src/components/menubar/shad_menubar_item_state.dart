part of '../menubar.dart';

class _ShadMenubarItemState extends State<ShadMenubarItem> {
  ShadPopoverController? _popoverController;

  ShadPopoverController get popoverController =>
      widget.controller ?? _popoverController!;

  late ShadMenubarController menubarController;
  late int index;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _popoverController = ShadPopoverController();
    }
  }

  void onSelectedIndexChange() {
    final selected = menubarController.selectedIndex == index;
    popoverController.setOpen(selected);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    menubarController = context.watch<_ShadMenubarState>().controller;
    index = context.watch<ShadProviderIndex>().index;

    menubarController.removeListener(onSelectedIndexChange);
    menubarController.addListener(onSelectedIndexChange);
  }

  @override
  void dispose() {
    menubarController.removeListener(onSelectedIndexChange);
    _popoverController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inherited = context.watch<_ShadMenubarState>();
    final theme = ShadTheme.of(context);
    final effectiveAnchor =
        widget.anchor ??
        theme.menubarTheme.anchor ??
        const ShadAnchor(
          offset: Offset(-4, 8),
          childAlignment: AlignmentDirectional.topStart,
          overlayAlignment: AlignmentDirectional.bottomStart,
        );

    final effectiveHeight =
        widget.height ?? theme.menubarTheme.buttonHeight ?? 32;
    final effectiveVariant =
        widget.variant ??
        theme.menubarTheme.buttonVariant ??
        ShadButtonVariant.ghost;
    final effectiveSelectedBackgroundColor =
        widget.selectedBackgroundColor ??
        theme.menubarTheme.buttonSelectedBackgroundColor ??
        theme.colorScheme.accent;
    final effectiveButtonDecoration = const ShadDecoration(
      disableSecondaryBorder: true,
    ).merge(theme.menubarTheme.buttonDecoration).merge(widget.buttonDecoration);
    final effectiveSelectOnHover =
        inherited.widget.selectOnHover ??
        theme.menubarTheme.selectOnHover ??
        true;

    return ListenableBuilder(
      listenable: menubarController,
      builder: (context, child) {
        final selected = menubarController.selectedIndex == index;
        return ShadContextMenu(
          anchor: effectiveAnchor,
          controller: popoverController,
          items: widget.items,
          constraints: widget.constraints ?? theme.menubarTheme.constraints,
          onHoverArea: widget.onHoverArea,
          padding: widget.padding ?? theme.menubarTheme.contextMenuPadding,
          groupId: widget.groupId,
          effects: widget.effects ?? theme.menubarTheme.effects,
          shadows: widget.shadows ?? theme.menubarTheme.shadows,
          decoration: widget.decoration ?? theme.menubarTheme.decoration,
          filter: widget.filter ?? theme.menubarTheme.filter,
          onTapUpInside: (_) {
            menubarController.selectedIndex = index;
          },
          onTapOutside: (_) {
            menubarController.selectedIndex = null;
          },
          child: ShadButton.raw(
            variant: effectiveVariant,
            height: effectiveHeight,
            backgroundColor: selected
                ? effectiveSelectedBackgroundColor
                : widget.backgroundColor ??
                      theme.menubarTheme.buttonBackgroundColor,
            focusNode: widget.focusNode,
            onFocusChange: (focused) {
              widget.onFocusChange?.call(focused);
              // Set the selected index
              if (focused) {
                menubarController.selectedIndex = index;
              }
            },
            onHoverChange: (hovered) {
              widget.onHoverChange?.call(hovered);
              if (!hovered) return;
              if (!effectiveSelectOnHover) return;
              menubarController.selectedIndex = index;
            },
            onPressed: () {
              menubarController.selectedIndex = index;
              // If selected and popover is not open, open it
              if (selected && !popoverController.isOpen) {
                popoverController.show();
              }
            },
            onLongPress: widget.onLongPress,
            leading: widget.leading,
            trailing: widget.trailing,
            size: widget.size ?? theme.menubarTheme.buttonSize,
            cursor: widget.cursor ?? theme.menubarTheme.buttonCursor,
            width: widget.width ?? theme.menubarTheme.buttonWidth,
            padding: widget.buttonPadding ?? theme.menubarTheme.buttonPadding,
            hoverBackgroundColor:
                widget.hoverBackgroundColor ??
                theme.menubarTheme.buttonHoverBackgroundColor,
            foregroundColor:
                widget.foregroundColor ??
                theme.menubarTheme.buttonForegroundColor,
            hoverForegroundColor:
                widget.hoverForegroundColor ??
                theme.menubarTheme.buttonHoverForegroundColor,
            autofocus: widget.autofocus,
            pressedBackgroundColor:
                widget.pressedBackgroundColor ??
                theme.menubarTheme.buttonPressedBackgroundColor,
            pressedForegroundColor:
                widget.pressedForegroundColor ??
                theme.menubarTheme.buttonPressedForegroundColor,
            shadows: widget.buttonShadows ?? theme.menubarTheme.buttonShadows,
            gradient: widget.gradient ?? theme.menubarTheme.buttonGradient,
            textDecoration:
                widget.textDecoration ??
                theme.menubarTheme.buttonTextDecoration,
            hoverTextDecoration:
                widget.hoverTextDecoration ??
                theme.menubarTheme.buttonHoverTextDecoration,
            decoration: effectiveButtonDecoration,
            enabled: widget.enabled,
            statesController: widget.statesController,
            gap: widget.gap ?? theme.menubarTheme.buttonGap,
            mainAxisAlignment:
                widget.mainAxisAlignment ??
                theme.menubarTheme.buttonMainAxisAlignment,
            crossAxisAlignment:
                widget.crossAxisAlignment ??
                theme.menubarTheme.buttonCrossAxisAlignment,
            hoverStrategies:
                widget.hoverStrategies ??
                theme.menubarTheme.buttonHoverStrategies,
            onTapDown: widget.onTapDown,
            onTapUp: widget.onTapUp,
            onTapCancel: widget.onTapCancel,
            onSecondaryTapDown: widget.onSecondaryTapDown,
            onSecondaryTapUp: widget.onSecondaryTapUp,
            onSecondaryTapCancel: widget.onSecondaryTapCancel,
            onLongPressStart: widget.onLongPressStart,
            onLongPressCancel: widget.onLongPressCancel,
            onLongPressUp: widget.onLongPressUp,
            onLongPressDown: widget.onLongPressDown,
            onLongPressEnd: widget.onLongPressEnd,
            onDoubleTap: widget.onDoubleTap,
            onDoubleTapDown: widget.onDoubleTapDown,
            onDoubleTapCancel: widget.onDoubleTapCancel,
            longPressDuration: widget.longPressDuration,
            textDirection:
                widget.textDirection ?? theme.menubarTheme.buttonTextDirection,
            expands: widget.expands ?? theme.menubarTheme.buttonExpands,
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}
