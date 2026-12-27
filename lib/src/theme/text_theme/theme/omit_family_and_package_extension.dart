part of '../theme.dart';

extension OmitFamilyAndPackageExtension on TextStyle {
  TextStyle get omitFamilyAndPackage {
    return TextStyle(
      inherit: inherit,
      color: color,
      backgroundColor: backgroundColor,
      fontSize: fontSize,
      fontWeight: fontWeight,
      fontStyle: fontStyle,
      letterSpacing: letterSpacing,
      wordSpacing: wordSpacing,
      textBaseline: textBaseline,
      height: height,
      leadingDistribution: leadingDistribution,
      locale: locale,
      foreground: foreground,
      background: background,
      shadows: shadows,
      fontFeatures: fontFeatures,
      fontVariations: fontVariations,
      decoration: decoration,
      decorationColor: decorationColor,
      decorationStyle: decorationStyle,
      decorationThickness: decorationThickness,
      debugLabel: debugLabel,
      fontFamilyFallback: fontFamilyFallback,
      overflow: overflow,
    );
  }
}

typedef GoogleFontBuilder =
    TextStyle Function({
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
    });

// Workaround for google fonts, see https://github.com/material-foundation/flutter-packages/issues/35
class GoogleFontTextStyle extends TextStyle {
  GoogleFontTextStyle(
    TextStyle textStyle, {
    required this.builder,
    this.overrideFamilyWithBuilder = false,
  }) : super(
         inherit: textStyle.inherit,
         color: textStyle.color,
         backgroundColor: textStyle.backgroundColor,
         fontSize: textStyle.fontSize,
         fontWeight: textStyle.fontWeight,
         fontStyle: textStyle.fontStyle,
         letterSpacing: textStyle.letterSpacing,
         wordSpacing: textStyle.wordSpacing,
         textBaseline: textStyle.textBaseline,
         height: textStyle.height,
         leadingDistribution: textStyle.leadingDistribution,
         locale: textStyle.locale,
         foreground: textStyle.foreground,
         background: textStyle.background,
         shadows: textStyle.shadows,
         fontFeatures: textStyle.fontFeatures,
         fontVariations: textStyle.fontVariations,
         decoration: textStyle.decoration,
         decorationColor: textStyle.decorationColor,
         decorationStyle: textStyle.decorationStyle,
         decorationThickness: textStyle.decorationThickness,
         debugLabel: textStyle.debugLabel,
         fontFamily: overrideFamilyWithBuilder
             ? builder(
                 fontWeight: textStyle.fontWeight,
                 fontStyle: textStyle.fontStyle,
               ).fontFamily
             : textStyle.fontFamily ??
                   ((textStyle.fontWeight != null ||
                           textStyle.fontStyle != null)
                       ? builder(
                           fontWeight: textStyle.fontWeight,
                           fontStyle: textStyle.fontStyle,
                         ).fontFamily
                       : null),
         fontFamilyFallback: textStyle.fontFamilyFallback,
         overflow: textStyle.overflow,
       );

  final GoogleFontBuilder builder;
  final bool overrideFamilyWithBuilder;

  @override
  TextStyle copyWith({
    bool? inherit,
    Color? color,
    Color? backgroundColor,
    double? fontSize,
    FontWeight? fontWeight,
    FontStyle? fontStyle,
    double? letterSpacing,
    double? wordSpacing,
    TextBaseline? textBaseline,
    double? height,
    TextLeadingDistribution? leadingDistribution,
    Locale? locale,
    Paint? foreground,
    Paint? background,
    List<Shadow>? shadows,
    List<ui.FontFeature>? fontFeatures,
    List<ui.FontVariation>? fontVariations,
    TextDecoration? decoration,
    Color? decorationColor,
    TextDecorationStyle? decorationStyle,
    double? decorationThickness,
    String? debugLabel,
    String? fontFamily,
    List<String>? fontFamilyFallback,
    String? package,
    TextOverflow? overflow,
  }) {
    var family =
        fontFamily ??
        ((fontWeight != null || fontStyle != null)
            ? builder(fontWeight: fontWeight, fontStyle: fontStyle).fontFamily
            : null);
    if (overrideFamilyWithBuilder) {
      family = builder(
        fontWeight: fontWeight,
        fontStyle: fontStyle,
      ).fontFamily;
    }
    return super.copyWith(
      inherit: inherit,
      color: color,
      backgroundColor: backgroundColor,
      fontSize: fontSize,
      fontWeight: fontWeight,
      fontStyle: fontStyle,
      letterSpacing: letterSpacing,
      wordSpacing: wordSpacing,
      textBaseline: textBaseline,
      height: height,
      leadingDistribution: leadingDistribution,
      locale: locale,
      foreground: foreground,
      background: background,
      shadows: shadows,
      fontFeatures: fontFeatures,
      fontVariations: fontVariations,
      decoration: decoration,
      decorationColor: decorationColor,
      decorationStyle: decorationStyle,
      decorationThickness: decorationThickness,
      debugLabel: debugLabel,
      fontFamily: family,
      fontFamilyFallback: fontFamilyFallback,
      package: package,
      overflow: overflow,
    );
  }
}
