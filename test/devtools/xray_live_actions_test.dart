// Issue 282: the X-Ray tap reaches the framework under the live test binding.
//
// `IntegrationTestWidgetsFlutterBinding` extends
// `LiveTestWidgetsFlutterBinding`, whose `handlePointerEvent` override routes a
// default (device-source) event to `deviceEventDispatcher` instead of the
// framework's gesture pipeline. A raw
// `GestureBinding.instance.handlePointerEvent` call therefore never fires the
// tapped button's `onTap` on a real device, while `tester.tap` (test source)
// does. This file binds the live binding explicitly, so the synthetic-tap
// dispatch is exercised against the same binding an on-device integration test
// uses — without needing a device or simulator.
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_actions.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';

/// Runs [request] while pumping the live binding's frames.
///
/// The live binding only paints a frame when a pump asks for one, so an action
/// that awaits `endOfFrame` settles only between pumps.
Future<Map<String, Object?>> _actLive(
  WidgetTester tester,
  ZfaXrayElementActionHandler handler,
  Map<String, Object?> request,
) async {
  final pending = handler.act(request);
  Map<String, Object?>? answer;
  unawaited(pending.then<void>((value) => answer = value));
  for (var attempt = 0; attempt < 400 && answer == null; attempt++) {
    await tester.pump(const Duration(milliseconds: 25));
  }
  expect(
    answer,
    isNotNull,
    reason: '${request['action']} did not settle after 400 pumped frames',
  );
  return answer!;
}

Map<String, Object?> _node(
  ZfaXrayElementActionHandler handler,
  String contractId,
) {
  final matches =
      handler.query(<String, Object?>{'contractId': contractId})['matches']!
          as List<Map<String, Object?>>;
  expect(matches, isNotEmpty, reason: 'no X-Ray node matches $contractId');
  return matches.first;
}

class _LiveTapHarness extends StatefulWidget {
  const _LiveTapHarness();

  @override
  State<_LiveTapHarness> createState() => _LiveTapHarnessState();
}

class _LiveTapHarnessState extends State<_LiveTapHarness> {
  int _taps = 0;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: ZfaContractMarker(
        contractId: 'live.counter',
        child: GestureDetector(
          onTap: () => setState(() => _taps++),
          child: Text('taps $_taps'),
        ),
      ),
    );
  }
}

void main() {
  final binding = LiveTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('tap fires the button on the live device-path binding', (
    tester,
  ) async {
    expect(WidgetsBinding.instance, same(binding));
    await tester.pumpWidget(const _LiveTapHarness());
    final root = tester.element(find.byType(_LiveTapHarness));
    final handler = ZfaXrayElementActionHandler(() => root);

    final result = await _actLive(tester, handler, <String, Object?>{
      'action': 'tap',
      'contractId': 'live.counter',
    });

    expect(result['ok'], isTrue, reason: '${result['error']}');
    expect(_node(handler, 'live.counter')['resolvedText'], 'taps 1');
  });
}
