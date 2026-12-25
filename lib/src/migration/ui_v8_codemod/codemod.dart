part of '../ui_v8_codemod.dart';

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
