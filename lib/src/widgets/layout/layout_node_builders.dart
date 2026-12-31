// ZUI-009: Flutter renderers for the typed `$LayoutUiNode` variants.
//
// Every builder reads the generated AST getters (no dynamic property maps) and
// recurses through [UiRenderContext.render], so nested nodes keep the same
// contract-id markers, boundary guarantees and registry resolution.
import 'dart:async';

import 'package:flutter/widgets.dart';

import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_style.dart';
import 'package:zuraffa_ui/src/ast/ui_theme_tokens.dart';
import 'package:zuraffa_ui/src/ast/zfa_breakpoint.dart';
import 'package:zuraffa_ui/src/binding/zfa_item_scope.dart';
import 'package:zuraffa_ui/src/components/accordion.dart';
import 'package:zuraffa_ui/src/components/card.dart';
import 'package:zuraffa_ui/src/components/tabs.dart';
import 'package:zuraffa_ui/src/dispatch/ui_action_template.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';
import 'package:zuraffa_ui/src/widgets/layout/responsive_scaffold_builder.dart';

/// Whether [node] should render, evaluating its `visibleWhen` expression.
///
/// A node with no expression is visible. `ui:` references resolve through the
/// host's [UiRenderContext.uiState] lenses (falling back to the document's
/// local parameters), every other reference through the context's
/// [UiRenderContext.bindingResolver]; a malformed or unsatisfiable expression
/// fails closed (hidden), matching the expression evaluator's contract.
///
/// The compiled expression and the signals it minted are cached on [context]
/// (one per node, not one per frame) and released when the context is
/// disposed; see [UiRenderContext.isNodeVisible].
bool isNodeVisible(UiRenderContext context, UiNode node) =>
    context.isNodeVisible(node);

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
    ZfaWrapNode() => buildWrapNode(context, node),
    ZfaTabsNode() => buildTabsNode(context, node),
    ZfaAccordionNode() => buildAccordionNode(context, node),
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
///
/// Children are built on demand through [GridView.builder], so a grid inside
/// a bounded viewport only mounts the cells that are visible. An unbounded
/// parent (an SDUI column) keeps the shrink-wrapped fallback: sizing the grid
/// to its content necessarily lays out every child.
Widget buildGridNode(UiRenderContext context, ZfaGridNode node) {
  final requested = node.crossAxisCount ?? 2;
  final crossAxisCount = requested < 1 ? 1 : requested;
  final children = <UiNode>[
    for (final child in node.children)
      if (isNodeVisible(context, child)) child,
  ];
  return LayoutBuilder(
    builder: (layoutContext, constraints) {
      final bounded = constraints.maxHeight.isFinite;
      return GridView.builder(
        shrinkWrap: !bounded,
        physics: bounded ? null : const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.all(_nonNegative(node.padding)),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: _nonNegative(node.mainAxisSpacing),
          crossAxisSpacing: _nonNegative(node.crossAxisSpacing),
          childAspectRatio: _positive(node.childAspectRatio),
        ),
        itemCount: children.length,
        itemBuilder: (itemContext, index) => context.render(children[index]),
      );
    },
  );
}

/// Renders a themed card surface.
///
/// A card carrying [ZfaCardNode.onTapIntent] is a whole-surface tap target:
/// the intent dispatches through the host's action dispatcher exactly like an
/// interactive node's, so a clickable card needs no wrapper button.
Widget buildCardNode(UiRenderContext context, ZfaCardNode node) {
  final elevation = node.elevation;
  final shadowBlur = elevation == null ? null : _nonNegative(elevation);
  final card = ShadCard(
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
  return _tappable(context, node, node.onTapIntent, card);
}

/// Wraps [child] in a tap target when [intent] has a dispatcher to run it.
///
/// The action context mirrors an interactive node's: the current `ui:` state
/// snapshot, the document's local parameters and the enclosing item row.
Widget _tappable(
  UiRenderContext context,
  UiNode node,
  Map<String, Object?>? intent,
  Widget child,
) {
  if (intent == null) return child;
  return _TappableNode(
    context: context,
    node: node,
    intent: intent,
    child: child,
  );
}

/// The gesture surface of a clickable node: it dispatches the node's intent
/// through the host's action dispatcher, exactly like an interactive node.
class _TappableNode extends StatelessWidget {
  const _TappableNode({
    required this.context,
    required this.node,
    required this.intent,
    required this.child,
  });

  final UiRenderContext context;
  final UiNode node;
  final Map<String, Object?> intent;
  final Widget child;

  Future<void> _dispatch(BuildContext buildContext) async {
    final actions = context.actions;
    if (actions == null) return;
    await actions.dispatch(
      intent,
      context: UiActionContext(
        ui: context.uiState?.snapshot() ?? const <String, Object?>{},
        param: context.localParams,
        item: ZfaItemScope.itemOf(buildContext),
      ),
      sourceContractId: node.contractId,
      navigation: context.navigation,
    );
  }

  @override
  Widget build(BuildContext buildContext) {
    if (context.actions == null) return child;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => unawaited(_dispatch(buildContext)),
        child: child,
      ),
    );
  }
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

