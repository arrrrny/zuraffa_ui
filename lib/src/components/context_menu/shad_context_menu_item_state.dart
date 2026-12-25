part of '../context_menu.dart';

class _ShadContextMenuItemState extends State<ShadContextMenuItem> {
  final itemKey = UniqueKey();
  late final controller = ShadContextMenuItemController(itemKey: itemKey);
  // get the parent item controller, if any, meaning this item is a submenu
  late final parentItemController = context
      .maybeRead<ShadContextMenuItemController>();

  bool get hasTrailingIcon => widget.items.isNotEmpty;

  @override
  void initState() {
    super.initState();
    // register the subitem controller if this item is a submenu
    parentItemController?.registerSubItem(controller);
  }

  @override
  void dispose() {
    parentItemController?.unregisterSubItem(controller);
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    final contextMenu = context.read<ShadContextMenuState>();

    final effectivePadding =
        widget.padding ??
        theme.contextMenuTheme.itemPadding ??
        const EdgeInsets.symmetric(horizontal: 4);

    final defaultInsetPadding = switch (widget.variant) {
      ShadContextMenuItemVariant.primary => const EdgeInsets.symmetric(
        horizontal: 8,
      ),
      ShadContextMenuItemVariant.inset => const EdgeInsetsDirectional.only(
        start: 32,
        end: 8,
      ),
    };

    final effectiveInsetPadding =
        widget.insetPadding ??
        theme.contextMenuTheme.insetPadding ??
        defaultInsetPadding;

    final effectiveLeadingPadding =
        widget.leadingPadding ??
        theme.contextMenuTheme.leadingPadding ??
        const EdgeInsetsDirectional.only(end: 8);

    final effectiveTrailingPadding =
        widget.trailingPadding ??
        theme.contextMenuTheme.trailingPadding ??
        const EdgeInsetsDirectional.only(start: 8);

    final effectiveAnchor =
        widget.anchor ??
        theme.contextMenuTheme.anchor ??
        ShadAnchorAuto(
          offset: Offset(-8, parentItemController != null ? -5 : -3),
          targetAnchor: Alignment.topRight,
          followerAnchor: Alignment.bottomRight,
        );

    final effectiveHeight =
        widget.height ?? theme.contextMenuTheme.height ?? 32;

    final effectiveButtonVariant =
        widget.buttonVariant ??
        theme.contextMenuTheme.buttonVariant ??
        ShadButtonVariant.ghost;

    final effectiveDecoration = const ShadDecoration(
      secondaryBorder: ShadBorder.none,
      secondaryFocusedBorder: ShadBorder.none,
    ).merge(theme.contextMenuTheme.itemDecoration).merge(widget.decoration);

    final effectiveTextStyle =
        (widget.textStyle ??
                theme.contextMenuTheme.textStyle ??
                theme.textTheme.small.copyWith(fontWeight: FontWeight.normal))
            .fallback(color: theme.colorScheme.foreground);

    final effectiveTrailingTextStyle =
        widget.trailingTextStyle ??
        theme.contextMenuTheme.trailingTextStyle ??
        theme.textTheme.muted.copyWith(
          fontSize: 12,
          height: 1,
        );

    final effectiveBackgroundColor =
        widget.backgroundColor ?? theme.contextMenuTheme.backgroundColor;

    final effectiveSelectedBackgroundColor =
        widget.selectedBackgroundColor ??
        theme.contextMenuTheme.selectedBackgroundColor ??
        theme.colorScheme.accent;

    final effectiveCloseOnTap =
        widget.closeOnTap ??
        theme.contextMenuTheme.closeOnTap ??
        widget.items.isEmpty;

    /// if the item has submenu items, use the current item key,
    /// otherwise use the parent item controller's item key
    /// or the current item key if there is no parent item
    final effectiveGroupId = widget.items.isNotEmpty
        ? itemKey
        : parentItemController?.itemKey ?? itemKey;

    Widget child = ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        return ShadContextMenu(
          visible: controller.selected,
          anchor: effectiveAnchor,
          constraints: widget.constraints,
          padding: widget.subMenuPadding,
          groupId: effectiveGroupId,
          onHoverArea: controller.setHovered,
          items: widget.items,
          child: Padding(
            padding: effectivePadding,
            child: ShadButton.raw(
              height: effectiveHeight,
              enabled: widget.enabled,
              variant: effectiveButtonVariant,
              decoration: effectiveDecoration,
              width: double.infinity,
              padding: effectiveInsetPadding,
              backgroundColor: controller.selected
                  ? effectiveSelectedBackgroundColor
                  : effectiveBackgroundColor,
              hoverBackgroundColor: effectiveSelectedBackgroundColor,
              onFocusChange: controller.setFocused,
              onTapDown: widget.onTapDown != null
                  ? (details) {
                      widget.onTapDown!(details);
                      if (effectiveCloseOnTap) contextMenu.setVisible(false);
                    }
                  : null,
              onPressed: () {
                widget.onPressed?.call();
                if (effectiveCloseOnTap) contextMenu.setVisible(false);
              },
              child: child,
            ),
          ),
        );
      },
      child: Row(
        children: [
          if (widget.leading != null)
            Padding(
              padding: effectiveLeadingPadding,
              child: widget.leading,
            ),
          Expanded(
            child: DefaultTextStyle(
              style: effectiveTextStyle,
              child: widget.child,
            ),
          ),
          if (widget.trailing != null)
            Padding(
              padding: effectiveTrailingPadding,
              child: DefaultTextStyle(
                style: effectiveTrailingTextStyle,
                child: widget.trailing!,
              ),
            )
          else if (widget.shortcut != null)
            Padding(
              padding: effectiveTrailingPadding,
              child: DefaultTextStyle(
                style: effectiveTrailingTextStyle,
                child: Text(_shortcutLabel(widget.shortcut!)),
              ),
            ),
        ],
      ),
    );

    // if the item has at least one submenu item, wrap it in a provider to
    //provide the controller to the submenu items
    if (widget.items.isNotEmpty) {
      child = ShadProvider(
        data: controller,
        child: child,
      );
    }

    return child;
  }
}

/// A compact label for [activator], e.g. `⌘⇧K`.
///
/// Only [SingleActivator] has a readable form; any other activator returns an
/// empty label (the shortcut still fires, it just has no printed hint).
String _shortcutLabel(ShortcutActivator activator) {
  if (activator is! SingleActivator) return '';
  final modifiers = <String>[
    if (activator.control) '⌃',
    if (activator.alt) '⌥',
    if (activator.shift) '⇧',
    if (activator.meta) '⌘',
  ].join();
  return '$modifiers${activator.trigger.keyLabel}';
}
