part of '../calendar.dart';

class ShadCalendar extends _ShadCalendarBase {
  /// Creates a single-date selection calendar widget.
  const ShadCalendar({
    super.key,
    this.selected,
    this.onChanged,
    super.showOutsideDays,
    super.initialMonth,
    super.formatMonthYear,
    super.formatMonth,
    super.formatYear,
    super.formatWeekday,
    this.showWeekNumbers,
    super.weekStartsOn,
    super.fixedWeeks,
    super.hideWeekdayNames,
    this.numberOfMonths = 1,
    super.fromMonth,
    super.toMonth,
    super.onMonthChanged,
    this.reverseMonths = false,
    super.selectableDayPredicate,
    super.captionLayout,
    super.hideNavigation,
    super.yearSelectorMinWidth,
    super.monthSelectorMinWidth,
    super.yearSelectorPadding,
    super.monthSelectorPadding,
    super.navigationButtonSize,
    super.navigationButtonIconSize,
    super.backNavigationButtonIconData,
    super.forwardNavigationButtonIconData,
    super.navigationButtonPadding,
    super.navigationButtonDisabledOpacity,
    super.decoration,
    super.spacingBetweenMonths,
    super.runSpacingBetweenMonths,
    super.monthConstraints,
    super.headerHeight,
    super.headerPadding,
    super.captionLayoutGap,
    super.headerTextStyle,
    super.weekdaysPadding,
    super.weekdaysTextStyle,
    super.weekdaysTextAlign,
    super.weekNumbersHeaderText,
    super.weekNumbersHeaderTextStyle,
    super.weekNumbersTextStyle,
    super.weekNumbersTextAlign,
    super.dayButtonSize,
    super.dayButtonOutsideMonthOpacity,
    super.dayButtonPadding,
    super.dayButtonDecoration,
    super.selectedDayButtonTextStyle,
    super.insideRangeDayButtonTextStyle,
    super.dayButtonTextStyle,
    super.dayButtonVariant,
    super.selectedDayButtonVariant,
    super.insideRangeDayButtonVariant,
    super.todayButtonVariant,
    super.gridMainAxisSpacing,
    super.gridCrossAxisSpacing,
    super.dayButtonOutsideMonthTextStyle,
    super.dayButtonOutsideMonthVariant,
    super.selectedDayButtonOusideMonthVariant,
    this.allowDeselection,
    super.groupId,
    super.dropdownFormatMonth,
    super.dropdownFormatYear,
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
    super.showOutsideDays,
    super.initialMonth,
    super.formatMonthYear,
    super.formatMonth,
    super.formatYear,
    super.formatWeekday,
    this.showWeekNumbers,
    super.weekStartsOn,
    super.fixedWeeks,
    super.hideWeekdayNames,
    this.numberOfMonths = 1,
    super.fromMonth,
    super.toMonth,
    super.onMonthChanged,
    this.reverseMonths = false,
    this.min,
    this.max,
    super.selectableDayPredicate,
    super.captionLayout,
    super.hideNavigation,
    super.yearSelectorMinWidth,
    super.monthSelectorMinWidth,
    super.yearSelectorPadding,
    super.monthSelectorPadding,
    super.navigationButtonSize,
    super.navigationButtonIconSize,
    super.backNavigationButtonIconData,
    super.forwardNavigationButtonIconData,
    super.navigationButtonPadding,
    super.navigationButtonDisabledOpacity,
    super.decoration,
    super.spacingBetweenMonths,
    super.runSpacingBetweenMonths,
    super.monthConstraints,
    super.headerHeight,
    super.headerPadding,
    super.captionLayoutGap,
    super.headerTextStyle,
    super.weekdaysPadding,
    super.weekdaysTextStyle,
    super.weekdaysTextAlign,
    super.weekNumbersHeaderText,
    super.weekNumbersHeaderTextStyle,
    super.weekNumbersTextStyle,
    super.weekNumbersTextAlign,
    super.dayButtonSize,
    super.dayButtonOutsideMonthOpacity,
    super.dayButtonPadding,
    super.dayButtonDecoration,
    super.selectedDayButtonTextStyle,
    super.insideRangeDayButtonTextStyle,
    super.dayButtonTextStyle,
    super.dayButtonVariant,
    super.selectedDayButtonVariant,
    super.insideRangeDayButtonVariant,
    super.todayButtonVariant,
    super.gridMainAxisSpacing,
    super.gridCrossAxisSpacing,
    super.dayButtonOutsideMonthTextStyle,
    super.dayButtonOutsideMonthVariant,
    super.selectedDayButtonOusideMonthVariant,
    super.groupId,
    super.dropdownFormatMonth,
    super.dropdownFormatYear,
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
    super.showOutsideDays,
    super.initialMonth,
    super.formatMonthYear,
    super.formatMonth,
    super.formatYear,
    super.formatWeekday,
    this.showWeekNumbers = false,
    super.weekStartsOn,
    super.fixedWeeks,
    super.hideWeekdayNames,
    this.numberOfMonths = 1,
    super.fromMonth,
    super.toMonth,
    super.onMonthChanged,
    this.reverseMonths = false,
    this.min,
    this.max,
    super.selectableDayPredicate,
    super.captionLayout,
    super.hideNavigation,
    super.yearSelectorMinWidth,
    super.monthSelectorMinWidth,
    super.yearSelectorPadding,
    super.monthSelectorPadding,
    super.navigationButtonSize,
    super.navigationButtonIconSize,
    super.backNavigationButtonIconData,
    super.forwardNavigationButtonIconData,
    super.navigationButtonPadding,
    super.navigationButtonDisabledOpacity,
    super.decoration,
    super.spacingBetweenMonths,
    super.runSpacingBetweenMonths,
    super.monthConstraints,
    super.headerHeight,
    super.headerPadding,
    super.captionLayoutGap,
    super.headerTextStyle,
    super.weekdaysPadding,
    super.weekdaysTextStyle,
    super.weekdaysTextAlign,
    super.weekNumbersHeaderText,
    super.weekNumbersHeaderTextStyle,
    super.weekNumbersTextStyle,
    super.weekNumbersTextAlign,
    super.dayButtonSize,
    super.dayButtonOutsideMonthOpacity,
    super.dayButtonPadding,
    super.dayButtonDecoration,
    super.selectedDayButtonTextStyle,
    super.insideRangeDayButtonTextStyle,
    super.dayButtonTextStyle,
    super.dayButtonVariant,
    super.selectedDayButtonVariant,
    super.insideRangeDayButtonVariant,
    super.todayButtonVariant,
    super.gridMainAxisSpacing,
    super.gridCrossAxisSpacing,
    super.dayButtonOutsideMonthTextStyle,
    super.dayButtonOutsideMonthVariant,
    super.selectedDayButtonOusideMonthVariant,
    this.allowDeselection,
    super.groupId,
    super.dropdownFormatMonth,
    super.dropdownFormatYear,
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
    super.showOutsideDays,
    super.initialMonth,
    super.formatMonthYear,
    super.formatMonth,
    super.formatYear,
    super.formatWeekday,
    this.showWeekNumbers,
    super.weekStartsOn,
    super.fixedWeeks,
    super.hideWeekdayNames,
    this.numberOfMonths = 1,
    super.fromMonth,
    super.toMonth,
    super.onMonthChanged,
    this.reverseMonths = false,
    this.min,
    this.max,
    super.selectableDayPredicate,
    this.onRangeChanged,
    this.selectedRange,
    super.captionLayout,
    super.hideNavigation,
    super.yearSelectorMinWidth,
    super.monthSelectorMinWidth,
    super.yearSelectorPadding,
    super.monthSelectorPadding,
    super.navigationButtonSize,
    super.navigationButtonIconSize,
    super.backNavigationButtonIconData,
    super.forwardNavigationButtonIconData,
    super.navigationButtonPadding,
    super.navigationButtonDisabledOpacity,
    super.decoration,
    super.spacingBetweenMonths,
    super.runSpacingBetweenMonths,
    super.monthConstraints,
    super.headerHeight,
    super.headerPadding,
    super.captionLayoutGap,
    super.headerTextStyle,
    super.weekdaysPadding,
    super.weekdaysTextStyle,
    super.weekdaysTextAlign,
    super.weekNumbersHeaderText,
    super.weekNumbersHeaderTextStyle,
    super.weekNumbersTextStyle,
    super.weekNumbersTextAlign,
    super.dayButtonSize,
    super.dayButtonOutsideMonthOpacity,
    super.dayButtonPadding,
    super.dayButtonDecoration,
    super.selectedDayButtonTextStyle,
    super.insideRangeDayButtonTextStyle,
    super.dayButtonTextStyle,
    super.dayButtonVariant,
    super.selectedDayButtonVariant,
    super.insideRangeDayButtonVariant,
    super.todayButtonVariant,
    super.gridMainAxisSpacing,
    super.gridCrossAxisSpacing,
    super.dayButtonOutsideMonthTextStyle,
    super.dayButtonOutsideMonthVariant,
    super.selectedDayButtonOusideMonthVariant,
    this.allowDeselection,
    super.groupId,
    super.dropdownFormatMonth,
    super.dropdownFormatYear,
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

  /// {@template ShadCalendar.showWeekNumbers}
  /// Whether to show week numbers, defaults to false.
  /// {@endtemplate}
  final bool? showWeekNumbers;

  /// {@template ShadCalendar.numberOfMonths}
  /// The number of displayed months, defaults to 1.
  /// {@endtemplate}
  final int numberOfMonths;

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


  /// {@template ShadCalendar.selectedRange}
  /// The range of dates that are currently selected, defaults to null.
  /// {@endtemplate}
  final ShadDateTimeRange? selectedRange;

  /// {@template ShadCalendar.onRangeChanged}
  /// Called when the user selects a range of dates.
  /// {@endtemplate}
  final ValueChanged<ShadDateTimeRange?>? onRangeChanged;

  /// {@template ShadCalendar.allowDeselection}
  /// Whether to allow deselection of the selected date, defaults to false.
  /// {@endtemplate}
  final bool? allowDeselection;


  @override
  State<ShadCalendar> createState() => _ShadCalendarState();
}
