// dart format width=80
part of 'ui_theme_tokens.dart';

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

final class UiColorToken
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UiColorToken.fromTrusted({
    required this.name,
    this.alpha,
  });

  final String name;

  final int? alpha;

  static const UiColorTokenLenses lenses = UiColorTokenLenses();

  static const ZorphyValueDescriptor<UiColorToken> descriptor =
      _UiColorTokenDescriptor._();

  static const String namePointer = '/name';

  static const String alphaPointer = '/alpha';

  UiColorTokenCopyWith get copyWith => _UiColorTokenCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UiColorToken &&
        this.name == other.name &&
        this.alpha == other.alpha;
  }

  @override
  int get hashCode => Object.hashAll([name, alpha]);

  @override
  String toString() => 'UiColorToken(name: ${name}, alpha: ${alpha})';

  static ZorphyBoundaryResult<UiColorToken> fromWire(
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
      return BoundaryErr<UiColorToken>(
        targetType: 'UiColorToken',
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
        if (!<String>{'name', 'alpha'}.contains(key)) {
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
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_alpha = rawMap['alpha'];
    int? _alpha;
    if (raw_alpha != null) {
      _alpha = _boundaryAs<int>(raw_alpha, alphaPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<UiColorToken>(
        targetType: 'UiColorToken',
        violations: violations,
      );
    }
    return BoundaryOk<UiColorToken>(
      UiColorToken.fromTrusted(name: _name!, alpha: _alpha),
    );
  }

  Map<String, Object?> toWire({
    int depth = 0,
    int maxDepth = 64,
  }) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UiColorToken',
      );
    }
    final map = <String, Object?>{};
    map['name'] = this.name;
    final _alpha = this.alpha;
    if (_alpha != null) {
      map['alpha'] = _alpha;
    }
    return map;
  }

  static ZorphyBoundaryResult<UiColorToken> fromJson(
    Map<String, dynamic> json,
  ) {
    return UiColorToken.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UiColorToken].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UiColorToken, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      namePointer => ZorphyLens<UiColorToken, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      alphaPointer => ZorphyLens<UiColorToken, Object?>(
        path: alphaPointer,
        get: (root) => root.alpha,
        set: (root, value) => root.copyWith(alpha: value as int?),
      ),
      _ => null,
    };
  }
}

abstract interface class UiColorTokenCopyWith {
  UiColorToken call({
    String? name,
    Object? alpha = _sentinel,
  });
}

final class _UiColorTokenCopyWith implements UiColorTokenCopyWith {
  const _UiColorTokenCopyWith(this._value);

  final UiColorToken _value;

  @override
  UiColorToken call({
    Object? name,
    Object? alpha = _sentinel,
  }) {
    _value;
    return UiColorToken.fromTrusted(
      name: name == null ? _value.name : name as String,
      alpha: _zorphyCopyWithIdentical(alpha, _sentinel)
          ? _value.alpha
          : alpha as int?,
    );
  }
}

class UiColorTokenMockData {
  UiColorTokenMockData._();

  static UiColorToken single({
    int seed = 0,
    int depth = 0,
  }) {
    return UiColorToken.fromTrusted(
      name: 'name-${seed}',
      alpha: seed % 97 + 918,
    );
  }

  static UiColorToken? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UiColorToken> list({int count = 10}) {
    return List<UiColorToken>.generate(count, (index) => single(seed: index));
  }
}

class UiColorTokenWireFixtures {
  UiColorTokenWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UiColorTokenMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['alpha'] = 'not-an-int');
    return maps;
  }
}

