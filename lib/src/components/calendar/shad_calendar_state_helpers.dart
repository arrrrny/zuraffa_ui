part of '../calendar.dart';

// State helpers for _ShadCalendarState: configuration, date generation,
// formatting, and the day-cell builder, kept out of the build method so
// both stay under the 600-LOC ceiling.

mixin _ShadCalendarStateHelpers on State<ShadCalendar> {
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

  Widget _buildDayCell(
    BuildContext context,
    int index,
    DateTime? date,
    int columnsCount,
    ShadThemeData theme,
    ShadCalendarModel dateModel,
    bool effectiveAllowDeselection,
    double effectiveDayButtonOutsideMonthOpacity,
    TextStyle effectiveDayButtonOutsideMonthTextStyle,
    ShadButtonVariant effectiveDayButtonOutsideMonthVariant,
    EdgeInsetsGeometry effectiveDayButtonPadding,
    double effectiveDayButtonSize,
    TextStyle effectiveDayButtonTextStyle,
    ShadButtonVariant effectiveDayButtonVariant,
    TextStyle effectiveInsideRangeDayButtonTextStyle,
    ShadButtonVariant effectiveInsideRangeDayButtonVariant,
    TextStyle effectiveSelectedDayButtonTextStyle,
    ShadButtonVariant effectiveSelectedDayButtonOusideMonthVariant,
    ShadButtonVariant effectiveSelectedDayButtonVariant,
    ShadButtonVariant effectiveTodayButtonVariant,
    TextStyle effectiveWeekNumbersTextStyle,
  ) {
    if (date == null) return const SizedBox.shrink();
    final selected = switch (widget.variant) {
      ShadCalendarVariant.range => false,
      ShadCalendarVariant.single ||
      ShadCalendarVariant.multiple => selectedDays.any(
        (selectedDate) => selectedDate.isSameDay(date),
      ),
    };

    final isInRange = switch (widget.variant) {
      ShadCalendarVariant.range =>
        (startRange != null && date.isSameDayOrGreatier(startRange!)) &&
            (endRange != null && date.isSameDayOrLower(endRange!)),
      ShadCalendarVariant.single || ShadCalendarVariant.multiple => false,
    };

    final isFirstDateInRange =
        startRange != null && date.isSameDay(startRange!);
    final isLastDateInRange = endRange != null && date.isSameDay(endRange!);

    final isToday = date.isSameDay(today);
    final isInMonth = date.month == dateModel.month.month;
    final textStyle = switch (widget.variant) {
      ShadCalendarVariant.range => () {
        if (isFirstDateInRange || isLastDateInRange) {
          return effectiveSelectedDayButtonTextStyle;
        }

        if (isInRange) {
          return effectiveInsideRangeDayButtonTextStyle;
        }

        return effectiveDayButtonTextStyle;
      }(),
      ShadCalendarVariant.single || ShadCalendarVariant.multiple =>
        isInMonth
            ? selected
                  ? effectiveSelectedDayButtonTextStyle
                  : effectiveDayButtonTextStyle
            : effectiveDayButtonOutsideMonthTextStyle,
    };

    final variant = switch (widget.variant) {
      ShadCalendarVariant.range => () {
        if (isFirstDateInRange || isLastDateInRange) {
          return effectiveSelectedDayButtonVariant;
        }
        if (isInRange) {
          return effectiveInsideRangeDayButtonVariant;
        }
        if (isToday) return effectiveTodayButtonVariant;
        return effectiveDayButtonVariant;
      }(),
      ShadCalendarVariant.single ||
      ShadCalendarVariant.multiple => switch (isInMonth) {
        true =>
          selected
              ? effectiveSelectedDayButtonVariant
              : isToday
              ? effectiveTodayButtonVariant
              : effectiveDayButtonVariant,
        false =>
          selected
              ? effectiveSelectedDayButtonOusideMonthVariant
              : effectiveDayButtonOutsideMonthVariant,
      },
    };

    if (effectiveShowWeekNumbers && index % 8 == 0) {
      return Center(
        child: Text(
          date.weekNumber.toString(),
          style: effectiveWeekNumbersTextStyle,
        ),
      );
    }

    final isFirstOfRow = (index - (effectiveShowWeekNumbers ? 1 : 0)) % 7 == 0;
    final isLastOfRow = (index - (effectiveShowWeekNumbers ? 1 : 0)) % 7 == 6;

    final effectiveDayButtonDecoration =
        ShadDecoration(
              secondaryBorder: const ShadBorder(
                padding: EdgeInsets.zero,
              ),
              border: isInRange && !isFirstDateInRange && !isLastDateInRange
                  ? isFirstOfRow
                        ? ShadBorder(
                            radius: BorderRadius.only(
                              topLeft: theme.radius.topLeft,
                              bottomLeft: theme.radius.bottomLeft,
                            ),
                          )
                        : isLastOfRow
                        ? ShadBorder(
                            radius: BorderRadius.only(
                              topRight: theme.radius.topRight,
                              bottomRight: theme.radius.bottomRight,
                            ),
                          )
                        : const ShadBorder(
                            radius: BorderRadius.zero,
                          )
                  : null,
              secondaryFocusedBorder: ShadBorder.all(
                offset: 2,
                color: theme.colorScheme.ring.withValues(
                  alpha: .5,
                ),
              ),
            )
            .merge(theme.calendarTheme.dayButtonDecoration)
            .merge(widget.dayButtonDecoration);

    return Center(
      child: Opacity(
        opacity: isInMonth ? 1 : effectiveDayButtonOutsideMonthOpacity,
        child: ShadButton.raw(
          variant: variant,
          width: effectiveDayButtonSize,
          height: effectiveDayButtonSize,
          decoration: effectiveDayButtonDecoration,
          enabled: enabled(date),
          padding: effectiveDayButtonPadding,
          child: Text(
            date.day.toString(),
            style: textStyle,
          ),
          onPressed: () {
            // ignore the operation if the min is reached
            if (selectedDays.contains(date) &&
                widget.min != null &&
                selectedDays.length == widget.min) {
              return;
            }

            if (widget.variant == ShadCalendarVariant.single) {
              final selectedDate = selectedDays.firstOrNull;
              selectedDays.clear();
              if (effectiveAllowDeselection &&
                  (selectedDate?.isSameDay(date) ?? false)) {
                widget.onChanged?.call(null);

                return;
              }
            }
            final startRangeEquals = startRange?.isSameDay(date) ?? false;
            final endDateEquals = endRange?.isSameDay(date) ?? false;

            final singleDateSelectedInRange =
                (startRangeEquals && endRange == null) ||
                (endDateEquals && startRange == null);

            // Skip the operation on the range if a single
            // date is selected and allowDeselection is
            // false
            if (widget.variant == ShadCalendarVariant.range) {
              if (singleDateSelectedInRange && !effectiveAllowDeselection) {
                return;
              }
            }

            setState(() {
              if (widget.variant == ShadCalendarVariant.range) {
                // deselect the range
                if (singleDateSelectedInRange) {
                  startRange = null;
                } else {
                  // select the start range
                  if (startRange == null) {
                    startRange = date;
                  } else {
                    // update the start range
                    if (isFirstDateInRange || isLastDateInRange) {
                      startRange = date;
                      endRange = null;
                    } else {
                      // update the start/end range based on the date position
                      if (date.isBefore(startRange!)) {
                        startRange = date;
                      } else {
                        endRange = date;
                      }
                    }
                  }
                }
              } else {
                if (selectedDays.contains(date)) {
                  selectedDays.remove(date);
                } else {
                  selectedDays.add(date);
                }
              }
            });

            switch (widget.variant) {
              case ShadCalendarVariant.single:
                widget.onChanged?.call(date);
              case ShadCalendarVariant.multiple:
                widget.onMultipleChanged?.call(
                  selectedDays.toList(),
                );
              case ShadCalendarVariant.range:
                widget.onRangeChanged?.call(
                  ShadDateTimeRange(
                    start: startRange,
                    end: endRange,
                  ),
                );
            }
          },
        ),
      ),
    );
  }

  Widget _buildDaysGrid(
    BuildContext context,
    ShadCalendarModel dateModel,
    int columnsCount,
    ShadThemeData theme,
    double effectiveGridMainAxisSpacing,
    double effectiveGridCrossAxisSpacing,
    bool effectiveShowWeekNumbers,
    String effectiveWeekNumbersHeaderText,
    TextStyle effectiveWeekNumbersHeaderTextStyle,
    TextStyle effectiveWeekdaysTextStyle,
    TextAlign effectiveWeekdaysTextAlign,
    String Function(DateTime) effectiveFormatWeekday,
    bool effectiveAllowDeselection,
    double effectiveDayButtonOutsideMonthOpacity,
    TextStyle effectiveDayButtonOutsideMonthTextStyle,
    ShadButtonVariant effectiveDayButtonOutsideMonthVariant,
    EdgeInsetsGeometry effectiveDayButtonPadding,
    double effectiveDayButtonSize,
    TextStyle effectiveDayButtonTextStyle,
    ShadButtonVariant effectiveDayButtonVariant,
    TextStyle effectiveInsideRangeDayButtonTextStyle,
    ShadButtonVariant effectiveInsideRangeDayButtonVariant,
    TextStyle effectiveSelectedDayButtonTextStyle,
    ShadButtonVariant effectiveSelectedDayButtonOusideMonthVariant,
    ShadButtonVariant effectiveSelectedDayButtonVariant,
    ShadButtonVariant effectiveTodayButtonVariant,
    TextStyle effectiveWeekNumbersTextStyle,
  ) {
    return Shortcuts(
      shortcuts: {
        LogicalKeySet(LogicalKeyboardKey.arrowUp): const DirectionalFocusIntent(
          TraversalDirection.up,
        ),
        LogicalKeySet(LogicalKeyboardKey.arrowDown):
            const DirectionalFocusIntent(TraversalDirection.down),
        LogicalKeySet(LogicalKeyboardKey.arrowLeft):
            const DirectionalFocusIntent(TraversalDirection.left),
        LogicalKeySet(
          LogicalKeyboardKey.arrowRight,
        ): const DirectionalFocusIntent(
          TraversalDirection.right,
        ),
      },
      child: GridView.count(
        mainAxisSpacing: effectiveGridMainAxisSpacing,
        crossAxisSpacing: effectiveGridCrossAxisSpacing,
        crossAxisCount: columnsCount,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: dateModel.dates
            .mapIndexed(
              (index, date) => _buildDayCell(
                context,
                index,
                date,
                columnsCount,
                theme,
                dateModel,
                effectiveAllowDeselection,
                effectiveDayButtonOutsideMonthOpacity,
                effectiveDayButtonOutsideMonthTextStyle,
                effectiveDayButtonOutsideMonthVariant,
                effectiveDayButtonPadding,
                effectiveDayButtonSize,
                effectiveDayButtonTextStyle,
                effectiveDayButtonVariant,
                effectiveInsideRangeDayButtonTextStyle,
                effectiveInsideRangeDayButtonVariant,
                effectiveSelectedDayButtonTextStyle,
                effectiveSelectedDayButtonOusideMonthVariant,
                effectiveSelectedDayButtonVariant,
                effectiveTodayButtonVariant,
                effectiveWeekNumbersTextStyle,
              ),
            )
            .toList(),
      ),
    );
  }
}
