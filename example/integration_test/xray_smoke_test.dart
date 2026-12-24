// Issue 277: the macOS/simulator X-Ray smoke test.
//
// Boots the real example app, opens the dynamic catalog and drives the live
// element tree through the production X-Ray action handler: capture, `tap`,
// `enterText`, `scrollIntoView` and `waitIdle`.
//
//   flutter test integration_test/xray_smoke_test.dart -d macos
//   flutter test integration_test/xray_smoke_test.dart -d <ios-simulator-id>
//
// The macOS platform folder is not committed: `flutter create --platforms=macos .`
// generates it on demand inside `example/`.
//
// Verified green on macOS 26.7.3 / Flutter 3.50.1 (issue #281):
//   cd example
//   flutter create --platforms=macos .
//   flutter test integration_test/xray_smoke_test.dart -d macos
//   → 00:05 +1: All tests passed!
import 'package:example/main.dart' as app;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_actions.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';

import 'xray_smoke_actions.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('X-Ray proves capture + tap/enterText/scrollIntoView/waitIdle', (
    tester,
  ) async {
    app.main();
    await tester.pumpAndSettle();

    // Open the catalog page: the screen whose document carries the contract
    // ids the X-Ray actions address.
    await tester.tap(find.text('DynamicCatalog'));
    await pumpUntilFound(
      tester,
      find.byWidgetPredicate(
        (widget) =>
            widget is ZfaContractMarker && widget.contractId == 'catalog.page',
      ),
    );

    final root = tester.element(find.byType(app.DynamicCatalogPage));
    final handler = ZfaXrayElementActionHandler(() => root);
    await runXraySmoke(tester, handler);
  });
}