final class UiTypographyToken
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UiTypographyToken.fromTrusted({required this.name});

  final String name;

  static const UiTypographyTokenLenses lenses = UiTypographyTokenLenses();

  static const ZorphyValueDescriptor<UiTypographyToken> descriptor =
      _UiTypographyTokenDescriptor._();

  static const String namePointer = '/name';

  UiTypographyTokenCopyWith get copyWith => _UiTypographyTokenCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UiTypographyToken && this.name == other.name;
  }

  @override
  int get hashCode => Object.hashAll([name]);

  @override
  String toString() => 'UiTypographyToken(name: ${name})';

  static ZorphyBoundaryResult<UiTypographyToken> fromWire(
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
      return BoundaryErr<UiTypographyToken>(
        targetType: 'UiTypographyToken',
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
        if (!<String>{'name'}.contains(key)) {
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
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<UiTypographyToken>(
        targetType: 'UiTypographyToken',
        violations: violations,
      );
    }
    return BoundaryOk<UiTypographyToken>(
      UiTypographyToken.fromTrusted(name: _name!),
    );
  }

  Map<String, Object?> toWire({
    int depth = 0,
    int maxDepth = 64,
  }) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UiTypographyToken',
      );
    }
    final map = <String, Object?>{};
    map['name'] = this.name;
    return map;
  }

  static ZorphyBoundaryResult<UiTypographyToken> fromJson(
    Map<String, dynamic> json,
  ) {
    return UiTypographyToken.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UiTypographyToken].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UiTypographyToken, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      namePointer => ZorphyLens<UiTypographyToken, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class UiTypographyTokenCopyWith {
  UiTypographyToken call({String? name});
}

final class _UiTypographyTokenCopyWith implements UiTypographyTokenCopyWith {
  const _UiTypographyTokenCopyWith(this._value);

  final UiTypographyToken _value;

  @override
  UiTypographyToken call({Object? name}) {
    _value;
    return UiTypographyToken.fromTrusted(
      name: name == null ? _value.name : name as String,
    );
  }
}

class UiTypographyTokenMockData {
  UiTypographyTokenMockData._();

  static UiTypographyToken single({
    int seed = 0,
    int depth = 0,
  }) {
    return UiTypographyToken.fromTrusted(name: 'name-${seed}');
  }

  static UiTypographyToken? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UiTypographyToken> list({int count = 10}) {
    return List<UiTypographyToken>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class UiTypographyTokenWireFixtures {
  UiTypographyTokenWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UiTypographyTokenMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('name'));
    maps.add(Map<String, Object?>.of(base)..['name'] = 12345);
    return maps;
  }
}

