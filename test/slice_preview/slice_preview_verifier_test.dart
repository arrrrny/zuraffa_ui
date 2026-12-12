// ZUI-021: contract-id verification and comparable receipts.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/dispatch/ui_action_dispatcher.dart';
import 'package:zuraffa_ui/src/registry/zfa_widget_registry.dart';
import 'package:zuraffa_ui/src/slice_preview/slice_preview_diagnostic.dart';
import 'package:zuraffa_ui/src/slice_preview/slice_preview_receipt.dart';
import 'package:zuraffa_ui/src/slice_preview/slice_preview_resolver.dart';
import 'package:zuraffa_ui/src/slice_preview/slice_preview_scenario.dart';
import 'package:zuraffa_ui/src/slice_preview/slice_preview_spec.dart';
import 'package:zuraffa_ui/src/slice_preview/slice_preview_verifier.dart';

import 'slice_preview_fixture.dart';

final class _IncrementIntent implements ZorphyIntentBase {
  const _IncrementIntent(this.by);

  final int by;

  String get kind => 'increment';

  String intentDigest() => 'increment:$by';
}

final class _IntentController
    extends ZfaController<Object, ZorphyIntentBase, Object> {
  _IntentController(this.store)
    : _state = ZfaSignal<Object>(Object(), Object());

  final ZfaStore store;
  final ZfaSignal<Object> _state;
  final List<ZorphyIntentBase> dispatched = <ZorphyIntentBase>[];

  @override
  ZfaSignal<Object> get state => _state;

  @override
  Future<Result<Object?, AppFailure>> dispatch(
    ZorphyIntentBase intent,
    ZfaContext ctx,
  ) async {
    dispatched.add(intent);
    store.upsert(
      UiScreenDocument.descriptor,
      UiScreenDocument.fromTrusted(
        screenId: 'counter',
        title: 'Counter',
        schemaVersion: 1,
        root: ZfaTextNode.fromTrusted(
          contractId: 'counter.value',
          text: '${(intent as _IncrementIntent).by}',
        ),
        initialLocalParams: const <String, Object?>{},
      ),
    );
    return const Result<Object?, AppFailure>.ok(null);
  }

  @override
  void dispose() {}
}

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

/// Everything one verify run needs, plus the pieces a test asserts on.
final class _Runtime {
  _Runtime()
    : store = ZfaStore(
        registry: ZfaTypeRegistry([UiScreenDocument.descriptor]),
      ),
      domainState = ZfaDomainState() {
    intentController = _IntentController(store);
  }

  final ZfaStore store;
  final ZfaDomainState domainState;
  late final _IntentController intentController;

  UiActionDispatcher dispatcher(ZfaIntentCodecRegistry codecs) =>
      UiActionDispatcher(codecs: codecs, controller: intentController);

  ZfaBindingResolver bindingResolver(Object owner) => ZfaBindingResolver(
    owner: owner,
    store: store,
    domainState: domainState,
  );
}

ZfaIntentCodecRegistry _codecs() => ZfaIntentCodecRegistry(
  decoders: <String, ZfaIntentDecoder>{
    'increment': (payload) {
      final by = payload['by'];
      return BoundaryOk<ZorphyIntentBase>(_IncrementIntent(by is int ? by : 1));
    },
  },
);

Future<
  (
    SlicePreviewReceipt,
    _Runtime,
  )
>
_verify(
  WidgetTester tester, {
  SlicePreviewSpec? spec,
  SlicePreviewAssets? assets,
  List<SlicePreviewInteraction> interactions =
      const <SlicePreviewInteraction>[],
  Set<String> requiredContractIds = const <String>{},
  ZfaWidgetRegistry? registry,
  String? sdkVersion = '3.13.0',
}) async {
  final resolvedSpec = spec ?? twoRouteSpec();
  final resolvedAssets = assets ?? fixtureAssets();
  final resolution = const SlicePreviewResolver().resolve(
    resolvedSpec,
    resolvedAssets,
  );
  final runtime = _Runtime();
  final owner = Object();
  SlicePreviewScenarioState.of(
    resolvedSpec.scenario,
  ).registerDomain(runtime.domainState, owner);
  final resolvedRegistry =
      registry ??
      (ZfaWidgetRegistry.defaultRegistry()
        ..registerSlot('map.view', (context, node) => const SizedBox()));

  final receipt = await const SlicePreviewVerifier().verify(
    tester,
    spec: resolvedSpec,
    resolution: resolution,
    controller: _TestController(),
    store: runtime.store,
    registry: resolvedRegistry,
    bindingResolver: runtime.bindingResolver(owner),
    actions: runtime.dispatcher(_codecs()),
    interactions: interactions,
    requiredContractIds: requiredContractIds,
    sdkVersion: sdkVersion,
  );
  return (receipt, runtime);
}

