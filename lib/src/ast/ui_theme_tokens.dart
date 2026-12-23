// ZUI-003: semantic theme tokens for the dynamic UiNode AST.
//
// An AST style never carries a raw color: it names a semantic token
// (`surface.primary`, `accent.deal`, `text.headline`) and the renderer
// resolves it against the ambient ZfaThemeTokens at render time (FR-5).
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_ast/zuraffa_ast.dart';
import 'package:zuraffa_ui/src/theme/data.dart';

part 'ui_theme_tokens.zorphy.dart';

/// A semantic color reference: a token name plus an optional alpha.
@ZorphyValue()
abstract class $UiColorToken {
  /// Semantic name, e.g. `surface.primary`, `accent.deal`, `text.headline`.
  String get name;

  /// Optional alpha (0-255) applied to the resolved color.
  int? get alpha;
}

/// A semantic typography reference.
@ZorphyValue()
abstract class $UiTypographyToken {
  /// Semantic name, e.g. `text.headline`, `text.body`.
  String get name;
}

/// The spacing scale, in logical pixels.
@ZorphyValue()
abstract class $UiSpacing {
  double? get xs;
  double? get sm;
  double? get md;
  double? get lg;
  double? get xl;
  double? get xxl;
}

/// Named lookup over the [UiSpacing] scale.
extension UiSpacingSteps on UiSpacing {
  /// The step named [name] (`md`, `space.md`, ...), or null when unknown.
  double? step(String name) => switch (name) {
    'xs' || 'space.xs' => xs,
    'sm' || 'space.sm' => sm,
    'md' || 'space.md' => md,
    'lg' || 'space.lg' => lg,
    'xl' || 'space.xl' => xl,
    'xxl' || 'space.xxl' => xxl,
    _ => null,
  };
}

/// Contrast mode of a resolved token set.
enum ZfaContrast { standard, high }

/// One immutable, resolved semantic token set.
///
/// The light and dark sets come from the [ShadThemeData] handed to
/// [ZfaThemeTokens.fromThemeData] (its brightness selects the color scheme);
/// the high-contrast set is the same call with `contrast: ZfaContrast.high`:
/// it promotes muted text, borders and inputs to the foreground, the focus
/// ring to the primary color, and flattens muted surfaces onto the page
/// background so every muted surface reads as foreground-on-page.
@immutable
class ZfaThemeTokens {
  const ZfaThemeTokens({
    required this.colors,
    this.typography = const {},
    this.spacing = defaultSpacing,
    this.brightness = Brightness.light,
    this.contrast = ZfaContrast.standard,
  });

  /// Builds the semantic set of [theme], with optional host overrides.
  factory ZfaThemeTokens.fromThemeData(
    ShadThemeData theme, {
    ZfaContrast contrast = ZfaContrast.standard,
    Map<String, Color> colorOverrides = const {},
    Map<String, TextStyle> typographyOverrides = const {},
    UiSpacing? spacing,
  }) {
    final scheme = theme.colorScheme;
    final colors = <String, Color>{
      for (final entry in scheme.custom.entries) entry.key: entry.value,
      'surface.primary': scheme.background,
      'surface.card': scheme.card,
      'surface.popover': scheme.popover,
      'surface.muted': scheme.muted,
      'surface.secondary': scheme.secondary,
      'text.primary': scheme.foreground,
      'text.headline': scheme.foreground,
      'text.body': scheme.foreground,
      'text.muted': scheme.mutedForeground,
      'text.onPrimary': scheme.primaryForeground,
      'text.onAccent': scheme.accentForeground,
      'text.onDestructive': scheme.destructiveForeground,
      'accent.primary': scheme.primary,
      'accent.secondary': scheme.secondary,
      'accent.deal': scheme.accent,
      'accent.foreground': scheme.accentForeground,
      'accent.muted': scheme.muted,
      'border.default': scheme.border,
      'input.default': scheme.input,
      'ring.focus': scheme.ring,
      'destructive.primary': scheme.destructive,
      'selection.primary': scheme.selection,
      'card.foreground': scheme.cardForeground,
      'popover.foreground': scheme.popoverForeground,
      ...colorOverrides,
    };

    if (contrast == ZfaContrast.high) {
      final foreground = colors['text.primary'];
      final primary = colors['accent.primary'];
      final background = colors['surface.primary'];
      if (foreground != null) {
        colors['text.muted'] = foreground;
        colors['border.default'] = foreground;
        colors['input.default'] = foreground;
      }
      if (primary != null) colors['ring.focus'] = primary;
      // Deliberate: high contrast flattens muted surfaces onto the page
      // background (pinned by test/ast/ui_style_resolution_test.dart).
      if (background != null) colors['surface.muted'] = background;
    }

    final textTheme = theme.textTheme;
    final typography = <String, TextStyle>{
      for (final entry in textTheme.custom.entries) entry.key: entry.value,
      'text.headlineLarge': textTheme.h1Large,
      'text.headline': textTheme.h1,
      'text.title': textTheme.h2,
      'text.subtitle': textTheme.h3,
      'text.section': textTheme.h4,
      'text.body': textTheme.p,
      'text.lead': textTheme.lead,
      'text.large': textTheme.large,
      'text.small': textTheme.small,
      'text.muted': textTheme.muted,
      'text.blockquote': textTheme.blockquote,
      'text.table': textTheme.table,
      'text.list': textTheme.list,
      ...typographyOverrides,
    };

    return ZfaThemeTokens(
      colors: Map<String, Color>.unmodifiable(colors),
      typography: Map<String, TextStyle>.unmodifiable(typography),
      spacing: spacing ?? defaultSpacing,
      brightness: theme.brightness,
      contrast: contrast,
    );
  }

