part of '../../components/time_picker.dart';

/// {@template ShadTimePickerController}
/// A controller for [ShadTimePicker] to manage the selected time.
///
/// Extends [ChangeNotifier] to provide reactive updates when the selected time
/// changes.
/// {@endtemplate}
class ShadTimePickerController extends ChangeNotifier {
  /// Creates a [ShadTimePickerController].
  ///
  /// Allows specifying initial hour, minute, second, and period.
  ShadTimePickerController({
    this.hour,
    this.minute,
    this.second,
    this.period,
  });

  /// Creates a [ShadTimePickerController] initialized with a [ShadTimeOfDay]
  /// object.
  ShadTimePickerController.fromTimeOfDay(ShadTimeOfDay? timeOfDay)
    : hour = timeOfDay?.hour,
      minute = timeOfDay?.minute,
      second = timeOfDay?.second,
      period = timeOfDay?.period;

  /// {@template ShadTimePickerController.hour}
  /// The selected hour.
  /// {@endtemplate}
  int? hour;

  /// {@template ShadTimePickerController.minute}
  /// The selected minute.
  /// {@endtemplate}
  int? minute;

  /// {@template ShadTimePickerController.second}
  /// The selected second.
  /// {@endtemplate}
  int? second;

  /// {@template ShadTimePickerController.period}
  /// The selected day period (AM/PM).
  /// {@endtemplate}
  ShadDayPeriod? period;

  /// Returns the current [ShadTimeOfDay] value from the controller.
  ///
  /// Returns `null` if any of hour, minute, or second are null.
  ShadTimeOfDay? get value {
    if (hour == null || minute == null || second == null) return null;
    return ShadTimeOfDay(
      hour: hour!,
      minute: minute!,
      second: second!,
      period: period,
    );
  }

  set value(ShadTimeOfDay? value) {
    hour = value?.hour;
    minute = value?.minute;
    second = value?.second;
    period = value?.period;
    notifyListeners();
  }

  /// Sets the hour and notifies listeners.
  void setHour(int? hour) {
    if (this.hour == hour) return;
    this.hour = hour;
    notifyListeners();
  }

  /// Sets the minute and notifies listeners.
  void setMinute(int? minute) {
    if (this.minute == minute) return;
    this.minute = minute;
    notifyListeners();
  }

  /// Sets the second and notifies listeners.
  void setSecond(int? second) {
    if (this.second == second) return;
    this.second = second;
    notifyListeners();
  }

  /// Sets the day period (AM/PM) and notifies listeners.
  void setDayPeriod(ShadDayPeriod? period) {
    if (this.period == period) return;
    this.period = period;
    notifyListeners();
  }
}
