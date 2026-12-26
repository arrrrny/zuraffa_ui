// Regression for arrrrny/zuraffa_ui#360.
//
// The strict api_summary gate (zuraffa_ci 1.5.9, no flags) must stay green.
// Two re-exports close the #360 primary-barrel gaps without widening the
// engine surface: the `ZfaToasterState` alias (via `zfa_toaster.dart`) and a
// narrow `ShadTheme` re-export (via `zfa_theme.dart`). This file names both
// symbols ONLY through `package:zuraffa_ui/zuraffa_ui.dart`; if either re-export
// is dropped the file fails to compile — the red phase of this regression.

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_ui/zuraffa_ui.dart';

// Type-only references: the annotations resolve solely through the primary
// barrel above. Removing either export breaks this compile.
ZfaToasterState? _toasterState;
ShadTheme? _shadTheme;

void main() {
  group('the #360 barrel exports resolve from the primary barrel', () {
    test('ZfaToasterState and ShadTheme are exported by zuraffa_ui.dart', () {
      expect(_toasterState, isNull);
      expect(_shadTheme, isNull);
    });
  });
}
