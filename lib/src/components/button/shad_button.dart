part of '../button.dart';

/// A highly customizable button widget with variant and size options.
///
/// The [ShadButton] widget provides a flexible button with multiple styling
/// variants (primary, destructive, outline, secondary, ghost, link) and sizes
/// (regular, small, large).
/// It supports rich interaction states (hover, press, focus) and can include
/// leading/trailing
/// widgets alongside text. Use named constructors for specific variants or
/// [ShadButton.raw] for full control.
class ShadButton extends StatefulWidget {
  /// Creates a primary variant button widget.
  const ShadButton({
    super.key,
    this.child,
    this.leading,
    this.trailing,
    this.onPressed,
    this.size,
    this.cursor,
    this.width,
    this.height,
    this.padding,
    this.backgroundColor,
    this.hoverBackgroundColor,
    this.foregroundColor,
    this.hoverForegroundColor,
    this.autofocus = false,
    this.focusNode,
    this.pressedBackgroundColor,
    this.pressedForegroundColor,
    this.shadows,
    this.gradient,
    this.textDecoration,
    this.hoverTextDecoration,
    this.decoration,
    this.enabled = true,
    this.onLongPress,
    this.statesController,
    this.mainAxisAlignment,
    this.crossAxisAlignment,
    this.hoverStrategies,
    this.onHoverChange,
    this.onTapDown,
    this.onTapUp,
    this.onTapCancel,
    this.onSecondaryTapDown,
    this.onSecondaryTapUp,
    this.onSecondaryTapCancel,
    this.onLongPressStart,
    this.onLongPressCancel,
    this.onLongPressUp,
    this.onLongPressDown,
    this.onLongPressEnd,
    this.onDoubleTap,
    this.onDoubleTapDown,
    this.onDoubleTapCancel,
    this.longPressDuration,
    this.textDirection,
    this.gap,
    this.onFocusChange,
    this.expands,
    this.textStyle,
    this.canRequestFocus,
  }) : variant = ShadButtonVariant.primary;

  /// Creates a button widget with a specified [variant], allowing full control
  /// over configuration.
  const ShadButton.raw({
    super.key,
    required this.variant,
    this.size,
    this.child,
    this.leading,
    this.trailing,
    this.onPressed,
    this.cursor,
    this.width,
    this.height,
    this.padding,
    this.backgroundColor,
    this.hoverBackgroundColor,
    this.foregroundColor,
    this.hoverForegroundColor,
    this.autofocus = false,
    this.focusNode,
    this.pressedBackgroundColor,
    this.pressedForegroundColor,
    this.shadows,
    this.gradient,
    this.textDecoration,
    this.hoverTextDecoration,
    this.decoration,
    this.enabled = true,
    this.onLongPress,
    this.statesController,
    this.mainAxisAlignment,
    this.crossAxisAlignment,
    this.hoverStrategies,
    this.onHoverChange,
    this.onTapDown,
    this.onTapUp,
    this.onTapCancel,
    this.onSecondaryTapDown,
    this.onSecondaryTapUp,
    this.onSecondaryTapCancel,
    this.onLongPressStart,
    this.onLongPressCancel,
    this.onLongPressUp,
    this.onLongPressDown,
    this.onLongPressEnd,
    this.onDoubleTap,
    this.onDoubleTapDown,
    this.onDoubleTapCancel,
    this.longPressDuration,
    this.textDirection,
    this.gap,
    this.onFocusChange,
    this.expands,
    this.textStyle,
    this.canRequestFocus,
  });

