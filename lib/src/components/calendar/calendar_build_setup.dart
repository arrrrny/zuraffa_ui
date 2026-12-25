part of '../calendar.dart';

typedef _CalendarBuildData = ({
  ValueListenableBuilder<bool> backButton,
  int columnsCount,
  bool effectiveAllowDeselection,
  ShadCalendarCaptionLayout effectiveCaptionLayout,
  double effectiveCaptionLayoutGap,
  double effectiveDayButtonOutsideMonthOpacity,
  TextStyle effectiveDayButtonOutsideMonthTextStyle,
  ShadButtonVariant effectiveDayButtonOutsideMonthVariant,
  EdgeInsetsGeometry effectiveDayButtonPadding,
  double effectiveDayButtonSize,
  TextStyle effectiveDayButtonTextStyle,
  ShadButtonVariant effectiveDayButtonVariant,
  ShadDecoration effectiveDecoration,
  String Function(DateTime) effectiveFormatMonth,
  String Function(DateTime) effectiveFormatMonthYear,
  String Function(DateTime) effectiveFormatWeekday,
  String Function(DateTime) effectiveFormatYear,
  double effectiveGridCrossAxisSpacing,
  double effectiveGridMainAxisSpacing,
  double effectiveHeaderHeight,
  EdgeInsetsGeometry effectiveHeaderPadding,
  TextStyle effectiveHeaderTextStyle,
  bool effectiveHideNavigation,
  TextStyle effectiveInsideRangeDayButtonTextStyle,
  ShadButtonVariant effectiveInsideRangeDayButtonVariant,
  BoxConstraints effectiveMonthConstraints,
  double effectiveRunSpacingBetweenMonths,
  ShadButtonVariant effectiveSelectedDayButtonOusideMonthVariant,
  TextStyle effectiveSelectedDayButtonTextStyle,
  ShadButtonVariant effectiveSelectedDayButtonVariant,
  double effectiveSpacingBetweenMonths,
  ShadButtonVariant effectiveTodayButtonVariant,
  String effectiveWeekNumbersHeaderText,
  TextStyle effectiveWeekNumbersHeaderTextStyle,
  TextStyle effectiveWeekNumbersTextStyle,
  EdgeInsetsGeometry effectiveWeekdaysPadding,
  TextAlign effectiveWeekdaysTextAlign,
  TextStyle effectiveWeekdaysTextStyle,
  ValueListenableBuilder<bool> forwardButton,
  List<ShadCalendarModel> models,
  ShadSelect<int> monthSelector,
  ShadThemeData theme,
  ShadSelect<int> yearSelector,
});

