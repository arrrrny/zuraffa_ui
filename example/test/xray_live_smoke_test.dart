// Issue 282: the dynamic catalog smoke under the live test binding.
//
// `example/test/xray_smoke_test.dart` runs the same sequence in the headless
// binding; this twin binds `LiveTestWidgetsFlutterBinding` — the binding
// `IntegrationTestWidgetsFlutterBinding` extends on a device — so the
// `catalog.draft.save` tap is proven to reach the button's intent dispatch on
// the same device path without needing a device or simulator.
import 'package:example/main.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_ui/src/app.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_actions.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';
import 'package:zuraffa_ui/src/theme/data.dart';

import '../integration_test/xray_smoke_actions.dart';

void main() {
  LiveTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('X-Ray smoke passes on the live device-path binding', (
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
