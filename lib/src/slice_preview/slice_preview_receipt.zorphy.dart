// dart format width=80
part of 'slice_preview_receipt.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(
  Object? a,
  Object? b,
) {
  return identical(a, b);
}

final class SlicePreviewInteractionRecord
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const SlicePreviewInteractionRecord({
    required this.contractId,
    required this.role,
    required this.status,
    this.detail,
  });

  const SlicePreviewInteractionRecord.fromTrusted({
    required this.contractId,
    required this.role,
    required this.status,
    this.detail,
  });

  final String contractId;

  final String role;

  final String status;

  final String? detail;

  static const SlicePreviewInteractionRecordLenses lenses =
      SlicePreviewInteractionRecordLenses();

  static const ZorphyValueDescriptor<SlicePreviewInteractionRecord> descriptor =
      _SlicePreviewInteractionRecordDescriptor._();

  static const String contractIdPointer = '/contractId';

  static const String rolePointer = '/role';

  static const String statusPointer = '/status';

  static const String detailPointer = '/detail';

  SlicePreviewInteractionRecordCopyWith get copyWith =>
      _SlicePreviewInteractionRecordCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SlicePreviewInteractionRecord &&
        this.contractId == other.contractId &&
        this.role == other.role &&
        this.status == other.status &&
        this.detail == other.detail;
  }

  @override
  int get hashCode => Object.hashAll([contractId, role, status, detail]);

  @override
  String toString() =>
      'SlicePreviewInteractionRecord(contractId: ${contractId}, role: ${role}, status: ${status}, detail: ${detail})';

  static ZorphyBoundaryResult<SlicePreviewInteractionRecord> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<SlicePreviewInteractionRecord>(
        targetType: 'SlicePreviewInteractionRecord',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'contractId', 'role', 'status', 'detail'}.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_contractId = rawMap['contractId'];
    final String? _contractId = _boundaryAs<String>(
      raw_contractId,
      contractIdPointer,
      violations,
    );
    final Object? raw_role = rawMap['role'];
    final String? _role = _boundaryAs<String>(
      raw_role,
      rolePointer,
      violations,
    );
    final Object? raw_status = rawMap['status'];
    final String? _status = _boundaryAs<String>(
      raw_status,
      statusPointer,
      violations,
    );
    final Object? raw_detail = rawMap['detail'];
    String? _detail;
    if (raw_detail != null) {
      _detail = _boundaryAs<String>(raw_detail, detailPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SlicePreviewInteractionRecord>(
        targetType: 'SlicePreviewInteractionRecord',
        violations: violations,
      );
    }
    return BoundaryOk<SlicePreviewInteractionRecord>(
      SlicePreviewInteractionRecord.fromTrusted(
        contractId: _contractId!,
        role: _role!,
        status: _status!,
        detail: _detail,
      ),
    );
  }

  Map<String, Object?> toWire({
    int depth = 0,
    int maxDepth = 64,
  }) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SlicePreviewInteractionRecord',
      );
    }
    final map = <String, Object?>{};
    map['contractId'] = this.contractId;
    map['role'] = this.role;
    map['status'] = this.status;
    final _detail = this.detail;
    if (_detail != null) {
      map['detail'] = _detail;
    }
    return map;
  }

  static ZorphyBoundaryResult<SlicePreviewInteractionRecord> fromJson(
    Map<String, dynamic> json,
  ) {
    return SlicePreviewInteractionRecord.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SlicePreviewInteractionRecord].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SlicePreviewInteractionRecord, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      contractIdPointer => ZorphyLens<SlicePreviewInteractionRecord, Object?>(
        path: contractIdPointer,
        get: (root) => root.contractId,
        set: (root, value) => root.copyWith(contractId: value as String),
      ),
      rolePointer => ZorphyLens<SlicePreviewInteractionRecord, Object?>(
        path: rolePointer,
        get: (root) => root.role,
        set: (root, value) => root.copyWith(role: value as String),
      ),
      statusPointer => ZorphyLens<SlicePreviewInteractionRecord, Object?>(
        path: statusPointer,
        get: (root) => root.status,
        set: (root, value) => root.copyWith(status: value as String),
      ),
      detailPointer => ZorphyLens<SlicePreviewInteractionRecord, Object?>(
        path: detailPointer,
        get: (root) => root.detail,
        set: (root, value) => root.copyWith(detail: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class SlicePreviewInteractionRecordCopyWith {
  SlicePreviewInteractionRecord call({
    String? contractId,
    String? role,
    String? status,
    Object? detail = _sentinel,
  });
}

final class _SlicePreviewInteractionRecordCopyWith
    implements SlicePreviewInteractionRecordCopyWith {
  const _SlicePreviewInteractionRecordCopyWith(this._value);

  final SlicePreviewInteractionRecord _value;

  @override
  SlicePreviewInteractionRecord call({
    Object? contractId,
    Object? role,
    Object? status,
    Object? detail = _sentinel,
  }) {
    _value;
    return SlicePreviewInteractionRecord.fromTrusted(
      contractId: contractId == null ? _value.contractId : contractId as String,
      role: role == null ? _value.role : role as String,
      status: status == null ? _value.status : status as String,
      detail: _zorphyCopyWithIdentical(detail, _sentinel)
          ? _value.detail
          : detail as String?,
    );
  }
}

class SlicePreviewInteractionRecordMockData {
  SlicePreviewInteractionRecordMockData._();

  static SlicePreviewInteractionRecord single({
    int seed = 0,
    int depth = 0,
  }) {
    return SlicePreviewInteractionRecord.fromTrusted(
      contractId: 'contractid-${seed}',
      role: 'role-${seed}',
      status: 'status-${seed}',
      detail: 'detail-${seed}',
    );
  }

  static SlicePreviewInteractionRecord? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SlicePreviewInteractionRecord> list({int count = 10}) {
    return List<SlicePreviewInteractionRecord>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SlicePreviewInteractionRecordWireFixtures {
  SlicePreviewInteractionRecordWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SlicePreviewInteractionRecordMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('contractId'));
    maps.add(Map<String, Object?>.of(base)..['contractId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('role'));
    maps.add(Map<String, Object?>.of(base)..['role'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('status'));
    maps.add(Map<String, Object?>.of(base)..['status'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['detail'] = 12345);
    return maps;
  }
}

String _boundaryDescribe(Object? value) {
  if (value == null) {
    return 'null';
  }
  final text = value.toString();
  final clipped = text.length > 60 ? '${text.substring(0, 60)}…' : text;
  return '${value.runtimeType} ("$clipped")';
}

T? _boundaryAs<T>(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is T) {
    return value;
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: '$T',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [SlicePreviewInteractionRecord] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SlicePreviewInteractionRecord.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SlicePreviewInteractionRecordLenses {
  const SlicePreviewInteractionRecordLenses();

  ZorphyLens<SlicePreviewInteractionRecord, String> get contractId =>
      const ZorphyLens<SlicePreviewInteractionRecord, String>(
        path: SlicePreviewInteractionRecord.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static String _getContractId(SlicePreviewInteractionRecord root) =>
      root.contractId;

  static SlicePreviewInteractionRecord _setContractId(
    SlicePreviewInteractionRecord root,
    String value,
  ) => root.copyWith(contractId: value);

  ZorphyLens<SlicePreviewInteractionRecord, String> get role =>
      const ZorphyLens<SlicePreviewInteractionRecord, String>(
        path: SlicePreviewInteractionRecord.rolePointer,
        get: _getRole,
        set: _setRole,
      );

  static String _getRole(SlicePreviewInteractionRecord root) => root.role;

  static SlicePreviewInteractionRecord _setRole(
    SlicePreviewInteractionRecord root,
    String value,
  ) => root.copyWith(role: value);

  ZorphyLens<SlicePreviewInteractionRecord, String> get status =>
      const ZorphyLens<SlicePreviewInteractionRecord, String>(
        path: SlicePreviewInteractionRecord.statusPointer,
        get: _getStatus,
        set: _setStatus,
      );

  static String _getStatus(SlicePreviewInteractionRecord root) => root.status;

  static SlicePreviewInteractionRecord _setStatus(
    SlicePreviewInteractionRecord root,
    String value,
  ) => root.copyWith(status: value);

  ZorphyLens<SlicePreviewInteractionRecord, String?> get detail =>
      const ZorphyLens<SlicePreviewInteractionRecord, String?>(
        path: SlicePreviewInteractionRecord.detailPointer,
        get: _getDetail,
        set: _setDetail,
      );

  static String? _getDetail(SlicePreviewInteractionRecord root) => root.detail;

  static SlicePreviewInteractionRecord _setDetail(
    SlicePreviewInteractionRecord root,
    String? value,
  ) => root.copyWith(detail: value);
}

/// Typed field descriptors over [SlicePreviewInteractionRecord] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SlicePreviewInteractionRecordFields.all`.
abstract final class SlicePreviewInteractionRecordFields {
  static const ZorphyField<SlicePreviewInteractionRecord, String> contractId =
      ZorphyField<SlicePreviewInteractionRecord, String>(
        name: 'contractId',
        jsonKey: 'contractId',
        pointer: SlicePreviewInteractionRecord.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static const ZorphyField<SlicePreviewInteractionRecord, String> role =
      ZorphyField<SlicePreviewInteractionRecord, String>(
        name: 'role',
        jsonKey: 'role',
        pointer: SlicePreviewInteractionRecord.rolePointer,
        get: _getRole,
        set: _setRole,
      );

  static const ZorphyField<SlicePreviewInteractionRecord, String> status =
      ZorphyField<SlicePreviewInteractionRecord, String>(
        name: 'status',
        jsonKey: 'status',
        pointer: SlicePreviewInteractionRecord.statusPointer,
        get: _getStatus,
        set: _setStatus,
      );

  static const ZorphyField<SlicePreviewInteractionRecord, String?> detail =
      ZorphyField<SlicePreviewInteractionRecord, String?>(
        name: 'detail',
        jsonKey: 'detail',
        pointer: SlicePreviewInteractionRecord.detailPointer,
        get: _getDetail,
        set: _setDetail,
      );

  static final List<ZorphyField<SlicePreviewInteractionRecord, Object?>> all =
      List.unmodifiable(
        [
          contractId.asObject,
          role.asObject,
          status.asObject,
          detail.asObject,
        ],
      );

  static String _getContractId(SlicePreviewInteractionRecord root) =>
      root.contractId;

  static SlicePreviewInteractionRecord _setContractId(
    SlicePreviewInteractionRecord root,
    String value,
  ) => root.copyWith(contractId: value);

  static String _getRole(SlicePreviewInteractionRecord root) => root.role;

  static SlicePreviewInteractionRecord _setRole(
    SlicePreviewInteractionRecord root,
    String value,
  ) => root.copyWith(role: value);

  static String _getStatus(SlicePreviewInteractionRecord root) => root.status;

  static SlicePreviewInteractionRecord _setStatus(
    SlicePreviewInteractionRecord root,
    String value,
  ) => root.copyWith(status: value);

  static String? _getDetail(SlicePreviewInteractionRecord root) => root.detail;

  static SlicePreviewInteractionRecord _setDetail(
    SlicePreviewInteractionRecord root,
    String? value,
  ) => root.copyWith(detail: value);
}

/// The reflection-free value descriptor for [SlicePreviewInteractionRecord] (arrrrny/zorphy#1167).
final class _SlicePreviewInteractionRecordDescriptor
    implements ZorphyValueDescriptor<SlicePreviewInteractionRecord> {
  const _SlicePreviewInteractionRecordDescriptor._();

  static final List<
    ZorphyDescriptorField<SlicePreviewInteractionRecord, Object?>
  >
  _descriptorAllFields = [
    (ZorphyDescriptorField<SlicePreviewInteractionRecord, Object?>(
      'contractId',
      (entity) => entity.contractId,
      (entity, value) => entity.copyWith(contractId: value as String),
    )),
    (ZorphyDescriptorField<SlicePreviewInteractionRecord, Object?>(
      'role',
      (entity) => entity.role,
      (entity, value) => entity.copyWith(role: value as String),
    )),
    (ZorphyDescriptorField<SlicePreviewInteractionRecord, Object?>(
      'status',
      (entity) => entity.status,
      (entity, value) => entity.copyWith(status: value as String),
    )),
    (ZorphyDescriptorField<SlicePreviewInteractionRecord, Object?>(
      'detail',
      (entity) => entity.detail,
      (entity, value) => entity.copyWith(detail: value as String?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SlicePreviewInteractionRecord.contractIdPointer,
    SlicePreviewInteractionRecord.rolePointer,
    SlicePreviewInteractionRecord.statusPointer,
    SlicePreviewInteractionRecord.detailPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SlicePreviewInteractionRecord.contractIdPointer,
    SlicePreviewInteractionRecord.rolePointer,
    SlicePreviewInteractionRecord.statusPointer,
    SlicePreviewInteractionRecord.detailPointer,
  ];

  String get typeName {
    return 'SlicePreviewInteractionRecord';
  }

  List<ZorphyDescriptorField<SlicePreviewInteractionRecord, Object?>>
  get fields {
    return [
      ZorphyDescriptorField<SlicePreviewInteractionRecord, Object?>(
        'contractId',
        (entity) => entity.contractId,
        (entity, value) => entity.copyWith(contractId: value as String),
      ),
      ZorphyDescriptorField<SlicePreviewInteractionRecord, Object?>(
        'role',
        (entity) => entity.role,
        (entity, value) => entity.copyWith(role: value as String),
      ),
      ZorphyDescriptorField<SlicePreviewInteractionRecord, Object?>(
        'status',
        (entity) => entity.status,
        (entity, value) => entity.copyWith(status: value as String),
      ),
      ZorphyDescriptorField<SlicePreviewInteractionRecord, Object?>(
        'detail',
        (entity) => entity.detail,
        (entity, value) => entity.copyWith(detail: value as String?),
      ),
    ];
  }

  Map<String, Object?> toWire(SlicePreviewInteractionRecord entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SlicePreviewInteractionRecord> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SlicePreviewInteractionRecord.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<SlicePreviewInteractionRecord, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<SlicePreviewInteractionRecord, Object?>?
  _descriptorByPointer(String pointer) {
    final trimmed = pointer.startsWith('/') ? pointer.substring(1) : pointer;
    final tokens = trimmed
        .split('/')
        .map((t) => t.replaceAll('~1', '/').replaceAll('~0', '~'))
        .toList();
    final canonical = '/${tokens.join('/')}';
    for (var i = 0; i < _descriptorAllFields.length; i++) {
      if (_descriptorPointers[i] == canonical ||
          _descriptorWirePointers[i] == canonical) {
        return _descriptorAllFields[i];
      }
    }
    return null;
  }
}
