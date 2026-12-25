part of '../calendar.dart';

/// A customizable calendar widget for selecting dates or date ranges.
///
/// The [ShadCalendar] widget supports single date selection, multiple date
/// selection, or date range selection through its variants. It offers extensive
/// customization for appearance, navigation, and behavior, integrating with
/// [ShadTheme] for styling. Use named constructors like [ShadCalendar.multiple]
/// or [ShadCalendar.range] for specific selection modes, or [ShadCalendar.raw]
/// for full control.
class ShadCalendar extends StatefulWidget {
  /// Creates a single-date selection calendar widget.
  const ShadCalendar({
    super.key,
    this.selected,
    this.onChanged,
    this.showOutsideDays,
    this.initialMonth,
    this.formatMonthYear,
    this.formatMonth,
    this.formatYear,
    this.formatWeekday,
    this.showWeekNumbers,
    this.weekStartsOn,
    this.fixedWeeks,
    this.hideWeekdayNames,
    this.numberOfMonths = 1,
    this.fromMonth,
    this.toMonth,
    this.onMonthChanged,
    this.reverseMonths = false,
    this.selectableDayPredicate,
    this.captionLayout,
    this.hideNavigation,
    this.yearSelectorMinWidth,
    this.monthSelectorMinWidth,
    this.yearSelectorPadding,
    this.monthSelectorPadding,
    this.navigationButtonSize,
    this.navigationButtonIconSize,
    this.backNavigationButtonIconData,
    this.forwardNavigationButtonIconData,
    this.navigationButtonPadding,
    this.navigationButtonDisabledOpacity,
    this.decoration,
    this.spacingBetweenMonths,
    this.runSpacingBetweenMonths,
    this.monthConstraints,
    this.headerHeight,
    this.headerPadding,
    this.captionLayoutGap,
    this.headerTextStyle,
    this.weekdaysPadding,
    this.weekdaysTextStyle,
    this.weekdaysTextAlign,
    this.weekNumbersHeaderText,
    this.weekNumbersHeaderTextStyle,
    this.weekNumbersTextStyle,
    this.weekNumbersTextAlign,
    this.dayButtonSize,
    this.dayButtonOutsideMonthOpacity,
    this.dayButtonPadding,
    this.dayButtonDecoration,
    this.selectedDayButtonTextStyle,
    this.insideRangeDayButtonTextStyle,
    this.dayButtonTextStyle,
    this.dayButtonVariant,
    this.selectedDayButtonVariant,
    this.insideRangeDayButtonVariant,
    this.todayButtonVariant,
    this.gridMainAxisSpacing,
    this.gridCrossAxisSpacing,
    this.dayButtonOutsideMonthTextStyle,
    this.dayButtonOutsideMonthVariant,
    this.selectedDayButtonOusideMonthVariant,
    this.allowDeselection,
    this.groupId,
    this.dropdownFormatMonth,
    this.dropdownFormatYear,
  }) : variant = ShadCalendarVariant.single,
       multipleSelected = null,
       onMultipleChanged = null,
       min = null,
       max = null,
       onRangeChanged = null,
       selectedRange = null;

