import 'dart:ui';

import 'package:collection/collection.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:zuraffa_ui/src/components/button.dart';
import 'package:zuraffa_ui/src/components/context_menu.dart';
import 'package:zuraffa_ui/src/components/popover.dart';
import 'package:zuraffa_ui/src/presentation/controllers/states_controller.dart';
import 'package:zuraffa_ui/src/raw_components/portal.dart';
import 'package:zuraffa_ui/src/theme/components/decorator.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';
import 'package:zuraffa_ui/src/utils/border.dart';
import 'package:zuraffa_ui/src/utils/gesture_detector.dart';
import 'package:zuraffa_ui/src/utils/provider.dart';
import 'package:zuraffa_ui/src/utils/provider_index.dart';
part '../presentation/controllers/menubar_controller.dart';

part 'menubar/shad_menubar.dart';
part 'menubar/shad_menubar_state.dart';
part 'menubar/shad_menubar_item.dart';
part 'menubar/shad_menubar_item_state.dart';
