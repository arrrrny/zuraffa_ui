part of '../calendar.dart';

mixin _ShadCalendarBuildTreeMixin on State<ShadCalendar> {
  Widget _buildTree(
    _ShadCalendarState state,
    _CalendarBuildData data,
    BuildContext context,
  ) {
    return ShadDecorator(
      decoration: data.effectiveDecoration,
      child: Wrap(
        spacing: data.effectiveSpacingBetweenMonths,
        runSpacing: data.effectiveRunSpacingBetweenMonths,
        children: data.models.mapIndexed((index, dateModel) {
          final isFirstMonth = index == 0;
          final isLastMonth = index == data.models.length - 1;

          final labelNavigation = Row(
            children: [
              if (isFirstMonth && !data.effectiveHideNavigation)
                data.backButton,
              Expanded(
                child: Center(
                  child: Text(
                    data.effectiveFormatMonthYear(dateModel.month),
                    style: data.effectiveHeaderTextStyle,
                  ),
                ),
              ),
              if (isLastMonth && !data.effectiveHideNavigation)
                data.forwardButton,
            ],
          );

          return ConstrainedBox(
            constraints: data.effectiveMonthConstraints,
            child: Column(
              children: [
                // month header and back/forward buttons
                Padding(
                  padding: data.effectiveHeaderPadding,
                  child: SizedBox(
                    height: data.effectiveHeaderHeight,
                    child:
                        !isFirstMonth &&
                            data.effectiveCaptionLayout !=
                                ShadCalendarCaptionLayout.label
                        ? Center(
                            child: Text(
                              data.effectiveFormatMonthYear(dateModel.month),
                              style: data.effectiveHeaderTextStyle,
                            ),
                          )
                        : switch (data.effectiveCaptionLayout) {
                            ShadCalendarCaptionLayout.label => labelNavigation,
                            ShadCalendarCaptionLayout.dropdown => Row(
                              children: [
                                if (!data.effectiveHideNavigation)
                                  data.backButton,
                                Expanded(
                                  child: Center(
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Flexible(child: data.monthSelector),
                                        SizedBox(
                                          width: data.effectiveCaptionLayoutGap,
                                        ),
                                        Flexible(child: data.yearSelector),
                                      ],
                                    ),
                                  ),
                                ),
                                if (!data.effectiveHideNavigation)
                                  data.forwardButton,
                              ],
                            ),
                            ShadCalendarCaptionLayout.dropdownMonths => Row(
                              children: [
                                if (!data.effectiveHideNavigation)
                                  data.backButton,
                                Expanded(
                                  child: Center(
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Flexible(child: data.monthSelector),
                                        SizedBox(
                                          width: data.effectiveCaptionLayoutGap,
                                        ),
                                        Text(
                                          data.effectiveFormatYear(
                                            dateModel.month,
                                          ),
                                          style: data.effectiveHeaderTextStyle,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                if (!data.effectiveHideNavigation)
                                  data.forwardButton,
                              ],
                            ),
                            ShadCalendarCaptionLayout.dropdownYears => Row(
                              children: [
                                if (!data.effectiveHideNavigation)
                                  data.backButton,
                                Expanded(
                                  child: Center(
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Flexible(child: data.yearSelector),
                                        SizedBox(
                                          width: data.effectiveCaptionLayoutGap,
                                        ),
                                        Text(
                                          data.effectiveFormatMonth(
                                            dateModel.month,
                                          ),
                                          style: data.effectiveHeaderTextStyle,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                if (!data.effectiveHideNavigation)
                                  data.forwardButton,
                              ],
                            ),
                          },
                  ),
                ),
                // week days
                Offstage(
                  offstage: state.effectiveHideWeekdayNames,
                  child: Padding(
                    padding: data.effectiveWeekdaysPadding,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(
                        data.columnsCount,
                        (index) {
                          if (state.effectiveShowWeekNumbers && index == 0) {
                            return Expanded(
                              child: Text(
                                data.effectiveWeekNumbersHeaderText,
                                style: data.effectiveWeekNumbersHeaderTextStyle,
                                textAlign: data.effectiveWeekdaysTextAlign,
                              ),
                            );
                          }
                          final date = dateModel.firstDateShown.addDays(
                            index - (state.effectiveShowWeekNumbers ? 1 : 0),
                          );
                          return Expanded(
                            child: Text(
                              data.effectiveFormatWeekday(date),
                              style: data.effectiveWeekdaysTextStyle,
                              textAlign: data.effectiveWeekdaysTextAlign,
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
                      mainAxisSpacing: data.effectiveGridMainAxisSpacing,
                      crossAxisSpacing: data.effectiveGridCrossAxisSpacing,
                      crossAxisCount: data.columnsCount,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: dateModel.dates.mapIndexed((index, date) {
                        if (date == null) return const SizedBox.shrink();
                        final selected = switch (state.widget.variant) {
                          ShadCalendarVariant.range => false,
                          ShadCalendarVariant.single ||
                          ShadCalendarVariant.multiple =>
                            state.selectedDays.any(
                              (selectedDate) => selectedDate.isSameDay(date),
                            ),
                        };

                        final isInRange = switch (state.widget.variant) {
                          ShadCalendarVariant.range =>
                            (state.startRange != null &&
                                    date.isSameDayOrGreatier(
                                      state.startRange!,
                                    )) &&
                                (state.endRange != null &&
                                    date.isSameDayOrLower(state.endRange!)),
                          ShadCalendarVariant.single ||
                          ShadCalendarVariant.multiple => false,
                        };

                        final isFirstDateInRange =
                            state.startRange != null &&
                            date.isSameDay(state.startRange!);
                        final isLastDateInRange =
                            state.endRange != null &&
                            date.isSameDay(state.endRange!);

                        final isToday = date.isSameDay(state.today);
                        final isInMonth = date.month == dateModel.month.month;
                        final textStyle = switch (state.widget.variant) {
                          ShadCalendarVariant.range => () {
                            if (isFirstDateInRange || isLastDateInRange) {
                              return data.effectiveSelectedDayButtonTextStyle;
                            }

                            if (isInRange) {
                              return data
                                  .effectiveInsideRangeDayButtonTextStyle;
                            }

                            return data.effectiveDayButtonTextStyle;
                          }(),
                          ShadCalendarVariant.single ||
                          ShadCalendarVariant.multiple =>
                            isInMonth
                                ? selected
                                      ? data.effectiveSelectedDayButtonTextStyle
                                      : data.effectiveDayButtonTextStyle
                                : data.effectiveDayButtonOutsideMonthTextStyle,
                        };

                        final outsideMonthVariant = selected
                            ? data.effectiveSelectedDayButtonOusideMonthVariant
                            : data.effectiveDayButtonOutsideMonthVariant;
                        final variant = switch (state.widget.variant) {
                          ShadCalendarVariant.range => () {
                            if (isFirstDateInRange || isLastDateInRange) {
                              return data.effectiveSelectedDayButtonVariant;
                            }
                            if (isInRange) {
                              return data.effectiveInsideRangeDayButtonVariant;
                            }
                            if (isToday) {
                              return data.effectiveTodayButtonVariant;
                            }
                            return data.effectiveDayButtonVariant;
                          }(),
                          ShadCalendarVariant.single ||
                          ShadCalendarVariant.multiple => switch (isInMonth) {
                            true =>
                              selected
                                  ? data.effectiveSelectedDayButtonVariant
                                  : isToday
                                  ? data.effectiveTodayButtonVariant
                                  : data.effectiveDayButtonVariant,
                            false => outsideMonthVariant,
                          },
                        };

                        if (state.effectiveShowWeekNumbers && index % 8 == 0) {
                          return Center(
                            child: Text(
                              date.weekNumber.toString(),
                              style: data.effectiveWeekNumbersTextStyle,
                            ),
                          );
                        }

                        final isFirstOfRow =
                            (index - (state.effectiveShowWeekNumbers ? 1 : 0)) %
                                7 ==
                            0;
                        final isLastOfRow =
                            (index - (state.effectiveShowWeekNumbers ? 1 : 0)) %
                                7 ==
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
                                                  topLeft:
                                                      data.theme.radius.topLeft,
                                                  bottomLeft: data
                                                      .theme
                                                      .radius
                                                      .bottomLeft,
                                                ),
                                              )
                                            : isLastOfRow
                                            ? ShadBorder(
                                                radius: BorderRadius.only(
                                                  topRight: data
                                                      .theme
                                                      .radius
                                                      .topRight,
                                                  bottomRight: data
                                                      .theme
                                                      .radius
                                                      .bottomRight,
                                                ),
                                              )
                                            : const ShadBorder(
                                                radius: BorderRadius.zero,
                                              )
                                      : null,
                                  secondaryFocusedBorder: ShadBorder.all(
                                    offset: 2,
                                    color: data.theme.colorScheme.ring
                                        .withValues(
                                          alpha: .5,
                                        ),
                                  ),
                                )
                                .merge(
                                  data.theme.calendarTheme.dayButtonDecoration,
                                )
                                .merge(state.widget.dayButtonDecoration);

                        return Center(
                          child: Opacity(
                            opacity: isInMonth
                                ? 1
                                : data.effectiveDayButtonOutsideMonthOpacity,
                            child: ShadButton.raw(
                              variant: variant,
                              width: data.effectiveDayButtonSize,
                              height: data.effectiveDayButtonSize,
                              decoration: effectiveDayButtonDecoration,
                              enabled: state.enabled(date),
                              padding: data.effectiveDayButtonPadding,
                              child: Text(
                                date.day.toString(),
                                style: textStyle,
                              ),
                              onPressed: () {
                                // ignore the operation if the min is reached
                                if (state.selectedDays.contains(date) &&
                                    state.widget.min != null &&
                                    state.selectedDays.length ==
                                        state.widget.min) {
                                  return;
                                }

                                if (state.widget.variant ==
                                    ShadCalendarVariant.single) {
                                  final selectedDate =
                                      state.selectedDays.firstOrNull;
                                  state.selectedDays.clear();
                                  if (data.effectiveAllowDeselection &&
                                      (selectedDate?.isSameDay(date) ??
                                          false)) {
                                    state.widget.onChanged?.call(null);

                                    return;
                                  }
                                }
                                final startRangeEquals =
                                    state.startRange?.isSameDay(date) ?? false;
                                final endDateEquals =
                                    state.endRange?.isSameDay(date) ?? false;

                                final singleDateSelectedInRange =
                                    (startRangeEquals &&
                                        state.endRange == null) ||
                                    (endDateEquals && state.startRange == null);

                                // Skip the operation on the range if a single
                                // date is selected and allowDeselection is
                                // false
                                if (state.widget.variant ==
                                    ShadCalendarVariant.range) {
                                  if (singleDateSelectedInRange &&
                                      !data.effectiveAllowDeselection) {
                                    return;
                                  }
                                }

                                setState(() {
                                  if (state.widget.variant ==
                                      ShadCalendarVariant.range) {
                                    // deselect the range
                                    if (singleDateSelectedInRange) {
                                      state.startRange = null;
                                    } else {
                                      // select the start range
                                      if (state.startRange == null) {
                                        state.startRange = date;
                                      } else {
                                        // update the start range
                                        if (isFirstDateInRange ||
                                            isLastDateInRange) {
                                          state.startRange = date;
                                          state.endRange = null;
                                        } else {
                                          // update the start/end range based on the date position
                                          if (date.isBefore(
                                            state.startRange!,
                                          )) {
                                            state.startRange = date;
                                          } else {
                                            state.endRange = date;
                                          }
                                        }
                                      }
                                    }
                                  } else {
                                    if (state.selectedDays.contains(date)) {
                                      state.selectedDays.remove(date);
                                    } else {
                                      state.selectedDays.add(date);
                                    }
                                  }
                                });

                                switch (state.widget.variant) {
                                  case ShadCalendarVariant.single:
                                    state.widget.onChanged?.call(date);
                                  case ShadCalendarVariant.multiple:
                                    state.widget.onMultipleChanged?.call(
                                      state.selectedDays.toList(),
                                    );
                                  case ShadCalendarVariant.range:
                                    state.widget.onRangeChanged?.call(
                                      ShadDateTimeRange(
                                        start: state.startRange,
                                        end: state.endRange,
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
