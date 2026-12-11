import 'package:flutter/widgets.dart';

import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';
import 'package:zuraffa_ui/src/widgets/display/display_node_builders.dart';
import 'package:zuraffa_ui/src/widgets/layout/layout_node_builders.dart';
import 'package:zuraffa_ui/src/widgets/layout/responsive_scaffold_builder.dart';

/// Builds the widget for one [UiNode] of type [T].
///
/// A builder receives the typed node, never a raw property map: the sealed
/// AST is the only node authority, so every field is read through its
/// generated getter (no `dynamic` lookups at render time).
typedef ZfaNodeBuilder<T extends UiNode> =
    Widget Function(UiRenderContext context, T node);

/// Builds the native widget mounted for one registered slot.
///
/// [node] has already passed the screen boundary when the screen came in
/// through `UiScreenRenderer.fromWire`, so a slot receives exactly the
/// validated node a built-in builder receives.
typedef ZfaSlotBuilder =
    Widget Function(UiRenderContext context, SlotUiNode node);

/// Maps polymorphic [UiNode] types to their Flutter widget builders.
///
/// Resolution is two-tiered and reflection-free:
///
/// 1. an **exact** registration for the node's runtime type (how later
///    concrete renderers such as a column or a button plug in);
/// 2. the **sealed branch** registration (`LayoutUiNode`, `DisplayUiNode`,
///    `InteractiveUiNode`, `CollectionUiNode`, `SlotUiNode`), resolved by an
///    exhaustive `switch`, so a new subtype always has a safe parent default.
///
/// Native slots are a separate allowlist: [registerSlot] is the only way a
/// native widget (a WebView, a platform view) becomes reachable from wire
/// data. A slot is resolved by its registered id, never by a class name, an
/// import URI or reflection, and an unknown slot renders a diagnosed
/// fallback instead of crashing.
final class ZfaWidgetRegistry {
  /// Creates an empty registry.
  ZfaWidgetRegistry();

  /// Creates the registry the root renderer uses: every built-in AST branch
  /// has a default builder, and every typed layout variant has its exact
  /// renderer (ZUI-009).
  ///
  /// The branch defaults are deliberately plain (a column, a text, a slot
  /// lookup): the concrete per-component renderers are registered by the
  /// issues that own them, through [register], without touching this class.
  factory ZfaWidgetRegistry.defaultRegistry() {
    final registry = ZfaWidgetRegistry()
      ..register<LayoutUiNode>(buildLayoutNode)
      ..register<ZfaColumnNode>(buildColumnNode)
      ..register<ZfaRowNode>(buildRowNode)
      ..register<ZfaStackNode>(buildStackNode)
      ..register<ZfaGridNode>(buildGridNode)
      ..register<ZfaCardNode>(buildCardNode)
      ..register<ZfaScrollNode>(buildScrollNode)
      ..register<ZfaResponsiveScaffoldNode>(buildResponsiveScaffoldNode)
      ..register<DisplayUiNode>(_display)
      ..register<InteractiveUiNode>(_interactive)
      ..register<CollectionUiNode>(_collection)
      ..register<SlotUiNode>(_slot);
    registerDisplayNodeBuilders(registry);
    return registry;
  }

  final Map<Type, Widget Function(UiRenderContext, UiNode)> _builders =
      <Type, Widget Function(UiRenderContext, UiNode)>{};
  final Map<String, ZfaSlotBuilder> _slots = <String, ZfaSlotBuilder>{};

  /// The node types with a registration, in registration order.
  ///
  /// This lists every key in [_builders], including the sealed branch
  /// defaults installed by [ZfaWidgetRegistry.defaultRegistry] — not only
  /// concrete node renderers.
  List<Type> get registeredNodeTypes => List<Type>.unmodifiable(_builders.keys);

  /// The registered native slot ids, in registration order.
  List<String> get registeredSlotNames =>
      List<String>.unmodifiable(_slots.keys);

  /// Registers [builder] for [T], replacing any previous registration.
  ///
  /// Registration is keyed by the **static** type argument [T], not by the
  /// runtime type of the node handed to [build]: [T] must be a sealed branch
  /// ([LayoutUiNode], [DisplayUiNode], [InteractiveUiNode],
  /// [CollectionUiNode], [SlotUiNode]) or a node's exact concrete type.
  /// Registering a broader supertype such as [UiNode] never resolves, because
  /// no node's runtime type is that supertype and no branch looks it up.
  ///
  /// Last-write-wins mirrors the kernel's `ZfaTypeRegistry`: a host or a
  /// test can swap one renderer without rebuilding the registry.
  void register<T extends UiNode>(ZfaNodeBuilder<T> builder) {
    _builders[T] = (context, node) => builder(context, node as T);
  }

  /// Registers [builder] under [slotId] in the native slot allowlist.
  ///
  /// Throws an [ArgumentError] for an empty or already registered
  /// [slotId] — the allowlist has no shadowing entry.
  void registerSlot(String slotId, ZfaSlotBuilder builder) {
    if (slotId.isEmpty) {
      throw ArgumentError.value(slotId, 'slotId', 'must not be empty');
    }
    if (_slots.containsKey(slotId)) {
      throw ArgumentError('a builder is already registered for slot "$slotId"');
    }
    _slots[slotId] = builder;
  }

