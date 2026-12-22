/// The debug/profile-only UiNode X-Ray tree serializer and structural diff.
///
/// X-Ray answers "what is the app rendering right now?", and the follow-up
/// "what changed between two renders?". This library turns a rendered [UiNode]
/// tree into deterministic JSON keyed by [UiNode.contractId] and diffs two
/// captures by the same key, so an E2E driver (`zfa_xray.dart`) can assert a UI
/// state transition instead of a pixel or a widget-key query.
///
/// Everything here is a debug surface: the entry points are gated on
/// [ZfaXrayBuildMode.isEnabled] (`kDebugMode || kProfileMode`), and a release
/// build gets [ZfaXrayTreeSnapshot]'s disabled payload with no node captured.
library;

import 'dart:ui' show Offset, TextDirection;

import 'package:collection/collection.dart' show DeepCollectionEquality;
import 'package:flutter/foundation.dart';

import 'package:zuraffa_ui/src/ast/ui_node.dart';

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
    ZfaXrayBuildMode? mode,
  }) : _mode = mode;

  /// The active locale's language tag.
  final String locale;

  /// The ambient text direction, when the capture knows it.
  final TextDirection? textDirection;

  /// Whether a node is rendered, when the capture can evaluate it.
  final bool Function(UiNode node)? isVisible;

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

/// One captured render of a [UiNode] tree.
@immutable
final class ZfaXrayTreeSnapshot {
  ZfaXrayTreeSnapshot._({
    required this.mode,
    required this.root,
    required Map<String, ZfaXrayNodeSnapshot> byContractId,
    required Map<String, _NodePosition> positions,
  }) : _byContractId = Map.unmodifiable(byContractId),
       _positions = Map.unmodifiable(positions);

  /// Captures [root] under [context].
  ///
  /// A release-mode context answers the disabled payload: no node is walked,
  /// so nothing is retained.
  factory ZfaXrayTreeSnapshot.capture(
    UiNode root, {
    ZfaXrayCaptureContext context = const ZfaXrayCaptureContext(),
  }) {
    final mode = context.mode;
    if (!mode.isEnabled) return ZfaXrayTreeSnapshot._disabled(mode);
    final captured = _captureNode(root, context);
    final index = <String, ZfaXrayNodeSnapshot>{};
    final positions = <String, _NodePosition>{};
    _index(captured, index, positions);
    return ZfaXrayTreeSnapshot._(
      mode: mode,
      root: captured,
      byContractId: index,
      positions: positions,
    );
  }

  /// An enabled snapshot with no root (a renderer showing a boundary error).
  factory ZfaXrayTreeSnapshot.empty({ZfaXrayBuildMode? mode}) =>
      ZfaXrayTreeSnapshot._(
        mode: mode ?? ZfaXrayBuildMode.current,
        root: null,
        byContractId: const <String, ZfaXrayNodeSnapshot>{},
        positions: const <String, _NodePosition>{},
      );

  /// A snapshot over an already-captured [root] subtree.
  ///
  /// This is the entry point of non-AST captures (the live element tree): the
  /// caller builds the node subtree and gets the same indexing, diffing and
  /// deterministic JSON the AST capture produces. A release-mode [mode]
  /// answers the disabled payload and retains nothing.
  factory ZfaXrayTreeSnapshot.fromRoot(
    ZfaXrayNodeSnapshot root, {
    ZfaXrayBuildMode? mode,
  }) {
    final resolved = mode ?? ZfaXrayBuildMode.current;
    if (!resolved.isEnabled) return ZfaXrayTreeSnapshot._disabled(resolved);
    final index = <String, ZfaXrayNodeSnapshot>{};
    final positions = <String, _NodePosition>{};
    _index(root, index, positions);
    return ZfaXrayTreeSnapshot._(
      mode: resolved,
      root: root,
      byContractId: index,
      positions: positions,
    );
  }

  factory ZfaXrayTreeSnapshot._disabled(ZfaXrayBuildMode mode) =>
      ZfaXrayTreeSnapshot._(
        mode: mode,
        root: null,
        byContractId: const <String, ZfaXrayNodeSnapshot>{},
        positions: const <String, _NodePosition>{},
      );

  /// The mode this snapshot was captured under.
  final ZfaXrayBuildMode mode;