  /// Creates a multiple-date selection calendar widget.
  const ShadCalendar.multiple({
    super.key,
    List<DateTime>? selected,
    ValueChanged<List<DateTime>>? onChanged,
    this.showOutsideDays,
    this.initialMonth,
    this.formatMonthYear,
    this.formatMonth,
    this.formatYear,
    this.formatWeekday,
    this.showWeekNumbers,
    this.weekStartsOn,
    this.fixedWeeks,
    this.hideWeekdayNames,
    this.numberOfMonths = 1,
    this.fromMonth,
    this.toMonth,
    this.onMonthChanged,
    this.reverseMonths = false,
    this.min,
    this.max,
    this.selectableDayPredicate,
    this.captionLayout,
    this.hideNavigation,
    this.yearSelectorMinWidth,
    this.monthSelectorMinWidth,
    this.yearSelectorPadding,
    this.monthSelectorPadding,
    this.navigationButtonSize,
    this.navigationButtonIconSize,
    this.backNavigationButtonIconData,
    this.forwardNavigationButtonIconData,
    this.navigationButtonPadding,
    this.navigationButtonDisabledOpacity,
    this.decoration,
    this.spacingBetweenMonths,
    this.runSpacingBetweenMonths,
    this.monthConstraints,
    this.headerHeight,
    this.headerPadding,
    this.captionLayoutGap,
    this.headerTextStyle,
    this.weekdaysPadding,
    this.weekdaysTextStyle,
    this.weekdaysTextAlign,
    this.weekNumbersHeaderText,
    this.weekNumbersHeaderTextStyle,
    this.weekNumbersTextStyle,
    this.weekNumbersTextAlign,
    this.dayButtonSize,
    this.dayButtonOutsideMonthOpacity,
    this.dayButtonPadding,
    this.dayButtonDecoration,
    this.selectedDayButtonTextStyle,
    this.insideRangeDayButtonTextStyle,
    this.dayButtonTextStyle,
    this.dayButtonVariant,
    this.selectedDayButtonVariant,
    this.insideRangeDayButtonVariant,
    this.todayButtonVariant,
    this.gridMainAxisSpacing,
    this.gridCrossAxisSpacing,
    this.dayButtonOutsideMonthTextStyle,
    this.dayButtonOutsideMonthVariant,
    this.selectedDayButtonOusideMonthVariant,
    this.groupId,
    this.dropdownFormatMonth,
    this.dropdownFormatYear,
  }) : variant = ShadCalendarVariant.multiple,
       multipleSelected = selected,
       selected = null,
       onMultipleChanged = onChanged,
       onChanged = null,
       onRangeChanged = null,
       selectedRange = null,
       allowDeselection = null;

  /// Creates a date range selection calendar widget.
  const ShadCalendar.range({
    super.key,
    ShadDateTimeRange? selected,
    ValueChanged<ShadDateTimeRange?>? onChanged,
    this.showOutsideDays,
    this.initialMonth,
    this.formatMonthYear,
    this.formatMonth,
    this.formatYear,
    this.formatWeekday,
    this.showWeekNumbers = false,
    this.weekStartsOn,
    this.fixedWeeks,
    this.hideWeekdayNames,
    this.numberOfMonths = 1,
    this.fromMonth,
    this.toMonth,
    this.onMonthChanged,
    this.reverseMonths = false,
    this.min,
    this.max,
    this.selectableDayPredicate,
    this.captionLayout,
    this.hideNavigation,
    this.yearSelectorMinWidth,
    this.monthSelectorMinWidth,
    this.yearSelectorPadding,
    this.monthSelectorPadding,
    this.navigationButtonSize,
    this.navigationButtonIconSize,
    this.backNavigationButtonIconData,
    this.forwardNavigationButtonIconData,
    this.navigationButtonPadding,
    this.navigationButtonDisabledOpacity,
    this.decoration,
    this.spacingBetweenMonths,
    this.runSpacingBetweenMonths,
    this.monthConstraints,
    this.headerHeight,
    this.headerPadding,
    this.captionLayoutGap,
    this.headerTextStyle,
    this.weekdaysPadding,
    this.weekdaysTextStyle,
    this.weekdaysTextAlign,
    this.weekNumbersHeaderText,
    this.weekNumbersHeaderTextStyle,
    this.weekNumbersTextStyle,
    this.weekNumbersTextAlign,
    this.dayButtonSize,
    this.dayButtonOutsideMonthOpacity,
    this.dayButtonPadding,
    this.dayButtonDecoration,
    this.selectedDayButtonTextStyle,
    this.insideRangeDayButtonTextStyle,
    this.dayButtonTextStyle,
    this.dayButtonVariant,
    this.selectedDayButtonVariant,
    this.insideRangeDayButtonVariant,
    this.todayButtonVariant,
    this.gridMainAxisSpacing,
    this.gridCrossAxisSpacing,
    this.dayButtonOutsideMonthTextStyle,
    this.dayButtonOutsideMonthVariant,
    this.selectedDayButtonOusideMonthVariant,
    this.allowDeselection,
    this.groupId,
    this.dropdownFormatMonth,
    this.dropdownFormatYear,
  }) : variant = ShadCalendarVariant.range,
       multipleSelected = null,
       selected = null,
       onMultipleChanged = null,
       onChanged = null,
       selectedRange = selected,
       onRangeChanged = onChanged;

