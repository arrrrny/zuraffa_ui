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
    if (ZfaThemeScope.maybeOf(context) == null) return child;
    if (MediaQuery.maybeOf(context) == null) return child;
    final resolved = ZfaThemeScope.resolve(context, style);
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
    final padding = resolved.padding;
    if (padding != null && padding != EdgeInsetsDirectional.zero) {
      result = Padding(padding: padding, child: result);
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
    return result;
  }
}
