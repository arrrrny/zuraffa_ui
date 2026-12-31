part of '../display_node_builders.dart';

// The v8 display renderers (ZUI-010).
//
// Every renderer reads a typed [DisplayUiNode] field through its generated
// getter: there is no property map and no reflection at render time. A leaf
// whose node carries a binding URI is wrapped in a [ZfaBoundBuilder], so a
// store patch rebuilds only that leaf and never its parent.

/// Registers the six display renderers, replacing the plain [DisplayUiNode]
/// branch default.
///
/// The registry is keyed by static type, so one registration on the branch
/// class covers every display node; [buildDisplayNode] dispatches on the
/// node's variant type.
void registerDisplayNodeBuilders(ZfaWidgetRegistry registry) {
  registry.register<DisplayUiNode>(buildDisplayNode);
}

/// Renders [node] with the renderer for its variant.
///
/// Every display kind is its own type, so the switch is exhaustive without a
/// default: a new variant cannot silently fall back to text.
Widget buildDisplayNode(UiRenderContext context, DisplayUiNode node) {
  // Per reference, not per node: the host's resolver owns every scheme, and
  // without one only `local:` falls back to the document (see
  // [UiRenderContext.bindingResolverFor]). A text node can mix a `local:`
  // template span with a `store:` one, so the choice belongs to each binding.
  final resolverFor = context.bindingResolverFor;
  return switch (node) {
    ZfaTextNode() => ZfaTextDisplay(node: node, resolverFor: resolverFor),
    ZfaBadgeNode() => ZfaBadgeDisplay(node: node, resolverFor: resolverFor),
    ZfaImageNode() => ZfaImageDisplay(
      node: node,
      resolverFor: resolverFor,
      imageUrlPolicy: context.imageUrlPolicy,
      allowHttpImages: context.allowHttpImages,
    ),
    ZfaPriceTagNode() => ZfaPriceTagDisplay(
      node: node,
      resolverFor: resolverFor,
    ),
    ZfaIconNode() => ZfaIconDisplay(node: node, resolverFor: resolverFor),
    ZfaProgressNode() => ZfaProgressDisplay(
      node: node,
      resolverFor: resolverFor,
    ),
    ZfaDividerNode() => ZfaDividerDisplay(node: node),
    ZfaSpacerNode() => ZfaSpacerDisplay(node: node),
    ZfaAvatarNode() => ZfaAvatarDisplay(node: node, resolverFor: resolverFor),
    ZfaAlertNode() => ZfaAlertDisplay(node: node, resolverFor: resolverFor),
    ZfaMetricNode() => ZfaMetricDisplay(node: node, resolverFor: resolverFor),
    ZfaRatingNode() => ZfaRatingDisplay(node: node, resolverFor: resolverFor),
  };
}

/// A display leaf that renders static text, a bound value or a template.
///
/// `bind` wins over `template`, which wins over `text`; a binding with no
/// resolver in scope renders the static fallback instead of failing.
class ZfaTextDisplay extends StatelessWidget {
  /// Creates a text renderer for [node].
  const ZfaTextDisplay({super.key, required this.node, this.resolverFor});

  /// The node being rendered.
  final ZfaTextNode node;

  /// Selects the resolver for one reference: the host's resolver for every
  /// scheme, the document-scoped fallback for `local:` when the host supplied
  /// none (see [UiRenderContext.bindingResolverFor]).
  final ZfaBindingResolver? Function(String reference)? resolverFor;

  @override
  Widget build(BuildContext context) {
    // `ZfaStyledNode` (the registry wraps every node in it) is the single
    // reader of `UiNode.style`, so the leaf itself renders plain text that
    // inherits the merged `DefaultTextStyle`.
    final binding = node.bind;
    if (binding != null) {
      return _bound(
        binding: binding,
        resolverFor: resolverFor,
        fallback: Text(node.text ?? ''),
        builder: (value) => _styledText('${value ?? ''}'),
      );
    }
    final template = node.template;
    if (template != null) {
      return ZfaTemplateText(
        template: template,
        resolverFor: resolverFor,
        item: ZfaItemScope.itemOf(context),
        style: _resolveStyle(context, node.style),
        maxLines: _maxLines(node.maxLines),
        overflow: node.overflow,
        textAlign: node.textAlign,
      );
    }
    return _styledText(node.text ?? '');
  }

  /// The node's text with its line limit, overflow and alignment applied.
  Widget _styledText(String text) => Text(
    text,
    maxLines: _maxLines(node.maxLines),
    overflow: _textOverflow(node.overflow),
    textAlign: _textAlign(node.textAlign),
  );
}

/// A badge renderer over the engine's [ShadBadge].
class ZfaBadgeDisplay extends StatelessWidget {
  /// Creates a badge renderer for [node].
  const ZfaBadgeDisplay({super.key, required this.node, this.resolverFor});

  /// The node being rendered.
  final ZfaBadgeNode node;

  /// Selects the resolver for one reference: the host's resolver for every
  /// scheme, the document-scoped fallback for `local:` when the host supplied
  /// none (see [UiRenderContext.bindingResolverFor]).
  final ZfaBindingResolver? Function(String reference)? resolverFor;

