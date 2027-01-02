// dart format width=80
part of 'ui_v8_codemod.dart';

// ignore_for_file: type=lint
final class UiMigrationDiagnostic
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const UiMigrationDiagnostic({
    required this.document,
    required this.jsonPointer,
    required this.reason,
    required this.targetApi,
    required this.kind,
  });

  const UiMigrationDiagnostic.fromTrusted({
    required this.document,
    required this.jsonPointer,
    required this.reason,
    required this.targetApi,
    required this.kind,
  });

  final String document;

  final String jsonPointer;

  final String reason;

  final String targetApi;

  final UiMigrationDiagnosticKind kind;

  static const UiMigrationDiagnosticLenses lenses =
      UiMigrationDiagnosticLenses();

  static const ZorphyValueDescriptor<UiMigrationDiagnostic> descriptor =
      _UiMigrationDiagnosticDescriptor._();

  static const String documentPointer = '/document';

  static const String jsonPointerPointer = '/jsonPointer';

  static const String reasonPointer = '/reason';

  static const String targetApiPointer = '/targetApi';

  static const String kindPointer = '/kind';

  UiMigrationDiagnosticCopyWith get copyWith =>
      _UiMigrationDiagnosticCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UiMigrationDiagnostic &&
        this.document == other.document &&
        this.jsonPointer == other.jsonPointer &&
        this.reason == other.reason &&
        this.targetApi == other.targetApi &&
        this.kind == other.kind;
  }

  @override
  int get hashCode =>
      Object.hashAll([document, jsonPointer, reason, targetApi, kind]);

  @override
  String toString() =>
      'UiMigrationDiagnostic(document: ${document}, jsonPointer: ${jsonPointer}, reason: ${reason}, targetApi: ${targetApi}, kind: ${kind})';

  static ZorphyBoundaryResult<UiMigrationDiagnostic> fromWire(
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
      return BoundaryErr<UiMigrationDiagnostic>(
        targetType: 'UiMigrationDiagnostic',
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
        if (!<String>{
          'document',
          'jsonPointer',
          'reason',
          'targetApi',
          'kind',
        }.contains(key)) {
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
    final Object? raw_document = rawMap['document'];
    final String? _document = _boundaryAs<String>(
      raw_document,
      documentPointer,
      violations,
    );
    final Object? raw_jsonPointer = rawMap['jsonPointer'];
    final String? _jsonPointer = _boundaryAs<String>(
      raw_jsonPointer,
      jsonPointerPointer,
      violations,
    );
    final Object? raw_reason = rawMap['reason'];
    final String? _reason = _boundaryAs<String>(
      raw_reason,
      reasonPointer,
      violations,
    );
    final Object? raw_targetApi = rawMap['targetApi'];
    final String? _targetApi = _boundaryAs<String>(
      raw_targetApi,
      targetApiPointer,
      violations,
    );
    final Object? raw_kind = rawMap['kind'];
    final UiMigrationDiagnosticKind? _kind =
        ZorphyPatchWire.enumByName<UiMigrationDiagnosticKind>(
          UiMigrationDiagnosticKind.values,
          raw_kind,
          kindPointer,
          violations,
        );
    if (violations.isNotEmpty) {
      return BoundaryErr<UiMigrationDiagnostic>(
        targetType: 'UiMigrationDiagnostic',
        violations: violations,
      );
    }
    return BoundaryOk<UiMigrationDiagnostic>(
      UiMigrationDiagnostic.fromTrusted(
        document: _document!,
        jsonPointer: _jsonPointer!,
        reason: _reason!,
        targetApi: _targetApi!,
        kind: _kind!,
      ),
    );
  }

  Map<String, Object?> toWire({
    int depth = 0,
    int maxDepth = 64,
  }) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UiMigrationDiagnostic',
      );
    }
    final map = <String, Object?>{};
    map['document'] = this.document;
    map['jsonPointer'] = this.jsonPointer;
    map['reason'] = this.reason;
    map['targetApi'] = this.targetApi;
    map['kind'] = EnumName(this.kind).name;
    return map;
  }

  static ZorphyBoundaryResult<UiMigrationDiagnostic> fromJson(
    Map<String, dynamic> json,
  ) {
    return UiMigrationDiagnostic.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UiMigrationDiagnostic].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UiMigrationDiagnostic, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      documentPointer => ZorphyLens<UiMigrationDiagnostic, Object?>(
        path: documentPointer,
        get: (root) => root.document,
        set: (root, value) => root.copyWith(document: value as String),
      ),
      jsonPointerPointer => ZorphyLens<UiMigrationDiagnostic, Object?>(
        path: jsonPointerPointer,
        get: (root) => root.jsonPointer,
        set: (root, value) => root.copyWith(jsonPointer: value as String),
      ),
      reasonPointer => ZorphyLens<UiMigrationDiagnostic, Object?>(
        path: reasonPointer,
        get: (root) => root.reason,
        set: (root, value) => root.copyWith(reason: value as String),
      ),
      targetApiPointer => ZorphyLens<UiMigrationDiagnostic, Object?>(
        path: targetApiPointer,
        get: (root) => root.targetApi,
        set: (root, value) => root.copyWith(targetApi: value as String),
      ),
      kindPointer => ZorphyLens<UiMigrationDiagnostic, Object?>(
        path: kindPointer,
        get: (root) => root.kind,
        set: (root, value) =>
            root.copyWith(kind: value as UiMigrationDiagnosticKind),
      ),
      _ => null,
    };
  }
}