  /// The captured root, or `null` when the capture was disabled or empty.
  final ZfaXrayNodeSnapshot? root;

  final Map<String, ZfaXrayNodeSnapshot> _byContractId;

  /// Every captured node's parent and sibling index, keyed like
  /// [_byContractId].
  final Map<String, _NodePosition> _positions;

  /// Whether the X-Ray surface was enabled for this capture.
  bool get isEnabled => mode.isEnabled;

  /// Whether this capture holds no node at all.
  bool get isEmpty => root == null;

  /// Every captured node keyed by contractId, in pre-order.
  ///
  /// The first occurrence of a contractId keeps its plain id; a duplicate is
  /// keyed `<contractId>#2`, `#3`, … so a repeated id is never silently lost.
  Map<String, ZfaXrayNodeSnapshot> get byContractId => _byContractId;

  /// Every captured node in pre-order.
  Iterable<ZfaXrayNodeSnapshot> get nodes => _walk(root);

  /// The deterministic JSON payload: `{"enabled": bool, "root": node?}`.
  Map<String, Object?> debugJson() => <String, Object?>{
    'enabled': isEnabled,
    'root': root?.debugJson(),
  };

  /// Deprecated alias for [debugJson], the dev.51 name of this serializer.
  ///
  /// Kept as a forwarding alias so a consumer written against 8.0.0-dev.51
  /// keeps compiling (issue #262); it will be removed in a later major.
  @Deprecated('Use debugJson() instead')
  Map<String, Object?> toJson() => debugJson();

  static Iterable<ZfaXrayNodeSnapshot> _walk(ZfaXrayNodeSnapshot? node) sync* {
    if (node == null) return;
    yield node;
    for (final child in node.children) {
      yield* _walk(child);
    }
  }

  static void _index(
    ZfaXrayNodeSnapshot node,
    Map<String, ZfaXrayNodeSnapshot> index,
    Map<String, _NodePosition> positions, {
    String? parentKey,
    int indexInParent = 0,
  }) {
    var key = node.contractId;
    var occurrence = 2;
    while (index.containsKey(key)) {
      key = '${node.contractId}#$occurrence';
      occurrence++;
    }
    index[key] = node;
    positions[key] = _NodePosition(parentKey, indexInParent);
    var childIndex = 0;
    for (final child in node.children) {
      _index(
        child,
        index,
        positions,
        parentKey: key,
        indexInParent: childIndex++,
      );
    }
  }

  static ZfaXrayNodeSnapshot _captureNode(
    UiNode node,
    ZfaXrayCaptureContext context,
  ) {
    final slot = node is SlotUiNode ? node : null;
    return ZfaXrayNodeSnapshot(
      contractId: node.contractId,
      nodeType: node.runtimeType.toString(),
      semanticsLabel: _semanticsLabelOf(node),
      text: _textOf(node),
      value: _valueOf(node),
      visible: context.isNodeVisible(node),
      visibleWhen: node.visibleWhen,
      enabled: node is! InteractiveUiNode || node.enabled,
      slotName: slot?.slotName,
      slotParams: _canonicalMap(slot?.slotParams),
      locale: context.locale,
      textDirection: _directionName(context.textDirection),
      children: <ZfaXrayNodeSnapshot>[
        for (final child in _childrenOf(node)) _captureNode(child, context),
      ],
    );
  }
}

/// A captured node's place in the tree: its parent's occurrence key (`null`
/// for the root) and its index among that parent's children.
@immutable
final class _NodePosition {
  const _NodePosition(this.parent, this.index);

  final String? parent;
  final int index;
}

/// One node whose captured fields differ between two snapshots.
@immutable
final class ZfaXrayNodeChange {
  ZfaXrayNodeChange._({
    required this.occurrenceKey,
    required this.contractId,
    required this.before,
    required this.after,
    required List<String> changedFields,
  }) : changedFields = List.unmodifiable(changedFields);

