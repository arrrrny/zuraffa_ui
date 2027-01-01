import 'package:flutter/widgets.dart';
import 'package:zuraffa_ui/src/ast/ui_style.dart';
import 'package:zuraffa_ui/src/ast/ui_theme_tokens.dart';
import 'package:zuraffa_ui/src/ast/zfa_breakpoint.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';

/// Provides the ambient semantic token set to the dynamic AST renderer.
///
/// The renderer never reads a raw color from a [UiStyle]: it asks this scope
/// to resolve the style's token names against the current theme, breakpoint
/// and text scale. Padding resolves to [EdgeInsetsDirectional], so it is
/// direction-aware by construction and RTL safety is settled by the renderer
/// rather than read here.
class ZfaThemeScope extends InheritedWidget {
  const ZfaThemeScope({
    super.key,
    required this.tokens,
    required super.child,
  });

  /// The token set in scope.
  final ZfaThemeTokens tokens;

  /// The token set in scope.
  static ZfaThemeTokens of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ZfaThemeScope>();
    if (scope == null) {
      throw FlutterError(
        'ZfaThemeScope.of() found no ZfaThemeScope ancestor.',
      );
    }
    return scope.tokens;
  }

  /// The token set in scope, or null when there is none.
  static ZfaThemeTokens? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ZfaThemeScope>()?.tokens;

  /// Wraps [child] in a [ZfaThemeScope] unless one is already in scope.
  ///
  /// The mounted tokens are resolved from the ambient [ShadTheme] through
  /// [ZfaThemeTokens.fromThemeData]; a host with no [ShadTheme] gets
  /// [ZfaThemeTokens.defaultTokens]. A host-supplied scope is never shadowed.
  static Widget inherit(BuildContext context, Widget child) {
    if (maybeOf(context) != null) return child;
    final theme = ShadTheme.maybeOf(context);
    return ZfaThemeScope(
      tokens: theme == null
          ? ZfaThemeTokens.defaultTokens
          : ZfaThemeTokens.fromThemeData(theme),
      child: child,
    );
  }

  /// The breakpoint of the current window width.
  static ZfaBreakpoint breakpointOf(BuildContext context) =>
      ZfaBreakpoint.fromWidth(MediaQuery.sizeOf(context).width);

  /// Resolves [style] against the ambient tokens, breakpoint and text scale.
  ///
  /// The padding is direction-aware by construction ([EdgeInsetsDirectional]),
  /// so no directionality is read here.
  ///
  /// Pass [textScaler] to resolve against a specific scale instead of the
  /// ambient [MediaQuery] one. Callers that pre-scale the resolved typography
  /// and let the descendant [Text] widgets scale it again must pass
  /// [TextScaler.noScaling] so the scale is applied exactly once; omitting it
  /// keeps the two-argument contract resolving against the ambient scale.
  static ZfaResolvedStyle resolve(
    BuildContext context,
    UiStyle style, {
    TextScaler? textScaler,
  }) => style.resolve(
    of(context),
    breakpoint: breakpointOf(context),
    textScaler: textScaler ?? MediaQuery.textScalerOf(context),
  );

  @override
  bool updateShouldNotify(ZfaThemeScope oldWidget) =>
      tokens != oldWidget.tokens;
}
