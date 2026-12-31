/// Versioned, contract-addressed patch frames for a v8 screen document
/// (#167).
///
/// A frame is how a projected document changes after it was emitted: it
/// carries a protocol version, a monotonic revision and a list of
/// [UiPatchOp]s, each addressing one leaf by the node's stable `contractId`
/// and the field name. Because an op names a leaf instead of a tree position,
/// applying a price patch can only touch the leaves it names.
///
/// This is the contract-addressed companion of the Zorphy patch frame in
/// `ui_screen_patch_frame.dart`: that one wraps a generated
/// `UiScreenDocumentPatch` by field path, this one is decoded from a wire
/// payload and validated against the node vocabulary before it is applied.
library;

import 'package:zorphy_annotation/zorphy_annotation.dart';

import 'package:zuraffa_ast/src/ast/ui_node.dart';
import 'package:zuraffa_ast/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ast/src/ast/ui_wire_result.dart';
import 'package:zuraffa_ast/src/boundary/ui_screen_boundary_parser.dart';

/// One leaf update: `set <field> on the node with <contractId>`.
@immutable
final class UiPatchOp {
  /// Creates a set op.
  const UiPatchOp.set({
    required this.contractId,
    required this.field,
    required this.value,
  });

  /// The wire key naming the operation.
  static const String opKey = 'op';

  /// The only operation this protocol version defines.
  static const String setKind = 'set';

  /// The target node's stable contract id.
  final String contractId;

  /// The leaf field on that node.
  final String field;

  /// The JSON-safe replacement value.
  final Object? value;

  /// This op as wire data.
  Map<String, Object?> toWire() => <String, Object?>{
    opKey: setKind,
    'contractId': contractId,
    'field': field,
    'value': value,
  };

  /// Decodes one op, reporting every defect into [violations].
  static UiPatchOp? fromWire(
    Object? raw,
    String path,
    List<WireViolation> violations,
  ) {
    if (raw is! Map) {
      violations.add(
        WireViolation(
          path: path,
          expected: 'Map<String, Object?>',
          actual: raw.runtimeType.toString(),
          code: 'invalid_patch_op',
        ),
      );
      return null;
    }
    final kind = raw[opKey];
    if (kind != setKind) {
      violations.add(
        WireViolation(
          path: '$path/$opKey',
          expected: '"$setKind"',
          actual: kind == null ? 'absent' : '$kind',
          code: 'unknown_patch_op',
        ),
      );
      return null;
    }
    final contractId = raw['contractId'];
    if (contractId is! String || contractId.isEmpty) {
      violations.add(
        WireViolation(
          path: '$path/contractId',
          expected: 'non-empty String',
          actual: contractId == null
              ? 'absent'
              : contractId.runtimeType.toString(),
          code: 'invalid_patch_op',
        ),
      );
      return null;
    }
    final field = raw['field'];
    if (field is! String || field.isEmpty) {
      violations.add(
        WireViolation(
          path: '$path/field',
          expected: 'non-empty String',
          actual: field == null ? 'absent' : field.runtimeType.toString(),
          code: 'invalid_patch_op',
        ),
      );
      return null;
    }
    if (!raw.containsKey('value')) {
      violations.add(
        WireViolation(
          path: '$path/value',
          expected: 'the replacement value',
          actual: 'absent',
          code: 'missing_field',
        ),
      );
      return null;
    }
    final value = raw['value'];
    if (!isJsonSafe(value)) {
      violations.add(
        WireViolation(
          path: '$path/value',
          expected: 'JSON-safe value',
          actual: value.runtimeType.toString(),
          code: 'invalid_patch_value',
        ),
      );
      return null;
    }
    return UiPatchOp.set(contractId: contractId, field: field, value: value);
  }

  @override
  bool operator ==(Object other) =>
      other is UiPatchOp &&
      other.contractId == contractId &&
      other.field == field &&
      jsonValueEquals(other.value, value);

  @override
  int get hashCode => Object.hash(contractId, field, jsonValueHash(value));

  @override
  String toString() => 'UiPatchOp.set($contractId.$field = ${value ?? 'null'})';
}

/// A patch that names a contract id no node in the target document carries.
final class UiPatchTargetMissing implements Exception {
  /// Creates the error for [op].
  const UiPatchTargetMissing(this.op);

  /// The op that matched nothing.
  final UiPatchOp op;

  @override
  String toString() =>
      'UiPatchTargetMissing: no node with contract id "${op.contractId}" '
      'to set "${op.field}" on';
}

