part of '../select.dart';

class ShadOption<T> extends StatefulWidget {
  const ShadOption({
    super.key,
    required this.value,
    required this.child,
    this.hoveredBackgroundColor,
    this.padding,
    this.selectedIcon,
    this.radius,
    this.direction,
    this.backgroundColor,
    this.selectedBackgroundColor,
    this.textStyle,
    this.selectedTextStyle,
  });

  /// The value of the [ShadOption], it must be unique above the options.
  final T value;

  /// The child widget.
  final Widget child;

  /// The background color of the [ShadOption] when hovered, defaults to
  /// `ShadThemeData.accent`.
  final Color? hoveredBackgroundColor;

  /// The padding of the [ShadOption], defaults to
  /// `EdgeInsets.symmetric(horizontal: 8, vertical: 6)`
  final EdgeInsetsGeometry? padding;

  /// The icon of the [ShadOption] when selected.
  final Widget? selectedIcon;

  /// The radius of the [ShadOption], defaults to `ShadThemeData.radius`.
  final BorderRadius? radius;

  /// The background color of the [ShadOption], defaults to
  /// `ShadThemeData.optionTheme.backgroundColor`.
  final Color? backgroundColor;

  /// The background color of the [ShadOption] when selected, defaults to
  /// `ShadThemeData.optionTheme.selectedBackgroundColor`.
  final Color? selectedBackgroundColor;

  /// The text style of the [ShadOption], defaults to
  /// `ShadThemeData.optionTheme.textStyle`.
  final TextStyle? textStyle;

  /// The text style of the [ShadOption] when selected, defaults to
  /// `ShadThemeData.optionTheme.selectedTextStyle`.
  final TextStyle? selectedTextStyle;

  /// {@template ShadOption.direction}
  /// The direction of the ambient.
  /// {@endtemplate}
  final TextDirection? direction;

  @override
  State<ShadOption<T>> createState() => _ShadOptionState<T>();
}
