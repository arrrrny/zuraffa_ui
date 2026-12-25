part of '../default_theme_no_secondary_border_variant.dart';

// Button, badge, avatar and breadcrumb themes.

ShadButtonTheme _primaryButtonTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
) {
  return ShadButtonTheme(
    backgroundColor: colorScheme.primary,
    hoverBackgroundColor: colorScheme.primary.withValues(alpha: .9),
    foregroundColor: colorScheme.primaryForeground,
    hoverForegroundColor: colorScheme.primaryForeground,
    decoration: ShadDecoration(
      border: ShadBorder.all(
        radius: radius,
        width: 0,
        padding: const EdgeInsets.all(2),
      ),
    ),
    gap: 8,
    expands: false,
  );
}

ShadButtonTheme _secondaryButtonTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
) {
  return ShadButtonTheme(
    backgroundColor: colorScheme.secondary,
    hoverBackgroundColor: colorScheme.secondary.withValues(alpha: .8),
    foregroundColor: colorScheme.secondaryForeground,
    hoverForegroundColor: colorScheme.secondaryForeground,
    decoration: ShadDecoration(
      border: ShadBorder.all(
        radius: radius,
        width: 0,
        padding: const EdgeInsets.all(2),
      ),
    ),
    gap: 8,
    expands: false,
  );
}

ShadButtonTheme _destructiveButtonTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
) {
  return ShadButtonTheme(
    backgroundColor: colorScheme.destructive,
    hoverBackgroundColor: colorScheme.destructive.withValues(alpha: .9),
    foregroundColor: colorScheme.destructiveForeground,
    hoverForegroundColor: colorScheme.destructiveForeground,
    decoration: ShadDecoration(
      border: ShadBorder.all(
        radius: radius,
        width: 0,
        padding: const EdgeInsets.all(2),
      ),
    ),
    gap: 8,
    expands: false,
  );
}

ShadButtonTheme _outlineButtonTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
) {
  return ShadButtonTheme(
    hoverBackgroundColor: colorScheme.accent,
    foregroundColor: colorScheme.primary,
    hoverForegroundColor: colorScheme.accentForeground,
    decoration: ShadDecoration(
      border: ShadBorder.all(
        radius: radius,
        color: colorScheme.input,
        padding: const EdgeInsets.all(1),
        width: 1,
      ),
    ),
    gap: 8,
    expands: false,
  );
}

ShadButtonTheme _ghostButtonTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
) {
  return ShadButtonTheme(
    hoverBackgroundColor: colorScheme.accent,
    foregroundColor: colorScheme.primary,
    hoverForegroundColor: colorScheme.accentForeground,
    decoration: ShadDecoration(
      border: ShadBorder.all(
        radius: radius,
        width: 0,
        padding: const EdgeInsets.all(2),
      ),
    ),
    gap: 8,
    expands: false,
  );
}

ShadButtonTheme _linkButtonTheme(ShadColorScheme colorScheme) {
  return ShadButtonTheme(
    foregroundColor: colorScheme.primary,
    hoverForegroundColor: colorScheme.primary,
    hoverTextDecoration: TextDecoration.underline,
    gap: 8,
    expands: false,
  );
}

ShadButtonSizesTheme _buttonSizesTheme() {
  return const ShadButtonSizesTheme(
    regular: ShadButtonSizeTheme(
      height: 40,
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    ),
    sm: ShadButtonSizeTheme(
      height: 36,
      padding: EdgeInsets.symmetric(horizontal: 12),
    ),
    lg: ShadButtonSizeTheme(
      height: 44,
      padding: EdgeInsets.symmetric(horizontal: 32, vertical: 8),
    ),
    icon: ShadButtonSizeTheme(
      height: 40,
      width: 40,
      padding: EdgeInsets.zero,
    ),
  );
}

ShadBadgeTheme _primaryBadgeTheme(ShadColorScheme colorScheme) {
  return ShadBadgeTheme(
    backgroundColor: colorScheme.primary,
    hoverBackgroundColor: colorScheme.primary.withValues(alpha: .8),
    foregroundColor: colorScheme.primaryForeground,
    shape: const StadiumBorder(),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
  );
}

ShadBadgeTheme _secondaryBadgeTheme(ShadColorScheme colorScheme) {
  return ShadBadgeTheme(
    backgroundColor: colorScheme.secondary,
    hoverBackgroundColor: colorScheme.secondary.withValues(alpha: .8),
    foregroundColor: colorScheme.secondaryForeground,
    shape: const StadiumBorder(),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
  );
}

ShadBadgeTheme _destructiveBadgeTheme(ShadColorScheme colorScheme) {
  return ShadBadgeTheme(
    backgroundColor: colorScheme.destructive,
    hoverBackgroundColor: colorScheme.destructive.withValues(alpha: .8),
    foregroundColor: colorScheme.destructiveForeground,
    shape: const StadiumBorder(),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
  );
}

ShadBadgeTheme _outlineBadgeTheme(ShadColorScheme colorScheme) {
  return ShadBadgeTheme(
    foregroundColor: colorScheme.foreground,
    shape: StadiumBorder(side: BorderSide(color: colorScheme.border)),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
  );
}

ShadAvatarTheme _avatarTheme(ShadColorScheme colorScheme) {
  return ShadAvatarTheme(
    size: const Size.square(40),
    shape: const CircleBorder(),
    backgroundColor: colorScheme.muted,
  );
}

ShadBreadcrumbTheme _breadcrumbTheme(
  ShadColorScheme colorScheme,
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
