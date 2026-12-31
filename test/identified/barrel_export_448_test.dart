// Regression for arrrrny/zuraffa_ui#448.
//
// A consumer importing ONLY package:zuraffa_ui/zuraffa_ui.dart must be able
// to call ZfaToaster.of(context).show(ZfaToast(...)). Before the #448 export
// ZfaToast is not reachable through the primary barrel, so this file does
// not compile — the red phase of this regression.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_ui/zuraffa_ui.dart';

void main() {
  testWidgets('ZfaToast shows through the primary barrel', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ZfaTheme(
          data: ZfaThemeData(),
          child: ZfaToaster(
            child: Builder(
              builder: (context) => GestureDetector(
                onTap: () =>
                    ZfaToaster.of(context)
                        .show(const ZfaToast(title: Text('Saved'))),
                child: const Text('save'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('save'));
    await tester.pump();
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Saved'), findsOneWidget);
  });
}
