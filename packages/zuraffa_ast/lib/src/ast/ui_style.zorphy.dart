// dart format width=80
part of 'ui_style.dart';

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

final class UiStyle implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UiStyle.fromTrusted({
    this.background,
    this.foreground,
    this.border,
    this.radius,
    this.typography,
    this.spacing,
    this.breakpoints,
    this.flex,
    this.width,
    this.height,
    this.maxWidth,
    this.margin,
    this.alignment,
  });

  final String? background;

  final String? foreground;

  final String? border;

  final double? radius;

  final String? typography;

  final String? spacing;

  final UiBreakpointStyles? breakpoints;

  final int? flex;

  final double? width;

  final double? height;

  final double? maxWidth;

  final Object? margin;

  final String? alignment;

  static const UiStyleLenses lenses = UiStyleLenses();

  static const ZorphyValueDescriptor<UiStyle> descriptor =
      _UiStyleDescriptor._();

  static const String backgroundPointer = '/background';

  static const String foregroundPointer = '/foreground';

  static const String borderPointer = '/border';

  static const String radiusPointer = '/radius';

  static const String typographyPointer = '/typography';

  static const String spacingPointer = '/spacing';

  static const String breakpointsPointer = '/breakpoints';

  static const String flexPointer = '/flex';

  static const String widthPointer = '/width';

  static const String heightPointer = '/height';

  static const String maxWidthPointer = '/maxWidth';

  static const String marginPointer = '/margin';

  static const String alignmentPointer = '/alignment';

  UiStyleCopyWith get copyWith => _UiStyleCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UiStyle &&
        this.background == other.background &&
        this.foreground == other.foreground &&
        this.border == other.border &&
        this.radius == other.radius &&
        this.typography == other.typography &&
        this.spacing == other.spacing &&
        this.breakpoints == other.breakpoints &&
        this.flex == other.flex &&
        this.width == other.width &&
        this.height == other.height &&
        this.maxWidth == other.maxWidth &&
        this.margin == other.margin &&
        this.alignment == other.alignment;
  }

  @override
  int get hashCode => Object.hashAll([
    background,
    foreground,
    border,
    radius,
    typography,
    spacing,
    breakpoints,
    flex,
    width,
    height,
    maxWidth,
    margin,
    alignment,
  ]);

  @override
  String toString() =>
      'UiStyle(background: ${background}, foreground: ${foreground}, border: ${border}, radius: ${radius}, typography: ${typography}, spacing: ${spacing}, breakpoints: ${breakpoints}, flex: ${flex}, width: ${width}, height: ${height}, maxWidth: ${maxWidth}, margin: ${margin}, alignment: ${alignment})';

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
          'typography',
          'spacing',
          'breakpoints',
          'flex',
          'width',
          'height',
          'maxWidth',
          'margin',
          'alignment',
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
    final Object? raw_typography = rawMap['typography'];
    String? _typography;
    if (raw_typography != null) {
      _typography = _boundaryAs<String>(
        raw_typography,
        typographyPointer,
        violations,
      );
    }
    final Object? raw_spacing = rawMap['spacing'];
    String? _spacing;
    if (raw_spacing != null) {
      _spacing = _boundaryAs<String>(raw_spacing, spacingPointer, violations);
    }
    final Object? raw_breakpoints = rawMap['breakpoints'];
    UiBreakpointStyles? _breakpoints;
    if (raw_breakpoints != null) {
      final map_breakpoints = _boundaryObject(
        raw_breakpoints,
        breakpointsPointer,
        violations,
      );
      if (map_breakpoints != null) {
        UiBreakpointStyles.fromWire(
          map_breakpoints,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _breakpoints = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, breakpointsPointer),
          ),
        );
      }
    }
    final Object? raw_flex = rawMap['flex'];
    int? _flex;
    if (raw_flex != null) {
      _flex = _boundaryAs<int>(raw_flex, flexPointer, violations);
    }
    final Object? raw_width = rawMap['width'];
    double? _width;
    if (raw_width != null) {
      _width = _boundaryDouble(raw_width, widthPointer, violations);
    }
    final Object? raw_height = rawMap['height'];
    double? _height;
    if (raw_height != null) {
      _height = _boundaryDouble(raw_height, heightPointer, violations);
    }
    final Object? raw_maxWidth = rawMap['maxWidth'];
    double? _maxWidth;
    if (raw_maxWidth != null) {
      _maxWidth = _boundaryDouble(raw_maxWidth, maxWidthPointer, violations);
    }
    final Object? raw_margin = rawMap['margin'];
    Object? _margin;
    if (raw_margin != null) {
      _margin = _boundaryAs<Object>(raw_margin, marginPointer, violations);
    }
    final Object? raw_alignment = rawMap['alignment'];
    String? _alignment;
    if (raw_alignment != null) {
      _alignment = _boundaryAs<String>(
        raw_alignment,
        alignmentPointer,
        violations,
      );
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
        typography: _typography,
        spacing: _spacing,
        breakpoints: _breakpoints,
        flex: _flex,
        width: _width,
        height: _height,
        maxWidth: _maxWidth,
        margin: _margin,
        alignment: _alignment,
      ),
    );
  }

  Map<String, Object?> toWire({
    int depth = 0,
    int maxDepth = 64,
  }) {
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
    final _typography = this.typography;
    if (_typography != null) {
      map['typography'] = _typography;
    }
    final _spacing = this.spacing;
    if (_spacing != null) {
      map['spacing'] = _spacing;
    }
    final _breakpoints = this.breakpoints;
    if (_breakpoints != null) {
      map['breakpoints'] = _breakpoints.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    final _flex = this.flex;
    if (_flex != null) {
      map['flex'] = _flex;
    }
    final _width = this.width;
    if (_width != null) {
      map['width'] = _width;
    }
    final _height = this.height;
    if (_height != null) {
      map['height'] = _height;
    }
    final _maxWidth = this.maxWidth;
    if (_maxWidth != null) {
      map['maxWidth'] = _maxWidth;
    }
    final _margin = this.margin;
    if (_margin != null) {
      map['margin'] = _margin;
    }
    final _alignment = this.alignment;
    if (_alignment != null) {
      map['alignment'] = _alignment;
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
      typographyPointer => ZorphyLens<UiStyle, Object?>(
        path: typographyPointer,
        get: (root) => root.typography,
        set: (root, value) => root.copyWith(typography: value as String?),
      ),
      spacingPointer => ZorphyLens<UiStyle, Object?>(
        path: spacingPointer,
        get: (root) => root.spacing,
        set: (root, value) => root.copyWith(spacing: value as String?),
      ),
      breakpointsPointer => ZorphyLens<UiStyle, Object?>(
        path: breakpointsPointer,
        get: (root) => root.breakpoints,
        set: (root, value) =>
            root.copyWith(breakpoints: value as UiBreakpointStyles?),
      ),
      flexPointer => ZorphyLens<UiStyle, Object?>(
        path: flexPointer,
        get: (root) => root.flex,
        set: (root, value) => root.copyWith(flex: value as int?),
      ),
      widthPointer => ZorphyLens<UiStyle, Object?>(
        path: widthPointer,
        get: (root) => root.width,
        set: (root, value) => root.copyWith(width: value as double?),
      ),
      heightPointer => ZorphyLens<UiStyle, Object?>(
        path: heightPointer,
        get: (root) => root.height,
        set: (root, value) => root.copyWith(height: value as double?),
      ),
      maxWidthPointer => ZorphyLens<UiStyle, Object?>(
        path: maxWidthPointer,
        get: (root) => root.maxWidth,
        set: (root, value) => root.copyWith(maxWidth: value as double?),
      ),
      marginPointer => ZorphyLens<UiStyle, Object?>(
        path: marginPointer,
        get: (root) => root.margin,
        set: (root, value) => root.copyWith(margin: value),
      ),
      alignmentPointer => ZorphyLens<UiStyle, Object?>(
        path: alignmentPointer,
        get: (root) => root.alignment,
        set: (root, value) => root.copyWith(alignment: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class UiStyleCopyWith {
  UiStyle call({
    Object? background = _sentinel,
    Object? foreground = _sentinel,
    Object? border = _sentinel,
    Object? radius = _sentinel,
    Object? typography = _sentinel,
    Object? spacing = _sentinel,
    Object? breakpoints = _sentinel,
    Object? flex = _sentinel,
    Object? width = _sentinel,
    Object? height = _sentinel,
    Object? maxWidth = _sentinel,
    Object? margin = _sentinel,
    Object? alignment = _sentinel,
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
    Object? typography = _sentinel,
    Object? spacing = _sentinel,
    Object? breakpoints = _sentinel,
    Object? flex = _sentinel,
    Object? width = _sentinel,
    Object? height = _sentinel,
    Object? maxWidth = _sentinel,
    Object? margin = _sentinel,
    Object? alignment = _sentinel,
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
      typography: _zorphyCopyWithIdentical(typography, _sentinel)
          ? _value.typography
          : typography as String?,
      spacing: _zorphyCopyWithIdentical(spacing, _sentinel)
          ? _value.spacing
          : spacing as String?,
      breakpoints: _zorphyCopyWithIdentical(breakpoints, _sentinel)
          ? _value.breakpoints
          : breakpoints as UiBreakpointStyles?,
      flex: _zorphyCopyWithIdentical(flex, _sentinel)
          ? _value.flex
          : flex as int?,
      width: _zorphyCopyWithIdentical(width, _sentinel)
          ? _value.width
          : width as double?,
      height: _zorphyCopyWithIdentical(height, _sentinel)
          ? _value.height
          : height as double?,
      maxWidth: _zorphyCopyWithIdentical(maxWidth, _sentinel)
          ? _value.maxWidth
          : maxWidth as double?,
      margin: _zorphyCopyWithIdentical(margin, _sentinel)
          ? _value.margin
          : margin,
      alignment: _zorphyCopyWithIdentical(alignment, _sentinel)
          ? _value.alignment
          : alignment as String?,
    );
  }
}

class UiStyleMockData {
  UiStyleMockData._();

  static UiStyle single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'UiStyleMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return UiStyle.fromTrusted(
      background: 'background-${seed}',
      foreground: 'foreground-${seed}',
      border: 'border-${seed}',
      radius: (seed % 97 + 498).toDouble() + 0.5,
      typography: 'typography-${seed}',
      spacing: 'spacing-${seed}',
      breakpoints: UiBreakpointStylesMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
      flex: seed % 97 + 721,
      width: (seed % 97 + 854).toDouble() + 0.5,
      height: (seed % 97 + 703).toDouble() + 0.5,
      maxWidth: (seed % 97 + 458).toDouble() + 0.5,
      alignment: 'alignment-${seed}',
    );
  }

  static UiStyle? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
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

final class UiBreakpointStyles
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UiBreakpointStyles.fromTrusted({
    this.compact,
    this.medium,
    this.expanded,
  });

  final UiStyle? compact;

  final UiStyle? medium;

  final UiStyle? expanded;

  static const UiBreakpointStylesLenses lenses = UiBreakpointStylesLenses();

  static const ZorphyValueDescriptor<UiBreakpointStyles> descriptor =
      _UiBreakpointStylesDescriptor._();

  static const String compactPointer = '/compact';

  static const String mediumPointer = '/medium';

  static const String expandedPointer = '/expanded';

  UiBreakpointStylesCopyWith get copyWith => _UiBreakpointStylesCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UiBreakpointStyles &&
        this.compact == other.compact &&
        this.medium == other.medium &&
        this.expanded == other.expanded;
  }

  @override
  int get hashCode => Object.hashAll([compact, medium, expanded]);

  @override
  String toString() =>
      'UiBreakpointStyles(compact: ${compact}, medium: ${medium}, expanded: ${expanded})';

  static ZorphyBoundaryResult<UiBreakpointStyles> fromWire(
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
      return BoundaryErr<UiBreakpointStyles>(
        targetType: 'UiBreakpointStyles',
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
        if (!<String>{'compact', 'medium', 'expanded'}.contains(key)) {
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
    final Object? raw_compact = rawMap['compact'];
    UiStyle? _compact;
    if (raw_compact != null) {
      final map_compact = _boundaryObject(
        raw_compact,
        compactPointer,
        violations,
      );
      if (map_compact != null) {
        UiStyle.fromWire(
          map_compact,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _compact = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, compactPointer),
          ),
        );
      }
    }
    final Object? raw_medium = rawMap['medium'];
    UiStyle? _medium;
    if (raw_medium != null) {
      final map_medium = _boundaryObject(raw_medium, mediumPointer, violations);
      if (map_medium != null) {
        UiStyle.fromWire(
          map_medium,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _medium = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, mediumPointer),
          ),
        );
      }
    }
    final Object? raw_expanded = rawMap['expanded'];
    UiStyle? _expanded;
    if (raw_expanded != null) {
      final map_expanded = _boundaryObject(
        raw_expanded,
        expandedPointer,
        violations,
      );
      if (map_expanded != null) {
        UiStyle.fromWire(
          map_expanded,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _expanded = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, expandedPointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<UiBreakpointStyles>(
        targetType: 'UiBreakpointStyles',
        violations: violations,
      );
    }
    return BoundaryOk<UiBreakpointStyles>(
      UiBreakpointStyles.fromTrusted(
        compact: _compact,
        medium: _medium,
        expanded: _expanded,
      ),
    );
  }

  Map<String, Object?> toWire({
    int depth = 0,
    int maxDepth = 64,
  }) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UiBreakpointStyles',
      );
    }
    final map = <String, Object?>{};
    final _compact = this.compact;
    if (_compact != null) {
      map['compact'] = _compact.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _medium = this.medium;
    if (_medium != null) {
      map['medium'] = _medium.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _expanded = this.expanded;
    if (_expanded != null) {
      map['expanded'] = _expanded.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    return map;
  }

  static ZorphyBoundaryResult<UiBreakpointStyles> fromJson(
    Map<String, dynamic> json,
  ) {
    return UiBreakpointStyles.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UiBreakpointStyles].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UiBreakpointStyles, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      compactPointer => ZorphyLens<UiBreakpointStyles, Object?>(
        path: compactPointer,
        get: (root) => root.compact,
        set: (root, value) => root.copyWith(compact: value as UiStyle?),
      ),
      mediumPointer => ZorphyLens<UiBreakpointStyles, Object?>(
        path: mediumPointer,
        get: (root) => root.medium,
        set: (root, value) => root.copyWith(medium: value as UiStyle?),
      ),
      expandedPointer => ZorphyLens<UiBreakpointStyles, Object?>(
        path: expandedPointer,
        get: (root) => root.expanded,
        set: (root, value) => root.copyWith(expanded: value as UiStyle?),
      ),
      _ => null,
    };
  }
}

