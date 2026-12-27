part of '../zfa_xray_tree.dart';

/// Whether the X-Ray surface is compiled into this build.
///
/// `kReleaseMode` is a const, so a caller's `if (zfaXrayEnabledInThisBuild)`
/// branch is eliminated (with everything it references) by a release build.
bool get zfaXrayEnabledInThisBuild => !kReleaseMode;

/// The build mode the X-Ray surface is gated on.
enum ZfaXrayBuildMode {
  /// `kDebugMode`: the full inspector surface.
  debug,

  /// `kProfileMode`: the surface is available, with profile observability.
  profile,

  /// `kReleaseMode`: no payload is produced and nothing is retained.
  release;

  /// The mode this process was compiled in.
  static ZfaXrayBuildMode get current {
    if (kReleaseMode) return ZfaXrayBuildMode.release;
    if (kProfileMode) return ZfaXrayBuildMode.profile;
    return ZfaXrayBuildMode.debug;
  }

  /// Whether the X-Ray surface is available in this mode.
  bool get isEnabled => this != ZfaXrayBuildMode.release;
}

/// Everything a capture needs besides the node tree itself.
@immutable
final class ZfaXrayCaptureContext {
  /// Creates a capture context.
  ///
  /// [locale] is the active locale's language tag (`en`, `ar`, …);
  /// [textDirection] the ambient direction; [isVisible] the visibility
  /// evaluator (the render context's `isNodeVisible` when the capture has
  /// one), which defaults to
  /// "a node with no `visibleWhen` expression is visible".
  const ZfaXrayCaptureContext({
    this.locale = 'und',
    this.textDirection,
    this.isVisible,
    this.resolver,
    this.resolverFor,
    ZfaXrayBuildMode? mode,
  }) : _mode = mode;

  /// The active locale's language tag.
  final String locale;

  /// The ambient text direction, when the capture knows it.
  final TextDirection? textDirection;

  /// Whether a node is rendered, when the capture can evaluate it.
  final bool Function(UiNode node)? isVisible;

  /// Resolves a bound node's `bind` to its current value, when the capture
  /// can (issue #1242: the xray tree/query must show the resolved text of a
  /// bound metric node, not the empty static text).
  ///
  /// When `null`, bound nodes keep their static `text`/`value` and
  /// `resolvedText` stays `null`, exactly as before — the renderer passes the
  /// live resolver so the surface's own capture resolves bindings.
  final ZfaBindingResolver? resolver;

  /// Per-binding-scheme resolver override, consulted before [resolver]
  /// (issue #429: the renderer routes `local:` to the document-scoped fallback
  /// and every other scheme to a host resolver through this hook, so a host
  /// resolver that does not own `document.initialLocalParams` still lets
  /// `local:` bindings resolve). `null` means "use [resolver] for every
  /// binding", which keeps this constructor backward-compatible.
  final ZfaBindingResolver? Function(String reference)? resolverFor;

  final ZfaXrayBuildMode? _mode;

  /// The build mode this capture runs under.
  ZfaXrayBuildMode get mode => _mode ?? ZfaXrayBuildMode.current;

  /// Whether [node] is rendered.
  bool isNodeVisible(UiNode node) =>
      isVisible?.call(node) ??
      (node.visibleWhen == null || node.visibleWhen!.isEmpty);
}

/// A captured node's on-screen rectangle, in logical pixels.
///
/// Coordinates are global to the view (`RenderBox.localToGlobal`), so two
/// nodes' rectangles are directly comparable and an E2E driver can tap
/// [center] without knowing the widget that painted the node.
@immutable
final class ZfaXrayBounds {
  /// Creates a bounds rectangle.
  const ZfaXrayBounds({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });

  /// The left edge.
  final double x;

  /// The top edge.
  final double y;

  /// The rectangle's width.
  final double width;

  /// The rectangle's height.
  final double height;

  /// The point a tap or drag starts from.
  Offset get center => Offset(x + width / 2, y + height / 2);

  /// The deterministic JSON form.
  Map<String, Object?> debugJson() => <String, Object?>{
    'x': x,
    'y': y,
    'width': width,
    'height': height,
  };

  @override
  bool operator ==(Object other) =>
      other is ZfaXrayBounds &&
      other.x == x &&
      other.y == y &&
      other.width == width &&
      other.height == height;

  @override
  int get hashCode => Object.hash(x, y, width, height);

  @override
  String toString() => 'ZfaXrayBounds($x, $y, $width, $height)';
}

