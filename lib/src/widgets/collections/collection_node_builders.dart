// ZUI-012: the collection renderers' shared plumbing.
//
// A collection node binds a row source (`store-query:` over an entity type, or
// a `domain:` slice of principal keys), instantiates an item template per row
// and scopes `${item.*}` references to that row. Rows are keyed by their
// principal key: a patch to one entity rebuilds only that entity's row, never
// the whole collection.
import 'package:flutter/widgets.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_uri.dart';
import 'package:zuraffa_ui/src/binding/zfa_item_scope.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';
import 'package:zuraffa_ui/src/registry/zfa_widget_registry.dart';
import 'package:zuraffa_ui/src/widgets/collections/data_table_node_builder.dart';
import 'package:zuraffa_ui/src/widgets/collections/list_view_node_builder.dart';

/// Registers the collection renderers, replacing the plain
/// [CollectionUiNode] branch default.
///
/// The registry is keyed by static type, so one registration on the branch
/// class covers every collection node; [buildCollectionNode] dispatches on
/// [CollectionUiNode.collectionType].
void registerCollectionNodeBuilders(ZfaWidgetRegistry registry) {
  registry.register<CollectionUiNode>(buildCollectionNode);
}

/// Renders [node] with the renderer named by its `collectionType`.
///
/// An absent or unknown type keeps the foundation behavior: the node's
/// [CollectionUiNode.items] as a plain column.
Widget buildCollectionNode(UiRenderContext context, CollectionUiNode node) {
  return switch (node.collectionType) {
    'listView' => buildListViewNode(context, node),
    'dataTable' => buildDataTableNode(context, node),
    _ => plainCollectionItems(context, node),
  };
}

/// The pre-collection default: [node]'s [CollectionUiNode.items] stacked.
Widget plainCollectionItems(UiRenderContext context, CollectionUiNode node) {
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      for (final item in node.items) context.render(item),
    ],
  );
}

/// The entity type [node]'s rows are read as.
///
/// An explicit [CollectionUiNode.entityType] wins; a `store-query:` binding
/// carries its own type; a `domain:` slice has none of its own.
String? collectionEntityType(CollectionUiNode node) {
  final explicit = node.entityType;
  if (explicit != null && explicit.isNotEmpty) return explicit;
  final bind = node.bind;
  if (bind == null || bind.isEmpty) return null;
  final uri = ZfaBindingUri.parse(bind);
  return switch (uri) {
    ZfaStoreQueryBindingUri() => uri.entityType,
    _ => null,
  };
}

/// One resolved row: its principal key and, when already known, its entity.
@immutable
final class ZfaCollectionRow {
  /// Creates a row.
  const ZfaCollectionRow({required this.key, this.entity, this.typeName});

  /// The entity's principal key (the row's [ValueKey] identity).
  final Object key;

  /// The entity, when the row source carried the entity itself.
  final ZorphyEntityBase<Object?>? entity;

  /// The registered entity type name, when one is known.
  final String? typeName;
}

/// The data one row scope exposes to its template.
@immutable
final class ZfaRowData {
  /// Creates row data.
  const ZfaRowData({
    required this.key,
    required this.item,
    this.entity,
    this.typeName,
  });

  /// The row's principal key.
  final Object key;

  /// The row entity's wire form, addressed by `${item.<field>}`.
  final Map<String, Object?> item;

  /// The row entity, when it resolves.
  final ZorphyEntityBase<Object?>? entity;

  /// The registered entity type name.
  final String? typeName;
}

/// Resolves [node]'s bound row source into keyed rows.
///
/// The parent rebuilds only when the row keys change (an insert, a removal or
/// a reorder): a field patch keeps the key list identical, so it is answered by
/// the patched row's own document instead of rebuilding every row.
class ZfaCollectionRows extends StatefulWidget {
  /// Creates a row source for [node].
  const ZfaCollectionRows({
    super.key,
    required this.context,
    required this.node,
    required this.builder,
  });

  /// The render context carrying the resolver and store.
  final UiRenderContext context;

  /// The bound collection node.
  final CollectionUiNode node;

  /// Builds the collection from the resolved rows.
  final Widget Function(BuildContext context, List<ZfaCollectionRow> rows)
  builder;

  @override
  State<ZfaCollectionRows> createState() => _ZfaCollectionRowsState();
}

