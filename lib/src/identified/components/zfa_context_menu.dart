import 'package:flutter/widgets.dart';

import 'package:zuraffa_ui/src/components/context_menu.dart';
import 'package:zuraffa_ui/src/identified/contract/skin_contract_kit.dart';

/// The certified context menu surface: right-click/long-press [child] to
/// open [items].
///
/// Keyboard-accessible: arrow keys move the highlight through the items,
/// Enter activates the focused item, Escape closes the menu, and every
/// [ZfaContextMenuEntry] may declare a [ShortcutActivator] accelerator.
class ZfaContextMenuSurface extends StatelessWidget with ZfaContract {
  /// Creates a context menu.
  const ZfaContextMenuSurface({
    super.key,
    required this.child,
    required this.items,
    this.visible,
    this.contractEnabled = true,
  });

  /// The widget that opens the menu on right-click / long-press.
  final Widget child;

  /// The menu entries (usually [ZfaContextMenuEntry]s).
  final List<Widget> items;

  /// Forces the menu open or closed; null follows user interaction.
  final bool? visible;

  @override
  String get contractId => 'zfa.contextMenu';

  @override
  final bool contractEnabled;

  @override
  Widget build(BuildContext context) {
    // Delegate to the region so a secondary click (right-click) or long
    // press on [child] opens the menu; the bare ShadContextMenu is
    // controlled-only and never opens on gesture.
    return ShadContextMenuRegion(
      visible: visible,
      // Unwrap the certified entries: the menu's keyboard navigation and
      // accelerator bindings read the concrete menu items, so a wrapper
      // between them would hide the shortcut and the press handler.
      items: [
        for (final item in items)
          if (item is ZfaContextMenuEntry) item._menuItem() else item,
      ],
      child: child,
    );
  }
}

/// One certified context-menu entry.
///
/// [shortcut] is both printed at the trailing edge (when no [trailing] widget
/// is given) and bound while the menu is open, so `⌘C` runs [onPressed] no
/// matter which item holds the focus.
class ZfaContextMenuEntry extends StatelessWidget with ZfaContract {
  /// Creates a context-menu entry.
  const ZfaContextMenuEntry({
    super.key,
    required this.child,
    this.leading,
    this.trailing,
    this.shortcut,
    this.onPressed,
    this.enabled = true,
    this.items = const <Widget>[],
    this.contractEnabled = true,
  });

  /// The entry's label.
  final Widget child;

  /// A leading glyph.
  final Widget? leading;

  /// A trailing widget; when null the [shortcut] label is shown instead.
  final Widget? trailing;

  /// The keyboard accelerator that activates this entry.
  final ShortcutActivator? shortcut;

  /// Called when the entry is activated (tap or accelerator).
  final VoidCallback? onPressed;

  /// Whether the entry can be activated.
  final bool enabled;

  /// Submenu entries.
  final List<Widget> items;

  @override
  String get contractId => 'zfa.contextMenuItem';

  @override
  final bool contractEnabled;

  Widget _menuItem() => ShadContextMenuItem(
    enabled: enabled,
    leading: leading,
    trailing: trailing,
    shortcut: shortcut,
    onPressed: onPressed,
    items: items,
    child: child,
  );

  @override
  Widget build(BuildContext context) => _menuItem();
}