mixin _ShadCalendarBuildSetupMixin on State<ShadCalendar> {
  _CalendarBuildData _buildSetupData(
    _ShadCalendarState state,
    BuildContext context,
  ) {
    final theme = ShadTheme.of(context);
    final locale = Localizations.localeOf(context);

    final effectiveCaptionLayout =
        state.widget.captionLayout ??
        theme.calendarTheme.captionLayout ??
        ShadCalendarCaptionLayout.label;

    final effectiveFormatMonth =
        state.widget.formatMonth ??
        theme.calendarTheme.formatMonth ??
        (date) => state.defaultFormatMonth(date, locale);

    final effectiveFormatYear =
        state.widget.formatYear ??
        theme.calendarTheme.formatYear ??
        (date) => state.defaultFormatYear(date, locale);

    final effectiveDropdownFormatMonth =
        state.widget.dropdownFormatMonth ??
        theme.calendarTheme.dropdownFormatMonth ??
        (date) => state.defaultDropdownFormatMonth(date, locale);

    final effectiveDropdownFormatYear =
        state.widget.dropdownFormatYear ??
        theme.calendarTheme.dropdownFormatYear ??
        (date) => state.defaultDropdownFormatYear(date, locale);

    final effectiveFormatMonthYear =
        state.widget.formatMonthYear ??
        theme.calendarTheme.formatMonthYear ??
        (date) => state.defaultFormatMonthYear(date, locale);

    final effectiveFormatWeekday =
        state.widget.formatWeekday ??
        theme.calendarTheme.formatWeekday ??
        (date) => state.defaultFormatWeekday(date, locale);

    final models = state.widget.reverseMonths
        ? state.datesModels.reversed.toList()
        : state.datesModels;

    final effectiveHideNavigation =
        state.widget.hideNavigation ??
        theme.calendarTheme.hideNavigation ??
        false;

    final effectiveYearSelectorMinWidth =
        state.widget.yearSelectorMinWidth ??
        theme.calendarTheme.yearSelectorMinWidth ??
        64;

    final effectiveMonthSelectorMinWidth =
        state.widget.monthSelectorMinWidth ??
        theme.calendarTheme.monthSelectorMinWidth ??
        64;

    final effectiveYearSelectorPadding =
        state.widget.yearSelectorPadding ??
        theme.calendarTheme.yearSelectorPadding ??
        const EdgeInsets.symmetric(horizontal: 8, vertical: 4);

    final effectiveMonthSelectorPadding =
        state.widget.monthSelectorPadding ??
        theme.calendarTheme.monthSelectorPadding ??
        const EdgeInsets.symmetric(horizontal: 8, vertical: 4);

    final effectiveNavigationButtonSize =
        state.widget.navigationButtonSize ??
        theme.calendarTheme.navigationButtonSize ??
        28;

    final effectiveNavigationButtonIconSize =
        state.widget.navigationButtonIconSize ??
        theme.calendarTheme.navigationButtonIconSize ??
        16;

    // The month arrows follow the reading direction: in RTL the previous
    // month sits to the right, so the chevrons mirror (#177).
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final effectiveBackNavigationButtonSrc =
        state.widget.backNavigationButtonIconData ??
        theme.calendarTheme.backNavigationButtonIconData ??
        (isRtl ? LucideIcons.chevronRight : LucideIcons.chevronLeft);

    final effectiveForwardNavigationButtonSrc =
        state.widget.forwardNavigationButtonIconData ??
        theme.calendarTheme.forwardNavigationButtonIconData ??
        (isRtl ? LucideIcons.chevronLeft : LucideIcons.chevronRight);

    final effectiveNavigationButtonPadding =
        state.widget.navigationButtonPadding ??
        theme.calendarTheme.navigationButtonPadding ??
        EdgeInsets.zero;

    final effectiveNavigationButtonDisabledOpacity =
        state.widget.navigationButtonDisabledOpacity ??
        theme.calendarTheme.navigationButtonDisabledOpacity ??
        .5;

    final effectiveDecoration =
        (theme.calendarTheme.decoration ?? const ShadDecoration()).merge(
          state.widget.decoration,
        );

    final effectiveSpacingBetweenMonths =
        state.widget.spacingBetweenMonths ??
        theme.calendarTheme.spacingBetweenMonths ??
        16;

    final effectiveRunSpacingBetweenMonths =
        state.widget.runSpacingBetweenMonths ??
        theme.calendarTheme.runSpacingBetweenMonths ??
        16;

    final effectiveMonthConstraints =
        state.widget.monthConstraints ??
        theme.calendarTheme.monthConstraints ??
        const BoxConstraints(maxWidth: 252);

    final effectiveHeaderHeight =
        state.widget.headerHeight ?? theme.calendarTheme.headerHeight ?? 38;

    final effectiveHeaderPadding =
        state.widget.headerPadding ??
        theme.calendarTheme.headerPadding ??
        const EdgeInsets.only(bottom: 16);

    final effectiveCaptionLayoutGap =
        state.widget.captionLayoutGap ??
        theme.calendarTheme.captionLayoutGap ??
        8;

    final effectiveHeaderTextStyle =
        (state.widget.headerTextStyle ??
                theme.calendarTheme.headerTextStyle ??
                theme.textTheme.small)
            .fallback(
              color: theme.colorScheme.foreground,
            );

    final effectiveWeekdaysPadding =
        state.widget.weekdaysPadding ??
        theme.calendarTheme.weekdaysPadding ??
        const EdgeInsets.only(bottom: 8);

    final effectiveWeekdaysTextStyle =
        (state.widget.weekdaysTextStyle ??
                theme.calendarTheme.weekdaysTextStyle ??
                theme.textTheme.muted.copyWith(fontSize: 12.8))
            .fallback(
              color: theme.colorScheme.mutedForeground,
            );

    final effectiveWeekdaysTextAlign =
        state.widget.weekdaysTextAlign ??
        theme.calendarTheme.weekdaysTextAlign ??
        TextAlign.center;

    final effectiveWeekNumbersHeaderText =
        state.widget.weekNumbersHeaderText ??
        theme.calendarTheme.weekNumbersHeaderText ??
        '#';

    final effectiveWeekNumbersHeaderTextStyle =
        (state.widget.weekNumbersHeaderTextStyle ??
                theme.calendarTheme.weekNumbersHeaderTextStyle ??
                theme.textTheme.muted.copyWith(fontSize: 12.8))
            .fallback(color: theme.colorScheme.mutedForeground);

    final effectiveGridMainAxisSpacing =
        state.widget.gridMainAxisSpacing ??
        theme.calendarTheme.gridMainAxisSpacing ??
        8;

    final effectiveGridCrossAxisSpacing =
        state.widget.gridCrossAxisSpacing ??
        theme.calendarTheme.gridCrossAxisSpacing ??
        0;

    final effectiveInsideRangeDayButtonTextStyle =
        (state.widget.insideRangeDayButtonTextStyle ??
                theme.calendarTheme.insideRangeDayButtonTextStyle ??
                theme.textTheme.small)
            .fallback(
              color: theme.colorScheme.foreground,
            );

    final effectiveSelectedDayButtonTextStyle =
        (state.widget.selectedDayButtonTextStyle ??
                theme.calendarTheme.selectedDayButtonTextStyle ??
                theme.textTheme.small.copyWith(
                  fontWeight: FontWeight.normal,
                ))
            .fallback(color: theme.colorScheme.primaryForeground);

    final effectiveDayButtonTextStyle =
        (state.widget.dayButtonTextStyle ??
                theme.calendarTheme.dayButtonTextStyle ??
                theme.textTheme.small.copyWith(
                  fontWeight: FontWeight.normal,
                ))
            .fallback(
              color: theme.colorScheme.foreground,
            );

    final effectiveDayButtonOutsideMonthTextStyle =
        (state.widget.dayButtonOutsideMonthTextStyle ??
                theme.calendarTheme.dayButtonOutsideMonthTextStyle ??
                theme.textTheme.muted)
            .fallback(
              color: theme.colorScheme.mutedForeground,
            );

    final effectiveWeekNumbersTextStyle =
        (state.widget.weekNumbersTextStyle ??
                theme.calendarTheme.weekNumbersTextStyle ??
                theme.textTheme.muted.copyWith(fontSize: 12.8))
            .fallback(
              color: theme.colorScheme.mutedForeground,
            );

    final effectiveDayButtonSize =
        state.widget.dayButtonSize ?? theme.calendarTheme.dayButtonSize ?? 36;

    final effectiveDayButtonOutsideMonthOpacity =
        state.widget.dayButtonOutsideMonthOpacity ??
        theme.calendarTheme.dayButtonOutsideMonthOpacity ??
        .5;

    final effectiveDayButtonPadding =
        state.widget.dayButtonPadding ??
        theme.calendarTheme.dayButtonPadding ??
        EdgeInsets.zero;

    final effectiveDayButtonVariant =
        state.widget.dayButtonVariant ??
        theme.calendarTheme.dayButtonVariant ??
        ShadButtonVariant.ghost;

    final effectiveSelectedDayButtonVariant =
        state.widget.selectedDayButtonVariant ??
        theme.calendarTheme.selectedDayButtonVariant ??
        ShadButtonVariant.primary;

    final effectiveInsideRangeDayButtonVariant =
        state.widget.insideRangeDayButtonVariant ??
        theme.calendarTheme.insideRangeDayButtonVariant ??
        ShadButtonVariant.secondary;

    final effectiveDayButtonOutsideMonthVariant =
        state.widget.dayButtonOutsideMonthVariant ??
        theme.calendarTheme.dayButtonOutsideMonthVariant ??
        ShadButtonVariant.ghost;

    final effectiveSelectedDayButtonOusideMonthVariant =
        state.widget.selectedDayButtonOusideMonthVariant ??
        theme.calendarTheme.selectedDayButtonOusideMonthVariant ??
        ShadButtonVariant.secondary;

    final effectiveTodayButtonVariant =
        state.widget.todayButtonVariant ??
        theme.calendarTheme.todayButtonVariant ??
        ShadButtonVariant.secondary;

    final effectiveAllowDeselection =
        state.widget.allowDeselection ??
        theme.calendarTheme.allowDeselection ??
        false;

    final yearSelector = ShadSelect<int>(
      initialValue: state.currentMonth.year,
      groupId: state.widget.groupId,
      padding: effectiveYearSelectorPadding,
      decoration: ShadDecoration(
        secondaryFocusedBorder: ShadBorder.all(
          color: theme.colorScheme.ring.withValues(alpha: .5),
        ),
      ),
      minWidth: effectiveYearSelectorMinWidth,
      selectedOptionBuilder: (context, value) {
        return Text(
          effectiveDropdownFormatYear(
            DateTime(value, state.currentMonth.month),
          ),
        );
      },
      options: state.availableYears.map(
        (year) => ShadOption(
          value: year,
          child: Text(effectiveFormatYear(DateTime(year))),
        ),
      ),
      onChanged: (year) {
        if (year != null) {
          state.goToMonth(DateTime(year, state.currentMonth.month));
        }
      },
    );

    final monthSelector = ShadSelect<int>(
      initialValue: state.currentMonth.month,
      groupId: state.widget.groupId,
      decoration: ShadDecoration(
        secondaryFocusedBorder: ShadBorder.all(
          color: theme.colorScheme.ring.withValues(alpha: .5),
        ),
      ),
      padding: effectiveMonthSelectorPadding,
      minWidth: effectiveMonthSelectorMinWidth,
      selectedOptionBuilder: (context, value) {
        return Text(
          effectiveDropdownFormatMonth(
            DateTime(state.currentMonth.year, value),
          ),
        );
      },
      options: List.generate(
        12,
        (index) {
          final d = DateTime(state.currentMonth.year, index + 1);
          return ShadOption(
            value: index + 1,
            child: Text(effectiveFormatMonth(d)),
          );
        },
      ),
      onChanged: (month) {
        if (month != null) {
          state.goToMonth(DateTime(state.currentMonth.year, month));
        }
      },
    );

    final backButton = ValueListenableBuilder<bool>(
      valueListenable: state.backMonthButtonHovered,
      builder: (context, isHovered, _) {
        return Opacity(
          opacity: isHovered ? 1 : effectiveNavigationButtonDisabledOpacity,
          child: ShadIconButton.outline(
            width: effectiveNavigationButtonSize,
            height: effectiveNavigationButtonSize,
            padding: effectiveNavigationButtonPadding,
            enabled: !state.isPreviousMonthButtonDisabled,
            onHoverChange: (hovered) =>
                state.backMonthButtonHovered.value = hovered,
            icon: Icon(
              effectiveBackNavigationButtonSrc,
              size: effectiveNavigationButtonIconSize,
            ),
            onPressed: () => state.goToMonth(state.currentMonth.previousMonth),
          ),
        );
      },
    );

    final forwardButton = ValueListenableBuilder<bool>(
      valueListenable: state.forwardMonthButtonHovered,
      builder: (context, isHovered, _) {
        return Opacity(
          opacity: isHovered ? 1 : effectiveNavigationButtonDisabledOpacity,
          child: ShadIconButton.outline(
            width: effectiveNavigationButtonSize,
            height: effectiveNavigationButtonSize,
            padding: effectiveNavigationButtonPadding,
            enabled: !state.isNextMonthButtonDisabled,
            onHoverChange: (hovered) =>
                state.forwardMonthButtonHovered.value = hovered,
            onPressed: () => state.goToMonth(state.currentMonth.nextMonth),
            icon: Icon(
              effectiveForwardNavigationButtonSrc,
              size: effectiveNavigationButtonIconSize,
            ),
          ),
        );
      },
    );

    final columnsCount = state.effectiveShowWeekNumbers ? 8 : 7;
    return (
      backButton: backButton,
      columnsCount: columnsCount,
      effectiveAllowDeselection: effectiveAllowDeselection,
      effectiveCaptionLayout: effectiveCaptionLayout,
      effectiveCaptionLayoutGap: effectiveCaptionLayoutGap,
      effectiveDayButtonOutsideMonthOpacity:
          effectiveDayButtonOutsideMonthOpacity,
      effectiveDayButtonOutsideMonthTextStyle:
          effectiveDayButtonOutsideMonthTextStyle,
      effectiveDayButtonOutsideMonthVariant:
          effectiveDayButtonOutsideMonthVariant,
      effectiveDayButtonPadding: effectiveDayButtonPadding,
      effectiveDayButtonSize: effectiveDayButtonSize,
      effectiveDayButtonTextStyle: effectiveDayButtonTextStyle,
      effectiveDayButtonVariant: effectiveDayButtonVariant,
      effectiveDecoration: effectiveDecoration,
      effectiveFormatMonth: effectiveFormatMonth,
      effectiveFormatMonthYear: effectiveFormatMonthYear,
      effectiveFormatWeekday: effectiveFormatWeekday,
      effectiveFormatYear: effectiveFormatYear,
      effectiveGridCrossAxisSpacing: effectiveGridCrossAxisSpacing,
      effectiveGridMainAxisSpacing: effectiveGridMainAxisSpacing,
      effectiveHeaderHeight: effectiveHeaderHeight,
      effectiveHeaderPadding: effectiveHeaderPadding,
      effectiveHeaderTextStyle: effectiveHeaderTextStyle,
      effectiveHideNavigation: effectiveHideNavigation,
      effectiveInsideRangeDayButtonTextStyle:
          effectiveInsideRangeDayButtonTextStyle,
      effectiveInsideRangeDayButtonVariant:
          effectiveInsideRangeDayButtonVariant,
      effectiveMonthConstraints: effectiveMonthConstraints,
      effectiveRunSpacingBetweenMonths: effectiveRunSpacingBetweenMonths,
      effectiveSelectedDayButtonOusideMonthVariant:
          effectiveSelectedDayButtonOusideMonthVariant,
      effectiveSelectedDayButtonTextStyle: effectiveSelectedDayButtonTextStyle,
      effectiveSelectedDayButtonVariant: effectiveSelectedDayButtonVariant,
      effectiveSpacingBetweenMonths: effectiveSpacingBetweenMonths,
      effectiveTodayButtonVariant: effectiveTodayButtonVariant,
      effectiveWeekNumbersHeaderText: effectiveWeekNumbersHeaderText,
      effectiveWeekNumbersHeaderTextStyle: effectiveWeekNumbersHeaderTextStyle,
      effectiveWeekNumbersTextStyle: effectiveWeekNumbersTextStyle,
      effectiveWeekdaysPadding: effectiveWeekdaysPadding,
      effectiveWeekdaysTextAlign: effectiveWeekdaysTextAlign,
      effectiveWeekdaysTextStyle: effectiveWeekdaysTextStyle,
      forwardButton: forwardButton,
      models: models,
      monthSelector: monthSelector,
      theme: theme,
      yearSelector: yearSelector,
    );
  }
}
