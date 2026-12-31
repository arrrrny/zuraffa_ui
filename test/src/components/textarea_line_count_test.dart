import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_ui/src/app.dart';
import 'package:zuraffa_ui/src/components/input.dart';
import 'package:zuraffa_ui/src/components/textarea.dart';
import 'package:zuraffa_ui/src/theme/data.dart';
import 'package:zuraffa_ui/src/theme/text_theme/theme.dart';

/// A text theme that is not merged with the default (`canMerge: false`), so
/// the effective `muted` style — and therefore the textarea's effective style
/// — keeps `height: null`. That drives `_calculateLineCount` down its
/// `20 / 4` fallback path (issue #518).
ShadTextTheme _heightNullMutedTextTheme() {
  final defaults = ShadTextTheme(
    muted: const TextStyle(fontSize: 14), // height: null
  );
  return ShadTextTheme.custom(
    canMerge: false,
    h1Large: defaults.h1Large,
    h1: defaults.h1,
    h2: defaults.h2,
    h3: defaults.h3,
    h4: defaults.h4,
    p: defaults.p,
    blockquote: defaults.blockquote,
    table: defaults.table,
    list: defaults.list,
    lead: defaults.lead,
    large: defaults.large,
    small: defaults.small,
    muted: const TextStyle(fontSize: 14), // height: null
    family: defaults.family,
  );
}

Widget _harness(Widget child) => ShadApp(
  theme: ShadThemeData(textTheme: _heightNullMutedTextTheme()),
  home: Scaffold(body: child),
);

void main() {
  group('ShadTextarea line count fallback (#518)', () {
    testWidgets('uses the 20/14 line height, not 20/4, when height is null', (
      tester,
    ) async {
      await tester.pumpWidget(_harness(const ShadTextarea(minHeight: 200)));

      final input = tester.widget<ShadInput>(find.byType(ShadInput));
      // Unfixed: 14 * (20/4)  = 70px/line -> (200/70).floor() = 2
      // Fixed:   14 * (20/14) = 20px/line -> (200/20).floor() = 10
      expect(input.maxLines, 10);
      expect(input.minLines, 10);
    });

    testWidgets('scales the count for a shorter textarea (minHeight 100)', (
      tester,
    ) async {
      await tester.pumpWidget(_harness(const ShadTextarea(minHeight: 100)));

      final input = tester.widget<ShadInput>(find.byType(ShadInput));
      // Unfixed: (100/70).floor() = 1
      // Fixed:   (100/20).floor() = 5
      expect(input.maxLines, 5);
      expect(input.minLines, 5);
    });
  });
}
