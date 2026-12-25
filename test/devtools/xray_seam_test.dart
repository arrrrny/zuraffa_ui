// Issue #181: the decoupled X-Ray hook seam and the widget lifecycle around
// it.
//
// The generated `zfa_xray.dart` owns the hook; zuraffa_ui installs its probe
// when a renderer/overlay mounts and removes it when it unmounts. These tests
// drive that seam directly and through both widgets, and assert the release
// guard retains nothing.
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/devtools/zfa_contract_inspector_overlay.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_actions.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_seam.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_tree.dart';
import 'package:zuraffa_ui/src/widgets/ui_screen_renderer.dart';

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

ZfaStore _store() => ZfaStore(registry: ZfaTypeRegistry());

UiScreenDocument _document() => UiScreenDocument.fromTrusted(
  screenId: 'home',
  title: 'Home',
  schemaVersion: 1,
  initialLocalParams: const <String, Object?>{},
  root: ZfaColumnNode.fromTrusted(
    contractId: 'layout.page',
    children: [
      const ZfaTextNode.fromTrusted(contractId: 'display.title', text: 'Hi'),
    ],
  ),
);

final class _RecordingHook implements ZfaXrayHook, ZfaXrayActionHook {
  String? Function()? treeProvider;
  String? Function()? diffProvider;
  ZfaXrayActionHandler? actionHandler;
  int treeUpdates = 0;
  int diffUpdates = 0;
  int actionUpdates = 0;

  @override
  void setTreeProvider(String? Function()? provider) {
    treeProvider = provider;
    treeUpdates++;
  }

  @override
  void setDiffProvider(String? Function()? provider) {
    diffProvider = provider;
    diffUpdates++;
  }

  @override
  void setActionHandler(ZfaXrayActionHandler? handler) {
    actionHandler = handler;
    actionUpdates++;
  }
}

/// A hook generated before the action API: it implements only [ZfaXrayHook].
final class _LegacyHook implements ZfaXrayHook {
  String? Function()? treeProvider;
  String? Function()? diffProvider;

  @override
  void setTreeProvider(String? Function()? provider) => treeProvider = provider;

  @override
  void setDiffProvider(String? Function()? provider) => diffProvider = provider;
}

ZfaXrayTreeSnapshot _capture({String text = 'Hi'}) =>
    ZfaXrayTreeSnapshot.capture(
      ZfaTextNode.fromTrusted(contractId: 'leaf', text: text),
      context: const ZfaXrayCaptureContext(locale: 'en'),
    );

final class _StubActions implements ZfaXrayActionHandler {
  const _StubActions(this.id);

  final String id;

  @override
  Future<Map<String, Object?>> act(Map<String, Object?> request) async =>
      <String, Object?>{'ok': true, 'id': id};

  @override
  Map<String, Object?> query(Map<String, Object?> request) => <String, Object?>{
    'id': id,
  };
}

ZfaXrayProbe _probe({
  ZfaXraySurface surface = ZfaXraySurface.renderer,
  ZfaXrayBuildMode? mode,
  ZfaXrayTreeSnapshot Function()? capture,
  ZfaXrayActionHandler? actions,
  bool Function(UiNode node)? isVisible,
}) => ZfaXrayProbe(
  surface: surface,
  mode: mode,
  capture: capture ?? _capture,
  actions: actions,
  isVisible: isVisible,
);

UiScreenDocument _conditionalDocument() => UiScreenDocument.fromTrusted(
  screenId: 'home',
  title: 'Home',
  schemaVersion: 1,
  initialLocalParams: const <String, Object?>{'show': true},
  root: ZfaColumnNode.fromTrusted(
    contractId: 'layout.page',
    children: [
      const ZfaTextNode.fromTrusted(
        contractId: 'display.conditional',
        text: 'Conditional',
        visibleWhen: 'ui:/show == true',
      ),
    ],
  ),
);

Map<String, Object?>? _findNode(Map<String, Object?> node, String id) {
  if (node['id'] == id) return node;
  for (final child in node['children'] as List<Object?>? ?? const <Object?>[]) {
    final found = _findNode(child! as Map<String, Object?>, id);
    if (found != null) return found;
  }
  return null;
}

Widget _harness(Widget child) => Directionality(
  textDirection: TextDirection.ltr,
  child: child,
);

