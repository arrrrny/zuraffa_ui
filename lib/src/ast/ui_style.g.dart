// dart format width=80
part of 'ui_style.dart';

// ignore_for_file: UNNECESSARY_CAST
// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class UiStyle implements ZorphyValueBase {
  const UiStyle.fromTrusted({
    this.background,
    this.foreground,
    this.border,
    this.radius,
  });

  final String? background;

  final String? foreground;

  final String? border;

  final double? radius;

  static const UiStyleLenses lenses = UiStyleLenses();

  static const String backgroundPointer = '/background';

  static const String foregroundPointer = '/foreground';

  static const String borderPointer = '/border';

  static const String radiusPointer = '/radius';

  UiStyleCopyWith get copyWith => _UiStyleCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UiStyle &&
        this.background == other.background &&
        this.foreground == other.foreground &&
        this.border == other.border &&
        this.radius == other.radius;
  }

  @override
  int get hashCode => Object.hashAll([background, foreground, border, radius]);

  @override
  String toString() =>
      'UiStyle(background: ${background}, foreground: ${foreground}, border: ${border}, radius: ${radius})';

  static ZorphyBoundaryResult<UiStyle> fromWire(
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
      return BoundaryErr<UiStyle>(
        targetType: 'UiStyle',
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
          'background',
          'foreground',
          'border',
          'radius',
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
    final Object? raw_background = rawMap['background'];
    String? _background;
    if (raw_background != null) {
      _background = _boundaryAs<String>(
        raw_background,
        backgroundPointer,
        violations,
      );
    }
    final Object? raw_foreground = rawMap['foreground'];
    String? _foreground;
    if (raw_foreground != null) {
      _foreground = _boundaryAs<String>(
        raw_foreground,
        foregroundPointer,
        violations,
      );
    }
    final Object? raw_border = rawMap['border'];
    String? _border;
    if (raw_border != null) {
      _border = _boundaryAs<String>(raw_border, borderPointer, violations);
    }
    final Object? raw_radius = rawMap['radius'];
    double? _radius;
    if (raw_radius != null) {
      _radius = _boundaryDouble(raw_radius, radiusPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<UiStyle>(
        targetType: 'UiStyle',
        violations: violations,
      );
    }
    return BoundaryOk<UiStyle>(
      UiStyle.fromTrusted(
        background: _background,
        foreground: _foreground,
        border: _border,
        radius: _radius,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UiStyle',
      );
    }
    final map = <String, Object?>{};
    final _background = this.background;
    if (_background != null) {
      map['background'] = _background;
    }
    final _foreground = this.foreground;
    if (_foreground != null) {
      map['foreground'] = _foreground;
    }
    final _border = this.border;
    if (_border != null) {
      map['border'] = _border;
    }
    final _radius = this.radius;
    if (_radius != null) {
      map['radius'] = _radius;
    }
    return map;
  }

  static ZorphyBoundaryResult<UiStyle> fromJson(Map<String, dynamic> json) {
    return UiStyle.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UiStyle].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UiStyle, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      backgroundPointer => ZorphyLens<UiStyle, Object?>(
        path: backgroundPointer,
        get: (root) => root.background,
        set: (root, value) => root.copyWith(background: value as String?),
      ),
      foregroundPointer => ZorphyLens<UiStyle, Object?>(
        path: foregroundPointer,
        get: (root) => root.foreground,
        set: (root, value) => root.copyWith(foreground: value as String?),
      ),
      borderPointer => ZorphyLens<UiStyle, Object?>(
        path: borderPointer,
        get: (root) => root.border,
        set: (root, value) => root.copyWith(border: value as String?),
      ),
      radiusPointer => ZorphyLens<UiStyle, Object?>(
        path: radiusPointer,
        get: (root) => root.radius,
        set: (root, value) => root.copyWith(radius: value as double?),
      ),
      _ => null,
    };
  }
}

abstract interface class UiStyleCopyWith {
  UiStyle call({
    String? background,
    String? foreground,
    String? border,
    double? radius,
  });
}

final class _UiStyleCopyWith implements UiStyleCopyWith {
  const _UiStyleCopyWith(this._value);

  final UiStyle _value;

  @override
  UiStyle call({
    Object? background = _sentinel,
    Object? foreground = _sentinel,
    Object? border = _sentinel,
    Object? radius = _sentinel,
  }) {
    _value;
    return UiStyle.fromTrusted(
      background: _zorphyCopyWithIdentical(background, _sentinel)
          ? _value.background
          : background as String?,
      foreground: _zorphyCopyWithIdentical(foreground, _sentinel)
          ? _value.foreground
          : foreground as String?,
      border: _zorphyCopyWithIdentical(border, _sentinel)
          ? _value.border
          : border as String?,
      radius: _zorphyCopyWithIdentical(radius, _sentinel)
          ? _value.radius
          : radius as double?,
    );
  }
}

