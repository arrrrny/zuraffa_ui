import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:zuraffa_ui/src/components/button.dart';
import 'package:zuraffa_ui/src/components/item.dart';
import 'package:zuraffa_ui/src/raw_components/portal.dart';
import 'package:zuraffa_ui/src/theme/color_scheme/base.dart';
import 'package:zuraffa_ui/src/theme/components/accordion.dart';
import 'package:zuraffa_ui/src/theme/components/alert.dart';
import 'package:zuraffa_ui/src/theme/components/avatar.dart';
import 'package:zuraffa_ui/src/theme/components/badge.dart';
import 'package:zuraffa_ui/src/theme/components/breadcrumb.dart';
import 'package:zuraffa_ui/src/theme/components/button.dart';
import 'package:zuraffa_ui/src/theme/components/button_sizes.dart';
import 'package:zuraffa_ui/src/theme/components/calendar.dart';
import 'package:zuraffa_ui/src/theme/components/card.dart';
import 'package:zuraffa_ui/src/theme/components/checkbox.dart';
import 'package:zuraffa_ui/src/theme/components/context_menu.dart';
import 'package:zuraffa_ui/src/theme/components/date_picker.dart';
import 'package:zuraffa_ui/src/theme/components/decorator.dart';
import 'package:zuraffa_ui/src/theme/components/default_keyboard_toolbar.dart';
import 'package:zuraffa_ui/src/theme/components/dialog.dart';
import 'package:zuraffa_ui/src/theme/components/input.dart';
import 'package:zuraffa_ui/src/theme/components/input_otp.dart';
import 'package:zuraffa_ui/src/theme/components/item.dart';
import 'package:zuraffa_ui/src/theme/components/menubar.dart';
import 'package:zuraffa_ui/src/theme/components/option.dart';
import 'package:zuraffa_ui/src/theme/components/popover.dart';
import 'package:zuraffa_ui/src/theme/components/progress.dart';
import 'package:zuraffa_ui/src/theme/components/radio.dart';
import 'package:zuraffa_ui/src/theme/components/resizable.dart';
import 'package:zuraffa_ui/src/theme/components/select.dart';
import 'package:zuraffa_ui/src/theme/components/separator.dart';
import 'package:zuraffa_ui/src/theme/components/sheet.dart';
import 'package:zuraffa_ui/src/theme/components/slider.dart';
import 'package:zuraffa_ui/src/theme/components/sonner.dart';
import 'package:zuraffa_ui/src/theme/components/sticky_section_list.dart';
import 'package:zuraffa_ui/src/theme/components/switch.dart';
import 'package:zuraffa_ui/src/theme/components/table.dart';
import 'package:zuraffa_ui/src/theme/components/tabs.dart';
import 'package:zuraffa_ui/src/theme/components/textarea.dart';
import 'package:zuraffa_ui/src/theme/components/time_picker.dart';
import 'package:zuraffa_ui/src/theme/components/toast.dart';
import 'package:zuraffa_ui/src/theme/components/toggle.dart';
import 'package:zuraffa_ui/src/theme/components/toggle_group.dart';
import 'package:zuraffa_ui/src/theme/components/tooltip.dart';
import 'package:zuraffa_ui/src/theme/text_theme/text_styles_default.dart';
import 'package:zuraffa_ui/src/theme/text_theme/theme.dart';
import 'package:zuraffa_ui/src/theme/themes/base.dart';
import 'package:zuraffa_ui/src/theme/themes/shadows.dart';
import 'package:zuraffa_ui/src/utils/border.dart';
import 'package:zuraffa_ui/src/utils/extensions/text_style.dart';
import 'package:zuraffa_ui/src/utils/gesture_detector.dart';
part 'default_theme_variant/button_themes.dart';
part 'default_theme_variant/data_display_themes.dart';
part 'default_theme_variant/overlay_feedback_themes.dart';
part 'default_theme_variant/picker_input_themes.dart';

class ShadDefaultThemeVariant extends ShadThemeVariant {
  ShadDefaultThemeVariant({
    required this.colorScheme,
    required this.radius,
    required this.effectiveTextTheme,
  });

  final ShadColorScheme colorScheme;
  final BorderRadius radius;
  final ShadTextTheme effectiveTextTheme;

