// Primary-barrel surface guard for the engine enums issue #360 exports.
//
// Imports ONLY `package:zuraffa_ui/zuraffa_ui.dart`. Every name below must be
// reachable from the primary barrel alone; removing an export breaks this
// test at compile time, which is the regression it exists to catch.
//
// Note: the other three #360 flags (`ShadTheme`, `ShadThemeData`,
// `ShadToasterState`) are deliberately NOT exported — they are typedef
// targets of the identified `Zfa*` aliases and exporting them raw cascades
// their public theme surface into the barrel (the repo-rejected widening
// dead end). They are tracked as a documented blocker instead. The eight
// hand-written private types that leaked into public signatures were made
// public and are covered by the `api_summary --check` gate (before: listed
// under non-public types; after: gone, leaving only the generated `_$*`
// mixin bases).
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_ui/zuraffa_ui.dart';

void main() {
  test('primary barrel exports the 2 leaf engine enums named by #360', () {
    final engineTypes = <Type>[ShadButtonSize, ShadButtonVariant];
    expect(engineTypes, hasLength(2));
  });
}
