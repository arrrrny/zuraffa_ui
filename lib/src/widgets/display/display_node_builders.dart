// The v8 display renderers (ZUI-010).
//
// Every renderer reads a typed [DisplayUiNode] field through its generated
// getter: there is no property map and no reflection at render time. A leaf
// whose node carries a binding URI is wrapped in a [ZfaBoundBuilder], so a
// store patch rebuilds only that leaf and never its parent.
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_style.dart';
import 'package:zuraffa_ui/src/ast/ui_theme_tokens.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/binding/zfa_bound_builder.dart';
import 'package:zuraffa_ui/src/binding/zfa_item_scope.dart';
import 'package:zuraffa_ui/src/components/alert.dart';
import 'package:zuraffa_ui/src/components/avatar.dart';
import 'package:zuraffa_ui/src/components/badge.dart';
import 'package:zuraffa_ui/src/components/progress.dart';
import 'package:zuraffa_ui/src/components/separator.dart';
import 'package:zuraffa_ui/src/i18n/localizations_delegate.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';
import 'package:zuraffa_ui/src/registry/zfa_theme_scope.dart';
import 'package:zuraffa_ui/src/registry/zfa_widget_registry.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';
import 'package:zuraffa_ui/src/utils/lucide_icon.dart';
import 'package:zuraffa_ui/src/utils/template_span.dart';

part 'display_node_builders/text_display.part.dart';
part 'display_node_builders/media_display.part.dart';
part 'display_node_builders/price_display.part.dart';
part 'display_node_builders/data_display.part.dart';

/// Registers the six display renderers, replacing the plain [DisplayUiNode]
/// branch default.
///
/// The registry is keyed by static type, so one registration on the branch
/// class covers every display node; [buildDisplayNode] dispatches on the
/// node's variant type.
void registerDisplayNodeBuilders(ZfaWidgetRegistry registry) {
  registry.register<DisplayUiNode>(buildDisplayNode);
}

/// Renders [node] with the renderer for its variant.
///
/// Every display kind is its own type, so the switch is exhaustive without a
/// default: a new variant cannot silently fall back to text.
Widget buildDisplayNode(UiRenderContext context, DisplayUiNode node) {
  // Per reference, not per node: the host's resolver owns every scheme, and
  // without one only `local:` falls back to the document (see
  // [UiRenderContext.bindingResolverFor]). A text node can mix a `local:`
  // template span with a `store:` one, so the choice belongs to each binding.
  final resolverFor = context.bindingResolverFor;
  return switch (node) {
    ZfaTextNode() => ZfaTextDisplay(node: node, resolverFor: resolverFor),
    ZfaBadgeNode() => ZfaBadgeDisplay(node: node, resolverFor: resolverFor),
    ZfaImageNode() => ZfaImageDisplay(node: node, resolverFor: resolverFor),
    ZfaPriceTagNode() => ZfaPriceTagDisplay(
      node: node,
      resolverFor: resolverFor,
    ),
    ZfaIconNode() => ZfaIconDisplay(node: node, resolverFor: resolverFor),
    ZfaProgressNode() => ZfaProgressDisplay(
      node: node,
      resolverFor: resolverFor,
    ),
    ZfaDividerNode() => ZfaDividerDisplay(node: node),
    ZfaSpacerNode() => ZfaSpacerDisplay(node: node),
    ZfaAvatarNode() => ZfaAvatarDisplay(node: node, resolverFor: resolverFor),
    ZfaAlertNode() => ZfaAlertDisplay(node: node, resolverFor: resolverFor),
    ZfaMetricNode() => ZfaMetricDisplay(node: node, resolverFor: resolverFor),
    ZfaRatingNode() => ZfaRatingDisplay(node: node, resolverFor: resolverFor),
  };
}
