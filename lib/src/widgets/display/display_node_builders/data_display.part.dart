part of '../display_node_builders.dart';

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
