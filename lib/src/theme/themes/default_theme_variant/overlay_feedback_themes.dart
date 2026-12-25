part of '../default_theme_variant.dart';

ShadToastTheme __primaryToastTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadToastTheme(
    alignment: Alignment.bottomRight,
    closeIconData: LucideIcons.x,
    titleStyle: effectiveTextTheme.muted.copyWith(
      fontWeight: FontWeight.w500,
      color: colorScheme.foreground,
    ),
    descriptionStyle: effectiveTextTheme.muted.copyWith(
      color: colorScheme.foreground.withValues(alpha: .9),
    ),
    actionPadding: const EdgeInsetsDirectional.only(start: 16),
    border: ShadBorder.all(color: colorScheme.border, width: 1),
    shadows: ShadShadows.lg,
    backgroundColor: colorScheme.background,
    crossAxisAlignment: CrossAxisAlignment.center,
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    showCloseIconOnlyWhenHovered: true,
    padding: const EdgeInsetsGeometry.fromSTEB(24, 24, 32, 24),
    mainAxisSize: MainAxisSize.max,
  );
}

ShadToastTheme __destructiveToastTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadToastTheme(
    alignment: Alignment.bottomRight,
    closeIconData: LucideIcons.x,
    titleStyle: effectiveTextTheme.muted.copyWith(
      fontWeight: FontWeight.w500,
      color: colorScheme.destructiveForeground,
    ),
    descriptionStyle: effectiveTextTheme.muted.copyWith(
      color: colorScheme.destructiveForeground.withValues(alpha: .9),
    ),
    actionPadding: const EdgeInsetsDirectional.only(start: 16),
    border: ShadBorder.all(color: colorScheme.border, width: 1),
    shadows: ShadShadows.lg,
    backgroundColor: colorScheme.destructive,
    crossAxisAlignment: CrossAxisAlignment.center,
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    showCloseIconOnlyWhenHovered: true,
    padding: const EdgeInsetsDirectional.fromSTEB(24, 24, 32, 24),
    mainAxisSize: MainAxisSize.max,
  );
}

ShadAlertTheme __primaryAlertTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadAlertTheme(
    iconPadding: const EdgeInsetsDirectional.only(end: 12),
    decoration: ShadDecoration(
      border: ShadBorder.all(
        color: colorScheme.border,
        radius: radius,
        padding: const EdgeInsets.all(16),
        width: 1,
      ),
    ),
    iconColor: colorScheme.foreground,
    titleStyle: effectiveTextTheme.p.copyWith(
      color: colorScheme.foreground,
      fontWeight: FontWeight.w500,
      height: 1,
    ),
    descriptionStyle: effectiveTextTheme.muted.copyWith(
      color: colorScheme.foreground,
    ),
  );
}

ShadAlertTheme __destructiveAlertTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadAlertTheme(
    iconPadding: const EdgeInsetsDirectional.only(end: 12),
    decoration: ShadDecoration(
      border: ShadBorder.all(
        color: colorScheme.destructive,
        radius: radius,
        padding: const EdgeInsets.all(16),
        width: 1,
      ),
    ),
    iconColor: colorScheme.destructive,
    titleStyle: effectiveTextTheme.p.copyWith(
      color: colorScheme.destructive,
      fontWeight: FontWeight.w500,
      height: 1,
    ),
    descriptionStyle: effectiveTextTheme.muted.copyWith(
      color: colorScheme.destructive,
    ),
  );
}

ShadDialogTheme __primaryDialogTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadDialogTheme(
    closeIconData: LucideIcons.x,
    radius: const BorderRadius.all(Radius.circular(8)),
    backgroundColor: colorScheme.background,
    removeBorderRadiusWhenTiny: true,
    expandActionsWhenTiny: true,
    animateIn: const [
      FadeEffect(),
      ScaleEffect(begin: Offset(.95, .95), end: Offset(1, 1)),
    ],
    animateOut: const [
      FadeEffect(begin: 1, end: 0),
      ScaleEffect(begin: Offset(1, 1), end: Offset(.95, .95)),
    ],
    constraints: const BoxConstraints(maxWidth: 512),
    shadows: ShadShadows.lg,
    padding: const EdgeInsets.all(24),
    gap: 8,
    titleStyle: effectiveTextTheme.large,
    descriptionStyle: effectiveTextTheme.muted,
    alignment: Alignment.center,
    mainAxisAlignment: MainAxisAlignment.start,
    crossAxisAlignment: CrossAxisAlignment.start,
    actionsGap: 8,
  );
}