  @override
  Widget build(BuildContext context) {
    final label = _bound(
      binding: node.bind,
      resolverFor: resolverFor,
      fallback: Text(node.text ?? ''),
      builder: (value) => Text('${value ?? ''}'),
    );
    return switch (node.variant) {
      'secondary' => ShadBadge.secondary(child: label),
      'outline' => ShadBadge.outline(child: label),
      'destructive' => ShadBadge.destructive(child: label),
      _ => ShadBadge(child: label),
    };
  }
}

/// An image renderer with a bounded placeholder on a load failure and on a
/// URL the effective image policy rejects.
///
/// The URL is validated before it is fetched: the default policy accepts an
/// absolute `https:` URI with a non-empty host (plus `http:` when the host
/// allows it), and a host-supplied [imageUrlPolicy] replaces that default. A
/// rejected URL renders the unavailable placeholder without constructing an
/// `Image.network`, so an untrusted document cannot drive a fetch with an
/// arbitrary scheme or target (issue #519).
class ZfaImageDisplay extends StatelessWidget {
  /// Creates an image renderer for [node].
  const ZfaImageDisplay({
    super.key,
    required this.node,
    this.resolverFor,
    this.imageUrlPolicy,
    this.allowHttpImages = false,
  });

  /// The node being rendered.
  final ZfaImageNode node;

  /// Selects the resolver for one reference: the host's resolver for every
  /// scheme, the document-scoped fallback for `local:` when the host supplied
  /// none (see [UiRenderContext.bindingResolverFor]).
  final ZfaBindingResolver? Function(String reference)? resolverFor;

  /// The host's image URL policy, when it supplied one; it replaces the
  /// default (`https` only, plus [allowHttpImages] `http`) for every image.
  final ImageUrlPolicy? imageUrlPolicy;

  /// Whether the default policy also accepts plain `http:` URLs.
  final bool allowHttpImages;

  @override
  Widget build(BuildContext context) {
    final src = node.src;
    final fallback = src == null
        ? const SizedBox.shrink()
        : _image(context, src);
    return _bound(
      binding: node.bind,
      resolverFor: resolverFor,
      fallback: fallback,
      builder: (value) => value is String ? _image(context, value) : fallback,
    );
  }

  /// Whether [src] may be fetched under the effective policy: a host-supplied
  /// [imageUrlPolicy] when present, else the default scheme/host check.
  bool _allowed(String src) {
    final policy = imageUrlPolicy;
    if (policy != null) return policy(src);
    final uri = Uri.tryParse(src);
    return uri != null &&
        uri.hasScheme &&
        (uri.scheme == 'https' || (allowHttpImages && uri.scheme == 'http')) &&
        uri.host.isNotEmpty;
  }

  Widget _image(BuildContext context, String src) {
    final size = node.size;
    final width = node.width ?? size;
    final height = node.height ?? size;
    final placeholder = _unavailablePlaceholder(context, width, height);
    if (!_allowed(src)) return placeholder;
    return Image.network(
      src,
      width: width,
      height: height,
      fit: _boxFit(node.fit),
      semanticLabel: node.alt,
      errorBuilder: (context, error, stackTrace) => placeholder,
    );
  }

  /// The placeholder shown when the URL is invalid or the load fails: the
  /// muted box the previous `errorBuilder` built, reused for both so an
  /// invalid URL and a failed load render identically.
  Widget _unavailablePlaceholder(
    BuildContext context,
    double? width,
    double? height,
  ) {
    final color = ShadTheme.maybeOf(context)?.colorScheme.muted;
    return Semantics(
      label: node.alt ?? 'image unavailable',
      child: SizedBox(
        width: width ?? 100,
        height: height ?? 100,
        child: color == null ? null : ColoredBox(color: color),
      ),
    );
  }
}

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

/// An icon renderer over the curated Lucide vocabulary.
class ZfaIconDisplay extends StatelessWidget {
  /// Creates an icon renderer for [node].
  const ZfaIconDisplay({super.key, required this.node, this.resolverFor});

  /// The node being rendered.
  final ZfaIconNode node;

  /// Selects the resolver for one reference: the host's resolver for every
  /// scheme, the document-scoped fallback for `local:` when the host supplied
  /// none (see [UiRenderContext.bindingResolverFor]).
  final ZfaBindingResolver? Function(String reference)? resolverFor;

  @override
  Widget build(BuildContext context) {
    final name = node.icon ?? node.text ?? '';
    final color = _tokenColor(context, node.variant);
    Widget icon(String name) => Icon(
      resolveLucideIcon(name),
      size: node.size,
      color: color,
      semanticLabel: node.alt ?? name,
    );
    return _bound(
      binding: node.bind,
      resolverFor: resolverFor,
      fallback: icon(name),
      builder: (value) => icon('${value ?? name}'),
    );
  }
}

/// A progress renderer; a null value with `indeterminate` animates.
class ZfaProgressDisplay extends StatelessWidget {
  /// Creates a progress renderer for [node].
  const ZfaProgressDisplay({super.key, required this.node, this.resolverFor});