abstract interface class UiMigrationDiagnosticCopyWith {
  UiMigrationDiagnostic call({
    String? document,
    String? jsonPointer,
    String? reason,
    String? targetApi,
    UiMigrationDiagnosticKind? kind,
  });
}

final class _UiMigrationDiagnosticCopyWith
    implements UiMigrationDiagnosticCopyWith {
  const _UiMigrationDiagnosticCopyWith(this._value);

  final UiMigrationDiagnostic _value;

  @override
  UiMigrationDiagnostic call({
    Object? document,
    Object? jsonPointer,
    Object? reason,
    Object? targetApi,
    Object? kind,
  }) {
    _value;
    return UiMigrationDiagnostic.fromTrusted(
      document: document == null ? _value.document : document as String,
      jsonPointer: jsonPointer == null
          ? _value.jsonPointer
          : jsonPointer as String,
      reason: reason == null ? _value.reason : reason as String,
      targetApi: targetApi == null ? _value.targetApi : targetApi as String,
      kind: kind == null ? _value.kind : kind as UiMigrationDiagnosticKind,
    );
  }
}

class UiMigrationDiagnosticMockData {
  UiMigrationDiagnosticMockData._();

  static UiMigrationDiagnostic single({
    int seed = 0,
    int depth = 0,
  }) {
    return UiMigrationDiagnostic.fromTrusted(
      document: 'document-${seed}',
      jsonPointer: 'jsonpointer-${seed}',
      reason: 'reason-${seed}',
      targetApi: 'targetapi-${seed}',
      kind: UiMigrationDiagnosticKind
          .values[seed % UiMigrationDiagnosticKind.values.length],
    );
  }

