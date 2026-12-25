import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:universal_image/universal_image.dart';
import 'package:zuraffa_ui/src/components/disabled.dart';
import 'package:zuraffa_ui/src/components/separator.dart';
import 'package:zuraffa_ui/src/presentation/controllers/states_controller.dart';
import 'package:zuraffa_ui/src/raw_components/focusable.dart';
import 'package:zuraffa_ui/src/theme/components/decorator.dart';
import 'package:zuraffa_ui/src/theme/components/item.dart';
import 'package:zuraffa_ui/src/theme/data.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';
import 'package:zuraffa_ui/src/utils/debug_check.dart';
import 'package:zuraffa_ui/src/utils/gesture_detector.dart';
import 'package:zuraffa_ui/src/utils/provider.dart';

part 'item/shad_item.dart';
part 'item/item_state.dart';
part 'item/item_row.dart';
part 'item/item_media.dart';
part 'item/item_content.dart';
part 'item/item_chrome.dart';
