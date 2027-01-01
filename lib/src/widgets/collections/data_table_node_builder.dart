// ZUI-012: the ZorphyLens-driven data table renderer.
//
// Every column is an RFC 6901 field path resolved through the entity's
// generated `resolvePath` switch-table. A header tap sorts the rows by that
// lens and dispatches the configured sort intent carrying the SortSpec
// (`${sort.field}` / `${sort.direction}`); a row tap dispatches the row
// selection intent scoped to that row.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';

import 'package:zuraffa_ui/ast.dart';
import 'package:zuraffa_ui/src/binding/zfa_bound_builder.dart';
import 'package:zuraffa_ui/src/components/table.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';
import 'package:zuraffa_ui/src/utils/json_pointer.dart';
import 'package:zuraffa_ui/src/widgets/collections/collection_node_builders.dart';

/// Renders a `dataTable` collection node.
Widget buildDataTableNode(UiRenderContext context, CollectionUiNode node) {
  return ZfaDataTableNode(context: context, node: node);
}

/// A table whose columns are `ZorphyLens` field paths over the bound rows.
///
/// Sorting is local and lens-driven: the rows are ordered by the value
/// `Entity.resolvePath('/price')` reads, and the configured
/// [CollectionUiNode.sortIntent] receives the SortSpec as `${sort.field}` /
/// `${sort.direction}`. Selecting a row dispatches
/// [CollectionUiNode.onRowTapIntent] with the row scoped as `${item.*}`.
class ZfaDataTableNode extends StatefulWidget {
  /// Creates a table renderer for [node].
  const ZfaDataTableNode({
    super.key,
    required this.context,
    required this.node,
  });

  /// The render context carrying the resolver, store and dispatcher.
  final UiRenderContext context;

  /// The collection node being rendered.
  final CollectionUiNode node;

  @override
  State<ZfaDataTableNode> createState() => _ZfaDataTableNodeState();
}

class _ZfaDataTableNodeState extends State<ZfaDataTableNode> {
  String? _sortPath;
  String _sortDirection = 'asc';

  List<String> get _columns => widget.node.columns ?? const <String>[];

  String? get _entityType => collectionEntityType(widget.node);

  /// Normalizes a column path to a JSON Pointer by ensuring a leading '/'.
  static String _normalizePointer(String path) =>
      path.startsWith('/') ? path : '/$path';

  void _toggleSort(String path) {
    final normalized = _normalizePointer(path);
    setState(() {
      if (_sortPath != null && _normalizePointer(_sortPath!) == normalized) {
        _sortDirection = _sortDirection == 'asc' ? 'desc' : 'asc';
      } else {
        _sortPath = normalized;
        _sortDirection = 'asc';
      }
    });
    _dispatchSort(normalized, _sortDirection);
  }

  void _dispatchSort(String path, String direction) {
    final actions = widget.context.actions;
    final raw = widget.node.sortIntent;
    if (actions == null || raw == null) return;
    unawaited(
      actions.dispatch(
        raw,
        context: UiActionContext(
          ui: widget.context.uiState?.snapshot() ?? const <String, Object?>{},
          param: widget.context.localParams,
          sort: <String, Object?>{'field': path, 'direction': direction},
        ),
        sourceContractId: widget.node.contractId,
        navigation: widget.context.navigation,
      ),
    );
  }

  void _dispatchRow(ZfaRowData data) {
    final actions = widget.context.actions;
    final raw = widget.node.onRowTapIntent;
    if (actions == null || raw == null) return;
    unawaited(
      actions.dispatch(
        raw,
        context: UiActionContext(
          item: data.item,
          ui: widget.context.uiState?.snapshot() ?? const <String, Object?>{},
          param: widget.context.localParams,
        ),
        sourceContractId: widget.node.contractId,
        navigation: widget.context.navigation,
      ),
    );
  }