void main() {
  testWidgets('a serialized button dispatches a typed intent into its store', (
    tester,
  ) async {
    final otherStore = ZfaStore(
      registry: ZfaTypeRegistry([UiScreenDocument.descriptor]),
    );
    final (receipt, runtime) = await _verify(
      tester,
      interactions: const <SlicePreviewInteraction>[
        SlicePreviewInteraction.tap('confirmation.submit'),
      ],
      requiredContractIds: const <String>{'confirmation.submit'},
    );

    expect(receipt.verdict, SlicePreviewVerdict.pass);
    expect(receipt.missingContractIds, isEmpty);
    expect(runtime.intentController.dispatched.single, isA<_IncrementIntent>());
    expect(
      runtime.store.read(UiScreenDocument.descriptor, 'counter'),
      isNotNull,
    );
    expect(otherStore.read(UiScreenDocument.descriptor, 'counter'), isNull);
    expect(otherStore.revision, 0);
  });

  testWidgets('a required interaction that never runs turns coverage red and '
      'names the id', (tester) async {
    final (receipt, _) = await _verify(
      tester,
      interactions: const <SlicePreviewInteraction>[
        SlicePreviewInteraction.tap('confirmation.submit'),
      ],
      requiredContractIds: const <String>{
        'confirmation.submit',
        'confirmation.never',
      },
    );

    expect(receipt.verdict, SlicePreviewVerdict.missingCoverage);
    expect(receipt.missingContractIds, <String>{'confirmation.never'});
    expect(
      receipt.diagnostics.any(
        (diagnostic) => diagnostic.path.contains('confirmation.never'),
      ),
      isTrue,
    );
  });

  testWidgets('a route whose document is missing carries its diagnostic', (
    tester,
  ) async {
    final (receipt, _) = await _verify(
      tester,
      assets: const SlicePreviewAssets(),
    );

    expect(receipt.verdict, SlicePreviewVerdict.boundaryFailure);
    expect(
      receipt.diagnostics.map((diagnostic) => diagnostic.code),
      contains(SlicePreviewDiagnosticCode.missingDocument),
    );
  });

  testWidgets('a malformed document settles as a boundary failure', (
    tester,
  ) async {
    final (receipt, _) = await _verify(
      tester,
      assets: fixtureAssets(
        confirmation: <String, Object?>{
          'screenId': 'confirmation',
          'schemaVersion': 99,
          'title': 'broken',
          'root': <String, Object?>{'nodeType': 'nope'},
        },
      ),
    );

    expect(receipt.verdict, SlicePreviewVerdict.boundaryFailure);
    expect(receipt.diagnostics, isNotEmpty);
    expect(receipt.normalizedHash, isNotEmpty);
  });

  testWidgets('an unallowlisted native slot settles as unsupported slot', (
    tester,
  ) async {
    final (receipt, _) = await _verify(
      tester,
      spec: twoRouteSpec(allowedSlots: const <String>{}),
    );

    expect(receipt.verdict, SlicePreviewVerdict.unsupportedSlot);
  });

  testWidgets('a failed assertion settles as a behavior failure', (
    tester,
  ) async {
    final (receipt, _) = await _verify(
      tester,
      interactions: const <SlicePreviewInteraction>[
        SlicePreviewInteraction.expectText('confirmation.title', 'wrong'),
      ],
    );

    expect(receipt.verdict, SlicePreviewVerdict.behaviorFailure);
  });

  testWidgets('unchanged inputs replay to an equal normalized hash', (
    tester,
  ) async {
    const interactions = <SlicePreviewInteraction>[
      SlicePreviewInteraction.expectVisible('confirmation.title'),
    ];
    final (first, _) = await _verify(tester, interactions: interactions);
    final (second, _) = await _verify(tester, interactions: interactions);

    expect(first.normalizedHash, second.normalizedHash);
  });

  testWidgets('mutating the document or the scenario invalidates the receipt', (
    tester,
  ) async {
    const interactions = <SlicePreviewInteraction>[
      SlicePreviewInteraction.expectVisible('confirmation.title'),
    ];
    final (base, _) = await _verify(tester, interactions: interactions);
    final (mutatedDocument, _) = await _verify(
      tester,
      interactions: interactions,
      assets: fixtureAssets(confirmation: simpleDocument('confirmation')),
    );
    final (mutatedScenario, _) = await _verify(
      tester,
      interactions: interactions,
      spec: SlicePreviewSpec(
        sliceId: 'checkout',
        initialRoute: '/checkout/confirmation',
        routes: twoRouteSpec().routes,
        scenario: SliceScenario.failed,
        allowedSlots: const <String>{'map.view'},
      ),
    );

    expect(base.verdict, SlicePreviewVerdict.pass);
    expect(mutatedDocument.normalizedHash, isNot(base.normalizedHash));
    expect(mutatedScenario.normalizedHash, isNot(base.normalizedHash));
    expect(mutatedScenario.scenarioHash, isNot(base.scenarioHash));
  });

  testWidgets('a verify with nothing to prove is never green', (tester) async {
    final (receipt, _) = await _verify(tester);

    expect(receipt.verdict, SlicePreviewVerdict.missingCoverage);
    expect(receipt.isGreen, isFalse);
    expect(
      receipt.diagnostics.map((diagnostic) => diagnostic.code),
      contains(SlicePreviewDiagnosticCode.missingCoverage),
    );
  });

  testWidgets('a registry that cannot render a node is diagnosed before '
      'launch', (tester) async {
    final (receipt, _) = await _verify(
      tester,
      registry: ZfaWidgetRegistry(),
    );

    expect(receipt.verdict, SlicePreviewVerdict.boundaryFailure);
    expect(
      receipt.diagnostics.map((diagnostic) => diagnostic.code),
      contains(SlicePreviewDiagnosticCode.unknownNode),
    );
  });
}
