part of '../default_theme_variant.dart';

ShadButtonTheme __primaryButtonTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadButtonTheme(
    backgroundColor: colorScheme.primary,
    hoverBackgroundColor: colorScheme.primary.withValues(alpha: .9),
    foregroundColor: colorScheme.primaryForeground,
    hoverForegroundColor: colorScheme.primaryForeground,
    decoration: ShadDecoration(
      border: ShadBorder.all(radius: radius, width: 0),
    ),
    gap: 8,
    expands: false,
  );
}

ShadButtonTheme __secondaryButtonTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadButtonTheme(
    backgroundColor: colorScheme.secondary,
    hoverBackgroundColor: colorScheme.secondary.withValues(alpha: .8),
    foregroundColor: colorScheme.secondaryForeground,
    hoverForegroundColor: colorScheme.secondaryForeground,
    decoration: ShadDecoration(
      border: ShadBorder.all(radius: radius, width: 0),
    ),
    gap: 8,
    expands: false,
  );
}

ShadButtonTheme __destructiveButtonTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadButtonTheme(
    backgroundColor: colorScheme.destructive,
    hoverBackgroundColor: colorScheme.destructive.withValues(alpha: .9),
    foregroundColor: colorScheme.destructiveForeground,
    hoverForegroundColor: colorScheme.destructiveForeground,
    decoration: ShadDecoration(
      border: ShadBorder.all(radius: radius, width: 0),
    ),
    gap: 8,
    expands: false,
  );
}

ShadButtonTheme __outlineButtonTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadButtonTheme(
    hoverBackgroundColor: colorScheme.accent,
    foregroundColor: colorScheme.primary,
    hoverForegroundColor: colorScheme.accentForeground,
    decoration: ShadDecoration(
      border: ShadBorder.all(
        radius: radius,
        color: colorScheme.input,
        width: 1,
      ),
    ),
    gap: 8,
    expands: false,
  );
}

ShadButtonTheme __ghostButtonTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadButtonTheme(
    hoverBackgroundColor: colorScheme.accent,
    foregroundColor: colorScheme.primary,
    hoverForegroundColor: colorScheme.accentForeground,
    decoration: ShadDecoration(
      border: ShadBorder.all(radius: radius, width: 0),
    ),
    gap: 8,
    expands: false,
  );
}

ShadButtonTheme __linkButtonTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadButtonTheme(
    foregroundColor: colorScheme.primary,
    hoverForegroundColor: colorScheme.primary,
    hoverTextDecoration: TextDecoration.underline,
    gap: 8,
    expands: false,
  );
}

ShadButtonSizesTheme __buttonSizesTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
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

ShadToggleTheme __primaryToggleTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadToggleTheme(
    hoverBackgroundColor: colorScheme.muted,
    selectedBackgroundColor: colorScheme.accent,
    selectedHoverBackgroundColor: colorScheme.accent,
    foregroundColor: colorScheme.foreground,
    hoverForegroundColor: colorScheme.mutedForeground,
    selectedForegroundColor: colorScheme.accentForeground,
    selectedHoverForegroundColor: colorScheme.accentForeground,
    decoration: ShadDecoration(
      border: ShadBorder.all(
        radius: radius,
        width: 0,
      ),
    ),
    gap: 8,
  );
}

ShadToggleTheme __outlineToggleTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadToggleTheme(
    hoverBackgroundColor: colorScheme.accent,
    selectedBackgroundColor: colorScheme.accent,
    selectedHoverBackgroundColor: colorScheme.accent,
    foregroundColor: colorScheme.foreground,
    hoverForegroundColor: colorScheme.accentForeground,
    selectedForegroundColor: colorScheme.accentForeground,
    selectedHoverForegroundColor: colorScheme.accentForeground,
    decoration: ShadDecoration(
      border: ShadBorder.all(
        radius: radius,
        color: colorScheme.input,
        width: 1,
      ),
    ),
    gap: 8,
  );
}

ShadButtonSizesTheme __toggleSizesTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return const ShadButtonSizesTheme(
    regular: ShadButtonSizeTheme(
      height: 36,
      padding: EdgeInsets.symmetric(horizontal: 8),
    ),
    sm: ShadButtonSizeTheme(
      height: 32,
      padding: EdgeInsets.symmetric(horizontal: 6),
    ),
    lg: ShadButtonSizeTheme(
      height: 40,
      padding: EdgeInsets.symmetric(horizontal: 10),
    ),
  );
}

ShadToggleGroupTheme __toggleGroupTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return const ShadToggleGroupTheme(
    axis: Axis.horizontal,
    spacing: 0,
    itemPadding: EdgeInsets.symmetric(horizontal: 12),
  );
}
