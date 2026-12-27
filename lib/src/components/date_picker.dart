import 'dart:ui';

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart' as intl;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:zuraffa_ui/src/components/button.dart';
import 'package:zuraffa_ui/src/components/calendar.dart';
import 'package:zuraffa_ui/src/components/popover.dart';
import 'package:zuraffa_ui/src/i18n/localizations_delegate.dart';
import 'package:zuraffa_ui/src/presentation/controllers/states_controller.dart';
import 'package:zuraffa_ui/src/raw_components/portal.dart';
import 'package:zuraffa_ui/src/theme/components/decorator.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';
import 'package:zuraffa_ui/src/utils/extensions/date_time.dart';
import 'package:zuraffa_ui/src/utils/extensions/text_style.dart';
import 'package:zuraffa_ui/src/utils/gesture_detector.dart';

part 'date_picker/widget_base.dart';
part 'date_picker/widget.dart';
part 'date_picker/state.dart';

/// Variants available for the [ShadDatePicker] widget.
enum ShadDatePickerVariant { single, range }