  /// Creates a calendar widget with a specified [variant], allowing full
  /// customization.
  const ShadCalendar.raw({
    super.key,
    required this.variant,
    this.selected,
    this.multipleSelected,
    this.onChanged,
    this.onMultipleChanged,
    this.showOutsideDays,
    this.initialMonth,
    this.formatMonthYear,
    this.formatMonth,
    this.formatYear,
    this.formatWeekday,
    this.showWeekNumbers,
    this.weekStartsOn,
    this.fixedWeeks,
    this.hideWeekdayNames,
    this.numberOfMonths = 1,
    this.fromMonth,
    this.toMonth,
    this.onMonthChanged,
    this.reverseMonths = false,
    this.min,
    this.max,
    this.selectableDayPredicate,
    this.onRangeChanged,
    this.selectedRange,
    this.captionLayout,
    this.hideNavigation,
    this.yearSelectorMinWidth,
    this.monthSelectorMinWidth,
    this.yearSelectorPadding,
    this.monthSelectorPadding,
    this.navigationButtonSize,
    this.navigationButtonIconSize,
    this.backNavigationButtonIconData,
    this.forwardNavigationButtonIconData,
    this.navigationButtonPadding,
    this.navigationButtonDisabledOpacity,
    this.decoration,
    this.spacingBetweenMonths,
    this.runSpacingBetweenMonths,
    this.monthConstraints,
    this.headerHeight,
    this.headerPadding,
    this.captionLayoutGap,
    this.headerTextStyle,
    this.weekdaysPadding,
    this.weekdaysTextStyle,
    this.weekdaysTextAlign,
    this.weekNumbersHeaderText,
    this.weekNumbersHeaderTextStyle,
    this.weekNumbersTextStyle,
    this.weekNumbersTextAlign,
    this.dayButtonSize,
    this.dayButtonOutsideMonthOpacity,
    this.dayButtonPadding,
    this.dayButtonDecoration,
    this.selectedDayButtonTextStyle,
    this.insideRangeDayButtonTextStyle,
    this.dayButtonTextStyle,
    this.dayButtonVariant,
    this.selectedDayButtonVariant,
    this.insideRangeDayButtonVariant,
    this.todayButtonVariant,
    this.gridMainAxisSpacing,
    this.gridCrossAxisSpacing,
    this.dayButtonOutsideMonthTextStyle,
    this.dayButtonOutsideMonthVariant,
    this.selectedDayButtonOusideMonthVariant,
    this.allowDeselection,
    this.groupId,
    this.dropdownFormatMonth,
    this.dropdownFormatYear,
  });

  /// {@template ShadCalendar.variant}
  /// The variant of the calendar to use.
  /// {@endtemplate}
  final ShadCalendarVariant variant;

  /// {@template ShadCalendar.selected}
  /// The date that is currently selected, defaults to null.
  /// {@endtemplate}
  final DateTime? selected;

  /// {@template ShadCalendar.multipleSelected}
  /// The dates that are currently selected, defaults to null.
  /// {@endtemplate}
  final List<DateTime>? multipleSelected;

  /// {@template ShadCalendar.onChanged}
  /// Called when the user selects a date.
  /// {@endtemplate}
  final ValueChanged<DateTime?>? onChanged;

  /// {@template ShadCalendar.onMultipleChanged}
  /// Called when the user selects multiple dates.
  /// {@endtemplate}
  final ValueChanged<List<DateTime>>? onMultipleChanged;

  /// {@template ShadCalendar.showOutsideDays}
  /// Whether to show days outside the current month, defaults to true.
  /// {@endtemplate}
  final bool? showOutsideDays;

