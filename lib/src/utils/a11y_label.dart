import 'package:flutter/widgets.dart';

/// Extracts a short spoken label from an arbitrary [widget] by returning the
/// text of the first [Text] or [RichText] found in its subtree, or null when
/// the widget carries no text.
///
/// Components accept a consumer-supplied label widget (a [Text], often wrapped
/// in padding/alignment/row containers). To expose that label through
/// [Semantics] the component needs the string, so this walks the common
/// single/multiple-child carriers. It is a pure tree walk — no [BuildContext]
/// and no build is required, so it works inside `build`.
String? extractSemanticLabel(Widget? widget) {
  if (widget == null) return null;
  if (widget is Text) return widget.data;
  if (widget is RichText) {
    final text = widget.text.toPlainText();
    return text.isEmpty ? null : text;
  }
  if (widget is Flex) return _firstLabel(widget.children);
  if (widget is Stack) return _firstLabel(widget.children);
  if (widget is IndexedStack) return _firstLabel(widget.children);
  final child = _singleChildOf(widget);
  if (child != null) return extractSemanticLabel(child);
  return null;
}

String? _firstLabel(List<Widget> widgets) {
  for (final widget in widgets) {
    final label = extractSemanticLabel(widget);
    if (label != null && label.isNotEmpty) return label;
  }
  return null;
}

Widget? _singleChildOf(Widget widget) {
  if (widget is Padding) return widget.child;
  if (widget is Center) return widget.child;
  if (widget is Align) return widget.child;
  if (widget is SizedBox) return widget.child;
  if (widget is Container) return widget.child;
  if (widget is DecoratedBox) return widget.child;
  if (widget is Expanded) return widget.child;
  if (widget is Flexible) return widget.child;
  if (widget is SafeArea) return widget.child;
  if (widget is Opacity) return widget.child;
  if (widget is Transform) return widget.child;
  if (widget is DefaultTextStyle) return widget.child;
  if (widget is UnconstrainedBox) return widget.child;
  if (widget is FractionalTranslation) return widget.child;
  if (widget is IntrinsicWidth) return widget.child;
  if (widget is ConstrainedBox) return widget.child;
  if (widget is ClipRRect) return widget.child;
  if (widget is ClipRect) return widget.child;
  if (widget is ExcludeSemantics) return widget.child;
  if (widget is TickerMode) return widget.child;
  if (widget is Positioned) return widget.child;
  if (widget is OverflowBox) return widget.child;
  return null;
}