final class UiSpacing implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UiSpacing.fromTrusted({
    this.xs,
    this.sm,
    this.md,
    this.lg,
    this.xl,
    this.xxl,
  });

  final double? xs;

  final double? sm;

  final double? md;

  final double? lg;

  final double? xl;

  final double? xxl;

  static const UiSpacingLenses lenses = UiSpacingLenses();

  static const ZorphyValueDescriptor<UiSpacing> descriptor =
      _UiSpacingDescriptor._();

  static const String xsPointer = '/xs';

  static const String smPointer = '/sm';

  static const String mdPointer = '/md';

  static const String lgPointer = '/lg';

  static const String xlPointer = '/xl';

  static const String xxlPointer = '/xxl';

  UiSpacingCopyWith get copyWith => _UiSpacingCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UiSpacing &&
        this.xs == other.xs &&
        this.sm == other.sm &&
        this.md == other.md &&
        this.lg == other.lg &&
        this.xl == other.xl &&
        this.xxl == other.xxl;
  }

  @override
  int get hashCode => Object.hashAll([xs, sm, md, lg, xl, xxl]);

  @override
  String toString() =>
      'UiSpacing(xs: ${xs}, sm: ${sm}, md: ${md}, lg: ${lg}, xl: ${xl}, xxl: ${xxl})';

  static ZorphyBoundaryResult<UiSpacing> fromWire(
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
      return BoundaryErr<UiSpacing>(
        targetType: 'UiSpacing',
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
        if (!<String>{'xs', 'sm', 'md', 'lg', 'xl', 'xxl'}.contains(key)) {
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
    final Object? raw_xs = rawMap['xs'];
    double? _xs;
    if (raw_xs != null) {
      _xs = _boundaryDouble(raw_xs, xsPointer, violations);
    }
    final Object? raw_sm = rawMap['sm'];
    double? _sm;
    if (raw_sm != null) {
      _sm = _boundaryDouble(raw_sm, smPointer, violations);
    }
    final Object? raw_md = rawMap['md'];
    double? _md;
    if (raw_md != null) {
      _md = _boundaryDouble(raw_md, mdPointer, violations);
    }
    final Object? raw_lg = rawMap['lg'];
    double? _lg;
    if (raw_lg != null) {
      _lg = _boundaryDouble(raw_lg, lgPointer, violations);
    }
    final Object? raw_xl = rawMap['xl'];
    double? _xl;
    if (raw_xl != null) {
      _xl = _boundaryDouble(raw_xl, xlPointer, violations);
    }
    final Object? raw_xxl = rawMap['xxl'];
    double? _xxl;
    if (raw_xxl != null) {
      _xxl = _boundaryDouble(raw_xxl, xxlPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<UiSpacing>(
        targetType: 'UiSpacing',
        violations: violations,
      );
    }
    return BoundaryOk<UiSpacing>(
      UiSpacing.fromTrusted(
        xs: _xs,
        sm: _sm,
        md: _md,
        lg: _lg,
        xl: _xl,
        xxl: _xxl,
      ),
    );
  }

  Map<String, Object?> toWire({
    int depth = 0,
    int maxDepth = 64,
  }) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UiSpacing',
      );
    }
    final map = <String, Object?>{};
    final _xs = this.xs;
    if (_xs != null) {
      map['xs'] = _xs;
    }
    final _sm = this.sm;
    if (_sm != null) {
      map['sm'] = _sm;
    }
    final _md = this.md;
    if (_md != null) {
      map['md'] = _md;
    }
    final _lg = this.lg;
    if (_lg != null) {
      map['lg'] = _lg;
    }
    final _xl = this.xl;
    if (_xl != null) {
      map['xl'] = _xl;
    }
    final _xxl = this.xxl;
    if (_xxl != null) {
      map['xxl'] = _xxl;
    }
    return map;
  }

  static ZorphyBoundaryResult<UiSpacing> fromJson(Map<String, dynamic> json) {
    return UiSpacing.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UiSpacing].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UiSpacing, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      xsPointer => ZorphyLens<UiSpacing, Object?>(
        path: xsPointer,
        get: (root) => root.xs,
        set: (root, value) => root.copyWith(xs: value as double?),
      ),
      smPointer => ZorphyLens<UiSpacing, Object?>(
        path: smPointer,
        get: (root) => root.sm,
        set: (root, value) => root.copyWith(sm: value as double?),
      ),
      mdPointer => ZorphyLens<UiSpacing, Object?>(
        path: mdPointer,
        get: (root) => root.md,
        set: (root, value) => root.copyWith(md: value as double?),
      ),
      lgPointer => ZorphyLens<UiSpacing, Object?>(
        path: lgPointer,
        get: (root) => root.lg,
        set: (root, value) => root.copyWith(lg: value as double?),
      ),
      xlPointer => ZorphyLens<UiSpacing, Object?>(
        path: xlPointer,
        get: (root) => root.xl,
        set: (root, value) => root.copyWith(xl: value as double?),
      ),
      xxlPointer => ZorphyLens<UiSpacing, Object?>(
        path: xxlPointer,
        get: (root) => root.xxl,
        set: (root, value) => root.copyWith(xxl: value as double?),
      ),
      _ => null,
    };
  }
}

abstract interface class UiSpacingCopyWith {
  UiSpacing call({
    Object? xs = _sentinel,
    Object? sm = _sentinel,
    Object? md = _sentinel,
    Object? lg = _sentinel,
    Object? xl = _sentinel,
    Object? xxl = _sentinel,
  });
}

final class _UiSpacingCopyWith implements UiSpacingCopyWith {
  const _UiSpacingCopyWith(this._value);

  final UiSpacing _value;

