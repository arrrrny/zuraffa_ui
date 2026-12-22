// Live/agent-morphed UI is visible to X-Ray: UiScreenRenderer.live installs a
// renderer ZfaXrayProbe, and a streamed patch is reflected by treeJson() and
// diffJson() as soon as it is applied (#265).
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_live_patch_frame.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_seam.dart';
import 'package:zuraffa_ui/src/theme/data.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';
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

/// A controllable [ZfaLink]: the test pushes patches exactly when it wants.
final class _TestLink implements ZfaLink<UiScreenDocument> {
  final StreamController<ZorphyPatch<UiScreenDocument>> _controller =
      StreamController<ZorphyPatch<UiScreenDocument>>();

  @override
  Stream<ZorphyPatch<UiScreenDocument>> get patches => _controller.stream;

  @override
  Future<void> send(ZorphyPatch<UiScreenDocument> patch) async =>
      _controller.add(patch);

  @override
  Future<void> close() async {
    // A single-subscription controller with no listener never completes its
    // close future, so the close is not awaited.
    unawaited(_controller.close());
  }
}

ZfaStore _store() => ZfaStore(
  registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
    UiScreenDocument.descriptor,
  ]),
);

UiScreenDocument _document(String text) => UiScreenDocument.fromTrusted(
  screenId: 'catalog.home',
  title: 'Catalog',
  schemaVersion: 1,
  root: ZfaColumnNode.fromTrusted(
    contractId: 'layout.page',
    children: [
      ZfaTextNode.fromTrusted(contractId: 'display.title', text: text),
    ],
  ),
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

void main() {
  late ZfaStore store;
  late _TestLink link;

  setUp(() {
    ZfaXraySeam.reset();
    store = _store();
    link = _TestLink();
    store.upsert(UiScreenDocument.descriptor, _document('Hello'));
  });

  tearDown(() async {
    ZfaXraySeam.reset();
    await link.close();
  });

  testWidgets('live renderer installs a probe and patches reach it', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        UiScreenRenderer.live(
          screenId: 'catalog.home',
          controller: _TestController(),
          store: store,
          link: link,
        ),
      ),
    );
    await tester.pump();

    final probe = ZfaXraySeam.activeProbe;
    expect(probe, isNotNull, reason: 'live renderer installs an X-Ray probe');
    expect(probe!.surface, ZfaXraySurface.renderer);
    expect(probe.treeJson(), contains('Hello'));

    await link.send(
      UiScreenLivePatchFrame(
        revision: 1,
        patch: UiScreenDocumentPatch(
          root: PatchValue.set(
            ZfaColumnNode.fromTrusted(
              contractId: 'layout.page',
              children: const [
                ZfaTextNode.fromTrusted(
                  contractId: 'display.title',
                  text: 'Hello v2',
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final diff = probe.diffJson();
    expect(diff, contains('display.title'));
    expect(diff, contains('Hello v2'));
    expect(probe.treeJson(), contains('Hello v2'));

    await tester.pumpWidget(const SizedBox());
    expect(ZfaXraySeam.probes, isEmpty, reason: 'the probe is disposed');
  });
}
