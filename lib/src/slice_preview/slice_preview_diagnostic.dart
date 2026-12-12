// Structured, redacted diagnostics for slice previews.
//
// A diagnostic names WHAT failed and WHERE (a route path plus a JSON
// pointer), never the offending payload: documents can carry user data, so
// the message and the fields recorded here are bounded to a code, a pointer,
// an expected shape and the actual *type*.

import 'package:flutter/foundation.dart';

/// How much a [SlicePreviewDiagnostic] blocks a preview.
enum SlicePreviewSeverity {
  /// The preview cannot run or cannot be trusted.
  error,

  /// The preview can run, but the evidence is weaker than it looks.
  warning,
}

/// The machine-readable reason a diagnostic was raised.
enum SlicePreviewDiagnosticCode {
  /// Two routes declare the same path.
  duplicateRoute,

  /// The spec's initial route is not declared.
  missingInitialRoute,

  /// A route references a document that was not supplied.
  missingDocument,

  /// A route references a schema that was not supplied.
  missingSchema,

  /// The document's `schemaVersion` is outside the range this runtime
  /// understands.
  unsupportedSchemaVersion,

  /// The document's `schemaVersion` disagrees with the schema it references.
  schemaVersionMismatch,

  /// The document is a v7 `uinode` document, not a v8 screen document.
  legacyDocument,

  /// The document is not a JSON object, or a schema reference is malformed.
  invalidReference,

  /// The boundary parser rejected the document.
  malformedDocument,

  /// A node type has no renderer in the supplied registry.
  unknownNode,

  /// A slot node names a native slot that is not allowlisted.
  unregisteredSlot,

  /// Two nodes in one document share a contract id.
  duplicateContractId,

  /// The document carries no contract ids, so no interaction can be proven.
  noContractIds,

  /// A required contract-id interaction never ran.
  missingCoverage,

  /// A contract-id interaction ran and failed.
  behaviorFailure,

  /// An interaction did not finish inside the configured bound.
  timeout,

  /// The host could not run the preview for an environment reason.
  inconclusiveEnvironment,
}

/// One structured slice-preview diagnostic.
@immutable
final class SlicePreviewDiagnostic {
  /// Creates a diagnostic.
  const SlicePreviewDiagnostic({
    required this.code,
    required this.path,
    required this.message,
    this.severity = SlicePreviewSeverity.error,
    this.expected,
    this.actual,
    this.hint,
  });

  /// Why this diagnostic was raised.
  final SlicePreviewDiagnosticCode code;

  /// Where it was raised: a route/document path plus a JSON pointer.
  final String path;

  /// A short, redacted description of the failure.
  final String message;

  /// Whether the diagnostic blocks the preview.
  final SlicePreviewSeverity severity;

  /// The expected shape, when one applies.
  final String? expected;

  /// The actual *type* or shape found, never the payload value.
  final String? actual;

  /// An actionable next step, when one is known.
  final String? hint;

  /// Whether this diagnostic blocks the preview.
  bool get isError => severity == SlicePreviewSeverity.error;

  /// The redacted wire form.
  Map<String, Object?> toJson() => <String, Object?>{
    'code': code.name,
    'severity': severity.name,
    'path': path,
    'message': message,
    if (expected != null) 'expected': expected,
    if (actual != null) 'actual': actual,
    if (hint != null) 'hint': hint,
  };

  @override
  String toString() => '${severity.name} ${code.name} at $path: $message';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SlicePreviewDiagnostic &&
          code == other.code &&
          path == other.path &&
          message == other.message &&
          severity == other.severity &&
          expected == other.expected &&
          actual == other.actual &&
          hint == other.hint;

  @override
  int get hashCode =>
      Object.hash(code, path, message, severity, expected, actual, hint);
}