  @override
  UiSpacing call({
    Object? xs = _sentinel,
    Object? sm = _sentinel,
    Object? md = _sentinel,
    Object? lg = _sentinel,
    Object? xl = _sentinel,
    Object? xxl = _sentinel,
  }) {
    _value;
    return UiSpacing.fromTrusted(
      xs: _zorphyCopyWithIdentical(xs, _sentinel) ? _value.xs : xs as double?,
      sm: _zorphyCopyWithIdentical(sm, _sentinel) ? _value.sm : sm as double?,
      md: _zorphyCopyWithIdentical(md, _sentinel) ? _value.md : md as double?,
      lg: _zorphyCopyWithIdentical(lg, _sentinel) ? _value.lg : lg as double?,
      xl: _zorphyCopyWithIdentical(xl, _sentinel) ? _value.xl : xl as double?,
      xxl: _zorphyCopyWithIdentical(xxl, _sentinel)
          ? _value.xxl
          : xxl as double?,
    );
  }
}

class UiSpacingMockData {
  UiSpacingMockData._();

  static UiSpacing single({
    int seed = 0,
    int depth = 0,
  }) {
    return UiSpacing.fromTrusted(
      xs: (seed % 97 + 835).toDouble() + 0.5,
      sm: (seed % 97 + 674).toDouble() + 0.5,
      md: (seed % 97 + 479).toDouble() + 0.5,
      lg: (seed % 97 + 451).toDouble() + 0.5,
      xl: (seed % 97 + 828).toDouble() + 0.5,
      xxl: (seed % 97 + 148).toDouble() + 0.5,
    );
  }

  static UiSpacing? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UiSpacing> list({int count = 10}) {
    return List<UiSpacing>.generate(count, (index) => single(seed: index));
  }
}

class UiSpacingWireFixtures {
  UiSpacingWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return UiSpacingMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['xs'] = 'not-a-number');
    maps.add(Map<String, Object?>.of(base)..['sm'] = 'not-a-number');
    maps.add(Map<String, Object?>.of(base)..['md'] = 'not-a-number');
    maps.add(Map<String, Object?>.of(base)..['lg'] = 'not-a-number');
    maps.add(Map<String, Object?>.of(base)..['xl'] = 'not-a-number');
    maps.add(Map<String, Object?>.of(base)..['xxl'] = 'not-a-number');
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

double? _boundaryDouble(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is double) {
    return value;
  }
  if (value is num) {
    return value.toDouble();
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'double',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [UiColorToken] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UiColorToken.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UiColorTokenLenses {
  const UiColorTokenLenses();

  ZorphyLens<UiColorToken, String> get name =>
      const ZorphyLens<UiColorToken, String>(
        path: UiColorToken.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(UiColorToken root) => root.name;

  static UiColorToken _setName(
    UiColorToken root,
    String value,
  ) => root.copyWith(name: value);

  ZorphyLens<UiColorToken, int?> get alpha =>
      const ZorphyLens<UiColorToken, int?>(
        path: UiColorToken.alphaPointer,
        get: _getAlpha,
        set: _setAlpha,
      );

  static int? _getAlpha(UiColorToken root) => root.alpha;

  static UiColorToken _setAlpha(
    UiColorToken root,
    int? value,
  ) => root.copyWith(alpha: value);
}

/// Typed lenses over [UiTypographyToken] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UiTypographyToken.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UiTypographyTokenLenses {
  const UiTypographyTokenLenses();

  ZorphyLens<UiTypographyToken, String> get name =>
      const ZorphyLens<UiTypographyToken, String>(
        path: UiTypographyToken.namePointer,
        get: _getName,
        set: _setName,
      );

  static String _getName(UiTypographyToken root) => root.name;

  static UiTypographyToken _setName(
    UiTypographyToken root,
    String value,
  ) => root.copyWith(name: value);
}

/// Typed lenses over [UiSpacing] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UiSpacing.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UiSpacingLenses {
  const UiSpacingLenses();

  ZorphyLens<UiSpacing, double?> get xs => const ZorphyLens<UiSpacing, double?>(
    path: UiSpacing.xsPointer,
    get: _getXs,
    set: _setXs,
  );

  static double? _getXs(UiSpacing root) => root.xs;

  static UiSpacing _setXs(
    UiSpacing root,
    double? value,
  ) => root.copyWith(xs: value);

  ZorphyLens<UiSpacing, double?> get sm => const ZorphyLens<UiSpacing, double?>(
    path: UiSpacing.smPointer,
    get: _getSm,
    set: _setSm,
  );

  static double? _getSm(UiSpacing root) => root.sm;

  static UiSpacing _setSm(
    UiSpacing root,
    double? value,
  ) => root.copyWith(sm: value);

  ZorphyLens<UiSpacing, double?> get md => const ZorphyLens<UiSpacing, double?>(
    path: UiSpacing.mdPointer,
    get: _getMd,
    set: _setMd,
  );

  static double? _getMd(UiSpacing root) => root.md;

  static UiSpacing _setMd(
    UiSpacing root,
    double? value,
  ) => root.copyWith(md: value);

  ZorphyLens<UiSpacing, double?> get lg => const ZorphyLens<UiSpacing, double?>(
    path: UiSpacing.lgPointer,
    get: _getLg,
    set: _setLg,
  );

  static double? _getLg(UiSpacing root) => root.lg;

  static UiSpacing _setLg(
    UiSpacing root,
    double? value,
  ) => root.copyWith(lg: value);

  ZorphyLens<UiSpacing, double?> get xl => const ZorphyLens<UiSpacing, double?>(
    path: UiSpacing.xlPointer,
    get: _getXl,
    set: _setXl,
  );

  static double? _getXl(UiSpacing root) => root.xl;

  static UiSpacing _setXl(
    UiSpacing root,
    double? value,
  ) => root.copyWith(xl: value);

  ZorphyLens<UiSpacing, double?> get xxl =>
      const ZorphyLens<UiSpacing, double?>(
        path: UiSpacing.xxlPointer,
        get: _getXxl,
        set: _setXxl,
      );

  static double? _getXxl(UiSpacing root) => root.xxl;

  static UiSpacing _setXxl(
    UiSpacing root,
    double? value,
  ) => root.copyWith(xxl: value);
}

