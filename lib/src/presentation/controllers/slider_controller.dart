part of '../../components/slider.dart';

/// {@template ShadSliderController}
/// A controller for the [ShadSlider] widget, managing its value.
///
/// Extends [ValueNotifier] to provide reactive updates when the slider value
/// changes.
/// {@endtemplate}
class ShadSliderController extends ValueNotifier<double> {
  /// Creates a [ShadSliderController] with an initial value.
  ShadSliderController({
    required double initialValue,
  }) : super(initialValue);
}