ShadDialogTheme __alertDialogTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadDialogTheme(
    backgroundColor: colorScheme.background,
    radius: const BorderRadius.all(Radius.circular(8)),
    removeBorderRadiusWhenTiny: true,
    expandActionsWhenTiny: true,
    animateIn: const [
      FadeEffect(),
      ScaleEffect(begin: Offset(.95, .95), end: Offset(1, 1)),
    ],
    animateOut: const [
      FadeEffect(begin: 1, end: 0),
      ScaleEffect(begin: Offset(1, 1), end: Offset(.95, .95)),
    ],
    constraints: const BoxConstraints(maxWidth: 512),
    shadows: ShadShadows.lg,
    padding: const EdgeInsets.all(24),
    gap: 8,
    titleStyle: effectiveTextTheme.large,
    descriptionStyle: effectiveTextTheme.muted,
    alignment: Alignment.center,
    mainAxisAlignment: MainAxisAlignment.start,
    crossAxisAlignment: CrossAxisAlignment.start,
  );
}

ShadSliderTheme __sliderTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadSliderTheme(
    mouseCursor: SystemMouseCursors.click,
    disabledMouseCursor: SystemMouseCursors.forbidden,
    min: 0,
    max: 1,
    thumbColor: colorScheme.background,
    thumbBorderColor: colorScheme.primary,
    disabledThumbColor: colorScheme.background,
    disabledThumbBorderColor: colorScheme.primary.withValues(alpha: .5),
    activeTrackColor: colorScheme.primary,
    inactiveTrackColor: colorScheme.secondary,
    disabledActiveTrackColor: colorScheme.primary.withValues(alpha: .5),
    disabledInactiveTrackColor: colorScheme.secondary.withValues(alpha: .5),
    trackHeight: 8,
    thumbRadius: 10,
  );
}

ShadSheetTheme __sheetTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return const ShadSheetTheme(
    radius: BorderRadius.zero,
    expandCrossSide: true,
  );
}

ShadProgressTheme __progressTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadProgressTheme(
    minHeight: 16,
    color: colorScheme.primary,
    backgroundColor: colorScheme.secondary,
    borderRadius: const BorderRadius.all(Radius.circular(16)),
  );
}

ShadAccordionTheme __accordionTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  const bezierCurve = Cubic(0.87, 0, 0.13, 1);
  const duration = Duration(milliseconds: 300);
  return ShadAccordionTheme(
    iconData: LucideIcons.chevronDown,
    padding: const EdgeInsets.symmetric(vertical: 16),
    underlineTitleOnHover: true,
    duration: duration,
    maintainState: false,
    iconEffects: const [
      RotateEffect(
        begin: 0,
        end: .5,
        duration: duration,
        curve: bezierCurve,
      ),
    ],
    curve: bezierCurve,
    titleStyle: effectiveTextTheme.list.copyWith(
      fontWeight: FontWeight.w500,
    ),
  );
}

ShadTableTheme __tableTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadTableTheme(
    diagonalDragBehavior: DiagonalDragBehavior.none,
    dragStartBehavior: DragStartBehavior.start,
    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.manual,
    cellAlignment: AlignmentDirectional.centerStart,
    cellHeight: 48,
    cellPadding: const EdgeInsets.symmetric(horizontal: 16),
    cellStyle: effectiveTextTheme.muted,
    cellHeaderStyle: effectiveTextTheme.muted,
    cellFooterStyle: effectiveTextTheme.muted.fallback(
      fontWeight: FontWeight.w500,
    ),
  );
}

ShadResizableTheme __resizableTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadResizableTheme(
    showHandle: false,
    dividerThickness: 1,
    dividerSize: 8,
    dividerColor: colorScheme.border,
    resetOnDoubleTap: true,
    handleDecoration: ShadDecoration(
      color: colorScheme.border,
      border: ShadBorder.all(
        radius: const BorderRadius.all(Radius.circular(4)),
        width: 0,
      ),
      disableSecondaryBorder: true,
    ),
    handleSize: 10,
    mainAxisAlignment: MainAxisAlignment.start,
    crossAxisAlignment: CrossAxisAlignment.center,
    mainAxisSize: MainAxisSize.max,
    verticalDirection: VerticalDirection.down,
  );
}

