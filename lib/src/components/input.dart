import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:boxy/flex.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:zuraffa_ui/src/components/context_menu.dart';
import 'package:zuraffa_ui/src/components/disabled.dart';
import 'package:zuraffa_ui/src/i18n/localizations_delegate.dart';
import 'package:zuraffa_ui/src/i18n/strings.g.dart';
import 'package:zuraffa_ui/src/raw_components/keyboard_toolbar.dart';
import 'package:zuraffa_ui/src/raw_components/portal.dart';
import 'package:zuraffa_ui/src/theme/color_scheme/base.dart';
import 'package:zuraffa_ui/src/theme/components/decorator.dart';
import 'package:zuraffa_ui/src/theme/data.dart';
import 'package:zuraffa_ui/src/theme/text_theme/theme.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';
import 'package:zuraffa_ui/src/theme/themes/shadows.dart';
import 'package:zuraffa_ui/src/utils/clipboard/clipboard_service.dart';
import 'package:zuraffa_ui/src/utils/extensions/text_style.dart';
import 'package:zuraffa_ui/src/utils/separated_iterable.dart';

part 'input/shad_input.dart';
part 'input/shad_input_state.dart';
part 'input/shad_input_build.dart';
part 'input/selection_gesture.dart';
part 'input/selection_toolbar.dart';
part 'input/toolbar_button.dart';

String? _localizedLabel(
  ContextMenuButtonType type,
  ShadLocalizationsData l,
) {
  return switch (type) {
    ContextMenuButtonType.cut => l.input.cut,
    ContextMenuButtonType.copy => l.input.copy,
    ContextMenuButtonType.paste => l.input.paste,
    ContextMenuButtonType.selectAll => l.input.selectAll,
    _ => null,
  };
}