  /// The node being rendered.
  final ZfaProgressNode node;

  /// Selects the resolver for one reference: the host's resolver for every
  /// scheme, the document-scoped fallback for `local:` when the host supplied
  /// none (see [UiRenderContext.bindingResolverFor]).
  final ZfaBindingResolver? Function(String reference)? resolverFor;

  @override
  Widget build(BuildContext context) {
    Widget progress(double? value) => ShadProgress(
      value: (node.indeterminate ?? false) ? null : value,
      semanticsLabel: node.alt ?? 'progress',
    );
    return _bound(
      binding: node.bind,
      resolverFor: resolverFor,
      fallback: progress(node.value),
      builder: (value) => progress(_asDouble(value)),
    );
  }
}

/// A rule renderer over the engine's [ShadSeparator].
///
/// The engine's separator is `double.infinity` on its long axis, which cannot
/// lay out under an unbounded parent (a horizontal rule inside a row). Rather
/// than throwing on a legal-but-odd document, an unbounded rule degrades to a
/// fixed-length one.
class ZfaDividerDisplay extends StatelessWidget {
  /// Creates a divider renderer for [node].
  const ZfaDividerDisplay({super.key, required this.node});

  /// The node being rendered.
  final ZfaDividerNode node;

  /// The length an unbounded rule falls back to, in logical pixels.
  static const double _fallbackLength = 24;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final vertical = node.orientation == 'vertical';
      final thickness = _nonNegative(node.thickness, fallback: 1);
      final bounded = vertical
          ? constraints.hasBoundedHeight
          : constraints.hasBoundedWidth;
      if (!bounded) {
        return vertical
            ? SizedBox(width: thickness, height: _fallbackLength)
            : SizedBox(width: _fallbackLength, height: thickness);
      }
      return vertical
          ? ShadSeparator.vertical(thickness: thickness)
          : ShadSeparator.horizontal(thickness: thickness);
    },
  );
}

/// An empty-space renderer: a fixed box on both axes.
///
/// A null size collapses to zero, which is exactly what a spacer with a
/// `flex` style factor wants: the [Flexible] around it fills the space and
/// the box itself contributes nothing.
class ZfaSpacerDisplay extends StatelessWidget {
  /// Creates a spacer renderer for [node].
  const ZfaSpacerDisplay({super.key, required this.node});

  /// The node being rendered.
  final ZfaSpacerNode node;

  @override
  Widget build(BuildContext context) {
    final size = node.size;
    final safeSize = size == null ? null : _nonNegative(size);
    return SizedBox(width: safeSize, height: safeSize);
  }
}

/// An avatar renderer over the engine's [ShadAvatar].
class ZfaAvatarDisplay extends StatelessWidget {
  /// Creates an avatar renderer for [node].
  const ZfaAvatarDisplay({super.key, required this.node, this.resolverFor});

  /// The node being rendered.
  final ZfaAvatarNode node;

  /// Selects the resolver for one reference: the host's resolver for every
  /// scheme, the document-scoped fallback for `local:` when the host supplied
  /// none (see [UiRenderContext.bindingResolverFor]).
  final ZfaBindingResolver? Function(String reference)? resolverFor;

  @override
  Widget build(BuildContext context) {
    final size = node.size;
    final safeSize = size == null ? null : _nonNegative(size);
    Widget avatar(Object? src) => ShadAvatar(
      src,
      size: safeSize == null ? null : Size.square(safeSize),
      placeholder: Text(node.fallback ?? ''),
    );
    return _bound(
      binding: node.bind,
      resolverFor: resolverFor,
      fallback: avatar(node.src),
      builder: (value) => avatar(value ?? node.src),
    );
  }
}

/// An alert renderer over the engine's [ShadAlert].
class ZfaAlertDisplay extends StatelessWidget {
  /// Creates an alert renderer for [node].
  const ZfaAlertDisplay({super.key, required this.node, this.resolverFor});

  /// The node being rendered.
  final ZfaAlertNode node;

  /// Selects the resolver for one reference: the host's resolver for every
  /// scheme, the document-scoped fallback for `local:` when the host supplied
  /// none (see [UiRenderContext.bindingResolverFor]).
  final ZfaBindingResolver? Function(String reference)? resolverFor;

  @override
  Widget build(BuildContext context) {
    Widget alert({String? title, String? text}) {
      final icon = Icon(resolveLucideIcon(node.icon ?? 'info'), size: 18);
      final titleWidget = title == null ? null : Text(title);
      final textWidget = text == null ? null : Text(text);
      return node.variant == 'destructive'
          ? ShadAlert.destructive(
              icon: icon,
              title: titleWidget,
              description: textWidget,
            )
          : ShadAlert(
              icon: icon,
              title: titleWidget,
              description: textWidget,
            );
    }

    return _bound(
      binding: node.bind,
      resolverFor: resolverFor,
      fallback: alert(title: node.title, text: node.text),
      builder: (value) => alert(
        title: node.title,
        text: value == null ? node.text : '$value',
      ),
    );
  }
}

/// A numeric KPI renderer: a caption, a value, a delta and its trend.
