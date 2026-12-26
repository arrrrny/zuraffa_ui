part of '../input.dart';

class _InputSelectionGestureDetectorBuilder
    extends TextSelectionGestureDetectorBuilder {
  _InputSelectionGestureDetectorBuilder({
    required ShadInputState state,
  }) : _state = state,
       super(delegate: state);

  final ShadInputState _state;

  @override
  void onForcePressStart(ForcePressDetails details) {
    super.onForcePressStart(details);
    if (delegate.selectionEnabled && shouldShowSelectionToolbar) {
      editableText.showToolbar();
    }
  }

  @override
  void onForcePressEnd(ForcePressDetails details) {
    // Not required.
  }

  @override
  void onUserTap() {
    _state.widget.onPressed?.call();
  }

  @override
  bool get onUserTapAlwaysCalled => _state.widget.onPressedAlwaysCalled;

  @override
  void onSingleLongTapStart(LongPressStartDetails details) {
    super.onSingleLongTapStart(details);
    if (delegate.selectionEnabled) {
      switch (defaultTargetPlatform) {
        case TargetPlatform.iOS:
        case TargetPlatform.macOS:
          break;
        case TargetPlatform.android:
        case TargetPlatform.fuchsia:
        case TargetPlatform.linux:
        case TargetPlatform.windows:
          unawaited(Feedback.forLongPress(_state.context));
      }
    }
  }
}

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
