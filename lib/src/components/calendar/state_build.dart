part of '../calendar.dart';

/// The values resolved once per build from the widget config, the theme and
/// the locale: every `effective*` option plus the theme, locale and month
/// models. [_CalendarBuild.build] resolves them once and
/// [_buildMonthColumn] reads them per month instead of re-deriving them.
class _CalendarOptions {
  _CalendarOptions({
    required this.theme,
    required this.locale,
    required this.models,
    required this.effectiveCaptionLayout,
    required this.effectiveFormatMonth,
    required this.effectiveFormatYear,
    required this.effectiveDropdownFormatMonth,
    required this.effectiveDropdownFormatYear,
    required this.effectiveFormatMonthYear,
    required this.effectiveFormatWeekday,
    required this.effectiveHideNavigation,
    required this.effectiveYearSelectorMinWidth,
    required this.effectiveMonthSelectorMinWidth,
    required this.effectiveYearSelectorPadding,
    required this.effectiveMonthSelectorPadding,
    required this.effectiveNavigationButtonSize,
    required this.effectiveNavigationButtonIconSize,
    required this.effectiveBackNavigationButtonSrc,
    required this.effectiveForwardNavigationButtonSrc,
    required this.effectiveNavigationButtonPadding,
    required this.effectiveNavigationButtonDisabledOpacity,
    required this.effectiveDecoration,
    required this.effectiveSpacingBetweenMonths,
    required this.effectiveRunSpacingBetweenMonths,
    required this.effectiveMonthConstraints,
    required this.effectiveHeaderHeight,
    required this.effectiveHeaderPadding,
    required this.effectiveCaptionLayoutGap,
    required this.effectiveHeaderTextStyle,
    required this.effectiveWeekdaysPadding,
    required this.effectiveWeekdaysTextStyle,
    required this.effectiveWeekdaysTextAlign,
    required this.effectiveWeekNumbersHeaderText,
    required this.effectiveWeekNumbersHeaderTextStyle,
    required this.effectiveGridMainAxisSpacing,
    required this.effectiveGridCrossAxisSpacing,
    required this.effectiveInsideRangeDayButtonTextStyle,
    required this.effectiveSelectedDayButtonTextStyle,
    required this.effectiveDayButtonTextStyle,
    required this.effectiveDayButtonOutsideMonthTextStyle,
    required this.effectiveWeekNumbersTextStyle,
    required this.effectiveDayButtonSize,
    required this.effectiveDayButtonOutsideMonthOpacity,
    required this.effectiveDayButtonPadding,
    required this.effectiveDayButtonVariant,
    required this.effectiveSelectedDayButtonVariant,
    required this.effectiveInsideRangeDayButtonVariant,
    required this.effectiveDayButtonOutsideMonthVariant,
    required this.effectiveSelectedDayButtonOusideMonthVariant,
    required this.effectiveTodayButtonVariant,
    required this.effectiveAllowDeselection,
  });

  final ShadThemeData theme;
  final Locale locale;
  final List<ShadCalendarModel> models;
  final ShadCalendarCaptionLayout effectiveCaptionLayout;
  final String Function(DateTime) effectiveFormatMonth;
  final String Function(DateTime) effectiveFormatYear;
  final String Function(DateTime) effectiveDropdownFormatMonth;
  final String Function(DateTime) effectiveDropdownFormatYear;
  final String Function(DateTime) effectiveFormatMonthYear;
  final String Function(DateTime) effectiveFormatWeekday;
  final bool effectiveHideNavigation;
  final double effectiveYearSelectorMinWidth;
  final double effectiveMonthSelectorMinWidth;
  final EdgeInsetsGeometry effectiveYearSelectorPadding;
  final EdgeInsetsGeometry effectiveMonthSelectorPadding;
  final double effectiveNavigationButtonSize;
  final double effectiveNavigationButtonIconSize;
  final IconData effectiveBackNavigationButtonSrc;
  final IconData effectiveForwardNavigationButtonSrc;
  final EdgeInsetsGeometry effectiveNavigationButtonPadding;
  final double effectiveNavigationButtonDisabledOpacity;
  final ShadDecoration effectiveDecoration;
  final double effectiveSpacingBetweenMonths;
  final double effectiveRunSpacingBetweenMonths;
  final BoxConstraints effectiveMonthConstraints;
  final double effectiveHeaderHeight;
  final EdgeInsetsGeometry effectiveHeaderPadding;
  final double effectiveCaptionLayoutGap;
  final TextStyle effectiveHeaderTextStyle;
  final EdgeInsetsGeometry effectiveWeekdaysPadding;
  final TextStyle effectiveWeekdaysTextStyle;
  final TextAlign effectiveWeekdaysTextAlign;
  final String effectiveWeekNumbersHeaderText;
  final TextStyle effectiveWeekNumbersHeaderTextStyle;
  final double effectiveGridMainAxisSpacing;
  final double effectiveGridCrossAxisSpacing;
  final TextStyle effectiveInsideRangeDayButtonTextStyle;
  final TextStyle effectiveSelectedDayButtonTextStyle;
  final TextStyle effectiveDayButtonTextStyle;
  final TextStyle effectiveDayButtonOutsideMonthTextStyle;
  final TextStyle effectiveWeekNumbersTextStyle;
  final double effectiveDayButtonSize;
  final double effectiveDayButtonOutsideMonthOpacity;
  final EdgeInsetsGeometry effectiveDayButtonPadding;
  final ShadButtonVariant effectiveDayButtonVariant;
  final ShadButtonVariant effectiveSelectedDayButtonVariant;
  final ShadButtonVariant effectiveInsideRangeDayButtonVariant;
  final ShadButtonVariant effectiveDayButtonOutsideMonthVariant;
  final ShadButtonVariant effectiveSelectedDayButtonOusideMonthVariant;
  final ShadButtonVariant effectiveTodayButtonVariant;
  final bool effectiveAllowDeselection;
}