  static UiMigrationDiagnostic? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UiMigrationDiagnostic> list({int count = 10}) {
    return List<UiMigrationDiagnostic>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UiMigrationDiagnosticWireFixtures {
  UiMigrationDiagnosticWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UiMigrationDiagnosticMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('document'));
    maps.add(Map<String, Object?>.of(base)..['document'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('jsonPointer'));
    maps.add(Map<String, Object?>.of(base)..['jsonPointer'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('reason'));
    maps.add(Map<String, Object?>.of(base)..['reason'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('targetApi'));
    maps.add(Map<String, Object?>.of(base)..['targetApi'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('kind'));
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

/// Typed lenses over [UiMigrationDiagnostic] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UiMigrationDiagnostic.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UiMigrationDiagnosticLenses {
  const UiMigrationDiagnosticLenses();

  ZorphyLens<UiMigrationDiagnostic, String> get document =>
      const ZorphyLens<UiMigrationDiagnostic, String>(
        path: UiMigrationDiagnostic.documentPointer,
        get: _getDocument,
        set: _setDocument,
      );

  static String _getDocument(UiMigrationDiagnostic root) => root.document;

  static UiMigrationDiagnostic _setDocument(
    UiMigrationDiagnostic root,
    String value,
  ) => root.copyWith(document: value);

  ZorphyLens<UiMigrationDiagnostic, String> get jsonPointer =>
      const ZorphyLens<UiMigrationDiagnostic, String>(
        path: UiMigrationDiagnostic.jsonPointerPointer,
        get: _getJsonPointer,
        set: _setJsonPointer,
      );

  static String _getJsonPointer(UiMigrationDiagnostic root) => root.jsonPointer;

  static UiMigrationDiagnostic _setJsonPointer(
    UiMigrationDiagnostic root,
    String value,
  ) => root.copyWith(jsonPointer: value);

  ZorphyLens<UiMigrationDiagnostic, String> get reason =>
      const ZorphyLens<UiMigrationDiagnostic, String>(
        path: UiMigrationDiagnostic.reasonPointer,
        get: _getReason,
        set: _setReason,
      );

  static String _getReason(UiMigrationDiagnostic root) => root.reason;

  static UiMigrationDiagnostic _setReason(
    UiMigrationDiagnostic root,
    String value,
  ) => root.copyWith(reason: value);

  ZorphyLens<UiMigrationDiagnostic, String> get targetApi =>
      const ZorphyLens<UiMigrationDiagnostic, String>(
        path: UiMigrationDiagnostic.targetApiPointer,
        get: _getTargetApi,
        set: _setTargetApi,
      );

  static String _getTargetApi(UiMigrationDiagnostic root) => root.targetApi;

  static UiMigrationDiagnostic _setTargetApi(
    UiMigrationDiagnostic root,
    String value,
  ) => root.copyWith(targetApi: value);

  ZorphyLens<UiMigrationDiagnostic, UiMigrationDiagnosticKind> get kind =>
      const ZorphyLens<UiMigrationDiagnostic, UiMigrationDiagnosticKind>(
        path: UiMigrationDiagnostic.kindPointer,
        get: _getKind,
        set: _setKind,
      );

  static UiMigrationDiagnosticKind _getKind(UiMigrationDiagnostic root) =>
      root.kind;

  static UiMigrationDiagnostic _setKind(
    UiMigrationDiagnostic root,
    UiMigrationDiagnosticKind value,
  ) => root.copyWith(kind: value);
}

/// Typed field descriptors over [UiMigrationDiagnostic] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UiMigrationDiagnosticFields.all`.
abstract final class UiMigrationDiagnosticFields {
  static const ZorphyField<UiMigrationDiagnostic, String> document =
      ZorphyField<UiMigrationDiagnostic, String>(
        name: 'document',
        jsonKey: 'document',
        pointer: UiMigrationDiagnostic.documentPointer,
        get: _getDocument,
        set: _setDocument,
      );

  static const ZorphyField<UiMigrationDiagnostic, String> jsonPointer =
      ZorphyField<UiMigrationDiagnostic, String>(
        name: 'jsonPointer',
        jsonKey: 'jsonPointer',
        pointer: UiMigrationDiagnostic.jsonPointerPointer,
        get: _getJsonPointer,
        set: _setJsonPointer,
      );

  static const ZorphyField<UiMigrationDiagnostic, String> reason =
      ZorphyField<UiMigrationDiagnostic, String>(
        name: 'reason',
        jsonKey: 'reason',
        pointer: UiMigrationDiagnostic.reasonPointer,
        get: _getReason,
        set: _setReason,
      );

  static const ZorphyField<UiMigrationDiagnostic, String> targetApi =
      ZorphyField<UiMigrationDiagnostic, String>(
        name: 'targetApi',
        jsonKey: 'targetApi',
        pointer: UiMigrationDiagnostic.targetApiPointer,
        get: _getTargetApi,
        set: _setTargetApi,
      );

  static const ZorphyField<UiMigrationDiagnostic, UiMigrationDiagnosticKind>
  kind = ZorphyField<UiMigrationDiagnostic, UiMigrationDiagnosticKind>(
    name: 'kind',
    jsonKey: 'kind',
    pointer: UiMigrationDiagnostic.kindPointer,
    get: _getKind,
    set: _setKind,
  );

  static final List<ZorphyField<UiMigrationDiagnostic, Object?>> all =
      List.unmodifiable(
        [
          document.asObject,
          jsonPointer.asObject,
          reason.asObject,
          targetApi.asObject,
          kind.asObject,
        ],
      );

  static String _getDocument(UiMigrationDiagnostic root) => root.document;

  static UiMigrationDiagnostic _setDocument(
    UiMigrationDiagnostic root,
    String value,
  ) => root.copyWith(document: value);

  static String _getJsonPointer(UiMigrationDiagnostic root) => root.jsonPointer;

  static UiMigrationDiagnostic _setJsonPointer(
    UiMigrationDiagnostic root,
    String value,
  ) => root.copyWith(jsonPointer: value);

  static String _getReason(UiMigrationDiagnostic root) => root.reason;

  static UiMigrationDiagnostic _setReason(
    UiMigrationDiagnostic root,
    String value,
  ) => root.copyWith(reason: value);

  static String _getTargetApi(UiMigrationDiagnostic root) => root.targetApi;

  static UiMigrationDiagnostic _setTargetApi(
    UiMigrationDiagnostic root,
    String value,
  ) => root.copyWith(targetApi: value);

  static UiMigrationDiagnosticKind _getKind(UiMigrationDiagnostic root) =>
      root.kind;

  static UiMigrationDiagnostic _setKind(
    UiMigrationDiagnostic root,
    UiMigrationDiagnosticKind value,
  ) => root.copyWith(kind: value);
}

/// The reflection-free value descriptor for [UiMigrationDiagnostic] (arrrrny/zorphy#1167).
final class _UiMigrationDiagnosticDescriptor
    implements ZorphyValueDescriptor<UiMigrationDiagnostic> {
  const _UiMigrationDiagnosticDescriptor._();

  static final List<ZorphyDescriptorField<UiMigrationDiagnostic, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<UiMigrationDiagnostic, Object?>(
      'document',
      (entity) => entity.document,
      (entity, value) => entity.copyWith(document: value as String),
    )),
    (ZorphyDescriptorField<UiMigrationDiagnostic, Object?>(
      'jsonPointer',
      (entity) => entity.jsonPointer,
      (entity, value) => entity.copyWith(jsonPointer: value as String),
    )),
    (ZorphyDescriptorField<UiMigrationDiagnostic, Object?>(
      'reason',
      (entity) => entity.reason,
      (entity, value) => entity.copyWith(reason: value as String),
    )),
    (ZorphyDescriptorField<UiMigrationDiagnostic, Object?>(
      'targetApi',
      (entity) => entity.targetApi,
      (entity, value) => entity.copyWith(targetApi: value as String),
    )),
    (ZorphyDescriptorField<UiMigrationDiagnostic, Object?>(
      'kind',
      (entity) => entity.kind,
      (entity, value) =>
          entity.copyWith(kind: value as UiMigrationDiagnosticKind),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UiMigrationDiagnostic.documentPointer,
    UiMigrationDiagnostic.jsonPointerPointer,
    UiMigrationDiagnostic.reasonPointer,
    UiMigrationDiagnostic.targetApiPointer,
    UiMigrationDiagnostic.kindPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UiMigrationDiagnostic.documentPointer,
    UiMigrationDiagnostic.jsonPointerPointer,
    UiMigrationDiagnostic.reasonPointer,
    UiMigrationDiagnostic.targetApiPointer,
    UiMigrationDiagnostic.kindPointer,
  ];

  String get typeName {
    return 'UiMigrationDiagnostic';
  }

  List<ZorphyDescriptorField<UiMigrationDiagnostic, Object?>> get fields {
    return [
      ZorphyDescriptorField<UiMigrationDiagnostic, Object?>(
        'document',
        (entity) => entity.document,
        (entity, value) => entity.copyWith(document: value as String),
      ),
      ZorphyDescriptorField<UiMigrationDiagnostic, Object?>(
        'jsonPointer',
        (entity) => entity.jsonPointer,
        (entity, value) => entity.copyWith(jsonPointer: value as String),
      ),
      ZorphyDescriptorField<UiMigrationDiagnostic, Object?>(
        'reason',
        (entity) => entity.reason,
        (entity, value) => entity.copyWith(reason: value as String),
      ),
      ZorphyDescriptorField<UiMigrationDiagnostic, Object?>(
        'targetApi',
        (entity) => entity.targetApi,
        (entity, value) => entity.copyWith(targetApi: value as String),
      ),
      ZorphyDescriptorField<UiMigrationDiagnostic, Object?>(
        'kind',
        (entity) => entity.kind,
        (entity, value) =>
            entity.copyWith(kind: value as UiMigrationDiagnosticKind),
      ),
    ];
  }

  Map<String, Object?> toWire(UiMigrationDiagnostic entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UiMigrationDiagnostic> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UiMigrationDiagnostic.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<UiMigrationDiagnostic, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<UiMigrationDiagnostic, Object?>?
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
