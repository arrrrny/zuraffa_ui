// The v8 interactive renderers (ZUI-011).
//
// Every renderer reads a typed [InteractiveUiNode] field through its
// generated getter: there is no property map and no reflection at render time.
// A value is addressed by its `ui:<jsonPointer>` binding and edited through
// the host's [ZfaUiStateBinder] (a [ZorphyLens] plus the root signal's patch),
// and an action is a raw wire intent template submitted through the host's
// [UiActionDispatcher] — never a closure carried by the node.
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';

import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/binding/ui_expression_evaluator.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/binding/zfa_item_scope.dart';
import 'package:zuraffa_ui/src/binding/zfa_set_state_guard.dart';
import 'package:zuraffa_ui/src/binding/zfa_two_way_binding.dart';
import 'package:zuraffa_ui/src/binding/zfa_ui_state_binder.dart';
import 'package:zuraffa_ui/src/components/button.dart';
import 'package:zuraffa_ui/src/components/input.dart';
import 'package:zuraffa_ui/src/components/progress.dart';
import 'package:zuraffa_ui/src/components/select.dart';
import 'package:zuraffa_ui/src/components/slider.dart';
import 'package:zuraffa_ui/src/components/switch.dart';
import 'package:zuraffa_ui/src/dispatch/ui_action_dispatcher.dart';
import 'package:zuraffa_ui/src/dispatch/ui_action_template.dart';
import 'package:zuraffa_ui/src/i18n/localizations_delegate.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';
import 'package:zuraffa_ui/src/registry/zfa_widget_registry.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';

part 'interactive_button_node.part.dart';
part 'interactive_input_node.part.dart';
part 'interactive_toggle_node.part.dart';
part 'interactive_select_node.part.dart';
part 'interactive_slider_node.part.dart';
part 'interactive_support.part.dart';

/// Registers the five interactive renderers, replacing the plain
/// [InteractiveUiNode] branch default.
///
/// The registry is keyed by static type, so one registration on the branch
/// class covers every interactive node; [buildInteractiveNode] dispatches on
/// [InteractiveUiNode.interactiveType].
void registerInteractiveNodeBuilders(ZfaWidgetRegistry registry) {
  registry.register<InteractiveUiNode>(buildInteractiveNode);
}

/// Renders [node] with the renderer named by its `interactiveType`.
///
/// An absent or unknown type keeps the foundation placeholder, so a minimal
/// document needs no interactive metadata at all.
Widget buildInteractiveNode(UiRenderContext context, InteractiveUiNode node) {
  return _EnabledWhen(
    context: context,
    node: node,
    builder: (buildContext, enabled) => switch (node.interactiveType) {
      'button' => ZfaButtonNode(
        node: node,
        context: context,
        enabled: enabled,
      ),
      'input' => ZfaInputNode(
        node: node,
        context: context,
        enabled: enabled,
      ),
      'toggle' => ZfaToggleNode(
        node: node,
        context: context,
        enabled: enabled,
      ),
      'select' => ZfaSelectNode(
        node: node,
        context: context,
        enabled: enabled,
      ),
      'slider' => ZfaSliderNode(
        node: node,
        context: context,
        enabled: enabled,
      ),
      _ => ZfaPlaceholderNode(node: node, enabled: enabled),
    },
  );
}
