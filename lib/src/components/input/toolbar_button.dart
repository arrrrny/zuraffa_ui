part of '../input.dart';

/// A button used inside [ShadTextSelectionToolbar].
///
/// Displays a [label] widget with an optional hover highlight and
/// custom styling. The [label] is wrapped in a [DefaultTextStyle] so
/// plain [Text] widgets pick up the effective style automatically.
@Deprecated(
  'Use ShadContextMenuItem instead. '
  'This widget will be removed in a future release.',
)
class ShadToolbarButton extends StatefulWidget {
  @Deprecated(
    'Use ShadContextMenu with ShadContextMenuItem instead. '
    'This widget will be removed in a future release.',
  )
  const ShadToolbarButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.padding,
    this.color,
    this.hoverColor,
    this.textStyle,
  });

  /// The content of the button.
  final Widget label;

  /// Called when the button is pressed.
  final VoidCallback? onPressed;

  /// Padding around the button content.
  /// Defaults to `EdgeInsets.symmetric(horizontal: 8, vertical: 6)`.
  final EdgeInsetsGeometry? padding;

  /// Background color of the button. Defaults to transparent.
  final Color? color;

  /// Background color of the button when hovered.
  /// Defaults to [ShadColorScheme.accent].
  final Color? hoverColor;

  /// Text style applied to the [label] via [DefaultTextStyle].
  /// Defaults to [ShadTextTheme.small] with normal weight and
  /// [ShadColorScheme.foreground] color.
  final TextStyle? textStyle;

  @override
  State<ShadToolbarButton> createState() => _ShadToolbarButtonState();
}

// State class of the deprecated ShadToolbarButton; it goes away with it.
// ignore: deprecated_member_use_from_same_package
class _ShadToolbarButtonState extends State<ShadToolbarButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final effectiveTextStyle =
        widget.textStyle ??
        theme.textTheme.small.copyWith(
          fontWeight: FontWeight.normal,
          color: theme.colorScheme.foreground,
        );
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) {
          widget.onPressed?.call();
        },
        child: Container(
          padding:
              widget.padding ??
              const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          color: _hovered
              ? (widget.hoverColor ?? theme.colorScheme.accent)
              : widget.color,
          child: DefaultTextStyle(
            style: effectiveTextStyle,
            child: widget.label,
          ),
        ),
      ),
    );
  }
}