/// A patch that names an existing node which exposes no settable field.
final class UiPatchFieldNotSettable implements Exception {
  /// Creates the error for [op].
  const UiPatchFieldNotSettable(this.op);

  /// The op whose target exists but accepts no such field.
  final UiPatchOp op;

  @override
  String toString() =>
      'UiPatchFieldNotSettable: node "${op.contractId}" has no settable '
      'field "${op.field}"';
}

/// A patch that would rewrite a node's identity or type.
///
/// `contractId` is a node's stable identity and `nodeType` its discriminator;
/// replacing either through an op would orphan references or change the node's
/// schema under the caller's feet, so such ops are forbidden (#500).
final class UiPatchImmutableField implements Exception {
  /// Creates the error for [op].
  const UiPatchImmutableField(this.op);

  /// The op that named an immutable field.
  final UiPatchOp op;

  @override
  String toString() =>
      'UiPatchImmutableField: node "${op.contractId}" cannot be patched on '
      'immutable field "${op.field}"';
}

/// A patch whose result fails boundary validation: a duplicate contract id, a
/// schema version the runtime does not speak, or an unparseable binding URI
/// introduced by the patch (#500).
final class UiPatchBoundaryViolation implements Exception {
  /// Creates the error for the patched document's [violations].
  const UiPatchBoundaryViolation(this.violations);

  /// Why the patched document is out of contract.
  final List<FieldViolation> violations;

  @override
  String toString() =>
      'UiPatchBoundaryViolation: patched document failed boundary '
      'validation: '
      '${violations.map((v) => '${v.path} (${v.code})').join('; ')}';
}

/// One versioned frame of leaf updates.
final class UiScreenPatchFrame {
  /// Creates a frame.
  UiScreenPatchFrame({
    required this.revision,
    required List<UiPatchOp> ops,
    this.protocolVersion = currentProtocolVersion,
  }) : ops = List<UiPatchOp>.unmodifiable(ops) {
    if (revision < 0) {
      throw ArgumentError.value(revision, 'revision', 'must not be negative');
    }
    if (ops.isEmpty) {
      throw ArgumentError.value(
        ops,
        'ops',
        'a frame must carry at least one op',
      );
    }
    final seen = <String>{};
    for (final op in ops) {
      if (!seen.add('${op.contractId}\u0000${op.field}')) {
        throw ArgumentError.value(
          ops,
          'ops',
          'the same leaf is set twice in one frame: '
              '${op.contractId}.${op.field}',
        );
      }
    }
  }

  /// The live-protocol version this layer speaks.
  static const int currentProtocolVersion = 1;

  /// The wire key carrying [protocolVersion].
  static const String protocolVersionKey = 'protocolVersion';

  /// The wire key carrying [revision].
  static const String revisionKey = 'revision';

  /// The wire key carrying the op list.
  static const String opsKey = 'ops';

  /// The deepest node tree the patch walk descends; mirrors the codec default
  /// (`UiNode.fromWire`'s `maxDepth`).
  static const int maxPatchDepth = 64;

  /// The most nodes the patch walk indexes; mirrors the schema and
  /// `UiScreenBoundaryParser` document limit (`maxNodes`).
  static const int maxPatchNodes = 500;

  /// The most ops a decoded frame may carry; bounds decode work. A document
  /// holds at most [maxPatchNodes] nodes, so a legitimate frame is far below.
  static const int maxPatchOps = 10000;

  /// The wire keys that identify a node and must not be patchable (#500).
  static const String _contractIdField = 'contractId';
  static const String _nodeTypeField = 'nodeType';

  /// The single boundary parser every apply validates against.
  static const UiScreenBoundaryParser _boundaryParser =
      UiScreenBoundaryParser();

  /// The sender's monotonic revision.
  final int revision;

  /// The live-protocol version the sender spoke.
  final int protocolVersion;

  /// The leaf updates, at most one per (contractId, field).
  final List<UiPatchOp> ops;

  /// This frame as wire data.
  Map<String, Object?> toWire() => <String, Object?>{
    protocolVersionKey: protocolVersion,
    revisionKey: revision,
    opsKey: <Object?>[for (final op in ops) op.toWire()],
  };

