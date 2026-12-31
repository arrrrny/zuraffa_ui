// ZUI-003: semantic token and responsive override resolution.
//
// Every assertion runs on the generated surface (`fromTrusted`, `toWire`,
// `fromWire`) plus the plain-Dart resolver: no mirrors, no dynamic maps.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_style.dart';
import 'package:zuraffa_ui/src/ast/ui_theme_tokens.dart';
import 'package:zuraffa_ui/src/ast/zfa_breakpoint.dart';
import 'package:zuraffa_ui/src/registry/zfa_theme_scope.dart';
import 'package:zuraffa_ui/src/theme/color_scheme/slate.dart';
import 'package:zuraffa_ui/src/theme/data.dart';
import 'package:zuraffa_ui/src/widgets/display/display_node_builders.dart';

void main() {
  final lightTheme = ShadThemeData(
    brightness: Brightness.light,
    colorScheme: const ShadSlateColorScheme.light(),
  );
  final darkTheme = ShadThemeData(
    brightness: Brightness.dark,
    colorScheme: const ShadSlateColorScheme.dark(),
  );

  group('ZfaBreakpoint', () {
    test('resolves the 600/840dp contract', () {
      expect(ZfaBreakpoint.fromWidth(0), ZfaBreakpoint.compact);
      expect(ZfaBreakpoint.fromWidth(599.9), ZfaBreakpoint.compact);
      expect(ZfaBreakpoint.fromWidth(600), ZfaBreakpoint.medium);
      expect(ZfaBreakpoint.fromWidth(840), ZfaBreakpoint.medium);
      expect(ZfaBreakpoint.fromWidth(840.1), ZfaBreakpoint.expanded);
      expect(ZfaBreakpoint.fromWidth(1200), ZfaBreakpoint.expanded);
    });
  });

  group('ZfaThemeTokens', () {
    test('maps Shad color, type and spacing tokens to semantic names', () {
      final tokens = ZfaThemeTokens.fromThemeData(lightTheme);
      final scheme = lightTheme.colorScheme;

      expect(tokens.color('surface.primary'), scheme.background);
      expect(tokens.color('text.headline'), scheme.foreground);
      expect(tokens.color('accent.deal'), scheme.accent);
      expect(tokens.color('border.default'), scheme.border);
      expect(
        tokens.textStyleOf(
          const UiTypographyToken.fromTrusted(name: 'text.headline'),
        ),
        lightTheme.textTheme.h1,
      );
      expect(tokens.spacingOf('space.md'), 16);
      expect(tokens.spacingOf('nope'), isNull);
    });

    test('keeps the light and dark sets distinct', () {
      final light = ZfaThemeTokens.fromThemeData(lightTheme);
      final dark = ZfaThemeTokens.fromThemeData(darkTheme);

      expect(light.brightness, Brightness.light);
      expect(dark.brightness, Brightness.dark);
      expect(
        light.color('surface.primary'),
        isNot(dark.color('surface.primary')),
      );
    });

    test('high contrast promotes muted text and borders', () {
      final standard = ZfaThemeTokens.fromThemeData(lightTheme);
      final high = ZfaThemeTokens.fromThemeData(
        lightTheme,
        contrast: ZfaContrast.high,
      );

      expect(high.contrast, ZfaContrast.high);
      expect(high.color('text.muted'), high.color('text.primary'));
      expect(high.color('border.default'), high.color('text.primary'));
      expect(
        standard.color('text.muted'),
        isNot(standard.color('text.primary')),
      );
    });

    test('high contrast flattens muted surfaces onto the background', () {
      final high = ZfaThemeTokens.fromThemeData(
        lightTheme,
        contrast: ZfaContrast.high,
      );

      expect(high.color('surface.muted'), high.color('surface.primary'));
    });

    test('equal token sets share a hashCode', () {
      final a = ZfaThemeTokens.fromThemeData(lightTheme);
      final b = ZfaThemeTokens.fromThemeData(lightTheme);

      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('host overrides win over the theme mapping', () {
      final tokens = ZfaThemeTokens.fromThemeData(
        lightTheme,
        colorOverrides: const {'accent.deal': Color(0xFF00FF00)},
        typographyOverrides: const {'text.headline': TextStyle(fontSize: 42)},
      );

      expect(tokens.color('accent.deal'), const Color(0xFF00FF00));
      expect(
        tokens
            .textStyleOf(
              const UiTypographyToken.fromTrusted(name: 'text.headline'),
            )!
            .fontSize,
        42,
      );
    });

    test('UiColorToken alpha is applied on resolution', () {
      final tokens = ZfaThemeTokens.fromThemeData(lightTheme);
      final resolved = tokens.colorOf(
        const UiColorToken.fromTrusted(name: 'surface.primary', alpha: 128),
      );

      expect(resolved, isNotNull);
      expect(resolved!.a, closeTo(128 / 255, 0.001));
      expect(
        tokens.colorOf(const UiColorToken.fromTrusted(name: 'missing')),
        isNull,
      );
    });
  });

  group('UiStyle responsive overrides', () {
    const base = UiStyle.fromTrusted(
      background: 'surface.primary',
      radius: 4,
    );
    final style = base.copyWith(
      breakpoints: const UiBreakpointStyles.fromTrusted(
        compact: UiStyle.fromTrusted(radius: 2),
        expanded: UiStyle.fromTrusted(
          background: 'accent.deal',
          typography: 'text.headline',
          spacing: 'space.md',
        ),
      ),
    );

    test('selects the override matching the breakpoint', () {
      expect(style.forBreakpoint(ZfaBreakpoint.compact).radius, 2);
      expect(
        style.forBreakpoint(ZfaBreakpoint.compact).background,
        'surface.primary',
      );
      expect(style.forBreakpoint(ZfaBreakpoint.medium).radius, 4);
      expect(
        style.forBreakpoint(ZfaBreakpoint.expanded).background,
        'accent.deal',
      );
    });

    test('merges the layout fields of a breakpoint override', () {
      const layout = UiStyle.fromTrusted(
        flex: 2,
        width: 100,
        margin: 8,
        breakpoints: UiBreakpointStyles.fromTrusted(
          compact: UiStyle.fromTrusted(flex: 0, width: 50, margin: 4),
        ),
      );

      final compact = layout.forBreakpoint(ZfaBreakpoint.compact);
      expect(compact.flex, 0);
      expect(compact.width, 50);
      expect(compact.margin, 4);

      final medium = layout.forBreakpoint(ZfaBreakpoint.medium);
      expect(medium.flex, 2);
      expect(medium.width, 100);
      expect(medium.margin, 8);
    });

    test('resolves tokens after applying the breakpoint override', () {
      final tokens = ZfaThemeTokens.fromThemeData(lightTheme);
      final resolved = style.resolve(
        tokens,
        breakpoint: ZfaBreakpoint.expanded,
      );

      expect(resolved.background, lightTheme.colorScheme.accent);
      expect(resolved.typography, lightTheme.textTheme.h1);
      expect(resolved.padding, const EdgeInsetsDirectional.all(16));
    });
  });

  group('ZfaThemeScope widget resolution', () {
    UiStyle style() => const UiStyle.fromTrusted(
      background: 'surface.primary',
      typography: 'text.headline',
      spacing: 'space.md',
      breakpoints: UiBreakpointStyles.fromTrusted(
        compact: UiStyle.fromTrusted(radius: 2),
        medium: UiStyle.fromTrusted(radius: 6),
        expanded: UiStyle.fromTrusted(radius: 12),
      ),
    );

    Future<ZfaResolvedStyle> resolveAt(
      WidgetTester tester, {
      required double width,
      TextScaler textScaler = TextScaler.noScaling,
      TextDirection direction = TextDirection.ltr,
    }) async {
      late ZfaResolvedStyle resolved;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(
            size: Size(width, 800),
            textScaler: textScaler,
          ),
          child: Directionality(
            textDirection: direction,
            child: ZfaThemeScope(
              tokens: ZfaThemeTokens.fromThemeData(lightTheme),
              child: Builder(
                builder: (context) {
                  resolved = ZfaThemeScope.resolve(context, style());
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        ),
      );
      return resolved;
    }

    testWidgets('picks the breakpoint from the window width', (tester) async {
      expect((await resolveAt(tester, width: 500)).radius, 2);
      expect((await resolveAt(tester, width: 700)).radius, 6);
      expect((await resolveAt(tester, width: 900)).radius, 12);
    });

    testWidgets('applies the ambient text scale', (tester) async {
      final baseFontSize = lightTheme.textTheme.h1.fontSize!;
      final resolved = await resolveAt(
        tester,
        width: 500,
        textScaler: const TextScaler.linear(2),
      );

      expect(resolved.typography!.fontSize, baseFontSize * 2);
    });

    testWidgets('is RTL safe and exposes direction-aware padding', (
      tester,
    ) async {
      final resolved = await resolveAt(
        tester,
        width: 500,
        direction: TextDirection.rtl,
      );

      expect(resolved.padding, isA<EdgeInsetsDirectional>());
      expect(
        resolved.padding!.resolve(TextDirection.rtl),
        const EdgeInsets.all(16),
      );
      expect(
        resolved.padding!.resolve(TextDirection.ltr),
        const EdgeInsets.all(16),
      );
    });

    testWidgets('maybeOf is null outside a scope', (tester) async {
      late ZfaThemeTokens? outside;
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            outside = ZfaThemeScope.maybeOf(context);
            return const SizedBox.shrink();
          },
        ),
      );
      expect(outside, isNull);
    });

    testWidgets('of throws a FlutterError outside a scope', (tester) async {
      late BuildContext captured;
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            captured = context;
            return const SizedBox.shrink();
          },
        ),
      );

      expect(
        () => ZfaThemeScope.of(captured),
        throwsA(
          isA<FlutterError>().having(
            (e) => e.message,
            'message',
            contains('no ZfaThemeScope ancestor'),
          ),
        ),
      );
    });
  });

  group('wire round-trip', () {
    test('UiStyle with breakpoint overrides round-trips', () {
      const style = UiStyle.fromTrusted(
        background: 'surface.primary',
        typography: 'text.headline',
        breakpoints: UiBreakpointStyles.fromTrusted(
          compact: UiStyle.fromTrusted(radius: 2),
        ),
      );
      final decoded = UiStyle.fromWire(style.toWire());

      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, style);
    });

    test('UiSpacing round-trips', () {
      const spacing = UiSpacing.fromTrusted(xs: 4, md: 16, xxl: 48);
      final decoded = UiSpacing.fromWire(spacing.toWire());

      expect(decoded.isOk, isTrue);
      expect(decoded.valueOrNull, spacing);
    });
  });

  group('ZfaTextDisplay text scaling (issue 471)', () {
    testWidgets('renders at baseFontSize * 2, not baseFontSize * 4', (
      tester,
    ) async {
      final baseFontSize = lightTheme.textTheme.h1.fontSize!;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(500, 800),
            textScaler: TextScaler.linear(2),
          ),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: ZfaThemeScope(
              tokens: ZfaThemeTokens.fromThemeData(lightTheme),
              child: const ZfaTextDisplay(
                node: ZfaTextNode.fromTrusted(
                  contractId: 'text.node',
                  template: 'hi',
                  style: UiStyle.fromTrusted(
                    typography: 'text.headline',
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      // `_resolveStyle` must not pre-scale: the resolved typography carries
      // the base size and the ambient TextScaler applies it exactly once.
      final paragraph =
          find.text('hi').evaluate().single.renderObject! as RenderParagraph;
      final effective = paragraph.textScaler.scale(
        paragraph.text.style!.fontSize!,
      );
      expect(effective, baseFontSize * 2);
    });
  });
}
