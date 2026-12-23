// The v8 display renderers (ZUI-010).
//
// Every renderer reads a typed [DisplayUiNode] field through its generated
// getter: there is no property map and no reflection at render time. A leaf
// whose node carries a binding URI is wrapped in a [ZfaBoundBuilder], so a
// store patch rebuilds only that leaf and never its parent.
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_style.dart';
import 'package:zuraffa_ui/src/ast/ui_theme_tokens.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/binding/zfa_bound_builder.dart';
import 'package:zuraffa_ui/src/binding/zfa_item_scope.dart';
import 'package:zuraffa_ui/src/components/alert.dart';
import 'package:zuraffa_ui/src/components/avatar.dart';
import 'package:zuraffa_ui/src/components/badge.dart';
import 'package:zuraffa_ui/src/components/progress.dart';
import 'package:zuraffa_ui/src/components/separator.dart';
import 'package:zuraffa_ui/src/i18n/localizations_delegate.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';
import 'package:zuraffa_ui/src/registry/zfa_theme_scope.dart';
import 'package:zuraffa_ui/src/registry/zfa_widget_registry.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';
import 'package:zuraffa_ui/src/utils/lucide_icon.dart';
import 'package:zuraffa_ui/src/utils/template_span.dart';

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
    ZfaImageNode() => ZfaImageDisplay(node: node, resolverFor: resolverFor),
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

/// An image renderer with a bounded placeholder on a load failure.
class ZfaImageDisplay extends StatelessWidget {
  /// Creates an image renderer for [node].
  const ZfaImageDisplay({super.key, required this.node, this.resolverFor});

  /// The node being rendered.
  final ZfaImageNode node;

  /// Selects the resolver for one reference: the host's resolver for every
  /// scheme, the document-scoped fallback for `local:` when the host supplied
  /// none (see [UiRenderContext.bindingResolverFor]).
  final ZfaBindingResolver? Function(String reference)? resolverFor;

  @override
  Widget build(BuildContext context) {
    final src = node.src;
    final fallback = src == null ? const SizedBox.shrink() : _image(src);
    return _bound(
      binding: node.bind,
      resolverFor: resolverFor,
      fallback: fallback,
      builder: (value) => value is String ? _image(value) : fallback,
    );
  }

  Widget _image(String src) {
    final size = node.size;
    final width = node.width ?? size;
    final height = node.height ?? size;
    return Image.network(
      src,
      width: width,
      height: height,
      fit: _boxFit(node.fit),
      semanticLabel: node.alt,
      errorBuilder: (context, error, stackTrace) {
        final color = ShadTheme.maybeOf(context)?.colorScheme.muted;
        return Semantics(
          label: node.alt ?? 'image unavailable',
          child: SizedBox(
            width: width ?? 100,
            height: height ?? 100,
            child: color == null ? null : ColoredBox(color: color),
          ),
        );
      },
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
class ZfaMetricDisplay extends StatelessWidget {
  /// Creates a metric renderer for [node].
  const ZfaMetricDisplay({super.key, required this.node, this.resolverFor});

  /// The node being rendered.
  final ZfaMetricNode node;

  /// Selects the resolver for one reference: the host's resolver for every
  /// scheme, the document-scoped fallback for `local:` when the host supplied
  /// none (see [UiRenderContext.bindingResolverFor]).
  final ZfaBindingResolver? Function(String reference)? resolverFor;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.maybeOf(context);
    final muted = theme?.colorScheme.mutedForeground;
    final valueStyle = (theme?.textTheme.h1 ?? const TextStyle()).copyWith(
      fontWeight: FontWeight.w700,
    );
    final label = node.label;
    final delta = node.delta;
    final trend = node.trend;
    final trendColor = switch (trend) {
      'up' => theme?.colorScheme.primary,
      'down' => theme?.colorScheme.destructive,
      _ => muted,
    };
    return Semantics(
      label: [
        ?label,
        ?node.value,
        ?delta,
      ].join(', '),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (label != null)
            Text(label, style: TextStyle(color: muted, fontSize: 12)),
          _bound(
            binding: node.bind,
            resolverFor: resolverFor,
            fallback: Text(node.value ?? '', style: valueStyle),
            builder: (value) =>
                Text(value == null ? '' : '$value', style: valueStyle),
          ),
          if (delta != null)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (trend != null)
                  Icon(_trendIcon(trend), size: 14, color: trendColor),
                if (trend != null) const SizedBox(width: 2),
                Text(delta, style: TextStyle(color: trendColor, fontSize: 12)),
              ],
            ),
        ],
      ),
    );
  }
}

/// A star-rating renderer: [ZfaRatingNode.score] filled out of
/// [ZfaRatingNode.maxScore], with the optional review count.
class ZfaRatingDisplay extends StatelessWidget {
  /// Creates a rating renderer for [node].
  const ZfaRatingDisplay({super.key, required this.node, this.resolverFor});

  /// The node being rendered.
  final ZfaRatingNode node;