class UiStyleMockData {
  UiStyleMockData._();

  static UiStyle single({int seed = 0, int depth = 0}) {
    return UiStyle.fromTrusted(
      background: 'background-${seed}',
      foreground: 'foreground-${seed}',
      border: 'border-${seed}',
      radius: (seed % 97 + 498).toDouble() + 0.5,
    );
  }

  static UiStyle? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UiStyle> list({int count = 10}) {
    return List<UiStyle>.generate(count, (index) => single(seed: index));
  }
}

String _boundaryDescribe(Object? value) {
  if (value == null) return 'null';
  final text = value.toString();
  final clipped = text.length > 60 ? '${text.substring(0, 60)}…' : text;
  return '${value.runtimeType} ("$clipped")';
}

T? _boundaryAs<T>(Object? value, String path, List<FieldViolation> violations) {
  if (value is T) return value;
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
  if (value is double) return value;
  if (value is num) return value.toDouble();
  violations.add(
    FieldViolation(
      path: path,
      expected: 'double',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [UiStyle] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UiStyle.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UiStyleLenses {
  const UiStyleLenses();

  ZorphyLens<UiStyle, String?> get background =>
      const ZorphyLens<UiStyle, String?>(
        path: UiStyle.backgroundPointer,
        get: _getBackground,
        set: _setBackground,
      );

  static String? _getBackground(UiStyle root) => root.background;

  static UiStyle _setBackground(UiStyle root, String? value) =>
      root.copyWith(background: value);

  ZorphyLens<UiStyle, String?> get foreground =>
      const ZorphyLens<UiStyle, String?>(
        path: UiStyle.foregroundPointer,
        get: _getForeground,
        set: _setForeground,
      );

  static String? _getForeground(UiStyle root) => root.foreground;

  static UiStyle _setForeground(UiStyle root, String? value) =>
      root.copyWith(foreground: value);

  ZorphyLens<UiStyle, String?> get border => const ZorphyLens<UiStyle, String?>(
    path: UiStyle.borderPointer,
    get: _getBorder,
    set: _setBorder,
  );

  static String? _getBorder(UiStyle root) => root.border;

  static UiStyle _setBorder(UiStyle root, String? value) =>
      root.copyWith(border: value);

  ZorphyLens<UiStyle, double?> get radius => const ZorphyLens<UiStyle, double?>(
    path: UiStyle.radiusPointer,
    get: _getRadius,
    set: _setRadius,
  );

  static double? _getRadius(UiStyle root) => root.radius;

  static UiStyle _setRadius(UiStyle root, double? value) =>
      root.copyWith(radius: value);
}

/// Typed field descriptors over [UiStyle] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UiStyleFields.all`.
abstract final class UiStyleFields {
  static const ZorphyField<UiStyle, String?> background =
      ZorphyField<UiStyle, String?>(
        name: 'background',
        jsonKey: 'background',
        pointer: UiStyle.backgroundPointer,
        get: _getBackground,
        set: _setBackground,
      );

  static const ZorphyField<UiStyle, String?> foreground =
      ZorphyField<UiStyle, String?>(
        name: 'foreground',
        jsonKey: 'foreground',
        pointer: UiStyle.foregroundPointer,
        get: _getForeground,
        set: _setForeground,
      );

  static const ZorphyField<UiStyle, String?> border =
      ZorphyField<UiStyle, String?>(
        name: 'border',
        jsonKey: 'border',
        pointer: UiStyle.borderPointer,
        get: _getBorder,
        set: _setBorder,
      );

  static const ZorphyField<UiStyle, double?> radius =
      ZorphyField<UiStyle, double?>(
        name: 'radius',
        jsonKey: 'radius',
        pointer: UiStyle.radiusPointer,
        get: _getRadius,
        set: _setRadius,
      );

  static final List<ZorphyField<UiStyle, Object?>> all = List.unmodifiable([
    background.asObject,
    foreground.asObject,
    border.asObject,
    radius.asObject,
  ]);

  static String? _getBackground(UiStyle root) => root.background;

  static UiStyle _setBackground(UiStyle root, String? value) =>
      root.copyWith(background: value);

  static String? _getForeground(UiStyle root) => root.foreground;

  static UiStyle _setForeground(UiStyle root, String? value) =>
      root.copyWith(foreground: value);

  static String? _getBorder(UiStyle root) => root.border;

  static UiStyle _setBorder(UiStyle root, String? value) =>
      root.copyWith(border: value);

  static double? _getRadius(UiStyle root) => root.radius;

  static UiStyle _setRadius(UiStyle root, double? value) =>
      root.copyWith(radius: value);
}
