// ZUI-009: the responsive scaffold layout variant.
//
// One node, two shells: compact widths get a bottom navigation slot, medium
// and expanded widths get a navigation rail beside the body. The breakpoint
// contract is [ZfaBreakpoint]'s (compact < 600dp, medium 600-840dp, expanded
// > 840dp) so the renderer and the style resolver agree on the bucket.
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Scaffold;

import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/zfa_breakpoint.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';
import 'package:zuraffa_ui/src/widgets/layout/layout_node_builders.dart';

/// Width of the navigation rail on medium/expanded layouts.
const double zfaNavigationRailWidth = 96;

/// Renders a [ZfaResponsiveScaffoldNode].
///
/// Slots render only when visible: a slot with `visibleWhen` false is dropped
/// exactly like a hidden layout child, never mounted as an empty box.
Widget buildResponsiveScaffoldNode(
  UiRenderContext context,
  ZfaResponsiveScaffoldNode node,
) {
  return LayoutBuilder(
    builder: (_, constraints) {
      final compact =
          ZfaBreakpoint.fromWidth(constraints.maxWidth) ==
          ZfaBreakpoint.compact;

      final appBar = _slot(context, node.appBar);
      final bodySlot = _slot(context, node.body);
      final bottomBar = _slot(context, node.bottomBar);
      final drawer = _slot(context, node.drawer);
      // The rail is discarded on compact widths, so it is only built there.
      final rail = compact ? null : _slot(context, node.rail);

      final body =
          bodySlot ??
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: layoutChildren(context, node, axis: Axis.vertical),
          );

      final content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ?appBar,
          Expanded(
            child: compact
                ? body
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      if (rail != null)
                        Semantics(
                          container: true,
                          label: 'Navigation rail',
                          child: SizedBox(
                            width: zfaNavigationRailWidth,
                            child: SingleChildScrollView(child: rail),
                          ),
                        ),
                      Expanded(child: body),
                    ],
                  ),
          ),
          if (bottomBar != null && (compact || rail == null))
            Semantics(
              container: true,
              label: 'Bottom navigation',
              child: bottomBar,
            ),
        ],
      );

      final padding = node.padding;
      return Scaffold(
        drawer: drawer,
        body: SafeArea(
          child: padding == null
              ? content
              : Padding(
                  padding: EdgeInsets.all(padding < 0 ? 0 : padding),
                  child: content,
                ),
        ),
      );
    },
  );
}

Widget? _slot(UiRenderContext context, UiNode? node) {
  if (node == null || !isNodeVisible(context, node)) {
    return null;
  }
  return context.render(node);
}
