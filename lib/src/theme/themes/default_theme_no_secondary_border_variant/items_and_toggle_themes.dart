part of '../default_theme_no_secondary_border_variant.dart';

// Sticky section list, textarea, keyboard toolbar, toggles and item themes.

ShadStickySectionListTheme _stickySectionListTheme(
  ShadColorScheme colorScheme,
) {
  return ShadStickySectionListTheme(
    padding: EdgeInsets.zero,
    headerPadding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
    headerBackgroundColor: colorScheme.background,
    headerBorder: ShadBorder(
      bottom: ShadBorderSide(color: colorScheme.border),
    ),
    inlineHeaderPadding: const EdgeInsets.symmetric(
      horizontal: 24,
      vertical: 12,
    ),
    inlineHeaderBackgroundColor: colorScheme.muted.withValues(alpha: 0.3),
    clipBehavior: Clip.hardEdge,
  );
}

ShadTextareaTheme _textareaTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadTextareaTheme(
    style: effectiveTextTheme.muted,
    placeholderStyle: effectiveTextTheme.muted,
    inputPadding: EdgeInsets.zero,
    decoration: ShadDecoration(
      border: ShadBorder.all(
        width: 1,
        color: colorScheme.border,
        radius: radius,
        padding: const EdgeInsets.all(1),
      ),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    gap: 8,
    minHeight: 80,
    maxHeight: 500,
    resizable: true,
    scrollbarPadding: const EdgeInsets.only(bottom: 10),
  );
}

ShadDefaultKeyboardToolbarTheme _defaultKeyboardToolbarTheme(
  ShadColorScheme colorScheme,
) {
  return ShadDefaultKeyboardToolbarTheme(
    backgroundColor: colorScheme.accent,
    doneText: 'Done',
    showDoneButton: true,
    showNextButton: true,
    showPreviousButton: true,
  );
}

ShadToggleTheme _primaryToggleTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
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
        padding: const EdgeInsets.all(2),
      ),
    ),
    gap: 8,
  );
}

ShadToggleTheme _outlineToggleTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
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
        padding: const EdgeInsets.all(1),
        width: 1,
      ),
    ),
    gap: 8,
  );
}

ShadButtonSizesTheme _toggleSizesTheme() {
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

ShadToggleGroupTheme _toggleGroupTheme() {
  return const ShadToggleGroupTheme(
    axis: Axis.horizontal,
    spacing: 0,
    itemPadding: EdgeInsets.symmetric(horizontal: 12),
  );
}

ShadItemTheme _primaryItemTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadItemTheme(
    decoration: ShadDecoration(
      border: ShadBorder.all(
        width: 1,
        color: const Color(0x00000000),
        radius: radius,
        padding: const EdgeInsets.all(1),
      ),
      focusedBorder: ShadBorder.all(
        width: 2,
        color: colorScheme.ring,
        radius: radius,
      ),
    ),
    hoverBackgroundColor: colorScheme.accent.withValues(alpha: .5),
    size: ShadItemSize.regular,
    titleStyle: effectiveTextTheme.small.copyWith(
      color: colorScheme.foreground,
      height: 1.375,
    ),
    descriptionStyle: effectiveTextTheme.muted.copyWith(
      color: colorScheme.mutedForeground,
      height: 1.5,
    ),
    descriptionMaxLines: 2,
    contentSpacing: 4,
    actionsSpacing: 8,
    headerSpacing: 8,
    footerSpacing: 8,
    mediaIconSize: 16,
    mediaIconContainerSize: 32,
    mediaImageSize: 40,
    mediaRadius: const BorderRadius.all(Radius.circular(4)),
    mediaImageFit: BoxFit.cover,
    mediaBackgroundColor: colorScheme.muted,
    mediaBorderColor: colorScheme.border,
  );
}

ShadItemTheme _outlineItemTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadItemTheme(
    decoration: ShadDecoration(
      border: ShadBorder.all(
        width: 1,
        color: colorScheme.border,
        radius: radius,
        padding: const EdgeInsets.all(1),
      ),
      focusedBorder: ShadBorder.all(
        width: 2,
        color: colorScheme.ring,
        radius: radius,
      ),
    ),
    hoverBackgroundColor: colorScheme.accent.withValues(alpha: .5),
    size: ShadItemSize.regular,
    titleStyle: effectiveTextTheme.small.copyWith(
      color: colorScheme.foreground,
      height: 1.375,
    ),
    descriptionStyle: effectiveTextTheme.muted.copyWith(
      color: colorScheme.mutedForeground,
      height: 1.5,
    ),
    descriptionMaxLines: 2,
    contentSpacing: 4,
    actionsSpacing: 8,
    headerSpacing: 8,
    footerSpacing: 8,
    mediaIconSize: 16,
    mediaIconContainerSize: 32,
    mediaImageSize: 40,
    mediaRadius: const BorderRadius.all(Radius.circular(4)),
    mediaImageFit: BoxFit.cover,
    mediaBackgroundColor: colorScheme.muted,
    mediaBorderColor: colorScheme.border,
  );
}

ShadItemTheme _mutedItemTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadItemTheme(
    decoration: ShadDecoration(
      border: ShadBorder.all(
        width: 1,
        color: const Color(0x00000000),
        radius: radius,
        padding: const EdgeInsets.all(1),
      ),
      focusedBorder: ShadBorder.all(
        width: 2,
        color: colorScheme.ring,
        radius: radius,
      ),
    ),
    backgroundColor: colorScheme.muted.withValues(alpha: .5),
    hoverBackgroundColor: colorScheme.accent.withValues(alpha: .5),
    size: ShadItemSize.regular,
    titleStyle: effectiveTextTheme.small.copyWith(
      color: colorScheme.foreground,
      height: 1.375,
    ),
    descriptionStyle: effectiveTextTheme.muted.copyWith(
      color: colorScheme.mutedForeground,
      height: 1.5,
    ),
    descriptionMaxLines: 2,
    contentSpacing: 4,
    actionsSpacing: 8,
    headerSpacing: 8,
    footerSpacing: 8,
    mediaIconSize: 16,
    mediaIconContainerSize: 32,
    mediaImageSize: 40,
    mediaRadius: const BorderRadius.all(Radius.circular(4)),
    mediaImageFit: BoxFit.cover,
    mediaBackgroundColor: colorScheme.muted,
    mediaBorderColor: colorScheme.border,
  );
}