  /// Applies every op to [document] in a single bounded pass (#500).
  ///
  /// The root is encoded once, every op is applied to that one shared wire,
  /// and the result is decoded once through the strict node codec with a depth
  /// cap and then validated once against the screen boundary. Targets are
  /// located by an iterative, capped index that is rebuilt after any structural
  /// (container) write, so an op after a subtree replacement still lands on the
  /// live node instead of mutating a replaced one; a scalar-only frame stays
  /// O(tree + ops) and a frame with k structural writes costs
  /// O(tree + ops + k x tree) — far below the old per-op re-encode. The single
  /// boundary validation rejects a patched document that would be out of
  /// contract (duplicate contract ids, bad bindings, ...).
  ///
  /// An op whose contract id is absent throws [UiPatchTargetMissing]; one
  /// naming a node that has no such settable field throws
  /// [UiPatchFieldNotSettable]; one that would rewrite a node's identity or
  /// type (`contractId`/`nodeType`) throws [UiPatchImmutableField]; one whose
  /// value does not decode throws an [ArgumentError]; and a frame whose result
  /// fails boundary validation throws [UiPatchBoundaryViolation].
  ///
  /// [revision] is carried for the caller, not consulted here: the document
  /// tracks no revision, so ordering (apply only a newer frame) is the
  /// caller's responsibility.
  UiScreenDocument apply(UiScreenDocument document) {
    // One extraction into a fresh, mutable wire; every op lands on it.
    final rootWire = document.root.toWire();
    // One iterative, capped index: contractId -> node wires with pointers.
    final index = <String, List<_NodeRef>>{};
    _indexNodes(rootWire, index);

    // Per-op target pointer, aligned with [ops], for exact-violation
    // attribution after the single decode.
    final pointers = List<String?>.filled(ops.length, null);
    // A write of a container (Map/List) can add, move or remove nodes, so the
    // index goes stale until it is rebuilt; re-index before the next op after
    // any such write, or a later op would mutate a replaced subtree and be
    // silently dropped.
    var indexDirty = false;
    for (var i = 0; i < ops.length; i++) {
      final op = ops[i];
      if (op.field == _contractIdField || op.field == _nodeTypeField) {
        throw UiPatchImmutableField(op);
      }
      if (indexDirty) {
        index.clear();
        _indexNodes(rootWire, index);
        indexDirty = false;
      }
      final refs = index[op.contractId];
      if (refs == null || refs.isEmpty) throw UiPatchTargetMissing(op);
      if (refs.length > 1) {
        throw StateError(
          'the document carries ${refs.length} nodes with contract id '
          '"${op.contractId}"; contract ids must be unique',
        );
      }
      final ref = refs.single;
      pointers[i] = ref.pointer;
      ref.wire[op.field] = op.value; // mutate the shared, fresh wire
      if (op.value is Map || op.value is List) indexDirty = true;
    }

    // One strict decode (depth-capped), then one boundary validation.
    final decoded = UiNode.fromWire(
      rootWire,
      mode: ZorphyWireMode.strict,
    );
    switch (decoded) {
      case BoundaryOk<UiNode>(:final value):
        final patched = document.copyWith(root: value);
        final violations = _boundaryParser.validate(patched);
        if (violations.isNotEmpty) throw UiPatchBoundaryViolation(violations);
        return patched;
      case BoundaryErr<UiNode>(:final violations):
        // Exact target-pointer attribution: an `unknown_field` exactly at an
        // op's target + field is not settable; anything else is a value/type
        // rejection. No trailing-segment guessing (the #500 misclassification).
        for (var i = 0; i < ops.length; i++) {
          final op = ops[i];
          final expected = '${pointers[i]}/${op.field}';
          if (violations.any(
            (v) => v.code == 'unknown_field' && v.path == expected,
          )) {
            throw UiPatchFieldNotSettable(op);
          }
        }
        if (ops.length == 1) {
          final op = ops.single;
          throw ArgumentError.value(
            op.value,
            '${op.contractId}.${op.field}',
            'rejected at ${violations.first.path}: expected '
                '${violations.first.expected}, got ${violations.first.actual}',
          );
        }
        final first = violations.first;
        throw ArgumentError.value(
          null,
          'patched document',
          'rejected at ${first.path}: expected ${first.expected}, '
              'got ${first.actual}',
        );
    }
  }