  /// {@template ShadCalendar.initialMonth}
  /// The month to show by default, defaults to the current month.
  /// {@endtemplate}
  final DateTime? initialMonth;

  /// {@template ShadCalendar.formatMonthYear}
  /// The format to use for the month, defaults to 'LLLL y'.
  /// {@endtemplate}
  final String Function(DateTime date)? formatMonthYear;

  /// {@template ShadCalendar.formatMonth}
  /// The format to use for the month, defaults to 'LLLL'.
  /// {@endtemplate}
  final String Function(DateTime date)? formatMonth;

  /// {@template ShadCalendar.dropdownFormatMonth}
  /// The format to use for the month in dropdowns, defaults to 'MMM'.
  /// {@endtemplate}
  final String Function(DateTime date)? dropdownFormatMonth;

  /// {@template ShadCalendar.dropdownFormatYear}
  /// The format to use for the year in dropdowns, defaults to 'y'.
  /// {@endtemplate}
  final String Function(DateTime date)? dropdownFormatYear;

  /// {@template ShadCalendar.formatYear}
  /// The format to use for the year, defaults to 'y'.
  /// {@endtemplate}
  final String Function(DateTime date)? formatYear;

  /// {@template ShadCalendar.formatWeekday}
  /// The format to use for the weekday, defaults to 'EE'.
  /// {@endtemplate}
  final String Function(DateTime date)? formatWeekday;

  /// {@template ShadCalendar.showWeekNumbers}
  /// Whether to show week numbers, defaults to false.
  /// {@endtemplate}
  final bool? showWeekNumbers;

  /// {@template ShadCalendar.weekStartsOn}
  /// Which day of the week is the first day of the week.
  ///
  /// In accordance with ISO 8601 a week starts with Monday, which
  /// has the value 1, while Sunday has the value 7. Defaults to 1 (Monday).
  /// {@endtemplate}
  final int? weekStartsOn;

  /// {@template ShadCalendar.fixedWeeks}
  /// Display six weeks per months, regardless the month’s number of weeks.
  ///
  /// To use this [showOutsideDays] must be set to true.
  /// Defaults to false.
  /// {@endtemplate}
  final bool? fixedWeeks;

  /// {@template ShadCalendar.hideWeekdayNames}
  /// Hide the month’s head displaying the weekday names, defaults to false.
  /// {@endtemplate}
  final bool? hideWeekdayNames;

  /// {@template ShadCalendar.numberOfMonths}
  /// The number of displayed months, defaults to 1.
  /// {@endtemplate}
  final int numberOfMonths;

  /// {@template ShadCalendar.fromMonth}
  /// The month to start the calendar from, defaults to null.
  /// {@endtemplate}
  final DateTime? fromMonth;

  /// {@template ShadCalendar.toMonth}
  /// The month to end the calendar with, defaults to null.
  /// {@endtemplate}
  final DateTime? toMonth;

  /// {@template ShadCalendar.onMonthChanged}
  /// A callback that is called when the month changes.
  ///
  /// If the `numberOfMonths` is greater than 1, this callback will be called
  /// with the most old month displayed.
  /// {@endtemplate}
  final ValueChanged<DateTime>? onMonthChanged;

  /// {@template ShadCalendar.reverseMonths}
  /// Whether to reverse the months, defaults to false.
  /// {@endtemplate}
  final bool reverseMonths;

  /// {@template ShadCalendar.min}
  /// The minimum amount of days that can be selected.
  /// {@endtemplate}
  final int? min;

  /// {@template ShadCalendar.max}
  /// The maximum amount of days that can be selected.
  /// {@endtemplate}
  final int? max;

  /// {@template ShadCalendar.selectableDayPredicate}
  /// A function that determines whether a day is selectable.
  /// {@endtemplate}
  final bool Function(DateTime day)? selectableDayPredicate;

  /// {@template ShadCalendar.selectedRange}
  /// The range of dates that are currently selected, defaults to null.
  /// {@endtemplate}
  final ShadDateTimeRange? selectedRange;