/// Typed field descriptors over [UiColorToken] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UiColorTokenFields.all`.
abstract final class UiColorTokenFields {
  static const ZorphyField<UiColorToken, String> name =
      ZorphyField<UiColorToken, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: UiColorToken.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<UiColorToken, int?> alpha =
      ZorphyField<UiColorToken, int?>(
        name: 'alpha',
        jsonKey: 'alpha',
        pointer: UiColorToken.alphaPointer,
        get: _getAlpha,
        set: _setAlpha,
      );

  static final List<ZorphyField<UiColorToken, Object?>> all = List.unmodifiable(
    [
      name.asObject,
      alpha.asObject,
    ],
  );

  static String _getName(UiColorToken root) => root.name;

  static UiColorToken _setName(
    UiColorToken root,
    String value,
  ) => root.copyWith(name: value);

  static int? _getAlpha(UiColorToken root) => root.alpha;

  static UiColorToken _setAlpha(
    UiColorToken root,
    int? value,
  ) => root.copyWith(alpha: value);
}

/// Typed field descriptors over [UiTypographyToken] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UiTypographyTokenFields.all`.
abstract final class UiTypographyTokenFields {
  static const ZorphyField<UiTypographyToken, String> name =
      ZorphyField<UiTypographyToken, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: UiTypographyToken.namePointer,
        get: _getName,
        set: _setName,
      );

  static final List<ZorphyField<UiTypographyToken, Object?>> all =
      List.unmodifiable(
        [
          name.asObject,
        ],
      );

  static String _getName(UiTypographyToken root) => root.name;

  static UiTypographyToken _setName(
    UiTypographyToken root,
    String value,
  ) => root.copyWith(name: value);
}

/// Typed field descriptors over [UiSpacing] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UiSpacingFields.all`.
abstract final class UiSpacingFields {
  static const ZorphyField<UiSpacing, double?> xs =
      ZorphyField<UiSpacing, double?>(
        name: 'xs',
        jsonKey: 'xs',
        pointer: UiSpacing.xsPointer,
        get: _getXs,
        set: _setXs,
      );

  static const ZorphyField<UiSpacing, double?> sm =
      ZorphyField<UiSpacing, double?>(
        name: 'sm',
        jsonKey: 'sm',
        pointer: UiSpacing.smPointer,
        get: _getSm,
        set: _setSm,
      );

