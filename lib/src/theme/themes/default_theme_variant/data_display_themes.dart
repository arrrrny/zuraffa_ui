part of '../default_theme_variant.dart';

ShadBadgeTheme __primaryBadgeTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadBadgeTheme(
    backgroundColor: colorScheme.primary,
    hoverBackgroundColor: colorScheme.primary.withValues(alpha: .8),
    foregroundColor: colorScheme.primaryForeground,
    shape: const StadiumBorder(),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
  );
}

ShadBadgeTheme __secondaryBadgeTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadBadgeTheme(
    backgroundColor: colorScheme.secondary,
    hoverBackgroundColor: colorScheme.secondary.withValues(alpha: .8),
    foregroundColor: colorScheme.secondaryForeground,
    shape: const StadiumBorder(),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
  );
}

ShadBadgeTheme __destructiveBadgeTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadBadgeTheme(
    backgroundColor: colorScheme.destructive,
    hoverBackgroundColor: colorScheme.destructive.withValues(alpha: .8),
    foregroundColor: colorScheme.destructiveForeground,
    shape: const StadiumBorder(),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
  );
}

ShadBadgeTheme __outlineBadgeTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadBadgeTheme(
    foregroundColor: colorScheme.foreground,
    shape: StadiumBorder(side: BorderSide(color: colorScheme.border)),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
  );
}

ShadAvatarTheme __avatarTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadAvatarTheme(
    size: const Size.square(40),
    shape: const CircleBorder(),
    backgroundColor: colorScheme.muted,
  );
}

ShadBreadcrumbTheme __breadcrumbTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadBreadcrumbTheme(
    ellipsis: Icon(
      LucideIcons.ellipsis,
      size: 14,
      color: colorScheme.mutedForeground,
    ),
    spacing: 10,
    ellipsisSize: 16,
    separatorSize: 14,
    itemTextStyle: effectiveTextTheme.small
        .copyWith(fontWeight: FontWeight.normal)
        .fallback(color: colorScheme.mutedForeground),
    lastItemTextColor: colorScheme.foreground,
    linkTextStyle: effectiveTextTheme.small
        .copyWith(fontWeight: FontWeight.normal)
        .fallback(color: colorScheme.mutedForeground),
    linkNormalTextColor: colorScheme.mutedForeground,
    linkHoverTextColor: colorScheme.foreground,
    mainAxisAlignment: WrapAlignment.start,
    crossAxisAlignment: WrapCrossAlignment.center,
    dropdownMenuBackgroundColor: colorScheme.popover,
    dropdownMenuPadding: const EdgeInsets.all(4),
    dropdownTextStyle: effectiveTextTheme.small.fallback(
      color: colorScheme.foreground,
    ),
    dropdownItemPadding: const EdgeInsets.symmetric(
      horizontal: 12,
      vertical: 10,
    ),
    dropdownMenuAnchor: const ShadAnchorAuto(
      offset: Offset(0, 4),
      targetAnchor: AlignmentDirectional.bottomStart,
      followerAnchor: AlignmentDirectional.bottomEnd,
      fallback: ShadAnchorAuto(
        offset: Offset(0, -4),
        targetAnchor: AlignmentDirectional.topStart,
        followerAnchor: AlignmentDirectional.topEnd,
      ),
    ),
    dropdownArrowGap: 4,
  );
}

ShadTooltipTheme __tooltipTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadTooltipTheme(
    effects: const [
      FadeEffect(),
      ScaleEffect(begin: Offset(.95, .95), end: Offset(1, 1)),
      MoveEffect(begin: Offset(0, 2), end: Offset.zero),
    ],
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: ShadDecoration(
      border: ShadBorder.all(
        radius: radius,
        color: colorScheme.border,
        width: 0,
      ),
      color: colorScheme.popover,
      shadows: ShadShadows.md,
    ),
    anchor: const ShadAnchorAuto(
      offset: Offset(0, -4),
      followerAnchor: Alignment.topCenter,
      targetAnchor: Alignment.topCenter,
      fallback: ShadAnchorAuto(
        offset: Offset(0, 4),
      ),
    ),
    duration: Animate.defaultDuration,
    reverseDuration: Duration.zero,
    hoverStrategies: const ShadHoverStrategies(
      hover: {
        ShadHoverStrategy.onTap,
        ShadHoverStrategy.onLongPressDown,
        ShadHoverStrategy.onLongPressStart,
      },
      unhover: {
        ShadHoverStrategy.onTap,
        ShadHoverStrategy.onTapOutside,
        ShadHoverStrategy.onLongPressUp,
        ShadHoverStrategy.onLongPressEnd,
        ShadHoverStrategy.onLongPressCancel,
      },
      longPressDuration: kLongPressTimeout,
    ),
  );
}

ShadPopoverTheme __popoverTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadPopoverTheme(
    effects: const [
      FadeEffect(
        duration: Duration(milliseconds: 150),
      ),
      ScaleEffect(
        begin: Offset(.95, .95),
        end: Offset(1, 1),
        duration: Duration(milliseconds: 150),
      ),
      MoveEffect(
        begin: Offset(0, 2),
        end: Offset.zero,
        duration: Duration(milliseconds: 150),
      ),
    ],
    reverseDuration: const Duration(milliseconds: 150),
    shadows: ShadShadows.md,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: ShadDecoration(
      color: colorScheme.popover,
      shadows: ShadShadows.md,
      border: ShadBorder.all(
        radius: radius,
        color: colorScheme.border,
        width: 1,
      ),
    ),
    anchor: const ShadAnchorAuto(
      offset: Offset(0, 4),
      fallback: ShadAnchorAuto(
        offset: Offset(0, -4),
        followerAnchor: Alignment.topCenter,
        targetAnchor: Alignment.topCenter,
      ),
    ),
  );
}

