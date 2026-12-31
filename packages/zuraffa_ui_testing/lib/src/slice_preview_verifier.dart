// Contract-id verification for a slice preview (ZUI-021).
//
// The verifier is the in-process half of `zfa slice verify`: it mounts the
// real [SlicePreviewHost], drives the declared interactions through the
// ZUI-016 contract-id helpers, collects their receipts, and classifies the run
// into one versioned [SlicePreviewReceipt]. Finder presence alone is never
// coverage: only a passed interaction receipt covers a contract id, and an
// interaction that never ran leaves its id missing.
//
// Like the ZUI-016 harness, this file runs inside a test and is exported from
// the consumer entrypoint `package:zuraffa_ui_testing/contract_id.dart`, whose
// `flutter_test` dependency carries it.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';

import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/binding/zfa_ui_state_binder.dart';
import 'package:zuraffa_ui/src/dispatch/ui_action_dispatcher.dart';
import 'package:zuraffa_ui/src/registry/zfa_widget_registry.dart';
import 'package:zuraffa_ui/src/slice_preview/slice_preview_diagnostic.dart';
import 'package:zuraffa_ui/src/slice_preview/slice_preview_host.dart';
import 'package:zuraffa_ui/src/slice_preview/slice_preview_receipt.dart';
import 'package:zuraffa_ui/src/slice_preview/slice_preview_resolver.dart';
import 'package:zuraffa_ui/src/slice_preview/slice_preview_scenario.dart';
import 'package:zuraffa_ui/src/slice_preview/slice_preview_spec.dart';
import 'package:zuraffa_ui/src/slice_preview/stable_digest.dart';

import 'package:zuraffa_ui_testing/src/contract_id_finders.dart';
import 'package:zuraffa_ui_testing/src/test_contract_id_runner.dart';

/// The kind of contract-id interaction to run.
enum SliceInteractionKind {
  /// Tap the node.
  tap,

  /// Enter text into the node.
  enterText,

  /// Assert the node is visible.
  expectVisible,

  /// Assert the node renders the given text.
  expectText,
}

/// One declared contract-id interaction.
@immutable
final class SlicePreviewInteraction {
  /// Taps [contractId].
  const SlicePreviewInteraction.tap(this.contractId)
    : kind = SliceInteractionKind.tap,
      text = null;

  /// Enters [text] into [contractId].
  const SlicePreviewInteraction.enterText(this.contractId, this.text)
    : kind = SliceInteractionKind.enterText;

  /// Asserts [contractId] is visible.
  const SlicePreviewInteraction.expectVisible(this.contractId)
    : kind = SliceInteractionKind.expectVisible,
      text = null;

  /// Asserts [contractId] renders [text].
  const SlicePreviewInteraction.expectText(this.contractId, this.text)
    : kind = SliceInteractionKind.expectText;

  /// The contract id addressed.
  final String contractId;

  /// The interaction kind.
  final SliceInteractionKind kind;

  /// The text entered or asserted, when the kind needs one.
  final String? text;
}

/// Runs a resolved slice preview and emits its receipt.
final class SlicePreviewVerifier {
  /// Creates a verifier bounding every interaction by [timeout].
  const SlicePreviewVerifier({this.timeout = const Duration(seconds: 30)});

  /// The per-interaction bound.
  ///
  /// It is enforced with [Future.timeout], so it rides the ambient timer:
  /// inside a `testWidgets` body that timer is the fake clock, and the bound
  /// only fires when the interaction advances time itself (e.g. a
  /// `pumpAndSettle`). A genuinely stuck interaction that never pumps cannot
  /// be bounded from here and is caught by the test framework's own timeout
  /// instead; running the interaction under `tester.runAsync` would give it a
  /// real clock, but pumping interactions deadlock in that zone.
  final Duration timeout;

