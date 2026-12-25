// ZUI-012: the collection renderers' shared plumbing.
//
// A collection node binds a row source (`store-query:` over an entity type, or
// a `domain:` slice of principal keys), instantiates an item template per row
// and scopes `${item.*}` references to that row. Rows are keyed by their
// principal key: a patch to one entity rebuilds only that entity's row, never
// the whole collection.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';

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
  const ZfaCollectionRow({
    required this.key,
    required this.identity,
    this.entity,
    this.typeName,
    this.item,
  });

  /// The entity's principal key, the address the row's document is opened
  /// under.
  final Object key;

  /// The row's stable widget identity, used for [ValueKey] and de-duplication.
  ///
  /// For a scalar principal key this is [key] itself; a composite key (a map
  /// rebuilt on every emission) is addressed by the descriptor's stable
  /// [ZfaBindingType.keyDigestOf], and a duplicate of an already-seen identity
  /// is disambiguated by position. It never replaces [key] as the store
  /// address. An inline JSON row (no compiled entity) is identified by its
  /// `id` field, falling back to its position.
  final Object identity;

  /// The entity, when the row source carried the entity itself.
  final ZorphyEntityBase<Object?>? entity;

  /// The registered entity type name, when one is known.
  final String? typeName;

  /// The inline JSON entry, when the row came from a map (a `local:` array).
  ///
  /// It is the row's `${item.<field>}` source, exactly the shape a compiled
  /// entity's wire form has, so a template renders the same against either.
  final Map<String, Object?>? item;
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
    this.rebuildOnValueChange = false,
  });

  /// The render context carrying the resolver and store.
  final UiRenderContext context;

  /// The bound collection node.
  final CollectionUiNode node;

  /// Builds the collection from the resolved rows.
  final Widget Function(BuildContext context, List<ZfaCollectionRow> rows)
  builder;

  /// Whether a value change that keeps the key list identical still rebuilds.
  ///
  /// The default answers a field patch through the patched row's own document
  /// instead of rebuilding the collection. A consumer whose derived state
  /// depends on row VALUES rather than identities (the data table's sort) sets
  /// this so a patched sort field re-orders the rows.
  final bool rebuildOnValueChange;

  @override
  State<ZfaCollectionRows> createState() => _ZfaCollectionRowsState();
}

class _ZfaCollectionRowsState extends State<ZfaCollectionRows> {
  ZfaBoundSignal? _bound;
  void Function()? _detach;
  List<ZfaCollectionRow> _rows = const <ZfaCollectionRow>[];
  List<Object> _identities = const <Object>[];

  /// The listener is kept in a strong field: [ZfaBoundSignal.observe] holds it
  /// weakly, and an inline tear-off would be collected by the next GC,
  /// silently freezing the collection.
  late final void Function() _listener = _recompute;

  @override
  void initState() {
    super.initState();
    _attach();
  }