  /// Selects the resolver for one reference: the host's resolver for every
  /// scheme, the document-scoped fallback for `local:` when the host supplied
  /// none (see [UiRenderContext.bindingResolverFor]).
  final ZfaBindingResolver? Function(String reference)? resolverFor;

  /// The most stars a wire value may draw, so a hostile max cannot fan out
  /// into an unbounded widget list.
  static const int _maxStars = 10;

  @override
  Widget build(BuildContext context) {
    Widget rating(double? score) {
      final rawMax = node.maxScore;
      final maxScore = (rawMax == null || !rawMax.isFinite ? 5.0 : rawMax)
          .clamp(0, _maxStars.toDouble());
      // The loop bound is an int: a fractional max renders its whole stars.
      final stars = maxScore.floor();
      final rawScore = score ?? 0;
      final filled = (rawScore.isFinite ? rawScore.floor() : 0).clamp(0, stars);
      final count = node.count;
      final color = ShadTheme.maybeOf(context)?.colorScheme.primary;
      final muted = ShadTheme.maybeOf(context)?.colorScheme.mutedForeground;
      return Semantics(
        label:
            'rating ${score ?? 0} of $stars'
            '${count == null ? '' : ' from $count'}',
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            for (var index = 0; index < stars; index++)
              Icon(
                resolveLucideIcon('star'),
                size: 16,
                color: index < filled ? color : muted,
              ),
            if (score != null) ...<Widget>[
              const SizedBox(width: 4),
              Text('$score'),
            ],
            if (count != null) ...<Widget>[
              const SizedBox(width: 4),
              Text('($count)', style: TextStyle(color: muted)),
            ],
          ],
        ),
      );
    }

    return _bound(
      binding: node.bind,
      resolverFor: resolverFor,
      fallback: rating(node.score),
      builder: (value) => rating(_asDouble(value) ?? node.score),
    );
  }
}

/// Renders a template string with every `${<binding uri>}` segment reactive.
///
/// Each placeholder is one bound signal observed by this element, so a patch
/// on one placeholder rebuilds this text only. `${item.<field>}` placeholders
/// resolve against the enclosing [ZfaItemScope] instead of a signal, keeping
/// an item template's row fields addressable. Without a resolver the binding
/// placeholders stay verbatim, exactly like an unbound text node.
class ZfaTemplateText extends StatefulWidget {
  /// Creates a template text renderer.
  const ZfaTemplateText({
    super.key,
    required this.template,
    this.resolverFor,
    this.item = const <String, Object?>{},
    this.style,
    this.maxLines,
    this.overflow,
    this.textAlign,
  });

  /// The template, e.g. `Total: ${store:Cart/main/total}`.
  final String template;

  /// Selects the resolver for one reference: the host's resolver for every
  /// scheme, the document-scoped fallback for `local:` when the host supplied
  /// none (see [UiRenderContext.bindingResolverFor]).
  final ZfaBindingResolver? Function(String reference)? resolverFor;

  /// The enclosing row, addressed by `${item.<field>}` placeholders.
  final Map<String, Object?> item;

  /// The resolved style of the owning text node, when the theme supplied one.
  final ZfaResolvedStyle? style;

  /// Maximum rendered lines, when the owning node limits them.
  final int? maxLines;

  /// How overflowing text is clipped, when the owning node sets it.
  final String? overflow;

  /// Horizontal alignment, when the owning node sets it.
  final String? textAlign;

  @override
  State<ZfaTemplateText> createState() => _ZfaTemplateTextState();
}

class _ZfaTemplateTextState extends State<ZfaTemplateText> {
  /// One entry per non-`item.` placeholder, in template order: the bound
  /// signal when a resolver served it, `null` when the placeholder stays
  /// verbatim. Keeping the null entries is what aligns [_render]'s positional
  /// read when only some placeholders resolve (a `local:` span beside a
  /// `store:` one without a host resolver).
  final List<ZfaBoundSignal?> _bounds = <ZfaBoundSignal?>[];
  final List<void Function()> _detachers = <void Function()>[];

  /// The listener handed to [ZfaBoundSignal.observe], kept in a field.
  ///
  /// `observe` holds its listener weakly (the owner is expected to keep it
  /// alive), so a freshly-minted tear-off passed inline is collectable while
  /// this state is still mounted: a GC then silently drops the binding's
  /// rebuild notification and the template stops reacting. The sibling
  /// builders ([ZfaBoundBuilder], the collection row builder) already keep
  /// their listener in a field for exactly this reason.
  late final void Function() _listener = _onChanged;

  /// Whether [source] addresses the enclosing row instead of a binding.
  static bool _isItemReference(String source) {
    final trimmed = source.trim();
    return trimmed == 'item' || trimmed.startsWith('item.');
  }

  @override
  void initState() {
    super.initState();
    _attach();
  }