  List<ZfaCollectionRow> _sorted(List<ZfaCollectionRow> rows) {
    final path = _sortPath;
    if (path == null) return rows;
    final sorted = List<ZfaCollectionRow>.of(rows);
    final descending = _sortDirection == 'desc';
    sorted.sort((a, b) {
      final result = _compareValues(_sortValue(a, path), _sortValue(b, path));
      return descending ? -result : result;
    });
    return sorted;
  }

  Object? _sortValue(ZfaCollectionRow row, String path) {
    final pointer = _normalizePointer(path);
    final typeName = row.typeName ?? _entityType;
    final resolver = widget.context.resolver;
    if (typeName == null || resolver == null) {
      final item = row.item;
      return item == null ? null : readJsonPointer(item, pointer);
    }
    final entity = row.entity ?? resolver.documentFor(typeName, row.key)?.value;
    if (entity == null) return null;
    return resolver.selectPath(typeName, entity, pointer);
  }

  static int _compareValues(Object? a, Object? b) {
    if (identical(a, b)) return 0;
    if (a == null) return 1;
    if (b == null) return -1;
    if (a is num && b is num) return a.compareTo(b);
    if (a is String && b is String) return a.compareTo(b);
    if (a is DateTime && b is DateTime) return a.compareTo(b);
    if (a is bool && b is bool) return (a ? 1 : 0).compareTo(b ? 1 : 0);
    return '$a'.compareTo('$b');
  }

  @override
  Widget build(BuildContext context) {
    final columns = _columns;
    if (columns.isEmpty) {
      return plainCollectionItems(widget.context, widget.node);
    }
    return ZfaCollectionRows(
      context: widget.context,
      node: widget.node,
      // The sort reads row values, so a patch to a sort field must re-order
      // even though the key list is unchanged.
      rebuildOnValueChange: _sortPath != null,
      builder: (buildContext, rows) {
        final sorted = _sorted(rows);
        return LayoutBuilder(
          builder: (layoutContext, constraints) {
            // A bounded viewport gets the virtualized ShadTable: TableView
            // builds only the visible cells. Inside an unbounded SDUI column
            // the table has to shrink-wrap, which lays out every row anyway,
            // so the plain column stays as the fallback there.
            if (!constraints.maxHeight.isFinite) {
              return _plainTable(columns, sorted);
            }
            return _virtualizedTable(columns, sorted);
          },
        );
      },
    );
  }