  /// The field-level change between [before] and [after].
  ///
  /// [occurrenceKey] is the key the diff indexes this change by; it defaults
  /// to [ZfaXrayNodeSnapshot.contractId] when the node has no duplicates.
  factory ZfaXrayNodeChange.between(
    ZfaXrayNodeSnapshot before,
    ZfaXrayNodeSnapshot after, {
    String? occurrenceKey,
  }) {
    final beforeFields = before.fields;
    final afterFields = after.fields;
    final keys = <String>{...beforeFields.keys, ...afterFields.keys}.toList()
      ..sort();
    const equality = DeepCollectionEquality();
    return ZfaXrayNodeChange._(
      occurrenceKey: occurrenceKey ?? after.contractId,
      contractId: after.contractId,
      before: before,
      after: after,
      changedFields: <String>[
        for (final key in keys)
          if (!equality.equals(beforeFields[key], afterFields[key])) key,
      ],
    );
  }

  /// The occurrence key this change is indexed by in [ZfaXrayDiff.changed]:
  /// the plain contractId, or `<contractId>#2`, `#3`, … for duplicates.
  final String occurrenceKey;

  /// The stable identity the change is keyed by.
  final String contractId;

  /// The node before the change.
  final ZfaXrayNodeSnapshot before;

  /// The node after the change.
  final ZfaXrayNodeSnapshot after;

  /// The names of the fields that differ, sorted.
  final List<String> changedFields;

  /// The deterministic JSON form of this change.
  Map<String, Object?> debugJson() => <String, Object?>{
    'occurrenceKey': occurrenceKey,
    'contractId': contractId,
    'fields': changedFields,
    'before': before.fields,
    'after': after.fields,
  };

  /// Deprecated alias for [debugJson], the dev.51 name of this serializer.
  ///
  /// Kept as a forwarding alias so a consumer written against 8.0.0-dev.51
  /// keeps compiling (issue #262); it will be removed in a later major.
  @Deprecated('Use debugJson() instead')
  Map<String, Object?> toJson() => debugJson();
}

/// One node whose position in the tree changed between two snapshots.
@immutable
final class ZfaXrayNodeMove {
  /// Creates a move record.
  const ZfaXrayNodeMove({
    required this.contractId,
    required this.fromParent,
    required this.toParent,
    required this.fromIndex,
    required this.toIndex,
  });

  /// The occurrence key of the moved node, the same key the diff's other
  /// collections use (`dup#2` for the second `dup`).
  final String contractId;

  /// The occurrence key of the node's parent before the move, `null` for the
  /// root.
  final String? fromParent;

  /// The occurrence key of the node's parent after the move, `null` for the
  /// root.
  final String? toParent;

  /// The node's index among [fromParent]'s children before the move.
  final int fromIndex;

  /// The node's index among [toParent]'s children after the move.
  final int toIndex;

  /// The deterministic JSON form of this move.
  Map<String, Object?> debugJson() => <String, Object?>{
    'contractId': contractId,
    'from': <String, Object?>{'parent': fromParent, 'index': fromIndex},
    'to': <String, Object?>{'parent': toParent, 'index': toIndex},
  };

  /// Deprecated alias for [debugJson], the dev.51 name of this serializer.
  ///
  /// Kept as a forwarding alias so a consumer written against 8.0.0-dev.51
  /// keeps compiling (issue #262); it will be removed in a later major.
  @Deprecated('Use debugJson() instead')
  Map<String, Object?> toJson() => debugJson();
}

/// The structural difference between two [ZfaXrayTreeSnapshot]s.
@immutable
final class ZfaXrayDiff {
  ZfaXrayDiff._({
    required this.before,
    required this.after,
    required List<String> added,
    required List<String> removed,
    required Map<String, ZfaXrayNodeChange> changed,
    required List<ZfaXrayNodeMove> moved,
  }) : added = List.unmodifiable(added),
       removed = List.unmodifiable(removed),
       changed = Map.unmodifiable(changed),
       moved = List.unmodifiable(moved);

