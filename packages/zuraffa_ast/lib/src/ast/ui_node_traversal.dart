// The canonical pure-Dart UiNode tree traversal (issue #494).
//
// One implementation of the tree walk, shared by the runtime, devtools,
// preview, testing and e2e code, so adding a UiNode branch or slot is a
// compile error here instead of silent drift across six copies. Pure Dart:
// no Flutter imports (the `package:zuraffa_ui/ast.dart` purity guard enforces
// the same closure from the zuraffa_ui side).
import 'package:zuraffa_ast/src/ast/ui_node.dart';

/// The children of a [ZfaResponsiveScaffoldNode] in document order: its
/// children first, then any slot (appBar, body, bottomBar, drawer, rail) that
/// is not already contained in them, deduplicated by equality — the established
/// traversal order.
Iterable<UiNode> _scaffoldChildren(ZfaResponsiveScaffoldNode scaffold) sync* {
  yield* scaffold.children;
  for (final slot in <UiNode?>[
    scaffold.appBar,
    scaffold.body,
    scaffold.bottomBar,
    scaffold.drawer,
    scaffold.rail,
  ]) {
    if (slot != null && !scaffold.children.contains(slot)) yield slot;
  }
}

/// The children of a [CollectionUiNode]: its [CollectionUiNode.items] then the
/// row template, when present.
Iterable<UiNode> _collectionChildren(CollectionUiNode collection) sync* {
  yield* collection.items;
  final template = collection.itemTemplate;
  if (template != null) yield template;
}

/// The children of an [AsyncBoundaryUiNode]: its loading, error and content
/// templates, in that order, skipping any that are null.
Iterable<UiNode> _asyncBoundaryChildren(AsyncBoundaryUiNode boundary) sync* {
  for (final template in <UiNode?>[
    boundary.loadingNode,
    boundary.errorNode,
    boundary.contentNode,
  ]) {
    if (template != null) yield template;
  }
}

/// The direct children of [node] in document order.
///
/// Exhaustive over every sealed `UiNode` branch, so adding a new root-level
/// branch is a compile error. A `ZfaResponsiveScaffoldNode` yields its
/// children first and then any slots not already in them; collection nodes
/// yield their items then the row template; async boundary nodes yield their
/// loading/error/content templates. Leaves carry no children.
Iterable<UiNode> uiNodeChildren(UiNode node) => switch (node) {
  ZfaResponsiveScaffoldNode scaffold => _scaffoldChildren(scaffold),
  LayoutUiNode layout => layout.children,
  CollectionUiNode collection => _collectionChildren(collection),
  AsyncBoundaryUiNode boundary => _asyncBoundaryChildren(boundary),
  DisplayUiNode() || InteractiveUiNode() || SlotUiNode() => const <UiNode>[],
};

/// Every node of [root]'s subtree in pre-order (depth first, document order).
///
/// Iterative over an explicit stack, so a deep tree cannot overflow the call
/// stack; children are pushed in reverse so document order is preserved. A
/// `ZfaResponsiveScaffoldNode` slot that also appears in
/// [LayoutUiNode.children] is visited once.
Iterable<UiNode> walkUiNodes(UiNode root) sync* {
  final stack = <UiNode>[root];
  while (stack.isNotEmpty) {
    final node = stack.removeLast();
    yield node;
    final children = uiNodeChildren(node).toList();
    children.reversed.forEach(stack.add);
  }
}