  @override
  void didUpdateWidget(covariant ZfaTemplateText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.template != widget.template ||
        oldWidget.resolverFor != widget.resolverFor ||
        !identical(oldWidget.item, widget.item)) {
      _detach();
      _attach();
    }
  }

  @override
  void dispose() {
    _detach();
    super.dispose();
  }

  void _attach() {
    for (final match in templatePlaceholder.allMatches(widget.template)) {
      final source = match.group(1)!;
      if (_isItemReference(source)) continue;
      final resolver = widget.resolverFor?.call(source);
      if (resolver == null) {
        _bounds.add(null);
        continue;
      }
      final bound = resolver.bind(source);
      _bounds.add(bound);
      _detachers.add(bound.observe(this, _listener));
    }
  }

  void _detach() {
    for (final detach in _detachers) {
      detach();
    }
    _detachers.clear();
    for (final bound in _bounds) {
      bound?.dispose();
    }
    _bounds.clear();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  String _render() {
    final buffer = StringBuffer();
    var cursor = 0;
    var boundIndex = 0;
    for (final match in templatePlaceholder.allMatches(widget.template)) {
      buffer.write(widget.template.substring(cursor, match.start));
      final source = match.group(1)!.trim();
      final Object? value;
      if (_isItemReference(source)) {
        final path = source.length <= 4 ? '' : source.substring(5);
        value = readItemPath(widget.item, path);
      } else {
        value = boundIndex < _bounds.length ? _bounds[boundIndex]?.value : null;
        boundIndex++;
      }
      buffer.write(switch (value) {
        null => _isItemReference(source) ? '' : match.group(0),
        final ZfaBindingDiagnostic diagnostic => '⚠ ${diagnostic.message}',
        _ => '$value',
      });
      cursor = match.end;
    }
    buffer.write(widget.template.substring(cursor));
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) => Text(
    _render(),
    style: _mergedStyle(widget.style),
    maxLines: _maxLines(widget.maxLines),
    overflow: _textOverflow(widget.overflow),
    textAlign: _textAlign(widget.textAlign),
  );
}

// ── shared plumbing ──────────────────────────────────────────────────────────

/// Wraps [fallback] in a reactive builder when [binding] has a resolver.
Widget _bound({
  required String? binding,
  required ZfaBindingResolver? Function(String reference)? resolverFor,
  required Widget fallback,
  required Widget Function(Object? value) builder,
}) {
  if (binding == null || resolverFor == null) return fallback;
  final resolver = resolverFor(binding);
  if (resolver == null) return fallback;
  return ZfaBoundBuilder(
    binding: binding,
    resolver: resolver,
    builder: (context, value) => builder(value),
    diagnosticBuilder: (context, diagnostic) => Semantics(
      label: diagnostic.message,
      child: Text(
        '⚠ ${diagnostic.message}',
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
    ),
  );
}

TextStyle? _mergedStyle(ZfaResolvedStyle? style) {
  if (style == null) return null;
  final typography = style.typography;
  final foreground = style.foreground;
  if (typography == null && foreground == null) return null;
  return (typography ?? const TextStyle()).copyWith(color: foreground);
}

/// Resolves [style] against the ambient token scope, when one is in scope.
ZfaResolvedStyle? _resolveStyle(BuildContext context, UiStyle? style) {
  if (style == null) return null;
  final scope = ZfaThemeScope.maybeOf(context);
  if (scope == null || MediaQuery.maybeOf(context) == null) return null;
  return ZfaThemeScope.resolve(context, style);
}

Color? _tokenColor(BuildContext context, String? token) {
  final scheme = ShadTheme.maybeOf(context)?.colorScheme;
  if (scheme == null) return null;
  return switch (token) {
    'primary' => scheme.primary,
    'secondary' => scheme.secondary,
    'destructive' => scheme.destructive,
    'muted' => scheme.mutedForeground,
    'accent' => scheme.accentForeground,
    _ => scheme.foreground,
  };
}

BoxFit _boxFit(String? fit) => switch (fit) {
  'contain' => BoxFit.contain,
  'fill' => BoxFit.fill,
  'fitWidth' => BoxFit.fitWidth,
  'fitHeight' => BoxFit.fitHeight,
  'none' => BoxFit.none,
  'scaleDown' => BoxFit.scaleDown,
  _ => BoxFit.cover,
};

TextOverflow? _textOverflow(String? overflow) => switch (overflow) {
  'ellipsis' => TextOverflow.ellipsis,
  'clip' => TextOverflow.clip,
  'fade' => TextOverflow.fade,
  'visible' => TextOverflow.visible,
  _ => null,
};

TextAlign? _textAlign(String? align) => switch (align) {
  'start' => TextAlign.start,
  'center' => TextAlign.center,
  'end' => TextAlign.end,
  'justify' => TextAlign.justify,
  _ => null,
};

/// A wire line limit Flutter accepts: positive, or dropped when meaningless.
int? _maxLines(int? value) => value == null || value > 0 ? value : null;

/// A wire length Flutter asserts non-negative on.
double _nonNegative(double? value, {double fallback = 0}) =>
    value == null || !value.isFinite || value < 0 ? fallback : value;

IconData _trendIcon(String trend) => resolveLucideIcon(switch (trend) {
  'up' => 'arrow-up',
  'down' => 'arrow-down',
  _ => 'minus',
});

double? _asDouble(Object? value) => switch (value) {
  final num number => number.toDouble(),
  final String text => double.tryParse(text),
  _ => null,
};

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
