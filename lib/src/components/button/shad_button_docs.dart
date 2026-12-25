part of '../button.dart';

// The {@@template ShadButton.*} doc blocks for the ShadButton fields.
// (kept in one part so the class file stays within the 600-LOC cap; the
//  blocks are library-scoped templates that date_picker.dart pulls in
//  via {@macro ShadButton.*} and still resolve.)

/// {@template ShadButton.onPressed}
/// The callback invoked when the button is tapped.
/// {@endtemplate}

/// {@template ShadButton.onLongPress}
/// The callback invoked when the button is long-pressed, adding long-press
/// functionality if provided. Controlled by [longPressDuration] for timing.
/// {@endtemplate}

/// {@template ShadButton.leading}
/// The widget displayed before the main [child], typically an icon or small
/// graphic. Positioned according to [mainAxisAlignment] and [textDirection].
/// {@endtemplate}

/// {@template ShadButton.child}
/// The main content widget of the button, typically a [Text] widget.
/// Styled with the foreground color and theme text styles.
/// {@endtemplate}

/// {@template ShadButton.trailing}
/// The widget displayed after the main [child], typically an icon or small
/// graphic. Positioned according to [mainAxisAlignment] and [textDirection].
/// {@endtemplate}

/// {@template ShadButton.variant}
/// The variant of the button, one of [ShadButtonVariant] options (primary,
/// destructive, etc.). Determines the visual style applied through the
/// [ShadTheme].
/// {@endtemplate}

/// {@template ShadButton.size}
/// The size of the button, one of [ShadButtonSize] options (regular, sm, lg).
/// Affects dimensions and padding unless overridden by [width], [height], or
/// [padding].
/// {@endtemplate}

/// {@template ShadButton.cursor}
/// The mouse cursor displayed over the button, overriding the theme default
/// if specified. Typically [SystemMouseCursors.click] when enabled.
/// {@endtemplate}

/// {@template ShadButton.width}
/// The explicit minimum width of the button, overriding size-based defaults.
/// If null, it falls back to theme or size-specific minimums. When set to 0,
/// or a value smaller than the child's width the button's width will be
/// determined by its child.
/// {@endtemplate}

/// {@template ShadButton.height}
/// The explicit minimum height of the button, overriding size-based defaults.
/// If null, it falls back to theme or size-specific minimums. When set to 0,
/// or a value smaller than the child's height the button's height will be
/// determined by its child.
/// {@endtemplate}

/// {@template ShadButton.padding}
/// Padding around the button's content, overriding size-based defaults
/// if specified. Controls internal spacing within the button.
/// {@endtemplate}

/// {@template ShadButton.backgroundColor}
/// The background color of the button when not hovered or pressed, overriding
/// the theme default if provided. Changes based on [variant] if not
/// explicitly set.
/// {@endtemplate}

/// {@template ShadButton.hoverBackgroundColor}
/// The background color of the button when hovered, overriding the theme
/// default if provided.
/// Applied during mouse hover for visual feedback.
/// {@endtemplate}

/// {@template ShadButton.foregroundColor}
/// The color of the button's content (e.g., text, icons) when not hovered or
/// pressed.
/// Overrides the theme default if provided; required in theme if not set.
/// {@endtemplate}

/// {@template ShadButton.hoverForegroundColor}
/// The color of the button's content when hovered, overriding the theme
/// default if provided.
/// Applied during mouse hover for visual feedback.
/// {@endtemplate}

/// {@template ShadButton.autofocus}
/// Whether the button should automatically receive focus when the widget is
/// built. Defaults to false; managed by [focusNode].
/// {@endtemplate}

/// {@template ShadButton.focusNode}
/// The focus node for keyboard navigation, created internally if not
/// provided. Enables focus handling and shortcuts like Enter key activation.
/// {@endtemplate}

/// {@template ShadButton.pressedBackgroundColor}
/// The background color of the button when pressed, overriding the theme
/// default if provided. Applied during tap or long-press interactions.
/// {@endtemplate}

/// {@template ShadButton.pressedForegroundColor}
/// The foreground color of the button when pressed, overriding the theme
/// default if provided. Applied to content during tap or long-press
/// interactions.
/// {@endtemplate}

/// {@template ShadButton.shadows}
/// The list of box shadows applied to the button, overriding the theme
/// default if provided. Enhances visual depth and elevation.
/// {@endtemplate}

/// {@template ShadButton.gradient}
/// The gradient applied to the button's background, overriding the theme
/// default if provided. Supersedes [backgroundColor] if both are set.
/// {@endtemplate}

/// {@template ShadButton.textDecoration}
/// The text decoration applied to the button's text when not hovered,
/// overriding the theme default if provided. E.g., [TextDecoration.underline]
/// for styling.
/// {@endtemplate}

/// {@template ShadButton.hoverTextDecoration}
/// The text decoration applied to the button's text when hovered, overriding
/// the theme default if provided. Applied during mouse hover for visual
/// feedback.
/// {@endtemplate}

