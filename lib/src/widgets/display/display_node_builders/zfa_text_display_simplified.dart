part of '../display_node_builders.dart';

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