  static const ZorphyField<UiSpacing, double?> md =
      ZorphyField<UiSpacing, double?>(
        name: 'md',
        jsonKey: 'md',
        pointer: UiSpacing.mdPointer,
        get: _getMd,
        set: _setMd,
      );

  static const ZorphyField<UiSpacing, double?> lg =
      ZorphyField<UiSpacing, double?>(
        name: 'lg',
        jsonKey: 'lg',
        pointer: UiSpacing.lgPointer,
        get: _getLg,
        set: _setLg,
      );

  static const ZorphyField<UiSpacing, double?> xl =
      ZorphyField<UiSpacing, double?>(
        name: 'xl',
        jsonKey: 'xl',
        pointer: UiSpacing.xlPointer,
        get: _getXl,
        set: _setXl,
      );

  static const ZorphyField<UiSpacing, double?> xxl =
      ZorphyField<UiSpacing, double?>(
        name: 'xxl',
        jsonKey: 'xxl',
        pointer: UiSpacing.xxlPointer,
        get: _getXxl,
        set: _setXxl,
      );

  static final List<ZorphyField<UiSpacing, Object?>> all = List.unmodifiable(
    [
      xs.asObject,
      sm.asObject,
      md.asObject,
      lg.asObject,
      xl.asObject,
      xxl.asObject,
    ],
  );

  static double? _getXs(UiSpacing root) => root.xs;

  static UiSpacing _setXs(
    UiSpacing root,
    double? value,
  ) => root.copyWith(xs: value);

  static double? _getSm(UiSpacing root) => root.sm;

  static UiSpacing _setSm(
    UiSpacing root,
    double? value,
  ) => root.copyWith(sm: value);

  static double? _getMd(UiSpacing root) => root.md;

  static UiSpacing _setMd(
    UiSpacing root,
    double? value,
  ) => root.copyWith(md: value);

  static double? _getLg(UiSpacing root) => root.lg;

  static UiSpacing _setLg(
    UiSpacing root,
    double? value,
  ) => root.copyWith(lg: value);

  static double? _getXl(UiSpacing root) => root.xl;

  static UiSpacing _setXl(
    UiSpacing root,
    double? value,
  ) => root.copyWith(xl: value);

  static double? _getXxl(UiSpacing root) => root.xxl;

  static UiSpacing _setXxl(
    UiSpacing root,
    double? value,
  ) => root.copyWith(xxl: value);
}

