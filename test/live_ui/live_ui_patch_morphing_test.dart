// ZUI-014: live ZorphyPatch<UiScreenDocument> streaming.
//
// Every assertion runs on the rendered surface: a streamed patch morphs the
// widget tree in one frame, a focused input keeps its focus and text, a scroll
// view keeps its offset, and a rejected frame (protocol mismatch, duplicate,
// gap, corrupt, boundary violation) never replaces the current screen.
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_live_patch_frame.dart';
import 'package:zuraffa_ui/src/components/input.dart';
import 'package:zuraffa_ui/src/theme/data.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';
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

/// A controllable [ZfaLink]: the test pushes patches (or transport errors)
/// exactly when it wants them.
final class _TestLink implements ZfaLink<UiScreenDocument> {
  final StreamController<ZorphyPatch<UiScreenDocument>> _controller =
      StreamController<ZorphyPatch<UiScreenDocument>>();

  @override
  Stream<ZorphyPatch<UiScreenDocument>> get patches => _controller.stream;

  @override
  Future<void> send(ZorphyPatch<UiScreenDocument> patch) async =>
      _controller.add(patch);

  void addError(Object error) => _controller.addError(error);

  @override
  Future<void> close() async {
    // A single-subscription controller with no listener never completes its
    // close future, so the close is not awaited.
    unawaited(_controller.close());
  }
}

/// A patch whose apply throws, standing in for a malformed or incompatible
/// delta the sender should never have produced.
final class _ThrowingPatch implements ZorphyPatch<UiScreenDocument> {
  const _ThrowingPatch();

  @override
  bool get isEmpty => false;

  @override
  bool get isNotEmpty => true;

  @override
  UiScreenDocument apply(UiScreenDocument target) =>
      throw StateError('malformed patch');

  @override
  ZorphyPatch<UiScreenDocument> compose(ZorphyPatch<UiScreenDocument> next) =>
      this;

  @override
  ZorphyPatch<UiScreenDocument> invert(UiScreenDocument before) => this;

  @override
  Map<String, Object?> toWire() => const <String, Object?>{};

  @override
  Set<String> get changedPaths => const <String>{};
}

/// Counts [ZorphyPatch.apply] invocations to prove a live frame applies a
/// patch exactly once (issue #515: the controller used to apply once for
/// validation and again inside the store commit).
class _CountingPatch implements ZorphyPatch<UiScreenDocument> {
  _CountingPatch(this.inner);

  final ZorphyPatch<UiScreenDocument> inner;
  int applyCount = 0;

  @override
  bool get isEmpty => inner.isEmpty;

  @override
  bool get isNotEmpty => inner.isNotEmpty;

  @override
  UiScreenDocument apply(UiScreenDocument target) {
    applyCount++;
    return inner.apply(target);
  }

  @override
  ZorphyPatch<UiScreenDocument> compose(ZorphyPatch<UiScreenDocument> next) =>
      inner.compose(next);

  @override
  ZorphyPatch<UiScreenDocument> invert(UiScreenDocument before) =>
      inner.invert(before);

  @override
  Map<String, Object?> toWire() => inner.toWire();

  @override
  Set<String> get changedPaths => inner.changedPaths;
}

/// Runs [body] with Flutter's build-scheduling debug trace on, returning the
/// lines that say the live renderer was scheduled for a rebuild.
///
/// A `setState` always goes through `BuildOwner.scheduleBuildFor`; the trace
/// makes that call visible even when the offending run happens inside
/// `initState`, before the element is reachable from a finder.
Future<List<String>> _scheduledBuildsOfRenderer(
  Future<void> Function() body,
) async {
  final messages = <String>[];
  final previousPrint = debugPrint;
  final previousFlag = debugPrintScheduleBuildForStacks;
  debugPrint = (String? message, {int? wrapWidth}) {
    if (message != null) messages.add(message);
  };
  debugPrintScheduleBuildForStacks = true;
  try {
    await body();
  } finally {
    debugPrintScheduleBuildForStacks = previousFlag;
    debugPrint = previousPrint;
  }
  return messages
      .where(
        (message) =>
            message.contains('scheduleBuildFor() called for') &&
            message.contains('LiveUiScreenRenderer'),
      )
      .toList();
}

ZfaStore _store() => ZfaStore(
  registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
    UiScreenDocument.descriptor,
  ]),
);

