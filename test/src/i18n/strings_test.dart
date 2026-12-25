import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_ui/zfa.dart';

void main() {
  group('ShadLocale', () {
    // Every locale loads through `build()`: a non-base locale is a deferred
    // library, so `buildSync()` throws until `build()` has loaded it (#177).
    test('every locale builds asynchronously to its own locale', () async {
      for (final locale in ShadLocale.values) {
        final data = await locale.build();
        expect(data.$meta.locale, locale, reason: locale.name);
      }
    });
  });
}
