// Issue #430: LiveUiScreenRenderer wires the X-Ray element action handler and
// the live element capture, exactly like UiScreenRenderer.
//
// Bug-mode repro (see the issue's §2b): these tests fail on the unfixed tree
// for the reported reason — the probe exposes no actionHandler and the capture
// is the static AST (no bounds) — and pass once the fix lands.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_actions.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_seam.dart';
import 'package:zuraffa_ui/src/theme/data.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';
import 'package:zuraffa_ui/src/widgets/ui_screen_renderer.dart';

/// The smallest real [ZfaController]: this renderer never dispatches.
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

UiScreenDocument _document() => UiScreenDocument.fromTrusted(
  screenId: 'catalog.home',
  title: 'Home',
  schemaVersion: 1,
  root: ZfaColumnNode.fromTrusted(
    contractId: 'layout.page',
    children: [
      ZfaAccordionNode.fromTrusted(
        contractId: 'faq',
        labels: const <String>['Questions'],
        children: <UiNode>[
          const ZfaTextNode.fromTrusted(
            contractId: 'faq.panel',
            text: 'Panel body content',
          ),
        ],
      ),
      // No label/delta, so the metric subtree holds one Text: its resolvedText
      // is exactly the bound value.
      const ZfaMetricNode.fromTrusted(
        contractId: 'score',
        bind: 'local:/score/total',
      ),
    ],
  ),
  initialLocalParams: <String, Object?>{
    'score': <String, Object?>{'total': '82 / 100'},
  },
);

ZfaStore _store() => ZfaStore(
  registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
    UiScreenDocument.descriptor,
  ]),
);

Widget _harness(Widget child) => ShadTheme(
  data: ShadThemeData(),
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: MediaQuery(
      data: const MediaQueryData(size: Size(400, 600)),
      child: child,
    ),
  ),
);

Widget _liveHarness(ZfaStore store) => _harness(
  UiScreenRenderer.live(
    screenId: 'catalog.home',
    controller: _TestController(),
    store: store,
  ),
);

/// Runs [request] through [handler] while pumping frames until it settles.
Future<Map<String, Object?>> _act(
  WidgetTester tester,
  ZfaXrayActionHandler handler,
  Map<String, Object?> request,
) async {
  final pending = handler.act(request);
  Map<String, Object?>? answer;
  unawaited(pending.then<void>((value) => answer = value));
  for (var attempt = 0; attempt < 400 && answer == null; attempt++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
  expect(
    answer,
    isNotNull,
    reason: '${request['action']} did not settle after 400 pumped frames',
  );
  return answer!;
}

/// The captured node with [contractId], or `null` when the capture has none.
Map<String, Object?>? _nodeById(
  Map<String, Object?> json,
  String contractId,
) {
  if (json['id'] == contractId) return json;
  for (final child
      in (json['children'] as List<Object?>? ?? const <Object?>[])) {
    final found = _nodeById(child! as Map<String, Object?>, contractId);
    if (found != null) return found;
  }
  return null;
}

/// The captured root node of [probe]'s current tree JSON (the snapshot
/// serializes as `{"enabled": …, "root": <node>}`).
Map<String, Object?> _captureJson(ZfaXrayProbe probe) =>
    (jsonDecode(probe.treeJson()!) as Map<String, Object?>)['root']!
        as Map<String, Object?>;

void main() {
  late ZfaStore store;

  setUp(() {
    ZfaXraySeam.reset();
    store = _store();
    store.upsert(UiScreenDocument.descriptor, _document());
  });

  tearDown(ZfaXraySeam.reset);

  testWidgets('LiveUiScreenRenderer installs an element action handler', (
    tester,
  ) async {
    await tester.pumpWidget(_liveHarness(store));
    await tester.pump();

    final probe = ZfaXraySeam.activeProbe;
    expect(
      probe,
      isNotNull,
      reason: 'LiveUiScreenRenderer installs an X-Ray probe',
    );
    expect(
      probe!.actionHandler,
      isNotNull,
      reason:
          'LiveUiScreenRenderer must wire ZfaXrayElementActionHandler '
          '(issue #430)',
    );
  });

  testWidgets('treeJson reports bounds, hitTestable and resolved bound text', (
    tester,
  ) async {
    await tester.pumpWidget(_liveHarness(store));
    await tester.pump();

    final metric = _nodeById(_captureJson(ZfaXraySeam.activeProbe!), 'score');
    expect(metric, isNotNull, reason: 'the bound metric must be captured');
    expect(
      metric!['bounds'],
      isNotNull,
      reason: 'element capture must report live bounds for the metric',
    );
    expect(metric['hitTestable'], isTrue);
    expect(metric['resolvedText'], '82 / 100');
  });

  testWidgets('actionHandler taps a ZfaAccordionNode and expands it', (
    tester,
  ) async {
    await tester.pumpWidget(_liveHarness(store));
    await tester.pump();

    final probe = ZfaXraySeam.activeProbe!;
    final handler = probe.actionHandler!;
    // Collapsed: the panel is not visible in the live capture yet.
    final before = _nodeById(_captureJson(probe), 'faq.panel');
    expect(
      before == null || before['visible'] != true,
      isTrue,
      reason: 'the accordion starts collapsed',
    );

    final result = await _act(
      tester,
      handler,
      <String, Object?>{'action': 'tap', 'contractId': 'faq'},
    );
    expect(result['ok'], isTrue, reason: '${result['error']}');

    final after = _nodeById(_captureJson(probe), 'faq.panel');
    expect(
      after,
      isNotNull,
      reason: 'expanding the accordion must render its panel',
    );
    expect(after!['visible'], isTrue);
    expect(after['resolvedText'], 'Panel body content');
  });

  testWidgets('UiScreenRenderer and LiveUiScreenRenderer share the X-Ray '
      'element contract', (tester) async {
    // Static renderer: element capture + action handler.
    await tester.pumpWidget(
      _harness(
        UiScreenRenderer.fromDocument(
          _document(),
          controller: _TestController(),
          store: store,
        ),
      ),
    );
    await tester.pump();
    final staticProbe = ZfaXraySeam.activeProbe!;
    expect(staticProbe.actionHandler, isNotNull);
    final staticMetric = _nodeById(_captureJson(staticProbe), 'score');
    expect(staticMetric!['bounds'], isNotNull);
    expect(staticMetric['resolvedText'], '82 / 100');

    // Live renderer: the same contract.
    await tester.pumpWidget(_harness(_liveHarness(store)));
    await tester.pump();
    final liveProbe = ZfaXraySeam.activeProbe!;
    expect(liveProbe.actionHandler, isNotNull);
    final liveMetric = _nodeById(_captureJson(liveProbe), 'score');
    expect(liveMetric!['bounds'], isNotNull);
    expect(liveMetric['resolvedText'], '82 / 100');
  });
}
