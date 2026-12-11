// ZUI-009: Flutter renderers for the typed `$LayoutUiNode` variants.
//
// Every builder reads the generated AST getters (no dynamic property maps) and
// recurses through [UiRenderContext.render], so nested nodes keep the same
// contract-id markers, boundary guarantees and registry resolution.
import 'package:flutter/widgets.dart';

import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/binding/ui_expression_evaluator.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/components/card.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';
import 'package:zuraffa_ui/src/utils/json_pointer.dart';
import 'package:zuraffa_ui/src/widgets/layout/responsive_scaffold_builder.dart';

/// One binding resolver per render context, so store-backed `visibleWhen`
/// expressions reuse the same documents instead of minting one per read.
final Expando<ZfaBindingResolver> _resolvers = Expando<ZfaBindingResolver>(
  'zfa.layout.resolvers',
);

/// Whether [node] should render, evaluating its `visibleWhen` expression.
///
/// A node with no expression is visible. `ui:` references resolve against the
/// document's local parameters, every other reference through
/// [ZfaBindingResolver]; a malformed or unsatisfiable expression fails closed
/// (hidden), matching the expression evaluator's contract.
bool isNodeVisible(UiRenderContext context, UiNode node) {
  final source = node.visibleWhen;
  if (source == null || source.isEmpty) {
    return true;
  }
  final resolver = _resolvers[context] ??= ZfaBindingResolver(
    owner: context,
    store: context.store,
  );
  final expression = UiExpressionEvaluator(
    owner: node,
    resolve: (reference) => reference.startsWith('ui:')
        ? _readJsonPointer(context.localParams, reference.substring(3))
        : resolver.bind(reference).value,
  ).compile(source);
  return expression.value.value;
}

Object? _readJsonPointer(Map<String, Object?> root, String pointer) {
  Object? current = root;
  for (final rawToken in pointer.split('/')) {
    if (rawToken.isEmpty) {
      continue;
    }
    final token = unescapePointerToken(rawToken);
    final value = current;
    if (value is Map<Object?, Object?>) {
      current = value[token];
    } else if (value is List) {
      final index = int.tryParse(token);
      if (index == null || index < 0 || index >= value.length) {
        return null;
      }
      current = value[index];
    } else {
      return null;
    }
  }
  return current;
}

/// Renders any layout node, dispatching to its typed builder.
///
/// Registered for the sealed branch so a layout variant without an exact
/// registration still renders correctly.
Widget buildLayoutNode(UiRenderContext context, LayoutUiNode node) {
  return switch (node) {
    ZfaColumnNode() => buildColumnNode(context, node),
    ZfaRowNode() => buildRowNode(context, node),
    ZfaStackNode() => buildStackNode(context, node),
    ZfaGridNode() => buildGridNode(context, node),
    ZfaCardNode() => buildCardNode(context, node),
    ZfaScrollNode() => buildScrollNode(context, node),
    ZfaResponsiveScaffoldNode() => buildResponsiveScaffoldNode(context, node),
  };
}

/// Renders a vertical layout.
Widget buildColumnNode(UiRenderContext context, ZfaColumnNode node) {
  return _padded(
    node,
    Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: _mainAxisAlignment(node.mainAxisAlignment),
      crossAxisAlignment: _crossAxisAlignment(node.crossAxisAlignment),
      children: _layoutChildren(context, node, axis: Axis.vertical),
    ),
  );
}

/// Renders a horizontal layout.
Widget buildRowNode(UiRenderContext context, ZfaRowNode node) {
  return _padded(
    node,
    Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: _mainAxisAlignment(node.mainAxisAlignment),
      crossAxisAlignment: _crossAxisAlignment(node.crossAxisAlignment),
      children: _layoutChildren(context, node, axis: Axis.horizontal),
    ),
  );
}

/// Renders an overlay.
Widget buildStackNode(UiRenderContext context, ZfaStackNode node) {
  return _padded(
    node,
    Stack(
      alignment: _alignment(node.alignment),
      fit: switch (node.fit) {
        'expand' => StackFit.expand,
        'passthrough' => StackFit.passthrough,
        _ => StackFit.loose,
      },
      children: visibleChildren(context, node.children),
    ),
  );
}