  /// The diff between [before] and [after], keyed by contractId.
  ///
  /// Added and removed ids are sorted; changed entries are ordered by their
  /// contractId, so the same pair of snapshots always yields the same diff.
  factory ZfaXrayDiff.between(
    ZfaXrayTreeSnapshot before,
    ZfaXrayTreeSnapshot after,
  ) {
    final beforeNodes = before.byContractId;
    final afterNodes = after.byContractId;
    final added = <String>[
      for (final key in afterNodes.keys)
        if (!beforeNodes.containsKey(key)) key,
    ]..sort();
    final removed = <String>[
      for (final key in beforeNodes.keys)
        if (!afterNodes.containsKey(key)) key,
    ]..sort();
    final changedKeys = <String>[
      for (final key in afterNodes.keys)
        if (beforeNodes[key] case final previous?
            when !_sameFields(previous, afterNodes[key]!))
          key,
    ]..sort();
    return ZfaXrayDiff._(
      before: before,
      after: after,
      added: added,
      removed: removed,
      changed: <String, ZfaXrayNodeChange>{
        for (final key in changedKeys)
          key: ZfaXrayNodeChange.between(
            beforeNodes[key]!,
            afterNodes[key]!,
            occurrenceKey: key,
          ),
      },
      moved: _moves(before._positions, after._positions),
    );
  }

  /// The empty diff of [snapshot] against itself.
  factory ZfaXrayDiff.empty(ZfaXrayTreeSnapshot snapshot) =>
      ZfaXrayDiff.between(snapshot, snapshot);

  /// The earlier snapshot.
  final ZfaXrayTreeSnapshot before;

  /// The later snapshot.
  final ZfaXrayTreeSnapshot after;

  /// Contract ids present only in [after], sorted.
  final List<String> added;

  /// Contract ids present only in [before], sorted.
  final List<String> removed;

  /// Contract ids present in both but changed, ordered by contractId.
  final Map<String, ZfaXrayNodeChange> changed;

  /// Nodes that kept their identity but changed parent or sibling order,
  /// ordered by occurrence key.
  final List<ZfaXrayNodeMove> moved;

  /// Whether nothing was added, removed, changed or moved.
  bool get isEmpty =>
      added.isEmpty && removed.isEmpty && changed.isEmpty && moved.isEmpty;

  /// The deterministic JSON form of this diff.
  ///
  /// `before`/`after` carry the root trees in the shape the X-Ray MCP bridge
  /// (`zfaXrayDiffJson`) reads; `added`/`removed`/`changed` are the assertion
  /// surface keyed by contractId.
  Map<String, Object?> debugJson() => <String, Object?>{
    'enabled': before.isEnabled && after.isEnabled,
    'added': added,
    'removed': removed,
    'changed': <String, Object?>{
      for (final entry in changed.entries) entry.key: entry.value.debugJson(),
    },
    'moved': <Object?>[for (final move in moved) move.debugJson()],
    'before': before.root?.debugJson(),
    'after': after.root?.debugJson(),
  };

  /// Deprecated alias for [debugJson], the dev.51 name of this serializer.
  ///
  /// Kept as a forwarding alias so a consumer written against 8.0.0-dev.51
  /// keeps compiling (issue #262); it will be removed in a later major.
  @Deprecated('Use debugJson() instead')
  Map<String, Object?> toJson() => debugJson();

  static bool _sameFields(
    ZfaXrayNodeSnapshot before,
    ZfaXrayNodeSnapshot after,
  ) => const DeepCollectionEquality().equals(before.fields, after.fields);

  /// Nodes whose parent changed, or whose order relative to the siblings
  /// present in both snapshots changed.
  ///
  /// Relative order is what makes a move meaningful: inserting a sibling
  /// shifts every absolute index after it, but nothing moved, and the
  /// insertion is already an `added` entry. A pure reorder changes no field
  /// and adds/removes nothing, so this list is the only signal it produces.
  static List<ZfaXrayNodeMove> _moves(
    Map<String, _NodePosition> before,
    Map<String, _NodePosition> after,
  ) {
    final moves = <String, ZfaXrayNodeMove>{};

    void record(String key, _NodePosition previous, _NodePosition next) {
      moves.putIfAbsent(
        key,
        () => ZfaXrayNodeMove(
          contractId: key,
          fromParent: previous.parent,
          toParent: next.parent,
          fromIndex: previous.index,
          toIndex: next.index,
        ),
      );
    }

    for (final entry in after.entries) {
      final previous = before[entry.key];
      if (previous == null) continue;
      if (previous.parent != entry.value.parent) {
        record(entry.key, previous, entry.value);
      }
    }

    final beforeChildren = _childrenByParent(before);
    final afterChildren = _childrenByParent(after);
    for (final entry in beforeChildren.entries) {
      final nextSiblings = afterChildren[entry.key];
      if (nextSiblings == null) continue;
      final previousSiblings = entry.value;
      final common = previousSiblings.where(nextSiblings.contains).toList();
      if (common.length < 2) continue;
      final reordered = nextSiblings.where(common.contains).toList();
      for (var rank = 0; rank < common.length; rank++) {
        if (reordered[rank] == common[rank]) continue;
        final key = common[rank];
        record(key, before[key]!, after[key]!);
      }
    }

    return moves.values.toList()
      ..sort((a, b) => a.contractId.compareTo(b.contractId));
  }

