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

part 'default_theme_no_secondary_border_variant/button_badge_nav_themes.dart';
part 'default_theme_no_secondary_border_variant/basic_and_form_themes.dart';
part 'default_theme_no_secondary_border_variant/overlay_progress_themes.dart';
part 'default_theme_no_secondary_border_variant/picker_and_nav_themes.dart';
part 'default_theme_no_secondary_border_variant/items_and_toggle_themes.dart';

class ShadDefaultThemeNoSecondaryBorderVariant extends ShadThemeVariant {
  ShadDefaultThemeNoSecondaryBorderVariant({
    required this.colorScheme,
    required this.radius,
    required this.effectiveTextTheme,
  });

  final ShadColorScheme colorScheme;
  final BorderRadius radius;
  final ShadTextTheme effectiveTextTheme;

  @override
  ShadButtonTheme primaryButtonTheme() =>
      _primaryButtonTheme(colorScheme, radius);

  @override
  ShadButtonTheme secondaryButtonTheme() =>
      _secondaryButtonTheme(colorScheme, radius);

  @override
  ShadButtonTheme destructiveButtonTheme() =>
      _destructiveButtonTheme(colorScheme, radius);

  @override
  ShadButtonTheme outlineButtonTheme() =>
      _outlineButtonTheme(colorScheme, radius);

  @override
  ShadButtonTheme ghostButtonTheme() => _ghostButtonTheme(colorScheme, radius);

  @override
  ShadButtonTheme linkButtonTheme() => _linkButtonTheme(colorScheme);

  @override
  ShadButtonSizesTheme buttonSizesTheme() => _buttonSizesTheme();

  @override
  ShadBadgeTheme primaryBadgeTheme() => _primaryBadgeTheme(colorScheme);

  @override
  ShadBadgeTheme secondaryBadgeTheme() => _secondaryBadgeTheme(colorScheme);

  @override
  ShadBadgeTheme destructiveBadgeTheme() => _destructiveBadgeTheme(colorScheme);

  @override
  ShadBadgeTheme outlineBadgeTheme() => _outlineBadgeTheme(colorScheme);

  @override
  ShadAvatarTheme avatarTheme() => _avatarTheme(colorScheme);

  @override
  ShadBreadcrumbTheme breadcrumbTheme() =>
      _breadcrumbTheme(colorScheme, effectiveTextTheme);

  @override
  ShadTooltipTheme tooltipTheme() => _tooltipTheme(colorScheme, radius);

  @override
  ShadPopoverTheme popoverTheme() => _popoverTheme(colorScheme, radius);

  @override
  ShadDecoration decorationTheme() =>
      _decorationTheme(colorScheme, effectiveTextTheme);

  static ShadTextTheme get defaultTextTheme => _defaultTextTheme();

  @override
  ShadSelectTheme selectTheme() => _selectTheme(colorScheme, radius);

  @override
  ShadOptionTheme optionTheme() => _optionTheme(colorScheme);

  @override
  ShadCardTheme cardTheme() => _cardTheme(colorScheme);

  @override
  ShadSwitchTheme switchTheme() => _switchTheme(colorScheme);

  @override
  ShadCheckboxTheme checkboxTheme() => _checkboxTheme(colorScheme, radius);

  @override
  ShadInputTheme inputTheme() =>
      _inputTheme(colorScheme, radius, effectiveTextTheme);

  @override
  ShadRadioTheme radioTheme() => _radioTheme(colorScheme);

  @override
  ShadToastTheme primaryToastTheme() =>
      _primaryToastTheme(colorScheme, effectiveTextTheme);

  @override
  ShadToastTheme destructiveToastTheme() =>
      _destructiveToastTheme(colorScheme, effectiveTextTheme);

  @override
  ShadAlertTheme primaryAlertTheme() =>
      _primaryAlertTheme(colorScheme, radius, effectiveTextTheme);

  @override
  ShadAlertTheme destructiveAlertTheme() =>
      _destructiveAlertTheme(colorScheme, radius, effectiveTextTheme);

  @override
  ShadDialogTheme primaryDialogTheme() =>
      _primaryDialogTheme(colorScheme, effectiveTextTheme);

  @override
  ShadDialogTheme alertDialogTheme() =>
      _alertDialogTheme(colorScheme, effectiveTextTheme);

  @override
  ShadSliderTheme sliderTheme() => _sliderTheme(colorScheme);

  @override
  ShadSheetTheme sheetTheme() => _sheetTheme();

  @override
  ShadProgressTheme progressTheme() => _progressTheme(colorScheme);

  @override
  ShadAccordionTheme accordionTheme() => _accordionTheme(effectiveTextTheme);

  @override
  ShadTableTheme tableTheme() => _tableTheme(effectiveTextTheme);

  @override
  ShadResizableTheme resizableTheme() => _resizableTheme(colorScheme);

  @override
  ShadHoverStrategies hoverStrategies() => _hoverStrategies();

  @override
  ShadTabsTheme tabsTheme() => _tabsTheme(colorScheme, radius);

  @override
  ShadTextTheme textTheme() => _textTheme(effectiveTextTheme);

  @override
  ShadContextMenuTheme contextMenuTheme() =>
      _contextMenuTheme(colorScheme, effectiveTextTheme);

  @override
  ShadCalendarTheme calendarTheme() =>
      _calendarTheme(colorScheme, radius, effectiveTextTheme);

  @override
  ShadDatePickerTheme datePickerTheme() => _datePickerTheme();

  @override
  ShadTimePickerTheme timePickerTheme() =>
      _timePickerTheme(colorScheme, radius, effectiveTextTheme);

  @override
  ShadInputOTPTheme inputOTPTheme() =>
      _inputOTPTheme(colorScheme, radius, effectiveTextTheme);

  @override
  ShadMenubarTheme menubarTheme() => _menubarTheme(colorScheme, radius);

  @override
  ShadSeparatorTheme separatorTheme() => _separatorTheme(colorScheme);

  @override
  ShadSonnerTheme sonnerTheme() => _sonnerTheme();

  @override
  ShadStickySectionListTheme stickySectionListTheme() =>
      _stickySectionListTheme(colorScheme);

  @override
  ShadTextareaTheme textareaTheme() =>
      _textareaTheme(colorScheme, radius, effectiveTextTheme);

  @override
  ShadDefaultKeyboardToolbarTheme defaultKeyboardToolbarTheme() =>
      _defaultKeyboardToolbarTheme(colorScheme);

  @override
  ShadToggleTheme primaryToggleTheme() =>
      _primaryToggleTheme(colorScheme, radius);

  @override
  ShadToggleTheme outlineToggleTheme() =>
      _outlineToggleTheme(colorScheme, radius);

  @override
  ShadButtonSizesTheme toggleSizesTheme() => _toggleSizesTheme();

  @override
  ShadToggleGroupTheme toggleGroupTheme() => _toggleGroupTheme();

  @override
  ShadItemTheme primaryItemTheme() =>
      _primaryItemTheme(colorScheme, radius, effectiveTextTheme);

  @override
  ShadItemTheme outlineItemTheme() =>
      _outlineItemTheme(colorScheme, radius, effectiveTextTheme);

  @override
  ShadItemTheme mutedItemTheme() =>
      _mutedItemTheme(colorScheme, radius, effectiveTextTheme);
}
