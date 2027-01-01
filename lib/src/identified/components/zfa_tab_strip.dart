import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:zuraffa_ui/src/identified/contract/skin_contract_kit.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';

/// One tab in a [ZfaTabStrip].
@immutable
class ZfaTabStripTab {
  /// Creates a tab.
  const ZfaTabStripTab({
    required this.id,
    required this.label,
    this.icon,
    this.pinned = false,
    this.closable = true,
    this.enabled = true,
  });

  /// Stable identity, compared against [ZfaTabStrip.selectedId].
  final Object id;

  /// The tab's visible label.
  final Widget label;

  /// An optional leading glyph.
  final Widget? icon;

  /// Whether the tab is pinned: pinned tabs show a pin glyph.
  final bool pinned;

  /// Whether the tab shows a close affordance.
  final bool closable;

  /// Whether the tab can be selected.
  final bool enabled;
}

/// A desktop browser-style tab strip: reorderable, closable and pinnable.
///
/// Dragging a tab reorders it ([ZfaTabStrip.onReordered]); tapping a tab
/// selects it; the close affordance reports [ZfaTabStrip.onClosed]; a
/// double-tap toggles the pin ([ZfaTabStrip.onPinnedChanged]). The strip
/// renders [tabs] in the order given; the host owns ordering (for example
/// sorting pinned tabs first) and is told about pin changes through
/// [ZfaTabStrip.onPinnedChanged].
class ZfaTabStrip extends StatelessWidget with ZfaContract {
  /// Creates a tab strip.
  const ZfaTabStrip({
    super.key,
    required this.tabs,
    this.selectedId,
    this.onSelected,
    this.onClosed,
    this.onReordered,
    this.onPinnedChanged,
    this.trailing,
    this.height = 36,
    this.contractEnabled = true,
  });

  /// The tabs, in display order.
  final List<ZfaTabStripTab> tabs;

  /// The selected tab id.
  final Object? selectedId;

  /// Called when a tab is tapped.
  final ValueChanged<Object>? onSelected;

  /// Called when a tab's close affordance is tapped.
  final ValueChanged<Object>? onClosed;

  /// Called with the old and new indices after a drag reorder.
  final void Function(int oldIndex, int newIndex)? onReordered;

  /// Called with the tab id and its new pin state on a double-tap.
  final void Function(Object id, bool pinned)? onPinnedChanged;

  /// An optional widget after the tabs (a new-tab button, overflow menu).
  final Widget? trailing;

  /// The strip height.
  final double height;

  @override
  String get contractId => 'zfa.tabStrip';

  @override
  final bool contractEnabled;

