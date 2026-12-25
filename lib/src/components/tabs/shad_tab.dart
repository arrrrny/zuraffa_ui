part of '../tabs.dart';

/// {@template ShadTab}
/// Represents a single tab item within a [ShadTabs] widget.
///
/// Includes properties for styling, content, and interaction handling.
/// {@endtemplate}
class ShadTab<T> extends StatefulWidget implements PreferredSizeWidget {
  /// {@macro ShadTab}
  const ShadTab({
    super.key,
    required this.value,
    required this.child,
    this.content,
    this.leading,
    this.trailing,
    this.enabled = true,
    this.flex = 1,
    this.height,
    this.width,
    this.backgroundColor,
    this.selectedBackgroundColor,
    this.hoverBackgroundColor,
    this.selectedHoverBackgroundColor,
    this.padding,
    this.decoration,
    this.selectedDecoration,
    this.foregroundColor,
    this.selectedForegroundColor,
    this.textStyle,
    this.shadows,
    this.selectedShadows,
    this.focusNode,
    this.onPressed,
    this.onLongPress,
    this.size,
    this.cursor,
    this.hoverForegroundColor,
    this.autofocus = false,
    this.pressedBackgroundColor,
    this.pressedForegroundColor,
    this.gradient,
    this.textDecoration,
    this.hoverTextDecoration,
    this.statesController,
    this.mainAxisAlignment,
    this.crossAxisAlignment,
    this.hoverStrategies,
    this.onHoverChange,
    this.onTapDown,
    this.onTapUp,
    this.onTapCancel,
    this.onLongPressStart,
    this.onLongPressCancel,
    this.onLongPressUp,
    this.onLongPressDown,
    this.onLongPressEnd,
    this.onDoubleTap,
    this.onDoubleTapDown,
    this.onDoubleTapCancel,
    this.longPressDuration,
    this.expandContent,
    this.maintainState,
  });

  /// {@template ShadTab.value}
  /// The value associated with this tab, used for selection and identification.
  /// {@endtemplate}
  final T value;

  /// {@template ShadTab.child}
  /// The widget to display as the tab's label, typically a [Text] widget.
  /// {@endtemplate}
  final Widget child;

  /// {@template ShadTab.content}
  /// The widget to display as the content associated with this tab.
  ///
  /// Displayed when the tab is selected.
  /// {@endtemplate}
  final Widget? content;

  /// {@template ShadTab.leading}
  /// A widget to display at the start of the tab, often an [Icon].
  /// {@endtemplate}
  final Widget? leading;

  /// {@template ShadTab.trailing}
  /// A widget to display at the end of the tab.
  /// {@endtemplate}
  final Widget? trailing;

  /// {@template ShadTab.enabled}
  /// Whether the tab is enabled and can be selected.
  ///
  /// Defaults to true.
  /// {@endtemplate}
  final bool enabled;

  /// {@template ShadTab.flex}
  /// Flex factor for the tab when it's part of a [Row] in a non-scrollable
  /// [ShadTabs].
  ///
  /// Ignored when [ShadTabs] is scrollable. Defaults to 1.
  /// {@endtemplate}
  final int flex;

  /// {@template ShadTab.height}
  /// Height of the tab.
  ///
  /// Defaults to 32.
  /// {@endtemplate}
  final double? height;

  /// {@template ShadTab.width}
  /// Width of the tab.
  ///
  /// In non-scrollable [ShadTabs], defaults to `double.infinity`. In scrollable
  /// [ShadTabs], defaults to null, allowing the tab to size to its content.
  /// {@endtemplate}
  final double? width;

  /// {@template ShadTab.backgroundColor}
  /// Background color of the tab when unselected.
  ///
  /// Defaults to `Colors.transparent`.
  /// {@endtemplate}
  final Color? backgroundColor;

  /// {@template ShadTab.selectedBackgroundColor}
  /// Background color of the tab when selected.
  ///
  /// Defaults to theme's background color.
  /// {@endtemplate}
  final Color? selectedBackgroundColor;

  /// {@template ShadTab.hoverBackgroundColor}
  /// Background color when hovered.
  ///
  /// Defaults to [backgroundColor].
  /// {@endtemplate}
  final Color? hoverBackgroundColor;

  /// {@template ShadTab.selectedHoverBackgroundColor}
  /// Background color when selected and hovered.
  ///
  /// Defaults to [selectedBackgroundColor].
  /// {@endtemplate}
  final Color? selectedHoverBackgroundColor;

  /// {@template ShadTab.padding}
  /// Padding within the tab.
  ///
  /// Defaults to `EdgeInsets.symmetric(horizontal: 12, vertical: 6)`.
  /// {@endtemplate}
  final EdgeInsetsGeometry? padding;

  /// {@template ShadTab.decoration}
  /// Decoration for the tab when unselected.
  ///
  /// Uses [ShadDecoration].
  /// {@endtemplate}
  final ShadDecoration? decoration;

  /// {@template ShadTab.selectedDecoration}
  /// Decoration for the tab when selected.
  ///
  /// Defaults to [decoration]. Uses [ShadDecoration].
  /// {@endtemplate}
  final ShadDecoration? selectedDecoration;

  /// {@template ShadTab.foregroundColor}
  /// Foreground color (text/icon color) when unselected.
  ///
  /// Defaults to theme's foreground color.
  /// {@endtemplate}
  final Color? foregroundColor;

