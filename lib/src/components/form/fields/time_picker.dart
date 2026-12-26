import 'package:flutter/widgets.dart';
import 'package:zuraffa_ui/src/components/form/field.dart';
import 'package:zuraffa_ui/src/components/time_picker.dart';
import 'package:zuraffa_ui/src/theme/components/decorator.dart';

part 'time_picker/form_field.dart';

class ShadFormBuilderTimePickerState
    extends ShadFormBuilderFieldState<ShadTimePickerFormField, ShadTimeOfDay> {
  ShadTimePickerController? _controller;
  ShadTimePickerController get controller => widget.controller ?? _controller!;

  bool get showSeconds => widget.showSeconds ?? true;
  bool get showHours => widget.showHours ?? true;
  bool get showMinutes => widget.showMinutes ?? true;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _controller = _createInternalController();
    }
    _normalizeController(controller);
  }

  ShadTimePickerController _createInternalController() =>
      ShadTimePickerController.fromTimeOfDay(value ?? widget.initialValue);

  void _normalizeController(ShadTimePickerController controller) {
    controller.setHour(showHours ? controller.hour : 0);
    controller.setMinute(showMinutes ? controller.minute : 0);
    controller.setSecond(showSeconds ? controller.second : 0);
  }

  @override
  void reset() {
    super.reset();
    controller.value = initialValue;
  }

  @override
  void didUpdateWidget(
    covariant ShadTimePickerFormField oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      // The widget now supplies its own controller: drop the internal one.
      // Switching back to null allocates a fresh internal controller, seeded
      // from the current value and normalized exactly like `initState`.
      _controller?.dispose();
      _controller = null;
      if (widget.controller == null) {
        _controller = _createInternalController();
        _normalizeController(_controller!);
      }
    }
    if (oldWidget.showHours != widget.showHours) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        controller.setHour(showHours ? null : 0);
      });
    }
    if (oldWidget.showMinutes != widget.showMinutes) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        controller.setMinute(showMinutes ? null : 0);
      });
    }
    if (oldWidget.showSeconds != widget.showSeconds) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        controller.setSecond(showSeconds ? null : 0);
      });
    }
  }

  @override
  void dispose() {
    // Only the controller this state created is owned here; a controller
    // passed in by the widget belongs to the caller.
    _controller?.dispose();
    _controller = null;
    super.dispose();
  }
}