  /// The default 4pt spacing scale.
  static const UiSpacing defaultSpacing = UiSpacing.fromTrusted(
    xs: 4,
    sm: 8,
    md: 16,
    lg: 24,
    xl: 32,
    xxl: 48,
  );

  /// The default semantic set, resolved from a plain [ShadThemeData].
  ///
  /// A host that mounts no `ShadTheme` (a bare widget tree) still gets a
  /// usable token set when `ZfaThemeScope` mounts its default scope.
  static final ZfaThemeTokens defaultTokens = ZfaThemeTokens.fromThemeData(
    ShadThemeData(),
  );

  /// Semantic color table, keyed by dotted name.
  final Map<String, Color> colors;

  /// Semantic text-style table, keyed by dotted name.
  final Map<String, TextStyle> typography;

  /// The spacing scale.
  final UiSpacing spacing;

  /// Brightness the set was resolved for.
  final Brightness brightness;

  /// Contrast mode the set was resolved for.
  final ZfaContrast contrast;

  /// The color registered under [name], or null.
  ///
  /// An unknown name is a typo in a wire AST document, so it is reported in
  /// debug builds instead of silently vanishing at render time.
  Color? color(String name) {
    final color = colors[name];
    assert(() {
      if (color == null) {
        debugPrint('ZfaThemeTokens: unknown color token "$name"');
      }
      return true;
    }());
    return color;
  }

  /// [token]'s color with its alpha applied, or null when unregistered.
  Color? colorOf(UiColorToken token) {
    final color = this.color(token.name);
    if (color == null) return null;
    final alpha = token.alpha;
    return alpha == null ? color : color.withAlpha(alpha);
  }

  /// [token]'s text style, or null when unregistered.
  TextStyle? textStyleOf(UiTypographyToken token) {
    final style = typography[token.name];
    assert(() {
      if (style == null) {
        debugPrint(
          'ZfaThemeTokens: unknown typography token "${token.name}"',
        );
      }
      return true;
    }());
    return style;
  }

  /// The spacing step named [name], or null when unregistered.
  double? spacingOf(String name) {
    final step = spacing.step(name);
    assert(() {
      if (step == null) {
        debugPrint('ZfaThemeTokens: unknown spacing token "$name"');
      }
      return true;
    }());
    return step;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ZfaThemeTokens &&
          brightness == other.brightness &&
          contrast == other.contrast &&
          spacing == other.spacing &&
          mapEquals(colors, other.colors) &&
          mapEquals(typography, other.typography);

  @override
  int get hashCode => Object.hash(
    brightness,
    contrast,
    spacing,
    Object.hashAllUnordered(
      colors.entries.map((e) => Object.hash(e.key, e.value)),
    ),
    Object.hashAllUnordered(
      typography.entries.map((e) => Object.hash(e.key, e.value)),
    ),
  );
}

/// The override [UiBreakpointStyles] selects for `breakpoint`.
extension UiBreakpointStylesSelection on UiBreakpointStyles {
  UiStyle? forBreakpoint(ZfaBreakpoint breakpoint) => switch (breakpoint) {
    ZfaBreakpoint.compact => compact,
    ZfaBreakpoint.medium => medium,
    ZfaBreakpoint.expanded => expanded,
  };
}

/// A [UiStyle] resolved to concrete render values.
@immutable
class ZfaResolvedStyle {
  const ZfaResolvedStyle({
    this.background,
    this.foreground,
    this.border,
    this.radius,
    this.typography,
    this.padding,
    this.margin,
    this.flex,
    this.width,
    this.height,
    this.maxWidth,
    this.alignment,
  });

  /// The layout-only view of [style]: the fields that need no theme tokens.
  ///
  /// [margin] resolves a numeric value or numeric string here; a spacing
  /// token needs a token set and resolves in [UiStyleResolution.resolve].
  factory ZfaResolvedStyle.fromLayout(UiStyle style) {
    final margin = switch (style.margin) {
      final num value => value.toDouble(),
      final String value => double.tryParse(value),
      _ => null,
    };
    return ZfaResolvedStyle(
      flex: style.flex,
      width: style.width,
      height: style.height,
      maxWidth: style.maxWidth,
      margin: margin == null ? null : EdgeInsetsDirectional.all(margin),
      alignment: _alignmentOf(style.alignment),
    );
  }

