part of '../calendar.dart';

/// Builds one month column: the caption (label or month/year dropdowns with
/// the back/forward buttons), the weekday header, and the day grid — the
/// per-day selection logic (range start/end, multi/single toggle, min/max
/// guards, and the range/single/multiple callbacks) lives here. A top-level
/// function so `_CalendarBuild.build` can call it without a sibling-mixin
/// cycle; it takes the state explicitly and reads the resolved options from
/// [o].
Widget _buildMonthColumn(
  _ShadCalendarStateBase state,
  BuildContext context,
  int index,
  ShadCalendarModel dateModel,
  _CalendarOptions o,
  Widget yearSelector,
  Widget monthSelector,
  Widget backButton,
  Widget forwardButton,
  void Function(VoidCallback) rebuild,
) {
  final isFirstMonth = index == 0;
  final isLastMonth = index == o.models.length - 1;
  final columnsCount = state.effectiveShowWeekNumbers ? 8 : 7;

  final labelNavigation = Row(
    children: [
      if (isFirstMonth && !o.effectiveHideNavigation) backButton,
      Expanded(
        child: Center(
          child: Text(
            o.effectiveFormatMonthYear(dateModel.month),
            style: o.effectiveHeaderTextStyle,
          ),
        ),
      ),
      if (isLastMonth && !o.effectiveHideNavigation) forwardButton,
    ],
  );

  return ConstrainedBox(
    constraints: o.effectiveMonthConstraints,
    child: Column(
      children: [
        Padding(
          padding: o.effectiveHeaderPadding,
          child: SizedBox(
            height: o.effectiveHeaderHeight,
            child:
                !isFirstMonth &&
                    o.effectiveCaptionLayout != ShadCalendarCaptionLayout.label
                ? Center(
                    child: Text(
                      o.effectiveFormatMonthYear(dateModel.month),
                      style: o.effectiveHeaderTextStyle,
                    ),
                  )
                : switch (o.effectiveCaptionLayout) {
                    ShadCalendarCaptionLayout.label => labelNavigation,
                    ShadCalendarCaptionLayout.dropdown => Row(
                      children: [
                        if (!o.effectiveHideNavigation) backButton,
                        Expanded(
                          child: Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(child: monthSelector),
                                SizedBox(
                                  width: o.effectiveCaptionLayoutGap,
                                ),
                                Flexible(child: yearSelector),
                              ],
                            ),
                          ),
                        ),
                        if (!o.effectiveHideNavigation) forwardButton,
                      ],
                    ),
                    ShadCalendarCaptionLayout.dropdownMonths => Row(
                      children: [
                        if (!o.effectiveHideNavigation) backButton,
                        Expanded(
                          child: Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(child: monthSelector),
                                SizedBox(
                                  width: o.effectiveCaptionLayoutGap,
                                ),
                                Text(
                                  o.effectiveFormatYear(dateModel.month),
                                  style: o.effectiveHeaderTextStyle,
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (!o.effectiveHideNavigation) forwardButton,
                      ],
                    ),
                    ShadCalendarCaptionLayout.dropdownYears => Row(
                      children: [
                        if (!o.effectiveHideNavigation) backButton,
                        Expanded(
                          child: Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(child: yearSelector),
                                SizedBox(
                                  width: o.effectiveCaptionLayoutGap,
                                ),
                                Text(
                                  o.effectiveFormatMonth(dateModel.month),
                                  style: o.effectiveHeaderTextStyle,
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (!o.effectiveHideNavigation) forwardButton,
                      ],
                    ),
                  },
          ),
        ),
        // week days
        Offstage(
          offstage: state.effectiveHideWeekdayNames,
          child: Padding(
            padding: o.effectiveWeekdaysPadding,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(
                columnsCount,
                (index) {
                  if (state.effectiveShowWeekNumbers && index == 0) {
                    return Expanded(
                      child: Text(
                        o.effectiveWeekNumbersHeaderText,
                        style: o.effectiveWeekNumbersHeaderTextStyle,
                        textAlign: o.effectiveWeekdaysTextAlign,
                      ),
                    );
                  }
                  final date = dateModel.firstDateShown.addDays(
                    index - (state.effectiveShowWeekNumbers ? 1 : 0),
                  );
                  return Expanded(
                    child: Text(
                      o.effectiveFormatWeekday(date),
                      style: o.effectiveWeekdaysTextStyle,
                      textAlign: o.effectiveWeekdaysTextAlign,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        Actions(
          actions: {
            DirectionalFocusAction: CallbackAction<DirectionalFocusIntent>(
              onInvoke: (intent) {
                FocusScope.of(context).focusInDirection(intent.direction);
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
              LogicalKeySet(LogicalKeyboardKey.arrowRight):
                  const DirectionalFocusIntent(TraversalDirection.right),
            },
            child: GridView.count(
              mainAxisSpacing: o.effectiveGridMainAxisSpacing,
              crossAxisSpacing: o.effectiveGridCrossAxisSpacing,
              crossAxisCount: columnsCount,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: dateModel.dates.mapIndexed((index, date) {
                if (date == null) return const SizedBox.shrink();
                final selected = switch (state.widget.variant) {
                  ShadCalendarVariant.range => false,
                  ShadCalendarVariant.single ||
                  ShadCalendarVariant.multiple => state.selectedDays.any(
                    (selectedDate) => selectedDate.isSameDay(date),
                  ),
                };

                final isInRange = switch (state.widget.variant) {
                  ShadCalendarVariant.range =>
                    (state.startRange != null &&
                            date.isSameDayOrGreatier(state.startRange!)) &&
                        (state.endRange != null &&
                            date.isSameDayOrLower(state.endRange!)),
                  ShadCalendarVariant.single ||
                  ShadCalendarVariant.multiple => false,
                };

                final isFirstDateInRange =
                    state.startRange != null &&
                    date.isSameDay(state.startRange!);
                final isLastDateInRange =
                    state.endRange != null && date.isSameDay(state.endRange!);

                final isToday = date.isSameDay(state.today);
                final isInMonth = date.month == dateModel.month.month;
                final textStyle = switch (state.widget.variant) {
                  ShadCalendarVariant.range => () {
                    if (isFirstDateInRange || isLastDateInRange) {
                      return o.effectiveSelectedDayButtonTextStyle;
                    }

                    if (isInRange) {
                      return o.effectiveInsideRangeDayButtonTextStyle;
                    }

                    return o.effectiveDayButtonTextStyle;
                  }(),
                  ShadCalendarVariant.single || ShadCalendarVariant.multiple =>
                    isInMonth
                        ? selected
                              ? o.effectiveSelectedDayButtonTextStyle
                              : o.effectiveDayButtonTextStyle
                        : o.effectiveDayButtonOutsideMonthTextStyle,
                };

                final variant = switch (state.widget.variant) {
                  ShadCalendarVariant.range => () {
                    if (isFirstDateInRange || isLastDateInRange) {
                      return o.effectiveSelectedDayButtonVariant;
                    }
                    if (isInRange) {
                      return o.effectiveInsideRangeDayButtonVariant;
                    }
                    if (isToday) return o.effectiveTodayButtonVariant;
                    return o.effectiveDayButtonVariant;
                  }(),
                  ShadCalendarVariant.single ||
                  ShadCalendarVariant.multiple => switch (isInMonth) {
                    true =>
                      selected
                          ? o.effectiveSelectedDayButtonVariant
                          : isToday
                          ? o.effectiveTodayButtonVariant
                          : o.effectiveDayButtonVariant,
                    false =>
                      selected
                          ? o.effectiveSelectedDayButtonOusideMonthVariant
                          : o.effectiveDayButtonOutsideMonthVariant,
                  },
                };

                if (state.effectiveShowWeekNumbers && index % 8 == 0) {
                  return Center(
                    child: Text(
                      date.weekNumber.toString(),
                      style: o.effectiveWeekNumbersTextStyle,
                    ),
                  );
                }

                final isFirstOfRow =
                    (index - (state.effectiveShowWeekNumbers ? 1 : 0)) % 7 == 0;
                final isLastOfRow =
                    (index - (state.effectiveShowWeekNumbers ? 1 : 0)) % 7 == 6;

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
                                          topLeft: o.theme.radius.topLeft,
                                          bottomLeft: o.theme.radius.bottomLeft,
                                        ),
                                      )
                                    : isLastOfRow
                                    ? ShadBorder(
                                        radius: BorderRadius.only(
                                          topRight: o.theme.radius.topRight,
                                          bottomRight:
                                              o.theme.radius.bottomRight,
                                        ),
                                      )
                                    : const ShadBorder(
                                        radius: BorderRadius.zero,
                                      )
                              : null,
                          secondaryFocusedBorder: ShadBorder.all(
                            offset: 2,
                            color: o.theme.colorScheme.ring.withValues(
                              alpha: .5,
                            ),
                          ),
                        )
                        .merge(o.theme.calendarTheme.dayButtonDecoration)
                        .merge(state.widget.dayButtonDecoration);

                return Center(
                  child: Opacity(
                    opacity: isInMonth
                        ? 1
                        : o.effectiveDayButtonOutsideMonthOpacity,
                    child: ShadButton.raw(
                      variant: variant,
                      width: o.effectiveDayButtonSize,
                      height: o.effectiveDayButtonSize,
                      decoration: effectiveDayButtonDecoration,
                      enabled: state.enabled(date),
                      padding: o.effectiveDayButtonPadding,
                      child: Text(
                        date.day.toString(),
                        style: textStyle,
                      ),
                      onPressed: () {
                        // ignore the operation if the min is reached
                        if (state.selectedDays.contains(date) &&
                            state.widget.min != null &&
                            state.selectedDays.length == state.widget.min) {
                          return;
                        }

                        if (state.widget.variant ==
                            ShadCalendarVariant.single) {
                          final selectedDate = state.selectedDays.firstOrNull;
                          state.selectedDays.clear();
                          if (o.effectiveAllowDeselection &&
                              (selectedDate?.isSameDay(date) ?? false)) {
                            state.widget.onChanged?.call(null);

                            return;
                          }
                        }
                        final startRangeEquals =
                            state.startRange?.isSameDay(date) ?? false;
                        final endDateEquals =
                            state.endRange?.isSameDay(date) ?? false;

                        final singleDateSelectedInRange =
                            (startRangeEquals && state.endRange == null) ||
                            (endDateEquals && state.startRange == null);

                        // Skip the operation on the range if a single
                        // date is selected and allowDeselection is false
                        if (state.widget.variant == ShadCalendarVariant.range) {
                          if (singleDateSelectedInRange &&
                              !o.effectiveAllowDeselection) {
                            return;
                          }
                        }

                        rebuild(() {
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
                                if (isFirstDateInRange || isLastDateInRange) {
                                  state.startRange = date;
                                  state.endRange = null;
                                } else {
                                  // update the start/end range based on the date position
                                  if (date.isBefore(state.startRange!)) {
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
}
