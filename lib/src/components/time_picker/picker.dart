part of '../time_picker.dart';

/// {@template ShadTimePicker}
/// A customizable time picker component with hour, minute, and second inputs.
///
/// Supports different variants, layouts, and extensive styling options.
/// {@endtemplate}
class ShadTimePicker extends StatefulWidget {
  /// Creates a [ShadTimePicker] with the primary variant (24-hour format).
  const ShadTimePicker({
    super.key,
    this.axis,
    this.spacing,
    this.runSpacing,
    this.jumpToNextFieldWhenFilled,
    this.onChanged,
    this.initialValue,
    this.hourLabel,
    this.minuteLabel,
    this.secondLabel,
    this.hourPlaceholder,
    this.minutePlaceholder,
    this.secondPlaceholder,
    this.leading,
    this.trailing,
    this.alignment,
    this.runAlignment,
    this.crossAxisAlignment,
    this.maxHour = 23,
    this.maxMinute = 59,
    this.maxSecond = 59,
    this.minHour = 0,
    this.minMinute = 0,
    this.minSecond = 0,
    this.gap,
    this.style,
    this.labelStyle,
    this.placeholderStyle,
    this.fieldWidth,
    this.fieldPadding,
    this.fieldDecoration,
    this.controller,
    this.enabled = true,
    this.keyboardToolbarBuilder,
    this.showHours,
    this.showSeconds,
    this.showMinutes,
  }) : variant = ShadTimePickerVariant.primary,
       initialDayPeriod = null,
       periodLabel = null,
       periodPlaceholder = null,
       periodHeight = null,
       periodDecoration = null,
       periodMinWidth = null,
       assert(
         false != showHours || false != showMinutes || false != showSeconds,
         '''At least one of showHours, showMinutes, or showSeconds must not be false''',
       );

  /// Creates a [ShadTimePicker] with the period variant (12-hour format with AM/PM).
  const ShadTimePicker.period({
    super.key,
    this.axis,
    this.spacing,
    this.runSpacing,
    this.jumpToNextFieldWhenFilled,
    this.onChanged,
    this.initialValue,
    this.hourLabel,
    this.minuteLabel,
    this.secondLabel,
    this.hourPlaceholder,
    this.minutePlaceholder,
    this.secondPlaceholder,
    this.leading,
    this.trailing,
    this.alignment,
    this.runAlignment,
    this.crossAxisAlignment,
    this.maxHour = 12,
    this.maxMinute = 59,
    this.maxSecond = 59,
    this.minHour = 0,
    this.minMinute = 0,
    this.minSecond = 0,
    this.initialDayPeriod,
    this.periodLabel,
    this.periodPlaceholder,
    this.periodHeight,
    this.periodMinWidth,
    this.gap,
    this.style,
    this.labelStyle,
    this.placeholderStyle,
    this.fieldWidth,
    this.fieldPadding,
    this.fieldDecoration,
    this.periodDecoration,
    this.controller,
    this.enabled = true,
    this.keyboardToolbarBuilder,
    this.showHours,
    this.showMinutes,
    this.showSeconds,
  }) : variant = ShadTimePickerVariant.period,
       assert(
         false != showHours || false != showMinutes || false != showSeconds,
         '''At least one of showHours, showMinutes, or showSeconds must not be false''',
       );

  /// Creates a [ShadTimePicker] with a raw variant, allowing explicit variant
  /// specification.
  const ShadTimePicker.raw({
    super.key,
    required this.variant,
    this.axis,
    this.spacing,
    this.runSpacing,
    this.jumpToNextFieldWhenFilled,
    this.onChanged,
    this.initialValue,
    this.hourLabel,
    this.minuteLabel,
    this.secondLabel,
    this.hourPlaceholder,
    this.minutePlaceholder,
    this.secondPlaceholder,
    this.leading,
    this.trailing,
    this.alignment,
    this.runAlignment,
    this.crossAxisAlignment,
    this.maxHour = 23,
    this.maxMinute = 59,
    this.maxSecond = 59,
    this.minHour = 0,
    this.minMinute = 0,
    this.minSecond = 0,
    this.initialDayPeriod,
    this.periodLabel,
    this.periodPlaceholder,
    this.periodHeight,
    this.periodMinWidth,
    this.gap,
    this.style,
    this.labelStyle,
    this.placeholderStyle,
    this.fieldWidth,
    this.fieldPadding,
    this.fieldDecoration,
    this.periodDecoration,
    this.controller,
    this.enabled = true,
    this.keyboardToolbarBuilder,
    this.showHours,
    this.showMinutes,
    this.showSeconds,
  }) : assert(
         false != showHours || false != showMinutes || false != showSeconds,
         '''At least one of showHours, showMinutes, or showSeconds must not be false''',
       );

