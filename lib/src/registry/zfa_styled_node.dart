import 'package:flutter/widgets.dart';

import 'package:zuraffa_ui/src/ast/ui_style.dart';
import 'package:zuraffa_ui/src/ast/ui_theme_tokens.dart';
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
    // Token colors and typography need the ambient scope and a MediaQuery for
    // the breakpoint; the layout fields (size, margin, flex, alignment) need
    // neither, so they still apply without one.
    final hasTokens = ZfaThemeScope.maybeOf(context) != null;
    final hasMedia = MediaQuery.maybeOf(context) != null;
    final resolved = hasTokens && hasMedia
        ? ZfaThemeScope.resolve(context, style)
        : ZfaResolvedStyle.fromLayout(style);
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
    final maxWidth = resolved.maxWidth;
    if (maxWidth != null) {
      result = ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: result,
      );
    }
    final width = resolved.width;
    final height = resolved.height;
    if (width != null || height != null) {
      result = SizedBox(width: width, height: height, child: result);
    }
    final background = resolved.background;
    final border = resolved.border;
    final radius = resolved.radius;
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
    if (margin != null && margin != EdgeInsetsDirectional.zero) {
      result = Padding(padding: margin, child: result);
    }
    return result;
  }
}
