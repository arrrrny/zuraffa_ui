// dart format width=80
part of 'slice_preview_diagnostic.dart';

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

final class SlicePreviewDiagnostic
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  /// Mirrors the spec constructor, so a caller can build this value
  /// where a constant is required — an annotation, a `const` default.
  ///
  /// The parameters are FIELD FORMALS: no collection field is copied, so
  /// a mutable collection handed here becomes this value's contents.
  /// Pass an immutable collection, or use [fromTrusted], which snapshots
  /// every collection it is handed.
  const SlicePreviewDiagnostic({
    required this.code,
    required this.path,
    required this.message,
    this.severity = SlicePreviewSeverity.error,
    this.expected,
    this.actual,
    this.hint,
  });

  const SlicePreviewDiagnostic.fromTrusted({
    required this.code,
    required this.path,
    required this.message,
    this.severity = SlicePreviewSeverity.error,
    this.expected,
    this.actual,
    this.hint,
  });

  final SlicePreviewDiagnosticCode code;

  final String path;

  final String message;

  final SlicePreviewSeverity severity;

  final String? expected;

  final String? actual;

  final String? hint;

  static const SlicePreviewDiagnosticLenses lenses =
      SlicePreviewDiagnosticLenses();

  static const ZorphyValueDescriptor<SlicePreviewDiagnostic> descriptor =
      _SlicePreviewDiagnosticDescriptor._();

  static const String codePointer = '/code';

  static const String pathPointer = '/path';

  static const String messagePointer = '/message';

  static const String severityPointer = '/severity';

  static const String expectedPointer = '/expected';

  static const String actualPointer = '/actual';

  static const String hintPointer = '/hint';

  SlicePreviewDiagnosticCopyWith get copyWith =>
      _SlicePreviewDiagnosticCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SlicePreviewDiagnostic &&
        this.code == other.code &&
        this.path == other.path &&
        this.message == other.message &&
        this.severity == other.severity &&
        this.expected == other.expected &&
        this.actual == other.actual &&
        this.hint == other.hint;
  }

  @override
  int get hashCode =>
      Object.hashAll([code, path, message, severity, expected, actual, hint]);

  @override
  String toString() =>
      'SlicePreviewDiagnostic(code: ${code}, path: ${path}, message: ${message}, severity: ${severity}, expected: ${expected}, actual: ${actual}, hint: ${hint})';

  static ZorphyBoundaryResult<SlicePreviewDiagnostic> fromWire(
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
      return BoundaryErr<SlicePreviewDiagnostic>(
        targetType: 'SlicePreviewDiagnostic',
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
          'code',
          'path',
          'message',
          'severity',
          'expected',
          'actual',
          'hint',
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
    final Object? raw_code = rawMap['code'];
    final SlicePreviewDiagnosticCode? _code =
        ZorphyPatchWire.enumByName<SlicePreviewDiagnosticCode>(
          SlicePreviewDiagnosticCode.values,
          raw_code,
          codePointer,
          violations,
        );
    final Object? raw_path = rawMap['path'];
    final String? _path = _boundaryAs<String>(
      raw_path,
      pathPointer,
      violations,
    );
    final Object? raw_message = rawMap['message'];
    final String? _message = _boundaryAs<String>(
      raw_message,
      messagePointer,
      violations,
    );
    final Object? raw_severity = rawMap['severity'];
    SlicePreviewSeverity? _severity;
    if (rawMap.containsKey('severity')) {
      _severity = ZorphyPatchWire.enumByName<SlicePreviewSeverity>(
        SlicePreviewSeverity.values,
        raw_severity,
        severityPointer,
        violations,
      );
    }
    final Object? raw_expected = rawMap['expected'];
    String? _expected;
    if (raw_expected != null) {
      _expected = _boundaryAs<String>(
        raw_expected,
        expectedPointer,
        violations,
      );
    }
    final Object? raw_actual = rawMap['actual'];
    String? _actual;
    if (raw_actual != null) {
      _actual = _boundaryAs<String>(raw_actual, actualPointer, violations);
    }
    final Object? raw_hint = rawMap['hint'];
    String? _hint;
    if (raw_hint != null) {
      _hint = _boundaryAs<String>(raw_hint, hintPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SlicePreviewDiagnostic>(
        targetType: 'SlicePreviewDiagnostic',
        violations: violations,
      );
    }
    return BoundaryOk<SlicePreviewDiagnostic>(
      SlicePreviewDiagnostic.fromTrusted(
        code: _code!,
        path: _path!,
        message: _message!,
        severity: rawMap.containsKey('severity')
            ? _severity!
            : _zorphyDefault_severity(),
        expected: _expected,
        actual: _actual,
        hint: _hint,
      ),
    );
  }

  Map<String, Object?> toWire({
    int depth = 0,
    int maxDepth = 64,
  }) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SlicePreviewDiagnostic',
      );
    }
    final map = <String, Object?>{};
    map['code'] = EnumName(this.code).name;
    map['path'] = this.path;
    map['message'] = this.message;
    map['severity'] = EnumName(this.severity).name;
    final _expected = this.expected;
    if (_expected != null) {
      map['expected'] = _expected;
    }
    final _actual = this.actual;
    if (_actual != null) {
      map['actual'] = _actual;
    }
    final _hint = this.hint;
    if (_hint != null) {
      map['hint'] = _hint;
    }
    return map;
  }

  static SlicePreviewSeverity _zorphyDefault_severity() {
    return SlicePreviewSeverity.error;
  }

  static ZorphyBoundaryResult<SlicePreviewDiagnostic> fromJson(
    Map<String, dynamic> json,
  ) {
    return SlicePreviewDiagnostic.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SlicePreviewDiagnostic].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SlicePreviewDiagnostic, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      codePointer => ZorphyLens<SlicePreviewDiagnostic, Object?>(
        path: codePointer,
        get: (root) => root.code,
        set: (root, value) =>
            root.copyWith(code: value as SlicePreviewDiagnosticCode),
      ),
      pathPointer => ZorphyLens<SlicePreviewDiagnostic, Object?>(
        path: pathPointer,
        get: (root) => root.path,
        set: (root, value) => root.copyWith(path: value as String),
      ),
      messagePointer => ZorphyLens<SlicePreviewDiagnostic, Object?>(
        path: messagePointer,
        get: (root) => root.message,
        set: (root, value) => root.copyWith(message: value as String),
      ),
      severityPointer => ZorphyLens<SlicePreviewDiagnostic, Object?>(
        path: severityPointer,
        get: (root) => root.severity,
        set: (root, value) =>
            root.copyWith(severity: value as SlicePreviewSeverity),
      ),
      expectedPointer => ZorphyLens<SlicePreviewDiagnostic, Object?>(
        path: expectedPointer,
        get: (root) => root.expected,
        set: (root, value) => root.copyWith(expected: value as String?),
      ),
      actualPointer => ZorphyLens<SlicePreviewDiagnostic, Object?>(
        path: actualPointer,
        get: (root) => root.actual,
        set: (root, value) => root.copyWith(actual: value as String?),
      ),
      hintPointer => ZorphyLens<SlicePreviewDiagnostic, Object?>(
        path: hintPointer,
        get: (root) => root.hint,
        set: (root, value) => root.copyWith(hint: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class SlicePreviewDiagnosticCopyWith {
  SlicePreviewDiagnostic call({
    SlicePreviewDiagnosticCode? code,
    String? path,
    String? message,
    SlicePreviewSeverity? severity,
    Object? expected = _sentinel,
    Object? actual = _sentinel,
    Object? hint = _sentinel,
  });
}

final class _SlicePreviewDiagnosticCopyWith
    implements SlicePreviewDiagnosticCopyWith {
  const _SlicePreviewDiagnosticCopyWith(this._value);

  final SlicePreviewDiagnostic _value;

  @override
  SlicePreviewDiagnostic call({
    Object? code,
    Object? path,
    Object? message,
    Object? severity,
    Object? expected = _sentinel,
    Object? actual = _sentinel,
    Object? hint = _sentinel,
  }) {
    _value;
    return SlicePreviewDiagnostic.fromTrusted(
      code: code == null ? _value.code : code as SlicePreviewDiagnosticCode,
      path: path == null ? _value.path : path as String,
      message: message == null ? _value.message : message as String,
      severity: severity == null
          ? _value.severity
          : severity as SlicePreviewSeverity,
      expected: _zorphyCopyWithIdentical(expected, _sentinel)
          ? _value.expected
          : expected as String?,
      actual: _zorphyCopyWithIdentical(actual, _sentinel)
          ? _value.actual
          : actual as String?,
      hint: _zorphyCopyWithIdentical(hint, _sentinel)
          ? _value.hint
          : hint as String?,
    );
  }
}

class SlicePreviewDiagnosticMockData {
  SlicePreviewDiagnosticMockData._();

  static SlicePreviewDiagnostic single({
    int seed = 0,
    int depth = 0,
  }) {
    return SlicePreviewDiagnostic.fromTrusted(
      code: SlicePreviewDiagnosticCode
          .values[seed % SlicePreviewDiagnosticCode.values.length],
      path: 'path-${seed}',
      message: 'message-${seed}',
      severity: SlicePreviewSeverity
          .values[seed % SlicePreviewSeverity.values.length],
      expected: 'expected-${seed}',
      actual: 'actual-${seed}',
      hint: 'hint-${seed}',
    );
  }

  static SlicePreviewDiagnostic? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SlicePreviewDiagnostic> list({int count = 10}) {
    return List<SlicePreviewDiagnostic>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SlicePreviewDiagnosticWireFixtures {
  SlicePreviewDiagnosticWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SlicePreviewDiagnosticMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('code'));
    maps.add(Map<String, Object?>.of(base)..remove('path'));
    maps.add(Map<String, Object?>.of(base)..['path'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('message'));
    maps.add(Map<String, Object?>.of(base)..['message'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['expected'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['actual'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['hint'] = 12345);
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

/// Typed lenses over [SlicePreviewDiagnostic] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SlicePreviewDiagnostic.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SlicePreviewDiagnosticLenses {
  const SlicePreviewDiagnosticLenses();

  ZorphyLens<SlicePreviewDiagnostic, SlicePreviewDiagnosticCode> get code =>
      const ZorphyLens<SlicePreviewDiagnostic, SlicePreviewDiagnosticCode>(
        path: SlicePreviewDiagnostic.codePointer,
        get: _getCode,
        set: _setCode,
      );

  static SlicePreviewDiagnosticCode _getCode(SlicePreviewDiagnostic root) =>
      root.code;

  static SlicePreviewDiagnostic _setCode(
    SlicePreviewDiagnostic root,
    SlicePreviewDiagnosticCode value,
  ) => root.copyWith(code: value);

  ZorphyLens<SlicePreviewDiagnostic, String> get path =>
      const ZorphyLens<SlicePreviewDiagnostic, String>(
        path: SlicePreviewDiagnostic.pathPointer,
        get: _getPath,
        set: _setPath,
      );

  static String _getPath(SlicePreviewDiagnostic root) => root.path;

  static SlicePreviewDiagnostic _setPath(
    SlicePreviewDiagnostic root,
    String value,
  ) => root.copyWith(path: value);

  ZorphyLens<SlicePreviewDiagnostic, String> get message =>
      const ZorphyLens<SlicePreviewDiagnostic, String>(
        path: SlicePreviewDiagnostic.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static String _getMessage(SlicePreviewDiagnostic root) => root.message;

  static SlicePreviewDiagnostic _setMessage(
    SlicePreviewDiagnostic root,
    String value,
  ) => root.copyWith(message: value);

  ZorphyLens<SlicePreviewDiagnostic, SlicePreviewSeverity> get severity =>
      const ZorphyLens<SlicePreviewDiagnostic, SlicePreviewSeverity>(
        path: SlicePreviewDiagnostic.severityPointer,
        get: _getSeverity,
        set: _setSeverity,
      );

  static SlicePreviewSeverity _getSeverity(SlicePreviewDiagnostic root) =>
      root.severity;

  static SlicePreviewDiagnostic _setSeverity(
    SlicePreviewDiagnostic root,
    SlicePreviewSeverity value,
  ) => root.copyWith(severity: value);

  ZorphyLens<SlicePreviewDiagnostic, String?> get expected =>
      const ZorphyLens<SlicePreviewDiagnostic, String?>(
        path: SlicePreviewDiagnostic.expectedPointer,
        get: _getExpected,
        set: _setExpected,
      );

  static String? _getExpected(SlicePreviewDiagnostic root) => root.expected;

  static SlicePreviewDiagnostic _setExpected(
    SlicePreviewDiagnostic root,
    String? value,
  ) => root.copyWith(expected: value);

  ZorphyLens<SlicePreviewDiagnostic, String?> get actual =>
      const ZorphyLens<SlicePreviewDiagnostic, String?>(
        path: SlicePreviewDiagnostic.actualPointer,
        get: _getActual,
        set: _setActual,
      );

  static String? _getActual(SlicePreviewDiagnostic root) => root.actual;

  static SlicePreviewDiagnostic _setActual(
    SlicePreviewDiagnostic root,
    String? value,
  ) => root.copyWith(actual: value);

  ZorphyLens<SlicePreviewDiagnostic, String?> get hint =>
      const ZorphyLens<SlicePreviewDiagnostic, String?>(
        path: SlicePreviewDiagnostic.hintPointer,
        get: _getHint,
        set: _setHint,
      );

  static String? _getHint(SlicePreviewDiagnostic root) => root.hint;

  static SlicePreviewDiagnostic _setHint(
    SlicePreviewDiagnostic root,
    String? value,
  ) => root.copyWith(hint: value);
}

/// Typed field descriptors over [SlicePreviewDiagnostic] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SlicePreviewDiagnosticFields.all`.
abstract final class SlicePreviewDiagnosticFields {
  static const ZorphyField<SlicePreviewDiagnostic, SlicePreviewDiagnosticCode>
  code = ZorphyField<SlicePreviewDiagnostic, SlicePreviewDiagnosticCode>(
    name: 'code',
    jsonKey: 'code',
    pointer: SlicePreviewDiagnostic.codePointer,
    get: _getCode,
    set: _setCode,
  );

  static const ZorphyField<SlicePreviewDiagnostic, String> path =
      ZorphyField<SlicePreviewDiagnostic, String>(
        name: 'path',
        jsonKey: 'path',
        pointer: SlicePreviewDiagnostic.pathPointer,
        get: _getPath,
        set: _setPath,
      );

  static const ZorphyField<SlicePreviewDiagnostic, String> message =
      ZorphyField<SlicePreviewDiagnostic, String>(
        name: 'message',
        jsonKey: 'message',
        pointer: SlicePreviewDiagnostic.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static const ZorphyField<SlicePreviewDiagnostic, SlicePreviewSeverity>
  severity = ZorphyField<SlicePreviewDiagnostic, SlicePreviewSeverity>(
    name: 'severity',
    jsonKey: 'severity',
    pointer: SlicePreviewDiagnostic.severityPointer,
    get: _getSeverity,
    set: _setSeverity,
  );

  static const ZorphyField<SlicePreviewDiagnostic, String?> expected =
      ZorphyField<SlicePreviewDiagnostic, String?>(
        name: 'expected',
        jsonKey: 'expected',
        pointer: SlicePreviewDiagnostic.expectedPointer,
        get: _getExpected,
        set: _setExpected,
      );

  static const ZorphyField<SlicePreviewDiagnostic, String?> actual =
      ZorphyField<SlicePreviewDiagnostic, String?>(
        name: 'actual',
        jsonKey: 'actual',
        pointer: SlicePreviewDiagnostic.actualPointer,
        get: _getActual,
        set: _setActual,
      );

  static const ZorphyField<SlicePreviewDiagnostic, String?> hint =
      ZorphyField<SlicePreviewDiagnostic, String?>(
        name: 'hint',
        jsonKey: 'hint',
        pointer: SlicePreviewDiagnostic.hintPointer,
        get: _getHint,
        set: _setHint,
      );

  static final List<ZorphyField<SlicePreviewDiagnostic, Object?>> all =
      List.unmodifiable(
        [
          code.asObject,
          path.asObject,
          message.asObject,
          severity.asObject,
          expected.asObject,
          actual.asObject,
          hint.asObject,
        ],
      );

  static SlicePreviewDiagnosticCode _getCode(SlicePreviewDiagnostic root) =>
      root.code;

  static SlicePreviewDiagnostic _setCode(
    SlicePreviewDiagnostic root,
    SlicePreviewDiagnosticCode value,
  ) => root.copyWith(code: value);

  static String _getPath(SlicePreviewDiagnostic root) => root.path;

  static SlicePreviewDiagnostic _setPath(
    SlicePreviewDiagnostic root,
    String value,
  ) => root.copyWith(path: value);

  static String _getMessage(SlicePreviewDiagnostic root) => root.message;

  static SlicePreviewDiagnostic _setMessage(
    SlicePreviewDiagnostic root,
    String value,
  ) => root.copyWith(message: value);

  static SlicePreviewSeverity _getSeverity(SlicePreviewDiagnostic root) =>
      root.severity;

  static SlicePreviewDiagnostic _setSeverity(
    SlicePreviewDiagnostic root,
    SlicePreviewSeverity value,
  ) => root.copyWith(severity: value);

  static String? _getExpected(SlicePreviewDiagnostic root) => root.expected;

  static SlicePreviewDiagnostic _setExpected(
    SlicePreviewDiagnostic root,
    String? value,
  ) => root.copyWith(expected: value);

  static String? _getActual(SlicePreviewDiagnostic root) => root.actual;

  static SlicePreviewDiagnostic _setActual(
    SlicePreviewDiagnostic root,
    String? value,
  ) => root.copyWith(actual: value);

  static String? _getHint(SlicePreviewDiagnostic root) => root.hint;

  static SlicePreviewDiagnostic _setHint(
    SlicePreviewDiagnostic root,
    String? value,
  ) => root.copyWith(hint: value);
}

/// The reflection-free value descriptor for [SlicePreviewDiagnostic] (arrrrny/zorphy#1167).
final class _SlicePreviewDiagnosticDescriptor
    implements ZorphyValueDescriptor<SlicePreviewDiagnostic> {
  const _SlicePreviewDiagnosticDescriptor._();

  static final List<ZorphyDescriptorField<SlicePreviewDiagnostic, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<SlicePreviewDiagnostic, Object?>(
      'code',
      (entity) => entity.code,
      (entity, value) =>
          entity.copyWith(code: value as SlicePreviewDiagnosticCode),
    )),
    (ZorphyDescriptorField<SlicePreviewDiagnostic, Object?>(
      'path',
      (entity) => entity.path,
      (entity, value) => entity.copyWith(path: value as String),
    )),
    (ZorphyDescriptorField<SlicePreviewDiagnostic, Object?>(
      'message',
      (entity) => entity.message,
      (entity, value) => entity.copyWith(message: value as String),
    )),
    (ZorphyDescriptorField<SlicePreviewDiagnostic, Object?>(
      'severity',
      (entity) => entity.severity,
      (entity, value) =>
          entity.copyWith(severity: value as SlicePreviewSeverity),
    )),
    (ZorphyDescriptorField<SlicePreviewDiagnostic, Object?>(
      'expected',
      (entity) => entity.expected,
      (entity, value) => entity.copyWith(expected: value as String?),
    )),
    (ZorphyDescriptorField<SlicePreviewDiagnostic, Object?>(
      'actual',
      (entity) => entity.actual,
      (entity, value) => entity.copyWith(actual: value as String?),
    )),
    (ZorphyDescriptorField<SlicePreviewDiagnostic, Object?>(
      'hint',
      (entity) => entity.hint,
      (entity, value) => entity.copyWith(hint: value as String?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    SlicePreviewDiagnostic.codePointer,
    SlicePreviewDiagnostic.pathPointer,
    SlicePreviewDiagnostic.messagePointer,
    SlicePreviewDiagnostic.severityPointer,
    SlicePreviewDiagnostic.expectedPointer,
    SlicePreviewDiagnostic.actualPointer,
    SlicePreviewDiagnostic.hintPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    SlicePreviewDiagnostic.codePointer,
    SlicePreviewDiagnostic.pathPointer,
    SlicePreviewDiagnostic.messagePointer,
    SlicePreviewDiagnostic.severityPointer,
    SlicePreviewDiagnostic.expectedPointer,
    SlicePreviewDiagnostic.actualPointer,
    SlicePreviewDiagnostic.hintPointer,
  ];

  String get typeName {
    return 'SlicePreviewDiagnostic';
  }

  List<ZorphyDescriptorField<SlicePreviewDiagnostic, Object?>> get fields {
    return [
      ZorphyDescriptorField<SlicePreviewDiagnostic, Object?>(
        'code',
        (entity) => entity.code,
        (entity, value) =>
            entity.copyWith(code: value as SlicePreviewDiagnosticCode),
      ),
      ZorphyDescriptorField<SlicePreviewDiagnostic, Object?>(
        'path',
        (entity) => entity.path,
        (entity, value) => entity.copyWith(path: value as String),
      ),
      ZorphyDescriptorField<SlicePreviewDiagnostic, Object?>(
        'message',
        (entity) => entity.message,
        (entity, value) => entity.copyWith(message: value as String),
      ),
      ZorphyDescriptorField<SlicePreviewDiagnostic, Object?>(
        'severity',
        (entity) => entity.severity,
        (entity, value) =>
            entity.copyWith(severity: value as SlicePreviewSeverity),
      ),
      ZorphyDescriptorField<SlicePreviewDiagnostic, Object?>(
        'expected',
        (entity) => entity.expected,
        (entity, value) => entity.copyWith(expected: value as String?),
      ),
      ZorphyDescriptorField<SlicePreviewDiagnostic, Object?>(
        'actual',
        (entity) => entity.actual,
        (entity, value) => entity.copyWith(actual: value as String?),
      ),
      ZorphyDescriptorField<SlicePreviewDiagnostic, Object?>(
        'hint',
        (entity) => entity.hint,
        (entity, value) => entity.copyWith(hint: value as String?),
      ),
    ];
  }

  Map<String, Object?> toWire(SlicePreviewDiagnostic entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SlicePreviewDiagnostic> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SlicePreviewDiagnostic.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<SlicePreviewDiagnostic, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<SlicePreviewDiagnostic, Object?>?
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