  /// {@template ShadTimePicker.axis}
  /// The axis along which the fields are laid out. Defaults to `horizontal`.
  /// {@endtemplate}
  final Axis? axis;

  /// {@template ShadTimePicker.spacing}
  /// The spacing between the fields in the picker. Defaults to `8`.
  /// {@endtemplate}
  final double? spacing;

  /// {@template ShadTimePicker.runSpacing}
  /// The run spacing between the fields in the picker. Defaults to `4`.
  /// {@endtemplate}
  final double? runSpacing;

  /// {@template ShadTimePicker.jumpToNextFieldWhenFilled}
  /// Whether the focus should jump to the next field when the current field is
  /// filled. Defaults to `true`.
  /// {@endtemplate}
  final bool? jumpToNextFieldWhenFilled;

  /// {@template ShadTimePicker.onChanged}
  /// The callback that is called when the selected time changes.
  /// {@endtemplate}
  final ValueChanged<ShadTimeOfDay>? onChanged;

  /// {@template ShadTimePicker.initialValue}
  /// The initial time to show in the picker, defaults to null.
  /// {@endtemplate}
  final ShadTimeOfDay? initialValue;

  /// {@template ShadTimePicker.hourLabel}
  /// The widget to display as the label for the hour field.
  /// {@endtemplate}
  final Widget? hourLabel;

  /// {@template ShadTimePicker.minuteLabel}
  /// The widget to display as the label for the minute field.
  /// {@endtemplate}
  final Widget? minuteLabel;

  /// {@template ShadTimePicker.secondLabel}
  /// The widget to display as the label for the second field.
  /// {@endtemplate}
  final Widget? secondLabel;

  /// {@template ShadTimePicker.hourPlaceholder}
  /// The widget to display as the placeholder for the hour field, defaults to
  /// `Text('00')`.
  /// {@endtemplate}
  final Widget? hourPlaceholder;

  /// {@template ShadTimePicker.minutePlaceholder}
  /// The widget to display as the placeholder for the minute field, defaults to
  /// `Text('00')`.
  /// {@endtemplate}
  final Widget? minutePlaceholder;

  /// {@template ShadTimePicker.secondPlaceholder}
  /// The widget to display as the placeholder for the second field, defaults to
  /// `Text('00')`.
  /// {@endtemplate}
  final Widget? secondPlaceholder;

  /// {@template ShadTimePicker.leading}
  /// The widget to display before the fields in the picker.
  /// {@endtemplate}
  final Widget? leading;

  /// {@template ShadTimePicker.trailing}
  /// The widget to display after the fields in the picker.
  /// {@endtemplate}
  final Widget? trailing;

  /// {@template ShadTimePicker.alignment}
  /// The alignment of the fields in the picker. Defaults to
  /// `WrapAlignment.center`.
  /// {@endtemplate}
  final WrapAlignment? alignment;

  /// {@template ShadTimePicker.runAlignment}
  /// The alignment of the fields in the picker. Defaults to
  /// `WrapAlignment.center`.
  /// {@endtemplate}
  final WrapAlignment? runAlignment;

  /// {@template ShadTimePicker.crossAxisAlignment}
  /// The alignment of the fields in the picker. Defaults to
  /// `WrapCrossAlignment.center`.
  /// {@endtemplate}
  final WrapCrossAlignment? crossAxisAlignment;

  /// {@template ShadTimePicker.maxHour}
  /// The maximum hour value that can be selected. Defaults to 23 if [variant]
  /// is [ShadTimePickerVariant.primary] or 12 if [variant] is
  /// [ShadTimePickerVariant.period].
  /// {@endtemplate}
  final int maxHour;

  /// {@template ShadTimePicker.maxMinute}
  /// The maximum minute value that can be selected. Defaults to 59.
  /// {@endtemplate}
  final int maxMinute;

  /// {@template ShadTimePicker.maxSecond}
  /// The maximum second value that can be selected. Defaults to 59.
  /// {@endtemplate}
  final int maxSecond;

  /// {@template ShadTimePicker.minHour}
  /// The minimum hour value that can be selected. Defaults to 0.
  /// {@endtemplate}
  final int minHour;

  /// {@template ShadTimePicker.minMinute}
  /// The minimum minute value that can be selected. Defaults to 0.
  /// {@endtemplate}
  final int minMinute;

