part of '../context_menu.dart';

typedef ShadContextMenuController = ShadPopoverController;

class ShadContextMenu extends StatefulWidget {
  const ShadContextMenu({
    super.key,
    required this.child,
    required this.items,
    this.anchor,
    this.visible,
    this.constraints,
    this.onHoverArea,
    this.padding,
    this.groupId,
    this.effects,
    this.shadows,
    this.decoration,
    this.filter,
    this.controller,
    this.onTapOutside,
    this.onTapInside,
    this.onTapUpInside,
    this.onTapUpOutside,
    this.popoverReverseDuration,
  });

  /// {@macro ShadPopover.reverseDuration}
  final Duration? popoverReverseDuration;

  /// {@template ShadContextMenu.child}
  /// The child of the context menu.
  /// {@endtemplate}
  final Widget child;

  /// {@template ShadContextMenu.items}
  /// The items of the context menu.
  /// {@endtemplate}
  final List<Widget> items;

  /// {@template ShadContextMenu.anchor}
  /// The anchor of the context menu.
  /// {@endtemplate}
  final ShadAnchorBase? anchor;

  /// {@template ShadContextMenu.visible}
  /// Whether the context menu is visible, defaults to null.
  /// {@endtemplate}
  final bool? visible;

  /// {@template ShadContextMenu.constraints}
  /// The constraints of the context menu, defaults to
  /// `BoxConstraints(minWidth: 128)`.
  /// {@endtemplate}
  final BoxConstraints? constraints;

  /// {@template ShadContextMenu.onHoverArea}
  /// The callback called when the hover area changes.
  /// {@endtemplate}
  final ValueChanged<bool>? onHoverArea;

  /// {@template ShadContextMenu.padding}
  /// The padding of the context menu, defaults to
  /// `EdgeInsets.symmetric(vertical: 4)`.
  /// {@endtemplate}
  final EdgeInsetsGeometry? padding;

  /// {@macro ShadMouseArea.groupId}
  final Object? groupId;

  /// {@macro ShadPopover.effects}
  final List<Effect<Object?>>? effects;

  /// {@macro ShadPopover.shadows}
  final List<BoxShadow>? shadows;

  /// {@macro ShadPopover.decoration}
  final ShadDecoration? decoration;

  /// {@macro ShadPopover.filter}
  final ImageFilter? filter;

  /// {@template ShadContextMenu.controller}
  /// The controller of the context menu, starts from isOpen set to false.
  /// {@endtemplate}
  final ShadContextMenuController? controller;

  /// {@template ShadContextMenu.onTapOutside}
  /// A callback to be invoked when a tap down is detected outside of this
  /// [TapRegion] and any other region with the same [groupId], if any.
  ///
  /// The [PointerDownEvent] passed to the function is the event that caused the
  /// notification. If this region is part of a group (i.e. [groupId] is set),
  /// then it's possible that the event may be outside of this immediate region,
  /// although it will be within the region of one of the group members.
  ///
  /// See also:
  /// * [onTapUpOutside], which is called when a tap up is detected outside
  ///   of this region.
  /// {@endtemplate}
  final TapRegionCallback? onTapOutside;

  /// {@template ShadContextMenu.onTapInside}
  /// A callback to be invoked when a tap down is detected inside of this
  /// [TapRegion], or any other tap region with the same [groupId], if any.
  ///
  /// The [PointerDownEvent] passed to the function is the event that caused the
  /// notification. If this region is part of a group (i.e. [groupId] is set),
  /// then it's possible that the event may be outside of this immediate region,
  /// although it will be within the region of one of the group members.
  ///
  /// See also:
  /// * [onTapUpInside], which is called when a tap up is detected inside
  ///   of this region.
  /// {@endtemplate}
  final TapRegionCallback? onTapInside;

  /// {@template ShadContextMenu.onTapUpInside}
  /// A callback to be invoked when a tap up is detected inside of this
  /// [TapRegion], or any other tap region with the same [groupId], if any.
  ///
  /// The [PointerUpEvent] passed to the function is the event that caused the
  /// notification. If this region is part of a group (i.e. [groupId] is set),
  /// then it's possible that the event may be outside of this immediate region,
  /// although it will be within the region of one of the group members.
  ///
  /// See also:
  /// * [onTapInside], which is called when a tap down is detected inside
  ///   of this region.
  /// {@endtemplate}
  final TapRegionUpCallback? onTapUpInside;

  /// {@template ShadContextMenu.onTapUpOutside}
  /// A callback to be invoked when a tap up is detected outside of this
  /// [TapRegion] and any other region with the same [groupId], if any.
  ///
  /// The [PointerUpEvent] passed to the function is the event that caused the
  /// notification. If this region is part of a group (i.e. [groupId] is set),
  /// then it's possible that the event may be outside of this immediate region,
  /// although it will be within the region of one of the group members.
  ///
  /// See also:
  /// * [onTapOutside], which is called when a tap down is detected outside
  ///   of this region.
  /// {@endtemplate}
  final TapRegionUpCallback? onTapUpOutside;

  @override
  State<ShadContextMenu> createState() => ShadContextMenuState();
}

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
    for (var step = 0; step < count; step++) {
      index = (index + delta) % count;
      if (index < 0) index += count;
      final item = widget.items[index];
      if (item is! ShadContextMenuItem || item.enabled) break;
    }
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
