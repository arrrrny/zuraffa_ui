part of '../zfa_xray_tree.dart';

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
