// Issue #507 — negative first-frame revision corrupts the cursor and gap frames
// arriving during an in-flight resync are dropped without a follow-up resync.
//
// Regression tests (bug mode, §2b): they fail on the unfixed tree for the
// reported reason and pass once the fix lands. The harness is deliberately
// minimal (no ShadTheme / component widgets) so it does not pull material_ui /
// cupertino_ui, which do not compile on this host's Dart 3.14 toolchain.
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_live_patch_frame.dart';
import 'package:zuraffa_ui/src/widgets/live_ui_screen_renderer.dart';
import 'package:zuraffa_ui/src/widgets/ui_screen_renderer.dart';

/// The smallest real [ZfaController]: the live renderer never dispatches.
final class _TestController
    extends ZfaController<Object, ZorphyIntentBase, Object> {
  _TestController() : _state = ZfaSignal<Object>(Object(), Object());

  final ZfaSignal<Object> _state;

  @override
  ZfaSignal<Object> get state => _state;

  @override
  Future<Result<Object?, AppFailure>> dispatch(
    ZorphyIntentBase intent,
    ZfaContext ctx,
  ) async => throw UnimplementedError();

  @override
  void dispose() {}
}

/// A controllable [ZfaLink]: the test pushes frames exactly when it wants them.
final class _TestLink implements ZfaLink<UiScreenDocument> {
  final StreamController<ZorphyPatch<UiScreenDocument>> _controller =
      StreamController<ZorphyPatch<UiScreenDocument>>();

  @override
  Stream<ZorphyPatch<UiScreenDocument>> get patches => _controller.stream;

  @override
  Future<void> send(ZorphyPatch<UiScreenDocument> patch) async =>
      _controller.add(patch);

  @override
  Future<void> close() async => await _controller.close();
}

UiScreenDocument _document(UiNode root, {String screenId = 'catalog.home'}) =>
    UiScreenDocument.fromTrusted(
      screenId: screenId,
      title: 'Home',
      schemaVersion: 1,
      root: root,
      initialLocalParams: const <String, Object?>{},
    );

ZfaTextNode _text(String contractId, String text) =>
    ZfaTextNode.fromTrusted(contractId: contractId, text: text);

ZfaColumnNode _column(List<UiNode> children) =>
    ZfaColumnNode.fromTrusted(contractId: 'layout.page', children: children);

/// A frame replacing the root with a single text node (an easy apply/reject
/// observable: the store's root text becomes [text] when applied).
UiScreenLivePatchFrame _frame(int revision, String text) =>
    UiScreenLivePatchFrame(
      revision: revision,
      patch: UiScreenDocumentPatch(
        root: PatchValue.set(_column(<UiNode>[_text('display.title', text)])),
      ),
    );

UiScreenDocument _storeDoc(ZfaStore store) => store
    .document<UiScreenDocument>(
      UiScreenDocument.descriptor,
      'catalog.home',
    )
    .value!;

