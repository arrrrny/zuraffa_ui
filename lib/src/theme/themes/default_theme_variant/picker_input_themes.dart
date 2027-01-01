part of '../default_theme_variant.dart';

ShadDatePickerTheme __datePickerTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return const ShadDatePickerTheme(
    calendarDecoration: ShadDecoration.none,
    allowDeselection: true,
    buttonVariant: ShadButtonVariant.outline,
    width: 276,
    mainAxisAlignment: MainAxisAlignment.start,
    iconData: LucideIcons.calendar,
  );
}

ShadTimePickerTheme __timePickerTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadTimePickerTheme(
    axis: Axis.horizontal,
    spacing: 8,
    runSpacing: 4,
    jumpToNextFieldWhenFilled: true,
    alignment: WrapAlignment.center,
    runAlignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    gap: 4,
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
    fieldWidth: 48,
    fieldPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    periodHeight: 42,
    periodMinWidth: 65,
    fieldDecoration: ShadDecoration(
      border: ShadBorder.all(
        color: colorScheme.border,
        radius: radius,
        width: 1,
      ),
    ),
  );
}

ShadInputOTPTheme __inputOTPTheme(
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
      ),
    ),
  );
}

ShadMenubarTheme __menubarTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadMenubarTheme(
    radius: radius,
    padding: const EdgeInsets.all(4),
    border: ShadBorder.all(color: colorScheme.border, width: 1),
    anchor: const ShadAnchor(
      offset: Offset(-4, 8),
      childAlignment: AlignmentDirectional.topStart,
      overlayAlignment: AlignmentDirectional.bottomStart,
    ),
    buttonHeight: 32,
    buttonVariant: ShadButtonVariant.ghost,
    buttonSelectedBackgroundColor: colorScheme.accent,
    buttonDecoration: const ShadDecoration(disableSecondaryBorder: true),
  );
}

ShadSeparatorTheme __separatorTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadSeparatorTheme(
    thickness: 1,
    color: colorScheme.border,
    verticalMargin: const EdgeInsets.symmetric(horizontal: 16),
    horizontalMargin: const EdgeInsets.symmetric(vertical: 16),
  );
}

ShadSonnerTheme __sonnerTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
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

ShadStickySectionListTheme __stickySectionListTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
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

ShadTextareaTheme __textareaTheme(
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

ShadDefaultKeyboardToolbarTheme __defaultKeyboardToolbarTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadDefaultKeyboardToolbarTheme(
    backgroundColor: colorScheme.accent,
    doneText: 'Done',
    showDoneButton: true,
    showNextButton: true,
    showPreviousButton: true,
  );
}

ShadItemTheme __primaryItemTheme(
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
      ),
      focusedBorder: ShadBorder.all(
        width: 1,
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

ShadItemTheme __outlineItemTheme(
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
      ),
      focusedBorder: ShadBorder.all(
        width: 1,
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

ShadItemTheme __mutedItemTheme(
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
      ),
      focusedBorder: ShadBorder.all(
        width: 1,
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
