import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_ui/zfa.dart';

// Deferred locale loading (#177): load every locale once in `setUpAll`,
// outside the widget-test zone, so no test body races a first-time deferred
// load. The RTL matrix (`test/accessibility/rtl_directional_matrix_test.dart`)
// never preloads, so it is what catches a delegate that falls back to
// `buildSync()`.
void main() {
  setUpAll(() async {
    for (final locale in ShadLocale.values) {
      await locale.build();
    }
  });

  group('GlobalShadLocalizations', () {
    testWidgets('a non-English locale resolves after its deferred load', (
      tester,
    ) async {
      await tester.pumpWidget(
        ShadApp(
          locale: const Locale('it'),
          supportedLocales: const [Locale('it')],
          home: Builder(
            builder: (context) =>
                Text(ShadLocalizations.of(context).input.copy),
          ),
        ),
      );

      // Non-base locales are deferred libraries (#177): they load on demand
      // instead of being compiled into the first frame.
      await tester.pumpAndSettle();
      expect(find.text('Copia'), findsOneWidget);
    });
  });

  const delegate = GlobalShadLocalizations.delegate;

  test('resolves RTL locales by exact locale', () async {
    for (final locale in const [
      Locale('ar'),
      Locale('he'),
      Locale('fa'),
      Locale('ur'),
    ]) {
      final data = await delegate.load(locale);
      expect(data.$meta.locale.languageCode, locale.languageCode);
    }
  });

  test('resolves a country-qualified locale by language', () async {
    final data = await delegate.load(const Locale('ar', 'EG'));
    expect(data.$meta.locale, ShadLocale.ar);
  });

  test('falls back to the base locale for an unknown language', () async {
    final data = await delegate.load(const Locale('xx'));
    expect(data.$meta.locale, ShadLocale.en);
  });
}