  @override
  void didUpdateWidget(covariant ZfaCollectionRows oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.node.bind != widget.node.bind ||
        oldWidget.node.entityType != widget.node.entityType ||
        oldWidget.context.bindingResolver != widget.context.bindingResolver) {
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
    if (bind == null || bind.isEmpty) {
      _rows = const <ZfaCollectionRow>[];
      _identities = const <Object>[];
      return;
    }
    // The context's resolver when the host supplied one, else its document-
    // scoped fallback: a `local:` row source needs no registered entity type,
    // so it must resolve even when the host registered nothing.
    final resolver = widget.context.bindingResolver;
    final bound = resolver.bind(bind);
    _bound = bound;
    _detach = bound.observe(this, _listener);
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
    final identities = <Object>[for (final row in rows) row.identity];
    // An observe callback only runs after the bound value changed, so a
    // listener that wants value-dependent derived state (the table's sort)
    // opts out of the key-list short-circuit. A local row source reads its
    // fields straight from the inline JSON map, with no per-entity document
    // to rebuild the row, so a same-identity value change must rebuild too.
    final valueDriven =
        widget.rebuildOnValueChange || _bound?.uri is ZfaLocalBindingUri;
    if (!initial && _sameKeys(identities, _identities) && !valueDriven) {
      return;
    }
    _identities = identities;
    _rows = rows;
    if (mounted && !initial) setState(() {});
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
    final seen = <Object>{};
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
        row = ZfaCollectionRow(
          key: key,
          identity: _identityOf(key, adapter, entry),
          entity: entry,
          typeName: typeName,
        );
      } else if (entry is Map<String, Object?>) {
        // An inline JSON entry (`local:` array): its `id` is the deterministic
        // row key, and the map itself is the row's item scope.
        final id = entry['id'];
        final key = id ?? index;
        row = ZfaCollectionRow(
          key: key,
          identity: key,
          typeName: typeName,
          item: entry,
        );
      } else {
        final key = entry ?? index;
        row = ZfaCollectionRow(key: key, identity: key, typeName: typeName);
      }
      // A duplicated identity is not a legal widget identity; disambiguate by
      // position instead of crashing the list. The store address stays real,
      // so the duplicate row still resolves the entity's document.
      if (!seen.add(row.identity)) {
        row = ZfaCollectionRow(
          key: row.key,
          identity: '${row.identity}@$index',
          entity: row.entity,
          typeName: row.typeName,
          item: row.item,
        );
      }
      rows.add(row);
    }
    return rows;
  }

  /// A stable identity for [key]: a composite principal key is a fresh map on
  /// every emission, so it is addressed by the descriptor's canonical digest
  /// while a scalar key is its own identity.
  static Object _identityOf(
    Object key,
    ZfaBindingType<ZorphyEntityBase<Object?>>? adapter,
    ZorphyEntityBase<Object?> entity,
  ) {
    if (key is! Map) return key;
    try {
      return adapter?.keyDigestOf(entity) ?? '$key';
    } on AppFailure {
      return '$key';
    }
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
    this.rowKeySuffix,
  });

  /// The render context carrying the resolver.
  final UiRenderContext context;

  /// The row to scope.
  final ZfaCollectionRow row;

  /// Builds the row content from its scoped data.
  final Widget Function(BuildContext context, ZfaRowData data) builder;

  /// When set, the row is marked `<contractId>[<principalKey>]`.
  final String? contractId;

  /// An optional suffix addressing a fragment of the row.
  ///
  /// The virtualized table mounts one row scope per *cell*, so the same row
  /// would otherwise repeat one contract id per column; the column path makes
  /// each cell uniquely addressable while the row key still records the
  /// principal key.
  final String? rowKeySuffix;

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
    if (oldWidget.row.identity != widget.row.identity ||
        oldWidget.row.typeName != widget.row.typeName ||
        !identical(oldWidget.row.item, widget.row.item) ||
        oldWidget.context.bindingResolver != widget.context.bindingResolver) {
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
    final resolver = widget.context.bindingResolver;
    _document = typeName == null
        ? null
        : resolver.documentFor(typeName, widget.row.key);
    _entity ??= _document?.value;
    _item = widget.row.item ?? _itemOf(_entity);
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
    if (kReleaseMode) {
      // No X-Ray surface is compiled into a release build: keep the historical
      // row id and mount no row-scope element.
      if (contractId == null) return scoped;
      return ZfaContractMarker(
        contractId: '$contractId[${widget.row.key}]',
        child: scoped,
      );
    }
    final parent = ZfaRowScopeData.maybeOf(context);
    final rowKey = '${widget.row.identity}${widget.rowKeySuffix ?? ''}';
    final rowPrefix = parent == null ? rowKey : '${parent.rowPrefix}/$rowKey';
    final rowScope = ZfaRowScopeData(
      rowPrefix: rowPrefix,
      rowKey: '${widget.row.key}',
      templateContractId: contractId ?? parent?.templateContractId,
      child: scoped,
    );
    if (contractId == null) return rowScope;
    return ZfaContractMarker(
      contractId: '$contractId[$rowPrefix]',
      templateContractId: contractId,
      rowKey: '${widget.row.key}',
      child: rowScope,
    );
  }
}