  /// One tab, draggable onto another tab to reorder it.
  ///
  /// `Draggable`/`DragTarget` are widgets-layer primitives, so the strip stays
  /// usable without a Material ancestor (the engine is widgets-only).
  Widget _reorderableTab(BuildContext context, int index) {
    final tab = tabs[index];
    final theme = ShadTheme.of(context);
    final content = _ZfaTab(
      tab: tab,
      selected: tab.id == selectedId,
      height: height,
      onSelected: onSelected,
      onClosed: onClosed,
      onPinnedChanged: onPinnedChanged,
    );
    return DragTarget<int>(
      key: ValueKey<Object>(tab.id),
      onAcceptWithDetails: (details) {
        final from = details.data;
        if (from == index) return;
        onReordered?.call(from, index);
      },
      builder: (context, candidateData, rejectedData) {
        final highlighted = candidateData.isNotEmpty;
        return Draggable<int>(
          data: index,
          axis: Axis.horizontal,
          feedback: DefaultTextStyle.merge(
            style: theme.textTheme.small,
            child: Opacity(opacity: 0.85, child: content),
          ),
          childWhenDragging: Opacity(opacity: 0.4, child: content),
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: highlighted
                  ? BorderDirectional(
                      start: BorderSide(color: theme.colorScheme.primary),
                    )
                  : null,
            ),
            child: content,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'Tab strip',
      child: SizedBox(
        height: height,
        child: Row(
          children: [
            Expanded(
              child: SizedBox(
                height: height,
                child: tabs.isEmpty
                    ? const SizedBox.shrink()
                    : ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.zero,
                        itemCount: tabs.length,
                        itemBuilder: _reorderableTab,
                      ),
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

class _ZfaTab extends StatefulWidget {
  const _ZfaTab({
    required this.tab,
    required this.selected,
    required this.height,
    this.onSelected,
    this.onClosed,
    this.onPinnedChanged,
  });

  final ZfaTabStripTab tab;
  final bool selected;
  final double height;
  final ValueChanged<Object>? onSelected;
  final ValueChanged<Object>? onClosed;
  final void Function(Object id, bool pinned)? onPinnedChanged;

  @override
  State<_ZfaTab> createState() => _ZfaTabState();
}

class _ZfaTabState extends State<_ZfaTab> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;
    final tab = widget.tab;
    final selected = widget.selected;
    final background = selected
        ? scheme.background
        : _hovered
        ? scheme.muted
        : const Color(0x00000000);
    final foreground = selected ? scheme.foreground : scheme.mutedForeground;

    final content = Container(
      height: widget.height - 8,
      margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
      padding: const EdgeInsetsDirectional.only(start: 10, end: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: selected ? scheme.border : const Color(0x00000000),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (tab.icon != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 6),
              child: IconTheme.merge(
                data: IconThemeData(size: 14, color: foreground),
                child: tab.icon!,
              ),
            ),
          Flexible(
            child: DefaultTextStyle.merge(
              style: theme.textTheme.small.copyWith(color: foreground),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              child: tab.label,
            ),
          ),
          if (tab.pinned)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 6),
              child: Icon(
                LucideIcons.pin,
                size: 12,
                color: foreground,
              ),
            ),
          if (tab.closable)
            _CloseAffordance(
              label: 'Close tab',
              onPressed: () => widget.onClosed?.call(tab.id),
            ),
        ],
      ),
    );

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: tab.enabled ? SystemMouseCursors.click : MouseCursor.defer,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: tab.enabled ? () => widget.onSelected?.call(tab.id) : null,
        onDoubleTap: widget.onPinnedChanged == null
            ? null
            : () => widget.onPinnedChanged!(tab.id, !tab.pinned),
        child: Semantics(
          button: true,
          selected: selected,
          enabled: tab.enabled,
          label: 'Tab',
          child: content,
        ),
      ),
    );
  }
}

class _CloseAffordance extends StatefulWidget {
  const _CloseAffordance({required this.onPressed, required this.label});

  final VoidCallback onPressed;
  final String label;

  @override
  State<_CloseAffordance> createState() => _CloseAffordanceState();
}

class _CloseAffordanceState extends State<_CloseAffordance> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: widget.label,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onPressed,
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: _hovered ? scheme.muted : const Color(0x00000000),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Icon(
                LucideIcons.x,
                size: 12,
                color: _hovered ? scheme.foreground : scheme.mutedForeground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The keyboard intents a tab strip understands.
///
/// Exposed so a host can install the same bindings outside the strip (a tab
/// strip focused through its own [Shortcuts] widget).
@immutable
class ZfaTabStripShortcuts extends StatelessWidget {
  /// Creates the standard tab-strip key bindings around [child].
  const ZfaTabStripShortcuts({
    super.key,
    required this.onClose,
    required this.onNext,
    required this.onPrevious,
    this.autofocus = false,
    required this.child,
  });

  /// Closes the active tab (`Cmd/Ctrl+W`).
  final VoidCallback onClose;

  /// Selects the next tab (`Ctrl+Tab`). On macOS `Cmd+Tab` belongs to the OS
  /// app switcher, so only the control activator is installed.
  final VoidCallback onNext;

  /// Selects the previous tab (`Ctrl+Shift+Tab`).
  final VoidCallback onPrevious;

  /// Whether the shortcuts take initial keyboard focus.
  ///
  /// Defaults to `false` so the host controls focus when several desktop
  /// widgets mount together.
  final bool autofocus;

  /// The wrapped content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.keyW, meta: true): onClose,
        const SingleActivator(LogicalKeyboardKey.keyW, control: true): onClose,
        const SingleActivator(LogicalKeyboardKey.tab, control: true): onNext,
        const SingleActivator(
          LogicalKeyboardKey.tab,
          control: true,
          shift: true,
        ): onPrevious,
      },
      child: Focus(autofocus: autofocus, child: child),
    );
  }
}
