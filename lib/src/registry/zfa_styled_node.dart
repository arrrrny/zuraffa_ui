import 'package:flutter/widgets.dart';

import 'package:zuraffa_ui/src/ast/ui_style.dart';
import 'package:zuraffa_ui/src/ast/ui_theme_tokens.dart';
import 'package:zuraffa_ui/src/ast/zfa_breakpoint.dart';
import 'package:zuraffa_ui/src/registry/zfa_theme_scope.dart';

/// Applies a node's [UiStyle] to whatever widget its builder rendered.
///
/// The style is a theme-token presentation layer, not a property of one node
/// type: every node carries an optional style, so the registry wraps every
/// rendered node in this widget instead of each builder reading `style`
/// itself. Tokens resolve through [ZfaThemeScope] (colors, typography,
/// spacing) and the current breakpoint, so a style is applied identically to
/// a layout, a collection or an interactive node.
///
/// With no style, or with no token scope in scope, the child is returned
/// unchanged.
class ZfaStyledNode extends StatelessWidget {
  /// Creates a styled wrapper around [child].
  const ZfaStyledNode({super.key, this.style, required this.child});

  /// The style to apply, when the node carries one.
  final UiStyle? style;

  /// The rendered node.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final style = this.style;
    if (style == null) return child;
    // Breakpoint overrides depend only on the window width, so a MediaQuery
    // alone applies them. Token colors and typography additionally need the
    // theme scope; the layout fields (size, margin, flex, alignment) need
    // neither and still apply without one.
    final media = MediaQuery.maybeOf(context);
    final effective = media == null
        ? style
        : style.forBreakpoint(ZfaBreakpoint.fromWidth(media.size.width));
    final tokens = ZfaThemeScope.maybeOf(context);
    // Resolve unscaled: the descendant [Text] widgets apply the ambient
    // [TextScaler] exactly once, so pre-scaling here would double the scale
    // (issue 471). [textScaler] defaults to TextScaler.noScaling.
    final resolved = tokens == null
        ? ZfaResolvedStyle.fromLayout(effective)
        : effective.resolve(
            tokens,
            // Resolve unscaled: the descendant [Text] widgets apply the
            // ambient [TextScaler] exactly once. Pre-scaling here and letting
            // the widgets scale again doubles the scale (issue 471); the
            // resolver default is already TextScaler.noScaling.
          );
    return _decorate(resolved, child);
  }

  static Widget _decorate(ZfaResolvedStyle resolved, Widget child) {
    var result = child;
    final typography = resolved.typography;
    final foreground = resolved.foreground;
    if (typography != null || foreground != null) {
      result = DefaultTextStyle.merge(
        style: (typography ?? const TextStyle()).copyWith(color: foreground),
        child: result,
      );
    }
    final alignment = resolved.alignment;
    if (alignment != null) {
      // A factor of 1 shrink-wraps an axis the node does not size, where an
      // Align with no factor would expand to the parent's whole extent.
      result = Align(
        alignment: alignment,
        widthFactor: resolved.width == null ? 1 : null,
        heightFactor: resolved.height == null ? 1 : null,
        child: result,
      );
    }
    final padding = resolved.padding;
    if (padding != null && padding != EdgeInsetsDirectional.zero) {
      result = Padding(padding: padding, child: result);
    }
    // The wire boundary validates types, not ranges, and Flutter asserts on a
    // negative constraint: clamp every length to a legal value here.
    final maxWidth = _nonNegative(resolved.maxWidth);
    if (maxWidth != null) {
      result = ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: result,
      );
    }
    final width = _nonNegative(resolved.width);
    final height = _nonNegative(resolved.height);
    if (width != null || height != null) {
      result = SizedBox(width: width, height: height, child: result);
    }
    final background = resolved.background;
    final border = resolved.border;
    final radius = _nonNegative(resolved.radius);
    if (background != null || border != null || radius != null) {
      result = DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          border: border == null ? null : Border.all(color: border),
          borderRadius: radius == null ? null : BorderRadius.circular(radius),
        ),
        child: result,
      );
    }
    final margin = resolved.margin;
    if (margin != null) {
      final safe = EdgeInsetsDirectional.only(
        start: _edge(margin.start),
        top: _edge(margin.top),
        end: _edge(margin.end),
        bottom: _edge(margin.bottom),
      );
      if (safe != EdgeInsetsDirectional.zero) {
        result = Padding(padding: safe, child: result);
      }
    }
    return result;
  }
}

/// A wire length Flutter asserts non-negative on, or null to leave it unset.
double? _nonNegative(double? value) =>
    value == null || !value.isFinite || value < 0 ? null : value;

/// One margin edge clamped to a legal inset.
double _edge(double value) => !value.isFinite || value < 0 ? 0 : value;