  /// Runs [route] of [spec] and returns its receipt.
  ///
  /// The caller owns isolation: pass a fresh [store], a fresh domain state
  /// inside [bindingResolver], and a controller scoped to this preview. No
  /// production adapter or credential is touched here.
  Future<SlicePreviewReceipt> verify(
    WidgetTester tester, {
    required SlicePreviewSpec spec,
    required SlicePreviewResolution resolution,
    required ZfaController<Object, ZorphyIntentBase, Object> controller,
    required ZfaStore store,
    String? route,
    ZfaWidgetRegistry? registry,
    ZfaBindingResolver? bindingResolver,
    ZfaUiStateBinder? uiState,
    UiActionDispatcher? actions,
    List<SlicePreviewInteraction> interactions = const [],
    Set<String> requiredContractIds = const <String>{},
    String? sdkVersion,
  }) async {
    final selectedRoute = route ?? spec.initialRoute;
    final scenarioState = SlicePreviewScenarioState.of(spec.scenario);
    final resolved = resolution.route(selectedRoute);
    final declared = spec.routeFor(selectedRoute);
    final diagnostics = <SlicePreviewDiagnostic>[
      for (final diagnostic in resolution.diagnostics)
        if (diagnostic.path == selectedRoute ||
            diagnostic.path.startsWith('$selectedRoute#') ||
            diagnostic.path == declared?.documentPath ||
            diagnostic.path == declared?.schemaPath)
          diagnostic,
    ];
    if (resolved != null && registry != null) {
      final registered = registry.registeredNodeTypes.toSet();
      for (final node in SlicePreviewResolver.walk(resolved.document.root)) {
        if (!SlicePreviewResolver.isRenderable(node, registered)) {
          diagnostics.add(
            SlicePreviewDiagnostic(
              code: SlicePreviewDiagnosticCode.unknownNode,
              path: '$selectedRoute#${node.contractId}',
              message: 'no renderer is registered for ${node.runtimeType}',
              actual: '${node.runtimeType}',
              hint: 'register the node type on ZfaWidgetRegistry',
            ),
          );
        }
      }
    }
    final stopwatch = Stopwatch()..start();

    if (resolved == null ||
        diagnostics.any((diagnostic) => diagnostic.isError)) {
      final verdict =
          diagnostics.any(
            (diagnostic) =>
                diagnostic.code == SlicePreviewDiagnosticCode.unregisteredSlot,
          )
          ? SlicePreviewVerdict.unsupportedSlot
          : SlicePreviewVerdict.boundaryFailure;
      return _receipt(
        spec: spec,
        route: selectedRoute,
        scenarioState: scenarioState,
        resolved: resolved,
        verdict: verdict,
        interactions: const <SlicePreviewInteractionRecord>[],
        diagnostics: diagnostics,
        requiredContractIds: requiredContractIds,
        sdkVersion: sdkVersion,
        durationMs: stopwatch.elapsedMilliseconds,
      );
    }

    final collected = <SlicePreviewInteractionRecord>[];
    final previousSink = contractReceiptSink;
    contractReceiptSink = (receipt) {
      collected.add(
        SlicePreviewInteractionRecord(
          contractId: receipt.contractId,
          role: receipt.role,
          status: receipt.status,
          detail: receipt.status == ContractReceipt.statusPassed
              ? null
              : receipt.detail?.split('\n').first ?? 'failed',
        ),
      );
    };

    var verdict = SlicePreviewVerdict.pass;
    try {
      try {
        await tester.pumpWidget(
          SlicePreviewHost(
            resolution: resolution,
            route: selectedRoute,
            controller: controller,
            store: store,
            registry: registry,
            bindingResolver: bindingResolver,
            uiState: uiState,
            actions: actions,
          ),
        );
        if (scenarioState.settle > Duration.zero) {
          await tester.pump(scenarioState.settle);
        } else {
          await tester.pump();
        }
      } on Object catch (error) {
        verdict = SlicePreviewVerdict.inconclusiveEnvironment;
        diagnostics.add(
          SlicePreviewDiagnostic(
            code: SlicePreviewDiagnosticCode.inconclusiveEnvironment,
            path: selectedRoute,
            message: 'the preview host could not start',
            actual: '${error.runtimeType}',
          ),
        );
      }

      if (verdict == SlicePreviewVerdict.pass) {
        for (final interaction in interactions) {
          try {
            await _run(tester, interaction).timeout(timeout);
          } on TimeoutException {
            verdict = SlicePreviewVerdict.timeout;
            diagnostics.add(
              SlicePreviewDiagnostic(
                code: SlicePreviewDiagnosticCode.timeout,
                path: '$selectedRoute#${interaction.contractId}',
                message: 'the interaction did not finish inside the bound',
                expected: '${timeout.inSeconds}s',
              ),
            );
            break;
          } on Object catch (error) {
            verdict = SlicePreviewVerdict.behaviorFailure;
            diagnostics.add(
              SlicePreviewDiagnostic(
                code: SlicePreviewDiagnosticCode.behaviorFailure,
                path: '$selectedRoute#${interaction.contractId}',
                message: 'the interaction did not behave as asserted',
                actual: '${error.runtimeType}',
              ),
            );
            break;
          }
        }
      }
    } finally {
      contractReceiptSink = previousSink;
    }

    final covered = <String>{
      for (final interaction in collected)
        if (interaction.passed && interaction.role != ContractReceipt.roleTest)
          interaction.contractId,
    };
    final missing = requiredContractIds.difference(covered);
    if (verdict == SlicePreviewVerdict.pass && missing.isNotEmpty) {
      verdict = SlicePreviewVerdict.missingCoverage;
      for (final contractId in missing) {
        diagnostics.add(
          SlicePreviewDiagnostic(
            code: SlicePreviewDiagnosticCode.missingCoverage,
            path: '$selectedRoute#$contractId',
            message: 'a required contract-id interaction never ran',
            hint: 'declare and run an interaction for $contractId',
          ),
        );
      }
    }
    if (verdict == SlicePreviewVerdict.pass &&
        interactions.isEmpty &&
        requiredContractIds.isEmpty) {
      verdict = SlicePreviewVerdict.missingCoverage;
      diagnostics.add(
        SlicePreviewDiagnostic(
          code: SlicePreviewDiagnosticCode.missingCoverage,
          path: selectedRoute,
          message:
              'no interaction ran and no contract id was required, so '
              'nothing was proven',
          hint: 'declare at least one interaction or a required contract id',
        ),
      );
    }

    return _receipt(
      spec: spec,
      route: selectedRoute,
      scenarioState: scenarioState,
      resolved: resolved,
      verdict: verdict,
      interactions: collected,
      diagnostics: diagnostics,
      requiredContractIds: requiredContractIds,
      sdkVersion: sdkVersion,
      durationMs: stopwatch.elapsedMilliseconds,
    );
  }

