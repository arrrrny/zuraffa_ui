part of '../input.dart';

/// A simple text-selection toolbar that shows copy/cut/paste buttons styled
/// with [ShadTheme]. Used as the default [ShadInput.contextMenuBuilder].
@Deprecated(
  'Use ShadContextMenu with ShadContextMenuItem instead. '
  'This widget will be removed in a future release.',
)
class ShadTextSelectionToolbar extends StatelessWidget {
  @Deprecated(
    'Use ShadContextMenu with ShadContextMenuItem instead. '
    'This widget will be removed in a future release.',
  )
  const ShadTextSelectionToolbar({
    super.key,
    required this.anchor,
    required this.buttonItems,
    this.backgroundColor,
    this.border,
    this.borderRadius,
    this.shadows,
  });

  final Offset anchor;
  final List<ContextMenuButtonItem> buttonItems;

  /// Background color of the toolbar. Defaults to [ShadColorScheme.popover].
  final Color? backgroundColor;

  /// Border of the toolbar. Defaults to a 1-px border using
  /// [ShadColorScheme.border].
  final BoxBorder? border;

  /// Border radius of the toolbar. Defaults to [ShadThemeData.radius].
  final BorderRadiusGeometry? borderRadius;

  /// Shadows of the toolbar. Defaults to [ShadShadows.md].
  final List<BoxShadow>? shadows;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final l = ShadLocalizations.of(context);

    final effectiveBackgroundColor =
        backgroundColor ?? theme.colorScheme.popover;
    final effectiveBorder =
        border ?? Border.all(color: theme.colorScheme.border);
    final effectiveBorderRadius = borderRadius ?? theme.radius;
    final effectiveShadows = shadows ?? ShadShadows.md;

    return CustomSingleChildLayout(
      delegate: DesktopTextSelectionToolbarLayoutDelegate(anchor: anchor),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: effectiveBackgroundColor,
          border: effectiveBorder,
          borderRadius: effectiveBorderRadius,
          boxShadow: effectiveShadows,
        ),
        child: IntrinsicWidth(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final item in buttonItems)
                ShadToolbarButton(
                  label: Text(
                    _localizedLabel(item.type, l) ?? item.label ?? '',
                  ),
                  onPressed: item.onPressed,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