void main() {
  late ZfaStore store;
  late _TestLink link;
  late List<UiScreenLiveIssue> issues;

  setUp(() {
    store = ZfaStore(
      registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
        UiScreenDocument.descriptor,
      ]),
    );
    link = _TestLink();
    issues = <UiScreenLiveIssue>[];
    store.upsert(
      UiScreenDocument.descriptor,
      _document(_column(<UiNode>[_text('display.title', 'INIT')])),
    );
  });

  tearDown(() => link.close());

  Future<void> pumpLive(
    WidgetTester tester, {
    Future<UiScreenDocument?> Function()? resync,
  }) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: UiScreenRenderer.live(
          screenId: 'catalog.home',
          controller: _TestController(),
          store: store,
          link: link,
          resync: resync,
          onIssue: issues.add,
        ),
      ),
    );
    await tester.pump();
  }

  /// Pumps up to [max] frames until [condition] is true, then returns whether
  /// it became true. Bounded so a regression that never fires cannot hang.
  Future<bool> pumpUntil(
    WidgetTester tester,
    bool Function() condition, {
    int max = 40,
  }) async {
    for (var i = 0; i < max; i++) {
      await tester.pump();
      if (condition()) return true;
    }
    return condition();
  }

  testWidgets('baseline: a contiguous frame applies and stays issue-free', (
    tester,
  ) async {
    await pumpLive(tester);
    await link.send(_frame(1, 'One'));
    await tester.pump();

    // Harness proof: the frame reached the controller and the store, with no
    // issues. If this fails the harness itself is broken, not the fix.
    expect(_storeDoc(store).root, isA<ZfaColumnNode>());
    expect(issues, isEmpty);
  });

  testWidgets('a negative first frame is rejected, not applied', (
    tester,
  ) async {
    await pumpLive(tester);

    // First frame carries a negative revision. On the unfixed tree the
    // `frame.revision > 1` guard at live_ui_node_builders.dart:177 misses it,
    // so the frame is applied and _revision becomes -5. After the fix it is
    // rejected as corrupt and never applied.
    await link.send(_frame(-5, 'NEGATIVE'));
    await tester.pump();

    expect(
      issues.map((i) => i.kind),
      contains(UiScreenLiveIssueKind.corruptFrame),
      reason: 'a negative revision must be reported as a corrupt frame',
    );
    // The frame must NOT have been applied: the store still holds the seed.
    final rootText = (_storeDoc(store).root as ZfaColumnNode).children
        .whereType<ZfaTextNode>()
        .map((n) => n.text)
        .toList();
    expect(
      rootText,
      isNot(contains('NEGATIVE')),
      reason: 'a negative first frame must not be applied to the store',
    );
  });

  testWidgets('a gap frame during an in-flight resync is caught up by a '
      'follow-up resync', (tester) async {
    final r1 = Completer<UiScreenDocument?>();
    var calls = 0;
    await pumpLive(
      tester,
      resync: () {
        calls++;
        // The first resync (triggered by the gap) is held open so a second
        // gap frame can arrive while it is in flight; the follow-up returns
        // at once.
        if (calls == 1) return r1.future;
        return Future.syncValue(
          _document(_column(<UiNode>[_text('display.title', 'CAUGHT')])),
        );
      },
    );

    // Frame 5 is a gap -> starts resync #1 (held open).
    await link.send(_frame(5, 'A'));
    await tester.pump();
    expect(calls, 1, reason: 'the first gap starts one resync');

    // Frame 9 arrives while resync #1 is in flight. Under the bug it is dropped
    // by `if (_resyncInFlight != null) return;` with no follow-up; after the
    // fix it is tracked and a follow-up resync catches up to it.
    await link.send(_frame(9, 'B'));
    await tester.pump();
    expect(calls, 1, reason: 'the second gap joins the in-flight resync');

    // Complete resync #1 (it snapshots to revision 5). The controller must now
    // run a follow-up resync to catch up to the frame-9 that arrived meanwhile.
    r1.complete(_document(_column(<UiNode>[_text('display.title', 'R1')])));
    final followUpStarted = await pumpUntil(tester, () => calls == 2);
    // Let the follow-up snapshot land and advance _revision to 9.
    for (var i = 0; i < 5; i++) {
      await tester.pump();
    }

    expect(
      followUpStarted,
      isTrue,
      reason:
          'a follow-up resync must run after the in-flight one completes '
          'to catch up to frames that arrived during it (issue #507)',
    );
    expect(calls, 2, reason: 'the follow-up resync ran');

    // Caught up to revision 9: frame 6 is now stale (a duplicate), and frame 10
    // is contiguous and applies. On the unfixed tree _revision stayed 5, so
    // frame 6 applied and frame 10 was a new gap — the bug.
    await link.send(_frame(6, 'STALE'));
    await tester.pump();
    expect(
      issues.where((i) => i.kind == UiScreenLiveIssueKind.duplicatePatch),
      isNotEmpty,
      reason: 'after catching up to revision 9, frame 6 is a duplicate',
    );

    final issuesBefore10 = issues.length;
    await link.send(_frame(10, 'TEN'));
    await tester.pump();
    expect(
      issues
          .where((i) => i.kind == UiScreenLiveIssueKind.duplicatePatch)
          .length,
      issuesBefore10,
      reason:
          'frame 10 is contiguous after the catch-up and must not be a '
          'duplicate',
    );
    expect(_storeDoc(store).root, isA<ZfaColumnNode>());
  });

  testWidgets('a re-attach mid-resync does not queue a stale follow-up from '
      'the previous session', (tester) async {
    final r1 = Completer<UiScreenDocument?>();
    final linkB = _TestLink();
    var calls = 0;
    Future<UiScreenDocument?> resync() {
      calls++;
      // The first resync (triggered by the gap) is held open so a gap frame
      // can arrive while it is in flight; later calls answer at once.
      if (calls == 1) return r1.future;
      return Future.syncValue(
        _document(_column(<UiNode>[_text('display.title', 'FRESH')])),
      );
    }

    Widget live(_TestLink l) => Directionality(
      textDirection: TextDirection.ltr,
      child: UiScreenRenderer.live(
        screenId: 'catalog.home',
        controller: _TestController(),
        store: store,
        link: l,
        resync: resync,
        onIssue: issues.add,
      ),
    );

    await tester.pumpWidget(live(link));
    await tester.pump();

    // Frame 5 is a gap -> starts resync #1 (held open).
    await link.send(_frame(5, 'A'));
    await tester.pump();
    expect(calls, 1, reason: 'the first gap starts one resync');

    // Frame 9 arrives while resync #1 is in flight; it is tracked as the max
    // seen so the completion can queue a follow-up (issue #507 catch-up).
    await link.send(_frame(9, 'B'));
    await tester.pump();
    expect(calls, 1, reason: 'the gap frame joins the in-flight resync');

    // Re-attach with a fresh link: didUpdateWidget -> attachLink ->
    // resetStreamState (new generation, _revision null, resync slot cleared).
    // The abandoned resync #1 is still pending and must not resurrect the
    // old session's max-seen revision as a stale follow-up on the fresh one.
    await tester.pumpWidget(live(linkB));
    await tester.pump();

    // Complete resync #1 with the OLD session's snapshot (revision 5). Its
    // completion must not queue a follow-up on the re-attached controller.
    r1.complete(_document(_column(<UiNode>[_text('display.title', 'R1')])));
    for (var i = 0; i < 10; i++) {
      await tester.pump();
    }
    expect(
      calls,
      1,
      reason:
          'a re-attach mid-resync must not queue a stale follow-up resync '
          'from the previous session: resetStreamState must clear '
          '_maxSeenRevision (review finding on PR #550)',
    );

    // Consequence: the fresh session is not polluted with the previous
    // session's revision, so a frame below the stale max (6) is a fresh gap
    // (a legit resync), not a duplicate of the stale revision 9.
    final dupBefore = issues
        .where((i) => i.kind == UiScreenLiveIssueKind.duplicatePatch)
        .length;
    await linkB.send(_frame(6, 'FRESH6'));
    await tester.pump();
    expect(
      issues
          .where((i) => i.kind == UiScreenLiveIssueKind.duplicatePatch)
          .length,
      dupBefore,
      reason:
          'the fresh session must not treat frame 6 as a duplicate of a '
          'stale revision from the previous session',
    );
    expect(
      calls,
      2,
      reason: 'frame 6 starts a fresh resync on the re-attached session',
    );

    await linkB.close();
  });
}
