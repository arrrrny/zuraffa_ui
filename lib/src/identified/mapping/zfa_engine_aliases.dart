// GENERATED FILE — do not edit by hand.
//
// Regenerate with:
//
//     dart run scripts/generate_zfa_aliases.dart
//
// The Zfa brand map for the raw Shad* engine (lib/zfa.dart). Every
// public Shad* declaration the engine exports gets a Zfa* counterpart
// here, so consumers of package:zuraffa_ui/zfa.dart can write Zfa names
// only. The engine itself keeps the upstream Shad* spelling.
//
// An alias is the engine name with its first Shad replaced by Zfa: a
// leading Shad gives a Zfa* name (ShadShadows -> ZfaShadows), while the
// engine's showShad*/GlobalShad*/RestorableShad* shapes keep their
// prefix (showShadDialog -> showZfaDialog, GlobalShadLocalizations ->
// GlobalZfaLocalizations).
//
// Already identified elsewhere (not re-aliased here):
//   ShadButton, ShadCard, ShadDialog, ShadInput, ShadSheet, ShadToaster,
//   ShadTheme, ShadThemeData — certified wrappers and the theme alias seam
//   in src/identified/theme/zfa_theme.dart.
//
// Extension declarations cannot be aliased in Dart (they are
// reached by dot notation, never typed by name):
//   ShadDurationExt
//   ShadDateTime
//   ShadBreakpointsExt
//   ShadBorderSideToBorderSide
//   ShadBorderToBorder
//   ShadRoundedSuperellipseBorderExt
//
// Layout: this file is the library root. The utils aliases are
// defined here; the theme/raw/presentation/i18n aliases live in
// zfa_engine_aliases/core_aliases.dart and the component aliases in
// zfa_engine_aliases/component_aliases.dart (both `part of` this
// file), so no single file exceeds the 600-LOC ceiling and the
// public API is unchanged.

import 'package:flutter/widgets.dart';
import 'package:zuraffa_ui/src/app.dart';
import 'package:zuraffa_ui/src/components/accordion.dart';
import 'package:zuraffa_ui/src/components/alert.dart';
import 'package:zuraffa_ui/src/components/avatar.dart';
import 'package:zuraffa_ui/src/components/badge.dart';
import 'package:zuraffa_ui/src/components/breadcrumb.dart';
import 'package:zuraffa_ui/src/components/button.dart';
import 'package:zuraffa_ui/src/components/calendar.dart';
import 'package:zuraffa_ui/src/components/checkbox.dart';
import 'package:zuraffa_ui/src/components/context_menu.dart';
import 'package:zuraffa_ui/src/components/date_picker.dart';
import 'package:zuraffa_ui/src/components/default_keyboard_toolbar.dart';
import 'package:zuraffa_ui/src/components/dialog.dart';
import 'package:zuraffa_ui/src/components/form/field.dart';
import 'package:zuraffa_ui/src/components/form/fields/checkbox.dart';
import 'package:zuraffa_ui/src/components/form/fields/date_picker.dart';
import 'package:zuraffa_ui/src/components/form/fields/date_range_picker.dart';
import 'package:zuraffa_ui/src/components/form/fields/input.dart';
import 'package:zuraffa_ui/src/components/form/fields/input_otp.dart';
import 'package:zuraffa_ui/src/components/form/fields/radio.dart';
import 'package:zuraffa_ui/src/components/form/fields/select.dart';
import 'package:zuraffa_ui/src/components/form/fields/switch.dart';
import 'package:zuraffa_ui/src/components/form/fields/textarea.dart';
import 'package:zuraffa_ui/src/components/form/fields/time_picker.dart';
import 'package:zuraffa_ui/src/components/form/form.dart';
import 'package:zuraffa_ui/src/components/icon_button.dart';
import 'package:zuraffa_ui/src/components/input.dart';
import 'package:zuraffa_ui/src/components/input_otp.dart';
import 'package:zuraffa_ui/src/components/item.dart';
import 'package:zuraffa_ui/src/components/menubar.dart';
import 'package:zuraffa_ui/src/components/popover.dart';
import 'package:zuraffa_ui/src/components/progress.dart';
import 'package:zuraffa_ui/src/components/radio.dart';
import 'package:zuraffa_ui/src/components/resizable.dart';
import 'package:zuraffa_ui/src/components/select.dart';
import 'package:zuraffa_ui/src/components/separator.dart';
import 'package:zuraffa_ui/src/components/sheet.dart';
import 'package:zuraffa_ui/src/components/slider.dart';
import 'package:zuraffa_ui/src/components/sonner.dart';
import 'package:zuraffa_ui/src/components/sticky_section_list.dart';
import 'package:zuraffa_ui/src/components/switch.dart';
import 'package:zuraffa_ui/src/components/table.dart';
import 'package:zuraffa_ui/src/components/tabs.dart';
import 'package:zuraffa_ui/src/components/textarea.dart';
import 'package:zuraffa_ui/src/components/time_picker.dart';
import 'package:zuraffa_ui/src/components/toast.dart';
import 'package:zuraffa_ui/src/components/toggle.dart';
import 'package:zuraffa_ui/src/components/toggle_group.dart';
import 'package:zuraffa_ui/src/components/tooltip.dart';
import 'package:zuraffa_ui/src/i18n/localizations_delegate.dart';
import 'package:zuraffa_ui/src/i18n/strings.g.dart';
import 'package:zuraffa_ui/src/presentation/controllers/states_controller.dart';
import 'package:zuraffa_ui/src/raw_components/focusable.dart';
import 'package:zuraffa_ui/src/raw_components/keyboard_toolbar.dart';
import 'package:zuraffa_ui/src/raw_components/portal.dart';
import 'package:zuraffa_ui/src/theme/color_scheme/base.dart';
import 'package:zuraffa_ui/src/theme/color_scheme/blue.dart';
import 'package:zuraffa_ui/src/theme/color_scheme/gray.dart';
import 'package:zuraffa_ui/src/theme/color_scheme/green.dart';
import 'package:zuraffa_ui/src/theme/color_scheme/neutral.dart';
import 'package:zuraffa_ui/src/theme/color_scheme/orange.dart';
import 'package:zuraffa_ui/src/theme/color_scheme/red.dart';
import 'package:zuraffa_ui/src/theme/color_scheme/rose.dart';
import 'package:zuraffa_ui/src/theme/color_scheme/slate.dart';
import 'package:zuraffa_ui/src/theme/color_scheme/stone.dart';
import 'package:zuraffa_ui/src/theme/color_scheme/violet.dart';
import 'package:zuraffa_ui/src/theme/color_scheme/yellow.dart';
import 'package:zuraffa_ui/src/theme/color_scheme/zinc.dart';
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
import 'package:zuraffa_ui/src/theme/components/input_decorator.dart';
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
import 'package:zuraffa_ui/src/theme/theme.dart';
import 'package:zuraffa_ui/src/theme/themes/base.dart';
import 'package:zuraffa_ui/src/theme/themes/default_theme_variant.dart';
import 'package:zuraffa_ui/src/theme/themes/shadows.dart';
import 'package:zuraffa_ui/src/utils/animate.dart';
import 'package:zuraffa_ui/src/utils/animation_builder.dart';
import 'package:zuraffa_ui/src/utils/border.dart';
import 'package:zuraffa_ui/src/utils/clipboard/clipboard_service.dart';
import 'package:zuraffa_ui/src/utils/focus_node_owner.dart';
import 'package:zuraffa_ui/src/utils/gesture_detector.dart';
import 'package:zuraffa_ui/src/utils/mouse_area.dart';
import 'package:zuraffa_ui/src/utils/mouse_cursor_provider.dart';
import 'package:zuraffa_ui/src/utils/position.dart';
import 'package:zuraffa_ui/src/utils/responsive.dart';
import 'package:zuraffa_ui/src/utils/text_editing_controller.dart';

