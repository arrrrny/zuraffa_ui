// The X-Ray smoke sequence (arrrrny/zuraffa_ui#277).
//
// One sequence, two runners: `xray_smoke_test.dart` boots the real example
// app on a macOS/simulator target and `test/xray_smoke_test.dart` runs the
// same steps headlessly in the Flutter tester, so the actions are proven on
// every host while the device run proves the target.
//
// Every step goes through the production [ZfaXrayElementActionHandler] over
// the live root element, exactly as a generated `zfa_xray.dart` hook would
// forward it: capture the tree, then `tap`, `enterText`, `scrollIntoView`
// and `waitIdle`.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_actions.dart';

/// Runs one X-Ray request while pumping frames until it answers.
///
/// On a device the binding pumps by itself, but the headless tester only
/// advances while the test pumps, and a `waitIdle` / `tap` request awaits
/// frames either way. The cap is generous: a slow simulator frame is not a
/// hang.
Future<Map<String, Object?>> xrayAct(
  WidgetTester tester,
  ZfaXrayElementActionHandler handler,
  Map<String, Object?> request,
) async {
  final pending = handler.act(request);
  Map<String, Object?>? answer;
  Object? failure;
  StackTrace? failureStack;
  unawaited(
    pending.then<void>(
      (value) => answer = value,
      onError: (Object error, StackTrace stack) {
        failure = error;
        failureStack = stack;
      },
    ),
  );
  for (var attempt = 0; attempt < 400 && answer == null; attempt++) {
    if (failure != null) break;
    await tester.pump(const Duration(milliseconds: 25));
  }
  if (failure != null) {
    Error.throwWithStackTrace(failure!, failureStack!);
  }
  expect(
    answer,
    isNotNull,
    reason: '${request['action']} did not settle after 400 pumped frames',
  );
  return answer!;
}

/// The first captured node matching [request].
Map<String, Object?> xrayNode(
  ZfaXrayElementActionHandler handler,
  Map<String, Object?> request,
) {
  final matches =
      handler.query(request)['matches']! as List<Map<String, Object?>>;
  expect(matches, isNotEmpty, reason: 'no X-Ray node matches $request');
  return matches.first;
}

/// Pumps a bounded burst until [finder] matches.
///
/// `pumpAndSettle` can never settle while the catalog's loading indicator
/// animates, so the runners wait for the first contract marker instead.
Future<void> pumpUntilFound(
  WidgetTester tester,
  Finder finder, {
  int attempts = 200,
}) async {
  for (var attempt = 0; attempt < attempts; attempt++) {
    if (finder.evaluate().isNotEmpty) return;
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(finder, findsWidgets, reason: 'nothing rendered within 10s');
}

/// Drives the live example catalog through the four X-Ray actions.
///
/// The catalog page must already be mounted; [handler] is anchored at the
/// page's root element.
Future<void> runXraySmoke(
  WidgetTester tester,
  ZfaXrayElementActionHandler handler,
) async {
  // --- capture ---------------------------------------------------------
  final captured = handler.query(<String, Object?>{});
  expect(
    captured['count'],
    greaterThan(0),
    reason: 'the live element tree captured no node',
  );
  final page = xrayNode(handler, <String, Object?>{
    'contractId': 'catalog.page',
  });
  expect(page['contractId'], 'catalog.page');
  expect(page['nodeType'], isNotEmpty);

  // --- tap: a real button changes observable state ---------------------
  final save = xrayNode(handler, <String, Object?>{
    'contractId': 'catalog.draft.save',
  });
  expect(save['enabled'], isTrue);
  await xrayAct(tester, handler, <String, Object?>{
    'action': 'scrollIntoView',
    'contractId': 'catalog.draft.save',
  });
  final tapped = await xrayAct(tester, handler, <String, Object?>{
    'action': 'tap',
    'contractId': 'catalog.draft.save',
  });
  expect(tapped['ok'], isTrue, reason: '${tapped['error']}');

  // --- waitIdle: the async intent dispatch settles before the read -----
  final idle = await xrayAct(tester, handler, <String, Object?>{
    'action': 'waitIdle',
    'timeoutMs': 8000,
  });
  expect(idle['ok'], isTrue, reason: '${idle['error']}');
  final status = xrayNode(handler, <String, Object?>{
    'contractId': 'catalog.bottom_bar.status',
  });
  expect(
    status['resolvedText'],
    contains('Draft saved'),
    reason: 'the tap intent had not landed when waitIdle answered',
  );

  // --- enterText: a real editable field receives the text --------------
  final name = xrayNode(handler, <String, Object?>{
    'contractId': 'catalog.draft.name',
  });
  expect(name['interactiveActions'], contains('enterText'));
  await xrayAct(tester, handler, <String, Object?>{
    'action': 'scrollIntoView',
    'contractId': 'catalog.draft.name',
  });
  final entered = await xrayAct(tester, handler, <String, Object?>{
    'action': 'enterText',
    'contractId': 'catalog.draft.name',
    'text': 'X-Ray smoke',
  });
  expect(entered['ok'], isTrue, reason: '${entered['error']}');
  final edited = xrayNode(handler, <String, Object?>{
    'contractId': 'catalog.draft.name',
  });
  expect(edited['resolvedValue'], 'X-Ray smoke');

  // --- scrollIntoView: an offscreen row reaches the viewport -----------
  const target = 'catalog.filters.clear';
  final body = xrayNode(handler, <String, Object?>{
    'contractId': 'catalog.body',
  });
  final bodyBounds = body['bounds']! as Map<String, Object?>;
  final bodyBottom =
      (bodyBounds['y']! as double) + (bodyBounds['height']! as double);
  final before = xrayNode(handler, <String, Object?>{
    'contractId': target,
  });
  final beforeBounds = before['bounds']! as Map<String, Object?>;
  expect(
    beforeBounds['y']! as double,
    greaterThan(bodyBottom),
    reason: '$target should start below the catalog viewport',
  );
  final scrolled = await xrayAct(tester, handler, <String, Object?>{
    'action': 'scrollIntoView',
    'contractId': target,
  });
  expect(scrolled['ok'], isTrue, reason: '${scrolled['error']}');
  final after = xrayNode(handler, <String, Object?>{
    'contractId': target,
  });
  final afterBounds = after['bounds']! as Map<String, Object?>;
  expect(afterBounds['y']! as double, lessThan(bodyBottom));
  expect(
    (afterBounds['y']! as double) + (afterBounds['height']! as double),
    greaterThan((bodyBounds['y']! as double)),
  );
}
