part of '../default_theme_no_secondary_border_variant.dart';

// Hover, tabs, context menu, calendar, pickers, OTP, menubar, sonner themes.

ShadHoverStrategies _hoverStrategies() {
  return const ShadHoverStrategies(
    hover: {
      ShadHoverStrategy.onTapDown,
      ShadHoverStrategy.onLongPressDown,
      ShadHoverStrategy.onLongPressStart,
    },
    unhover: {
      ShadHoverStrategy.onTapUp,
      ShadHoverStrategy.onTapOutside,
      ShadHoverStrategy.onTapCancel,
      ShadHoverStrategy.onLongPressUp,
      ShadHoverStrategy.onLongPressEnd,
      ShadHoverStrategy.onLongPressCancel,
    },
    longPressDuration: kLongPressTimeout,
  );
}

ShadTabsTheme _tabsTheme(ShadColorScheme colorScheme, BorderRadius radius) {
  return ShadTabsTheme(
    dragStartBehavior: DragStartBehavior.start,
    padding: const EdgeInsets.all(4),
    decoration: ShadDecoration(
      color: colorScheme.muted,
      border: ShadBorder.all(radius: radius, width: 0),
    ),
    tabDecoration: ShadDecoration(
      border: ShadBorder.all(
        radius: const BorderRadius.all(Radius.circular(4)),
        width: 0,
      ),
      focusedBorder: ShadBorder.all(
        radius: const BorderRadius.all(Radius.circular(4)),
      ),
    ),
    gap: 8,
    expandContent: false,
    tabBackgroundColor: const Color(0x00000000),
    tabSelectedBackgroundColor: colorScheme.background,
    tabHoverBackgroundColor: const Color(0x00000000),
    tabSelectedHoverBackgroundColor: colorScheme.background,
    tabPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    tabForegroundColor: colorScheme.foreground,
    tabSelectedForegroundColor: colorScheme.foreground,
    tabSelectedShadows: ShadShadows.sm,
  );
}

ShadTextTheme _textTheme(ShadTextTheme effectiveTextTheme) {
  return effectiveTextTheme;
}

ShadContextMenuTheme _contextMenuTheme(
  ShadColorScheme colorScheme,
  ShadTextTheme effectiveTextTheme,
) => ShadContextMenuTheme(
  constraints: const BoxConstraints(minWidth: 128),
  padding: const EdgeInsets.symmetric(vertical: 4),
  itemPadding: const EdgeInsets.symmetric(horizontal: 4),
  leadingPadding: const EdgeInsetsDirectional.only(end: 8),
  trailingPadding: const EdgeInsetsDirectional.only(start: 8),
  showDelay: const Duration(milliseconds: 100),
  height: 32,
  buttonVariant: ShadButtonVariant.ghost,
  itemDecoration: ShadDecoration(
    focusedBorder: _decorationTheme(colorScheme, effectiveTextTheme).border,
  ),
  textStyle: effectiveTextTheme.small.copyWith(fontWeight: FontWeight.normal),
  trailingTextStyle: effectiveTextTheme.muted.copyWith(
    fontSize: 12,
    height: 1,
  ),
  selectedBackgroundColor: colorScheme.accent,
);

ShadCalendarTheme _calendarTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) => ShadCalendarTheme(
  hideNavigation: false,
  yearSelectorMinWidth: 100,
  monthSelectorMinWidth: 130,
  yearSelectorPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
  monthSelectorPadding: const EdgeInsets.symmetric(
    horizontal: 8,
    vertical: 4,
  ),
  navigationButtonSize: 28,
  navigationButtonIconSize: 16,
  backNavigationButtonIconData: LucideIcons.chevronLeft,
  forwardNavigationButtonIconData: LucideIcons.chevronRight,
  navigationButtonPadding: EdgeInsets.zero,
  navigationButtonDisabledOpacity: .5,
  decoration: ShadDecoration(
    border: ShadBorder.all(
      radius: radius,
      padding: const EdgeInsets.all(12),
      color: colorScheme.border,
      width: 1,
    ),
  ),
  spacingBetweenMonths: 16,
  runSpacingBetweenMonths: 16,
  headerHeight: 38,
  headerPadding: const EdgeInsets.only(bottom: 16),
  captionLayoutGap: 8,
  headerTextStyle: effectiveTextTheme.small,
  weekdaysPadding: const EdgeInsets.only(bottom: 8),
  weekNumbersHeaderText: '#',
  weekNumbersHeaderTextStyle: _textTheme(
    effectiveTextTheme,
  ).muted.copyWith(fontSize: 12.8),
  weekNumbersTextStyle: _textTheme(
    effectiveTextTheme,
  ).muted.copyWith(fontSize: 12.8),
  dayButtonSize: 36,
  dayButtonOutsideMonthOpacity: .5,
  dayButtonPadding: EdgeInsets.zero,
  selectedDayButtonTextStyle: _textTheme(effectiveTextTheme).small.copyWith(
    fontWeight: FontWeight.normal,
    color: colorScheme.primaryForeground,
  ),
  insideRangeDayButtonTextStyle: _textTheme(effectiveTextTheme).small.copyWith(
    color: colorScheme.foreground,
  ),
  dayButtonTextStyle: _textTheme(effectiveTextTheme).small.copyWith(
    fontWeight: FontWeight.normal,
    color: colorScheme.foreground,
  ),
  dayButtonOutsideMonthVariant: ShadButtonVariant.ghost,
  dayButtonOutsideMonthTextStyle: _textTheme(effectiveTextTheme).muted,
  dayButtonVariant: ShadButtonVariant.ghost,
  todayButtonVariant: ShadButtonVariant.secondary,
  selectedDayButtonVariant: ShadButtonVariant.primary,
  selectedDayButtonOusideMonthVariant: ShadButtonVariant.secondary,
  insideRangeDayButtonVariant: ShadButtonVariant.secondary,
  weekdaysTextStyle: _textTheme(
    effectiveTextTheme,
  ).muted.copyWith(fontSize: 12.8),
  weekdaysTextAlign: TextAlign.center,
  gridMainAxisSpacing: 8,
  gridCrossAxisSpacing: 0,
  hideWeekdayNames: false,
  showOutsideDays: true,
  showWeekNumbers: false,
  weekStartsOn: 1,
  fixedWeeks: false,
  allowDeselection: false,
);

