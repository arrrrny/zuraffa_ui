import 'package:collection/collection.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:zuraffa_ui/src/identified/contract/skin_contract_kit.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';

/// One node of a [ZfaTreeView].
@immutable
class ZfaTreeNode {
  /// Creates a tree node.
  const ZfaTreeNode({
    required this.id,
    required this.label,
    this.icon,
    this.children = const <ZfaTreeNode>[],
    this.enabled = true,
  });

  /// Stable identity, compared against [ZfaTreeView.selectedId].
  final Object id;

  /// The visible label.
  final Widget label;

  /// An optional leading glyph.
  final Widget? icon;

  /// Nested children; a node with children is expandable.
  final List<ZfaTreeNode> children;

  /// Whether the node can be selected.
  final bool enabled;
}

/// A keyboard-navigable tree: the collapsible sidebar primitive.
///
/// Rows are flattened depth-first with their expanded descendants only.
/// Keyboard (when the tree has focus): Up/Down move the selection, Right
/// expands a node (or descends to its first child), Left collapses it (or
/// jumps to its parent), Enter/Space selects. Tapping a row selects it, and
/// tapping its chevron toggles expansion.
class ZfaTreeView extends StatefulWidget with ZfaContract {
  /// Creates a tree view.
  const ZfaTreeView({
    super.key,
    required this.nodes,
    this.selectedId,
    this.onSelected,
    this.expandedIds = const <Object>{},
    this.onExpandedChanged,
    this.indent = 16,
    this.height,
    this.header,
    this.footer,
    this.autofocus = false,
    this.contractEnabled = true,
  });

  /// The root nodes.
  final List<ZfaTreeNode> nodes;

  /// The selected node id.
  final Object? selectedId;

  /// Called when a node is selected.
  final ValueChanged<Object>? onSelected;

  /// The initially expanded node ids.
  final Set<Object> expandedIds;

  /// Called with the full expanded set whenever it changes.
  final ValueChanged<Set<Object>>? onExpandedChanged;

  /// Horizontal indentation per depth level.
  final double indent;

  /// A fixed height; when null the tree fills its parent.
  final double? height;

  /// An optional widget above the rows (a sidebar section title).
  final Widget? header;

  /// An optional widget below the rows.
  final Widget? footer;

  /// Whether the tree takes initial keyboard focus.
  ///
  /// Defaults to `false` so several desktop widgets can mount inside one
  /// workspace shell without contending for initial focus; the host opts
  /// in explicitly.
  final bool autofocus;

  @override
  String get contractId => 'zfa.treeView';

  @override
  final bool contractEnabled;

  @override
  State<ZfaTreeView> createState() => _ZfaTreeViewState();
}

class _ZfaTreeNodeRow {
  const _ZfaTreeNodeRow({
    required this.node,
    required this.depth,
    required this.parentId,
    required this.expanded,
  });

  final ZfaTreeNode node;
  final int depth;
  final Object? parentId;
  final bool expanded;

  bool get hasChildren => node.children.isNotEmpty;
}

class _ZfaTreeViewState extends State<ZfaTreeView> {
  late Set<Object> _expanded = <Object>{...widget.expandedIds};
  late Object? _selected = widget.selectedId;
  final _focus = FocusNode(debugLabel: 'ZfaTreeView');

  @override
  void didUpdateWidget(covariant ZfaTreeView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!const SetEquality<Object>().equals(
      oldWidget.expandedIds,
      widget.expandedIds,
    )) {
      _expanded = <Object>{...widget.expandedIds};
    }
    if (oldWidget.selectedId != widget.selectedId) {
      _selected = widget.selectedId;
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  List<_ZfaTreeNodeRow> _flatten() {
    final rows = <_ZfaTreeNodeRow>[];
    void walk(List<ZfaTreeNode> nodes, int depth, Object? parentId) {
      for (final node in nodes) {
        final expanded = _expanded.contains(node.id);
        rows.add(
          _ZfaTreeNodeRow(
            node: node,
            depth: depth,
            parentId: parentId,
            expanded: expanded,
          ),
        );
        if (node.children.isNotEmpty && expanded) {
          walk(node.children, depth + 1, node.id);
        }
      }
    }

    walk(widget.nodes, 0, null);
    return rows;
  }

  void _select(Object id) {
    setState(() => _selected = id);
    widget.onSelected?.call(id);
  }

  void _setExpanded(Object id, bool expanded) {
    setState(() {
      if (expanded) {
        _expanded.add(id);
      } else {
        _expanded.remove(id);
      }
    });
    widget.onExpandedChanged?.call(Set<Object>.unmodifiable(_expanded));
  }

  /// Nearest enabled row from [start] in [step] direction, or null.
  _ZfaTreeNodeRow? _nearestEnabled(
    List<_ZfaTreeNodeRow> rows,
    int start,
    int step,
  ) {
    for (var i = start; i >= 0 && i < rows.length; i += step) {
      if (rows[i].node.enabled) return rows[i];
    }
    return null;
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final rows = _flatten();
    if (rows.isEmpty) return KeyEventResult.ignored;
    var index = rows.indexWhere((row) => row.node.id == _selected);
    if (index < 0) index = 0;
    final current = rows[index];
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowDown:
        final next = _nearestEnabled(rows, index + 1, 1);
        if (next != null) _select(next.node.id);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowUp:
        final previous = _nearestEnabled(rows, index - 1, -1);
        if (previous != null) _select(previous.node.id);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowRight:
        if (current.hasChildren && !current.expanded) {
          _setExpanded(current.node.id, true);
        } else if (current.hasChildren) {
          final child = current.node.children.firstWhereOrNull(
            (node) => node.enabled,
          );
          if (child != null) _select(child.id);
        }
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowLeft:
        if (current.hasChildren && current.expanded) {
          _setExpanded(current.node.id, false);
        } else if (current.parentId != null) {
          final parent = rows.firstWhereOrNull(
            (row) => row.node.id == current.parentId,
          );
          if (parent != null && parent.node.enabled) {
            _select(current.parentId!);
          }
        }
        return KeyEventResult.handled;
      case LogicalKeyboardKey.enter:
      case LogicalKeyboardKey.space:
        if (current.node.enabled) _select(current.node.id);
        return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final rows = _flatten();
    final list = rows.isEmpty
        ? const SizedBox.shrink()
        : ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 4),
            itemCount: rows.length,
            itemBuilder: (context, index) => _ZfaTreeRow(
              row: rows[index],
              indent: widget.indent,
              selected: rows[index].node.id == _selected,
              onSelect: rows[index].node.enabled
                  ? () => _select(rows[index].node.id)
                  : null,
              onToggle: rows[index].hasChildren
                  ? () => _setExpanded(
                      rows[index].node.id,
                      !rows[index].expanded,
                    )
                  : null,
            ),
          );
    return Focus(
      focusNode: _focus,
      autofocus: widget.autofocus,
      onKeyEvent: _onKey,
      child: Column(
        mainAxisSize: widget.height == null
            ? MainAxisSize.max
            : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.header != null) widget.header!,
          if (widget.height != null)
            SizedBox(height: widget.height, child: list)
          else
            Expanded(child: list),
          if (widget.footer != null) widget.footer!,
        ],
      ),
    );
  }
}