/// Renders a uniform grid.
Widget buildGridNode(UiRenderContext context, ZfaGridNode node) {
  final requested = node.crossAxisCount ?? 2;
  final crossAxisCount = requested < 1 ? 1 : requested;
  return GridView.count(
    crossAxisCount: crossAxisCount,
    mainAxisSpacing: node.mainAxisSpacing ?? 0,
    crossAxisSpacing: node.crossAxisSpacing ?? 0,
    childAspectRatio: node.childAspectRatio ?? 1,
    padding: EdgeInsets.all(node.padding ?? 0),
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    children: visibleChildren(context, node.children),
  );
}

/// Renders a themed card surface.
Widget buildCardNode(UiRenderContext context, ZfaCardNode node) {
  final elevation = node.elevation;
  return ShadCard(
    padding: EdgeInsets.all(node.padding ?? 16),
    shadows: elevation == null
        ? null
        : <BoxShadow>[
            BoxShadow(
              color: const Color(0x1F000000),
              blurRadius: elevation,
              offset: Offset(0, elevation / 2),
            ),
          ],
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: _layoutChildren(context, node, axis: Axis.vertical),
    ),
  );
}

/// Renders a scrollable list of children.
Widget buildScrollNode(UiRenderContext context, ZfaScrollNode node) {
  final axis = node.axis == 'horizontal' ? Axis.horizontal : Axis.vertical;
  return SingleChildScrollView(
    scrollDirection: axis,
    padding: EdgeInsets.all(node.padding ?? 0),
    child: axis == Axis.horizontal
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: _layoutChildren(context, node, axis: axis),
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: _layoutChildren(context, node, axis: axis),
          ),
  );
}

/// The visible children of [children], each rendered through the registry.
///
/// Hidden nodes are dropped before layout, so a `visibleWhen` that turns a
/// child off never leaves a dead gap behind.
List<Widget> visibleChildren(UiRenderContext context, List<UiNode> children) {
  return <Widget>[
    for (final child in children)
      if (isNodeVisible(context, child)) context.render(child),
  ];
}

List<Widget> _layoutChildren(
  UiRenderContext context,
  LayoutUiNode node, {
  required Axis axis,
}) {
  final widgets = <Widget>[];
  for (final child in node.children) {
    if (!isNodeVisible(context, child)) {
      continue;
    }
    if (widgets.isNotEmpty && node.gap != null) {
      widgets.add(
        SizedBox(
          width: axis == Axis.horizontal ? node.gap : null,
          height: axis == Axis.vertical ? node.gap : null,
        ),
      );
    }
    var widget = context.render(child);
    final flex = child is LayoutUiNode ? child.flex : null;
    if (flex != null) {
      widget = Flexible(flex: flex, child: widget);
    }
    widgets.add(widget);
  }
  return widgets;
}

Widget _padded(LayoutUiNode node, Widget child) {
  final padding = node.padding;
  if (padding == null) {
    return child;
  }
  return Padding(padding: EdgeInsets.all(padding), child: child);
}

MainAxisAlignment _mainAxisAlignment(String? value) => switch (value) {
  'end' => MainAxisAlignment.end,
  'center' => MainAxisAlignment.center,
  'spaceBetween' || 'space-between' => MainAxisAlignment.spaceBetween,
  'spaceAround' || 'space-around' => MainAxisAlignment.spaceAround,
  'spaceEvenly' || 'space-evenly' => MainAxisAlignment.spaceEvenly,
  _ => MainAxisAlignment.start,
};

CrossAxisAlignment _crossAxisAlignment(String? value) => switch (value) {
  'end' => CrossAxisAlignment.end,
  'center' => CrossAxisAlignment.center,
  'stretch' => CrossAxisAlignment.stretch,
  'baseline' => CrossAxisAlignment.baseline,
  _ => CrossAxisAlignment.start,
};

AlignmentDirectional _alignment(String? value) => switch (value) {
  'topLeft' => AlignmentDirectional.topStart,
  'topCenter' => AlignmentDirectional.topCenter,
  'topRight' => AlignmentDirectional.topEnd,
  'centerLeft' => AlignmentDirectional.centerStart,
  'centerRight' => AlignmentDirectional.centerEnd,
  'bottomLeft' => AlignmentDirectional.bottomStart,
  'bottomCenter' => AlignmentDirectional.bottomCenter,
  'bottomRight' => AlignmentDirectional.bottomEnd,
  _ => AlignmentDirectional.center,
};