/// Renders a wrapping run layout.
Widget buildWrapNode(UiRenderContext context, ZfaWrapNode node) {
  return _padded(
    node,
    Wrap(
      alignment: _wrapAlignment(node.alignment),
      crossAxisAlignment: _wrapCrossAlignment(node.crossAxisAlignment),
      spacing: _nonNegative(node.spacing),
      runSpacing: _nonNegative(node.runSpacing),
      children: visibleChildren(context, node.children),
    ),
  );
}

/// Renders a tabbed layout: [ZfaTabsNode.children] are the panels and
/// [ZfaTabsNode.labels] their titles.
Widget buildTabsNode(UiRenderContext context, ZfaTabsNode node) =>
    _padded(node, _ZfaTabsLayout(context: context, node: node));

/// Renders a collapsible accordion: [ZfaAccordionNode.children] are the
/// panels and [ZfaAccordionNode.labels] their headers.
Widget buildAccordionNode(UiRenderContext context, ZfaAccordionNode node) {
  final labels = node.labels;
  final visible = <(int, UiNode)>[
    for (var index = 0; index < node.children.length; index++)
      if (isNodeVisible(context, node.children[index]))
        (index, node.children[index]),
  ];
  final items = <Widget>[
    for (final (index, child) in visible)
      ShadAccordionItem<int>(
        value: index,
        title: Text(_labelAt(labels, index, child)),
        child: context.render(child),
      ),
  ];
  final initialOpen = node.initialOpen ?? const <int>[];
  // Key on (contractId, allowMultiple, initialOpen) so a live patch that
  // changes initialOpen remounts the accordion with the new initial panels,
  // while an unchanged rebuild keeps the same key and preserves user toggles.
  final accordionKey = ValueKey<Object>((
    node.contractId,
    node.allowMultiple ?? false,
    Object.hashAll(initialOpen),
  ));
  final Widget accordion = node.allowMultiple ?? false
      ? ShadAccordion<int>.multiple(
          key: accordionKey,
          initialValue: initialOpen,
          children: items,
        )
      : ShadAccordion<int>(
          key: accordionKey,
          initialValue: initialOpen.isEmpty ? null : initialOpen.first,
          children: items,
        );
  return _padded(node, accordion);
}

/// The title of the child at [index]: its label entry, or its contract id.
String _labelAt(List<String>? labels, int index, UiNode child) =>
    labels != null && index < labels.length && labels[index].isNotEmpty
    ? labels[index]
    : child.contractId;

/// The stateful [ShadTabs] host: the selected index is widget state, so a
/// parent rebuild never snaps a user's selection back to the initial one.
class _ZfaTabsLayout extends StatefulWidget {
  const _ZfaTabsLayout({required this.context, required this.node});

  /// The render context handed to every panel.
  final UiRenderContext context;

  /// The tabbed layout node.
  final ZfaTabsNode node;

  @override
  State<_ZfaTabsLayout> createState() => _ZfaTabsLayoutState();
}

class _ZfaTabsLayoutState extends State<_ZfaTabsLayout> {
  late final ShadTabsController<int> _controller;
  bool _fallbackScheduled = false;

  List<(int, UiNode)> get _panels => <(int, UiNode)>[
    for (var index = 0; index < widget.node.children.length; index++)
      if (isNodeVisible(widget.context, widget.node.children[index]))
        (index, widget.node.children[index]),
  ];