  /// {@template ShadCalendar.onRangeChanged}
  /// Called when the user selects a range of dates.
  /// {@endtemplate}
  final ValueChanged<ShadDateTimeRange?>? onRangeChanged;

  /// {@template ShadCalendar.captionLayout}
  /// The layout of the caption, defaults to [ShadCalendarCaptionLayout.label].
  /// {@endtemplate}
  final ShadCalendarCaptionLayout? captionLayout;

  /// {@template ShadCalendar.hideNavigation}
  /// Whether to hide the navigation buttons, defaults to false.
  /// {@endtemplate}
  final bool? hideNavigation;

  /// {@template ShadCalendar.yearSelectorMinWidth}
  /// The minimum width of the year selector, defaults to 64
  /// {@endtemplate}
  final double? yearSelectorMinWidth;

  /// {@template ShadCalendar.monthSelectorMinWidth}
  /// The minimum width of the month selector, defaults to 64
  /// {@endtemplate}
  final double? monthSelectorMinWidth;

  /// {@template ShadCalendar.yearSelectorPadding}
  /// The padding of the year selector, defaults to
  /// `EdgeInsets.symmetric(horizontal: 8, vertical: 4)`
  /// {@endtemplate}
  final EdgeInsetsGeometry? yearSelectorPadding;

  /// {@template ShadCalendar.monthSelectorPadding}
  /// The padding of the month selector, defaults to
  /// `EdgeInsets.symmetric(horizontal: 8, vertical: 4)`
  /// {@endtemplate}
  final EdgeInsetsGeometry? monthSelectorPadding;

  /// {@template ShadCalendar.navigationButtonSize}
  /// The navigation button size, defaults to 28
  /// {@endtemplate}
  final double? navigationButtonSize;

  /// {@template ShadCalendar.navigationButtonIconSize}
  /// The navigation button icon size, defaults to 16
  /// {@endtemplate}
  final double? navigationButtonIconSize;

  /// {@template ShadCalendar.backNavigationButtonIconData}
  /// The back navigation button src, defaults to [LucideIcons.chevronLeft]
  /// {@endtemplate}
  final IconData? backNavigationButtonIconData;

  /// {@template ShadCalendar.forwardNavigationButtonIconData}
  /// The forward navigation button src, defaults to [LucideIcons.chevronRight]
  /// {@endtemplate}
  final IconData? forwardNavigationButtonIconData;

  /// {@template ShadCalendar.navigationButtonPadding}
  /// The padding of the navigation button, defaults to [EdgeInsets.zero]
  /// {@endtemplate}
  final EdgeInsetsGeometry? navigationButtonPadding;

  /// {@template ShadCalendar.navigationButtonDisabledOpacity}
  /// The opacity of the navigation button when disabled, defaults to .5
  /// {@endtemplate}
  final double? navigationButtonDisabledOpacity;

  /// {@template ShadCalendar.decoration}
  /// The decoration of the calendar, defaults to
  /// ```dart
  /// ShadDecoration(
  ///   border: ShadBorder.all(
  ///     radius: radius,
  ///     padding: const EdgeInsets.all(12),
  ///     color: colorScheme.border
  ///   ),
  /// )
  /// ```
  /// {@endtemplate}
  final ShadDecoration? decoration;

  /// {@template ShadCalendar.spacingBetweenMonths}
  /// The spacing between months, defaults to 16
  /// {@endtemplate}
  final double? spacingBetweenMonths;

  /// {@template ShadCalendar.runSpacingBetweenMonths}
  /// The run spacing between months, defaults to 16
  /// {@endtemplate}
  final double? runSpacingBetweenMonths;

  /// {@template ShadCalendar.monthConstraints}
  /// The month constraints, defaults to `BoxConstraints(maxWidth: 252)`
  /// or `BoxConstraints(maxWidth: 310)` depending on the [hideNavigation] and
  /// [captionLayout] values.
  /// {@endtemplate}
  final BoxConstraints? monthConstraints;