ShadDatePickerTheme _datePickerTheme() {
  return const ShadDatePickerTheme(
    calendarDecoration: ShadDecoration.none,
    allowDeselection: true,
    buttonVariant: ShadButtonVariant.outline,
    width: 276,
    mainAxisAlignment: MainAxisAlignment.start,
    iconData: LucideIcons.calendar,
  );
}

ShadTimePickerTheme _timePickerTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadTimePickerTheme(
    axis: Axis.horizontal,
    spacing: 4,
    runSpacing: 4,
    jumpToNextFieldWhenFilled: true,
    alignment: WrapAlignment.center,
    runAlignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    gap: 2,
    style: effectiveTextTheme.muted.copyWith(
      color: colorScheme.foreground,
      fontSize: 16,
      height: 24 / 16,
    ),
    placeholderStyle: effectiveTextTheme.muted.copyWith(
      fontSize: 16,
      height: 24 / 16,
    ),
    labelStyle: effectiveTextTheme.small.copyWith(fontSize: 12),
    fieldWidth: 50,
    fieldPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    periodHeight: 44,
    periodMinWidth: 65,
    fieldDecoration: ShadDecoration(
      border: ShadBorder.all(
        width: 1,
        color: colorScheme.border,
        radius: radius,
      ),
    ),
    periodDecoration: ShadDecoration(
      border: ShadBorder.all(
        width: 2,
        color: colorScheme.border,
        radius: radius,
      ),
      focusedBorder: ShadBorder.all(
        width: 2,
        color: colorScheme.ring,
        radius: radius,
        padding: const EdgeInsets.symmetric(horizontal: 1),
      ),
    ),
  );
}

ShadInputOTPTheme _inputOTPTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadInputOTPTheme(
    width: 40,
    height: 40,
    style: effectiveTextTheme.muted.copyWith(
      color: colorScheme.foreground,
      fontFamily: kDefaultFontFamilyMono,
    ),
    firstRadius: BorderRadius.only(
      topLeft: radius.topLeft,
      bottomLeft: radius.bottomLeft,
    ),
    lastRadius: BorderRadius.only(
      topRight: radius.topRight,
      bottomRight: radius.bottomRight,
    ),
    singleRadius: radius,
    middleRadius: BorderRadius.zero,
    padding: const EdgeInsets.symmetric(vertical: 4),
    decoration: ShadDecoration(
      disableSecondaryBorder: true,
      focusedBorder: ShadBorder.all(
        color: colorScheme.ring,
        width: 2,
      ),
      border: ShadBorder(
        top: ShadBorderSide(color: colorScheme.border, width: 1),
        bottom: ShadBorderSide(color: colorScheme.border, width: 1),
        right: ShadBorderSide(color: colorScheme.border, width: 1),
        padding: const EdgeInsets.all(1),
      ),
    ),
  );
}

ShadMenubarTheme _menubarTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
) {
  return ShadMenubarTheme(
    radius: radius,
    padding: const EdgeInsets.all(4),
    border: ShadBorder.all(color: colorScheme.border, width: 1),
    anchor: const ShadAnchor(
      offset: Offset(-8, 8),
      childAlignment: AlignmentDirectional.topStart,
      overlayAlignment: AlignmentDirectional.bottomStart,
    ),
    buttonHeight: 32,
    buttonVariant: ShadButtonVariant.ghost,
    buttonSelectedBackgroundColor: colorScheme.accent,
    buttonDecoration: const ShadDecoration(disableSecondaryBorder: true),
  );
}

ShadSeparatorTheme _separatorTheme(ShadColorScheme colorScheme) {
  return ShadSeparatorTheme(
    thickness: 1,
    color: colorScheme.border,
    verticalMargin: const EdgeInsets.symmetric(horizontal: 16),
    horizontalMargin: const EdgeInsets.symmetric(vertical: 16),
  );
}

ShadSonnerTheme _sonnerTheme() {
  return const ShadSonnerTheme(
    alignment: Alignment.bottomRight,
    padding: EdgeInsets.all(16),
    collapsedGap: 16,
    expandedGap: 8,
    scaleFactor: 0.05,
    animationDuration: Duration(milliseconds: 300),
    animationCurve: Cubic(0.215, 0.61, 0.355, 1),
  );
}
