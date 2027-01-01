part of '../context_menu.dart';

class ShadContextMenuState extends State<ShadContextMenu> {
  ShadContextMenuController? _controller;

  /// The focus node of the menu content.
  ///
  /// The popover focuses its own node when it opens, but that node is an
  /// ANCESTOR of the items: key events travel from the focused node upward, so
  /// the menu's arrow-key and accelerator bindings would never see them. The
  /// menu therefore grabs focus itself once its content is mounted.
  final _menuFocusNode = FocusNode(debugLabel: 'ShadContextMenu');

  /// The index the keyboard highlight is on, `-1` before the first movement.
  int _highlighted = -1;

  /// One focus node per menu item, so the arrow keys move the highlight
  /// deterministically instead of relying on geometric traversal.
  final List<FocusNode> _itemFocusNodes = [];

  void _syncItemFocusNodes() {
    while (_itemFocusNodes.length < widget.items.length) {
      _itemFocusNodes.add(FocusNode(debugLabel: 'ShadContextMenuItem'));
    }
    while (_itemFocusNodes.length > widget.items.length) {
      _itemFocusNodes.removeLast().dispose();
    }
  }

  void _moveHighlight(int delta) {
    final count = widget.items.length;
    if (count == 0) return;
    var index = _highlighted;
    var found = false;
    for (var step = 0; step < count; step++) {
      index = (index + delta) % count;
      if (index < 0) index += count;
      final item = widget.items[index];
      if (item is! ShadContextMenuItem || item.enabled) {
        found = true;
        break;
      }
    }
    if (!found) return; // every item disabled: never focus a disabled item
    setState(() => _highlighted = index);
    _itemFocusNodes[index].requestFocus();
  }

  void _activateHighlighted() {
    final index = _highlighted;
    if (index < 0 || index >= widget.items.length) return;
    final item = widget.items[index];
    if (item is! ShadContextMenuItem || !item.enabled) return;
    item.onPressed?.call();
    if (item.closeOnTap ?? item.items.isEmpty) controller.setOpen(false);
  }

  KeyEventResult _onMenuKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowDown:
        _moveHighlight(1);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowUp:
        _moveHighlight(-1);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.enter:
      case LogicalKeyboardKey.numpadEnter:
      case LogicalKeyboardKey.space:
        _activateHighlighted();
        return KeyEventResult.handled;
      case LogicalKeyboardKey.escape:
        controller.setOpen(false);
        return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  ShadContextMenuController get controller =>
      widget.controller ??
      (_controller ??= ShadContextMenuController(
        isOpen: widget.visible ?? false,
      ));

  @override
  void initState() {
    super.initState();
    _syncItemFocusNodes();
  }

  @override
  void didUpdateWidget(covariant ShadContextMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncItemFocusNodes();
    // internal -> external: the internal controller is no longer used, so
    // dispose it and drop the reference; a later external -> internal switch
    // builds a fresh internal controller instead of resurrecting a stale
    // (possibly open) one.
    if (oldWidget.controller == null && widget.controller != null) {
      _controller?.dispose();
      _controller = null;
    }
    // shrink: _highlighted can point past the new length; clamp it to the last
    // valid index so a stale index can't silently swallow Enter/arrow keys.
    if (_highlighted >= widget.items.length) {
      _highlighted = widget.items.length - 1;
    }
    if (widget.visible != null) {
      controller.setOpen(widget.visible!);
    }
  }

  @override
  void dispose() {
    for (final node in _itemFocusNodes) {
      node.dispose();
    }
    _itemFocusNodes.clear();
    _menuFocusNode.dispose();
    _controller?.dispose();
    super.dispose();
  }

  void setVisible(bool visible) {
    controller.setOpen(visible);
  }

