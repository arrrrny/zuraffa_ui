part of '../calendar.dart';

class _ShadCalendarState extends State<ShadCalendar>
    with _ShadCalendarStateHelpers {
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
                  child: _buildDaysGrid(
                    context,
                    dateModel,
                    columnsCount,
                    theme,
                    effectiveGridMainAxisSpacing,
                    effectiveGridCrossAxisSpacing,
                    effectiveShowWeekNumbers,
                    effectiveWeekNumbersHeaderText,
                    effectiveWeekNumbersHeaderTextStyle,
                    effectiveWeekdaysTextStyle,
                    effectiveWeekdaysTextAlign,
                    effectiveFormatWeekday,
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
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