ShadHoverStrategies __hoverStrategies(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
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

ShadTabsTheme __tabsTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadTabsTheme(
    dragStartBehavior: DragStartBehavior.start,
    padding: EdgeInsets.zero,
    decoration: ShadDecoration(
      color: colorScheme.muted,
      border: ShadBorder.all(
        radius: radius,
        width: 0,
        color: colorScheme.ring,
      ),
    ),
    tabDecoration: ShadDecoration(
      border: ShadBorder.all(
        radius: const BorderRadius.all(Radius.circular(4)),
        width: 0,
      ),
    ),
    gap: 8,
    expandContent: false,
    tabBackgroundColor: const Color(0x00000000),
    tabSelectedBackgroundColor: colorScheme.background,
    tabHoverBackgroundColor: const Color(0x00000000),
    tabSelectedHoverBackgroundColor: colorScheme.background,
    tabPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    tabForegroundColor: colorScheme.foreground,
    tabSelectedForegroundColor: colorScheme.foreground,
    tabSelectedShadows: ShadShadows.sm,
  );
}

ShadTextTheme __textTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return effectiveTextTheme;
}

ShadContextMenuTheme __contextMenuTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadContextMenuTheme(
    constraints: const BoxConstraints(minWidth: 128),
    padding: const EdgeInsets.symmetric(vertical: 4),
    itemPadding: const EdgeInsets.symmetric(horizontal: 4),
    leadingPadding: const EdgeInsetsDirectional.only(end: 8),
    trailingPadding: const EdgeInsetsDirectional.only(start: 8),
    showDelay: const Duration(milliseconds: 100),
    height: 32,
    buttonVariant: ShadButtonVariant.ghost,
    itemDecoration: const ShadDecoration(
      secondaryBorder: ShadBorder.none,
      secondaryFocusedBorder: ShadBorder.none,
    ),
    textStyle: effectiveTextTheme.small.copyWith(fontWeight: FontWeight.normal),
    trailingTextStyle: effectiveTextTheme.muted.copyWith(
      fontSize: 12,
      height: 1,
    ),
    selectedBackgroundColor: colorScheme.accent,
  );
}

ShadCalendarTheme __calendarTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadCalendarTheme(
    dayButtonDecoration: ShadDecoration(
      secondaryFocusedBorder: ShadBorder.all(
        offset: 2,
        color: colorScheme.ring.withValues(alpha: .5),
      ),
    ),
    hideNavigation: false,
    yearSelectorMinWidth: 64,
    monthSelectorMinWidth: 64,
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
    weekNumbersHeaderTextStyle: effectiveTextTheme.muted.copyWith(
      fontSize: 12.8,
    ),
    weekNumbersTextStyle: effectiveTextTheme.muted.copyWith(fontSize: 12.8),
    dayButtonSize: 36,
    dayButtonOutsideMonthOpacity: .5,
    dayButtonPadding: EdgeInsets.zero,
    selectedDayButtonTextStyle: effectiveTextTheme.small.copyWith(
      fontWeight: FontWeight.normal,
      color: colorScheme.primaryForeground,
    ),
    insideRangeDayButtonTextStyle: effectiveTextTheme.small.copyWith(
      color: colorScheme.foreground,
    ),
    dayButtonTextStyle: effectiveTextTheme.small.copyWith(
      fontWeight: FontWeight.normal,
      color: colorScheme.foreground,
    ),
    dayButtonOutsideMonthVariant: ShadButtonVariant.ghost,
    dayButtonOutsideMonthTextStyle: effectiveTextTheme.muted,
    dayButtonVariant: ShadButtonVariant.ghost,
    todayButtonVariant: ShadButtonVariant.secondary,
    selectedDayButtonVariant: ShadButtonVariant.primary,
    selectedDayButtonOusideMonthVariant: ShadButtonVariant.secondary,
    insideRangeDayButtonVariant: ShadButtonVariant.secondary,
    weekdaysTextStyle: effectiveTextTheme.muted.copyWith(fontSize: 12.8),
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
}
