// Versioned slice-preview receipts (ZUI-021).
//
// A receipt is the comparable, hash-bound evidence `zfa slice verify` emits:
// it records the document/schema/scenario hashes, the contract-id coverage,
// every interaction's outcome, the renderer/SDK versions and the candidate
// identity, and classifies the run into exactly one verdict. Two runs with
// identical inputs produce an identical [SlicePreviewReceipt.normalizedHash];
// changing a document, a scenario, the SDK or the source commit invalidates
// it.

import 'package:zorphy_annotation/zorphy_annotation.dart';

import 'package:zuraffa_ui/src/slice_preview/contract_receipt_roles.dart';
import 'package:zuraffa_ui/src/slice_preview/slice_preview_diagnostic.dart';
import 'package:zuraffa_ui/src/slice_preview/stable_digest.dart';

part 'slice_preview_receipt.zorphy.dart';

/// The renderer surface version recorded in every receipt.
const String slicePreviewRendererVersion = 'zuraffa_ui.slice_preview.v1';

/// The receipt schema id.
const String slicePreviewReceiptSchema = 'slice_preview.v1';

/// The single classification of one preview run.
enum SlicePreviewVerdict {
  /// Every required interaction ran and passed.
  pass,

  /// An interaction ran and the UI did not behave as asserted.
  behaviorFailure,

  /// A document was malformed, version-mismatched or otherwise unbounded.
  boundaryFailure,

  /// The document requested a native slot the slice does not allowlist.
  unsupportedSlot,

  /// A required contract-id interaction never ran.
  missingCoverage,

  /// An interaction did not finish inside the configured bound.
  timeout,

  /// The host could not run the preview for an environment reason.
  inconclusiveEnvironment,
}

/// One interaction's recorded outcome.
@ZorphyValue()
abstract class $SlicePreviewInteractionRecord {
  /// Creates a record.
  const $SlicePreviewInteractionRecord({
    required this.contractId,
    required this.role,
    required this.status,
    this.detail,
  });

  /// The contract id the interaction addressed.
  final String contractId;

  /// The semantic role (`tap`, `enterText`, `expectVisible`, …).
  final String role;

  /// `passed` or `failed`.
  final String status;

  /// The failure detail, when the interaction failed.
  final String? detail;
}

/// Derived views over a [SlicePreviewInteractionRecord].
extension SlicePreviewInteractionRecordX on SlicePreviewInteractionRecord {
  /// Whether this interaction actually exercised the contract.
  bool get passed => status == 'passed';
}

/// The machine-readable evidence of one preview run.
@immutable
final class SlicePreviewReceipt {
  /// Creates a receipt.
  const SlicePreviewReceipt({
    required this.sliceId,
    required this.route,
    required this.scenario,
    required this.verdict,
    required this.interactions,
    required this.diagnostics,
    required this.requiredContractIds,
    this.documentHash,
    this.schemaHash,
    this.scenarioHash,
    this.screenHash,
    this.sdkVersion,
    this.sourceIdentity,
    this.candidateId,
    this.durationMs = 0,
  });

  /// The composed slice id.
  final String sliceId;

  /// The route the preview rendered.
  final String route;

  /// The scenario name.
  final String scenario;

  /// The single classification of this run.
  final SlicePreviewVerdict verdict;

  /// Every interaction receipt collected, in execution order.
  final List<SlicePreviewInteractionRecord> interactions;

  /// Every structured diagnostic collected.
  final List<SlicePreviewDiagnostic> diagnostics;

  /// The contract ids this preview is required to exercise.
  final Set<String> requiredContractIds;

  /// The digest of the rendered document's wire JSON.
  final String? documentHash;

  /// The digest of the referenced schema JSON.
  final String? schemaHash;

  /// The digest of the scenario state.
  final String? scenarioHash;

  /// The digest of the routed screen document, when one was resolved.
  final String? screenHash;

  /// The Dart/Flutter SDK version, when the host supplied it.
  final String? sdkVersion;

  /// The source commit or candidate identity.
  final String? sourceIdentity;

  /// The agent candidate id.
  final String? candidateId;

  /// Wall-clock duration; excluded from [normalizedHash].
  final int durationMs;

  /// The renderer surface version recorded in this receipt.
  String get rendererVersion => slicePreviewRendererVersion;

  /// The contract ids actually exercised by a passed interaction.
  Set<String> get coveredContractIds => <String>{
    for (final interaction in interactions)
      if (interaction.passed && interaction.role != ContractReceiptRoles.test)
        interaction.contractId,
  };

  /// The required contract ids that no passed interaction covered.
  Set<String> get missingContractIds =>
      requiredContractIds.difference(coveredContractIds);

  /// Whether this receipt is green.
  bool get isGreen => verdict == SlicePreviewVerdict.pass;

  /// The full diagnostic view of this run.
  ///
  /// This is a derived, human/machine-readable projection (it carries computed
  /// coverage sets and the renderer version), not a persisted boundary wire
  /// codec: the typed wire of the values it contains is generated by zorphy.
  Map<String, Object?> debugJson() => <String, Object?>{
    'schema': slicePreviewReceiptSchema,
    'sliceId': sliceId,
    'route': route,
    'scenario': scenario,
    'verdict': verdict.name,
    'rendererVersion': rendererVersion,
    if (sdkVersion != null) 'sdkVersion': sdkVersion,
    if (sourceIdentity != null) 'sourceIdentity': sourceIdentity,
    if (candidateId != null) 'candidateId': candidateId,
    if (screenHash != null) 'screenHash': screenHash,
    if (documentHash != null) 'documentHash': documentHash,
    if (schemaHash != null) 'schemaHash': schemaHash,
    if (scenarioHash != null) 'scenarioHash': scenarioHash,
    'requiredContractIds': requiredContractIds.toList()..sort(),
    'coveredContractIds': coveredContractIds.toList()..sort(),
    'missingContractIds': missingContractIds.toList()..sort(),
    'interactions': <Object?>[
      for (final interaction in interactions) interaction.toWire(),
    ],
    'diagnostics': <Object?>[
      for (final diagnostic in diagnostics) diagnostic.toWire(),
    ],
    'durationMs': durationMs,
  };

  /// The diagnostic view without volatile fields, the input to
  /// [normalizedHash].
  Map<String, Object?> normalizedJson() {
    final json = debugJson()..remove('durationMs');
    return json;
  }

  /// The stable digest of [normalizedJson].
  ///
  /// Identical inputs produce an identical hash; a changed document,
  /// scenario, SDK or source identity changes it.
  String get normalizedHash => stableDigest(canonicalJson(normalizedJson()));
}