/// One captured node: its identity, the metadata an E2E assertion reads, and
/// its ordered children.
@immutable
final class ZfaXrayNodeSnapshot {
  /// Creates a node snapshot.
  ZfaXrayNodeSnapshot({
    required this.contractId,
    required this.nodeType,
    required this.visible,
    required this.enabled,
    required this.locale,
    required this.textDirection,
    this.semanticsLabel,
    this.text,
    this.value,
    this.resolvedText,
    this.resolvedValue,
    this.visibleWhen,
    this.slotName,
    this.slotParams,
    this.templateContractId,
    this.rowKey,
    this.bounds,
    this.hitTestable = false,
    this.scrollable = false,
    this.layer = 'root',
    List<String> interactiveActions = const [],
    List<ZfaXrayNodeSnapshot> children = const [],
  }) : interactiveActions = List.unmodifiable(interactiveActions),
       children = List.unmodifiable(children);

  /// The node's stable component-contract identity.
  final String contractId;

  /// The node's runtime type name.
  final String nodeType;

  /// The node's accessibility label, when it has one.
  final String? semanticsLabel;

  /// The node's literal display text, when it has one.
  final String? text;

  /// The node's value-bearing prop (a template, a binding URI, a number).
  final Object? value;

  /// The text actually displayed under this node, read from the live element
  /// tree, when the capture had one.
  ///
  /// Unlike [text] (the literal prop) and [value] (the raw template or binding
  /// URI), this is the rendered result: `${item.price}` resolved to `19.90`,
  /// a bound store value, an editable field's current content.
  final String? resolvedText;

  /// The current value of the field under this node, when it has one.
  final Object? resolvedValue;

  /// Whether the node is rendered.
  final bool visible;

  /// The node's `visibleWhen` expression, when it carries one.
  final String? visibleWhen;

  /// Whether the node accepts interaction (true for non-interactive nodes).
  final bool enabled;

  /// Whether a hit test at the node's center reaches it.
  final bool hitTestable;

  /// Whether the node's subtree contains (or sits inside) a scrollable.
  final bool scrollable;

  /// Where the node lives: `root` for the base surface, `overlay` for a
  /// dialog, sheet, dropdown or any other pushed overlay entry.
  final String layer;

  /// The actions the node supports, e.g. `tap`, `enterText`, `toggle`.
  final List<String> interactiveActions;

  /// The native slot id, for a [SlotUiNode].
  final String? slotName;

  /// The native slot params, canonicalized (sorted keys), for a [SlotUiNode].
  final Map<String, Object?>? slotParams;

  /// The collection template id a row-scoped node was instantiated from.
  final String? templateContractId;

  /// The row's principal key, for a row-scoped node.
  final String? rowKey;

  /// The node's on-screen rectangle, when the capture had a render box.
  final ZfaXrayBounds? bounds;

  /// The active locale's language tag.
  final String locale;

  /// The ambient text direction: `ltr`, `rtl` or `unknown`.
  final String textDirection;

  /// The node's ordered children.
  final List<ZfaXrayNodeSnapshot> children;

  /// Every field except [children], in a stable order.
  ///
  /// This is what the diff compares: a change to a child is reported on the
  /// child, never as a whole-subtree change of its parent.
  Map<String, Object?> get fields => <String, Object?>{
    'contractId': contractId,
    'nodeType': nodeType,
    'semanticsLabel': semanticsLabel,
    'text': text,
    'value': value,
    'resolvedText': resolvedText,
    'resolvedValue': resolvedValue,
    'visible': visible,
    'visibleWhen': visibleWhen,
    'enabled': enabled,
    'hitTestable': hitTestable,
    'scrollable': scrollable,
    'layer': layer,
    'interactiveActions': interactiveActions,
    'templateContractId': templateContractId,
    'rowKey': rowKey,
    'bounds': bounds?.debugJson(),
    'slot': slotName == null
        ? null
        : <String, Object?>{
            'name': slotName,
            'params': slotParams ?? const <String, Object?>{},
          },
    'locale': locale,
    'textDirection': textDirection,
  };

  /// The deterministic JSON form of this node and its subtree.
  ///
  /// `id`/`name` mirror `contractId`/`nodeType`: that pair is the shape the
  /// X-Ray MCP bridge (`zuraffa_codegen` `XrayTreeNode`) consumes, so one
  /// payload serves both the rich E2E assertions and the bridge.
  Map<String, Object?> debugJson() => <String, Object?>{
    'id': contractId,
    'name': nodeType,
    ...fields,
    'children': <Object?>[for (final child in children) child.debugJson()],
  };

  /// Deprecated alias for [debugJson], the dev.51 name of this serializer.
  ///
  /// Kept as a forwarding alias so a consumer written against 8.0.0-dev.51
  /// keeps compiling (issue #262); it will be removed in a later major.
  @Deprecated('Use debugJson() instead')
  Map<String, Object?> toJson() => debugJson();
}

/// A captured node's place in the tree: its parent's occurrence key (`null`
/// for the root) and its index among that parent's children.
@immutable
final class _NodePosition {
  const _NodePosition(this.parent, this.index);

  final String? parent;
  final int index;
}