class _ZfaCollectionRowsState extends State<ZfaCollectionRows> {
  ZfaBoundSignal? _bound;
  void Function()? _detach;
  List<ZfaCollectionRow> _rows = const <ZfaCollectionRow>[];
  List<Object> _keys = const <Object>[];
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _attach();
    _ready = true;
  }

  @override
  void didUpdateWidget(covariant ZfaCollectionRows oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.node.bind != widget.node.bind ||
        oldWidget.node.entityType != widget.node.entityType ||
        oldWidget.context.resolver != widget.context.resolver) {
      _detachSource();
      _attach();
    }
  }

  @override
  void dispose() {
    _detachSource();
    super.dispose();
  }

  void _attach() {
    final bind = widget.node.bind;
    final resolver = widget.context.resolver;
    if (bind == null || bind.isEmpty || resolver == null) {
      _rows = const <ZfaCollectionRow>[];
      _keys = const <Object>[];
      return;
    }
    final bound = resolver.bind(bind);
    _bound = bound;
    _detach = bound.observe(this, _recompute);
    _recompute(initial: true);
  }

  void _detachSource() {
    _detach?.call();
    _detach = null;
    _bound?.dispose();
    _bound = null;
  }

  void _recompute({bool initial = false}) {
    final rows = _rowsOf(_bound?.value);
    final keys = <Object>[for (final row in rows) row.key];
    if (!initial && _sameKeys(keys, _keys)) return;
    _keys = keys;
    _rows = rows;
    if (_ready && mounted && !initial) setState(() {});
  }

  static bool _sameKeys(List<Object> next, List<Object> previous) {
    if (next.length != previous.length) return false;
    for (var index = 0; index < next.length; index++) {
      if (next[index] != previous[index]) return false;
    }
    return true;
  }

  List<ZfaCollectionRow> _rowsOf(Object? value) {
    final resolver = widget.context.resolver;
    final typeName = collectionEntityType(widget.node);
    final adapter = typeName == null ? null : resolver?.bindingType(typeName);
    final entries = switch (value) {
      final List<Object?> list => list,
      final Map<Object?, Object?> map => map.values.toList(),
      final Iterable<Object?> iterable => iterable.toList(),
      _ => const <Object?>[],
    };
    final rows = <ZfaCollectionRow>[];
    final seen = <String>{};
    for (var index = 0; index < entries.length; index++) {
      final entry = entries[index];
      ZfaCollectionRow row;
      if (entry is ZorphyEntityBase<Object?>) {
        Object key = index;
        try {
          key = adapter?.principalKeyOf(entry) ?? index;
        } on AppFailure {
          // An entity with an absent identity never addresses the store:
          // fall back to its position so it still renders one row.
          key = index;
        }
        row = ZfaCollectionRow(key: key, entity: entry, typeName: typeName);
      } else {
        row = ZfaCollectionRow(key: entry ?? index, typeName: typeName);
      }
      // A duplicated key is not a legal widget identity; disambiguate by
      // position instead of crashing the list.
      final identity = '${row.key}';
      if (!seen.add(identity)) {
        row = ZfaCollectionRow(
          key: '${row.key}@$index',
          entity: row.entity,
          typeName: row.typeName,
        );
      }
      rows.add(row);
    }
    return rows;
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _rows);
}

/// Scopes one row's subtree: item scope, reactive entity and contract marker.
///
/// The row watches its own [ZfaDocument], so a patch to this entity calls
/// [State.setState] on this element only. The contract id carries the
/// principal key (`<node.contractId>[<principalKey>]`), giving every row a
/// stable test-facing identity.
class ZfaRowScope extends StatefulWidget {
  /// Creates a row scope.
  const ZfaRowScope({
    super.key,
    required this.context,
    required this.row,
    required this.builder,
    this.contractId,
  });

  /// The render context carrying the resolver.
  final UiRenderContext context;

  /// The row to scope.
  final ZfaCollectionRow row;

  /// Builds the row content from its scoped data.
  final Widget Function(BuildContext context, ZfaRowData data) builder;

  /// When set, the row is marked `<contractId>[<principalKey>]`.
  final String? contractId;

  @override
  State<ZfaRowScope> createState() => _ZfaRowScopeState();
}

class _ZfaRowScopeState extends State<ZfaRowScope> {
  ZfaDocument<ZorphyEntityBase<Object?>>? _document;
  ZfaEffect? _effect;
  ZorphyEntityBase<Object?>? _entity;
  Map<String, Object?> _item = const <String, Object?>{};

  @override
  void initState() {
    super.initState();
    _resolveEntity();
    _attach();
  }

  @override
  void didUpdateWidget(covariant ZfaRowScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.row.key != widget.row.key ||
        oldWidget.row.typeName != widget.row.typeName ||
        oldWidget.context.resolver != widget.context.resolver) {
      _detach();
      _resolveEntity();
      _attach();
    }
  }

  @override
  void dispose() {
    _detach();
    super.dispose();
  }

  void _resolveEntity() {
    _entity = widget.row.entity;
    final typeName = widget.row.typeName;
    final resolver = widget.context.resolver;
    _document = typeName == null || resolver == null
        ? null
        : resolver.documentFor(typeName, widget.row.key);
    _entity ??= _document?.value;
    _item = _itemOf(_entity);
  }

  void _attach() {
    final document = _document;
    if (document == null) return;
    _effect = ZfaEffect(this, () {
      final next = document.value;
      if (identical(next, _entity)) return;
      _entity = next;
      _item = _itemOf(next);
      if (mounted) setState(() {});
    });
  }

  void _detach() {
    _effect?.dispose();
    _effect = null;
  }

  Map<String, Object?> _itemOf(ZorphyEntityBase<Object?>? entity) {
    final typeName = widget.row.typeName;
    final adapter = typeName == null
        ? null
        : widget.context.resolver?.bindingType(typeName);
    if (entity != null && adapter != null) return adapter.toWire(entity);
    return <String, Object?>{'id': widget.row.key};
  }

  @override
  Widget build(BuildContext context) {
    final data = ZfaRowData(
      key: widget.row.key,
      item: _item,
      entity: _entity,
      typeName: widget.row.typeName,
    );
    final scoped = ZfaItemScope(
      item: _item,
      child: widget.builder(context, data),
    );
    final contractId = widget.contractId;
    if (contractId == null) return scoped;
    return ZfaContractMarker(
      contractId: '$contractId[${widget.row.key}]',
      child: scoped,
    );
  }
}
