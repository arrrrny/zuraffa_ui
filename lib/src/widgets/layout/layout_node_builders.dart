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

/// Whether [node] should render, evaluating its `visibleWhen` expression.
///
/// A node with no expression is visible. `ui:` references resolve through the
/// host's [UiRenderContext.uiState] lenses (falling back to the document's
/// local parameters), every other reference through the context's
/// [UiRenderContext.bindingResolver]; a malformed or unsatisfiable expression
/// fails closed (hidden), matching the expression evaluator's contract.
///
/// Bound signals live for the evaluation only and are disposed before this
/// returns: it runs for every node on every rebuild, so a retained binding
/// would leak one effect per frame.
bool isNodeVisible(UiRenderContext context, UiNode node) {
  final source = node.visibleWhen;
  if (source == null || source.isEmpty) {
    return true;
  }
  final resolver = context.bindingResolver;
  final minted = <ZfaBoundSignal>[];
  try {
    final expression = UiExpressionEvaluator(
      owner: node,
      resolve: (reference) {
        if (reference.startsWith('ui:')) {
          final pointer = reference.substring(3);
          final uiState = context.uiState;
          if (uiState != null) return uiState.read(pointer);
          return _readJsonPointer(context.localParams, pointer);
        }
        final bound = resolver.bind(reference);
        minted.add(bound);
        return bound.value;
      },
    ).compile(source);
    return expression.value.value;
  } finally {
    for (final bound in minted) {
      bound.dispose();
    }
  }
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
      textBaseline: _textBaseline(node.crossAxisAlignment),
      children: layoutChildren(context, node, axis: Axis.vertical),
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
      textBaseline: _textBaseline(node.crossAxisAlignment),
      children: layoutChildren(context, node, axis: Axis.horizontal),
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
    mainAxisSpacing: _nonNegative(node.mainAxisSpacing),
    crossAxisSpacing: _nonNegative(node.crossAxisSpacing),
    childAspectRatio: _positive(node.childAspectRatio),
    padding: EdgeInsets.all(_nonNegative(node.padding)),
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    children: visibleChildren(context, node.children),
  );
}

/// Renders a themed card surface.
Widget buildCardNode(UiRenderContext context, ZfaCardNode node) {
  final elevation = node.elevation;
  final shadowBlur = elevation == null ? null : _nonNegative(elevation);
  return ShadCard(
    padding: EdgeInsets.all(_nonNegative(node.padding, fallback: 16)),
    shadows: shadowBlur == null
        ? null
        : <BoxShadow>[
            BoxShadow(
              color: const Color(0x1F000000),
              blurRadius: shadowBlur,
              offset: Offset(0, shadowBlur / 2),
            ),
          ],
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: layoutChildren(
        context,
        node,
        axis: Axis.vertical,
        canFlex: false,
      ),
    ),
  );
}

/// Renders a scrollable list of children.
Widget buildScrollNode(UiRenderContext context, ZfaScrollNode node) {
  final axis = node.axis == 'horizontal' ? Axis.horizontal : Axis.vertical;
  return SingleChildScrollView(
    scrollDirection: axis,
    padding: EdgeInsets.all(_nonNegative(node.padding)),
    // A scroll view gives its child an unbounded main axis, where a
    // [Flexible] asserts; flex has no meaning here.
    child: axis == Axis.horizontal
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: layoutChildren(
              context,
              node,
              axis: axis,
              canFlex: false,
            ),
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: layoutChildren(
              context,
              node,
              axis: axis,
              canFlex: false,
            ),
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

/// The visible children of [node], spaced by [LayoutUiNode.gap].
///
/// [canFlex] is false where the surrounding layout cannot honour a flex
/// factor: a [Flexible] under an unbounded main axis (a scroll view) asserts,
/// and a card's inner column is not a declared flex parent.
List<Widget> layoutChildren(
  UiRenderContext context,
  LayoutUiNode node, {
  required Axis axis,
  bool canFlex = true,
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
    final flex = canFlex && child is LayoutUiNode ? child.flex : null;
    if (flex != null && flex > 0) {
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
  return Padding(padding: EdgeInsets.all(_nonNegative(padding)), child: child);
}

/// A wire number Flutter asserts non-negative on (spacings, paddings).
double _nonNegative(double? value, {double fallback = 0}) =>
    value == null || value < 0 ? fallback : value;

/// A wire number Flutter asserts strictly positive on (aspect ratios).
double _positive(double? value, {double fallback = 1}) =>
    value == null || value <= 0 ? fallback : value;

TextBaseline? _textBaseline(String? value) =>
    value == 'baseline' ? TextBaseline.alphabetic : null;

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