  Future<void> _run(
    WidgetTester tester,
    SlicePreviewInteraction interaction,
  ) async {
    switch (interaction.kind) {
      case SliceInteractionKind.tap:
        await tester.tapContract(interaction.contractId);
      case SliceInteractionKind.enterText:
        await tester.enterContractText(
          interaction.contractId,
          interaction.text ?? '',
        );
      case SliceInteractionKind.expectVisible:
        tester.expectContractVisible(interaction.contractId);
      case SliceInteractionKind.expectText:
        tester.expectContractText(
          interaction.contractId,
          interaction.text ?? '',
        );
    }
  }

  SlicePreviewReceipt _receipt({
    required SlicePreviewSpec spec,
    required String route,
    required SlicePreviewScenarioState scenarioState,
    required SlicePreviewResolvedRoute? resolved,
    required SlicePreviewVerdict verdict,
    required List<SlicePreviewInteractionRecord> interactions,
    required List<SlicePreviewDiagnostic> diagnostics,
    required Set<String> requiredContractIds,
    required String? sdkVersion,
    required int durationMs,
  }) {
    final document = resolved?.document;
    return SlicePreviewReceipt(
      sliceId: spec.sliceId,
      route: route,
      scenario: scenarioState.scenario.name,
      verdict: verdict,
      interactions: List<SlicePreviewInteractionRecord>.unmodifiable(
        interactions,
      ),
      diagnostics: List<SlicePreviewDiagnostic>.unmodifiable(diagnostics),
      requiredContractIds: requiredContractIds,
      documentHash: resolved?.documentHash,
      schemaHash: resolved?.schemaHash,
      scenarioHash: scenarioState.hash,
      screenHash: document == null
          ? null
          : stableDigest(
              canonicalJson(<String, Object?>{
                'screenId': document.screenId,
                'title': document.title,
                'schemaVersion': document.schemaVersion,
                'contractIds': resolved!.contractIds,
              }),
            ),
      sdkVersion: sdkVersion,
      sourceIdentity: spec.sourceIdentity,
      candidateId: spec.candidateId,
      durationMs: durationMs,
    );
  }
}