  /// The builder registered for [slotId], or `null` when the slot is not
  /// allowlisted.
  ZfaSlotBuilder? slotBuilder(String slotId) => _slots[slotId];

  /// Renders [node], wrapped in a [ZfaContractMarker] carrying its contract
  /// id.
  ///
  /// Only the node's widget and marker are produced here: [UiNode.visibleWhen]
  /// and [UiNode.style] are not evaluated in this layer (the expression and
  /// presentation layer, ZUI-006, owns them), so every node passed to [build]
  /// renders.
  ///
  /// Never throws for an unregistered node: an unknown type renders a
  /// [ZfaUnknownNode] diagnostic.
  Widget build(UiRenderContext context, UiNode node) {
    final builder = _resolve(node);
    final rendered = builder == null
        ? ZfaUnknownNode(
            node: node,
            availableTypes: registeredNodeTypes,
          )
        : builder(context, node);
    return ZfaContractMarker(contractId: node.contractId, child: rendered);
  }

  Widget Function(UiRenderContext, UiNode)? _resolve(UiNode node) {
    final exact = _builders[node.runtimeType];
    if (exact != null) return exact;
    return switch (node) {
      LayoutUiNode() => _builders[LayoutUiNode],
      DisplayUiNode() => _builders[DisplayUiNode],
      InteractiveUiNode() => _builders[InteractiveUiNode],
      CollectionUiNode() => _builders[CollectionUiNode],
      SlotUiNode() => _builders[SlotUiNode],
    };
  }

  static Widget _display(UiRenderContext context, DisplayUiNode node) {
    return Text(node.text ?? '');
  }

  static Widget _interactive(
    UiRenderContext context,
    InteractiveUiNode node,
  ) {
    // No concrete interactive renderer exists yet (ZUI-011 owns them), and
    // the node carries no action or content of its own. The placeholder is
    // honest about the enabled state and keeps `enabledWhen` evaluation
    // (ZUI-006) out of this layer.
    return Semantics(
      enabled: node.enabled,
      child: Text('[interactive: ${node.contractId}]'),
    );
  }

  static Widget _collection(UiRenderContext context, CollectionUiNode node) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      // Same unbounded-width hazard as `_layout`: never `stretch` here.
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final item in node.items) context.render(item),
      ],
    );
  }

  static Widget _slot(UiRenderContext context, SlotUiNode node) {
    final builder = context.registry.slotBuilder(node.slotName);
    if (builder == null) {
      return ZfaUnknownSlot(
        diagnostic: ZfaSlotDiagnostic(
          slotName: node.slotName,
          contractId: node.contractId,
          availableSlots: context.registry.registeredSlotNames,
        ),
      );
    }
    return builder(context, node);
  }
}

/// The structured diagnostic of an unresolved native slot.
@immutable
final class ZfaSlotDiagnostic {
  /// Creates a diagnostic for [slotName] requested by [contractId].
  const ZfaSlotDiagnostic({
    required this.slotName,
    required this.contractId,
    this.availableSlots = const <String>[],
  });

  /// The slot id the node asked for.
  final String slotName;

  /// The contract id of the node that asked for the slot.
  final String contractId;

  /// The slot ids the registry currently allowlists.
  final List<String> availableSlots;

  /// A one-line human-readable explanation.
  String get message {
    final registered = availableSlots.isEmpty
        ? 'no slots are registered'
        : 'registered slots: ${availableSlots.join(', ')}';
    return 'Unknown native slot "$slotName" for contract "$contractId" — '
        '$registered.';
  }

  /// The diagnostic as structured, loggable data.
  Map<String, Object?> toJson() => <String, Object?>{
    'kind': 'unknown-slot',
    'slotName': slotName,
    'contractId': contractId,
    'availableSlots': availableSlots,
  };
}

/// The accessible fallback an unresolved native slot renders.
///
/// It never throws and never mounts an unregistered widget: the slot
/// allowlist is the only door to native code.
class ZfaUnknownSlot extends StatelessWidget {
  /// Creates a fallback from [diagnostic].
  const ZfaUnknownSlot({super.key, required this.diagnostic});

  /// What was requested and what is available.
  final ZfaSlotDiagnostic diagnostic;

  @override
  Widget build(BuildContext context) =>
      _ZfaDiagnosticFallback(message: diagnostic.message);
}

/// The accessible fallback an unregistered [UiNode] type renders.
class ZfaUnknownNode extends StatelessWidget {
  /// Creates a fallback for [node].
  const ZfaUnknownNode({
    super.key,
    required this.node,
    this.availableTypes = const <Type>[],
  });

  /// The node no builder could render.
  final UiNode node;

  /// The node types the registry did have registered.
  final List<Type> availableTypes;

  /// A one-line human-readable explanation.
  String get message {
    final registered = availableTypes.isEmpty
        ? 'no node builders are registered'
        : 'registered types: ${availableTypes.join(', ')}';
    return 'Unknown UiNode type "${node.runtimeType}" for contract '
        '"${node.contractId}" — $registered.';
  }

  @override
  Widget build(BuildContext context) =>
      _ZfaDiagnosticFallback(message: message);
}

/// The one accessible fallback both unknown-node and unknown-slot diagnostics
/// render, so style and accessibility fixes land in a single place.
class _ZfaDiagnosticFallback extends StatelessWidget {
  const _ZfaDiagnosticFallback({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: message,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Text(message, maxLines: 3, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}
