part of '../display_node_builders.dart';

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
    // The Semantics wrapper is built INSIDE _bound from the resolved value, so
    // a bound metric (value == null, bound via `bind`) shows the live value in
    // its accessibility / X-Ray label instead of dropping it.
    Widget metric(String? displayedValue) => Semantics(
      label: [
        ?label,
        if (displayedValue != null && displayedValue.isNotEmpty) displayedValue,
        ?delta,
      ].join(', '),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (label != null)
            Text(label, style: TextStyle(color: muted, fontSize: 12)),
          Text(displayedValue ?? '', style: valueStyle),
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

    return _bound(
      binding: node.bind,
      resolverFor: resolverFor,
      fallback: metric(node.value),
      builder: (value) => metric(value == null ? node.value : '$value'),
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
  // Resolve unscaled: the rendered [Text] applies the ambient [TextScaler]
  // exactly once. Pre-scaling here and letting the widget scale again doubles
  // the scale (issue 471).
  return ZfaThemeScope.resolve(
    context,
    style,
    textScaler: TextScaler.noScaling,
  );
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