  /// Creates a destructive variant button widget, typically for warning or
  /// error actions.
  const ShadButton.destructive({
    super.key,
    this.child,
    this.leading,
    this.trailing,
    this.onPressed,
    this.size,
    this.cursor,
    this.width,
    this.height,
    this.padding,
    this.backgroundColor,
    this.hoverBackgroundColor,
    this.foregroundColor,
    this.hoverForegroundColor,
    this.autofocus = false,
    this.focusNode,
    this.pressedBackgroundColor,
    this.pressedForegroundColor,
    this.shadows,
    this.gradient,
    this.textDecoration,
    this.hoverTextDecoration,
    this.decoration,
    this.enabled = true,
    this.onLongPress,
    this.statesController,
    this.mainAxisAlignment,
    this.crossAxisAlignment,
    this.hoverStrategies,
    this.onHoverChange,
    this.onTapDown,
    this.onTapUp,
    this.onTapCancel,
    this.onSecondaryTapDown,
    this.onSecondaryTapUp,
    this.onSecondaryTapCancel,
    this.onLongPressStart,
    this.onLongPressCancel,
    this.onLongPressUp,
    this.onLongPressDown,
    this.onLongPressEnd,
    this.onDoubleTap,
    this.onDoubleTapDown,
    this.onDoubleTapCancel,
    this.longPressDuration,
    this.textDirection,
    this.gap,
    this.onFocusChange,
    this.expands,
    this.textStyle,
    this.canRequestFocus,
  }) : variant = ShadButtonVariant.destructive;

  /// Creates an outline variant button widget, typically with a bordered
  /// appearance.
  const ShadButton.outline({
    super.key,
    this.child,
    this.leading,
    this.trailing,
    this.onPressed,
    this.size,
    this.cursor,
    this.width,
    this.height,
    this.padding,
    this.backgroundColor,
    this.hoverBackgroundColor,
    this.foregroundColor,
    this.hoverForegroundColor,
    this.autofocus = false,
    this.focusNode,
    this.pressedBackgroundColor,
    this.pressedForegroundColor,
    this.shadows,
    this.gradient,
    this.textDecoration,
    this.hoverTextDecoration,
    this.decoration,
    this.enabled = true,
    this.onLongPress,
    this.statesController,
    this.mainAxisAlignment,
    this.crossAxisAlignment,
    this.hoverStrategies,
    this.onHoverChange,
    this.onTapDown,
    this.onTapUp,
    this.onTapCancel,
    this.onSecondaryTapDown,
    this.onSecondaryTapUp,
    this.onSecondaryTapCancel,
    this.onLongPressStart,
    this.onLongPressCancel,
    this.onLongPressUp,
    this.onLongPressDown,
    this.onLongPressEnd,
    this.onDoubleTap,
    this.onDoubleTapDown,
    this.onDoubleTapCancel,
    this.longPressDuration,
    this.textDirection,
    this.gap,
    this.onFocusChange,
    this.expands,
    this.textStyle,
    this.canRequestFocus,
  }) : variant = ShadButtonVariant.outline;

  /// Creates a secondary variant button widget, typically for less prominent
  /// actions.
  const ShadButton.secondary({
    super.key,
    this.child,
    this.leading,
    this.trailing,
    this.onPressed,
    this.size,
    this.cursor,
    this.width,
    this.height,
    this.padding,
    this.backgroundColor,
    this.hoverBackgroundColor,
    this.foregroundColor,
    this.hoverForegroundColor,
    this.autofocus = false,
    this.focusNode,
    this.pressedBackgroundColor,
    this.pressedForegroundColor,
    this.shadows,
    this.gradient,
    this.textDecoration,
    this.hoverTextDecoration,
    this.decoration,
    this.enabled = true,
    this.onLongPress,
    this.statesController,
    this.mainAxisAlignment,
    this.crossAxisAlignment,
    this.hoverStrategies,
    this.onHoverChange,
    this.onTapDown,
    this.onTapUp,
    this.onTapCancel,
    this.onSecondaryTapDown,
    this.onSecondaryTapUp,
    this.onSecondaryTapCancel,
    this.onLongPressStart,
    this.onLongPressCancel,
    this.onLongPressUp,
    this.onLongPressDown,
    this.onLongPressEnd,
    this.onDoubleTap,
    this.onDoubleTapDown,
    this.onDoubleTapCancel,
    this.longPressDuration,
    this.textDirection,
    this.gap,
    this.onFocusChange,
    this.expands,
    this.textStyle,
    this.canRequestFocus,
  }) : variant = ShadButtonVariant.secondary;