  /// {@template ShadTimePicker.minSecond}
  /// The minimum second value that can be selected. Defaults to 0.
  /// {@endtemplate}
  final int minSecond;

  /// {@template ShadTimePicker.variant}
  /// The variant of the time picker.
  /// {@endtemplate}
  final ShadTimePickerVariant variant;

  /// {@template ShadTimePicker.initialDayPeriod}
  /// The initial day period to show in the picker, defaults to
  /// `ShadDayPeriod.am`.
  /// {@endtemplate}
  final ShadDayPeriod? initialDayPeriod;

  /// {@template ShadTimePicker.periodLabel}
  /// The widget to display as the label for the period field.
  /// {@endtemplate}
  final Widget? periodLabel;

  /// {@template ShadTimePicker.periodPlaceholder}
  /// The widget to display as the placeholder for the period field, defaults
  /// to `null`.
  /// {@endtemplate}
  final Widget? periodPlaceholder;

  /// {@template ShadTimePicker.periodHeight}
  /// The height of the period field, defaults to `42`.
  /// {@endtemplate}
  final double? periodHeight;

  /// {@template ShadTimePicker.periodMinWidth}
  /// The min width of the period field, defaults to `65`.
  /// {@endtemplate}
  final double? periodMinWidth;

  /// {@template ShadTimePicker.gap}
  /// The gap between the label and the field in the picker. Defaults to `4`.
  /// {@endtemplate}
  final double? gap;

  /// {@template ShadTimePicker.style}
  /// The style of the label. Defaults to
  /// ```dart
  /// theme.textTheme.muted.copyWith(
  ///   color: theme.colorScheme.foreground,
  ///   fontSize: 16,
  ///   height: 24 / 16,
  /// ),
  /// ```
  /// {@endtemplate}
  final TextStyle? style;

  /// {@template ShadTimePicker.placeholderStyle}
  /// The style of the placeholder. Defaults to
  /// ```dart
  /// theme.textTheme.muted.copyWith(
  ///   fontSize: 16,
  ///   height: 24 / 16,
  /// ),
  /// ```
  /// {@endtemplate}
  final TextStyle? placeholderStyle;

  /// {@template ShadTimePicker.labelStyle}
  /// The style of the label. Defaults to
  /// `theme.textTheme.small.copyWith(fontSize: 12)`
  /// {@endtemplate}
  final TextStyle? labelStyle;

  /// {@template ShadTimePicker.fieldWidth}
  /// The width of the field, defaults to `48`.
  /// {@endtemplate}
  final double? fieldWidth;

  /// {@template ShadTimePicker.fieldPadding}
  /// The padding of the field, defaults to
  /// `const EdgeInsets.symmetric(horizontal: 12, vertical: 8)`.
  /// {@endtemplate}
  final EdgeInsetsGeometry? fieldPadding;

  /// {@template ShadTimePicker.fieldDecoration}
  /// The decoration of the field, defaults to
  /// ```dart
  /// ShadDecoration(border: ShadBorder.all(
  ///   color: colorScheme.border,
  ///   radius: radius,
  ///   ),
  /// ),
  /// ```
  /// {@endtemplate}
  final ShadDecoration? fieldDecoration;

  /// {@template ShadTimePicker.periodDecoration}
  /// The decoration of the field, defaults to `null`.
  /// {@endtemplate}
  final ShadDecoration? periodDecoration;

  /// {@template ShadTimePicker.controller}
  /// The controller of the time picker, defaults to `null`.
  /// {@endtemplate}
  final ShadTimePickerController? controller;

  /// {@template ShadTimePicker.enabled}
  /// Whether the time picker is enabled, defaults to `true`.
  /// {@endtemplate}
  final bool enabled;

  /// {@macro ShadKeyboardToolbar.toolbarBuilder}
  final WidgetBuilder? keyboardToolbarBuilder;

  /// {@template ShadTimePicker.showHours}
  /// Whether to show the hours field, defaults to `true`.
  /// {@endtemplate}
  final bool? showHours;

  /// {@template ShadTimePicker.showMinutes}
  /// Whether to show the minutes field, defaults to `true`.
  /// {@endtemplate}
  final bool? showMinutes;

  /// {@template ShadTimePicker.showSeconds}
  /// Whether to show the seconds field, defaults to `true`.
  /// {@endtemplate}
  final bool? showSeconds;

  @override
  State<ShadTimePicker> createState() => _ShadTimePickerState();
}