  /// Decodes [raw], enforcing the protocol version and the one-op-per-leaf
  /// invariant.
  static WireResult<UiScreenPatchFrame> fromWire(
    Map<String, Object?> raw, {
    int expectedProtocolVersion = currentProtocolVersion,
  }) {
    final violations = <WireViolation>[];
    final protocol = raw[protocolVersionKey];
    if (protocol is! int) {
      violations.add(
        WireViolation(
          path: '/$protocolVersionKey',
          expected: 'int',
          actual: protocol == null ? 'absent' : protocol.runtimeType.toString(),
          code: 'invalid_protocol_version',
        ),
      );
    } else if (protocol != expectedProtocolVersion) {
      violations.add(
        WireViolation(
          path: '/$protocolVersionKey',
          expected: '$expectedProtocolVersion',
          actual: '$protocol',
          code: 'unsupported_protocol_version',
        ),
      );
    }
    final revision = raw[revisionKey];
    if (revision is! int || revision < 0) {
      violations.add(
        WireViolation(
          path: '/$revisionKey',
          expected: 'non-negative int',
          actual: revision == null ? 'absent' : '$revision',
          code: 'invalid_revision',
        ),
      );
    }
    final opsRaw = raw[opsKey];
    final ops = <UiPatchOp>[];
    if (opsRaw is! List) {
      violations.add(
        WireViolation(
          path: '/$opsKey',
          expected: 'List<Object?>',
          actual: opsRaw == null ? 'absent' : opsRaw.runtimeType.toString(),
          code: 'invalid_patch_ops',
        ),
      );
    } else {
      if (opsRaw.length > maxPatchOps) {
        return WireErr<UiScreenPatchFrame>(
          <WireViolation>[
            WireViolation(
              path: '/$opsKey',
              expected: 'at most $maxPatchOps ops',
              actual: '${opsRaw.length}',
              code: 'too_many_patch_ops',
            ),
          ],
        );
      }
      for (var i = 0; i < opsRaw.length; i++) {
        final op = UiPatchOp.fromWire(opsRaw[i], '/$opsKey/$i', violations);
        if (op != null) ops.add(op);
      }
      if (opsRaw.isEmpty) {
        violations.add(
          const WireViolation(
            path: '/$opsKey',
            expected: 'at least one op',
            actual: '[]',
            code: 'empty_patch',
          ),
        );
      }
      final seen = <String>{};
      for (final op in ops) {
        if (!seen.add('${op.contractId}\u0000${op.field}')) {
          violations.add(
            WireViolation(
              path: '/$opsKey',
              expected: 'one op per leaf',
              actual: '${op.contractId}.${op.field} repeated',
              code: 'duplicate_patch_leaf',
            ),
          );
        }
      }
    }
    if (violations.isNotEmpty || revision is! int || protocol is! int) {
      return WireErr<UiScreenPatchFrame>(violations);
    }
    return WireOk<UiScreenPatchFrame>(
      UiScreenPatchFrame(
        revision: revision,
        protocolVersion: protocol,
        ops: ops,
      ),
    );
  }

  /// Indexes every node in [root] by contract id with its JSON pointer.
  ///
  /// Iterative (explicit stack) and bounded: depth and node count are capped,
  /// so a pathological tree fails closed instead of recursing or running away
  /// (#500). This replaces the old recursive `_collectNodes`, which the old
  /// per-op apply ran once per op and risked stack overflow on deep input.
  static void _indexNodes(
    Map<String, Object?> root,
    Map<String, List<_NodeRef>> out, {
    int maxDepth = maxPatchDepth,
    int maxNodes = maxPatchNodes,
  }) {
    final stack = <(Object?, String, int)>[(root, '', 0)];
    var nodeCount = 0;
    while (stack.isNotEmpty) {
      final (value, pointer, depth) = stack.removeLast();
      if (depth > maxDepth) {
        throw ArgumentError.value(
          depth,
          'depth',
          'document exceeds maxPatchDepth $maxDepth',
        );
      }
      if (value is Map<String, Object?>) {
        final nodeType = value['nodeType'];
        final contractId = value['contractId'];
        if (nodeType is String && contractId is String) {
          if (++nodeCount > maxNodes) {
            throw ArgumentError.value(
              nodeCount,
              'nodes',
              'document exceeds maxPatchNodes $maxNodes',
            );
          }
          (out[contractId] ??= <_NodeRef>[]).add((
            wire: value,
            pointer: pointer,
          ));
        }
        for (final entry in value.entries) {
          final child = entry.value;
          if (child is Map<String, Object?>) {
            stack.add((child, '$pointer/${entry.key}', depth + 1));
          } else if (child is List) {
            for (var i = 0; i < child.length; i++) {
              final item = child[i];
              if (item is Map<String, Object?> || item is List) {
                stack.add((item, '$pointer/${entry.key}[$i]', depth + 1));
              }
            }
          }
        }
      } else if (value is List) {
        for (var i = 0; i < value.length; i++) {
          final item = value[i];
          if (item is Map<String, Object?> || item is List) {
            stack.add((item, '$pointer[$i]', depth + 1));
          }
        }
      }
    }
  }
}

typedef _NodeRef = ({Map<String, Object?> wire, String pointer});