/// {@template ShadButton.decoration}
/// Custom decoration for the button, merged with theme defaults if provided.
/// Allows advanced styling beyond basic colors and shadows.
/// {@endtemplate}

/// {@template ShadButton.enabled}
/// Whether the button is interactive, defaults to true.
/// If false, the button is disabled, visually dimmed, and non-responsive.
/// {@endtemplate}

/// {@template ShadButton.statesController}
/// The controller for managing button states (e.g., hovered, pressed,
/// focused). If null, an internal controller is created.
/// {@endtemplate}

/// {@template ShadButton.gap}
/// The gap between the button's items (e.g., [leading], [child], [trailing]).
/// Defaults to 8 pixels if not specified.
/// {@endtemplate}

/// {@template ShadButton.mainAxisAlignment}
/// The main axis alignment of the button's content within its [Row].
/// Defaults to [MainAxisAlignment.center] if not specified.
/// {@endtemplate}

/// {@template ShadButton.crossAxisAlignment}
/// The cross axis alignment of the button's content within its [Row].
/// Defaults to [CrossAxisAlignment.center] if not specified.
/// {@endtemplate}

/// {@template ShadButton.hoverStrategies}
/// The strategies for handling hover behavior, overriding the theme default
/// if provided. Controls how hover states are detected and applied.
/// {@endtemplate}

/// {@template ShadButton.onHoverChange}
/// Callback invoked when the hover state changes, providing the new hover
/// value. Complements internal hover state management.
/// {@endtemplate}

/// {@template ShadButton.onTapDown}
/// Callback invoked when a tap begins, providing tap details.
/// Triggers the pressed state visually.
/// {@endtemplate}

/// {@template ShadButton.onTapUp}
/// Callback invoked when a tap ends, providing tap details.
/// Ends the pressed state visually.
/// {@endtemplate}

/// {@template ShadButton.onTapCancel}
/// Callback invoked when a tap is canceled.
/// Resets the pressed state.
/// {@endtemplate}

/// {@template ShadButton.onSecondaryTapDown}
/// Callback invoked when a secondary (e.g., right-click) tap begins,
/// providing tap details. For advanced gesture handling.
/// {@endtemplate}

/// {@template ShadButton.onSecondaryTapUp}
/// Callback invoked when a secondary tap ends, providing tap details.
/// For advanced gesture handling.
/// {@endtemplate}

/// {@template ShadButton.onSecondaryTapCancel}
/// Callback invoked when a secondary tap is canceled.
/// For advanced gesture handling.
/// {@endtemplate}

/// {@template ShadButton.onLongPressStart}
/// Callback invoked when a long press begins, providing details.
/// Part of long-press gesture handling.
/// {@endtemplate}

/// {@template ShadButton.onLongPressCancel}
/// Callback invoked when a long press is canceled.
/// Part of long-press gesture handling.
/// {@endtemplate}

/// {@template ShadButton.onLongPressUp}
/// Callback invoked when a long press ends by lifting.
/// Part of long-press gesture handling.
/// {@endtemplate}

/// {@template ShadButton.onLongPressDown}
/// Callback invoked when a long press is detected, providing details.
/// Part of long-press gesture handling.
/// {@endtemplate}

/// {@template ShadButton.onLongPressEnd}
/// Callback invoked when a long press ends, providing details.
/// Part of long-press gesture handling.
/// {@endtemplate}

/// {@template ShadButton.onDoubleTap}
/// Callback invoked when a double tap occurs.
/// For advanced gesture handling.
/// {@endtemplate}

/// {@template ShadButton.onDoubleTapDown}
/// Callback invoked when a double tap begins, providing details.
/// For advanced gesture handling.
/// {@endtemplate}

/// {@template ShadButton.onDoubleTapCancel}
/// Callback invoked when a double tap is canceled.
/// For advanced gesture handling.
/// {@endtemplate}

/// {@template ShadButton.longPressDuration}
/// The duration required to trigger a long press, overriding the theme
/// default if provided. Controls the timing of [onLongPress] and related
/// callbacks.
/// {@endtemplate}

/// {@template ShadButton.textDirection}
/// The text direction for the button's content, overriding the default if
/// specified. Can be set to [TextDirection.ltr] or [TextDirection.rtl].
/// {@endtemplate}

/// {@template ShadButton.onFocusChange}
/// Callback invoked when the focus state changes, providing the new focus
/// value. Complements internal focus state management.
/// {@endtemplate}

/// {@template ShadButton.expands}
/// Whether the [child] expands to fill available space along the main axis.
/// Defaults to false if not specified.
/// {@endtemplate}

/// {@template ShadButton.textStyle}
/// The text style applied to the button's [child] when it is a [Text] widget,
/// overriding the theme default if provided.
/// Allows customization of font size, weight, and other text properties.
/// {@endtemplate}

/// {@template ShadButton.canRequestFocus}
/// Whether the button can request focus.
/// Defaults to true if [enabled] is true, false otherwise.
/// {@endtemplate}
