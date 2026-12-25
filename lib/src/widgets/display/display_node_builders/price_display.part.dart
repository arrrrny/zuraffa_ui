part of '../display_node_builders.dart';

/// A price renderer: the amount, plus an optional struck-through compare-at.
///
/// Both amounts may be bound independently (`bind` for the price,
/// `compareAtBind` for the compare-at), so a store patch on one updates only
/// that half. A bound value that is a [ZfaMoney] formats from its exact minor
/// units; a legacy `num` or numeric string is a major-unit amount, converted
/// once at this boundary.
class ZfaPriceTagDisplay extends StatelessWidget {
  /// Creates a price-tag renderer for [node].
  const ZfaPriceTagDisplay({
    super.key,
    required this.node,
    this.resolverFor,
    this.market,
  });

  /// The node being rendered.
  final ZfaPriceTagNode node;

  /// Selects the resolver for one reference: the host's resolver for every
  /// scheme, the document-scoped fallback for `local:` when the host supplied
  /// none (see [UiRenderContext.bindingResolverFor]).
  final ZfaBindingResolver? Function(String reference)? resolverFor;

  /// The market that selects the number locale and supplies the currency of
  /// a currency-less amount, when the host knows it.
  ///
  /// When null the ambient [ZfaMarketScope] is read, so a screen mounted
  /// inside one inherits its market without threading it through every node.
  /// Without either the ambient [Localizations] locale formats the amount,
  /// and the node's [ZfaPriceTagNode.currency] (or the locale's own currency)
  /// supplies the code.
  final ZfaMarketContext? market;

  @override
  Widget build(BuildContext context) {
    // Format through the ambient locale, not Intl's process default: the
    // app's locale is what the user reads, and the default never follows it.
    final locale = Localizations.maybeLocaleOf(context);
    final effectiveMarket = market ?? ZfaMarketScope.maybeOf(context);
    final currency =
        node.currency ??
        effectiveMarket?.currencyCode ??
        NumberFormat.simpleCurrency(
          locale: _numberLocale(locale?.toLanguageTag()),
        ).currencyName ??
        'USD';
    final muted = ShadTheme.maybeOf(context)?.colorScheme.mutedForeground;
    String? format(Object? value) {
      final money = _asMoney(value, currencyCode: currency);
      return money == null
          ? null
          : formatZfaMoney(money, locale: locale, market: effectiveMarket);
    }

    // `ZfaStyledNode` applies `UiNode.style` (typography + foreground), so the
    // amounts only add their own intrinsic emphasis.
    Widget amount(Object? value) {
      final text = format(value);
      return text == null
          ? const SizedBox.shrink()
          : Text(text, style: const TextStyle(fontWeight: FontWeight.w600));
    }

    Widget compareAt(Object? value) {
      final text = format(value);
      return text == null
          ? const SizedBox.shrink()
          : Padding(
              padding: const EdgeInsetsDirectional.only(start: 8),
              child: Text(
                text,
                style: TextStyle(
                  decoration: TextDecoration.lineThrough,
                  color: muted,
                ),
              ),
            );
    }

    final price = _bound(
      binding: node.bind,
      resolverFor: resolverFor,
      fallback: amount(node.price),
      builder: amount,
    );
    final compareValue = node.compareAtPrice;
    final compareBinding = node.compareAtBind;
    final compare = compareBinding != null
        ? _bound(
            binding: compareBinding,
            resolverFor: resolverFor,
            fallback: compareAt(compareValue),
            builder: compareAt,
          )
        : compareAt(compareValue);

    // A card is often narrower than both amounts at a large text scale, so
    // the pair wraps onto a second run instead of overflowing (#217). Wrap is
    // used rather than Flexible because a display leaf also renders inside an
    // unbounded-width Row, where a flex child would throw.
    return Semantics(
      label: ShadLocalizations.of(context).priceTag.label,
      child: Wrap(children: <Widget>[price, compare]),
    );
  }
}

