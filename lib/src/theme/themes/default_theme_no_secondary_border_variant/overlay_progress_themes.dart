part of '../default_theme_no_secondary_border_variant.dart';

// Toast, alert, dialog, slider, sheet, progress, table and resizable themes.

ShadToastTheme _primaryToastTheme(
  ShadColorScheme colorScheme,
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
    mainAxisSize: MainAxisSize.max,
    showCloseIconOnlyWhenHovered: true,
    padding: const EdgeInsetsDirectional.fromSTEB(24, 24, 32, 24),
  );
}

ShadToastTheme _destructiveToastTheme(
  ShadColorScheme colorScheme,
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
    mainAxisSize: MainAxisSize.max,
    showCloseIconOnlyWhenHovered: true,
    padding: const EdgeInsetsDirectional.fromSTEB(24, 24, 32, 24),
  );
}

ShadAlertTheme _primaryAlertTheme(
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

ShadAlertTheme _destructiveAlertTheme(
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

ShadDialogTheme _primaryDialogTheme(
  ShadColorScheme colorScheme,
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
  );
}

ShadDialogTheme _alertDialogTheme(
  ShadColorScheme colorScheme,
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

ShadSliderTheme _sliderTheme(ShadColorScheme colorScheme) {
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

ShadSheetTheme _sheetTheme() {
  return const ShadSheetTheme(
    radius: BorderRadius.zero,
    expandCrossSide: true,
  );
}

ShadProgressTheme _progressTheme(ShadColorScheme colorScheme) {
  return ShadProgressTheme(
    minHeight: 16,
    color: colorScheme.primary,
    backgroundColor: colorScheme.secondary,
    borderRadius: const BorderRadius.all(Radius.circular(16)),
  );
}

ShadAccordionTheme _accordionTheme(ShadTextTheme effectiveTextTheme) {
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

ShadTableTheme _tableTheme(ShadTextTheme effectiveTextTheme) {
  return ShadTableTheme(
    diagonalDragBehavior: DiagonalDragBehavior.none,
    dragStartBehavior: DragStartBehavior.start,
    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.manual,
    cellAlignment: AlignmentDirectional.centerStart,
    cellHeight: 48,
    cellPadding: const EdgeInsets.symmetric(horizontal: 16),
    cellStyle: effectiveTextTheme.muted,
    cellHeaderStyle: effectiveTextTheme.muted.fallback(
      fontWeight: FontWeight.w500,
    ),
    cellFooterStyle: effectiveTextTheme.muted.fallback(
      fontWeight: FontWeight.w500,
    ),
  );
}

ShadResizableTheme _resizableTheme(ShadColorScheme colorScheme) {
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