abstract interface class UiBreakpointStylesCopyWith {
  UiBreakpointStyles call({
    Object? compact = _sentinel,
    Object? medium = _sentinel,
    Object? expanded = _sentinel,
  });
}

final class _UiBreakpointStylesCopyWith implements UiBreakpointStylesCopyWith {
  const _UiBreakpointStylesCopyWith(this._value);

  final UiBreakpointStyles _value;

  @override
  UiBreakpointStyles call({
    Object? compact = _sentinel,
    Object? medium = _sentinel,
    Object? expanded = _sentinel,
  }) {
    _value;
    return UiBreakpointStyles.fromTrusted(
      compact: _zorphyCopyWithIdentical(compact, _sentinel)
          ? _value.compact
          : compact as UiStyle?,
      medium: _zorphyCopyWithIdentical(medium, _sentinel)
          ? _value.medium
          : medium as UiStyle?,
      expanded: _zorphyCopyWithIdentical(expanded, _sentinel)
          ? _value.expanded
          : expanded as UiStyle?,
    );
  }
}

class UiBreakpointStylesMockData {
  UiBreakpointStylesMockData._();

  static UiBreakpointStyles single({
    int seed = 0,
    int depth = 0,
  }) {
    if (depth > 8) {
      throw UnsupportedError(
        'UiBreakpointStylesMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return UiBreakpointStyles.fromTrusted(
      compact: UiStyleMockData.maybeSingle(seed: seed, depth: depth + 1),
      medium: UiStyleMockData.maybeSingle(seed: seed, depth: depth + 1),
      expanded: UiStyleMockData.maybeSingle(seed: seed, depth: depth + 1),
    );
  }

  static UiBreakpointStyles? maybeSingle({
    int seed = 0,
    int depth = 0,
  }) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UiBreakpointStyles> list({int count = 10}) {
    return List<UiBreakpointStyles>.generate(
      count,
      (index) => single(seed: index),
    );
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

List<FieldViolation> _boundaryPrefix(
  List<FieldViolation> violations,
  String path,
) {
  return violations
      .map(
        (violation) => FieldViolation(
          path: path + violation.path,
          expected: violation.expected,
          actual: violation.actual,
          code: violation.code,
        ),
      )
      .toList();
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

Map<String, Object?>? _boundaryObject(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is Map<String, Object?>) {
    return value;
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'Map<String, Object?>',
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

  static UiStyle _setBackground(
    UiStyle root,
    String? value,
  ) => root.copyWith(background: value);

  ZorphyLens<UiStyle, String?> get foreground =>
      const ZorphyLens<UiStyle, String?>(
        path: UiStyle.foregroundPointer,
        get: _getForeground,
        set: _setForeground,
      );

  static String? _getForeground(UiStyle root) => root.foreground;

  static UiStyle _setForeground(
    UiStyle root,
    String? value,
  ) => root.copyWith(foreground: value);

  ZorphyLens<UiStyle, String?> get border => const ZorphyLens<UiStyle, String?>(
    path: UiStyle.borderPointer,
    get: _getBorder,
    set: _setBorder,
  );

  static String? _getBorder(UiStyle root) => root.border;

  static UiStyle _setBorder(
    UiStyle root,
    String? value,
  ) => root.copyWith(border: value);

  ZorphyLens<UiStyle, double?> get radius => const ZorphyLens<UiStyle, double?>(
    path: UiStyle.radiusPointer,
    get: _getRadius,
    set: _setRadius,
  );

  static double? _getRadius(UiStyle root) => root.radius;

  static UiStyle _setRadius(
    UiStyle root,
    double? value,
  ) => root.copyWith(radius: value);

  ZorphyLens<UiStyle, String?> get typography =>
      const ZorphyLens<UiStyle, String?>(
        path: UiStyle.typographyPointer,
        get: _getTypography,
        set: _setTypography,
      );

  static String? _getTypography(UiStyle root) => root.typography;

  static UiStyle _setTypography(
    UiStyle root,
    String? value,
  ) => root.copyWith(typography: value);

  ZorphyLens<UiStyle, String?> get spacing =>
      const ZorphyLens<UiStyle, String?>(
        path: UiStyle.spacingPointer,
        get: _getSpacing,
        set: _setSpacing,
      );

  static String? _getSpacing(UiStyle root) => root.spacing;

  static UiStyle _setSpacing(
    UiStyle root,
    String? value,
  ) => root.copyWith(spacing: value);

  ZorphyLens<UiStyle, UiBreakpointStyles?> get breakpoints =>
      const ZorphyLens<UiStyle, UiBreakpointStyles?>(
        path: UiStyle.breakpointsPointer,
        get: _getBreakpoints,
        set: _setBreakpoints,
      );

  static UiBreakpointStyles? _getBreakpoints(UiStyle root) => root.breakpoints;

  static UiStyle _setBreakpoints(
    UiStyle root,
    UiBreakpointStyles? value,
  ) => root.copyWith(breakpoints: value);

  ZorphyLens<UiStyle, int?> get flex => const ZorphyLens<UiStyle, int?>(
    path: UiStyle.flexPointer,
    get: _getFlex,
    set: _setFlex,
  );

  static int? _getFlex(UiStyle root) => root.flex;

  static UiStyle _setFlex(
    UiStyle root,
    int? value,
  ) => root.copyWith(flex: value);

  ZorphyLens<UiStyle, double?> get width => const ZorphyLens<UiStyle, double?>(
    path: UiStyle.widthPointer,
    get: _getWidth,
    set: _setWidth,
  );

  static double? _getWidth(UiStyle root) => root.width;

  static UiStyle _setWidth(
    UiStyle root,
    double? value,
  ) => root.copyWith(width: value);

  ZorphyLens<UiStyle, double?> get height => const ZorphyLens<UiStyle, double?>(
    path: UiStyle.heightPointer,
    get: _getHeight,
    set: _setHeight,
  );

  static double? _getHeight(UiStyle root) => root.height;

  static UiStyle _setHeight(
    UiStyle root,
    double? value,
  ) => root.copyWith(height: value);

  ZorphyLens<UiStyle, double?> get maxWidth =>
      const ZorphyLens<UiStyle, double?>(
        path: UiStyle.maxWidthPointer,
        get: _getMaxWidth,
        set: _setMaxWidth,
      );

  static double? _getMaxWidth(UiStyle root) => root.maxWidth;

  static UiStyle _setMaxWidth(
    UiStyle root,
    double? value,
  ) => root.copyWith(maxWidth: value);

  ZorphyLens<UiStyle, Object?> get margin => const ZorphyLens<UiStyle, Object?>(
    path: UiStyle.marginPointer,
    get: _getMargin,
    set: _setMargin,
  );

  static Object? _getMargin(UiStyle root) => root.margin;

  static UiStyle _setMargin(
    UiStyle root,
    Object? value,
  ) => root.copyWith(margin: value);

  ZorphyLens<UiStyle, String?> get alignment =>
      const ZorphyLens<UiStyle, String?>(
        path: UiStyle.alignmentPointer,
        get: _getAlignment,
        set: _setAlignment,
      );

  static String? _getAlignment(UiStyle root) => root.alignment;

  static UiStyle _setAlignment(
    UiStyle root,
    String? value,
  ) => root.copyWith(alignment: value);
}

/// Typed lenses over [UiBreakpointStyles] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UiBreakpointStyles.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UiBreakpointStylesLenses {
  const UiBreakpointStylesLenses();

  ZorphyLens<UiBreakpointStyles, UiStyle?> get compact =>
      const ZorphyLens<UiBreakpointStyles, UiStyle?>(
        path: UiBreakpointStyles.compactPointer,
        get: _getCompact,
        set: _setCompact,
      );

  static UiStyle? _getCompact(UiBreakpointStyles root) => root.compact;

  static UiBreakpointStyles _setCompact(
    UiBreakpointStyles root,
    UiStyle? value,
  ) => root.copyWith(compact: value);

  ZorphyLens<UiBreakpointStyles, UiStyle?> get medium =>
      const ZorphyLens<UiBreakpointStyles, UiStyle?>(
        path: UiBreakpointStyles.mediumPointer,
        get: _getMedium,
        set: _setMedium,
      );

  static UiStyle? _getMedium(UiBreakpointStyles root) => root.medium;

  static UiBreakpointStyles _setMedium(
    UiBreakpointStyles root,
    UiStyle? value,
  ) => root.copyWith(medium: value);

  ZorphyLens<UiBreakpointStyles, UiStyle?> get expanded =>
      const ZorphyLens<UiBreakpointStyles, UiStyle?>(
        path: UiBreakpointStyles.expandedPointer,
        get: _getExpanded,
        set: _setExpanded,
      );

  static UiStyle? _getExpanded(UiBreakpointStyles root) => root.expanded;

  static UiBreakpointStyles _setExpanded(
    UiBreakpointStyles root,
    UiStyle? value,
  ) => root.copyWith(expanded: value);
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

  static const ZorphyField<UiStyle, String?> typography =
      ZorphyField<UiStyle, String?>(
        name: 'typography',
        jsonKey: 'typography',
        pointer: UiStyle.typographyPointer,
        get: _getTypography,
        set: _setTypography,
      );

  static const ZorphyField<UiStyle, String?> spacing =
      ZorphyField<UiStyle, String?>(
        name: 'spacing',
        jsonKey: 'spacing',
        pointer: UiStyle.spacingPointer,
        get: _getSpacing,
        set: _setSpacing,
      );

  static const ZorphyField<UiStyle, UiBreakpointStyles?> breakpoints =
      ZorphyField<UiStyle, UiBreakpointStyles?>(
        name: 'breakpoints',
        jsonKey: 'breakpoints',
        pointer: UiStyle.breakpointsPointer,
        get: _getBreakpoints,
        set: _setBreakpoints,
      );

  static const ZorphyField<UiStyle, int?> flex = ZorphyField<UiStyle, int?>(
    name: 'flex',
    jsonKey: 'flex',
    pointer: UiStyle.flexPointer,
    get: _getFlex,
    set: _setFlex,
  );

  static const ZorphyField<UiStyle, double?> width =
      ZorphyField<UiStyle, double?>(
        name: 'width',
        jsonKey: 'width',
        pointer: UiStyle.widthPointer,
        get: _getWidth,
        set: _setWidth,
      );

  static const ZorphyField<UiStyle, double?> height =
      ZorphyField<UiStyle, double?>(
        name: 'height',
        jsonKey: 'height',
        pointer: UiStyle.heightPointer,
        get: _getHeight,
        set: _setHeight,
      );

  static const ZorphyField<UiStyle, double?> maxWidth =
      ZorphyField<UiStyle, double?>(
        name: 'maxWidth',
        jsonKey: 'maxWidth',
        pointer: UiStyle.maxWidthPointer,
        get: _getMaxWidth,
        set: _setMaxWidth,
      );

  static const ZorphyField<UiStyle, Object?> margin =
      ZorphyField<UiStyle, Object?>(
        name: 'margin',
        jsonKey: 'margin',
        pointer: UiStyle.marginPointer,
        get: _getMargin,
        set: _setMargin,
      );

  static const ZorphyField<UiStyle, String?> alignment =
      ZorphyField<UiStyle, String?>(
        name: 'alignment',
        jsonKey: 'alignment',
        pointer: UiStyle.alignmentPointer,
        get: _getAlignment,
        set: _setAlignment,
      );

  static final List<ZorphyField<UiStyle, Object?>> all = List.unmodifiable(
    [
      background.asObject,
      foreground.asObject,
      border.asObject,
      radius.asObject,
      typography.asObject,
      spacing.asObject,
      breakpoints.asObject,
      flex.asObject,
      width.asObject,
      height.asObject,
      maxWidth.asObject,
      margin.asObject,
      alignment.asObject,
    ],
  );

  static String? _getBackground(UiStyle root) => root.background;

  static UiStyle _setBackground(
    UiStyle root,
    String? value,
  ) => root.copyWith(background: value);

  static String? _getForeground(UiStyle root) => root.foreground;

  static UiStyle _setForeground(
    UiStyle root,
    String? value,
  ) => root.copyWith(foreground: value);

  static String? _getBorder(UiStyle root) => root.border;

  static UiStyle _setBorder(
    UiStyle root,
    String? value,
  ) => root.copyWith(border: value);

  static double? _getRadius(UiStyle root) => root.radius;

  static UiStyle _setRadius(
    UiStyle root,
    double? value,
  ) => root.copyWith(radius: value);

  static String? _getTypography(UiStyle root) => root.typography;

  static UiStyle _setTypography(
    UiStyle root,
    String? value,
  ) => root.copyWith(typography: value);

  static String? _getSpacing(UiStyle root) => root.spacing;

  static UiStyle _setSpacing(
    UiStyle root,
    String? value,
  ) => root.copyWith(spacing: value);

  static UiBreakpointStyles? _getBreakpoints(UiStyle root) => root.breakpoints;

  static UiStyle _setBreakpoints(
    UiStyle root,
    UiBreakpointStyles? value,
  ) => root.copyWith(breakpoints: value);

  static int? _getFlex(UiStyle root) => root.flex;

  static UiStyle _setFlex(
    UiStyle root,
    int? value,
  ) => root.copyWith(flex: value);

  static double? _getWidth(UiStyle root) => root.width;

  static UiStyle _setWidth(
    UiStyle root,
    double? value,
  ) => root.copyWith(width: value);

  static double? _getHeight(UiStyle root) => root.height;

  static UiStyle _setHeight(
    UiStyle root,
    double? value,
  ) => root.copyWith(height: value);

  static double? _getMaxWidth(UiStyle root) => root.maxWidth;

  static UiStyle _setMaxWidth(
    UiStyle root,
    double? value,
  ) => root.copyWith(maxWidth: value);

  static Object? _getMargin(UiStyle root) => root.margin;

  static UiStyle _setMargin(
    UiStyle root,
    Object? value,
  ) => root.copyWith(margin: value);

  static String? _getAlignment(UiStyle root) => root.alignment;

  static UiStyle _setAlignment(
    UiStyle root,
    String? value,
  ) => root.copyWith(alignment: value);
}

/// Typed field descriptors over [UiBreakpointStyles] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UiBreakpointStylesFields.all`.
abstract final class UiBreakpointStylesFields {
  static const ZorphyField<UiBreakpointStyles, UiStyle?> compact =
      ZorphyField<UiBreakpointStyles, UiStyle?>(
        name: 'compact',
        jsonKey: 'compact',
        pointer: UiBreakpointStyles.compactPointer,
        get: _getCompact,
        set: _setCompact,
      );

  static const ZorphyField<UiBreakpointStyles, UiStyle?> medium =
      ZorphyField<UiBreakpointStyles, UiStyle?>(
        name: 'medium',
        jsonKey: 'medium',
        pointer: UiBreakpointStyles.mediumPointer,
        get: _getMedium,
        set: _setMedium,
      );

  static const ZorphyField<UiBreakpointStyles, UiStyle?> expanded =
      ZorphyField<UiBreakpointStyles, UiStyle?>(
        name: 'expanded',
        jsonKey: 'expanded',
        pointer: UiBreakpointStyles.expandedPointer,
        get: _getExpanded,
        set: _setExpanded,
      );

  static final List<ZorphyField<UiBreakpointStyles, Object?>> all =
      List.unmodifiable(
        [
          compact.asObject,
          medium.asObject,
          expanded.asObject,
        ],
      );

  static UiStyle? _getCompact(UiBreakpointStyles root) => root.compact;

  static UiBreakpointStyles _setCompact(
    UiBreakpointStyles root,
    UiStyle? value,
  ) => root.copyWith(compact: value);

  static UiStyle? _getMedium(UiBreakpointStyles root) => root.medium;

  static UiBreakpointStyles _setMedium(
    UiBreakpointStyles root,
    UiStyle? value,
  ) => root.copyWith(medium: value);

  static UiStyle? _getExpanded(UiBreakpointStyles root) => root.expanded;

  static UiBreakpointStyles _setExpanded(
    UiBreakpointStyles root,
    UiStyle? value,
  ) => root.copyWith(expanded: value);
}

/// The reflection-free value descriptor for [UiStyle] (arrrrny/zorphy#1167).
final class _UiStyleDescriptor implements ZorphyValueDescriptor<UiStyle> {
  const _UiStyleDescriptor._();

  String get typeName {
    return 'UiStyle';
  }

  List<Field<UiStyle, Object?>> get fields {
    return [
      Field<UiStyle, Object?>(
        'background',
        (entity) => entity.background,
        (entity, value) => entity.copyWith(background: value as String?),
      ),
      Field<UiStyle, Object?>(
        'foreground',
        (entity) => entity.foreground,
        (entity, value) => entity.copyWith(foreground: value as String?),
      ),
      Field<UiStyle, Object?>(
        'border',
        (entity) => entity.border,
        (entity, value) => entity.copyWith(border: value as String?),
      ),
      Field<UiStyle, Object?>(
        'radius',
        (entity) => entity.radius,
        (entity, value) => entity.copyWith(radius: value as double?),
      ),
      Field<UiStyle, Object?>(
        'typography',
        (entity) => entity.typography,
        (entity, value) => entity.copyWith(typography: value as String?),
      ),
      Field<UiStyle, Object?>(
        'spacing',
        (entity) => entity.spacing,
        (entity, value) => entity.copyWith(spacing: value as String?),
      ),
      Field<UiStyle, Object?>(
        'breakpoints',
        (entity) => entity.breakpoints,
        (entity, value) =>
            entity.copyWith(breakpoints: value as UiBreakpointStyles?),
      ),
      Field<UiStyle, Object?>(
        'flex',
        (entity) => entity.flex,
        (entity, value) => entity.copyWith(flex: value as int?),
      ),
      Field<UiStyle, Object?>(
        'width',
        (entity) => entity.width,
        (entity, value) => entity.copyWith(width: value as double?),
      ),
      Field<UiStyle, Object?>(
        'height',
        (entity) => entity.height,
        (entity, value) => entity.copyWith(height: value as double?),
      ),
      Field<UiStyle, Object?>(
        'maxWidth',
        (entity) => entity.maxWidth,
        (entity, value) => entity.copyWith(maxWidth: value as double?),
      ),
      Field<UiStyle, Object?>(
        'margin',
        (entity) => entity.margin,
        (entity, value) => entity.copyWith(margin: value),
      ),
      Field<UiStyle, Object?>(
        'alignment',
        (entity) => entity.alignment,
        (entity, value) => entity.copyWith(alignment: value as String?),
      ),
    ];
  }

  Map<String, Object?> toWire(UiStyle entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UiStyle> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UiStyle.fromWire(raw, mode: mode);
  }

  Field<UiStyle, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}

/// The reflection-free value descriptor for [UiBreakpointStyles] (arrrrny/zorphy#1167).
final class _UiBreakpointStylesDescriptor
    implements ZorphyValueDescriptor<UiBreakpointStyles> {
  const _UiBreakpointStylesDescriptor._();

  String get typeName {
    return 'UiBreakpointStyles';
  }

  List<Field<UiBreakpointStyles, Object?>> get fields {
    return [
      Field<UiBreakpointStyles, Object?>(
        'compact',
        (entity) => entity.compact,
        (entity, value) => entity.copyWith(compact: value as UiStyle?),
      ),
      Field<UiBreakpointStyles, Object?>(
        'medium',
        (entity) => entity.medium,
        (entity, value) => entity.copyWith(medium: value as UiStyle?),
      ),
      Field<UiBreakpointStyles, Object?>(
        'expanded',
        (entity) => entity.expanded,
        (entity, value) => entity.copyWith(expanded: value as UiStyle?),
      ),
    ];
  }

  Map<String, Object?> toWire(UiBreakpointStyles entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UiBreakpointStyles> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UiBreakpointStyles.fromWire(raw, mode: mode);
  }

  Field<UiBreakpointStyles, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}