void main() {
  tearDown(ZfaXraySeam.reset);

  group('ZfaXraySeam', () {
    test('installs the mounted probe into an attached hook', () {
      final hook = _RecordingHook();
      final probe = _probe();

      ZfaXraySeam.attach(hook);
      expect(ZfaXraySeam.install(probe), isTrue);

      expect(hook.treeProvider, isNotNull);
      expect(hook.diffProvider, isNotNull);
      final tree = jsonDecode(hook.treeProvider!()!)! as Map<String, Object?>;
      expect((tree['root']! as Map<String, Object?>)['id'], 'leaf');
    });

    test('an install before attach is pushed once the hook attaches', () {
      final hook = _RecordingHook();
      final probe = _probe();

      expect(ZfaXraySeam.install(probe), isTrue);
      expect(hook.treeProvider, isNull);

      ZfaXraySeam.attach(hook);

      expect(hook.treeProvider, isNotNull);
    });

    test('the overlay surface wins over the renderer surface', () {
      final hook = _RecordingHook();
      final renderer = _probe();
      final overlay = _probe(surface: ZfaXraySurface.overlay);

      ZfaXraySeam.attach(hook);
      ZfaXraySeam.install(renderer);
      ZfaXraySeam.install(overlay);

      expect(ZfaXraySeam.activeProbe!.surface, ZfaXraySurface.overlay);

      ZfaXraySeam.uninstall(overlay);

      expect(ZfaXraySeam.activeProbe!.surface, ZfaXraySurface.renderer);
    });

    test('uninstalling the last probe clears the hook providers', () {
      final hook = _RecordingHook();
      final probe = _probe();

      ZfaXraySeam.attach(hook);
      ZfaXraySeam.install(probe);
      expect(hook.treeProvider, isNotNull);

      ZfaXraySeam.uninstall(probe);

      expect(hook.treeProvider, isNull);
      expect(hook.diffProvider, isNull);
      expect(ZfaXraySeam.probes, isEmpty);
    });

    test('a stale provider answers null after its probe is removed', () {
      final hook = _RecordingHook();
      final probe = _probe();

      ZfaXraySeam.attach(hook);
      ZfaXraySeam.install(probe);
      final stale = hook.treeProvider!;

      ZfaXraySeam.uninstall(probe);

      expect(stale(), isNull);
    });

    test('detaching the hook clears its providers', () {
      final hook = _RecordingHook();
      final probe = _probe();

      ZfaXraySeam.attach(hook);
      ZfaXraySeam.install(probe);
      ZfaXraySeam.detach(hook);

      expect(hook.treeProvider, isNull);
      expect(hook.diffProvider, isNull);
      expect(ZfaXraySeam.isAttached, isFalse);
    });

    test('a release-mode probe is refused and retains nothing', () {
      final hook = _RecordingHook();
      final probe = _probe(mode: ZfaXrayBuildMode.release);

      ZfaXraySeam.attach(hook);

      expect(ZfaXraySeam.install(probe), isFalse);
      expect(ZfaXraySeam.probes, isEmpty);
      expect(hook.treeProvider, isNull);
      expect(hook.diffProvider, isNull);
    });

    test('the action handler follows the winning probe', () {
      final hook = _RecordingHook();
      const rendererActions = _StubActions('renderer');
      const overlayActions = _StubActions('overlay');
      final renderer = _probe(actions: rendererActions);
      final overlay = _probe(
        surface: ZfaXraySurface.overlay,
        actions: overlayActions,
      );

      ZfaXraySeam.attach(hook);
      ZfaXraySeam.install(renderer);
      expect(hook.actionHandler, same(rendererActions));

      ZfaXraySeam.install(overlay);
      expect(hook.actionHandler, same(overlayActions));

      ZfaXraySeam.uninstall(overlay);
      expect(hook.actionHandler, same(rendererActions));

      ZfaXraySeam.uninstall(renderer);
      expect(hook.actionHandler, isNull);
    });

    test('a hook without the action interface still gets tree and diff', () {
      final hook = _LegacyHook();
      final probe = _probe(actions: const _StubActions('legacy'));

      ZfaXraySeam.attach(hook);
      expect(ZfaXraySeam.install(probe), isTrue);

      expect(hook.treeProvider, isNotNull);
      expect(hook.diffProvider, isNotNull);

      ZfaXraySeam.uninstall(probe);
      expect(hook.treeProvider, isNull);
      expect(hook.diffProvider, isNull);
    });

    test('a release-mode probe exposes no action handler', () {
      final probe = _probe(
        mode: ZfaXrayBuildMode.release,
        actions: const _StubActions('release'),
      );

      expect(probe.actionHandler, isNull);
    });

    test('the visibility evaluator comes from the priority probe', () {
      final node = _document().root;
      final renderer = _probe(isVisible: (_) => false);
      final overlay = _probe(
        surface: ZfaXraySurface.overlay,
        isVisible: (_) => true,
      );

      ZfaXraySeam.install(renderer);
      expect(ZfaXraySeam.visibilityEvaluator!(node), isFalse);

      ZfaXraySeam.install(overlay);
      expect(ZfaXraySeam.visibilityEvaluator!(node), isTrue);

      ZfaXraySeam.uninstall(overlay);
      expect(ZfaXraySeam.visibilityEvaluator!(node), isFalse);

      ZfaXraySeam.uninstall(renderer);
      expect(ZfaXraySeam.visibilityEvaluator, isNull);
    });
  });

  group('ZfaXrayProbe', () {
    test('the diff is between the two most recent captures', () {
      var text = 'one';
      final probe = _probe(capture: () => _capture(text: text));

      expect(
        jsonDecode(probe.treeJson()!)! as Map<String, Object?>,
        containsPair('enabled', true),
      );

      text = 'two';
      final diff = jsonDecode(probe.diffJson()!)! as Map<String, Object?>;

      expect(diff['added'], isEmpty);
      expect(diff['removed'], isEmpty);
      expect(
        (diff['changed']! as Map<String, Object?>).keys,
        ['leaf'],
      );

      final settled = jsonDecode(probe.diffJson()!)! as Map<String, Object?>;
      expect(settled['changed'], isEmpty);
    });

    test('a release-mode probe answers no payload', () {
      final probe = _probe(mode: ZfaXrayBuildMode.release);

      expect(probe.isEnabled, isFalse);
      expect(probe.treeJson(), isNull);
      expect(probe.diffJson(), isNull);
    });
  });

  group('widget registration', () {
    testWidgets('the renderer installs on mount and removes on unmount', (
      tester,
    ) async {
      final hook = _RecordingHook();
      ZfaXraySeam.attach(hook);

      await tester.pumpWidget(
        _harness(
          UiScreenRenderer.fromDocument(
            _document(),
            controller: _TestController(),
            store: _store(),
          ),
        ),
      );

      expect(ZfaXraySeam.probes, hasLength(1));
      expect(ZfaXraySeam.activeProbe!.surface, ZfaXraySurface.renderer);
      final tree = jsonDecode(hook.treeProvider!()!)! as Map<String, Object?>;
      expect((tree['root']! as Map<String, Object?>)['id'], 'layout.page');
      final stale = hook.treeProvider!;

      await tester.pumpWidget(_harness(const SizedBox()));

      expect(ZfaXraySeam.probes, isEmpty);
      expect(hook.treeProvider, isNull);
      expect(hook.diffProvider, isNull);
      expect(stale(), isNull);
    });

    testWidgets(
      'the inspector overlay installs on mount and removes on unmount',
      (
        tester,
      ) async {
        final hook = _RecordingHook();
        ZfaXraySeam.attach(hook);

        await tester.pumpWidget(
          _harness(
            ZfaContractInspectorOverlay(
              root: _document().root,
              child: const SizedBox(),
            ),
          ),
        );

        expect(ZfaXraySeam.probes, hasLength(1));
        expect(ZfaXraySeam.activeProbe!.surface, ZfaXraySurface.overlay);

        await tester.pumpWidget(_harness(const SizedBox()));

        expect(ZfaXraySeam.probes, isEmpty);
        expect(hook.treeProvider, isNull);
      },
    );

    testWidgets('the overlay surface wins when both widgets are mounted', (
      tester,
    ) async {
      final hook = _RecordingHook();
      ZfaXraySeam.attach(hook);

      await tester.pumpWidget(
        _harness(
          ZfaContractInspectorOverlay(
            root: _document().root,
            child: UiScreenRenderer.fromDocument(
              _document(),
              controller: _TestController(),
              store: _store(),
            ),
          ),
        ),
      );

      expect(ZfaXraySeam.probes, hasLength(2));
      expect(ZfaXraySeam.activeProbe!.surface, ZfaXraySurface.overlay);
    });

    testWidgets(
      "the winning overlay probe keeps the renderer's visibleWhen answer",
      (tester) async {
        final hook = _RecordingHook();
        ZfaXraySeam.attach(hook);
        final document = _conditionalDocument();

        // Enabled or not, the overlay installs its probe and wins the seam;
        // the conditional node must still report the renderer's live answer.
        for (final enabled in [true, false]) {
          await tester.pumpWidget(
            _harness(
              ZfaContractInspectorOverlay(
                root: document.root,
                enabled: enabled,
                child: UiScreenRenderer.fromDocument(
                  document,
                  controller: _TestController(),
                  store: _store(),
                ),
              ),
            ),
          );

          expect(ZfaXraySeam.activeProbe!.surface, ZfaXraySurface.overlay);
          final tree =
              jsonDecode(hook.treeProvider!()!)! as Map<String, Object?>;
          final conditional = _findNode(
            tree['root']! as Map<String, Object?>,
            'display.conditional',
          );
          expect(conditional, isNotNull);
          expect(conditional!['visibleWhen'], 'ui:/show == true');
          expect(conditional['visible'], isTrue, reason: 'enabled: $enabled');
        }
      },
    );

    testWidgets('repeated mount/unmount retains no probe or provider', (
      tester,
    ) async {
      final hook = _RecordingHook();
      ZfaXraySeam.attach(hook);

      for (var i = 0; i < 5; i++) {
        await tester.pumpWidget(
          _harness(
            ZfaContractInspectorOverlay(
              root: _document().root,
              child: const SizedBox(),
            ),
          ),
        );
        expect(ZfaXraySeam.probes, hasLength(1));
        await tester.pumpWidget(_harness(const SizedBox()));
        expect(ZfaXraySeam.probes, isEmpty);
        expect(hook.treeProvider, isNull);
        expect(hook.diffProvider, isNull);
      }
      expect(tester.binding.transientCallbackCount, 0);
    });
  });
}
