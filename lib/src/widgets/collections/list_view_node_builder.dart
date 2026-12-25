// ZUI-012: the principal-key keyed list renderer.
//
// A list node binds a row source and instantiates its item template once per
// entity. Every row is keyed by the entity's principal key and scoped to that
// entity, so `${item.id}` / `${item.price}` references in the template resolve
// per row and a one-entity patch rebuilds one row widget.
import 'package:flutter/widgets.dart';

import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';
import 'package:zuraffa_ui/src/widgets/collections/collection_node_builders.dart';

/// Renders a `listView` collection node.
Widget buildListViewNode(UiRenderContext context, CollectionUiNode node) {
  return ZfaListViewNode(context: context, node: node);
}

/// A vertical list of entities rendered through
/// [CollectionUiNode.itemTemplate].
///
/// Rows come from [CollectionUiNode.bind] (`store-query:` or `domain:`) and
/// are identified by their principal key. Without an item template the node
/// falls back to its static [CollectionUiNode.items].
class ZfaListViewNode extends StatelessWidget {
  /// Creates a list renderer for [node].
  const ZfaListViewNode({super.key, required this.context, required this.node});

  /// The render context carrying the resolver, store and registry.
  final UiRenderContext context;

  /// The collection node being rendered.
  final CollectionUiNode node;

  @override
  Widget build(BuildContext context) {
    final template = node.itemTemplate;
    if (template == null) {
      return plainCollectionItems(this.context, node);
    }
    return ZfaCollectionRows(
      context: this.context,
      node: node,
      builder: (buildContext, rows) {
        if (rows.isEmpty) return const SizedBox.shrink();
        // Virtualize when the host gives the list a bounded main axis: a
        // shrink-wrapped, non-scrollable viewport has to lay out every child
        // to size itself, which defeats `ListView.builder`'s laziness. Inside
        // an unbounded parent (an SDUI column) the shrink-wrap fallback is the
        // only layout that works, so it stays.
        return LayoutBuilder(
          builder: (layoutContext, constraints) {
            final bounded = constraints.maxHeight.isFinite;
            return ListView.builder(
              shrinkWrap: !bounded,
              physics: bounded ? null : const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: rows.length,
              itemBuilder: (rowContext, index) {
                final row = rows[index];
                return ZfaRowScope(
                  key: ValueKey<Object>(row.identity),
                  context: this.context,
                  row: row,
                  contractId: node.contractId,
                  builder: (scopedContext, data) =>
                      this.context.render(template),
                );
              },
            );
          },
        );
      },
    );
  }
}