ShadDecoration __decorationTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadDecoration(
    secondaryBorder: ShadBorder.all(
      width: 0,
    ),
    secondaryFocusedBorder: ShadBorder.all(
      width: 2,
      color: colorScheme.ring,
      radius: radius.add(radius / 2),
      offset: 4,
    ),
    labelStyle: effectiveTextTheme.muted.copyWith(
      fontWeight: FontWeight.w500,
      color: colorScheme.foreground,
    ),
    errorStyle: effectiveTextTheme.muted.copyWith(
      fontWeight: FontWeight.w500,
      color: colorScheme.destructive,
    ),
    labelPadding: const EdgeInsets.only(bottom: 8),
    descriptionStyle: effectiveTextTheme.muted,
    descriptionPadding: const EdgeInsets.only(top: 8),
    errorPadding: const EdgeInsets.only(top: 8),
    errorLabelStyle: effectiveTextTheme.muted.copyWith(
      fontWeight: FontWeight.w500,
      color: colorScheme.destructive,
    ),
  );
}

ShadSelectTheme __selectTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadSelectTheme(
    minWidth: kDefaultSelectMinWidth,
    maxHeight: kDefaultSelectMaxHeight,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: ShadDecoration(
      border: ShadBorder.all(
        radius: radius,
        color: colorScheme.input,
        width: 1,
      ),
    ),
    optionsPadding: const EdgeInsets.all(4),
    showScrollToTopChevron: true,
    showScrollToBottomChevron: true,
    popoverReverseDuration: Duration.zero,
    anchor: const ShadAnchorAuto(
      offset: Offset(0, 4),
      fallback: ShadAnchorAuto(
        offset: Offset(0, -4),
        followerAnchor: Alignment.topCenter,
        targetAnchor: Alignment.topCenter,
      ),
    ),
    searchPadding: const EdgeInsets.all(12),
  );
}

ShadOptionTheme __optionTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadOptionTheme(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    hoveredBackgroundColor: colorScheme.accent,
  );
}

ShadCardTheme __cardTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadCardTheme(
    backgroundColor: colorScheme.card,
    padding: const EdgeInsets.all(24),
    border: ShadBorder.all(color: colorScheme.border, width: 1),
    radius: const BorderRadius.all(Radius.circular(8)),
    shadows: ShadShadows.sm,
    rowMainAxisSize: MainAxisSize.min,
    rowCrossAxisAlignment: CrossAxisAlignment.start,
    rowMainAxisAlignment: MainAxisAlignment.spaceBetween,
    columnMainAxisSize: MainAxisSize.min,
    columnCrossAxisAlignment: CrossAxisAlignment.start,
    columnMainAxisAlignment: MainAxisAlignment.start,
  );
}

ShadSwitchTheme __switchTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  const width = 44.0;
  const height = 24.0;
  const radiusRounded = BorderRadius.all(Radius.circular(height / 2));
  return ShadSwitchTheme(
    width: width,
    height: height,
    margin: 2,
    duration: 100.milliseconds,
    thumbColor: colorScheme.background,
    uncheckedTrackColor: colorScheme.input,
    checkedTrackColor: colorScheme.primary,
    padding: const EdgeInsetsDirectional.only(start: 8),
    decoration: ShadDecoration(
      border: ShadBorder.all(
        radius: radiusRounded.add(radiusRounded / 2),
        width: 0,
      ),
      secondaryFocusedBorder: ShadBorder.all(
        radius: radiusRounded.add(radiusRounded / 2),
        width: 2,
      ),
    ),
  );
}

ShadCheckboxTheme __checkboxTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadCheckboxTheme(
    size: 16,
    duration: 100.milliseconds,
    color: colorScheme.primary,
    uncheckedColor: colorScheme.input,
    padding: const EdgeInsetsDirectional.only(start: 8),
    checkboxPadding: const EdgeInsets.only(top: 1),
    decoration: ShadDecoration(
      border: ShadBorder.all(
        color: colorScheme.primary,
        radius: radius,
        width: 1,
      ),
    ),
  );
}

ShadInputTheme __inputTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadInputTheme(
    style: effectiveTextTheme.muted,
    placeholderStyle: effectiveTextTheme.muted,
    inputPadding: EdgeInsets.zero,
    decoration: ShadDecoration(
      border: ShadBorder.all(
        width: 1,
        color: colorScheme.border,
        radius: radius,
      ),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    gap: 8,
  );
}

ShadRadioTheme __radioTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  const circleSize = 10.0;
  const radiusRounded = BorderRadius.all(Radius.circular(circleSize));
  return ShadRadioTheme(
    size: 16,
    circleSize: circleSize,
    duration: 100.milliseconds,
    color: colorScheme.primary,
    padding: const EdgeInsetsDirectional.only(start: 8),
    decoration: ShadDecoration(
      shape: BoxShape.circle,
      border: ShadBorder.all(
        color: colorScheme.primary,
        width: 1,
      ),
      secondaryFocusedBorder: ShadBorder.all(
        radius: radiusRounded.add(radiusRounded / 2),
        width: 2,
      ),
    ),
    spacing: 4,
    alignment: WrapAlignment.start,
    runAlignment: WrapAlignment.start,
    crossAxisAlignment: WrapCrossAlignment.start,
    axis: Axis.vertical,
    radioPadding: const EdgeInsets.only(top: 1),
  );
}
