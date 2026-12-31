// The v8 native-slot renderer (ZUI-013).
//
// A slot node is the only door from wire data to native code: the registry's
// allowlist maps a slot id to a host builder, and an unregistered id renders
// the diagnosed fallback instead of mounting anything. The node's params and
// contract id reach the builder untouched, typed reads go through
// [ZfaSlotParams] so a mistyped wire value is null, never a cast error.
import 'package:flutter/widgets.dart';

import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';
import 'package:zuraffa_ui/src/registry/zfa_widget_registry.dart';

/// Registers the native-slot renderer, replacing the plain [SlotUiNode]
/// branch default.
void registerSlotNodeBuilders(ZfaWidgetRegistry registry) {
  registry.register<SlotUiNode>(buildSlotNode);
}

/// Renders [node] through [ZfaSlotNode].
Widget buildSlotNode(UiRenderContext context, SlotUiNode node) =>
    ZfaSlotNode(renderContext: context, node: node);

/// Resolves a [SlotUiNode] against the registry's native slot allowlist.
///
/// A registered slot receives this context and the typed node (its
/// `slotParams` and `contractId` included); an unregistered slot renders
/// [ZfaUnknownSlot] with everything that was requested and everything that is
/// available, so a typo in wire data is a visible diagnosis, not a crash.
class ZfaSlotNode extends StatelessWidget {
  /// Creates a slot renderer.
  const ZfaSlotNode({
    super.key,
    required this.renderContext,
    required this.node,
  });

  /// The render context carrying the registry.
  final UiRenderContext renderContext;

  /// The node being rendered.
  final SlotUiNode node;

  @override
  Widget build(BuildContext context) {
    final builder = renderContext.registry.slotBuilder(node.slotName);
    if (builder == null) {
      return ZfaUnknownSlot(
        diagnostic: ZfaSlotDiagnostic(
          slotName: node.slotName,
          contractId: node.contractId,
          availableSlots: renderContext.registry.registeredSlotNames,
          slotParams: node.slotParams,
        ),
      );
    }
    try {
      return builder(renderContext, node);
    } on Object catch (error) {
      // Contain one faulty native slot to that slot; siblings keep rendering
      // and the faulty slot shows an accessible diagnostic with its contract
      // id (#513).
      return ZfaDiagnosticFallback(
        message:
            'Slot builder for contract "${node.contractId}" '
            '(slot "${node.slotName}") threw: $error',
      );
    }
  }
}

/// Typed, non-throwing reads over a slot node's wire params.
///
/// The params are `Map<String, Object?>` decoded at the boundary, so a value
/// may still be the wrong shape for what the native builder wants. These
/// accessors answer null instead of throwing a `TypeError` out of build.
extension ZfaSlotParams on SlotUiNode {
  /// The param named [name] when it is a [String].
  String? stringParam(String name) {
    final value = slotParams?[name];
    return value is String ? value : null;
  }

  /// The param named [name] when it is numeric, as a [double].
  double? doubleParam(String name) {
    final value = slotParams?[name];
    return value is num ? value.toDouble() : null;
  }

  /// The param named [name] when it is an [int].
  int? intParam(String name) {
    final value = slotParams?[name];
    return value is int ? value : null;
  }

  /// The param named [name] when it is a [bool].
  bool? boolParam(String name) {
    final value = slotParams?[name];
    return value is bool ? value : null;
  }

  /// The param named [name] when it is a nested string-keyed map.
  Map<String, Object?>? mapParam(String name) {
    final value = slotParams?[name];
    return value is Map<String, Object?> ? value : null;
  }

  /// The param named [name] when it is a list.
  List<Object?>? listParam(String name) {
    final value = slotParams?[name];
    return value is List<Object?> ? value : null;
  }
}
