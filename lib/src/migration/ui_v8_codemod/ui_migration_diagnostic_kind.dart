part of '../ui_v8_codemod.dart';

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

/// Converts v7 `ShadNodeTree` JSON into typed v8 [UiScreenDocument]s.
class UiV8Codemod {
  const UiV8Codemod();

  /// The v7 `widgetType` vocabulary this codemod maps.
  ///
  /// Mirrors the switch in [_Migration.node]; the corpus test compares it
  /// with `ShadNodeParser().supportedWidgetTypes` so a v7 node added without
  /// a v8 mapping is caught as drift, not discovered by a user.
  static const Set<String> supportedWidgetTypes = <String>{
    'button',
    'badge',
    'text',
    'card',
    'cardHeader',
    'cardFooter',
    'input',
    'select',
    'selectOption',
    'checkbox',
    'switch',
    'radioGroup',
    'radioOption',
    'formItem',
    'tabs',
    'tab',
    'tabPane',
    'progress',
    'separator',
    'tooltip',
    'sheet',
    'dialog',
    'popover',
    'toast',
    'row',
    'column',
    'stack',
    'padding',
    'expanded',
    'sizedBox',
    'listView',
    'image',
    'icon',
  };

  /// Migrates [input] (a JSON string or a decoded map).
  ///
  /// [document] names the source in every diagnostic; [screenId] and [title]
  /// fill the v8 envelope (defaults derive from [document]).
  ///
  /// Idempotent: a payload whose root already carries a v8 `nodeType` is
  /// decoded, not migrated, and returned with `changed: false`.
  UiMigrationResult migrate(
    Object? input, {
    String document = 'document',
    String? screenId,
    String? title,
  }) {
    final Map<String, Object?> payload;
    try {
      payload = _decodePayload(input);
    } on FormatException catch (error) {
      return UiMigrationResult(
        document: document,
        diagnostics: const <UiMigrationDiagnostic>[],
        error: 'payload is not valid JSON: ${error.message}',
      );
    }
    final rawRoot = payload['root'];
    final rootMap = rawRoot is Map ? _asMap(rawRoot) : null;
    if (rootMap != null && rootMap['nodeType'] is String) {
      return _alreadyV8(payload, document);
    }

    final version = payload['schemaVersion'];
    if (version != null) {
      if (version is! int || version < 1) {
        return _failure(
          document,
          'schemaVersion must be a positive integer, got $version',
        );
      }
      if (version > UiScreenSchemaVersion.current - 1) {
        return _failure(
          document,
          'a widgetType (v7) document is stamped schemaVersion $version; '
          'schemaVersion ${UiScreenSchemaVersion.current} is the v8 '
          'nodeType protocol',
        );
      }
    }
    if (rootMap == null) {
      return _failure(document, 'envelope requires an object "root" node');
    }
    final widgetType = rootMap['widgetType'];
    if (widgetType is! String) {
      return _failure(
        document,
        'root is neither a v8 node (nodeType) nor a v7 node (widgetType)',
      );
    }

    final migration = _Migration(document);
    final UiNode root;
    try {
      root = migration.node(rootMap, '/root');
    } on _UnmigratableRoot catch (error) {
      return UiMigrationResult(
        document: document,
        diagnostics: migration.diagnostics,
        error: error.reason,
      );
    }

    final name = _documentName(document);
    final screen = UiScreenDocument.fromTrusted(
      screenId: screenId ?? name,
      title: title ?? name,
      schemaVersion: UiScreenSchemaVersion.current,
      root: root,
      initialLocalParams: const <String, Object?>{},
    );

    final violations = const UiScreenBoundaryParser().validate(screen);
    if (violations.isNotEmpty) {
      final first = violations.first;
      return UiMigrationResult(
        document: document,
        diagnostics: migration.diagnostics,
        error:
            'the migrated document is not a valid v8 document: '
            '${first.path} expected ${first.expected}, got ${first.actual}',
      );
    }
    return UiMigrationResult(
      document: document,
      screen: screen,
      diagnostics: List<UiMigrationDiagnostic>.unmodifiable(
        migration.diagnostics,
      ),
    );
  }

  UiMigrationResult _alreadyV8(
    Map<String, Object?> payload,
    String document,
  ) {
    final decoded = const UiScreenBoundaryParser().parse(payload);
    return switch (decoded) {
      BoundaryOk<UiScreenDocument>(:final value) => UiMigrationResult(
        document: document,
        screen: value,
        changed: false,
        diagnostics: <UiMigrationDiagnostic>[
          UiMigrationDiagnostic(
            document: document,
            jsonPointer: '/root/nodeType',
            reason: 'already a v8 document; nothing to migrate',
            targetApi: 'UiScreenDocument.fromWire',
            kind: UiMigrationDiagnosticKind.decision,
          ),
        ],
      ),
      BoundaryErr<UiScreenDocument>(:final violations) => _failure(
        document,
        'input looks like v8 but is invalid: '
        '${violations.first.path} expected ${violations.first.expected}, '
        'got ${violations.first.actual}',
      ),
    };
  }

  static UiMigrationResult _failure(String document, String reason) =>
      UiMigrationResult(
        document: document,
        diagnostics: const <UiMigrationDiagnostic>[],
        error: reason,
      );

  static String _documentName(String document) {
    final slash = document.lastIndexOf('/');
    final base = slash < 0 ? document : document.substring(slash + 1);
    return base.endsWith('.json')
        ? base.substring(0, base.length - '.json'.length)
        : base;
  }

  static Map<String, Object?> _decodePayload(Object? input) {
    final decoded = input is String ? jsonDecode(input) : input;
    if (decoded is! Map) {
      throw const FormatException('payload must be a JSON object');
    }
    return _asMap(decoded);
  }
}

/// Thrown internally when the root node has no v8 representation at all.
class _UnmigratableRoot implements Exception {
  const _UnmigratableRoot(this.reason);
  final String reason;
}

Map<String, Object?>? _objectOrNull(Object? value) =>
    value is Map ? _asMap(value) : null;

Map<String, Object?> _asMap(Map<Object?, Object?> map) {
  final out = <String, Object?>{};
  map.forEach((key, value) {
    if (key is String) out[key] = value;
  });
  return out;
}
