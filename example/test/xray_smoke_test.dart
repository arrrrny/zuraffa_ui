// Issue 277: the headless twin of `integration_test/xray_smoke_test.dart`.
//
// The macOS/simulator run is the acceptance evidence; this twin runs the
// same X-Ray action sequence against the same example catalog page in the
// Flutter tester, so the sequence itself is proven on every host:
//
//   flutter test test/xray_smoke_test.dart
import 'package:example/main.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_ui/src/app.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_actions.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';
import 'package:zuraffa_ui/src/theme/data.dart';

import '../integration_test/xray_smoke_actions.dart';

void main() {
  testWidgets('X-Ray proves capture + tap/enterText/scrollIntoView/waitIdle', (
    tester,
  ) async {
    await tester.pumpWidget(
      ShadApp(
        debugShowCheckedModeBanner: false,
        theme: ShadThemeData(brightness: Brightness.light),
        home: const DynamicCatalogPage(),
      ),
    );
    await pumpUntilFound(
      tester,
      find.byWidgetPredicate(
        (widget) =>
            widget is ZfaContractMarker && widget.contractId == 'catalog.page',
      ),
    );

    final root = tester.element(find.byType(DynamicCatalogPage));
    final handler = ZfaXrayElementActionHandler(() => root);
    await runXraySmoke(tester, handler);
  });
}
