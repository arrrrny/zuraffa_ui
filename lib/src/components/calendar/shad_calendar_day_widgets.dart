part of '../calendar.dart';

mixin _ShadCalendarDayWidgets on _ShadCalendarStateHelpers {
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
