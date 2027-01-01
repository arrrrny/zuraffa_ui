import 'package:flutter_test/flutter_test.dart';
import 'package:playground/pages/divider.dart';
import 'package:zuraffa_ui/zfa.dart';

void main() {
  testWidgets('SeparatorPage renders a horizontal separator', (tester) async {
    await tester.pumpWidget(
      ShadApp(
        home: const SeparatorPage(style: ShadSeparatorVariant.horizontal),
      ),
    );
    expect(find.byType(ShadSeparator), findsOneWidget);
  });
}
