part of '../calendar.dart';

class _ShadCalendarState extends State<ShadCalendar> {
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

    final theme = ShadTheme.of(context);
    final locale = Localizations.localeOf(context);

    final effectiveCaptionLayout =
        widget.captionLayout ??
        theme.calendarTheme.captionLayout ??
        ShadCalendarCaptionLayout.label;

    final effectiveFormatMonth =
        widget.formatMonth ??
        theme.calendarTheme.formatMonth ??
        (date) => defaultFormatMonth(date, locale);

    final effectiveFormatYear =
        widget.formatYear ??
        theme.calendarTheme.formatYear ??
        (date) => defaultFormatYear(date, locale);

    final effectiveDropdownFormatMonth =
        widget.dropdownFormatMonth ??
        theme.calendarTheme.dropdownFormatMonth ??
        (date) => defaultDropdownFormatMonth(date, locale);

    final effectiveDropdownFormatYear =
        widget.dropdownFormatYear ??
        theme.calendarTheme.dropdownFormatYear ??
        (date) => defaultDropdownFormatYear(date, locale);

    final effectiveFormatMonthYear =
        widget.formatMonthYear ??
        theme.calendarTheme.formatMonthYear ??
        (date) => defaultFormatMonthYear(date, locale);

    final effectiveFormatWeekday =
        widget.formatWeekday ??
        theme.calendarTheme.formatWeekday ??
        (date) => defaultFormatWeekday(date, locale);

    final models = widget.reverseMonths
        ? datesModels.reversed.toList()
        : datesModels;

    final effectiveHideNavigation =
        widget.hideNavigation ?? theme.calendarTheme.hideNavigation ?? false;

    final effectiveYearSelectorMinWidth =
        widget.yearSelectorMinWidth ??
        theme.calendarTheme.yearSelectorMinWidth ??
        64;

    final effectiveMonthSelectorMinWidth =
        widget.monthSelectorMinWidth ??
        theme.calendarTheme.monthSelectorMinWidth ??
        64;

    final effectiveYearSelectorPadding =
        widget.yearSelectorPadding ??
        theme.calendarTheme.yearSelectorPadding ??
        const EdgeInsets.symmetric(horizontal: 8, vertical: 4);

    final effectiveMonthSelectorPadding =
        widget.monthSelectorPadding ??
        theme.calendarTheme.monthSelectorPadding ??
        const EdgeInsets.symmetric(horizontal: 8, vertical: 4);

    final effectiveNavigationButtonSize =
        widget.navigationButtonSize ??
        theme.calendarTheme.navigationButtonSize ??
        28;

    final effectiveNavigationButtonIconSize =
        widget.navigationButtonIconSize ??
        theme.calendarTheme.navigationButtonIconSize ??
        16;

    // The month arrows follow the reading direction: in RTL the previous
    // month sits to the right, so the chevrons mirror (#177).
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final effectiveBackNavigationButtonSrc =
        widget.backNavigationButtonIconData ??
        theme.calendarTheme.backNavigationButtonIconData ??
        (isRtl ? LucideIcons.chevronRight : LucideIcons.chevronLeft);

    final effectiveForwardNavigationButtonSrc =
        widget.forwardNavigationButtonIconData ??
        theme.calendarTheme.forwardNavigationButtonIconData ??
        (isRtl ? LucideIcons.chevronLeft : LucideIcons.chevronRight);

    final effectiveNavigationButtonPadding =
        widget.navigationButtonPadding ??
        theme.calendarTheme.navigationButtonPadding ??
        EdgeInsets.zero;

    final effectiveNavigationButtonDisabledOpacity =
        widget.navigationButtonDisabledOpacity ??
        theme.calendarTheme.navigationButtonDisabledOpacity ??
        .5;

    final effectiveDecoration =
        (theme.calendarTheme.decoration ?? const ShadDecoration()).merge(
          widget.decoration,
        );

    final effectiveSpacingBetweenMonths =
        widget.spacingBetweenMonths ??
        theme.calendarTheme.spacingBetweenMonths ??
        16;

    final effectiveRunSpacingBetweenMonths =
        widget.runSpacingBetweenMonths ??
        theme.calendarTheme.runSpacingBetweenMonths ??
        16;

