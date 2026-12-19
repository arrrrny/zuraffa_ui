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
      _deepEquals(other.value, value);

  @override
  int get hashCode => Object.hash(contractId, field, _deepHash(value));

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

  /// Applies every op to [document].
  ///
  /// Returns the patched document, decoded again through the strict node
  /// codec so an op can only land on a field the node vocabulary declares.
  /// An op whose contract id is absent throws [UiPatchTargetMissing]; one
  /// naming a node that has no such settable field throws
  /// [UiPatchFieldNotSettable]; one whose value does not decode throws an
  /// [ArgumentError].
  ///
  /// [revision] is carried for the caller, not consulted here: the document
  /// tracks no revision, so ordering (apply only a newer frame) is the
  /// caller's responsibility.
  UiScreenDocument apply(UiScreenDocument document) {
    var root = document.root;
    for (final op in ops) {
      root = _applyToNode(root, op);
    }
    return document.copyWith(root: root);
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

  UiNode _applyToNode(UiNode node, UiPatchOp op) {
    final wire = node.toWire();
    final matches = <Map<String, Object?>>[];
    _collectNodes(wire, op.contractId, matches);
    if (matches.isEmpty) throw UiPatchTargetMissing(op);
    if (matches.length > 1) {
      throw StateError(
        'the document carries ${matches.length} nodes with contract id '
        '"${op.contractId}"; contract ids must be unique',
      );
    }
    matches.single[op.field] = op.value;
    final decoded = UiNode.fromWire(wire, mode: ZorphyWireMode.strict);
    switch (decoded) {
      case BoundaryOk<UiNode>(:final value):
        return value;
      case BoundaryErr<UiNode>(:final violations):
        // The strict decode reports the unknown key at its full pointer
        // (`/children[0]/notAField`), so match on the trailing segment.
        final leaf = '/${op.field}';
        final unknownField = violations.any(
          (v) =>
              v.code == 'unknown_field' &&
              (v.path == leaf || v.path.endsWith(leaf)),
        );
        if (unknownField) throw UiPatchFieldNotSettable(op);
        final first = violations.first;
        throw ArgumentError.value(
          op.value,
          '${op.contractId}.${op.field}',
          'rejected at ${first.path}: expected ${first.expected}, '
              'got ${first.actual}',
        );
    }
  }

  static void _collectNodes(
    Object? value,
    String contractId,
    List<Map<String, Object?>> out,
  ) {
    if (value is Map<String, Object?>) {
      if (value['nodeType'] is String && value['contractId'] == contractId) {
        out.add(value);
      }
      for (final child in value.values) {
        _collectNodes(child, contractId, out);
      }
    } else if (value is List) {
      for (final item in value) {
        _collectNodes(item, contractId, out);
      }
    }
  }
}

/// Structural equality over JSON values: lists compare item by item, maps
/// entry by entry (order aside), everything else with `==`.
bool _deepEquals(Object? a, Object? b) {
  if (identical(a, b)) return true;
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!_deepEquals(a[i], b[i])) return false;
    }
    return true;
  }
  if (a is Map && b is Map) {
    if (a.length != b.length) return false;
    for (final entry in a.entries) {
      if (!b.containsKey(entry.key)) return false;
      if (!_deepEquals(entry.value, b[entry.key])) return false;
    }
    return true;
  }
  return a == b;
}

/// The matching structural hash: equal JSON values (per [_deepEquals]) hash
/// equal, map order aside.
int _deepHash(Object? value) {
  if (value is List) return Object.hashAll(value.map(_deepHash));
  if (value is Map) {
    var hash = 0;
    for (final entry in value.entries) {
      hash ^= Object.hash(entry.key, _deepHash(entry.value));
    }
    return hash;
  }
  return value.hashCode;
}
