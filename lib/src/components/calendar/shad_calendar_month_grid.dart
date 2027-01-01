part of '../calendar.dart';

mixin _ShadCalendarMonthGrid
    on _ShadCalendarStateHelpers, _ShadCalendarDayWidgets {
  Widget _buildMonthGrid({
    required BuildContext context,
    required List<ShadCalendarModel> models,
    required ShadThemeData theme,
    required ShadDecoration effectiveDecoration,
    required double effectiveSpacingBetweenMonths,
    required double effectiveRunSpacingBetweenMonths,
    required bool effectiveHideNavigation,
    required String Function(DateTime) effectiveFormatMonthYear,
    required TextStyle effectiveHeaderTextStyle,
    required BoxConstraints effectiveMonthConstraints,
    required EdgeInsetsGeometry effectiveHeaderPadding,
    required double effectiveHeaderHeight,
    required ShadCalendarCaptionLayout effectiveCaptionLayout,
    required double effectiveCaptionLayoutGap,
    required Widget backButton,
    required Widget forwardButton,
    required Widget monthSelector,
    required Widget yearSelector,
    required String Function(DateTime) effectiveFormatYear,
    required String Function(DateTime) effectiveFormatMonth,
    required bool effectiveHideWeekdayNames,
    required EdgeInsetsGeometry effectiveWeekdaysPadding,
    required int columnsCount,
    required bool effectiveShowWeekNumbers,
    required String effectiveWeekNumbersHeaderText,
    required TextStyle effectiveWeekNumbersHeaderTextStyle,
    required TextAlign effectiveWeekdaysTextAlign,
    required String Function(DateTime) effectiveFormatWeekday,
    required TextStyle effectiveWeekdaysTextStyle,
    required double effectiveGridMainAxisSpacing,
    required double effectiveGridCrossAxisSpacing,
    required bool effectiveAllowDeselection,
    required double effectiveDayButtonOutsideMonthOpacity,
    required TextStyle effectiveDayButtonOutsideMonthTextStyle,
    required ShadButtonVariant effectiveDayButtonOutsideMonthVariant,
    required EdgeInsetsGeometry effectiveDayButtonPadding,
    required double effectiveDayButtonSize,
    required TextStyle effectiveDayButtonTextStyle,
    required ShadButtonVariant effectiveDayButtonVariant,
    required TextStyle effectiveInsideRangeDayButtonTextStyle,
    required ShadButtonVariant effectiveInsideRangeDayButtonVariant,
    required TextStyle effectiveSelectedDayButtonTextStyle,
    required ShadButtonVariant effectiveSelectedDayButtonOusideMonthVariant,
    required ShadButtonVariant effectiveSelectedDayButtonVariant,
    required ShadButtonVariant effectiveTodayButtonVariant,
    required TextStyle effectiveWeekNumbersTextStyle,
  }) {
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
