part of '../calendar.dart';

class _ShadCalendarState extends State<ShadCalendar>
    with _ShadCalendarBuildSetupMixin, _ShadCalendarBuildTreeMixin {
  final today = DateTime.now().startOfDay;
  late DateTime currentMonth = widget.initialMonth ?? today.startOfMonth;
  List<ShadCalendarModel> datesModels = [];
  // The first date shown in the calendar, used to render the week days
  late DateTime firstDateShown;
  bool isPreviousMonthButtonDisabled = false;
  bool isNextMonthButtonDisabled = false;
  late final selectedDays = <DateTime>{
    if (widget.selected != null) widget.selected!.startOfDay,
    if (widget.multipleSelected != null)
      for (final date in widget.multipleSelected!) date.startOfDay,
  };
  late DateTime? startRange = widget.selectedRange?.start;
  late DateTime? endRange = widget.selectedRange?.end;

  final backMonthButtonHovered = ValueNotifier<bool>(false);
  final forwardMonthButtonHovered = ValueNotifier<bool>(false);

  // The list of available years in the selector
  final availableYears = <int>[];

  bool get effectiveShowOutsideDays =>
      widget.showOutsideDays ??
      ShadTheme.of(context, listen: false).calendarTheme.showOutsideDays ??
      true;

  bool get effectiveHideWeekdayNames =>
      widget.hideWeekdayNames ??
      ShadTheme.of(context, listen: false).calendarTheme.hideWeekdayNames ??
      false;

  bool get effectiveShowWeekNumbers =>
      widget.showWeekNumbers ??
      ShadTheme.of(context, listen: false).calendarTheme.showWeekNumbers ??
      false;

  int get effectiveWeekStartsOn =>
      widget.weekStartsOn ??
      ShadTheme.of(context, listen: false).calendarTheme.weekStartsOn ??
      1;

  bool get effectiveFixedWeeks =>
      widget.fixedWeeks ??
      ShadTheme.of(context, listen: false).calendarTheme.fixedWeeks ??
      false;

  bool enabled(DateTime date) {
    // disable if the predicate returns false for the date
    if (widget.selectableDayPredicate != null &&
        !widget.selectableDayPredicate!(date)) {
      return false;
    }

    // disable other days when max is reached
    if (widget.max != null && selectedDays.length >= widget.max!) {
      // only selected days are enabled
      return selectedDays.any((selectedDay) => selectedDay.isSameDay(date));
    }

    if (widget.variant == ShadCalendarVariant.range) {
      bool satifiesMin() {
        if (widget.min != null && startRange != null) {
          // only the dates after min are enabled
          final minDate = startRange!.addDays(widget.min!);
          return date.isSameDayOrGreatier(minDate) ||
              date.isSameDay(startRange!);
        }
        return true;
      }

      bool satifiesMax() {
        if (widget.max != null && startRange != null) {
          // only the dates before max are enabled
          final maxDate = startRange!.addDays(widget.max!);
          return date.isSameDayOrLower(maxDate) || date.isSameDay(startRange!);
        }
        return true;
      }

      bool isInRange() {
        return (startRange != null && date.isSameDayOrGreatier(startRange!)) &&
            (endRange != null && date.isSameDayOrLower(endRange!));
      }

      return (satifiesMin() && satifiesMax()) || isInRange();
    }

    return true;
  }

  @override
  void initState() {
    super.initState();
    generateDates();
    generateAvailableYears();
  }

  @override
  void didUpdateWidget(covariant ShadCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final bool initialMonthChanged;
    if ((oldWidget.initialMonth == currentMonth ||
            (currentMonth == today.startOfMonth)) &&
        widget.initialMonth != null) {
      currentMonth = widget.initialMonth!;
      initialMonthChanged = true;
    } else {
      initialMonthChanged = false;
    }

    if (widget.showOutsideDays != oldWidget.showOutsideDays ||
        widget.fixedWeeks != oldWidget.fixedWeeks ||
        widget.weekStartsOn != oldWidget.weekStartsOn ||
        widget.numberOfMonths != oldWidget.numberOfMonths ||
        widget.fromMonth != oldWidget.fromMonth ||
        widget.toMonth != oldWidget.toMonth ||
        widget.reverseMonths != oldWidget.reverseMonths ||
        widget.min != oldWidget.min ||
        widget.max != oldWidget.max ||
        widget.showWeekNumbers != oldWidget.showWeekNumbers ||
        initialMonthChanged) {
      generateDates();
    }
    if (widget.fromMonth != oldWidget.fromMonth ||
        widget.toMonth != oldWidget.toMonth) {
      generateAvailableYears();
    }

    if (widget.selected != null) {
      selectedDays
        ..clear()
        ..add(widget.selected!);
    }

    if (widget.multipleSelected != null &&
        !listEquals([...widget.multipleSelected!], selectedDays.toList())) {
      selectedDays
        ..clear()
        ..addAll(widget.multipleSelected!);
    }

    if (widget.selectedRange != null) {
      startRange = widget.selectedRange!.start;
      endRange = widget.selectedRange!.end;
    }
  }

  @override
  void dispose() {
    backMonthButtonHovered.dispose();
    forwardMonthButtonHovered.dispose();
    super.dispose();
  }

  void generateDates() {
    datesModels = [];
    var month = currentMonth.previousMonth;
    for (var i = 0; i < widget.numberOfMonths; i++) {
      final effectiveMonth = month.nextMonth;
      generateDatesForMonth(effectiveMonth);
      month = effectiveMonth;
    }

    isPreviousMonthButtonDisabled =
        widget.fromMonth != null &&
        datesModels.first.month.startOfMonth.millisecondsSinceEpoch <=
            widget.fromMonth!.startOfMonth.millisecondsSinceEpoch;
    isNextMonthButtonDisabled =
        widget.toMonth != null &&
        datesModels.last.month.startOfMonth.millisecondsSinceEpoch >=
            widget.toMonth!.startOfMonth.millisecondsSinceEpoch;
  }

  void generateDatesForMonth(DateTime month) {
    var firstDate = month.startOfMonth;

    final lastDate = month.endOfMonth;
    // find the first day of the week, going back if necessary
    while (firstDate.weekday != effectiveWeekStartsOn) {
      firstDate = firstDate.previousDay;
    }
    firstDateShown = firstDate;

    final dates = <DateTime?>[];
    var coveredWholeMonth = false;
    while (!coveredWholeMonth ||
        (!effectiveFixedWeeks && dates.length % 7 != 0) ||
        (effectiveFixedWeeks && dates.length != 42)) {
      final isDayOutsideMonth = firstDate.month != month.month;
      if (isDayOutsideMonth && !effectiveShowOutsideDays) {
        dates.add(null);
      } else {
        dates.add(firstDate);
      }

      // Check if we've covered the whole month
      if (firstDate.isSameDay(lastDate) && !coveredWholeMonth) {
        coveredWholeMonth = true;
      }

      firstDate = firstDate.nextDay;
    }

    // If showWeekNumbers is enabled, duplicate the first available dates of
    // each week
    if (effectiveShowWeekNumbers) {
      for (var i = 0; i < dates.length; i += 8) {
        final sublist = dates.sublist(i);
        final firstDateOfWeek = sublist.firstWhere((d) => d != null);
        dates.insert(i, firstDateOfWeek);
      }
    }

    datesModels.add(
      ShadCalendarModel(
        month: month,
        dates: dates,
        firstDateShown: firstDateShown,
      ),
    );
  }

  void generateAvailableYears() {
    availableYears.clear();
    final minYear = widget.fromMonth?.year ?? currentMonth.year - 100;
    final maxYear = widget.toMonth?.year ?? currentMonth.year + 100;

    for (var i = minYear; i <= maxYear; i++) {
      availableYears.add(i);
    }
  }

  String defaultFormatMonthYear(DateTime date, Locale locale) {
    return DateFormat('LLLL y', locale.toLanguageTag()).format(date);
  }

  String defaultFormatYear(DateTime date, Locale locale) {
    return DateFormat('y', locale.toLanguageTag()).format(date);
  }

  String defaultFormatMonth(DateTime date, Locale locale) {
    return DateFormat('LLLL', locale.toLanguageTag()).format(date);
  }

  String defaultDropdownFormatMonth(DateTime date, Locale locale) {
    return DateFormat('MMM', locale.toLanguageTag()).format(date);
  }

  String defaultDropdownFormatYear(DateTime date, Locale locale) {
    return DateFormat('y', locale.toLanguageTag()).format(date);
  }

  String defaultFormatWeekday(DateTime date, Locale locale) {
    final s = DateFormat('EE', locale.toLanguageTag()).format(date);
    if (s.length < 2) return s;
    return s.substring(0, 2);
  }

  void goToMonth(DateTime date) {
    setState(() {
      currentMonth = date;
      generateDates();
    });
    widget.onMonthChanged?.call(currentMonth);
  }

  @override
  Widget build(BuildContext context) {
    assert(
      !effectiveFixedWeeks || effectiveShowOutsideDays,
      'When fixedWeeks is true, showOutsideDays must be true',
    );
    final data = _buildSetupData(this, context);
    return _buildTree(this, data, context);
  }
}