mixin _CalendarBuild on _ShadCalendarStateBase {
  _CalendarOptions _resolveOptions(BuildContext context) {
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
            .fallback(color: theme.colorScheme.mutedForeground);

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

    return _CalendarOptions(
      theme: theme,
      locale: locale,
      models: models,
      effectiveCaptionLayout: effectiveCaptionLayout,
      effectiveFormatMonth: effectiveFormatMonth,
      effectiveFormatYear: effectiveFormatYear,
      effectiveDropdownFormatMonth: effectiveDropdownFormatMonth,
      effectiveDropdownFormatYear: effectiveDropdownFormatYear,
      effectiveFormatMonthYear: effectiveFormatMonthYear,
      effectiveFormatWeekday: effectiveFormatWeekday,
      effectiveHideNavigation: effectiveHideNavigation,
      effectiveYearSelectorMinWidth: effectiveYearSelectorMinWidth,
      effectiveMonthSelectorMinWidth: effectiveMonthSelectorMinWidth,
      effectiveYearSelectorPadding: effectiveYearSelectorPadding,
      effectiveMonthSelectorPadding: effectiveMonthSelectorPadding,
      effectiveNavigationButtonSize: effectiveNavigationButtonSize,
      effectiveNavigationButtonIconSize: effectiveNavigationButtonIconSize,
      effectiveBackNavigationButtonSrc: effectiveBackNavigationButtonSrc,
      effectiveForwardNavigationButtonSrc: effectiveForwardNavigationButtonSrc,
      effectiveNavigationButtonPadding: effectiveNavigationButtonPadding,
      effectiveNavigationButtonDisabledOpacity:
          effectiveNavigationButtonDisabledOpacity,
      effectiveDecoration: effectiveDecoration,
      effectiveSpacingBetweenMonths: effectiveSpacingBetweenMonths,
      effectiveRunSpacingBetweenMonths: effectiveRunSpacingBetweenMonths,
      effectiveMonthConstraints: effectiveMonthConstraints,
      effectiveHeaderHeight: effectiveHeaderHeight,
      effectiveHeaderPadding: effectiveHeaderPadding,
      effectiveCaptionLayoutGap: effectiveCaptionLayoutGap,
      effectiveHeaderTextStyle: effectiveHeaderTextStyle,
      effectiveWeekdaysPadding: effectiveWeekdaysPadding,
      effectiveWeekdaysTextStyle: effectiveWeekdaysTextStyle,
      effectiveWeekdaysTextAlign: effectiveWeekdaysTextAlign,
      effectiveWeekNumbersHeaderText: effectiveWeekNumbersHeaderText,
      effectiveWeekNumbersHeaderTextStyle: effectiveWeekNumbersHeaderTextStyle,
      effectiveGridMainAxisSpacing: effectiveGridMainAxisSpacing,
      effectiveGridCrossAxisSpacing: effectiveGridCrossAxisSpacing,
      effectiveInsideRangeDayButtonTextStyle:
          effectiveInsideRangeDayButtonTextStyle,
      effectiveSelectedDayButtonTextStyle: effectiveSelectedDayButtonTextStyle,
      effectiveDayButtonTextStyle: effectiveDayButtonTextStyle,
      effectiveDayButtonOutsideMonthTextStyle:
          effectiveDayButtonOutsideMonthTextStyle,
      effectiveWeekNumbersTextStyle: effectiveWeekNumbersTextStyle,
      effectiveDayButtonSize: effectiveDayButtonSize,
      effectiveDayButtonOutsideMonthOpacity:
          effectiveDayButtonOutsideMonthOpacity,
      effectiveDayButtonPadding: effectiveDayButtonPadding,
      effectiveDayButtonVariant: effectiveDayButtonVariant,
      effectiveSelectedDayButtonVariant: effectiveSelectedDayButtonVariant,
      effectiveInsideRangeDayButtonVariant:
          effectiveInsideRangeDayButtonVariant,
      effectiveDayButtonOutsideMonthVariant:
          effectiveDayButtonOutsideMonthVariant,
      effectiveSelectedDayButtonOusideMonthVariant:
          effectiveSelectedDayButtonOusideMonthVariant,
      effectiveTodayButtonVariant: effectiveTodayButtonVariant,
      effectiveAllowDeselection: effectiveAllowDeselection,
    );
  }

  @override
  Widget build(BuildContext context) {
    assert(
      !effectiveFixedWeeks || effectiveShowOutsideDays,
      'When fixedWeeks is true, showOutsideDays must be true',
    );

    final o = _resolveOptions(context);

    final yearSelector = ShadSelect<int>(
      initialValue: currentMonth.year,
      groupId: widget.groupId,
      padding: o.effectiveYearSelectorPadding,
      decoration: ShadDecoration(
        secondaryFocusedBorder: ShadBorder.all(
          color: o.theme.colorScheme.ring.withValues(alpha: .5),
        ),
      ),
      minWidth: o.effectiveYearSelectorMinWidth,
      selectedOptionBuilder: (context, value) {
        return Text(
          o.effectiveDropdownFormatYear(DateTime(value, currentMonth.month)),
        );
      },
      options: availableYears.map(
        (year) => ShadOption(
          value: year,
          child: Text(o.effectiveFormatYear(DateTime(year))),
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
          color: o.theme.colorScheme.ring.withValues(alpha: .5),
        ),
      ),
      padding: o.effectiveMonthSelectorPadding,
      minWidth: o.effectiveMonthSelectorMinWidth,
      selectedOptionBuilder: (context, value) {
        return Text(
          o.effectiveDropdownFormatMonth(DateTime(currentMonth.year, value)),
        );
      },
      options: List.generate(
        12,
        (index) {
          final d = DateTime(currentMonth.year, index + 1);
          return ShadOption(
            value: index + 1,
            child: Text(o.effectiveFormatMonth(d)),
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
          opacity: isHovered ? 1 : o.effectiveNavigationButtonDisabledOpacity,
          child: ShadIconButton.outline(
            width: o.effectiveNavigationButtonSize,
            height: o.effectiveNavigationButtonSize,
            padding: o.effectiveNavigationButtonPadding,
            enabled: !isPreviousMonthButtonDisabled,
            onHoverChange: (hovered) => backMonthButtonHovered.value = hovered,
            icon: Icon(
              o.effectiveBackNavigationButtonSrc,
              size: o.effectiveNavigationButtonIconSize,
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
          opacity: isHovered ? 1 : o.effectiveNavigationButtonDisabledOpacity,
          child: ShadIconButton.outline(
            width: o.effectiveNavigationButtonSize,
            height: o.effectiveNavigationButtonSize,
            padding: o.effectiveNavigationButtonPadding,
            enabled: !isNextMonthButtonDisabled,
            onHoverChange: (hovered) =>
                forwardMonthButtonHovered.value = hovered,
            onPressed: () => goToMonth(currentMonth.nextMonth),
            icon: Icon(
              o.effectiveForwardNavigationButtonSrc,
              size: o.effectiveNavigationButtonIconSize,
            ),
          ),
        );
      },
    );

    return ShadDecorator(
      decoration: o.effectiveDecoration,
      child: Wrap(
        spacing: o.effectiveSpacingBetweenMonths,
        runSpacing: o.effectiveRunSpacingBetweenMonths,
        children: o.models
            .mapIndexed(
              (index, dateModel) => _buildMonthColumn(
                this,
                context,
                index,
                dateModel,
                o,
                yearSelector,
                monthSelector,
                backButton,
                forwardButton,
                setState,
              ),
            )
            .toList(),
      ),
    );
  }
}
