// Issue #266: the programmatic X-Ray action hook.
//
// A driver addresses the mounted UI by contract id and acts on it: tap a
// button inside a row, enter text into an input, select an overlay option,
// scroll an offscreen item into view, then read the updated resolved text
// back through `query`. The release guard is asserted separately.
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_actions.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_tree.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';

class _ActionHarness extends StatefulWidget {
  const _ActionHarness();

  @override
  State<_ActionHarness> createState() => _ActionHarnessState();
}

class _ActionHarnessState extends State<_ActionHarness> {
  int _taps = 0;
  int _wideTaps = 0;
  bool _showOptions = false;
  String _selected = 'none';
  final TextEditingController _text = TextEditingController();
  final FocusNode _focus = FocusNode();

  /// An async-action-shaped rebuild: the frame lands outside the caller.
  void bumpTaps() => setState(() => _taps++);

  /// Schedules a frame with no state change (a continuously animating app).
  void scheduleFrame() => setState(() {});

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: const MediaQueryData(size: Size(400, 600)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            ZfaContractMarker(
              contractId: 'row.counter',
              child: GestureDetector(
                onTap: () => setState(() => _taps++),
                child: Text('taps $_taps'),
              ),
            ),
            ZfaContractMarker(
              contractId: 'row.wide',
              child: SizedBox(
                width: 300,
                height: 40,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () => setState(() => _wideTaps++),
                    child: Text('wide $_wideTaps'),
                  ),
                ),
              ),
            ),
            ZfaContractMarker(
              contractId: 'form.name',
              child: SizedBox(
                height: 40,
                child: EditableText(
                  controller: _text,
                  focusNode: _focus,
                  style: const TextStyle(color: Color(0xFF000000)),
                  cursorColor: const Color(0xFF000000),
                  backgroundCursorColor: const Color(0xFF000000),
                ),
              ),
            ),
            ZfaContractMarker(
              contractId: 'form.select',
              child: GestureDetector(
                onTap: () => setState(() => _showOptions = true),
                child: Text('selected $_selected'),
              ),
            ),
            if (_showOptions)
              ZfaContractMarker(
                contractId: 'overlay.options',
                child: Column(
                  children: <Widget>[
                    GestureDetector(
                      onTap: () => setState(() {
                        _selected = 'one';
                        _showOptions = false;
                      }),
                      child: const Text('option one'),
                    ),
                    GestureDetector(
                      onTap: () => setState(() {
                        _selected = 'two';
                        _showOptions = false;
                      }),
                      child: const Text('option two'),
                    ),
                  ],
                ),
              ),
            SizedBox(
              height: 200,
              child: SingleChildScrollView(
                child: Column(
                  children: <Widget>[
                    for (var index = 0; index < 50; index++)
                      ZfaContractMarker(
                        contractId: 'row.$index',
                        child: SizedBox(
                          height: 60,
                          child: Text('row $index'),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Map<String, Object?> _firstMatch(
  ZfaXrayElementActionHandler handler,
  Map<String, Object?> request,
) {
  final matches =
      handler.query(request)['matches']! as List<Map<String, Object?>>;
  return matches.first;
}

/// Runs [request] and pumps the frame the action schedules before it answers.
Future<Map<String, Object?>> _act(
  WidgetTester tester,
  ZfaXrayElementActionHandler handler,
  Map<String, Object?> request,
) async {
  final pending = handler.act(request);
  await tester.pump();
  return await pending;
}

void main() {
  Future<ZfaXrayElementActionHandler> pump(WidgetTester tester) async {
    await tester.pumpWidget(const _ActionHarness());
    // Resolve once: the handler is polled from inside `tester.pump`, and a
    // guarded tester API may not run while pump is still executing.
    final root = tester.element(find.byType(_ActionHarness));
    return ZfaXrayElementActionHandler(() => root);
  }

  group('ZfaXrayElementActionHandler', () {
    testWidgets('taps a button inside a row and reads the new text', (
      tester,
    ) async {
      final handler = await pump(tester);

      final result = await _act(tester, handler, <String, Object?>{
        'action': 'tap',
        'contractId': 'row.counter',
      });

      expect(result['ok'], isTrue, reason: '${result['error']}');
      expect(
        (result['node']! as Map<String, Object?>)['resolvedText'],
        'taps 1',
        reason: 'act answers the post-frame node',
      );
      expect(
        _firstMatch(handler, <String, Object?>{
          'contractId': 'row.counter',
        })['resolvedText'],
        'taps 1',
      );
    });

    testWidgets('taps the interactive descendant, not the marker center', (
      tester,
    ) async {
      final handler = await pump(tester);

      final result = await _act(tester, handler, <String, Object?>{
        'action': 'tap',
        'contractId': 'row.wide',
      });

      expect(result['ok'], isTrue, reason: '${result['error']}');
      expect(
        _firstMatch(handler, <String, Object?>{
          'contractId': 'row.wide',
        })['resolvedText'],
        'wide 1',
        reason: 'the marker is wider than the gesture handler',
      );
    });

    testWidgets('enters text into an input and reads it back', (tester) async {
      final handler = await pump(tester);

      final result = await _act(tester, handler, <String, Object?>{
        'action': 'enterText',
        'contractId': 'form.name',
        'text': 'hello xray',
      });

      expect(result['ok'], isTrue, reason: '${result['error']}');
      final match = _firstMatch(handler, <String, Object?>{
        'contractId': 'form.name',
      });
      expect(match['resolvedText'], 'hello xray');
      expect(match['resolvedValue'], 'hello xray');
      expect(match['interactiveActions'], contains('enterText'));
    });

    testWidgets('selects a dropdown option in an overlay', (tester) async {
      final handler = await pump(tester);

      final opened = await _act(tester, handler, <String, Object?>{
        'action': 'tap',
        'contractId': 'form.select',
      });
      expect(opened['ok'], isTrue, reason: '${opened['error']}');

      final selected = await _act(tester, handler, <String, Object?>{
        'action': 'select',
        'contractId': 'form.select',
        'option': 'option two',
      });

      expect(selected['ok'], isTrue, reason: '${selected['error']}');
      expect(
        _firstMatch(handler, <String, Object?>{
          'contractId': 'form.select',
        })['resolvedText'],
        'selected two',
      );
    });

    testWidgets('scrolls an offscreen item into view and reports its bounds', (
      tester,
    ) async {
      final handler = await pump(tester);

      final before = _firstMatch(handler, <String, Object?>{
        'contractId': 'row.40',
      });
      final beforeBounds = before['bounds']! as Map<String, Object?>;
      expect(beforeBounds['y']! as double, greaterThan(200));

      final result = await _act(tester, handler, <String, Object?>{
        'action': 'scrollIntoView',
        'contractId': 'row.40',
      });

      expect(result['ok'], isTrue, reason: '${result['error']}');
      final after = _firstMatch(handler, <String, Object?>{
        'contractId': 'row.40',
      });
      final afterBounds = after['bounds']! as Map<String, Object?>;
      expect(afterBounds['y']! as double, lessThan(600));
      expect(after['scrollable'], isTrue);
    });

    testWidgets('waitFor resolves once the text matches', (tester) async {
      final handler = await pump(tester);
      await _act(tester, handler, <String, Object?>{
        'action': 'tap',
        'contractId': 'row.counter',
      });

      final result = await handler.act(<String, Object?>{
        'action': 'waitFor',
        'contractId': 'row.counter',
        'text': 'taps 1',
      });

      expect(result['ok'], isTrue, reason: '${result['error']}');
    });

    testWidgets('waitFor times out on a selector that never matches', (
      tester,
    ) async {
      final handler = await pump(tester);

      final pending = handler.act(<String, Object?>{
        'action': 'waitFor',
        'contractId': 'missing.node',
        'timeoutMs': 64,
      });
      // Advance the fake clock past the poll interval and the timeout.
      await tester.pump(const Duration(milliseconds: 256));
      final result = await pending;

      expect(result['ok'], isFalse);
      expect(result['error'], contains('timed out'));
    });

    testWidgets('waitIdle settles the frame an async action schedules', (
      tester,
    ) async {
      final handler = await pump(tester);
      final state = tester.state<_ActionHarnessState>(
        find.byType(_ActionHarness),
      );
      // The shape of an async action: its rebuild lands in a later
      // microtask/timer, not inside the request that started it.
      unawaited(
        Future<void>.delayed(const Duration(milliseconds: 20), state.bumpTaps),
      );

      final pending = handler.act(<String, Object?>{'action': 'waitIdle'});
      var settled = false;
      unawaited(pending.then<void>((_) => settled = true));
      // A zero-duration pump flushes microtasks without advancing the clock:
      // a one-quiet-poll implementation would already have answered here, so
      // this pins the two-consecutive-poll contract.
      await tester.pump();
      expect(
        settled,
        isFalse,
        reason: 'waitIdle answered after one quiet poll',
      );
      // Advance past the async action AND the two quiet polls.
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 100));
      final result = await pending;

      expect(result['ok'], isTrue, reason: '${result['error']}');
      expect(result['action'], 'waitIdle');
      expect(
        state._taps,
        1,
        reason: 'waitIdle answered only after the async frame landed',
      );
    });

    testWidgets('waitIdle times out while frames keep being scheduled', (
      tester,
    ) async {
      final handler = await pump(tester);
      final state = tester.state<_ActionHarnessState>(
        find.byType(_ActionHarness),
      );
      final timer = Timer.periodic(const Duration(milliseconds: 10), (_) {
        state.scheduleFrame();
      });
      addTearDown(timer.cancel);

      final pending = handler.act(<String, Object?>{
        'action': 'waitIdle',
        'timeoutMs': 128,
      });
      for (var tick = 0; tick < 20; tick++) {
        await tester.pump(const Duration(milliseconds: 10));
      }
      final result = await pending;

      expect(result['ok'], isFalse);
      expect(result['error'], contains('timed out'));
    });

    testWidgets('a release-mode handler refuses and captures nothing', (
      tester,
    ) async {
      await tester.pumpWidget(const _ActionHarness());
      final handler = ZfaXrayElementActionHandler(
        () => tester.element(find.byType(_ActionHarness)),
        mode: ZfaXrayBuildMode.release,
      );

      final acted = await handler.act(<String, Object?>{
        'action': 'tap',
        'contractId': 'row.counter',
      });
      expect(acted['ok'], isFalse);
      expect(
        handler.query(<String, Object?>{'contractId': 'row.counter'}),
        <String, Object?>{'count': 0, 'matches': <Object?>[]},
      );
    });
  });
}