UiNode _input() => InteractiveUiNode.fromTrusted(
  contractId: 'interactive.name',
  interactiveType: 'input',
  label: 'Name',
  enabled: true,
);

UiNode _column({required List<UiNode> children}) =>
    ZfaColumnNode.fromTrusted(contractId: 'layout.page', children: children);

UiScreenDocument _document(
  UiNode root, {
  String screenId = 'catalog.home',
}) => UiScreenDocument.fromTrusted(
  screenId: screenId,
  title: 'Catalog',
  schemaVersion: 1,
  root: root,
  initialLocalParams: const <String, Object?>{},
);

Widget _harness(Widget child) => ShadTheme(
  data: ShadThemeData(),
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: MediaQuery(
      data: const MediaQueryData(size: Size(400, 600)),
      child: Overlay(
        initialEntries: <OverlayEntry>[
          OverlayEntry(
            builder: (context) => Align(
              alignment: Alignment.topLeft,
              child: SizedBox(width: 400, height: 400, child: child),
            ),
          ),
        ],
      ),
    ),
  ),
);

/// The harness without an [Overlay]: an Overlay keeps the entries it was
/// first built with (new `initialEntries` are ignored on update), so a widget
/// tree pumped under one never receives `didUpdateWidget`.
Widget _plainHarness(Widget child) => ShadTheme(
  data: ShadThemeData(),
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: MediaQuery(
      data: const MediaQueryData(size: Size(400, 600)),
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: 400, height: 400, child: child),
      ),
    ),
  ),
);

bool _hasFocus(WidgetTester tester) =>
    tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus;

String _fieldText(WidgetTester tester) =>
    tester.widget<EditableText>(find.byType(EditableText)).controller.text;