  final Color? background;
  final Color? foreground;
  final Color? border;
  final double? radius;
  final TextStyle? typography;

  /// Direction-aware padding, safe under RTL.
  final EdgeInsetsDirectional? padding;

  /// Direction-aware outer margin, safe under RTL.
  final EdgeInsetsDirectional? margin;

  /// Flex factor inside a row or column.
  final int? flex;

  /// Fixed width in logical pixels.
  final double? width;

  /// Fixed height in logical pixels.
  final double? height;

  /// Upper bound on width in logical pixels.
  final double? maxWidth;

  /// Alignment inside the occupied space.
  final AlignmentDirectional? alignment;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ZfaResolvedStyle &&
          background == other.background &&
          foreground == other.foreground &&
          border == other.border &&
          radius == other.radius &&
          typography == other.typography &&
          padding == other.padding &&
          margin == other.margin &&
          flex == other.flex &&
          width == other.width &&
          height == other.height &&
          maxWidth == other.maxWidth &&
          alignment == other.alignment;

  @override
  int get hashCode => Object.hash(
    background,
    foreground,
    border,
    radius,
    typography,
    padding,
    margin,
    flex,
    width,
    height,
    maxWidth,
    alignment,
  );
}

/// Breakpoint selection and token resolution for [UiStyle].
extension UiStyleResolution on UiStyle {
  /// This style with the [breakpoint] override merged over it.
  UiStyle forBreakpoint(ZfaBreakpoint breakpoint) {
    final override = breakpoints?.forBreakpoint(breakpoint);
    if (override == null) return this;
    return copyWith(
      background: override.background ?? background,
      foreground: override.foreground ?? foreground,
      border: override.border ?? border,
      radius: override.radius ?? radius,
      typography: override.typography ?? typography,
      spacing: override.spacing ?? spacing,
      flex: override.flex ?? flex,
      width: override.width ?? width,
      height: override.height ?? height,
      maxWidth: override.maxWidth ?? maxWidth,
      margin: override.margin ?? margin,
      alignment: override.alignment ?? alignment,
    );
  }

  /// Resolves the breakpoint-selected style against [tokens].
  ///
  /// [textScaler] is applied to the resolved typography so the AST honors the
  /// platform text scale; spacing stays in logical pixels and resolves to a
  /// direction-aware inset.
  ZfaResolvedStyle resolve(
    ZfaThemeTokens tokens, {
    ZfaBreakpoint? breakpoint,
    TextScaler textScaler = TextScaler.noScaling,
  }) {
    final style = breakpoint == null ? this : forBreakpoint(breakpoint);
    final typography = style.typography == null
        ? null
        : tokens.textStyleOf(
            UiTypographyToken.fromTrusted(name: style.typography!),
          );
    final spacing = style.spacing == null
        ? null
        : tokens.spacingOf(style.spacing!);
    final margin = switch (style.margin) {
      final num value => value.toDouble(),
      final String value => tokens.spacingOf(value) ?? double.tryParse(value),
      _ => null,
    };
    return ZfaResolvedStyle(
      background: style.background == null
          ? null
          : tokens.color(style.background!),
      foreground: style.foreground == null
          ? null
          : tokens.color(style.foreground!),
      border: style.border == null ? null : tokens.color(style.border!),
      radius: style.radius,
      typography: _scaleText(typography, textScaler),
      padding: spacing == null ? null : EdgeInsetsDirectional.all(spacing),
      margin: margin == null ? null : EdgeInsetsDirectional.all(margin),
      flex: style.flex,
      width: style.width,
      height: style.height,
      maxWidth: style.maxWidth,
      alignment: _alignmentOf(style.alignment),
    );
  }
}

/// The direction-aware alignment named [value], or null when absent/unknown.
AlignmentDirectional? _alignmentOf(String? value) => switch (value) {
  'topLeft' => AlignmentDirectional.topStart,
  'topCenter' => AlignmentDirectional.topCenter,
  'topRight' => AlignmentDirectional.topEnd,
  'centerLeft' => AlignmentDirectional.centerStart,
  'center' => AlignmentDirectional.center,
  'centerRight' => AlignmentDirectional.centerEnd,
  'bottomLeft' => AlignmentDirectional.bottomStart,
  'bottomCenter' => AlignmentDirectional.bottomCenter,
  'bottomRight' => AlignmentDirectional.bottomEnd,
  _ => null,
};

TextStyle? _scaleText(TextStyle? style, TextScaler textScaler) {
  if (style == null) return null;
  final size = style.fontSize;
  return size == null
      ? style
      : style.copyWith(fontSize: textScaler.scale(size));
}