  /// Arrow-key traversal, Enter activation and per-item accelerators.
  ///
  /// The items are focusable buttons, so `NextFocusIntent`/`PreviousFocusIntent`
  /// move the highlight in menu order and the focused button handles Enter.
  /// Each item's [ShadContextMenuItem.shortcut] is bound here, at the menu
  /// level, because a shortcut must fire wherever the focus is inside the menu.
  Widget _keyboardNavigable() {
    // The content is only mounted while the menu is visible, so this runs on
    // every open. A request issued from `initState` is one-shot: the focus
    // manager honors `_requestFocusWhenReparented` only at the next attach,
    // so after a close/reopen nothing would focus the menu again. Requesting
    // per build (guarded so it never steals focus from a focused item) keeps
    // keyboard navigation and accelerators alive on every open.
    if (!_menuFocusNode.hasFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _menuFocusNode.context != null) {
          _menuFocusNode.requestFocus();
        }
      });
    }
    final accelerators = <ShortcutActivator, VoidCallback>{};
    for (final item in widget.items) {
      if (item is! ShadContextMenuItem) continue;
      final shortcut = item.shortcut;
      if (shortcut == null || !item.enabled) continue;
      accelerators[shortcut] = () {
        item.onPressed?.call();
        if (item.closeOnTap ?? item.items.isEmpty) controller.setOpen(false);
      };
    }
    return CallbackShortcuts(
      bindings: accelerators,
      child: Focus(
        focusNode: _menuFocusNode,
        onKeyEvent: _onMenuKey,
        child: FocusTraversalGroup(
          policy: OrderedTraversalPolicy(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < widget.items.length; i++)
                Focus(
                  focusNode: _itemFocusNodes[i],
                  skipTraversal: true,
                  child: widget.items[i],
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // if the context menu has no items, just return the child
    if (widget.items.isEmpty) return widget.child;

    final theme = ShadTheme.of(context);

    final effectiveConstraints =
        widget.constraints ??
        theme.contextMenuTheme.constraints ??
        const BoxConstraints(minWidth: 128);

    final effectivePadding =
        widget.padding ??
        theme.contextMenuTheme.padding ??
        const EdgeInsets.symmetric(vertical: 4);

    final effectiveDecoration =
        (theme.contextMenuTheme.decoration ?? const ShadDecoration()).merge(
          widget.decoration,
        );

    final effectiveFilter = widget.filter ?? theme.contextMenuTheme.filter;

    final effectiveEffects = widget.effects ?? theme.contextMenuTheme.effects;

    final effectiveShadows = widget.shadows ?? theme.contextMenuTheme.shadows;

    // the root context menu, if this one is a submenu; its state is the tap
    // region group shared with its submenus, so a tap inside a submenu does
    // not close it
    final contextMenu = context.maybeRead<ShadContextMenuState>();
    final tapGroupId = contextMenu ?? this;

    Widget child = ShadPopover(
      controller: controller,
      padding: effectivePadding,
      areaGroupId: widget.groupId,
      groupId: tapGroupId,
      anchor: widget.anchor,
      decoration: effectiveDecoration,
      effects: effectiveEffects,
      shadows: effectiveShadows,
      filter: effectiveFilter,
      reverseDuration: widget.popoverReverseDuration,
      useSameGroupIdForChild: false,
      popover: (context) {
        return ShadMouseArea(
          groupId: widget.groupId,
          key: ValueKey(widget.groupId),
          child: ConstrainedBox(
            constraints: effectiveConstraints,
            child: IntrinsicWidth(
              child: TapRegion(
                onTapInside: widget.onTapInside,
                onTapOutside: widget.onTapOutside,
                onTapUpInside: widget.onTapUpInside,
                onTapUpOutside: widget.onTapUpOutside,
                groupId: tapGroupId,
                child: _keyboardNavigable(),
              ),
            ),
          ),
        );
      },
      child: ShadMouseArea(
        groupId: widget.groupId,
        onEnter: (_) => widget.onHoverArea?.call(true),
        onExit: (_) => widget.onHoverArea?.call(false),
        child: TapRegion(groupId: tapGroupId, child: widget.child),
      ),
    );

    // just put one context menu inherited widget.
    if (contextMenu == null) {
      child = ShadProvider(data: this, child: child);
    }

    return child;
  }
}

/// The variant of the context menu item.
enum ShadContextMenuItemVariant {
  primary,
  inset,
}

class ShadContextMenuItem extends StatefulWidget {
  const ShadContextMenuItem({
    super.key,
    required this.child,
    this.items = const [],
    this.enabled = true,
    this.leading,
    this.trailing,
    this.leadingPadding,
    this.trailingPadding,
    this.padding,
    this.onPressed,
    this.onTapDown,
    this.anchor,
    this.showDelay,
    this.height,
    this.buttonVariant,
    this.decoration,
    this.textStyle,
    this.trailingTextStyle,
    this.constraints,
    this.subMenuPadding,
    this.backgroundColor,
    this.selectedBackgroundColor,
    this.closeOnTap,
    this.shortcut,
  }) : variant = ShadContextMenuItemVariant.primary,
       insetPadding = null;

  const ShadContextMenuItem.raw({
    super.key,
    required this.variant,
    required this.child,
    this.items = const [],
    this.enabled = true,
    this.leading,
    this.trailing,
    this.leadingPadding,
    this.trailingPadding,
    this.padding,
    this.insetPadding,
    this.onPressed,
    this.onTapDown,
    this.anchor,
    this.showDelay,
    this.height,
    this.buttonVariant,
    this.decoration,
    this.textStyle,
    this.trailingTextStyle,
    this.constraints,
    this.subMenuPadding,
    this.backgroundColor,
    this.selectedBackgroundColor,
    this.closeOnTap,
    this.shortcut,
  });

  const ShadContextMenuItem.inset({
    super.key,
    required this.child,
    this.items = const [],
    this.enabled = true,
    this.leading,
    this.trailing,
    this.leadingPadding,
    this.trailingPadding,
    this.padding,
    this.insetPadding,
    this.onPressed,
    this.onTapDown,
    this.anchor,
    this.showDelay,
    this.height,
    this.buttonVariant,
    this.decoration,
    this.textStyle,
    this.trailingTextStyle,
    this.constraints,
    this.subMenuPadding,
    this.backgroundColor,
    this.selectedBackgroundColor,
    this.closeOnTap,
    this.shortcut,
  }) : variant = ShadContextMenuItemVariant.inset;

  /// {@template ShadContextMenuItem.variant}
  /// The variant of the context menu item, defaults to
  /// [ShadContextMenuItemVariant.primary].
  /// {@endtemplate}
  final ShadContextMenuItemVariant variant;

  /// {@template ShadContextMenuItem.child}
  /// The child of the context menu item.
  /// {@endtemplate}
  final Widget child;

  /// {@template ShadContextMenuItem.enabled}
  /// Whether the context menu item is enabled, defaults to true.
  /// {@endtemplate}
  final bool enabled;

  /// {@template ShadContextMenuItem.leading}
  /// The leading widget of the context menu item.
  /// {@endtemplate}
  final Widget? leading;

  /// {@template ShadContextMenuItem.trailing}
  /// The trailing widget of the context menu item.
  /// {@endtemplate}
  final Widget? trailing;

  /// {@template ShadContextMenuItem.leadingPadding}
  /// The padding of the leading widget, defaults to
  /// `EdgeInsets.only(right: 8)`.
  /// {@endtemplate}
  final EdgeInsetsGeometry? leadingPadding;

  /// {@template ShadContextMenuItem.trailingPadding}
  /// The padding of the trailing widget, defaults to
  /// `EdgeInsets.only(left: 8)`.
  /// {@endtemplate}
  final EdgeInsetsGeometry? trailingPadding;

  /// {@template ShadContextMenuItem.padding}
  /// The padding of the context menu item, defaults to
  /// `EdgeInsets.symmetric(horizontal: 4)`.
  /// {@endtemplate}
  final EdgeInsetsGeometry? padding;

  /// {@template ShadContextMenuItem.insetPadding}
  /// The padding of the context menu item when it is inset, defaults to
  /// `EdgeInsets.only(left: 32, right: 8)` when the variant is inset, otherwise
  /// `EdgeInsets.symmetric(horizontal: 8)`
  /// {@endtemplate}
  final EdgeInsetsGeometry? insetPadding;

  /// {@template ShadContextMenuItem.onPressed}
  /// The callback called when the context menu item is pressed.
  /// {@endtemplate}
  final VoidCallback? onPressed;

  /// {@template ShadContextMenuItem.onTapDown}
  /// The callback called when a pointer down event is detected on the context
  /// menu item. Useful when the action must fire immediately before the
  /// overlay is dismissed (e.g. text selection context menus).
  /// {@endtemplate}
  final ValueChanged<TapDownDetails>? onTapDown;

  /// {@template ShadContextMenuItem.anchor}
  /// The anchor of the context menu item, defaults to
  /// ```dart
  /// ShadAnchorAuto(
  ///   offset: Offset(-8, parentItemController != null ? -5 : -3),
  ///   targetAnchor: Alignment.topRight,
  ///   followerAnchor: Alignment.bottomRight,
  /// )
  /// ```
  /// {@endtemplate}
  final ShadAnchorBase? anchor;

  /// {@template ShadContextMenuItem.showDelay}
  /// The delay before the context menu is shown, defaults to 100ms.
  ///
  /// This is useful when the mouse is moved outside the item and towards the
  /// submenu, to avoid losing the focus on the item.
  /// {@endtemplate}
  final Duration? showDelay;

  /// {@template ShadContextMenuItem.height}
  /// The height of the context menu item, defaults to 32.
  /// {@endtemplate}
  final double? height;

  /// {@template ShadContextMenuItem.buttonVariant}
  /// The variant of the button of the context menu item, defaults to
  /// [ShadButtonVariant.ghost].
  /// {@endtemplate}
  final ShadButtonVariant? buttonVariant;

  /// {@template ShadContextMenuItem.decoration}
  /// The decoration of the context menu item, defaults to
  /// `ShadDecoration(secondaryBorder: ShadBorder.none)`.
  /// {@endtemplate}
  final ShadDecoration? decoration;

  /// {@template ShadContextMenuItem.textStyle}
  /// The text style of the context menu item, defaults to
  /// `small.copyWith(fontWeight: FontWeight.normal)`.
  /// {@endtemplate}
  final TextStyle? textStyle;

  /// {@template ShadContextMenuItem.trailingTextStyle}
  /// The text style of the trailing widget, defaults to
  /// `muted.copyWith(fontSize: 12, height: 1)`.
  /// {@endtemplate}
  final TextStyle? trailingTextStyle;

  /// {@macro ShadContextMenu.constraints}
  final BoxConstraints? constraints;

  /// {@macro ShadContextMenu.padding}
  final EdgeInsetsGeometry? subMenuPadding;

  /// {@template ShadContextMenuItem.backgroundColor}
  /// The background color of the context menu item, defaults to
  /// `null`.
  /// {@endtemplate}
  final Color? backgroundColor;

  /// {@template ShadContextMenuItem.selectedBackgroundColor}
  /// The background color of the context menu item when it is selected,
  /// defaults to `theme.colorScheme.accent`.
  /// {@endtemplate}
  final Color? selectedBackgroundColor;

  /// {@template ShadContextMenuItem.closeOnTap}
  /// Whether the context menu should be closed when the item is tapped,
  /// defaults to `true` when [items] is empty, otherwise `false`.
  /// {@endtemplate}
  final bool? closeOnTap;

  /// {@template ShadContextMenuItem.items}
  /// The submenu items of the context menu item.
  /// {@endtemplate}
  final List<Widget> items;

  /// {@template ShadContextMenuItem.shortcut}
  /// The keyboard accelerator that activates this item while the menu is
  /// open, e.g. `SingleActivator(LogicalKeyboardKey.keyC, meta: true)`.
  ///
  /// Its label (`⌘C`) is rendered at the trailing edge when no [trailing]
  /// widget is given, and pressing it runs [onPressed] exactly like a tap.
  /// {@endtemplate}
  final ShortcutActivator? shortcut;

  @override
  State<ShadContextMenuItem> createState() => _ShadContextMenuItemState();
}
