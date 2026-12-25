import 'dart:async';
import 'dart:math';
import 'dart:ui';

import 'package:collection/collection.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:zuraffa_ui/src/components/disabled.dart';
import 'package:zuraffa_ui/src/components/input.dart';
import 'package:zuraffa_ui/src/components/popover.dart';
import 'package:zuraffa_ui/src/components/separator.dart';
import 'package:zuraffa_ui/src/raw_components/focusable.dart';
import 'package:zuraffa_ui/src/raw_components/portal.dart';
import 'package:zuraffa_ui/src/theme/components/decorator.dart';
import 'package:zuraffa_ui/src/theme/components/select.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';
import 'package:zuraffa_ui/src/utils/debug_check.dart';
import 'package:zuraffa_ui/src/utils/extensions/text_style.dart';
import 'package:zuraffa_ui/src/utils/gesture_detector.dart';
import 'package:zuraffa_ui/src/utils/provider.dart';
part '../presentation/controllers/select_controller.dart';
part 'select/shad_select.dart';
part 'select/shad_select_state.dart';
part 'select/shad_option.dart';
part 'select/shad_option_state.dart';

/// Builder for the selected option widget in [ShadSelect].
typedef ShadSelectedOptionBuilder<T> =
    Widget Function(
      BuildContext context,
      T value,
    );

/// Defines the different variants of the [ShadSelect] widget.
enum ShadSelectVariant { primary, search, multiple, multipleWithSearch }