    final effectiveMonthConstraints =
        widget.monthConstraints ??
        theme.calendarTheme.monthConstraints ??
        const BoxConstraints(maxWidth: 252);

    final effectiveHeaderHeight =
        widget.headerHeight ?? theme.calendarTheme.headerHeight ?? 38;

    final effectiveHeaderPadding =
        widget.headerPadding ??
        theme.calendarTheme.headerPadding ??
        const EdgeInsets.only(bottom: 16);

    final effectiveCaptionLayoutGap =
        widget.captionLayoutGap ?? theme.calendarTheme.captionLayoutGap ?? 8;

    final effectiveHeaderTextStyle =
        (widget.headerTextStyle ??
                theme.calendarTheme.headerTextStyle ??
                theme.textTheme.small)
            .fallback(
              color: theme.colorScheme.foreground,
            );

    final effectiveWeekdaysPadding =
        widget.weekdaysPadding ??
        theme.calendarTheme.weekdaysPadding ??
        const EdgeInsets.only(bottom: 8);

    final effectiveWeekdaysTextStyle =
        (widget.weekdaysTextStyle ??
                theme.calendarTheme.weekdaysTextStyle ??
                theme.textTheme.muted.copyWith(fontSize: 12.8))
            .fallback(
              color: theme.colorScheme.mutedForeground,
            );

    final effectiveWeekdaysTextAlign =
        widget.weekdaysTextAlign ??
        theme.calendarTheme.weekdaysTextAlign ??
        TextAlign.center;

    final effectiveWeekNumbersHeaderText =
        widget.weekNumbersHeaderText ??
        theme.calendarTheme.weekNumbersHeaderText ??
        '#';

    final effectiveWeekNumbersHeaderTextStyle =
        (widget.weekNumbersHeaderTextStyle ??
                theme.calendarTheme.weekNumbersHeaderTextStyle ??
                theme.textTheme.muted.copyWith(fontSize: 12.8))
            .fallback(color: theme.colorScheme.mutedForeground);

    final effectiveGridMainAxisSpacing =
        widget.gridMainAxisSpacing ??
        theme.calendarTheme.gridMainAxisSpacing ??
        8;

    final effectiveGridCrossAxisSpacing =
        widget.gridCrossAxisSpacing ??
        theme.calendarTheme.gridCrossAxisSpacing ??
        0;

    final effectiveInsideRangeDayButtonTextStyle =
        (widget.insideRangeDayButtonTextStyle ??
                theme.calendarTheme.insideRangeDayButtonTextStyle ??
                theme.textTheme.small)
            .fallback(
              color: theme.colorScheme.foreground,
            );

    final effectiveSelectedDayButtonTextStyle =
        (widget.selectedDayButtonTextStyle ??
                theme.calendarTheme.selectedDayButtonTextStyle ??
                theme.textTheme.small.copyWith(
                  fontWeight: FontWeight.normal,
                ))
            .fallback(color: theme.colorScheme.primaryForeground);

    final effectiveDayButtonTextStyle =
        (widget.dayButtonTextStyle ??
                theme.calendarTheme.dayButtonTextStyle ??
                theme.textTheme.small.copyWith(
                  fontWeight: FontWeight.normal,
                ))
            .fallback(
              color: theme.colorScheme.foreground,
            );

    final effectiveDayButtonOutsideMonthTextStyle =
        (widget.dayButtonOutsideMonthTextStyle ??
                theme.calendarTheme.dayButtonOutsideMonthTextStyle ??
                theme.textTheme.muted)
            .fallback(
              color: theme.colorScheme.mutedForeground,
            );

    final effectiveWeekNumbersTextStyle =
        (widget.weekNumbersTextStyle ??
                theme.calendarTheme.weekNumbersTextStyle ??
                theme.textTheme.muted.copyWith(fontSize: 12.8))
            .fallback(
              color: theme.colorScheme.mutedForeground,
            );

    final effectiveDayButtonSize =
        widget.dayButtonSize ?? theme.calendarTheme.dayButtonSize ?? 36;

    final effectiveDayButtonOutsideMonthOpacity =
        widget.dayButtonOutsideMonthOpacity ??
        theme.calendarTheme.dayButtonOutsideMonthOpacity ??
        .5;

