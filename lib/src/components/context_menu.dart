import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:zuraffa_ui/src/components/button.dart';
import 'package:zuraffa_ui/src/components/popover.dart';
import 'package:zuraffa_ui/src/raw_components/portal.dart';
import 'package:zuraffa_ui/src/theme/components/decorator.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';
import 'package:zuraffa_ui/src/utils/border.dart';
import 'package:zuraffa_ui/src/utils/extensions/text_style.dart';
import 'package:zuraffa_ui/src/utils/gesture_detector.dart';
import 'package:zuraffa_ui/src/utils/mouse_area.dart';
import 'package:zuraffa_ui/src/utils/provider.dart';
part '../presentation/controllers/context_menu_controller.dart';

@Deprecated(
  'Context menus no longer share a tap region group. Each menu uses its own '
  'group, shared with its submenus.',
)
part 'context_menu/k_context_menu_group_id.dart';
part 'context_menu/shad_context_menu_state.dart';
part 'context_menu/shad_context_menu_item_state.dart';