void main() {
  late ZfaStore store;
  late _TestLink link;
  late List<UiScreenLiveIssue> issues;

  setUp(() {
    store = _store();
    link = _TestLink();
    issues = <UiScreenLiveIssue>[];
    store.upsert(
      UiScreenDocument.descriptor,
      _document(
        _column(
          children: <UiNode>[
            const ZfaTextNode.fromTrusted(
              contractId: 'display.title',
              text: 'Hello',
            ),
            _input(),
          ],
        ),
      ),
    );
  });

  tearDown(() => link.close());

  Future<void> pumpLive(
    WidgetTester tester, {
    String screenId = 'catalog.home',
    Future<UiScreenDocument?> Function()? resync,
    bool overlay = true,
  }) async {
    final child = UiScreenRenderer.live(
      screenId: screenId,
      controller: _TestController(),
      store: store,
      link: link,
      resync: resync,
      onIssue: issues.add,
    );
    await tester.pumpWidget(overlay ? _harness(child) : _plainHarness(child));
    await tester.pump();
  }

  group('live patch morphing', () {
    testWidgets('a patch updates a label in one frame and keeps focus/text', (
      tester,
    ) async {
      await pumpLive(tester);
      await tester.showKeyboard(find.byType(EditableText));
      await tester.enterText(find.byType(ShadInput), 'Ada');
      await tester.pump();
      expect(_hasFocus(tester), isTrue);

      await link.send(
        UiScreenLivePatchFrame(
          revision: 1,
          patch: UiScreenDocumentPatch(
            root: PatchValue.set(
              _column(
                children: <UiNode>[
                  const ZfaTextNode.fromTrusted(
                    contractId: 'display.title',
                    text: 'Hello v2',
                  ),
                  _input(),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Hello v2'), findsOneWidget);
      expect(find.text('Hello'), findsNothing);
      expect(_hasFocus(tester), isTrue, reason: 'focus survives the morph');
      expect(_fieldText(tester), 'Ada', reason: 'form state is not reset');
      expect(issues, isEmpty);
    });

    testWidgets('inserting a banner above the field keeps focus', (
      tester,
    ) async {
      await pumpLive(tester);
      await tester.showKeyboard(find.byType(EditableText));
      await tester.enterText(find.byType(ShadInput), 'Grace');
      await tester.pump();

      await link.send(
        UiScreenLivePatchFrame(
          revision: 1,
          patch: UiScreenDocumentPatch(
            root: PatchValue.set(
              _column(
                children: <UiNode>[
                  const ZfaTextNode.fromTrusted(
                    contractId: 'display.banner',
                    text: 'Banner',
                  ),
                  const ZfaTextNode.fromTrusted(
                    contractId: 'display.title',
                    text: 'Hello',
                  ),
                  _input(),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Banner'), findsOneWidget);
      expect(_hasFocus(tester), isTrue);
      expect(_fieldText(tester), 'Grace');
    });

    testWidgets('a patch keeps the scroll offset', (tester) async {
      final children = <UiNode>[
        for (var index = 0; index < 40; index++)
          ZfaTextNode.fromTrusted(
            contractId: 'display.row.$index',
            text: 'Row $index',
          ),
      ];
      store.upsert(
        UiScreenDocument.descriptor,
        _document(
          ZfaScrollNode.fromTrusted(
            contractId: 'layout.scroll',
            children: children,
          ),
        ),
      );
      await pumpLive(tester);
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -200),
      );
      await tester.pump();
      final before = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position
          .pixels;
      expect(before, greaterThan(0));

      await link.send(
        UiScreenLivePatchFrame(
          revision: 1,
          patch: UiScreenDocumentPatch(
            root: PatchValue.set(
              ZfaScrollNode.fromTrusted(
                contractId: 'layout.scroll',
                children: <UiNode>[
                  const ZfaTextNode.fromTrusted(
                    contractId: 'display.banner',
                    text: 'Banner',
                  ),
                  ...children,
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final after = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position
          .pixels;
      expect(after, before, reason: 'the scroll position is preserved');
    });
  });

  group('live protocol compatibility', () {
    UiScreenDocumentPatch titlePatch(String title) => UiScreenDocumentPatch(
      root: PatchValue.set(
        _column(
          children: <UiNode>[
            ZfaTextNode.fromTrusted(
              contractId: 'display.title',
              text: title,
            ),
            _input(),
          ],
        ),
      ),
    );

    testWidgets('an incompatible protocol version is rejected', (
      tester,
    ) async {
      await pumpLive(tester);
      await link.send(
        UiScreenLivePatchFrame(
          revision: 1,
          protocolVersion: 999,
          patch: titlePatch('Rejected'),
        ),
      );
      await tester.pump();

      expect(find.text('Hello'), findsOneWidget);
      expect(find.text('Rejected'), findsNothing);
      expect(issues.single.kind, UiScreenLiveIssueKind.incompatibleProtocol);
    });

    testWidgets('a duplicate revision is ignored', (tester) async {
      await pumpLive(tester);
      final frame = UiScreenLivePatchFrame(
        revision: 1,
        patch: titlePatch('Once'),
      );
      await link.send(frame);
      await tester.pump();
      expect(find.text('Once'), findsOneWidget);

      await link.send(frame);
      await tester.pump();
      expect(issues.single.kind, UiScreenLiveIssueKind.duplicatePatch);
      expect(find.text('Once'), findsOneWidget);
    });

    testWidgets('a revision gap triggers a snapshot resync', (tester) async {
      final snapshot = _document(
        _column(
          children: <UiNode>[
            const ZfaTextNode.fromTrusted(
              contractId: 'display.title',
              text: 'Resynced',
            ),
            _input(),
          ],
        ),
      );
      await pumpLive(tester, resync: () async => snapshot);

      await link.send(
        UiScreenLivePatchFrame(revision: 5, patch: titlePatch('Skipped')),
      );
      await tester.pump();
      await tester.pump();

      expect(
        store
            .document<UiScreenDocument>(
              UiScreenDocument.descriptor,
              'catalog.home',
            )
            .value
            ?.root,
        snapshot.root,
      );
      expect(find.text('Resynced'), findsOneWidget);
      expect(find.text('Skipped'), findsNothing);
    });

    testWidgets('a gap without a snapshot is reported and the screen kept', (
      tester,
    ) async {
      await pumpLive(tester);
      await link.send(
        UiScreenLivePatchFrame(revision: 5, patch: titlePatch('Skipped')),
      );
      await tester.pump();

      expect(issues.single.kind, UiScreenLiveIssueKind.revisionGap);
      expect(find.text('Hello'), findsOneWidget);
    });

    testWidgets('a patch creating a duplicate contract id is rejected', (
      tester,
    ) async {
      await pumpLive(tester);
      await link.send(
        UiScreenLivePatchFrame(
          revision: 1,
          patch: UiScreenDocumentPatch(
            root: PatchValue.set(
              _column(
                children: <UiNode>[
                  const ZfaTextNode.fromTrusted(
                    contractId: 'display.title',
                    text: 'First',
                  ),
                  const ZfaTextNode.fromTrusted(
                    contractId: 'display.title',
                    text: 'Second',
                  ),
                  _input(),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(issues.single.kind, UiScreenLiveIssueKind.invalidDocument);
      expect(find.text('Hello'), findsOneWidget);
    });

    testWidgets('a corrupt frame is reported and the screen kept', (
      tester,
    ) async {
      await pumpLive(tester);
      link.addError(const FormatException('bad frame'));
      await tester.pump();

      expect(issues.single.kind, UiScreenLiveIssueKind.corruptFrame);
      expect(find.text('Hello'), findsOneWidget);
    });

    test('a frame round-trips revision and protocol on the wire', () {
      final frame = UiScreenLivePatchFrame(
        revision: 7,
        patch: titlePatch('Wire'),
      );
      final decoded = UiScreenLivePatchFrame.decode(frame.toWire());
      expect(decoded, isA<UiScreenLivePatchFrame>());
      final again = decoded as UiScreenLivePatchFrame;
      expect(again.revision, 7);
      expect(
        again.protocolVersion,
        UiScreenLivePatchFrame.currentProtocolVersion,
      );
      expect(again.patch.toWire(), frame.patch.toWire());
    });
  });

  group('live revision state', () {
    UiScreenDocumentPatch titlePatch(String title) => UiScreenDocumentPatch(
      root: PatchValue.set(
        _column(
          children: <UiNode>[
            ZfaTextNode.fromTrusted(
              contractId: 'display.title',
              text: title,
            ),
            _input(),
          ],
        ),
      ),
    );

    testWidgets('a sender numbering from 0 is not dropped as a duplicate', (
      tester,
    ) async {
      await pumpLive(tester);
      await link.send(
        UiScreenLivePatchFrame(revision: 0, patch: titlePatch('Zero')),
      );
      await tester.pump();

      expect(find.text('Zero'), findsOneWidget);
      expect(issues, isEmpty);
    });

    testWidgets('an empty frame still advances the revision', (tester) async {
      await pumpLive(tester);
      await link.send(
        UiScreenLivePatchFrame(revision: 1, patch: UiScreenDocumentPatch()),
      );
      await link.send(
        UiScreenLivePatchFrame(revision: 2, patch: titlePatch('After empty')),
      );
      await tester.pump();

      expect(find.text('After empty'), findsOneWidget);
      expect(issues, isEmpty, reason: 'the no-op frame is not a gap');
    });

    testWidgets('switching screens resets the revision', (tester) async {
      store.upsert(
        UiScreenDocument.descriptor,
        _document(
          _column(children: <UiNode>[_input()]),
          screenId: 'catalog.other',
        ),
      );
      final snapshot = _document(_column(children: <UiNode>[_input()]));
      await pumpLive(tester, resync: () async => snapshot, overlay: false);

      // A first frame past revision 1 resyncs; the snapshot sets _revision=7.
      await link.send(
        UiScreenLivePatchFrame(revision: 7, patch: titlePatch('Seven')),
      );
      await tester.pump();
      await tester.pump();

      await pumpLive(tester, screenId: 'catalog.other', overlay: false);
      await link.send(
        UiScreenLivePatchFrame(revision: 1, patch: titlePatch('Fresh')),
      );
      await tester.pump();

      expect(find.text('Fresh'), findsOneWidget);
      expect(issues, isEmpty, reason: 'revision 1 is not a duplicate here');
    });

    testWidgets('only one resync runs at a time', (tester) async {
      final completer = Completer<UiScreenDocument?>();
      var calls = 0;
      await pumpLive(
        tester,
        resync: () {
          calls++;
          return completer.future;
        },
      );

      await link.send(
        UiScreenLivePatchFrame(revision: 5, patch: titlePatch('A')),
      );
      await link.send(
        UiScreenLivePatchFrame(revision: 9, patch: titlePatch('B')),
      );
      await tester.pump();

      expect(calls, 1, reason: 'the second gap joins the in-flight resync');
      completer.complete(_document(_column(children: <UiNode>[_input()])));
      // Let resync #1 complete and the follow-up resync (catching up to the
      // frame-9 sent during it) run (#507).
      for (var i = 0; i < 20 && calls < 2; i++) {
        await tester.pump();
      }
      expect(
        calls,
        2,
        reason: 'a follow-up resync catches up to frames sent during the first',
      );

      // Caught up to revision 9: frame 6 is stale (a duplicate) and frame 10
      // is the next contiguous frame. On the unfixed tree _revision stayed 5,
      // so frame 6 applied and frame 10 was a new gap.
      await link.send(
        UiScreenLivePatchFrame(revision: 6, patch: titlePatch('Stale')),
      );
      await tester.pump();
      expect(
        issues.where((i) => i.kind == UiScreenLiveIssueKind.duplicatePatch),
        isNotEmpty,
        reason: 'frame 6 is behind the caught-up revision 9',
      );

      await link.send(
        UiScreenLivePatchFrame(revision: 10, patch: titlePatch('Ten')),
      );
      await tester.pump();
      expect(find.text('Ten'), findsOneWidget);
      expect(
        issues
            .where((i) => i.kind == UiScreenLiveIssueKind.duplicatePatch)
            .length,
        1,
        reason: 'only the stale frame 6 duplicated; frame 10 applied cleanly',
      );
    });

    testWidgets('a resync returning another screen is rejected', (
      tester,
    ) async {
      final other = _document(
        _column(children: <UiNode>[_input()]),
        screenId: 'catalog.other',
      );
      await pumpLive(tester, resync: () async => other);

      await link.send(
        UiScreenLivePatchFrame(revision: 5, patch: titlePatch('Skipped')),
      );
      await tester.pump();
      await tester.pump();

      expect(issues.single.kind, UiScreenLiveIssueKind.invalidDocument);
      expect(find.text('Hello'), findsOneWidget);
    });

    testWidgets('a frame for a missing document is reported', (tester) async {
      await pumpLive(tester, screenId: 'catalog.missing');
      await link.send(
        UiScreenLivePatchFrame(revision: 1, patch: titlePatch('Nowhere')),
      );
      await tester.pump();

      expect(issues.single.kind, UiScreenLiveIssueKind.missingDocument);
    });

    test('decode rejects non-int frame metadata', () {
      final wire = UiScreenLivePatchFrame(
        revision: 7,
        patch: titlePatch('Wire'),
      ).toWire();
      expect(
        () => UiScreenLivePatchFrame.decode({...wire, 'revision': 'seven'}),
        throwsFormatException,
      );
      expect(
        () => UiScreenLivePatchFrame.decode({...wire, 'protocolVersion': 1.5}),
        throwsFormatException,
      );
    });
  });

  group('live attachment lifecycle', () {
    UiScreenDocumentPatch titlePatch(String title) => UiScreenDocumentPatch(
      root: PatchValue.set(
        _column(
          children: <UiNode>[
            ZfaTextNode.fromTrusted(contractId: 'display.title', text: title),
            _input(),
          ],
        ),
      ),
    );

    testWidgets('a second renderer on a single-listen link reports linkInUse', (
      tester,
    ) async {
      Widget live() => UiScreenRenderer.live(
        screenId: 'catalog.home',
        controller: _TestController(),
        store: store,
        link: link,
        onIssue: issues.add,
      );

      await tester.pumpWidget(_harness(Column(children: [live(), live()])));
      await tester.pump();

      expect(
        issues.map((issue) => issue.kind),
        contains(UiScreenLiveIssueKind.linkInUse),
      );
    });

    testWidgets('switching the store resets the revision and reattaches', (
      tester,
    ) async {
      await pumpLive(tester, overlay: false);
      await link.send(
        UiScreenLivePatchFrame(revision: 1, patch: titlePatch('Once')),
      );
      await tester.pump();
      expect(find.text('Once'), findsOneWidget);

      final other = _store();
      other.upsert(
        UiScreenDocument.descriptor,
        _document(
          _column(
            children: <UiNode>[
              const ZfaTextNode.fromTrusted(
                contractId: 'display.title',
                text: 'Other',
              ),
              _input(),
            ],
          ),
        ),
      );
      await tester.pumpWidget(
        _plainHarness(
          UiScreenRenderer.live(
            screenId: 'catalog.home',
            controller: _TestController(),
            store: other,
            link: link,
            onIssue: issues.add,
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Other'), findsOneWidget);

      // The attachment reset, so revision 1 is fresh again, not a duplicate.
      await link.send(
        UiScreenLivePatchFrame(revision: 1, patch: titlePatch('Fresh')),
      );
      await tester.pump();
      expect(find.text('Fresh'), findsOneWidget);
      expect(issues, isEmpty);
    });

    testWidgets('a resync returning no snapshot reports a revision gap', (
      tester,
    ) async {
      await pumpLive(tester, resync: () async => null);

      await link.send(
        UiScreenLivePatchFrame(revision: 5, patch: titlePatch('Skipped')),
      );
      await tester.pump();
      await tester.pump();

      expect(issues.single.kind, UiScreenLiveIssueKind.revisionGap);
      expect(find.text('Hello'), findsOneWidget);
    });

    testWidgets('a patch that moves the principal key is rejected', (
      tester,
    ) async {
      await pumpLive(tester);
      await link.send(
        UiScreenLivePatchFrame(
          revision: 1,
          patch: UiScreenDocumentPatch(
            screenId: const PatchValue.set('catalog.other'),
          ),
        ),
      );
      await tester.pump();

      expect(issues.single.kind, UiScreenLiveIssueKind.invalidDocument);
      expect(issues.single.message, contains('principal key'));
      expect(find.text('Hello'), findsOneWidget);
    });
  });

  group('live renderer resilience', () {
    UiScreenDocumentPatch titlePatch(String title) => UiScreenDocumentPatch(
      root: PatchValue.set(
        _column(
          children: <UiNode>[
            ZfaTextNode.fromTrusted(
              contractId: 'display.title',
              text: title,
            ),
            _input(),
          ],
        ),
      ),
    );

    testWidgets('a throwing resync is reported, not an unhandled error', (
      tester,
    ) async {
      await pumpLive(
        tester,
        resync: () async => throw StateError('resync exploded'),
      );

      await link.send(
        UiScreenLivePatchFrame(revision: 5, patch: titlePatch('Skipped')),
      );
      await tester.pump();
      await tester.pump();

      expect(issues.single.kind, UiScreenLiveIssueKind.revisionGap);
      expect(issues.single.message, contains('resync exploded'));
      expect(find.text('Hello'), findsOneWidget);
    });

    testWidgets('a patch that throws while applying is reported', (
      tester,
    ) async {
      await pumpLive(tester);
      await link.send(const _ThrowingPatch());
      await tester.pump();

      expect(issues.single.kind, UiScreenLiveIssueKind.invalidDocument);
      expect(find.text('Hello'), findsOneWidget);
    });

    testWidgets('the initial store effect never schedules a rebuild '
        '(documentation only: initState is dirty, so this cannot regress)', (
      tester,
    ) async {
      final scheduled = await _scheduledBuildsOfRenderer(() async {
        await tester.pumpWidget(
          _plainHarness(
            UiScreenRenderer.live(
              screenId: 'catalog.home',
              controller: _TestController(),
              store: store,
              link: link,
              onIssue: issues.add,
            ),
          ),
        );
        await tester.pump();
      });

      expect(
        scheduled,
        isEmpty,
        reason:
            'the effect runs inside initState, where setState must not '
            'be called',
      );
    });

    testWidgets('re-attaching the store never schedules a rebuild', (
      tester,
    ) async {
      Widget live(ZfaStore store) => _plainHarness(
        UiScreenRenderer.live(
          screenId: 'catalog.home',
          controller: _TestController(),
          store: store,
          link: link,
          onIssue: issues.add,
        ),
      );

      await tester.pumpWidget(live(store));
      await tester.pump();

      final other = _store();
      other.upsert(
        UiScreenDocument.descriptor,
        _document(_column(children: <UiNode>[_input()])),
      );
      final scheduled = await _scheduledBuildsOfRenderer(() async {
        await tester.pumpWidget(live(other));
        await tester.pump();
      });

      expect(
        scheduled,
        isEmpty,
        reason:
            'didUpdateWidget must not call setState: it is already '
            'building',
      );
    });

    testWidgets('a live frame applies its patch exactly once', (tester) async {
      final inner = UiScreenDocumentPatch(
        root: PatchValue.set(
          _column(
            children: <UiNode>[
              const ZfaTextNode.fromTrusted(
                contractId: 'display.title',
                text: 'Hello v2',
              ),
              _input(),
            ],
          ),
        ),
      );
      final counting = _CountingPatch(inner);

      await pumpLive(tester);
      await link.send(counting); // a bare patch frame
      await tester.pump();

      expect(
        counting.applyCount,
        1,
        reason:
            'one live frame must apply the patch once, not twice '
            '(validation + store commit)',
      );
      expect(find.text('Hello v2'), findsOneWidget);
      expect(find.text('Hello'), findsNothing);
    });
  });
}
