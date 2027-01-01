part of '../default_theme_no_secondary_border_variant.dart';

// Avatar, breadcrumb, tooltip, popover, decoration and form-control themes.

ShadTooltipTheme _tooltipTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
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

ShadPopoverTheme _popoverTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
) {
  return ShadPopoverTheme(
    effects: const [
      FadeEffect(duration: Duration(milliseconds: 150)),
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

ShadDecoration _decorationTheme(
  ShadColorScheme colorScheme,
  ShadTextTheme effectiveTextTheme,
) {
  return ShadDecoration(
    border: ShadBorder.all(width: 2, color: const Color(0x00000000)),
    focusedBorder: ShadBorder.all(
      color: colorScheme.ring,
      radius: BorderRadius.circular(6),
      width: 2,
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

ShadTextTheme _defaultTextTheme() {
  return ShadTextTheme.custom(
    h1Large: ShadTextDefaultTheme.h1Large(family: kDefaultFontFamily),
    h1: ShadTextDefaultTheme.h1(family: kDefaultFontFamily),
    h2: ShadTextDefaultTheme.h2(family: kDefaultFontFamily),
    h3: ShadTextDefaultTheme.h3(family: kDefaultFontFamily),
    h4: ShadTextDefaultTheme.h4(family: kDefaultFontFamily),
    p: ShadTextDefaultTheme.p(family: kDefaultFontFamily),
    blockquote: ShadTextDefaultTheme.blockquote(family: kDefaultFontFamily),
    table: ShadTextDefaultTheme.table(family: kDefaultFontFamily),
    list: ShadTextDefaultTheme.list(family: kDefaultFontFamily),
    lead: ShadTextDefaultTheme.lead(family: kDefaultFontFamily),
    large: ShadTextDefaultTheme.large(family: kDefaultFontFamily),
    small: ShadTextDefaultTheme.small(family: kDefaultFontFamily),
    muted: ShadTextDefaultTheme.muted(family: kDefaultFontFamily),
    family: kDefaultFontFamily,
  );
}

ShadSelectTheme _selectTheme(ShadColorScheme colorScheme, BorderRadius radius) {
  return ShadSelectTheme(
    minWidth: kDefaultSelectMinWidth,
    maxHeight: kDefaultSelectMaxHeight,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: ShadDecoration(
      border: ShadBorder.all(
        radius: radius,
        color: colorScheme.input,
        padding: const EdgeInsets.all(1),
        width: 1,
      ),
    ),
    optionsPadding: const EdgeInsets.all(4),
    showScrollToTopChevron: true,
    showScrollToBottomChevron: true,
    popoverReverseDuration: Duration.zero,
    anchor: const ShadAnchorAuto(
      offset: Offset(1, 4),
      fallback: ShadAnchorAuto(
        offset: Offset(1, -4),
        followerAnchor: Alignment.topCenter,
        targetAnchor: Alignment.topCenter,
      ),
    ),
    searchPadding: const EdgeInsets.all(12),
  );
}

ShadOptionTheme _optionTheme(ShadColorScheme colorScheme) {
  return ShadOptionTheme(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    hoveredBackgroundColor: colorScheme.accent,
  );
}

ShadCardTheme _cardTheme(ShadColorScheme colorScheme) {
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

ShadSwitchTheme _switchTheme(ShadColorScheme colorScheme) {
  const width = 44.0;
  const height = 24.0;
  const radius = BorderRadius.all(Radius.circular(height));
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
        radius: radius,
        width: 0,
        padding: const EdgeInsets.all(2),
      ),
      focusedBorder: ShadBorder.all(
        radius: radius,
        width: 2,
      ),
    ),
  );
}

ShadCheckboxTheme _checkboxTheme(
  ShadColorScheme colorScheme,
  BorderRadius radius,
) {
  return ShadCheckboxTheme(
    size: 16,
    duration: 100.milliseconds,
    color: colorScheme.primary,
    uncheckedColor: colorScheme.input,
    padding: const EdgeInsetsDirectional.only(start: 8),
    decoration: ShadDecoration(
      border: ShadBorder.all(
        color: colorScheme.primary,
        radius: radius,
        padding: const EdgeInsets.all(1),
        width: 1,
      ),
      focusedBorder: ShadBorder.all(width: 2),
    ),
  );
}

ShadInputTheme _inputTheme(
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
        padding: const EdgeInsets.all(1),
      ),
    ),
    gap: 8,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
  );
}

ShadRadioTheme _radioTheme(ShadColorScheme colorScheme) {
  const circleSize = 10.0;
  const radius = BorderRadius.all(Radius.circular(circleSize));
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
        padding: const EdgeInsets.all(1),
        width: 1,
      ),
      focusedBorder: ShadBorder.all(radius: radius.add(radius / 2), width: 2),
    ),
    spacing: 4,
    alignment: WrapAlignment.start,
    runAlignment: WrapAlignment.start,
    crossAxisAlignment: WrapCrossAlignment.start,
    axis: Axis.vertical,
  );
}