  Widget _plainTable(List<String> columns, List<ZfaCollectionRow> rows) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            for (final path in columns) Expanded(child: _headerCell(path)),
          ],
        ),
        for (final row in rows)
          ZfaRowScope(
            key: ValueKey<Object>(row.identity),
            context: widget.context,
            row: row,
            contractId: widget.node.contractId,
            builder: (rowContext, data) => _row(columns, data),
          ),
      ],
    );
  }

  Widget _virtualizedTable(List<String> columns, List<ZfaCollectionRow> rows) {
    return ShadTable(
      columnCount: columns.length,
      rowCount: rows.length,
      pinnedRowCount: 1,
      header: (context, column) =>
          ShadTableCell.header(child: _headerCell(columns[column])),
      builder: (context, vicinity) {
        final row = rows[vicinity.row];
        final path = columns[vicinity.column];
        return ShadTableCell(
          child: ZfaRowScope(
            key: ValueKey<String>('${row.identity}#${vicinity.column}'),
            context: widget.context,
            row: row,
            contractId: widget.node.contractId,
            rowKeySuffix: '#${columns[vicinity.column]}',
            builder: (rowContext, data) => _TapTarget(
              onTap: widget.node.onRowTapIntent == null
                  ? null
                  : () => _dispatchRow(data),
              semanticsLabel: 'row ${data.key}',
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: _cell(data, path),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _headerCell(String path) {
    final pointer = _normalizePointer(path);
    final typeName = _entityType;
    final resolver = widget.context.resolver;
    final sortable =
        typeName != null &&
        (resolver?.canResolvePath(typeName, pointer) ?? false);
    final active =
        _sortPath != null &&
        _normalizePointer(_sortPath!) == _normalizePointer(path);
    final label = _columnLabel(path);
    return _TapTarget(
      onTap: sortable ? () => _toggleSort(path) : null,
      semanticsLabel: sortable ? '$label column, sortable' : '$label column',
      semanticsHint: active
          ? 'sorted ${_sortDirection == 'desc' ? 'descending' : 'ascending'}'
          : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(label, overflow: TextOverflow.ellipsis),
            ),
            if (active) Text(_sortDirection == 'desc' ? '▼' : '▲'),
          ],
        ),
      ),
    );
  }

  Widget _row(List<String> columns, ZfaRowData data) {
    final onTap = widget.node.onRowTapIntent == null
        ? null
        : () => _dispatchRow(data);
    return _TapTarget(
      onTap: onTap,
      semanticsLabel: 'row ${data.key}',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: <Widget>[
            for (final path in columns) Expanded(child: _cell(data, path)),
          ],
        ),
      ),
    );
  }

  Widget _cell(ZfaRowData data, String path) {
    final pointer = _normalizePointer(path);
    final typeName = data.typeName ?? _entityType;
    final resolver = widget.context.resolver;
    final key = data.key;
    if (resolver != null && typeName != null) {
      // The binding grammar carries the principal key as text and decodes it
      // back to its typed value (`1` is an int, `"1"` a String, `{...}` a
      // composite key). A String key keeps its raw spelling; every other key
      // is written as its JSON form so it decodes back to the same value. A
      // key that is not JSON-encodable (a custom key class, a Symbol, …)
      // falls back to the static cell below instead of throwing in build.
      final keySegment = _keySegment(key);
      if (keySegment != null) {
        return ZfaBoundBuilder(
          binding:
              'store:$typeName/${Uri.encodeComponent(keySegment)}${encodeJsonPointer(pointer)}',
          resolver: resolver,
          builder: (context, value) => Text(
            _format(value),
            overflow: TextOverflow.ellipsis,
          ),
          diagnosticBuilder: (context, diagnostic) => Text(
            '⚠ ${diagnostic.message}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        );
      }
    }
    if (typeName == null) {
      // An inline JSON row has no entity document: the column is the row
      // map's field at the same pointer the store path would address.
      return Text(
        _format(readJsonPointer(data.item, pointer)),
        overflow: TextOverflow.ellipsis,
      );
    }
    final entity = data.entity;
    final value = entity == null || resolver == null
        ? null
        : resolver.selectPath(typeName, entity, pointer);
    return Text(_format(value), overflow: TextOverflow.ellipsis);
  }

  static String? _keySegment(Object key) {
    if (key is String) return key;
    try {
      return jsonEncode(key);
    } on Object catch (_) {
      return null;
    }
  }

  static String _columnLabel(String path) {
    final segments = path.split('/').where((segment) => segment.isNotEmpty);
    return segments.isEmpty ? path : segments.last;
  }

  static String _format(Object? value) => value == null ? '' : '$value';
}

/// A 48dp, keyboard-activatable tap target with one semantics node.
class _TapTarget extends StatefulWidget {
  const _TapTarget({
    required this.child,
    this.onTap,
    this.semanticsLabel,
    this.semanticsHint,
  });

  final Widget child;
  final VoidCallback? onTap;
  final String? semanticsLabel;
  final String? semanticsHint;

  @override
  State<_TapTarget> createState() => _TapTargetState();
}

class _TapTargetState extends State<_TapTarget> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return Semantics(
      button: enabled,
      label: widget.semanticsLabel,
      hint: widget.semanticsHint,
      enabled: enabled,
      child: FocusableActionDetector(
        enabled: enabled,
        onShowFocusHighlight: (focused) => setState(() => _focused = focused),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: _focused ? Border.all(width: 2) : null,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