  /// {@template ShadTab.selectedForegroundColor}
  /// Foreground color when selected.
  ///
  /// Defaults to [foregroundColor].
  /// {@endtemplate}
  final Color? selectedForegroundColor;

  /// {@template ShadTab.textStyle}
  /// Text style for the tab label.
  ///
  /// Defaults to theme's small text style.
  /// {@endtemplate}
  final TextStyle? textStyle;

  /// {@template ShadTab.shadows}
  /// Shadows for the tab when unselected.
  ///
  /// Defaults to small shadows ([ShadShadows.sm]).
  /// {@endtemplate}
  final List<BoxShadow>? shadows;

  /// {@template ShadTab.selectedShadows}
  /// Shadows for the tab when selected.
  ///
  /// Defaults to small shadows ([ShadShadows.sm]).
  /// {@endtemplate}
  final List<BoxShadow>? selectedShadows;

  /// {@template ShadTab.focusNode}
  /// Focus node to control the focus state of the tab.
  ///
  /// If null, an internal [FocusNode] is created.
  /// {@endtemplate}
  final FocusNode? focusNode;

  /// {@template ShadTab.onPressed}
  /// Callback for tap events on the tab.
  /// {@endtemplate}
  final VoidCallback? onPressed;

  /// {@template ShadTab.onLongPress}
  /// Callback for long-press events on the tab.
  /// {@endtemplate}
  final VoidCallback? onLongPress;

  /// {@template ShadTab.size}
  /// Size configuration for the tab, uses [ShadButtonSize].
  /// {@endtemplate}
  final ShadButtonSize? size;

  /// {@template ShadTab.cursor}
  /// Mouse cursor when hovering over the tab.
  /// {@endtemplate}
  final MouseCursor? cursor;

  /// {@template ShadTab.hoverForegroundColor}
  /// Foreground color when hovered.
  /// {@endtemplate}
  final Color? hoverForegroundColor;

  /// {@template ShadTab.autofocus}
  /// Whether the tab should automatically focus on build.
  ///
  /// Defaults to false.
  /// {@endtemplate}
  final bool autofocus;

  /// {@template ShadTab.pressedBackgroundColor}
  /// Background color when pressed.
  /// {@endtemplate}
  final Color? pressedBackgroundColor;

  /// {@template ShadTab.pressedForegroundColor}
  /// Foreground color when pressed.
  /// {@endtemplate}
  final Color? pressedForegroundColor;

  /// {@template ShadTab.gradient}
  /// Background gradient for the tab.
  /// {@endtemplate}
  final Gradient? gradient;

  /// {@template ShadTab.textDecoration}
  /// Text decoration for the tab label.
  /// {@endtemplate}
  final TextDecoration? textDecoration;

  /// {@template ShadTab.hoverTextDecoration}
  /// Text decoration when hovered.
  /// {@endtemplate}
  final TextDecoration? hoverTextDecoration;

  /// {@template ShadTab.statesController}
  /// Custom states controller for managing tab states.
  /// {@endtemplate}
  final ShadStatesController? statesController;

  /// {@macro ShadButton.mainAxisAlignment}
  final MainAxisAlignment? mainAxisAlignment;

  /// {@macro ShadButton.crossAxisAlignment}
  final CrossAxisAlignment? crossAxisAlignment;

  /// {@macro ShadButton.hoverStrategies}
  final ShadHoverStrategies? hoverStrategies;

  /// {@macro ShadButton.onHoverChange}
  final ValueChanged<bool>? onHoverChange;

  /// {@macro ShadButton.onTapDown}
  final ValueChanged<TapDownDetails>? onTapDown;

  /// {@macro ShadButton.onTapUp}
  final ValueChanged<TapUpDetails>? onTapUp;

  /// {@macro ShadButton.onTapCancel}
  final VoidCallback? onTapCancel;

  /// {@macro ShadButton.onLongPressStart}
  final ValueChanged<LongPressStartDetails>? onLongPressStart;

  /// {@macro ShadButton.onLongPressCancel}
  final VoidCallback? onLongPressCancel;

  /// {@macro ShadButton.onLongPressUp}
  final VoidCallback? onLongPressUp;

  /// {@macro ShadButton.onLongPressDown}
  final ValueChanged<LongPressDownDetails>? onLongPressDown;

  /// {@macro ShadButton.onLongPressEnd}
  final ValueChanged<LongPressEndDetails>? onLongPressEnd;

  /// {@macro ShadButton.onDoubleTap}
  final VoidCallback? onDoubleTap;

  /// {@macro ShadButton.onDoubleTapDown}
  final ValueChanged<TapDownDetails>? onDoubleTapDown;

  /// {@macro ShadButton.onDoubleTapCancel}
  final VoidCallback? onDoubleTapCancel;

  /// {@macro ShadButton.longPressDuration}
  final Duration? longPressDuration;

  /// {@template ShadTab.expand}
  /// Whether the tab content should be expanded, defaults to `false`.
  /// {@endtemplate}
  final bool? expandContent;

  /// {@template ShadTab.maintainState}
  /// Whether to maintain the state of this tab when switching away from it.
  ///
  /// When set, overrides the global [ShadTabs.maintainState] for this specific
  /// tab. When null, falls back to [ShadTabs.maintainState] (which defaults to
  /// true).
  /// {@endtemplate}
  final bool? maintainState;

  @override
  State<ShadTab<T>> createState() => _ShadTabState<T>();

  @override
  Size get preferredSize {
    return Size.fromHeight(height ?? 32);
  }
}