  /// Whether [panels] has no panel matching the current selection.
  bool _selectionIsStale(List<(int, UiNode)> panels) =>
      panels.isNotEmpty &&
      !panels.any((panel) => panel.$1 == _controller.selected);

  /// Schedules one guarded fallback that selects the first remaining visible
  /// tab after the current frame. The controller is never mutated during
  /// [build]: the fallback runs after frame completion through
  /// [ShadTabsController.select], so listeners are notified and no
  /// build-purity violation occurs. Re-reading [List]_panels at fire time
  /// keeps the choice correct if visibility changed again meanwhile.
  void _scheduleSelectionFallback() {
    if (_fallbackScheduled) return;
    final panels = _panels;
    if (!_selectionIsStale(panels)) return;
    _fallbackScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fallbackScheduled = false;
      if (!mounted) return;
      final fresh = _panels;
      if (!_selectionIsStale(fresh)) return;
      _controller.select(fresh.first.$1);
    });
  }

  @override
  void initState() {
    super.initState();
    _controller = ShadTabsController<int>(
      value: widget.node.initialIndex ?? 0,
    );
  }

  @override
  void didUpdateWidget(covariant _ZfaTabsLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reconcile before build when the node updates and the selected panel is
    // gone; the guarded post-frame applies it outside build().
    _scheduleSelectionFallback();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final labels = widget.node.labels;
    final panels = _panels;
    // Zero controller mutations here: a stale selection is fixed by the
    // guarded post-frame scheduled above (and re-checked each build), so
    // build() stays pure and listeners still learn about the change.
    _scheduleSelectionFallback();
    return ShadTabs<int>(
      controller: _controller,
      tabs: <ShadTab<int>>[
        for (final (index, child) in panels)
          ShadTab<int>(
            value: index,
            content: widget.context.render(child),
            child: Text(_labelAt(labels, index, child)),
          ),
      ],
    );
  }
}

/// The visible children of [children], each rendered through the registry.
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
///
/// A child's flex factor comes from its own [LayoutUiNode.flex] field, or for
/// any node from `UiStyle.flex` on its [UiNode.style] (so a text or progress
/// leaf flexes without a wrapper column).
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
    final explicitFlex = child is LayoutUiNode ? child.flex : null;
    final style = child.style;
    if (canFlex &&
        (explicitFlex != null ||
            style?.flex != null ||
            style?.breakpoints != null)) {
      widget = _FlexibleForStyle(
        explicitFlex: explicitFlex,
        style: style,
        child: widget,
      );
    }
    widgets.add(widget);
  }
  return widgets;
}

/// Applies a layout child's effective flex factor at build time.
///
/// The factor comes from the node's own [LayoutUiNode.flex] or from
/// `UiStyle.flex`, and the style's per-breakpoint overrides can change it, so
/// it is only fully known with a [BuildContext] (the breakpoint reads the
/// ambient [MediaQuery]). Returning the [Flexible] from a stateless wrapper is
/// parent-data-valid: no render object sits between it and the enclosing
/// [Flex].
class _FlexibleForStyle extends StatelessWidget {
  const _FlexibleForStyle({
    required this.style,
    required this.explicitFlex,
    required this.child,
  });

  final UiStyle? style;
  final int? explicitFlex;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    var flex = explicitFlex;
    final style = this.style;
    if (flex == null && style != null) {
      final media = MediaQuery.maybeOf(context);
      final effective = media == null
          ? style
          : style.forBreakpoint(ZfaBreakpoint.fromWidth(media.size.width));
      flex = ZfaResolvedStyle.fromLayout(effective).flex;
    }
    if (flex == null || flex <= 0) return child;
    return Flexible(flex: flex, child: child);
  }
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

WrapAlignment _wrapAlignment(String? value) => switch (value) {
  'center' => WrapAlignment.center,
  'end' => WrapAlignment.end,
  'spaceBetween' || 'space-between' => WrapAlignment.spaceBetween,
  'spaceAround' || 'space-around' => WrapAlignment.spaceAround,
  'spaceEvenly' || 'space-evenly' => WrapAlignment.spaceEvenly,
  _ => WrapAlignment.start,
};

WrapCrossAlignment _wrapCrossAlignment(String? value) => switch (value) {
  'center' => WrapCrossAlignment.center,
  'end' => WrapCrossAlignment.end,
  _ => WrapCrossAlignment.start,
};