  /// The occurrence keys of every node grouped by parent (null = root),
  /// each group in sibling order.
  static Map<String?, List<String>> _childrenByParent(
    Map<String, _NodePosition> positions,
  ) {
    final groups = <String?, List<String>>{};
    for (final entry in positions.entries) {
      (groups[entry.value.parent] ??= <String>[]).add(entry.key);
    }
    for (final group in groups.values) {
      group.sort((a, b) => positions[a]!.index.compareTo(positions[b]!.index));
    }
    return groups;
  }
}

String _directionName(TextDirection? direction) => switch (direction) {
  TextDirection.ltr => 'ltr',
  TextDirection.rtl => 'rtl',
  null => 'unknown',
};

String? _semanticsLabelOf(UiNode node) => switch (node) {
  ZfaTextNode() => node.text ?? node.template,
  ZfaBadgeNode() => node.text,
  ZfaImageNode() => node.alt,
  ZfaIconNode() => node.alt,
  ZfaProgressNode() => node.alt,
  InteractiveUiNode() => node.label,
  _ => null,
};

String? _textOf(UiNode node) => switch (node) {
  ZfaTextNode() => node.text,
  ZfaBadgeNode() => node.text,
  ZfaIconNode() => node.text,
  _ => null,
};

Object? _valueOf(UiNode node) => switch (node) {
  ZfaTextNode() => node.template,
  InteractiveUiNode() => node.bind,
  ZfaPriceTagNode() => node.price,
  ZfaProgressNode() => node.value,
  _ => null,
};

Iterable<UiNode> _childrenOf(UiNode node) sync* {
  switch (node) {
    case final LayoutUiNode layout:
      yield* layout.children;
      if (layout is ZfaResponsiveScaffoldNode) {
        for (final slot in <UiNode?>[
          layout.appBar,
          layout.body,
          layout.bottomBar,
          layout.drawer,
          layout.rail,
        ]) {
          if (slot != null) yield slot;
        }
      }
    case final CollectionUiNode collection:
      yield* collection.items;
      final template = collection.itemTemplate;
      if (template != null) yield template;
    case final AsyncBoundaryUiNode asyncBoundary:
      for (final slot in <UiNode?>[
        asyncBoundary.loadingNode,
        asyncBoundary.errorNode,
        asyncBoundary.contentNode,
      ]) {
        if (slot != null) yield slot;
      }
    case DisplayUiNode() || InteractiveUiNode() || SlotUiNode():
      break;
  }
}

Map<String, Object?>? _canonicalMap(Map<String, Object?>? value) {
  if (value == null) return null;
  final entries = value.entries.toList()
    ..sort((a, b) => a.key.compareTo(b.key));
  return Map<String, Object?>.unmodifiable(<String, Object?>{
    for (final entry in entries) entry.key: _canonicalValue(entry.value),
  });
}

Object? _canonicalValue(Object? value) {
  if (value is Map) {
    final entries = value.entries.toList()
      ..sort((a, b) => '${a.key}'.compareTo('${b.key}'));
    return <String, Object?>{
      for (final entry in entries) '${entry.key}': _canonicalValue(entry.value),
    };
  }
  if (value is List) {
    return <Object?>[for (final item in value) _canonicalValue(item)];
  }
  if (value == null || value is num || value is bool || value is String) {
    return value;
  }
  // Slot params are wire JSON. A non-JSON value has no deterministic
  // serialization (a default toString() can carry identity), and stringifying
  // it also collapses distinct objects that print the same; record an
  // explicit marker so the payload stays deterministic by construction.
  return '<unsupported:${value.runtimeType}>';
}