  @override
  ShadButtonTheme primaryButtonTheme() =>
      __primaryButtonTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadButtonTheme secondaryButtonTheme() =>
      __secondaryButtonTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadButtonTheme destructiveButtonTheme() =>
      __destructiveButtonTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadButtonTheme outlineButtonTheme() =>
      __outlineButtonTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadButtonTheme ghostButtonTheme() =>
      __ghostButtonTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadButtonTheme linkButtonTheme() =>
      __linkButtonTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadButtonSizesTheme buttonSizesTheme() =>
      __buttonSizesTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadBadgeTheme primaryBadgeTheme() =>
      __primaryBadgeTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadBadgeTheme secondaryBadgeTheme() =>
      __secondaryBadgeTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadBadgeTheme destructiveBadgeTheme() =>
      __destructiveBadgeTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadBadgeTheme outlineBadgeTheme() =>
      __outlineBadgeTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadAvatarTheme avatarTheme() =>
      __avatarTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadBreadcrumbTheme breadcrumbTheme() =>
      __breadcrumbTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadTooltipTheme tooltipTheme() =>
      __tooltipTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadPopoverTheme popoverTheme() =>
      __popoverTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadDecoration decorationTheme() =>
      __decorationTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadSelectTheme selectTheme() =>
      __selectTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadOptionTheme optionTheme() =>
      __optionTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadCardTheme cardTheme() =>
      __cardTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadSwitchTheme switchTheme() =>
      __switchTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadCheckboxTheme checkboxTheme() =>
      __checkboxTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadInputTheme inputTheme() =>
      __inputTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadRadioTheme radioTheme() =>
      __radioTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadToastTheme primaryToastTheme() =>
      __primaryToastTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadToastTheme destructiveToastTheme() =>
      __destructiveToastTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadAlertTheme primaryAlertTheme() =>
      __primaryAlertTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadAlertTheme destructiveAlertTheme() =>
      __destructiveAlertTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadDialogTheme primaryDialogTheme() =>
      __primaryDialogTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadDialogTheme alertDialogTheme() =>
      __alertDialogTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadSliderTheme sliderTheme() =>
      __sliderTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadSheetTheme sheetTheme() =>
      __sheetTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadProgressTheme progressTheme() =>
      __progressTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadAccordionTheme accordionTheme() =>
      __accordionTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadTableTheme tableTheme() =>
      __tableTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadResizableTheme resizableTheme() =>
      __resizableTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadHoverStrategies hoverStrategies() =>
      __hoverStrategies(colorScheme, radius, effectiveTextTheme);
  @override
  ShadTabsTheme tabsTheme() =>
      __tabsTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadTextTheme textTheme() =>
      __textTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadContextMenuTheme contextMenuTheme() =>
      __contextMenuTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadCalendarTheme calendarTheme() =>
      __calendarTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadDatePickerTheme datePickerTheme() =>
      __datePickerTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadTimePickerTheme timePickerTheme() =>
      __timePickerTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadInputOTPTheme inputOTPTheme() =>
      __inputOTPTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadMenubarTheme menubarTheme() =>
      __menubarTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadSeparatorTheme separatorTheme() =>
      __separatorTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadSonnerTheme sonnerTheme() =>
      __sonnerTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadStickySectionListTheme stickySectionListTheme() =>
      __stickySectionListTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadTextareaTheme textareaTheme() =>
      __textareaTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadDefaultKeyboardToolbarTheme defaultKeyboardToolbarTheme() =>
      __defaultKeyboardToolbarTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadToggleTheme primaryToggleTheme() =>
      __primaryToggleTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadToggleTheme outlineToggleTheme() =>
      __outlineToggleTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadButtonSizesTheme toggleSizesTheme() =>
      __toggleSizesTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadToggleGroupTheme toggleGroupTheme() =>
      __toggleGroupTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadItemTheme primaryItemTheme() =>
      __primaryItemTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadItemTheme outlineItemTheme() =>
      __outlineItemTheme(colorScheme, radius, effectiveTextTheme);
  @override
  ShadItemTheme mutedItemTheme() =>
      __mutedItemTheme(colorScheme, radius, effectiveTextTheme);

  static ShadTextTheme get defaultTextTheme {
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
}