    final effectiveDayButtonPadding =
        widget.dayButtonPadding ??
        theme.calendarTheme.dayButtonPadding ??
        EdgeInsets.zero;

    final effectiveDayButtonVariant =
        widget.dayButtonVariant ??
        theme.calendarTheme.dayButtonVariant ??
        ShadButtonVariant.ghost;

    final effectiveSelectedDayButtonVariant =
        widget.selectedDayButtonVariant ??
        theme.calendarTheme.selectedDayButtonVariant ??
        ShadButtonVariant.primary;

    final effectiveInsideRangeDayButtonVariant =
        widget.insideRangeDayButtonVariant ??
        theme.calendarTheme.insideRangeDayButtonVariant ??
        ShadButtonVariant.secondary;

    final effectiveDayButtonOutsideMonthVariant =
        widget.dayButtonOutsideMonthVariant ??
        theme.calendarTheme.dayButtonOutsideMonthVariant ??
        ShadButtonVariant.ghost;

    final effectiveSelectedDayButtonOusideMonthVariant =
        widget.selectedDayButtonOusideMonthVariant ??
        theme.calendarTheme.selectedDayButtonOusideMonthVariant ??
        ShadButtonVariant.secondary;

    final effectiveTodayButtonVariant =
        widget.todayButtonVariant ??
        theme.calendarTheme.todayButtonVariant ??
        ShadButtonVariant.secondary;

    final effectiveAllowDeselection =
        widget.allowDeselection ??
        theme.calendarTheme.allowDeselection ??
        false;

    final yearSelector = ShadSelect<int>(
      initialValue: currentMonth.year,
      groupId: widget.groupId,
      padding: effectiveYearSelectorPadding,
      decoration: ShadDecoration(
        secondaryFocusedBorder: ShadBorder.all(
          color: theme.colorScheme.ring.withValues(alpha: .5),
        ),
      ),
      minWidth: effectiveYearSelectorMinWidth,
      selectedOptionBuilder: (context, value) {
        return Text(
          effectiveDropdownFormatYear(DateTime(value, currentMonth.month)),
        );
      },
      options: availableYears.map(
        (year) => ShadOption(
          value: year,
          child: Text(effectiveFormatYear(DateTime(year))),
        ),
      ),
      onChanged: (year) {
        if (year != null) {
          goToMonth(DateTime(year, currentMonth.month));
        }
      },
    );

    final monthSelector = ShadSelect<int>(
      initialValue: currentMonth.month,
      groupId: widget.groupId,
      decoration: ShadDecoration(
        secondaryFocusedBorder: ShadBorder.all(
          color: theme.colorScheme.ring.withValues(alpha: .5),
        ),
      ),
      padding: effectiveMonthSelectorPadding,
      minWidth: effectiveMonthSelectorMinWidth,
      selectedOptionBuilder: (context, value) {
        return Text(
          effectiveDropdownFormatMonth(DateTime(currentMonth.year, value)),
        );
      },
      options: List.generate(
        12,
        (index) {
          final d = DateTime(currentMonth.year, index + 1);
          return ShadOption(
            value: index + 1,
            child: Text(effectiveFormatMonth(d)),
          );
        },
      ),
      onChanged: (month) {
        if (month != null) {
          goToMonth(DateTime(currentMonth.year, month));
        }
      },
    );

    final backButton = ValueListenableBuilder<bool>(
      valueListenable: backMonthButtonHovered,
      builder: (context, isHovered, _) {
        return Opacity(
          opacity: isHovered ? 1 : effectiveNavigationButtonDisabledOpacity,
          child: ShadIconButton.outline(
            width: effectiveNavigationButtonSize,
            height: effectiveNavigationButtonSize,
            padding: effectiveNavigationButtonPadding,
            enabled: !isPreviousMonthButtonDisabled,
            onHoverChange: (hovered) => backMonthButtonHovered.value = hovered,
            icon: Icon(
              effectiveBackNavigationButtonSrc,
              size: effectiveNavigationButtonIconSize,
            ),
            onPressed: () => goToMonth(currentMonth.previousMonth),
          ),
        );
      },
    );

