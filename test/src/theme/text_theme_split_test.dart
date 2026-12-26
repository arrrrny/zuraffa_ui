import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_ui/src/theme/text_theme/theme.dart';

GoogleFontBuilder _builder(String family) {
  return ({
    TextStyle? textStyle,
    Color? color,
    Color? backgroundColor,
    double? fontSize,
    FontWeight? fontWeight,
    FontStyle? fontStyle,
    double? letterSpacing,
    double? wordSpacing,
    TextBaseline? textBaseline,
    double? height,
    Locale? locale,
    Paint? foreground,
    Paint? background,
    List<ui.Shadow>? shadows,
    List<ui.FontFeature>? fontFeatures,
    TextDecoration? decoration,
    Color? decorationColor,
    TextDecorationStyle? decorationStyle,
    double? decorationThickness,
  }) {
    return TextStyle(fontFamily: family);
  };
}

void main() {
  group('OmitFamilyAndPackageExtension (part of theme.dart)', () {
    test('keeps every property but drops fontFamily', () {
      final style = TextStyle(
        inherit: false,
        foreground: Paint()..color = const Color(0xFFF44336),
        background: Paint()..color = const Color(0xFF4CAF50),
        fontSize: 11,
        fontWeight: FontWeight.w500,
        fontStyle: FontStyle.italic,
        letterSpacing: 1.5,
        wordSpacing: 2.5,
        textBaseline: TextBaseline.ideographic,
        height: 1.2,
        leadingDistribution: TextLeadingDistribution.even,
        locale: const Locale('en', 'US'),
        shadows: const [Shadow()],
        decoration: TextDecoration.underline,
        decorationColor: const Color(0xFFF44336),
        decorationStyle: TextDecorationStyle.double,
        decorationThickness: 2,
        debugLabel: 'lbl',
        fontFamilyFallback: const ['Fallbacks'],
        overflow: TextOverflow.ellipsis,
        fontFeatures: const [],
        fontVariations: const [],
        fontFamily: 'Dropped',
      );

      final omitted = style.omitFamilyAndPackage;

      expect(omitted.fontFamily, isNull);
      expect(omitted.inherit, false);
      expect(omitted.foreground, isA<Paint>());
      expect(omitted.background, isA<Paint>());
      expect(omitted.color, isNull);
      expect(omitted.backgroundColor, isNull);
      expect(omitted.fontSize, 11);
      expect(omitted.fontWeight, FontWeight.w500);
      expect(omitted.fontStyle, FontStyle.italic);
      expect(omitted.letterSpacing, 1.5);
      expect(omitted.wordSpacing, 2.5);
      expect(omitted.textBaseline, TextBaseline.ideographic);
      expect(omitted.height, 1.2);
      expect(omitted.leadingDistribution, TextLeadingDistribution.even);
      expect(omitted.locale, const Locale('en', 'US'));
      expect(omitted.shadows, hasLength(1));
      expect(omitted.fontFeatures, isEmpty);
      expect(omitted.fontVariations, isEmpty);
      expect(omitted.decoration, TextDecoration.underline);
      expect(omitted.decorationColor, const Color(0xFFF44336));
      expect(omitted.decorationStyle, TextDecorationStyle.double);
      expect(omitted.decorationThickness, 2);
      expect(omitted.debugLabel, 'lbl');
      expect(omitted.fontFamilyFallback, ['Fallbacks']);
      expect(omitted.overflow, TextOverflow.ellipsis);
    });
  });

  group('GoogleFontTextStyle (part of theme.dart)', () {
    test('resolves fontFamily via the builder when weight/style is set', () {
      const base = TextStyle(fontSize: 12, fontWeight: FontWeight.w700);
      final g = GoogleFontTextStyle(base, builder: _builder('GF'));
      expect(g.fontSize, 12);
      expect(g.fontWeight, FontWeight.w700);
      expect(g.fontFamily, 'GF');
    });

    test('keeps an explicit fontFamily when no weight/style is set', () {
      const base = TextStyle(fontFamily: 'Custom', fontSize: 10);
      final g = GoogleFontTextStyle(base, builder: _builder('GF'));
      expect(g.fontFamily, 'Custom');
      expect(g.fontSize, 10);
    });

    test('overrideFamilyWithBuilder forces the builder family', () {
      const base = TextStyle(
        fontFamily: 'Custom',
        fontWeight: FontWeight.w600,
      );
      final g = GoogleFontTextStyle(
        base,
        builder: _builder('GF'),
        overrideFamilyWithBuilder: true,
      );
      expect(g.fontFamily, 'GF');
    });

    test(
      'copyWith overrides fontSize and re-resolves the family on weight change',
      () {
        final g = GoogleFontTextStyle(
          const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          builder: _builder('GF'),
        );
        expect(g.fontFamily, 'GF');

        final resized = g.copyWith(fontSize: 20);
        expect(resized.fontSize, 20);
        expect(resized.fontWeight, FontWeight.w700);
        expect(resized.fontFamily, 'GF');

        final heavier = g.copyWith(fontWeight: FontWeight.w800);
        expect(heavier.fontWeight, FontWeight.w800);
        expect(heavier.fontFamily, 'GF');

        final direct = g.copyWith(fontFamily: 'Direct');
        expect(direct.fontFamily, 'Direct');
      },
    );
  });

  group('ShadTextTheme split preserved', () {
    test('fromGoogleFont wraps every style in GoogleFontTextStyle', () {
      final theme = ShadTextTheme.fromGoogleFont(_builder('GF'));
      for (final style in <TextStyle>[
        theme.h1Large,
        theme.h1,
        theme.h2,
        theme.h3,
        theme.h4,
        theme.p,
        theme.blockquote,
        theme.table,
        theme.list,
        theme.lead,
        theme.large,
        theme.small,
        theme.muted,
      ]) {
        expect(style, isA<GoogleFontTextStyle>());
      }
      expect(theme.family, theme.p.fontFamily);
      expect(theme.googleFontBuilder, isNotNull);
    });

    test('copyWith/merge/apply/lerp/==/hashCode behave', () {
      final base = ShadTextTheme(
        p: const TextStyle(fontSize: 14),
        h1: const TextStyle(fontSize: 24),
      );
      expect(base.copyWith(p: const TextStyle(fontSize: 16)).p.fontSize, 16);
      expect(base.copyWith(family: 'X').family, 'X');

      final other = ShadTextTheme(p: const TextStyle(fontSize: 18));
      expect(base.merge(other).p.fontSize, 18);

      final applied = base.apply(family: 'Applied', fontSizeFactor: 2);
      expect(applied.family, 'Applied');
      expect(applied.p.fontSize, 28);

      final lerped = ShadTextTheme.lerp(base, other.apply(family: 'B'), 0.5);
      expect(lerped, isNotNull);
      expect(lerped!.family, 'B');

      final a = ShadTextTheme(p: const TextStyle(fontSize: 14));
      final b = ShadTextTheme(p: const TextStyle(fontSize: 14));
      expect(a == b, isTrue);
      expect(a.hashCode, b.hashCode);
    });
  });
}