part 'zfa_engine_aliases/core_aliases.dart';
part 'zfa_engine_aliases/component_aliases.dart';

// src/utils/text_editing_controller.dart
typedef ZfaTextEditingController = ShadTextEditingController;

// src/utils/responsive.dart
typedef ZfaBreakpoints = ShadBreakpoints;
typedef ZfaBreakpoint = ShadBreakpoint;
typedef ZfaBreakpointTN = ShadBreakpointTN;
typedef ZfaBreakpointSM = ShadBreakpointSM;
typedef ZfaBreakpointMD = ShadBreakpointMD;
typedef ZfaBreakpointLG = ShadBreakpointLG;
typedef ZfaBreakpointXL = ShadBreakpointXL;
typedef ZfaBreakpointXXL = ShadBreakpointXXL;
typedef ZfaResponsiveBuilder = ShadResponsiveBuilder;

// src/utils/position.dart
typedef ZfaPosition = ShadPosition;

// src/utils/mouse_cursor_provider.dart
typedef ZfaMouseCursorProvider = ShadMouseCursorProvider;
typedef ZfaMouseCursorProviderState = ShadMouseCursorProviderState;
typedef ZfaMouseCursorController = ShadMouseCursorController;

// src/utils/mouse_area.dart
typedef ZfaMouseArea = ShadMouseArea;
typedef ZfaMouseAreaRenderBox = ShadMouseAreaRenderBox;
typedef ZfaMouseAreaSurface = ShadMouseAreaSurface;

// src/utils/gesture_detector.dart
typedef ZfaHoverStrategies = ShadHoverStrategies;
typedef ZfaHoverStrategy = ShadHoverStrategy;
typedef ZfaGestureDetector = ShadGestureDetector;

// src/utils/focus_node_owner.dart
typedef ZfaFocusNodeOwnerMixin<W extends StatefulWidget> =
    ShadFocusNodeOwnerMixin<W>;

// src/utils/clipboard/clipboard_service.dart
typedef ZfaClipboardItem = ShadClipboardItem;

// src/utils/border.dart
typedef ZfaBorder = ShadBorder;
typedef ZfaBorderSide = ShadBorderSide;
typedef ZfaRoundedSuperellipseBorder = ShadRoundedSuperellipseBorder;

// src/utils/animation_builder.dart
typedef ZfaAnimationBuilder = ShadAnimationBuilder;

// src/utils/animate.dart
typedef ZfaAnimate = ShadAnimate;
