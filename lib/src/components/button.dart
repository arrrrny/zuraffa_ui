import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:zuraffa_ui/src/presentation/controllers/states_controller.dart';
import 'package:zuraffa_ui/src/raw_components/focusable.dart';
import 'package:zuraffa_ui/src/theme/components/button.dart';
import 'package:zuraffa_ui/src/theme/components/button_sizes.dart';
import 'package:zuraffa_ui/src/theme/components/decorator.dart';
import 'package:zuraffa_ui/src/theme/data.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';
import 'package:zuraffa_ui/src/utils/debug_check.dart';
import 'package:zuraffa_ui/src/utils/gesture_detector.dart';
import 'package:zuraffa_ui/src/utils/separated_iterable.dart';

part 'button/shad_button.dart';
part 'button/shad_button_docs.dart';
part 'button/shad_button_state.dart';

/// Variants available for the [ShadButton] widget.
enum ShadButtonVariant {
  primary,
  destructive,
  outline,
  secondary,
  ghost,
  link,
}

/// Size options available for the [ShadButton] widget.
enum ShadButtonSize {
  regular,
  sm,
  lg,
}