  /// {@template ShadCalendar.headerHeight}
  /// The height of the header, defaults to 38
  /// {@endtemplate}
  final double? headerHeight;

  /// {@template ShadCalendar.headerPadding}
  /// The padding of the header, defaults to `EdgeInsets.only(bottom: 16)`
  /// {@endtemplate}
  final EdgeInsetsGeometry? headerPadding;

  /// {@template ShadCalendar.captionLayoutGap}
  /// The gap between the caption layout elements, defaults to 8
  /// {@endtemplate}
  final double? captionLayoutGap;

  /// {@template ShadCalendar.headerTextStyle}
  /// The text style of the header, defaults to `effectiveTextTheme.small`
  /// {@endtemplate}
  final TextStyle? headerTextStyle;

  /// {@template ShadCalendar.weekdaysPadding}
  /// The padding of the weekdays, defaults to `EdgeInsets.only(bottom: 8)`
  /// {@endtemplate}
  final EdgeInsetsGeometry? weekdaysPadding;

  /// {@template ShadCalendar.weekdaysTextStyle}
  /// The text style of the weekdays, defaults to
  /// `textTheme.muted.copyWith(fontSize: 12.8)`
  /// {@endtemplate}
  final TextStyle? weekdaysTextStyle;

  /// {@template ShadCalendar.weekdaysTextAlign}
  /// The text align of the weekdays, defaults to [TextAlign.center]
  /// {@endtemplate}
  final TextAlign? weekdaysTextAlign;

  /// {@template ShadCalendar.weekNumbersHeaderText}
  /// The header text of the week numbers, defaults to `#`
  /// {@endtemplate}
  final String? weekNumbersHeaderText;

  /// {@template ShadCalendar.weekNumbersHeaderTextStyle}
  /// The header text style of the week numbers, defaults to
  /// `textTheme.muted.copyWith(fontSize: 12.8)`
  /// {@endtemplate}
  final TextStyle? weekNumbersHeaderTextStyle;

  /// {@template ShadCalendar.weekNumbersTextStyle}
  /// The text style of the week numbers, defaults to
  /// `textTheme.muted.copyWith(fontSize: 12.8)`
  /// {@endtemplate}
  final TextStyle? weekNumbersTextStyle;

  /// {@template ShadCalendar.weekNumbersTextAlign}
  /// The text align of the week numbers, defaults to [TextAlign.center]
  /// {@endtemplate}
  final TextAlign? weekNumbersTextAlign;

  /// {@template ShadCalendar.dayButtonSize}
  /// The size of the day buttons, defaults to 36
  /// {@endtemplate}
  final double? dayButtonSize;

  /// {@template ShadCalendar.dayButtonOutsideMonthOpacity}
  /// The opacity of the day buttons outside the month, defaults to .5
  /// {@endtemplate}
  final double? dayButtonOutsideMonthOpacity;

  /// {@template ShadCalendar.dayButtonPadding}
  /// The padding of the day buttons, defaults to [EdgeInsets.zero]
  /// {@endtemplate}
  final EdgeInsetsGeometry? dayButtonPadding;

  /// {@template ShadCalendar.dayButtonDecoration}
  /// The decoration of the day buttons, defaults to
  /// ```dart
  /// ShadDecoration(
  ///   secondaryBorder:
  ///       const ShadBorder(padding: EdgeInsets.zero),
  ///   border: isInRange &&
  ///           !isFirstDateInRange &&
  ///           !isLastDateInRange
  ///       ? isFirstOfRow
  ///           ? ShadBorder(
  ///               radius: BorderRadius.only(
  ///                 topLeft: theme.radius.topLeft,
  ///                 bottomLeft: theme.radius.bottomLeft,
  ///               ),
  ///             )
  ///           : isLastOfRow
  ///               ? ShadBorder(
  ///                   radius: BorderRadius.only(
  ///                     topRight: theme.radius.topRight,
  ///                     bottomRight:
  ///                         theme.radius.bottomRight,
  ///                   ),
  ///                 )
  ///               : const ShadBorder(
  ///                   radius: BorderRadius.zero,
  ///                 )
  ///       : null,
  ///    secondaryFocusedBorder: ShadBorder.all(
  ///       offset: 2,
  ///       color: theme.colorScheme.ring.withValues(alpha: .5),
  ///     ),
  ///   ),
  /// ```
  /// {@endtemplate}
  final ShadDecoration? dayButtonDecoration;

