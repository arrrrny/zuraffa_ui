part of '../time_picker.dart';

/// Whether the TimeOfDay is before or after noon.
enum ShadDayPeriod {
  /// Ante meridiem (before noon).
  am,

  /// Post meridiem (after noon).
  pm,
}

/// Represents a time of day, including hour, minute, and second, and optionally period (AM/PM).
@immutable
class ShadTimeOfDay {
  /// Creates a time of day.
  ///
  /// The [hour] argument must be between 0 and 23, inclusive. The [minute]
  /// argument must be between 0 and 59, inclusive.
  const ShadTimeOfDay({
    required this.hour,
    required this.minute,
    required this.second,
    ShadDayPeriod? period,
  }) : _period = period;

  /// Creates a time of day based on the given time.
  ///
  /// The [hour] is set to the time's hour and the [minute] is set to the time's
  /// minute in the timezone of the given [DateTime].
  ShadTimeOfDay.fromDateTime(DateTime time)
    : hour = time.hour,
      minute = time.minute,
      second = time.second,
      _period = null;

  /// Creates a time of day based on the current time.
  ///
  /// The [hour] is set to the current hour, the [minute] is set to the
  /// current minute in the local time zone and the [second] is set to the
  /// current second.
  ShadTimeOfDay.now() : this.fromDateTime(DateTime.now());

  /// The selected hour, in 24 hour time from 0..23.
  final int hour;

  /// The selected minute.
  final int minute;

  /// The selected second.
  final int second;

  /// The selected period of the day.
  final ShadDayPeriod? _period;

  /// Whether this time of day is before or after noon.
  ShadDayPeriod get period =>
      _period ??
      (hour < ShadTimeOfDay.hoursPerPeriod
          ? ShadDayPeriod.am
          : ShadDayPeriod.pm);

  /// The number of hours in one day, i.e. 24.
  static const int hoursPerDay = 24;

  /// The number of hours in one day period (see also [ShadDayPeriod]), i.e. 12.
  static const int hoursPerPeriod = 12;

  /// The number of minutes in one hour, i.e. 60.
  static const int minutesPerHour = 60;

  @override
  bool operator ==(Object other) {
    return other is ShadTimeOfDay &&
        other.hour == hour &&
        other.minute == minute &&
        other.second == second &&
        other.period == period;
  }

  @override
  int get hashCode => Object.hash(hour, minute, second, period);

  @override
  String toString() {
    String addLeadingZeroIfNeeded(int value) {
      return value.toString().padLeft(2, '0');
    }

    final hourLabel = addLeadingZeroIfNeeded(hour);
    final minuteLabel = addLeadingZeroIfNeeded(minute);
    final secondLabel = addLeadingZeroIfNeeded(second);

    var s = '$ShadTimeOfDay($hourLabel:$minuteLabel:$secondLabel';

    if (_period != null) {
      s += ' ${_period.name.toUpperCase()}';
    }
    return s += ')';
  }

  ShadTimeOfDay copyWith({
    int? hour,
    int? minute,
    int? second,
    ShadDayPeriod? period,
  }) {
    return ShadTimeOfDay(
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      second: second ?? this.second,
      period: period ?? this.period,
    );
  }
}

/// Enum representing different variants of [ShadTimePicker].
enum ShadTimePickerVariant {
  /// Primary variant with 24-hour format.
  primary,

  /// Variant with AM/PM period selection and 12-hour format.
  period,
}