  /// Creates a ghost variant button widget, typically with minimal styling.
  const ShadButton.ghost({
    super.key,
    this.child,
    this.leading,
    this.trailing,
    this.onPressed,
    this.size,
    this.cursor,
    this.width,
    this.height,
    this.padding,
    this.backgroundColor,
    this.hoverBackgroundColor,
    this.foregroundColor,
    this.hoverForegroundColor,
    this.autofocus = false,
    this.focusNode,
    this.pressedBackgroundColor,
    this.pressedForegroundColor,
    this.shadows,
    this.gradient,
    this.textDecoration,
    this.hoverTextDecoration,
    this.decoration,
    this.enabled = true,
    this.onLongPress,
    this.statesController,
    this.mainAxisAlignment,
    this.crossAxisAlignment,
    this.hoverStrategies,
    this.onHoverChange,
    this.onTapDown,
    this.onTapUp,
    this.onTapCancel,
    this.onSecondaryTapDown,
    this.onSecondaryTapUp,
    this.onSecondaryTapCancel,
    this.onLongPressStart,
    this.onLongPressCancel,
    this.onLongPressUp,
    this.onLongPressDown,
    this.onLongPressEnd,
    this.onDoubleTap,
    this.onDoubleTapDown,
    this.onDoubleTapCancel,
    this.longPressDuration,
    this.textDirection,
    this.gap,
    this.onFocusChange,
    this.expands,
    this.textStyle,
    this.canRequestFocus,
  }) : variant = ShadButtonVariant.ghost;

  /// Creates a link variant button widget, styled like a hyperlink.
  const ShadButton.link({
    super.key,
    required this.child,
    this.onPressed,
    this.size,
    this.cursor,
    this.width,
    this.height,
    this.padding,
    this.backgroundColor,
    this.hoverBackgroundColor,
    this.foregroundColor,
    this.hoverForegroundColor,
    this.autofocus = false,
    this.focusNode,
    this.pressedBackgroundColor,
    this.pressedForegroundColor,
    this.shadows,
    this.gradient,
    this.textDecoration,
    this.hoverTextDecoration,
    this.decoration,
    this.enabled = true,
    this.onLongPress,
    this.statesController,
    this.mainAxisAlignment,
    this.crossAxisAlignment,
    this.hoverStrategies,
    this.onHoverChange,
    this.onTapDown,
    this.onTapUp,
    this.onTapCancel,
    this.onSecondaryTapDown,
    this.onSecondaryTapUp,
    this.onSecondaryTapCancel,
    this.onLongPressStart,
    this.onLongPressCancel,
    this.onLongPressUp,
    this.onLongPressDown,
    this.onLongPressEnd,
    this.onDoubleTap,
    this.onDoubleTapDown,
    this.onDoubleTapCancel,
    this.longPressDuration,
    this.textDirection,
    this.gap,
    this.onFocusChange,
    this.expands,
    this.leading,
    this.trailing,
    this.textStyle,
    this.canRequestFocus,
  }) : variant = ShadButtonVariant.link;

  /// The callback invoked when the button is tapped.
  final VoidCallback? onPressed;

  /// The callback invoked when the button is long-pressed, adding long-press
  /// functionality if provided.
  final VoidCallback? onLongPress;

  /// The widget displayed before the main [child], typically an icon or small
  /// graphic.
  final Widget? leading;

  /// The main content widget of the button, typically a [Text] widget.
  final Widget? child;

  /// The widget displayed after the main [child], typically an icon or small
  /// graphic.
  final Widget? trailing;

  /// The variant of the button, one of [ShadButtonVariant] options (primary,
  /// destructive, etc.).
  final ShadButtonVariant variant;

  /// The size of the button, one of [ShadButtonSize] options (regular, sm, lg).
  final ShadButtonSize? size;

  /// The mouse cursor displayed over the button, overriding the theme default
  /// if specified.
  final MouseCursor? cursor;

  /// The explicit minimum width of the button, overriding size-based defaults.
  final double? width;

  /// The explicit minimum height of the button, overriding size-based defaults.
  final double? height;

  /// Padding around the button's content, overriding size-based defaults if
  /// specified.
  final EdgeInsetsGeometry? padding;

  /// The background color of the button when not hovered or pressed, overriding
  /// the theme default if provided.
  final Color? backgroundColor;

  /// The background color of the button when hovered, overriding the theme
  /// default if provided.
  final Color? hoverBackgroundColor;

  /// The color of the button's content (e.g., text, icons) when not hovered or
  /// pressed.
  final Color? foregroundColor;

  /// The color of the button's content when hovered, overriding the theme
  /// default if provided.
  final Color? hoverForegroundColor;