  /// {@template ShadCalendar.selectedDayButtonTextStyle}
  /// The text style of the selected day button, defaults to
  /// ```dart
  /// textTheme.small.copyWith(
  ///   fontWeight: FontWeight.normal,
  ///   color: colorScheme.primaryForeground,
  /// )
  /// ```
  /// {@endtemplate}
  final TextStyle? selectedDayButtonTextStyle;

  /// {@template ShadCalendar.insideRangeDayButtonTextStyle}
  /// The text style of the inside range day button, defaults to
  /// ```dart
  /// textTheme.small.copyWith(
  ///   color: colorScheme.foreground,
  /// )
  /// ```
  /// {@endtemplate}
  final TextStyle? insideRangeDayButtonTextStyle;

  /// {@template ShadCalendar.dayButtonTextStyle}
  /// The text style of the day button, defaults to
  /// ```dart
  /// textTheme.small.copyWith(
  ///   fontWeight: FontWeight.normal,
  ///   color: colorScheme.foreground,
  /// )
  /// ```
  /// {@endtemplate}
  final TextStyle? dayButtonTextStyle;

  /// {@template ShadCalendar.dayButtonVariant}
  /// The variant of the day button, defaults to [ShadButtonVariant.ghost]
  /// {@endtemplate}
  final ShadButtonVariant? dayButtonVariant;

  /// {@template ShadCalendar.selectedDayButtonVariant}
  /// The variant of the selected day button, defaults to
  /// [ShadButtonVariant.primary]
  /// {@endtemplate}
  final ShadButtonVariant? selectedDayButtonVariant;

  /// {@template ShadCalendar.insideRangeDayButtonVariant}
  /// The variant of the inside range day button, defaults to
  /// [ShadButtonVariant.secondary]
  /// {@endtemplate}
  final ShadButtonVariant? insideRangeDayButtonVariant;

  /// {@template ShadCalendar.todayButtonVariant}
  /// The variant of the today button, defaults to [ShadButtonVariant.secondary]
  /// {@endtemplate}
  final ShadButtonVariant? todayButtonVariant;

  /// {@template ShadCalendar.gridMainAxisSpacing}
  /// The main axis spacing of the grid, defaults to 8
  /// {@endtemplate}
  final double? gridMainAxisSpacing;

  /// {@template ShadCalendar.gridCrossAxisSpacing}
  /// The cross axis spacing of the grid, defaults to 0
  /// {@endtemplate}
  final double? gridCrossAxisSpacing;

  /// {@template ShadCalendar.dayButtonOutsideMonthTextStyle}
  /// The text style of the day buttons outside the month, defaults to
  /// `textTheme.muted`
  /// {@endtemplate}
  final TextStyle? dayButtonOutsideMonthTextStyle;

  /// {@template ShadCalendar.dayButtonOutsideMonthVariant}
  /// The variant of the day buttons outside the month, defaults to
  /// [ShadButtonVariant.ghost]
  /// {@endtemplate}
  final ShadButtonVariant? dayButtonOutsideMonthVariant;

  /// {@template ShadCalendar.selectedDayButtonOusideMonthVariant}
  /// The variant of the selected day buttons outside the month, defaults to
  /// [ShadButtonVariant.secondary]
  /// {@endtemplate}
  final ShadButtonVariant? selectedDayButtonOusideMonthVariant;

  /// {@template ShadCalendar.allowDeselection}
  /// Whether to allow deselection of the selected date, defaults to false.
  /// {@endtemplate}
  final bool? allowDeselection;

  /// {@macro ShadPopover.groupId}
  final Object? groupId;

  @override
  State<ShadCalendar> createState() => _ShadCalendarState();
}
