// Widget-level verification of the signal-backed audit bus.
//
// The bus used to be a ChangeNotifier; it is now a ZfaSignal, so the three
// paths a consumer can take must be covered at the widget layer:
//
//  * signal-driven rebuild: a write rebuilds every signal subscriber;
//  * const-construct: a const subtree is preserved across that rebuild;
//  * compose: several independent subscribers (and the chrome) compose over
//    the same signal and all observe one write.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/zuraffa_ui.dart';

Widget _app(Widget child) => Directionality(
  textDirection: TextDirection.ltr,
  child: child,
);

void main() {
  testWidgets('a report rebuilds the signal subscriber', (tester) async {
    final bus = ZfaAuditBus();
    addTearDown(bus.dispose);
    var builds = 0;

    await tester.pumpWidget(
      _app(
        ZfaSignalBuilder<List<ZfaContractViolation>>(
          signal: bus.violations,
          builder: (context, violations) {
            builds++;
            return Text('${violations.length}');
          },
        ),
      ),
    );
    expect(find.text('0'), findsOneWidget);
    expect(builds, 1);

    bus.report(ZfaContractViolation(code: 'a', message: 'first'));
    await tester.pump();
    expect(find.text('1'), findsOneWidget);
    expect(builds, 2);

    bus.clear();
    await tester.pump();
    expect(find.text('0'), findsOneWidget);
    expect(builds, 3);
  });

  testWidgets('a const subtree survives the signal rebuild', (tester) async {
    final bus = ZfaAuditBus();
    addTearDown(bus.dispose);
    const child = SizedBox(key: Key('const-child'));

    await tester.pumpWidget(
      _app(
        ZfaViolationChrome(
          bus: bus,
          child: ZfaSignalBuilder<List<ZfaContractViolation>>(
            signal: bus.violations,
            builder: (context, violations) =>
                violations.isEmpty ? child : const SizedBox(key: Key('hit')),
          ),
        ),
      ),
    );
    expect(find.byKey(const Key('const-child')), findsOneWidget);

    bus.report(ZfaContractViolation(code: 'a', message: 'boom'));
    await tester.pump();
    expect(find.byKey(const Key('hit')), findsOneWidget);
    expect(find.textContaining('boom'), findsOneWidget);
  });

  testWidgets('several subscribers compose over one signal', (tester) async {
    final bus = ZfaAuditBus();
    addTearDown(bus.dispose);
    var left = 0;
    var right = 0;

    await tester.pumpWidget(
      _app(
        Column(
          children: [
            ZfaSignalBuilder<List<ZfaContractViolation>>(
              signal: bus.violations,
              builder: (context, violations) {
                left++;
                return Text('left ${violations.length}');
              },
            ),
            ZfaSignalBuilder<List<ZfaContractViolation>>(
              signal: bus.violations,
              builder: (context, violations) {
                right++;
                return Text('right ${violations.length}');
              },
            ),
          ],
        ),
      ),
    );
    expect((left, right), (1, 1));

    bus.report(ZfaContractViolation(code: 'a', message: 'one'));
    await tester.pump();
    expect(find.text('left 1'), findsOneWidget);
    expect(find.text('right 1'), findsOneWidget);
    expect((left, right), (2, 2));
  });
}