/// Formats [money] exactly from its ISO-4217 minor units.
///
/// The currency's exponent comes from the ISO-4217 table
/// ([zfaIso4217MinorUnitDigits]): a yen amount renders no fraction, a Kuwaiti
/// dinar three digits and a Chilean unit of account four. The major and minor
/// parts are split with integer arithmetic and each is localized by intl, so
/// the amount is never converted to a `double` on its way to the screen.
///
/// [market]'s language tag selects the number locale when given, otherwise
/// [locale] does. The amount keeps its own [ZfaMoney.currencyCode]: the market
/// decides how the number reads, never what it is worth.
String formatZfaMoney(
  ZfaMoney money, {
  Locale? locale,
  ZfaMarketContext? market,
}) {
  final languageTag = _numberLocale(
    market?.languageTag ?? locale?.toLanguageTag(),
  );
  final digits = money.minorUnitDigits;
  final layout = NumberFormat.currency(
    locale: languageTag,
    name: money.currencyCode,
    symbol: NumberFormat.simpleCurrency(
      locale: languageTag,
      name: money.currencyCode,
    ).currencySymbol,
    decimalDigits: digits,
  );
  // `int.abs()` returns the most negative int unchanged, so the magnitude is
  // taken in BigInt (exact for every int) and each part is narrowed back:
  // both fit for any real currency exponent.
  final magnitude = BigInt.from(money.amountMinor).abs();
  final scale = BigInt.from(_minorUnitScale(digits));
  final major = NumberFormat.decimalPatternDigits(
    locale: languageTag,
    decimalDigits: 0,
  ).format((magnitude ~/ scale).toInt());
  final fraction = digits == 0
      ? ''
      : '${layout.symbols.DECIMAL_SEP}'
            '${_localizedMinorDigits(
              (magnitude % scale).toInt(),
              digits,
              layout,
            )}';
  final negative = money.amountMinor < 0;
  return '${negative ? layout.negativePrefix : layout.positivePrefix}'
      '$major$fraction'
      '${negative ? layout.negativeSuffix : layout.positiveSuffix}';
}

/// Resolves [languageTag] to a locale intl can actually format.
///
/// intl keys its number data by canonical locale names (underscore
/// separator, upper-case region: `es_419`, `en_US`), while a BCP-47 tag is
/// hyphenated (`es-419`, `en-US`). Each candidate is canonicalized before
/// the existence check, so a region variant keeps its regional data instead
/// of silently resolving to the bare language, and a decoupled tag such as
/// `en-TR` or `und` walks the deterministic chain
/// ([I18nService.fallbackChainFor]) to the first locale intl knows, ending
/// at [defaultLocale]. `NumberFormat` never receives an unsupported tag.
String _numberLocale(String? languageTag, {String defaultLocale = 'en'}) {
  if (languageTag == null || languageTag.isEmpty) return defaultLocale;
  for (final candidate in I18nService.fallbackChainFor(
    languageTag,
    defaultLocale: defaultLocale,
  )) {
    final canonical = Intl.canonicalizedLocale(candidate);
    if (NumberFormat.localeExists(canonical)) return canonical;
  }
  return defaultLocale;
}

/// The exact money a display value carries.
///
/// A [ZfaMoney] is taken as-is: its minor units are never re-rounded. A
/// legacy `num` (or numeric string) is a major-unit amount, converted once to
/// [currencyCode]'s minor units at this boundary; after that every step is
/// exact integer arithmetic.
ZfaMoney? _asMoney(Object? value, {required String currencyCode}) =>
    switch (value) {
      final ZfaMoney money => money,
      final num number => _moneyFromMajorUnits(number, currencyCode),
      final String text => _moneyFromMajorUnits(
        double.tryParse(text),
        currencyCode,
      ),
      _ => null,
    };

ZfaMoney? _moneyFromMajorUnits(num? major, String currencyCode) {
  // A non-finite amount has no minor-unit representation, and `round()`
  // throws on it: drop it instead of crashing the frame.
  if (major == null || !major.isFinite) return null;
  final scale = _minorUnitScale(zfaIso4217MinorUnitDigits(currencyCode));
  final minor = major * scale;
  // A finite double beyond the int range saturates `round()` at int.max,
  // rendering a plausible but fabricated amount: drop it like the
  // non-finite case. 2^63 is the first double that does not fit an int.
  if (!minor.isFinite || minor.abs() >= 9223372036854775808.0) return null;
  return ZfaMoney(amountMinor: minor.round(), currencyCode: currencyCode);
}

/// The number of minor units in one major unit for an ISO-4217 exponent.
int _minorUnitScale(int digits) {
  var scale = 1;
  for (var index = 0; index < digits; index++) {
    scale *= 10;
  }
  return scale;
}

/// [value] as exactly [width] fraction digits, in [layout]'s digit system.
String _localizedMinorDigits(int value, int width, NumberFormat layout) {
  final ascii = value.toString().padLeft(width, '0');
  final zero = layout.symbols.ZERO_DIGIT.codeUnitAt(0);
  if (zero == 0x30) return ascii;
  return String.fromCharCodes(
    ascii.codeUnits.map((unit) => zero + unit - 0x30),
  );
}