class _ZfaTreeRow extends StatelessWidget {
  const _ZfaTreeRow({
    required this.row,
    required this.indent,
    required this.selected,
    this.onSelect,
    this.onToggle,
  });

  final _ZfaTreeNodeRow row;
  final double indent;
  final bool selected;
  final VoidCallback? onSelect;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;
    final foreground = selected
        ? scheme.foreground
        : row.node.enabled
        ? scheme.foreground
        : scheme.mutedForeground;
    return Semantics(
      button: true,
      selected: selected,
      enabled: row.node.enabled,
      expanded: row.hasChildren ? row.expanded : null,
      label: 'Tree item',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onSelect,
        child: Container(
          height: 32,
          margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
          padding: EdgeInsetsDirectional.only(
            start: 4 + row.depth * indent,
            end: 8,
          ),
          decoration: BoxDecoration(
            color: selected ? scheme.accent : const Color(0x00000000),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 16,
                child: row.hasChildren
                    ? GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: onToggle,
                        child: AnimatedRotation(
                          turns: row.expanded ? 0.25 : 0,
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : const Duration(milliseconds: 120),
                          child: Icon(
                            LucideIcons.chevronRight,
                            size: 14,
                            color: scheme.mutedForeground,
                          ),
                        ),
                      )
                    : null,
              ),
              if (row.node.icon != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 6, end: 8),
                  child: IconTheme.merge(
                    data: IconThemeData(size: 16, color: foreground),
                    child: row.node.icon!,
                  ),
                ),
              Expanded(
                child: DefaultTextStyle.merge(
                  style: theme.textTheme.small.copyWith(color: foreground),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  child: row.node.label,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A collapsible sidebar shell around arbitrary content.
///
/// Expanded it shows [child] at [width]; collapsed it shrinks to
/// [collapsedWidth] (a rail) and hides the content, with a toggle affordance
/// kept visible. This is the desktop sidebar chrome a [ZfaTreeView] or any
/// navigation list is mounted in.
class ZfaSidebar extends StatefulWidget with ZfaContract {
  /// Creates a sidebar.
  const ZfaSidebar({
    super.key,
    required this.child,
    this.width = 260,
    this.collapsedWidth = 48,
    this.initiallyCollapsed = false,
    this.onCollapsedChanged,
    this.collapsedIcon,
    this.contractEnabled = true,
  });

  /// The expanded content.
  final Widget child;

  /// The expanded width.
  final double width;

  /// The width when collapsed.
  final double collapsedWidth;

  /// The initial collapse state.
  final bool initiallyCollapsed;

  /// Called with the new collapse state.
  final ValueChanged<bool>? onCollapsedChanged;

  /// The icon shown in the collapsed rail.
  final Widget? collapsedIcon;

  @override
  String get contractId => 'zfa.sidebar';

  @override
  final bool contractEnabled;

  @override
  State<ZfaSidebar> createState() => _ZfaSidebarState();
}

class _ZfaSidebarState extends State<ZfaSidebar> {
  late bool _collapsed = widget.initiallyCollapsed;

  void _toggle() {
    setState(() => _collapsed = !_collapsed);
    widget.onCollapsedChanged?.call(_collapsed);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;
    return AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 150),
      width: _collapsed ? widget.collapsedWidth : widget.width,
      decoration: BoxDecoration(
        color: scheme.background,
        border: BorderDirectional(end: BorderSide(color: scheme.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: _SidebarToggle(
              collapsed: _collapsed,
              onPressed: _toggle,
            ),
          ),
          Expanded(
            child: _collapsed
                ? Center(child: widget.collapsedIcon ?? const SizedBox.shrink())
                : widget.child,
          ),
        ],
      ),
    );
  }
}

class _SidebarToggle extends StatelessWidget {
  const _SidebarToggle({required this.collapsed, required this.onPressed});

  final bool collapsed;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: collapsed ? 'Expand sidebar' : 'Collapse sidebar',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(
              collapsed
                  ? LucideIcons.panelLeftOpen
                  : LucideIcons.panelLeftClose,
              size: 16,
              color: scheme.mutedForeground,
            ),
          ),
        ),
      ),
    );
  }
}
