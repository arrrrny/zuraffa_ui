part of '../context_menu.dart';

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