  /// Whether the button should automatically receive focus when the widget is
  /// built.
  final bool autofocus;

  /// The focus node for keyboard navigation, created internally if not
  /// provided.
  final FocusNode? focusNode;

  /// The background color of the button when pressed, overriding the theme
  /// default if provided.
  final Color? pressedBackgroundColor;

  /// The foreground color of the button when pressed, overriding the theme
  /// default if provided.
  final Color? pressedForegroundColor;

  /// The list of box shadows applied to the button, overriding the theme
  /// default if provided.
  final List<BoxShadow>? shadows;

  /// The gradient applied to the button's background, overriding the theme
  /// default if provided.
  final Gradient? gradient;

  /// The text decoration applied to the button's text when not hovered,
  /// overriding the theme default if provided.
  final TextDecoration? textDecoration;

  /// The text decoration applied to the button's text when hovered, overriding
  /// the theme default if provided.
  final TextDecoration? hoverTextDecoration;

  /// Custom decoration for the button, merged with theme defaults if provided.
  final ShadDecoration? decoration;

  /// Whether the button is interactive, defaults to true.
  final bool enabled;

  /// The controller for managing button states (e.g., hovered, pressed,
  /// focused).
  final ShadStatesController? statesController;

  /// The gap between the button's items (e.g., [leading], [child], [trailing]).
  final double? gap;

  /// The main axis alignment of the button's content within its [Row].
  final MainAxisAlignment? mainAxisAlignment;

  /// The cross axis alignment of the button's content within its [Row].
  final CrossAxisAlignment? crossAxisAlignment;

  /// The strategies for handling hover behavior, overriding the theme default
  /// if provided.
  final ShadHoverStrategies? hoverStrategies;

  /// Callback invoked when the hover state changes, providing the new hover
  /// value.
  final ValueChanged<bool>? onHoverChange;

  /// Callback invoked when a tap begins, providing tap details.
  final ValueChanged<TapDownDetails>? onTapDown;

  /// Callback invoked when a tap ends, providing tap details.
  final ValueChanged<TapUpDetails>? onTapUp;

  /// Callback invoked when a tap is canceled.
  final VoidCallback? onTapCancel;

  /// Callback invoked when a secondary (e.g., right-click) tap begins,
  /// providing tap details.
  final ValueChanged<TapDownDetails>? onSecondaryTapDown;

  /// Callback invoked when a secondary tap ends, providing tap details.
  final ValueChanged<TapUpDetails>? onSecondaryTapUp;

  /// Callback invoked when a secondary tap is canceled.
  final VoidCallback? onSecondaryTapCancel;

  /// Callback invoked when a long press begins, providing details.
  final ValueChanged<LongPressStartDetails>? onLongPressStart;

  /// Callback invoked when a long press is canceled.
  final VoidCallback? onLongPressCancel;

  /// Callback invoked when a long press ends by lifting.
  final VoidCallback? onLongPressUp;

  /// Callback invoked when a long press is detected, providing details.
  final ValueChanged<LongPressDownDetails>? onLongPressDown;

  /// Callback invoked when a long press ends, providing details.
  final ValueChanged<LongPressEndDetails>? onLongPressEnd;

  /// Callback invoked when a double tap occurs.
  final VoidCallback? onDoubleTap;

  /// Callback invoked when a double tap begins, providing details.
  final ValueChanged<TapDownDetails>? onDoubleTapDown;

  /// Callback invoked when a double tap is canceled.
  final VoidCallback? onDoubleTapCancel;

  /// The duration required to trigger a long press, overriding the theme
  /// default if provided.
  final Duration? longPressDuration;

  /// The text direction for the button's content, overriding the default if
  /// specified.
  final TextDirection? textDirection;

  /// Callback invoked when the focus state changes, providing the new focus
  /// value.
  final ValueChanged<bool>? onFocusChange;

  /// Whether the [child] expands to fill available space along the main axis.
  final bool? expands;

  /// The text style applied to the button's [child] when it is a [Text] widget,
  /// overriding the theme default if provided.
  final TextStyle? textStyle;

  /// Whether the button can request focus.
  final bool? canRequestFocus;

  @override
  State<ShadButton> createState() => _ShadButtonState();
}
