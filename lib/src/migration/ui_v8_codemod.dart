// The v7 -> v8 UiScreenDocument codemod (ZUI-020).
//
// The v7 `ShadNodeTree` wire (a `widgetType` discriminated tree, spec 1100)
// is converted into the v8 `UiScreenDocument` wire (`nodeType` discriminated,
// ZUI-001) as a TYPED document: every node is built through its v8
// `fromTrusted` constructor, never by text substitution.
//
// Two invariants drive the design:
//
// * **The output is always a valid v8 document.** Contract ids are unique by
//   construction (a v7 `id` is preserved when possible, a deterministic
//   path-derived id fills the gap), and the result is re-validated through
//   [UiScreenBoundaryParser] before it is returned.
// * **Nothing is dropped silently.** A v7 field or construct with no v8
//   counterpart produces a [UiMigrationDiagnostic] naming the document, the
//   JSON pointer, the reason and the target v8 API to use instead.
//
// This library is deliberately Flutter-free: it reads the v7 wire as JSON
// (the same shape `canonicalJson` emits) instead of importing the v7 typed
// node library, which pulls `package:flutter`. That keeps the migration
// runnable as a plain `dart run bin/migrate_ui_v8.dart`.
import 'dart:convert';

import 'package:zorphy_annotation/zorphy_annotation.dart';

import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/boundary/ui_screen_boundary_parser.dart';
import 'package:zuraffa_ui/src/migration/ui_schema_version.dart';

part 'ui_v8_codemod.zorphy.dart';
part 'ui_v8_codemod/codemod.dart';
part 'ui_v8_codemod/migration.dart';
part 'ui_v8_codemod/node_mapping.dart';

/// What a [UiMigrationDiagnostic] is about.
enum UiMigrationDiagnosticKind {
  /// A v7 field has no v8 field and its value was dropped.
  droppedField,

  /// A v7 construct was approximated by a different v8 node shape.
  approximatedNode,

  /// A v7 construct cannot be represented in v8 at all.
  unsupportedNode,

  /// A semantic choice the codemod made that a human should confirm.
  decision,
}

/// One lossy or noteworthy point of a migrated document.
///
/// [jsonPointer] is the RFC 6901 pointer of the offending v7 value,
/// [targetApi] names the v8 API to use instead (or `none` when v8 has no
/// equivalent), and [reason] says what happened.
@ZorphyValue()
abstract class $UiMigrationDiagnostic {
  const $UiMigrationDiagnostic({
    required this.document,
    required this.jsonPointer,
    required this.reason,
    required this.targetApi,
    required this.kind,
  });

  /// The migrated document's name (its source file, or a caller label).
  final String document;

  /// RFC 6901 pointer into the v7 payload.
  final String jsonPointer;

  /// Human-readable explanation of the loss or decision.
  final String reason;

  /// The v8 API that covers the v7 construct, or `none`.
  final String targetApi;

  /// The class of the diagnostic.
  final UiMigrationDiagnosticKind kind;
}

/// Derived views over a [UiMigrationDiagnostic].
extension UiMigrationDiagnosticX on UiMigrationDiagnostic {
  /// Whether this diagnostic reports a capability the v8 AST does not carry.
  ///
  /// A [UiMigrationDiagnosticKind.decision] is informational and therefore
  /// never manual work.
  bool get isManualWork => kind != UiMigrationDiagnosticKind.decision;
}

/// The outcome of migrating one document.
class UiMigrationResult {
  const UiMigrationResult({
    required this.document,
    required this.diagnostics,
    this.screen,
    this.error,
    this.changed = true,
  });

  /// The migrated document's name.
  final String document;

  /// The typed v8 document, or `null` when [error] is set.
  final UiScreenDocument? screen;

  /// Whether the input was actually transformed.
  ///
  /// `false` for an input that is already a v8 document (idempotence: a second
  /// migration is a no-op and returns the same document).
  final bool changed;

  /// The diagnostics collected while migrating.
  final List<UiMigrationDiagnostic> diagnostics;

  /// The failure reason, when the input could not be migrated at all.
  final String? error;

  /// Whether the migration succeeded.
  bool get isOk => error == null && screen != null;

  /// Whether at least one diagnostic needs a human decision.
  bool get hasManualWork => diagnostics.any((d) => d.isManualWork);

  /// The migrated document's wire JSON, or `null` on failure.
  ///
  /// This is the wire of [screen], not of this report: the report's own
  /// fields have no persisted wire.
  Map<String, Object?>? migratedWire() => screen?.toWire();

  /// The derived, loggable view of this report.
  Map<String, Object?> debugJson() => <String, Object?>{
    'document': document,
    'changed': changed,
    'ok': isOk,
    if (error != null) 'error': error,
    if (screen != null) 'schemaVersion': screen!.schemaVersion,
    'manualWork': hasManualWork,
    'diagnostics': <Object?>[for (final d in diagnostics) d.toWire()],
  };
}
