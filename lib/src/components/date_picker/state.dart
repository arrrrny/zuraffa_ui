part of '../date_picker.dart';

class _ShadDatePickerState extends State<ShadDatePicker> {
  late DateTime? selected = widget.selected;
  late ShadDateTimeRange? selectedRange = widget.selectedRange;
  final _groupId = UniqueKey();

  ShadPopoverController? _popoverController;

  ShadPopoverController get popoverController =>
      widget.popoverController ?? _popoverController!;

  @override
  void initState() {
    super.initState();
    if (widget.popoverController == null) {
      _popoverController = ShadPopoverController();
    }
  }

  @override
  void didUpdateWidget(covariant ShadDatePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected != oldWidget.selected) {
      selected = widget.selected;
    }
    if (widget.selectedRange != oldWidget.selectedRange) {
      selectedRange = widget.selectedRange;
    }
  }

  @override
  void dispose() {
    _popoverController?.dispose();
    super.dispose();
  }

  String defaultDateFormat(DateTime date, Locale locale) {
    final ordinalDay = date.getOrdinalDay();
    final month = intl.DateFormat(
      'MMMM',
      locale.toLanguageTag(),
    ).format(date); // October
    final year = intl.DateFormat(
      'y',
      locale.toLanguageTag(),
    ).format(date); // 2024
    return '$month $ordinalDay, $year'; // October 1st, 2024
  }

  String defaultDateRangeFormat(ShadDateTimeRange range, Locale locale) {
    if (range.start == null) return '';
    final buffer = StringBuffer();

    final start = intl.DateFormat.yMMMd(
      locale.toLanguageTag(),
    ).format(range.start!);
    buffer.write(start);

    if (range.end != null) {
      final end = intl.DateFormat.yMMMd(
        locale.toLanguageTag(),
      ).format(range.end!);
      buffer.write(' - $end');
    }

    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);

    final isSelected = switch (widget.variant) {
      ShadDatePickerVariant.single => selected != null,
      ShadDatePickerVariant.range =>
        selectedRange != null && selectedRange!.start != null,
    };

    final locale = Localizations.localeOf(context);

    final effectiveFormatDate =
        widget.formatDate ??
        theme.datePickerTheme.formatDate ??
        (date) => defaultDateFormat(date, locale);

    final effectiveFormatDateRange =
        widget.formatDateRange ??
        theme.datePickerTheme.formatDateRange ??
        (range) => defaultDateRangeFormat(range, locale);

    final effectiveAllowDeselection =
        widget.allowDeselection ??
        theme.datePickerTheme.allowDeselection ??
        true;
    final effectiveCalendarDecoration =
        widget.calendarDecoration ??
        theme.datePickerTheme.calendarDecoration ??
        ShadDecoration.none;

    final effectiveExpands =
        widget.expands ?? theme.datePickerTheme.expands ?? false;

    final effectiveGroupId = widget.groupId ?? _groupId;

    final effectiveButtonTextStyle =
        widget.buttonTextStyle ?? theme.datePickerTheme.buttonTextStyle;

    final defaultIcon = Icon(
      widget.iconData ?? theme.datePickerTheme.iconData ?? LucideIcons.calendar,
    );
    final effectiveLeading = widget.trailing == null || widget.leading != null
        ? IconTheme.merge(
            data: IconThemeData(
              size: 16,
              color: isSelected
                  ? theme.colorScheme.foreground
                  : theme.colorScheme.mutedForeground,
            ),
            child: widget.leading ?? defaultIcon,
          )
        : null;
    final effectiveTrailing = widget.trailing != null
        ? IconTheme.merge(
            data: IconThemeData(
              size: 16,
              color: isSelected
                  ? theme.colorScheme.foreground
                  : theme.colorScheme.mutedForeground,
            ),
            child: widget.trailing!,
          )
        : null;

    return ShadPopover(
      controller: popoverController,
      groupId: effectiveGroupId,
      padding: widget.popoverPadding ?? theme.datePickerTheme.popoverPadding,
      focusNode: widget.focusNode,
      closeOnTapOutside: widget.closeOnTapOutside,
      anchor: widget.anchor ?? theme.datePickerTheme.anchor,
      effects: widget.effects ?? theme.datePickerTheme.effects,
      shadows: widget.shadows ?? theme.datePickerTheme.shadows,
      decoration:
          widget.popoverDecoration ?? theme.datePickerTheme.popoverDecoration,
      filter: widget.filter ?? theme.datePickerTheme.filter,
      areaGroupId: widget.areaGroupId,
      useSameGroupIdForChild: widget.useSameGroupIdForChild,
      reverseDuration:
          widget.popoverReverseDuration ??
          theme.datePickerTheme.popoverReverseDuration,
      popover: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.header != null) widget.header!,
            ShadCalendar.raw(
              variant: switch (widget.variant) {
                ShadDatePickerVariant.single => ShadCalendarVariant.single,
                ShadDatePickerVariant.range => ShadCalendarVariant.range,
              },
              selected: selected,
              groupId: effectiveGroupId,
              selectedRange: selectedRange,
              allowDeselection: effectiveAllowDeselection,
              showOutsideDays:
                  widget.showOutsideDays ??
                  theme.datePickerTheme.showOutsideDays,
              decoration: effectiveCalendarDecoration,
              initialMonth: widget.initialMonth,
              formatMonthYear:
                  widget.formatMonthYear ??
                  theme.datePickerTheme.formatMonthYear,
              formatMonth:
                  widget.formatMonth ?? theme.datePickerTheme.formatMonth,
              formatYear: widget.formatYear ?? theme.datePickerTheme.formatYear,
              formatWeekday:
                  widget.formatWeekday ?? theme.datePickerTheme.formatWeekday,
              showWeekNumbers:
                  widget.showWeekNumbers ??
                  theme.datePickerTheme.showWeekNumbers,
              weekStartsOn:
                  widget.weekStartsOn ?? theme.datePickerTheme.weekStartsOn,
              fixedWeeks: widget.fixedWeeks ?? theme.datePickerTheme.fixedWeeks,
              hideWeekdayNames:
                  widget.hideWeekdayNames ??
                  theme.datePickerTheme.hideWeekdayNames,
              numberOfMonths: widget.numberOfMonths,
              fromMonth: widget.fromMonth,
              toMonth: widget.toMonth,
              onMonthChanged: widget.onMonthChanged,
              reverseMonths: widget.reverseMonths,
              min: widget.min,
              max: widget.max,
              selectableDayPredicate: widget.selectableDayPredicate,
              captionLayout:
                  widget.captionLayout ?? theme.datePickerTheme.captionLayout,
              hideNavigation:
                  widget.hideNavigation ?? theme.datePickerTheme.hideNavigation,
              yearSelectorMinWidth:
                  widget.yearSelectorMinWidth ??
                  theme.datePickerTheme.yearSelectorMinWidth,
              monthSelectorMinWidth:
                  widget.monthSelectorMinWidth ??
                  theme.datePickerTheme.monthSelectorMinWidth,
              yearSelectorPadding:
                  widget.yearSelectorPadding ??
                  theme.datePickerTheme.yearSelectorPadding,
              monthSelectorPadding:
                  widget.monthSelectorPadding ??
                  theme.datePickerTheme.monthSelectorPadding,
              navigationButtonSize:
                  widget.navigationButtonSize ??
                  theme.datePickerTheme.navigationButtonSize,
              navigationButtonIconSize:
                  widget.navigationButtonIconSize ??
                  theme.datePickerTheme.navigationButtonIconSize,
              backNavigationButtonIconData:
                  widget.backNavigationButtonIconData ??
                  theme.datePickerTheme.backNavigationButtonIconData,
              forwardNavigationButtonIconData:
                  widget.forwardNavigationButtonIconData ??
                  theme.datePickerTheme.forwardNavigationButtonIconData,
              navigationButtonPadding:
                  widget.navigationButtonPadding ??
                  theme.datePickerTheme.navigationButtonPadding,
              navigationButtonDisabledOpacity:
                  widget.navigationButtonDisabledOpacity ??
                  theme.datePickerTheme.navigationButtonDisabledOpacity,
              spacingBetweenMonths:
                  widget.spacingBetweenMonths ??
                  theme.datePickerTheme.spacingBetweenMonths,
              runSpacingBetweenMonths:
                  widget.runSpacingBetweenMonths ??
                  theme.datePickerTheme.runSpacingBetweenMonths,
              monthConstraints:
                  widget.monthConstraints ??
                  theme.datePickerTheme.monthConstraints,
              headerHeight:
                  widget.calendarHeaderHeight ??
                  theme.datePickerTheme.calendarHeaderHeight,
              headerPadding:
                  widget.calendarHeaderPadding ??
                  theme.datePickerTheme.calendarHeaderPadding,
              captionLayoutGap:
                  widget.captionLayoutGap ??
                  theme.datePickerTheme.captionLayoutGap,
              headerTextStyle:
                  widget.calendarHeaderTextStyle ??
                  theme.datePickerTheme.calendarHeaderTextStyle,
              weekdaysPadding:
                  widget.weekdaysPadding ??
                  theme.datePickerTheme.weekdaysPadding,
              weekdaysTextStyle:
                  widget.weekdaysTextStyle ??
                  theme.datePickerTheme.weekdaysTextStyle,
              weekdaysTextAlign:
                  widget.weekdaysTextAlign ??
                  theme.datePickerTheme.weekdaysTextAlign,
              weekNumbersHeaderText:
                  widget.weekNumbersHeaderText ??
                  theme.datePickerTheme.weekNumbersHeaderText,
              weekNumbersTextStyle:
                  widget.weekNumbersTextStyle ??
                  theme.datePickerTheme.weekNumbersTextStyle,
              weekNumbersTextAlign:
                  widget.weekNumbersTextAlign ??
                  theme.datePickerTheme.weekNumbersTextAlign,
              weekNumbersHeaderTextStyle:
                  widget.weekNumbersHeaderTextStyle ??
                  theme.datePickerTheme.weekNumbersHeaderTextStyle,
              dayButtonSize:
                  widget.dayButtonSize ?? theme.datePickerTheme.dayButtonSize,
              dayButtonOutsideMonthOpacity:
                  widget.dayButtonOutsideMonthOpacity ??
                  theme.datePickerTheme.dayButtonOutsideMonthOpacity,
              dayButtonPadding:
                  widget.dayButtonPadding ??
                  theme.datePickerTheme.dayButtonPadding,
              dayButtonDecoration:
                  widget.dayButtonDecoration ??
                  theme.datePickerTheme.dayButtonDecoration,
              dayButtonTextStyle:
                  widget.dayButtonTextStyle ??
                  theme.datePickerTheme.dayButtonTextStyle,
              dayButtonVariant:
                  widget.dayButtonVariant ??
                  theme.datePickerTheme.dayButtonVariant,
              dayButtonOutsideMonthVariant:
                  widget.dayButtonOutsideMonthVariant ??
                  theme.datePickerTheme.dayButtonOutsideMonthVariant,
              dayButtonOutsideMonthTextStyle:
                  widget.dayButtonOutsideMonthTextStyle ??
                  theme.datePickerTheme.dayButtonOutsideMonthTextStyle,
              selectedDayButtonVariant:
                  widget.selectedDayButtonVariant ??
                  theme.datePickerTheme.selectedDayButtonVariant,
              selectedDayButtonTextStyle:
                  widget.selectedDayButtonTextStyle ??
                  theme.datePickerTheme.selectedDayButtonTextStyle,
              selectedDayButtonOusideMonthVariant:
                  widget.selectedDayButtonOusideMonthVariant ??
                  theme.datePickerTheme.selectedDayButtonOusideMonthVariant,
              insideRangeDayButtonVariant:
                  widget.insideRangeDayButtonVariant ??
                  theme.datePickerTheme.insideRangeDayButtonVariant,
              insideRangeDayButtonTextStyle:
                  widget.insideRangeDayButtonTextStyle ??
                  theme.datePickerTheme.insideRangeDayButtonTextStyle,
              todayButtonVariant:
                  widget.todayButtonVariant ??
                  theme.datePickerTheme.todayButtonVariant,
              gridMainAxisSpacing:
                  widget.gridMainAxisSpacing ??
                  theme.datePickerTheme.gridMainAxisSpacing,
              gridCrossAxisSpacing:
                  widget.gridCrossAxisSpacing ??
                  theme.datePickerTheme.gridCrossAxisSpacing,
              onChanged: (selected) {
                setState(() => this.selected = selected);
                if (true == widget.closeOnSelection) {
                  popoverController.hide();
                }
                widget.onChanged?.call(selected);
              },
              onRangeChanged: (range) {
                setState(() => selectedRange = range);
                if (true == widget.closeOnSelection &&
                    range?.start != null &&
                    range?.end != null) {
                  popoverController.hide();
                }
                widget.onRangeChanged?.call(range);
              },
              multipleSelected: widget.multipleSelected,
            ),
            if (widget.footer != null) widget.footer!,
          ],
        );
      },
      child: ShadButton.raw(
        decoration:
            widget.buttonDecoration ?? theme.datePickerTheme.buttonDecoration,
        variant:
            widget.buttonVariant ??
            theme.datePickerTheme.buttonVariant ??
            ShadButtonVariant.outline,
        width: widget.width ?? theme.datePickerTheme.width ?? 276,
        mainAxisAlignment:
            widget.mainAxisAlignment ??
            theme.datePickerTheme.mainAxisAlignment ??
            MainAxisAlignment.start,
        leading: effectiveLeading,
        trailing: effectiveTrailing,
        onPressed:
            widget.onPressed ??
            () {
              popoverController.toggle();
            },
        onLongPress: widget.onLongPress,
        onTapUp: widget.onTapUp,
        onTapDown: widget.onTapDown,
        onTapCancel: widget.onTapCancel,
        onDoubleTap: widget.onDoubleTap,
        onHoverChange: widget.onHoverChange,
        onSecondaryTapDown: widget.onSecondaryTapDown,
        onLongPressUp: widget.onLongPressUp,
        onLongPressDown: widget.onLongPressDown,
        onLongPressEnd: widget.onLongPressEnd,
        onLongPressStart: widget.onLongPressStart,
        onLongPressCancel: widget.onLongPressCancel,
        onDoubleTapDown: widget.onDoubleTapDown,
        onFocusChange: widget.onFocusChange,
        onSecondaryTapUp: widget.onSecondaryTapUp,
        onSecondaryTapCancel: widget.onSecondaryTapCancel,
        onDoubleTapCancel: widget.onDoubleTapCancel,
        cursor: widget.cursor ?? theme.datePickerTheme.cursor,
        height: widget.height ?? theme.datePickerTheme.height,
        padding: widget.buttonPadding ?? theme.datePickerTheme.buttonPadding,
        backgroundColor:
            widget.backgroundColor ?? theme.datePickerTheme.backgroundColor,
        hoverBackgroundColor:
            widget.hoverBackgroundColor ??
            theme.datePickerTheme.hoverBackgroundColor,
        foregroundColor:
            widget.foregroundColor ?? theme.datePickerTheme.foregroundColor,
        hoverForegroundColor:
            widget.hoverForegroundColor ??
            theme.datePickerTheme.hoverForegroundColor,
        autofocus: widget.autofocus,
        focusNode: widget.buttonFocusNode,
        pressedBackgroundColor:
            widget.pressedBackgroundColor ??
            theme.datePickerTheme.pressedBackgroundColor,
        pressedForegroundColor:
            widget.pressedForegroundColor ??
            theme.datePickerTheme.pressedForegroundColor,
        shadows: widget.buttonShadows ?? theme.datePickerTheme.buttonShadows,
        gradient: widget.gradient ?? theme.datePickerTheme.gradient,
        textDecoration:
            widget.textDecoration ?? theme.datePickerTheme.textDecoration,
        hoverTextDecoration:
            widget.hoverTextDecoration ??
            theme.datePickerTheme.hoverTextDecoration,
        enabled: widget.enabled,
        gap: widget.gap ?? theme.datePickerTheme.gap,
        crossAxisAlignment:
            widget.crossAxisAlignment ??
            theme.datePickerTheme.crossAxisAlignment,
        longPressDuration:
            widget.longPressDuration ?? theme.datePickerTheme.longPressDuration,
        statesController: widget.statesController,
        hoverStrategies:
            widget.hoverStrategies ?? theme.datePickerTheme.hoverStrategies,
        textDirection: widget.textDirection,
        expands: effectiveExpands,
        textStyle: effectiveButtonTextStyle,
        child:
            widget.buttonChild ??
            (isSelected
                ? Text(
                    switch (widget.variant) {
                      ShadDatePickerVariant.single => effectiveFormatDate(
                        selected!,
                      ),
                      ShadDatePickerVariant.range => effectiveFormatDateRange(
                        selectedRange!,
                      ),
                    },
                    style: effectiveButtonTextStyle,
                  )
                : DefaultTextStyle(
                    style: theme.textTheme.muted.fallback(
                      color: theme.colorScheme.mutedForeground,
                    ),
                    child:
                        widget.placeholder ??
                        Text(
                          ShadLocalizations.of(context).datePicker.selectDate,
                        ),
                  )),
      ),
    );
  }
}
