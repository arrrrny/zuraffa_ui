import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:zuraffa_ui/src/components/button.dart';
import 'package:zuraffa_ui/src/components/icon_button.dart';
import 'package:zuraffa_ui/src/components/select.dart';
import 'package:zuraffa_ui/src/theme/components/decorator.dart';
import 'package:zuraffa_ui/src/theme/data.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';
import 'package:zuraffa_ui/src/utils/border.dart';
import 'package:zuraffa_ui/src/utils/extensions/date_time.dart';
import 'package:zuraffa_ui/src/utils/extensions/text_style.dart';

part 'calendar/state_build.dart';
part 'calendar/state_column.dart';
part 'calendar/state_core.dart';
part 'calendar/widget.dart';

/// Encapsulates a start and end [DateTime] that represent the range of dates.
///
/// The range includes the [start] and [end] dates. The [start] and [end] dates
/// may be equal to indicate a date range of a single day. The [start] date must
/// not be after the [end] date.
@immutable
class ShadDateTimeRange {
  /// Creates a date range for the given start and end [DateTime].
  const ShadDateTimeRange({
    this.start,
    this.end,
  });

  /// The start of the range of dates.
  final DateTime? start;

  /// The end of the range of dates.
  final DateTime? end;

  /// Returns a [Duration] of the time between [start] and [end].
  ///
  /// See [DateTime.difference] for more details.
  Duration? get duration =>
      start == null || end == null ? null : end!.difference(start!);

  @override
  bool operator ==(Object other) {
    if (other.runtimeType != runtimeType) {
      return false;
    }
    return other is ShadDateTimeRange &&
        other.start == start &&
        other.end == end;
  }

  @override
  int get hashCode => Object.hashAll([start, end]);

  @override
  String toString() => 'ShadDateTimeRange(start: $start, end $end)';
}

/// Represents the data model for a single month in the calendar.
///
/// Contains the month date, a list of dates to display, and the first date
/// shown.
@immutable
class ShadCalendarModel {
  /// Creates a calendar model for a specific month.
  const ShadCalendarModel({
    required this.month,
    required this.dates,
    required this.firstDateShown,
  });

  /// The month this model represents.
  final DateTime month;

  /// The list of dates to display, including nulls for hidden outside days.
  final List<DateTime?> dates;

  /// The first date shown in the grid, used for weekday alignment.
  final DateTime firstDateShown;

  @override
  int get hashCode => Object.hashAll([month, dates, firstDateShown]);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ShadCalendarModel &&
        other.month == month &&
        listEquals(other.dates, dates) &&
        other.firstDateShown == firstDateShown;
  }
}

/// Variants available for the [ShadCalendar] widget.
enum ShadCalendarVariant { single, multiple, range }

/// Caption layout options for the [ShadCalendar] widget.
enum ShadCalendarCaptionLayout {
  /// Displays the month and year as a label. Default value.
  label,

  /// Displays a dropdown with both months and years.
  dropdown,

  /// Displays a dropdown with the months only.
  dropdownMonths,

  /// Displays a dropdown with the years only.
  dropdownYears,
}

/// The calendar state. Its data, effective getters, enablement, lifecycle,
/// grid generation, default formatters and navigation live in the
/// _ShadCalendarStateBase mixin; build and the resolved options live in
/// _CalendarBuild, and the per-month column is a top-level builder under
/// `lib/src/components/calendar/` — all so no single file exceeds the
/// 600-LOC cap. This root stays the single library root.
class _ShadCalendarState extends State<ShadCalendar>
    with _ShadCalendarStateBase, _CalendarBuild {}