    final forwardButton = ValueListenableBuilder<bool>(
      valueListenable: forwardMonthButtonHovered,
      builder: (context, isHovered, _) {
        return Opacity(
          opacity: isHovered ? 1 : effectiveNavigationButtonDisabledOpacity,
          child: ShadIconButton.outline(
            width: effectiveNavigationButtonSize,
            height: effectiveNavigationButtonSize,
            padding: effectiveNavigationButtonPadding,
            enabled: !isNextMonthButtonDisabled,
            onHoverChange: (hovered) =>
                forwardMonthButtonHovered.value = hovered,
            onPressed: () => goToMonth(currentMonth.nextMonth),
            icon: Icon(
              effectiveForwardNavigationButtonSrc,
              size: effectiveNavigationButtonIconSize,
            ),
          ),
        );
      },
    );

    final columnsCount = effectiveShowWeekNumbers ? 8 : 7;

    return ShadDecorator(
      decoration: effectiveDecoration,
      child: Wrap(
        spacing: effectiveSpacingBetweenMonths,
        runSpacing: effectiveRunSpacingBetweenMonths,
        children: models.mapIndexed((index, dateModel) {
          final isFirstMonth = index == 0;
          final isLastMonth = index == models.length - 1;

          final labelNavigation = Row(
            children: [
              if (isFirstMonth && !effectiveHideNavigation) backButton,
              Expanded(
                child: Center(
                  child: Text(
                    effectiveFormatMonthYear(dateModel.month),
                    style: effectiveHeaderTextStyle,
                  ),
                ),
              ),
              if (isLastMonth && !effectiveHideNavigation) forwardButton,
            ],
          );

          return ConstrainedBox(
            constraints: effectiveMonthConstraints,
            child: Column(
              children: [
                // month header and back/forward buttons
                Padding(
                  padding: effectiveHeaderPadding,
                  child: SizedBox(
                    height: effectiveHeaderHeight,
                    child:
                        !isFirstMonth &&
                            effectiveCaptionLayout !=
                                ShadCalendarCaptionLayout.label
                        ? Center(
                            child: Text(
                              effectiveFormatMonthYear(dateModel.month),
                              style: effectiveHeaderTextStyle,
                            ),
                          )
                        : switch (effectiveCaptionLayout) {
                            ShadCalendarCaptionLayout.label => labelNavigation,
                            ShadCalendarCaptionLayout.dropdown => Row(
                              children: [
                                if (!effectiveHideNavigation) backButton,
                                Expanded(
                                  child: Center(
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Flexible(child: monthSelector),
                                        SizedBox(
                                          width: effectiveCaptionLayoutGap,
                                        ),
                                        Flexible(child: yearSelector),
                                      ],
                                    ),
                                  ),
                                ),
                                if (!effectiveHideNavigation) forwardButton,
                              ],
                            ),
                            ShadCalendarCaptionLayout.dropdownMonths => Row(
                              children: [
                                if (!effectiveHideNavigation) backButton,
                                Expanded(
                                  child: Center(
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Flexible(child: monthSelector),
                                        SizedBox(
                                          width: effectiveCaptionLayoutGap,
                                        ),
                                        Text(
                                          effectiveFormatYear(
                                            dateModel.month,
                                          ),
                                          style: effectiveHeaderTextStyle,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                if (!effectiveHideNavigation) forwardButton,
                              ],
                            ),
                            ShadCalendarCaptionLayout.dropdownYears => Row(
                              children: [
                                if (!effectiveHideNavigation) backButton,
                                Expanded(
                                  child: Center(
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Flexible(child: yearSelector),
                                        SizedBox(
                                          width: effectiveCaptionLayoutGap,
                                        ),
                                        Text(
                                          effectiveFormatMonth(
                                            dateModel.month,
                                          ),
                                          style: effectiveHeaderTextStyle,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                if (!effectiveHideNavigation) forwardButton,
                              ],
                            ),
                          },
                  ),
                ),
                // week days
                Offstage(
                  offstage: effectiveHideWeekdayNames,
                  child: Padding(
                    padding: effectiveWeekdaysPadding,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(
                        columnsCount,
                        (index) {
                          if (effectiveShowWeekNumbers && index == 0) {
                            return Expanded(
                              child: Text(
                                effectiveWeekNumbersHeaderText,
                                style: effectiveWeekNumbersHeaderTextStyle,
                                textAlign: effectiveWeekdaysTextAlign,
                              ),
                            );
                          }
                          final date = dateModel.firstDateShown.addDays(
                            index - (effectiveShowWeekNumbers ? 1 : 0),
                          );
                          return Expanded(
                            child: Text(
                              effectiveFormatWeekday(date),
                              style: effectiveWeekdaysTextStyle,
                              textAlign: effectiveWeekdaysTextAlign,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                Actions(
                  actions: {
                    DirectionalFocusAction:
                        CallbackAction<DirectionalFocusIntent>(
                          onInvoke: (intent) {
                            FocusScope.of(
                              context,
                            ).focusInDirection(intent.direction);
                            return null;
                          },
                        ),
                  },
                  child: Shortcuts(
                    shortcuts: {
                      LogicalKeySet(LogicalKeyboardKey.arrowUp):
                          const DirectionalFocusIntent(TraversalDirection.up),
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
                      children: dateModel.dates.mapIndexed((index, date) {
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
                            (startRange != null &&
                                    date.isSameDayOrGreatier(startRange!)) &&
                                (endRange != null &&
                                    date.isSameDayOrLower(endRange!)),
                          ShadCalendarVariant.single ||
                          ShadCalendarVariant.multiple => false,
                        };

                        final isFirstDateInRange =
                            startRange != null && date.isSameDay(startRange!);
                        final isLastDateInRange =
                            endRange != null && date.isSameDay(endRange!);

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
                          ShadCalendarVariant.single ||
                          ShadCalendarVariant.multiple =>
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

                        final isFirstOfRow =
                            (index - (effectiveShowWeekNumbers ? 1 : 0)) % 7 ==
                            0;
                        final isLastOfRow =
                            (index - (effectiveShowWeekNumbers ? 1 : 0)) % 7 ==
                            6;

                        final effectiveDayButtonDecoration =
                            ShadDecoration(
                                  secondaryBorder: const ShadBorder(
                                    padding: EdgeInsets.zero,
                                  ),
                                  border:
                                      isInRange &&
                                          !isFirstDateInRange &&
                                          !isLastDateInRange
                                      ? isFirstOfRow
                                            ? ShadBorder(
                                                radius: BorderRadius.only(
                                                  topLeft: theme.radius.topLeft,
                                                  bottomLeft:
                                                      theme.radius.bottomLeft,
                                                ),
                                              )
                                            : isLastOfRow
                                            ? ShadBorder(
                                                radius: BorderRadius.only(
                                                  topRight:
                                                      theme.radius.topRight,
                                                  bottomRight:
                                                      theme.radius.bottomRight,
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
                            opacity: isInMonth
                                ? 1
                                : effectiveDayButtonOutsideMonthOpacity,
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

                                if (widget.variant ==
                                    ShadCalendarVariant.single) {
                                  final selectedDate = selectedDays.firstOrNull;
                                  selectedDays.clear();
                                  if (effectiveAllowDeselection &&
                                      (selectedDate?.isSameDay(date) ??
                                          false)) {
                                    widget.onChanged?.call(null);

                                    return;
                                  }
                                }
                                final startRangeEquals =
                                    startRange?.isSameDay(date) ?? false;
                                final endDateEquals =
                                    endRange?.isSameDay(date) ?? false;

                                final singleDateSelectedInRange =
                                    (startRangeEquals && endRange == null) ||
                                    (endDateEquals && startRange == null);

                                // Skip the operation on the range if a single
                                // date is selected and allowDeselection is
                                // false
                                if (widget.variant ==
                                    ShadCalendarVariant.range) {
                                  if (singleDateSelectedInRange &&
                                      !effectiveAllowDeselection) {
                                    return;
                                  }
                                }

                                setState(() {
                                  if (widget.variant ==
                                      ShadCalendarVariant.range) {
                                    // deselect the range
                                    if (singleDateSelectedInRange) {
                                      startRange = null;
                                    } else {
                                      // select the start range
                                      if (startRange == null) {
                                        startRange = date;
                                      } else {
                                        // update the start range
                                        if (isFirstDateInRange ||
                                            isLastDateInRange) {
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
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