/// The reflection-free value descriptor for [UiColorToken] (arrrrny/zorphy#1167).
final class _UiColorTokenDescriptor
    implements ZorphyValueDescriptor<UiColorToken> {
  const _UiColorTokenDescriptor._();

  static final List<ZorphyDescriptorField<UiColorToken, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<UiColorToken, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
    (ZorphyDescriptorField<UiColorToken, Object?>(
      'alpha',
      (entity) => entity.alpha,
      (entity, value) => entity.copyWith(alpha: value as int?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UiColorToken.namePointer,
    UiColorToken.alphaPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UiColorToken.namePointer,
    UiColorToken.alphaPointer,
  ];

  String get typeName {
    return 'UiColorToken';
  }

  List<ZorphyDescriptorField<UiColorToken, Object?>> get fields {
    return [
      ZorphyDescriptorField<UiColorToken, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
      ZorphyDescriptorField<UiColorToken, Object?>(
        'alpha',
        (entity) => entity.alpha,
        (entity, value) => entity.copyWith(alpha: value as int?),
      ),
    ];
  }

  Map<String, Object?> toWire(UiColorToken entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UiColorToken> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UiColorToken.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<UiColorToken, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<UiColorToken, Object?>? _descriptorByPointer(
    String pointer,
  ) {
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

/// The reflection-free value descriptor for [UiTypographyToken] (arrrrny/zorphy#1167).
final class _UiTypographyTokenDescriptor
    implements ZorphyValueDescriptor<UiTypographyToken> {
  const _UiTypographyTokenDescriptor._();

  static final List<ZorphyDescriptorField<UiTypographyToken, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<UiTypographyToken, Object?>(
      'name',
      (entity) => entity.name,
      (entity, value) => entity.copyWith(name: value as String),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UiTypographyToken.namePointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UiTypographyToken.namePointer,
  ];

  String get typeName {
    return 'UiTypographyToken';
  }

  List<ZorphyDescriptorField<UiTypographyToken, Object?>> get fields {
    return [
      ZorphyDescriptorField<UiTypographyToken, Object?>(
        'name',
        (entity) => entity.name,
        (entity, value) => entity.copyWith(name: value as String),
      ),
    ];
  }

  Map<String, Object?> toWire(UiTypographyToken entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UiTypographyToken> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UiTypographyToken.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<UiTypographyToken, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<UiTypographyToken, Object?>?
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

/// The reflection-free value descriptor for [UiSpacing] (arrrrny/zorphy#1167).
final class _UiSpacingDescriptor implements ZorphyValueDescriptor<UiSpacing> {
  const _UiSpacingDescriptor._();

  static final List<ZorphyDescriptorField<UiSpacing, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<UiSpacing, Object?>(
      'xs',
      (entity) => entity.xs,
      (entity, value) => entity.copyWith(xs: value as double?),
    )),
    (ZorphyDescriptorField<UiSpacing, Object?>(
      'sm',
      (entity) => entity.sm,
      (entity, value) => entity.copyWith(sm: value as double?),
    )),
    (ZorphyDescriptorField<UiSpacing, Object?>(
      'md',
      (entity) => entity.md,
      (entity, value) => entity.copyWith(md: value as double?),
    )),
    (ZorphyDescriptorField<UiSpacing, Object?>(
      'lg',
      (entity) => entity.lg,
      (entity, value) => entity.copyWith(lg: value as double?),
    )),
    (ZorphyDescriptorField<UiSpacing, Object?>(
      'xl',
      (entity) => entity.xl,
      (entity, value) => entity.copyWith(xl: value as double?),
    )),
    (ZorphyDescriptorField<UiSpacing, Object?>(
      'xxl',
      (entity) => entity.xxl,
      (entity, value) => entity.copyWith(xxl: value as double?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    UiSpacing.xsPointer,
    UiSpacing.smPointer,
    UiSpacing.mdPointer,
    UiSpacing.lgPointer,
    UiSpacing.xlPointer,
    UiSpacing.xxlPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    UiSpacing.xsPointer,
    UiSpacing.smPointer,
    UiSpacing.mdPointer,
    UiSpacing.lgPointer,
    UiSpacing.xlPointer,
    UiSpacing.xxlPointer,
  ];

  String get typeName {
    return 'UiSpacing';
  }

  List<ZorphyDescriptorField<UiSpacing, Object?>> get fields {
    return [
      ZorphyDescriptorField<UiSpacing, Object?>(
        'xs',
        (entity) => entity.xs,
        (entity, value) => entity.copyWith(xs: value as double?),
      ),
      ZorphyDescriptorField<UiSpacing, Object?>(
        'sm',
        (entity) => entity.sm,
        (entity, value) => entity.copyWith(sm: value as double?),
      ),
      ZorphyDescriptorField<UiSpacing, Object?>(
        'md',
        (entity) => entity.md,
        (entity, value) => entity.copyWith(md: value as double?),
      ),
      ZorphyDescriptorField<UiSpacing, Object?>(
        'lg',
        (entity) => entity.lg,
        (entity, value) => entity.copyWith(lg: value as double?),
      ),
      ZorphyDescriptorField<UiSpacing, Object?>(
        'xl',
        (entity) => entity.xl,
        (entity, value) => entity.copyWith(xl: value as double?),
      ),
      ZorphyDescriptorField<UiSpacing, Object?>(
        'xxl',
        (entity) => entity.xxl,
        (entity, value) => entity.copyWith(xxl: value as double?),
      ),
    ];
  }

  Map<String, Object?> toWire(UiSpacing entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UiSpacing> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UiSpacing.fromWire(
      raw,
      mode: mode,
    );
  }

  ZorphyDescriptorField<UiSpacing, Object?>? fieldByPath(String jsonPointer) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<UiSpacing, Object?>? _descriptorByPointer(
    String pointer,
  ) {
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
