import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_ui/src/app.dart';
import 'package:zuraffa_ui/src/components/button.dart';
import 'package:zuraffa_ui/src/components/calendar.dart'; // Adjust import path based on your project structure
import 'package:zuraffa_ui/src/components/icon_button.dart';
import 'package:zuraffa_ui/src/utils/extensions/date_time.dart';

void main() {
  // Helper method to create a test widget wrapped in ShadApp and Scaffold
  Widget createTestWidget(Widget child) {
    return ShadApp(
      home: Scaffold(
        body: child,
      ),
    );
  }

  group('ShadCalendar', () {
    testWidgets('renders single variant correctly', (
      WidgetTester tester,
    ) async {
      // #536: pinned to a fixed date — no host wall clock, so the test
      // cannot flake across month/year boundaries.
      final initialMonth = DateTime(2026, 6);
      await tester.pumpWidget(
        createTestWidget(
          ShadCalendar(
            initialMonth: initialMonth,
          ),
        ),
      );

      // Check the pinned month is displayed in the header
      expect(find.text('June 2026'), findsOneWidget);

      // Check navigation buttons are present
      expect(find.byType(ShadIconButton), findsNWidgets(2));

      // Check weekday names are rendered (default 7 days)
      expect(find.byType(GridView), findsOneWidget);

      // Find the Column containing the calendar month (header, weekdays, grid)
      final monthColumnFinder = find.ancestor(
        of: find.byType(GridView).first,
        matching: find.byType(Column),
      );
      expect(monthColumnFinder, findsOneWidget);

      // Find the Row within the Column that has exactly 7 Text children
      // (weekdays)
      final weekdayRowFinder = find.descendant(
        of: monthColumnFinder,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Row &&
              tester
                      .widgetList(
                        find.descendant(
                          of: find.byWidget(widget),
                          matching: find.byType(Text),
                        ),
                      )
                      .length ==
                  7,
          description: 'Row with 7 Text children (weekdays)',
        ),
      );
      expect(weekdayRowFinder, findsOneWidget);

      final weekdayTexts = tester.widgetList(
        find.descendant(
          of: weekdayRowFinder,
          matching: find.byType(Text),
        ),
      );
      expect(weekdayTexts.length, 7); // 7 weekdays
    });

    // #536: deterministic leap-year boundary — February 2024 has 29 days,
    // so days 1-29 render and 30/31 do not.
    testWidgets('renders 29 days for leap-year February 2024', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          ShadCalendar(
            initialMonth: DateTime(2024, 2),
            showOutsideDays: false,
          ),
        ),
      );

      expect(find.text('February 2024'), findsOneWidget);
      for (var day = 1; day <= 29; day++) {
        expect(find.text('$day'), findsOneWidget, reason: 'day $day');
      }
      // A 29-day month must not render a 30th or 31st.
      expect(find.text('30'), findsNothing);
      expect(find.text('31'), findsNothing);
    });

    // #536 adversarial edge: the same month in a non-leap year has 28 days —
    // proves the 29 above is the leap year, not a fixed grid size.
    testWidgets('renders 28 days for non-leap February 2023', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          ShadCalendar(
            initialMonth: DateTime(2023, 2),
            showOutsideDays: false,
          ),
        ),
      );

      expect(find.text('February 2023'), findsOneWidget);
      for (var day = 1; day <= 28; day++) {
        expect(find.text('$day'), findsOneWidget, reason: 'day $day');
      }
      expect(find.text('29'), findsNothing);
    });

    testWidgets('renders multiple variant correctly', (
      WidgetTester tester,
    ) async {
      final now = DateTime(2024);
      await tester.pumpWidget(
        createTestWidget(
          ShadCalendar.multiple(
            initialMonth: DateTime(2024),
            selected: const [],
          ),
        ),
      );

      // Check if the current month is displayed
      final monthYearText = DateFormat('MMMM y').format(now.startOfMonth);
      expect(find.text(monthYearText), findsOneWidget);

      // Check basic layout (GridView for days)
      expect(find.byType(GridView), findsOneWidget);
    });

    testWidgets('renders range variant correctly', (WidgetTester tester) async {
      final now = DateTime(2024);
      await tester.pumpWidget(
        createTestWidget(
          ShadCalendar.range(
            initialMonth: DateTime(2024),
          ),
        ),
      );

      // Check if the current month is displayed
      final monthYearText = DateFormat('MMMM y').format(now.startOfMonth);
      expect(find.text(monthYearText), findsOneWidget);

      // Check basic layout (GridView for days)
      expect(find.byType(GridView), findsOneWidget);
    });

    testWidgets('displays initial month correctly', (
      WidgetTester tester,
    ) async {
      final initialMonth = DateTime(2023, 10);
      await tester.pumpWidget(
        createTestWidget(
          ShadCalendar(
            initialMonth: initialMonth,
          ),
        ),
      );

      // Check if the initial month is displayed
      final monthYearText = DateFormat('MMMM y').format(initialMonth);
      expect(find.text(monthYearText), findsOneWidget);

      // Check a specific date from October 2023 is rendered
      expect(find.text('15'), findsOneWidget);
    });

    testWidgets('selects date in single variant', (WidgetTester tester) async {
      DateTime? selectedDate;
      await tester.pumpWidget(
        createTestWidget(
          ShadCalendar(
            initialMonth: DateTime(2024),
            onChanged: (date) => selectedDate = date,
          ),
        ),
      );

      // Tap a day button (e.g., day 15)
      await tester.tap(find.text('15'));
      await tester.pumpAndSettle();

      // Verify onChanged was called with the selected date
      expect(selectedDate, isNotNull);
      expect(selectedDate!.day, 15);

      // Check the selected day button has the primary variant
      final selectedButtonFinder = find.ancestor(
        of: find.text('15'),
        matching: find.byType(ShadButton),
      );
      final selectedButton = tester.widget<ShadButton>(selectedButtonFinder);
      expect(selectedButton.variant, ShadButtonVariant.primary);
    });

    testWidgets('selects multiple dates in multiple variant', (
      WidgetTester tester,
    ) async {
      var selectedDates = <DateTime>[];
      await tester.pumpWidget(
        createTestWidget(
          ShadCalendar.multiple(
            initialMonth: DateTime(2024),
            onChanged: (dates) => selectedDates = dates,
          ),
        ),
      );

      // Tap two days (e.g., 15 and 16)
      await tester.tap(find.text('15'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('16'));
      await tester.pumpAndSettle();

      // Verify onMultipleChanged was called with both dates
      expect(selectedDates.length, 2);
      expect(selectedDates.any((d) => d.day == 15), true);
      expect(selectedDates.any((d) => d.day == 16), true);
    });

    testWidgets('selects date range in range variant', (
      WidgetTester tester,
    ) async {
      ShadDateTimeRange? selectedRange;
      await tester.pumpWidget(
        createTestWidget(
          ShadCalendar.range(
            initialMonth: DateTime(2024),
            onChanged: (range) => selectedRange = range,
          ),
        ),
      );

      // Tap start and end days (e.g., 10 and 15)
      await tester.tap(find.text('10'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('15'));
      await tester.pumpAndSettle();

      // Verify onRangeChanged was called with the range
      expect(selectedRange, isNotNull);
      expect(selectedRange!.start!.day, 10);
      expect(selectedRange!.end!.day, 15);

      // Check start and end buttons have the selected variant
      final startButtonFinder = find.ancestor(
        of: find.text('10'),
        matching: find.byType(ShadButton),
      );
      final endButtonFinder = find.ancestor(
        of: find.text('15'),
        matching: find.byType(ShadButton),
      );
      expect(
        tester.widget<ShadButton>(startButtonFinder).variant,
        ShadButtonVariant.primary,
      );
      expect(
        tester.widget<ShadButton>(endButtonFinder).variant,
        ShadButtonVariant.primary,
      );
    });

    testWidgets('navigates to previous and next months', (
      WidgetTester tester,
    ) async {
      final initialMonth = DateTime(2023, 10);
      await tester.pumpWidget(
        createTestWidget(
          ShadCalendar(
            initialMonth: initialMonth,
          ),
        ),
      );

      // Check initial month
      expect(find.text('October 2023'), findsOneWidget);

      // Tap forward navigation button
      final forwardButtonFinder = find.byIcon(LucideIcons.chevronRight);
      await tester.tap(forwardButtonFinder);
      await tester.pumpAndSettle();

      // Check next month
      expect(find.text('November 2023'), findsOneWidget);

      // Tap back navigation button
      final backButtonFinder = find.byIcon(LucideIcons.chevronLeft);
      await tester.tap(backButtonFinder);
      await tester.pumpAndSettle();

      // Check previous month
      expect(find.text('October 2023'), findsOneWidget);
    });
    group('Keyboard navigation', () {
      /// True when the day button for [dayText] currently holds keyboard focus.
      /// Detects focus via the focused button (FocusManager) rather than the day
      /// text node's semantics flag: the a5f3ec52 button semantics restructure
      /// moved that flag off the text node, while real focus still lands on the
      /// day button and arrow keys move it between days.
      bool _isDayFocused(WidgetTester tester, String dayText) {
        final f = FocusManager.instance.primaryFocus;
        if (f == null) return false;
        final el = f.context is Element ? f.context as Element : null;
        if (el == null) return false;
        Element? focusedBtn;
        el.visitAncestorElements((e) {
          if (e.widget is ShadButton) {
            focusedBtn = e;
            return false;
          }
          return true;
        });
        if (focusedBtn == null) return false;
        if (find.text(dayText).evaluate().isEmpty) return false;
        final textEl = tester.element(find.text(dayText).first);
        Element? dayBtn;
        textEl.visitAncestorElements((e) {
          if (e.widget is ShadButton) {
            dayBtn = e;
            return false;
          }
          return true;
        });
        return dayBtn != null && dayBtn == focusedBtn;
      }

      /// Press Tab until the target day button is focused
      Future<void> focusDay(
        WidgetTester tester,
        String dayText, {
        int maxTabs = 31,
      }) async {
        final finder = find.text(dayText).first;

        for (var i = 0; i < maxTabs; i++) {
          if (_isDayFocused(tester, dayText)) {
            return;
          }
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
        }

        // Final check
        expect(
          _isDayFocused(tester, dayText),
          isTrue,
          reason: 'Could not focus day $dayText after $maxTabs tabs',
        );
      }

      /// Press a key and pump
      Future<void> pressKey(WidgetTester tester, LogicalKeyboardKey key) async {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
      }

      /// Check if a day is focused — see _isDayFocused for why semantics are
      /// not used (the button semantics restructure moved the flag off the text).
      bool isFocused(WidgetTester tester, String dayText) =>
          _isDayFocused(tester, dayText);

      testWidgets('GIVEN a day button is focused '
          'AND right arrow key is pressed '
          'THEN focus moves to the next day', (WidgetTester tester) async {
        await tester.pumpWidget(
          createTestWidget(
            ShadCalendar(
              initialMonth: DateTime(2025, 9),
              showOutsideDays: false,
            ),
          ),
        );

        await focusDay(tester, '1');

        expect(isFocused(tester, '1'), isTrue);

        await pressKey(tester, LogicalKeyboardKey.arrowRight);

        expect(isFocused(tester, '2'), isTrue);
      });

      testWidgets('GIVEN a day button is focused '
          'AND left arrow key is pressed '
          'THEN focus moves to the previous day', (WidgetTester tester) async {
        await tester.pumpWidget(
          createTestWidget(
            ShadCalendar(
              initialMonth: DateTime(2025, 9),
              showOutsideDays: false,
            ),
          ),
        );

        await focusDay(tester, '1');

        expect(isFocused(tester, '1'), isTrue);

        await pressKey(tester, LogicalKeyboardKey.arrowRight);
        await pressKey(tester, LogicalKeyboardKey.arrowLeft);

        expect(isFocused(tester, '1'), isTrue);
      });

      testWidgets('GIVEN a day button is focused '
          'AND there is a day right above it '
          'AND arrow-up is pressed '
          'THEN focus moves to the day right above', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          createTestWidget(
            ShadCalendar(
              initialMonth: DateTime(2025, 9),
              showOutsideDays: false,
            ),
          ),
        );

        await focusDay(tester, '8');

        expect(isFocused(tester, '8'), isTrue);

        await pressKey(tester, LogicalKeyboardKey.arrowUp);

        expect(isFocused(tester, '1'), isTrue);
      });

      testWidgets('GIVEN a day button is focused '
          'AND there is a day right below it '
          'AND arrow-down is pressed '
          'THEN focus moves to the day below below', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          createTestWidget(
            ShadCalendar(
              initialMonth: DateTime(2025, 9),
              showOutsideDays: false,
            ),
          ),
        );

        await focusDay(tester, '1');

        expect(isFocused(tester, '1'), isTrue);

        await pressKey(tester, LogicalKeyboardKey.arrowDown);

        expect(isFocused(tester, '8'), isTrue);
      });
    });

    testWidgets('applies custom day button size correctly', (
      WidgetTester tester,
    ) async {
      const customDayButtonSize = 50.0;
      await tester.pumpWidget(
        createTestWidget(
          ShadCalendar(
            initialMonth: DateTime(2024),
            dayButtonSize: customDayButtonSize,
          ),
        ),
      );

      // Check a day button has the custom size
      final dayButtonFinder = find.ancestor(
        of: find.text('15'),
        matching: find.byType(ShadButton),
      );
      expect(dayButtonFinder, findsOneWidget);
      final dayButton = tester.widget<ShadButton>(dayButtonFinder);
      expect(dayButton.width, customDayButtonSize);
      expect(dayButton.height, customDayButtonSize);
    });

    testWidgets('displays week numbers when enabled', (
      WidgetTester tester,
    ) async {
      final date = DateTime(2025, 2);
      await tester.pumpWidget(
        createTestWidget(
          ShadCalendar(
            selected: DateTime(2024, 12),
            showWeekNumbers: true,
            initialMonth: DateTime(2024),
          ),
        ),
      );

      // Check week numbers header (#) is rendered
      expect(find.text('#'), findsOneWidget);

      // Check a week number is rendered (e.g., for the current week)
      final weekNumber = date.weekNumber.toString();
      // 2 because there is also the day button with the same text
      expect(find.text(weekNumber), findsNWidgets(2));

      // Check grid has 8 columns (7 days + 1 for week numbers)
      final gridFinder = find.byType(GridView);
      expect(gridFinder, findsWidgets);
      final grid = tester.widget<GridView>(gridFinder.first);
      expect(
        (grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount)
            .crossAxisCount,
        8,
      );
    });

    testWidgets('ShadCalendar matches goldens', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          ShadCalendar(
            initialMonth: DateTime(2024),
            fromMonth: DateTime(2023),
            toMonth: DateTime(2024, 12),
            hideNavigation: true,
            captionLayout: ShadCalendarCaptionLayout.label,
            showWeekNumbers: false,
            showOutsideDays: false,
            fixedWeeks: false,
            hideWeekdayNames: false,
          ),
        ),
      );

      expect(
        find.byType(ShadCalendar),
        matchesGoldenFile('goldens/calendar.png'),
      );
    });

    testWidgets('ShadCalendar hideNavigation false matches goldens', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          ShadCalendar(
            initialMonth: DateTime(2024),
            fromMonth: DateTime(2023),
            toMonth: DateTime(2024, 12),
            hideNavigation: false,
          ),
        ),
      );

      expect(
        find.byType(ShadCalendar),
        matchesGoldenFile('goldens/calendar_no_hide_navigation.png'),
      );
    });

    testWidgets('ShadCalendar showWeekNumbers matches goldens', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          ShadCalendar(
            initialMonth: DateTime(2024),
            fromMonth: DateTime(2023),
            toMonth: DateTime(2024, 12),
            showWeekNumbers: true,
          ),
        ),
      );

      expect(
        find.byType(ShadCalendar),
        matchesGoldenFile('goldens/calendar_show_week_numbers.png'),
      );
    });

    testWidgets('ShadCalendar fixedWeeks matches goldens', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          ShadCalendar(
            initialMonth: DateTime(2024),
            fromMonth: DateTime(2023),
            toMonth: DateTime(2024, 12),
            captionLayout: ShadCalendarCaptionLayout.label,
            fixedWeeks: true,
          ),
        ),
      );

      expect(
        find.byType(ShadCalendar),
        matchesGoldenFile('goldens/calendar_fixed_weeks.png'),
      );
    });

    testWidgets('ShadCalendar hideWeekdayNames matches goldens', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          ShadCalendar(
            initialMonth: DateTime(2024),
            fromMonth: DateTime(2023),
            toMonth: DateTime(2024, 12),
            captionLayout: ShadCalendarCaptionLayout.label,
            hideWeekdayNames: true,
          ),
        ),
      );

      expect(
        find.byType(ShadCalendar),
        matchesGoldenFile('goldens/calendar_hide_weekday_names.png'),
      );
    });

    testWidgets('ShadCalendar.multiple matches goldens', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          ShadCalendar.multiple(
            initialMonth: DateTime(2024),
            numberOfMonths: 2,
            fromMonth: DateTime(2024),
            toMonth: DateTime(2024, 12),
            min: 5,
            max: 10,
          ),
        ),
      );

      expect(
        find.byType(ShadCalendar),
        matchesGoldenFile('goldens/calendar_multiple.png'),
      );
    });

    testWidgets('ShadCalendar.range matches goldens', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          ShadCalendar.range(
            initialMonth: DateTime(2024),
            numberOfMonths: 2,
            fromMonth: DateTime(2024),
            toMonth: DateTime(2024, 12),
            min: 5,
            max: 10,
          ),
        ),
      );

      expect(
        find.byType(ShadCalendar),
        matchesGoldenFile('goldens/calendar_range.png'),
      );
    });
  });
}
