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
class UiMigrationDiagnostic {
  const UiMigrationDiagnostic({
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

  /// Whether this diagnostic reports a capability the v8 AST does not carry.
  ///
  /// A [UiMigrationDiagnosticKind.decision] is informational and therefore
  /// never manual work.
  bool get isManualWork => kind != UiMigrationDiagnosticKind.decision;

  Map<String, Object?> toJson() => <String, Object?>{
    'document': document,
    'jsonPointer': jsonPointer,
    'kind': kind.name,
    'reason': reason,
    'targetApi': targetApi,
  };

  @override
  String toString() =>
      '$document $jsonPointer [${kind.name}] $reason (target: $targetApi)';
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

  /// The migrated wire JSON, or `null` on failure.
  Map<String, Object?>? toWire() => screen?.toWire();

  Map<String, Object?> toJson() => <String, Object?>{
    'document': document,
    'changed': changed,
    'ok': isOk,
    if (error != null) 'error': error,
    if (screen != null) 'schemaVersion': screen!.schemaVersion,
    'manualWork': hasManualWork,
    'diagnostics': <Object?>[for (final d in diagnostics) d.toJson()],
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

class _Migration {
  _Migration(this.document);

  final String document;
  final List<UiMigrationDiagnostic> diagnostics = <UiMigrationDiagnostic>[];
  final Set<String> _contractIds = <String>{};

  // ── diagnostics ─────────────────────────────────────────────────────────

  void report(
    UiMigrationDiagnosticKind kind,
    String pointer,
    String reason,
    String targetApi,
  ) {
    diagnostics.add(
      UiMigrationDiagnostic(
        document: document,
        jsonPointer: pointer,
        reason: reason,
        targetApi: targetApi,
        kind: kind,
      ),
    );
  }

  void dropped(String pointer, String field, [String targetApi = 'none']) {
    report(
      UiMigrationDiagnosticKind.droppedField,
      pointer,
      'v7 field "$field" has no v8 counterpart',
      targetApi,
    );
  }

  // ── contract ids ────────────────────────────────────────────────────────

  /// Allocates the contract id of the node at [path].
  ///
  /// A non-empty v7 `id` is preserved (contract stability); otherwise, or on
  /// collision, a deterministic path-derived id is used.
  String contractId(Object? preferred, String path) {
    var candidate = preferred is String ? preferred.trim() : '';
    if (candidate.isEmpty) {
      candidate = 'v7.${_dotted(path)}';
    }
    var unique = candidate;
    var suffix = 2;
    while (!_contractIds.add(unique)) {
      unique = '$candidate.$suffix';
      suffix++;
    }
    return unique;
  }

  static String _dotted(String pointer) {
    final trimmed = pointer.startsWith('/') ? pointer.substring(1) : pointer;
    return trimmed
        .replaceAll('/', '.')
        .replaceAll('[', '.')
        .replaceAll(']', '')
        .replaceAll('..', '.');
  }

  // ── typed reads ─────────────────────────────────────────────────────────

  String? _string(Map<String, Object?> map, String key, String path) {
    final value = map[key];
    if (value == null) return null;
    if (value is String) return value;
    report(
      UiMigrationDiagnosticKind.droppedField,
      '$path/$key',
      'expected a string, got ${value.runtimeType}',
      'none',
    );
    return null;
  }

  double? _double(Map<String, Object?> map, String key, String path) {
    final value = map[key];
    if (value == null) return null;
    if (value is num) return value.toDouble();
    report(
      UiMigrationDiagnosticKind.droppedField,
      '$path/$key',
      'expected a number, got ${value.runtimeType}',
      'none',
    );
    return null;
  }

  int? _int(Map<String, Object?> map, String key, String path) {
    final value = map[key];
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    report(
      UiMigrationDiagnosticKind.droppedField,
      '$path/$key',
      'expected an integer, got ${value.runtimeType}',
      'none',
    );
    return null;
  }

  bool? _bool(Map<String, Object?> map, String key, String path) {
    final value = map[key];
    if (value == null) return null;
    if (value is bool) return value;
    report(
      UiMigrationDiagnosticKind.droppedField,
      '$path/$key',
      'expected a boolean, got ${value.runtimeType}',
      'none',
    );
    return null;
  }

  List<Object?> _list(Map<String, Object?> map, String key, String path) {
    final value = map[key];
    if (value == null) return const <Object?>[];
    if (value is List) return value;
    report(
      UiMigrationDiagnosticKind.droppedField,
      '$path/$key',
      'expected a list, got ${value.runtimeType}',
      'none',
    );
    return const <Object?>[];
  }

  Map<String, Object?>? _map(
    Map<String, Object?> map,
    String key,
    String path,
  ) {
    final value = map[key];
    if (value == null) return null;
    if (value is Map) return _asMap(value);
    report(
      UiMigrationDiagnosticKind.droppedField,
      '$path/$key',
      'expected an object, got ${value.runtimeType}',
      'none',
    );
    return null;
  }

  Map<String, Object?>? _intent(
    Map<String, Object?> map,
    String key,
    String path,
  ) {
    final action = _map(map, key, path);
    if (action == null) return null;
    final name = action['action'];
    if (name is! String) return action;
    final args = action['args'];
    return <String, Object?>{
      'action': name,
      if (args is Map) 'args': _asMap(args),
    };
  }

  // ── children ────────────────────────────────────────────────────────────

  List<UiNode> nodes(Object? raw, String path) {
    if (raw == null) return const <UiNode>[];
    if (raw is! List) {
      report(
        UiMigrationDiagnosticKind.droppedField,
        path,
        'expected a list of nodes, got ${raw.runtimeType}',
        'none',
      );
      return const <UiNode>[];
    }
    final out = <UiNode>[];
    for (var i = 0; i < raw.length; i++) {
      final entry = raw[i];
      if (entry is Map) {
        out.add(node(_asMap(entry), '$path[$i]'));
      } else {
        report(
          UiMigrationDiagnosticKind.droppedField,
          '$path[$i]',
          'expected a node object, got ${entry.runtimeType}',
          'none',
        );
      }
    }
    return out;
  }

  // ── the node mapping ────────────────────────────────────────────────────

  /// Converts one v7 wire node at [path].
  UiNode node(Map<String, Object?> raw, String path) {
    final widgetType = raw['widgetType'];
    if (widgetType is! String) {
      report(
        UiMigrationDiagnosticKind.unsupportedNode,
        path,
        'node carries no string widgetType',
        'UiNode.fromWire',
      );
      return DisplayUiNode.fromTrusted(
        contractId: contractId(raw['id'], path),
        text: '[malformed v7 node]',
      );
    }
    final id = contractId(raw['id'], path);
    switch (widgetType) {
      case 'row':
        return ZfaRowNode.fromTrusted(
          contractId: id,
          children: nodes(raw['children'], '$path/children'),
          gap: _double(raw, 'gap', path),
          mainAxisAlignment: _string(raw, 'mainAxisAlignment', path),
          crossAxisAlignment: _string(raw, 'crossAxisAlignment', path),
        );
      case 'column':
        return ZfaColumnNode.fromTrusted(
          contractId: id,
          children: nodes(raw['children'], '$path/children'),
          gap: _double(raw, 'gap', path),
          mainAxisAlignment: _string(raw, 'mainAxisAlignment', path),
          crossAxisAlignment: _string(raw, 'crossAxisAlignment', path),
        );
      case 'stack':
        return ZfaStackNode.fromTrusted(
          contractId: id,
          children: nodes(raw['children'], '$path/children'),
          alignment: _string(raw, 'alignment', path),
        );
      case 'padding':
        return _padding(raw, path, id);
      case 'expanded':
        return _expanded(raw, path, id);
      case 'sizedBox':
        return _sizedBox(raw, path, id);
      case 'card':
        return _card(raw, path, id);
      case 'cardHeader':
        report(
          UiMigrationDiagnosticKind.decision,
          path,
          'the card.header slot is registered by no default builder; its '
              'content was folded into the card',
          'ZfaCardNode.children',
        );
        return ZfaColumnNode.fromTrusted(
          contractId: id,
          children: <UiNode>[
            if (raw['title'] != null)
              DisplayUiNode.fromTrusted(
                contractId: contractId(null, '$path/title'),
                text: _string(raw, 'title', path),
              ),
            if (raw['description'] != null)
              DisplayUiNode.fromTrusted(
                contractId: contractId(null, '$path/description'),
                text: _string(raw, 'description', path),
              ),
          ],
        );
      case 'cardFooter':
        report(
          UiMigrationDiagnosticKind.decision,
          path,
          'the card.footer slot is registered by no default builder; its '
              'content was folded into the card',
          'ZfaCardNode.children',
        );
        return ZfaColumnNode.fromTrusted(
          contractId: id,
          children: nodes(raw['content'], '$path/content'),
        );
      case 'progress':
        return DisplayUiNode.fromTrusted(
          contractId: id,
          displayType: 'progress',
          value: _double(raw, 'value', path),
          indeterminate: _bool(raw, 'indeterminate', path),
        );
      case 'separator':
        if (raw['orientation'] != null) {
          dropped('$path/orientation', 'orientation', 'ZfaSlotNode');
        }
        return DisplayUiNode.fromTrusted(
          contractId: id,
          displayType: 'text',
          text: '',
        );
      case 'text':
        if (raw['style'] != null) {
          dropped('$path/style', 'style', 'UiStyle (theme token)');
        }
        if (raw['align'] != null) {
          dropped('$path/align', 'align', 'UiStyle');
        }
        return DisplayUiNode.fromTrusted(
          contractId: id,
          displayType: 'text',
          text: _string(raw, 'text', path),
        );
      case 'badge':
        return DisplayUiNode.fromTrusted(
          contractId: id,
          displayType: 'badge',
          text: _string(raw, 'label', path),
          variant: _string(raw, 'variant', path),
        );
      case 'image':
        return DisplayUiNode.fromTrusted(
          contractId: id,
          displayType: 'image',
          src: _string(raw, 'src', path),
          alt: _string(raw, 'alt', path),
          fit: _string(raw, 'fit', path),
          width: _double(raw, 'width', path),
          height: _double(raw, 'height', path),
        );
      case 'icon':
        if (raw['style'] != null) {
          dropped('$path/style', 'style', 'UiStyle');
        }
        return DisplayUiNode.fromTrusted(
          contractId: id,
          displayType: 'icon',
          icon: _string(raw, 'name', path),
          size: _double(raw, 'size', path),
        );
      case 'button':
        if (raw['size'] != null) {
          dropped('$path/size', 'size', 'InteractiveUiNode.variant');
        }
        final intent = _intent(raw, 'action', path);
        if (intent != null) {
          report(
            UiMigrationDiagnosticKind.decision,
            '$path/action',
            'the v7 ActionId became an onTapIntent template',
            'InteractiveUiNode.onTapIntent',
          );
        }
        return InteractiveUiNode.fromTrusted(
          contractId: id,
          enabled: true,
          interactiveType: 'button',
          label: _string(raw, 'label', path),
          variant: _string(raw, 'variant', path),
          onTapIntent: intent,
        );
      case 'input':
        for (final field in <String>[
          'value',
          'obscure',
          'keyboard',
          'errorText',
        ]) {
          if (raw[field] != null) {
            dropped('$path/$field', field, 'ZfaUiStateBinder (bind:)');
          }
        }
        final intent = _intent(raw, 'action', path);
        if (intent != null) {
          report(
            UiMigrationDiagnosticKind.decision,
            '$path/action',
            'the v7 ActionId became an onSubmittedIntent template',
            'InteractiveUiNode.onSubmittedIntent',
          );
        }
        return InteractiveUiNode.fromTrusted(
          contractId: id,
          enabled: _bool(raw, 'enabled', path) ?? true,
          interactiveType: 'input',
          label: _string(raw, 'label', path),
          placeholder: _string(raw, 'placeholder', path),
          helperText: _string(raw, 'helper', path),
          onSubmittedIntent: intent,
        );
      case 'select':
        final options = _list(raw, 'options', path);
        if (options.isNotEmpty) {
          report(
            UiMigrationDiagnosticKind.decision,
            '$path/options',
            'option labels were dropped; v8 select options are their values',
            'InteractiveUiNode.options',
          );
        }
        if (raw['value'] != null) {
          dropped('$path/value', 'value', 'InteractiveUiNode.bind');
        }
        return InteractiveUiNode.fromTrusted(
          contractId: id,
          enabled: _bool(raw, 'enabled', path) ?? true,
          interactiveType: 'select',
          label: _string(raw, 'label', path),
          placeholder: _string(raw, 'placeholder', path),
          options: <String>[
            for (final option in options)
              if (option is Map && option['value'] is String)
                option['value']! as String,
          ],
        );
      case 'selectOption':
        report(
          UiMigrationDiagnosticKind.approximatedNode,
          path,
          'selectOption is only meaningful inside a select options list',
          'InteractiveUiNode.options',
        );
        return DisplayUiNode.fromTrusted(
          contractId: id,
          displayType: 'text',
          text: _string(raw, 'label', path),
        );
      case 'checkbox':
        return _toggle(raw, path, id);
      case 'switch':
        return _toggle(raw, path, id);
      case 'radioGroup':
        if (raw['value'] != null) {
          dropped('$path/value', 'value', 'InteractiveUiNode.bind');
        }
        final options = _list(raw, 'options', path);
        if (options.isNotEmpty) {
          report(
            UiMigrationDiagnosticKind.decision,
            '$path/options',
            'option labels were dropped; v8 select options are their values',
            'InteractiveUiNode.options',
          );
        }
        return InteractiveUiNode.fromTrusted(
          contractId: id,
          enabled: _bool(raw, 'enabled', path) ?? true,
          interactiveType: 'select',
          options: <String>[
            for (final option in options)
              if (option is Map && option['value'] is String)
                option['value']! as String,
          ],
          onTapIntent: _intent(raw, 'action', path),
        );
      case 'radioOption':
        for (final field in <String>['value', 'enabled']) {
          if (raw[field] != null) {
            dropped('$path/$field', field, 'InteractiveUiNode.options');
          }
        }
        return DisplayUiNode.fromTrusted(
          contractId: id,
          displayType: 'text',
          text: _string(raw, 'label', path),
        );
      case 'formItem':
        if (raw['required'] != null) {
          dropped('$path/required', 'required', 'UiStyle');
        }
        return ZfaColumnNode.fromTrusted(
          contractId: id,
          children: <UiNode>[
            DisplayUiNode.fromTrusted(
              contractId: contractId(null, '$path/label'),
              text: _string(raw, 'label', path),
            ),
            if (raw['field'] is Map)
              node(_objectOrNull(raw['field'])!, '$path/field'),
            if (raw['helper'] != null)
              DisplayUiNode.fromTrusted(
                contractId: contractId(null, '$path/helper'),
                text: _string(raw, 'helper', path),
              ),
            if (raw['errorText'] != null)
              DisplayUiNode.fromTrusted(
                contractId: contractId(null, '$path/errorText'),
                text: _string(raw, 'errorText', path),
              ),
          ],
        );
      case 'tabs':
        return _tabs(raw, path, id);
      case 'tab':
        report(
          UiMigrationDiagnosticKind.approximatedNode,
          path,
          'a tab label is not a v8 node; it was rendered as text',
          'ZfaColumnNode children',
        );
        return DisplayUiNode.fromTrusted(
          contractId: id,
          displayType: 'text',
          text: _string(raw, 'label', path),
        );
      case 'tabPane':
        return ZfaColumnNode.fromTrusted(
          contractId: id,
          children: nodes(raw['content'], '$path/content'),
        );
      case 'tooltip':
        dropped('$path/message', 'message', 'host Tooltip wrapper');
        return ZfaColumnNode.fromTrusted(
          contractId: id,
          children: <UiNode>[
            if (raw['child'] is Map)
              node(_objectOrNull(raw['child'])!, '$path/child'),
          ],
        );
      case 'sheet':
        return _overlay(
          raw,
          path,
          id,
          'sheet',
          <String>[
            'side',
            'title',
            'description',
            'open',
            'action',
          ],
          contentKey: 'content',
          triggerKey: 'trigger',
        );
      case 'dialog':
        for (final field in <String>[
          'title',
          'description',
          'open',
          'action',
        ]) {
          if (raw[field] != null) {
            dropped('$path/$field', field, 'host route / overlay');
          }
        }
        report(
          UiMigrationDiagnosticKind.approximatedNode,
          path,
          'v8 has no dialog node; its content was folded into the tree',
          'ZfaColumnNode / host overlay',
        );
        final actions = nodes(raw['actions'], '$path/actions');
        final content = nodes(raw['content'], '$path/content');
        final trigger = raw['trigger'];
        return ZfaColumnNode.fromTrusted(
          contractId: id,
          children: <UiNode>[
            ...actions,
            ...content,
            if (trigger is Map) node(_asMap(trigger), '$path/trigger'),
          ],
        );
      case 'popover':
        return _overlay(
          raw,
          path,
          id,
          'popover',
          <String>['open', 'action'],
          contentKey: 'content',
          triggerKey: 'trigger',
        );
      case 'toast':
        for (final field in <String>['variant', 'action']) {
          if (raw[field] != null) {
            dropped('$path/$field', field, 'host SnackBar / toast service');
          }
        }
        return ZfaColumnNode.fromTrusted(
          contractId: id,
          children: <UiNode>[
            DisplayUiNode.fromTrusted(
              contractId: contractId(null, '$path/title'),
              text: _string(raw, 'title', path),
            ),
            if (raw['description'] != null)
              DisplayUiNode.fromTrusted(
                contractId: contractId(null, '$path/description'),
                text: _string(raw, 'description', path),
              ),
          ],
        );
      case 'listView':
        for (final field in <String>['spacing', 'shrinkWrap', 'reverse']) {
          if (raw[field] != null) {
            dropped('$path/$field', field, 'ZfaScrollNode');
          }
        }
        return CollectionUiNode.fromTrusted(
          contractId: id,
          collectionType: 'listView',
          items: nodes(raw['children'], '$path/children'),
        );
      default:
        report(
          UiMigrationDiagnosticKind.unsupportedNode,
          path,
          'v7 widgetType "$widgetType" has no v8 node branch',
          'none (v8 has no raw-preserving placeholder)',
        );
        return DisplayUiNode.fromTrusted(
          contractId: id,
          displayType: 'text',
          text: raw['text'] is String
              ? raw['text']! as String
              : '[unsupported v7 node: $widgetType]',
        );
    }
  }

  // ── composite mappings ──────────────────────────────────────────────────

  UiNode _padding(Map<String, Object?> raw, String path, String id) {
    final child = raw['child'] is Map
        ? node(_objectOrNull(raw['child'])!, '$path/child')
        : null;
    final spec = _objectOrNull(raw['padding']);
    double? uniform;
    if (spec != null) {
      final all = spec['all'];
      if (all is num) {
        uniform = all.toDouble();
      } else {
        final edges = <String>['left', 'top', 'right', 'bottom'].map((edge) {
          final value = spec[edge];
          return value is num ? value.toDouble() : 0.0;
        }).toList();
        final same = edges.every((edge) => edge == edges.first);
        if (same) {
          uniform = edges.first;
        } else {
          report(
            UiMigrationDiagnosticKind.approximatedNode,
            '$path/padding',
            'non-uniform padding ($spec) has no v8 field; the largest '
                'edge was used',
            'ZfaColumnNode.padding (uniform) or a host Padding widget',
          );
          uniform = edges.reduce((a, b) => a > b ? a : b);
        }
      }
    }
    return ZfaColumnNode.fromTrusted(
      contractId: id,
      padding: uniform,
      children: <UiNode>[?child],
    );
  }

  UiNode _expanded(Map<String, Object?> raw, String path, String id) {
    final flex = _int(raw, 'flex', path);
    final child = raw['child'] is Map
        ? node(_objectOrNull(raw['child'])!, '$path/child')
        : null;
    return ZfaColumnNode.fromTrusted(
      contractId: id,
      flex: flex,
      children: <UiNode>[?child],
    );
  }

  UiNode _sizedBox(Map<String, Object?> raw, String path, String id) {
    for (final field in <String>['width', 'height']) {
      if (raw[field] != null) {
        dropped('$path/$field', field, 'host constraints / ZfaStackNode');
      }
    }
    return ZfaColumnNode.fromTrusted(
      contractId: id,
      children: <UiNode>[
        if (raw['child'] is Map)
          node(_objectOrNull(raw['child'])!, '$path/child'),
      ],
    );
  }

  UiNode _card(Map<String, Object?> raw, String path, String id) {
    final children = <UiNode>[];
    if (raw['title'] != null) {
      children.add(
        DisplayUiNode.fromTrusted(
          contractId: contractId(null, '$path/title'),
          text: _string(raw, 'title', path),
        ),
      );
    }
    if (raw['description'] != null) {
      children.add(
        DisplayUiNode.fromTrusted(
          contractId: contractId(null, '$path/description'),
          text: _string(raw, 'description', path),
        ),
      );
    }
    children.addAll(nodes(raw['content'], '$path/content'));
    if (raw['header'] is Map) {
      children.add(node(_objectOrNull(raw['header'])!, '$path/header'));
    }
    if (raw['footer'] is Map) {
      children.add(node(_objectOrNull(raw['footer'])!, '$path/footer'));
    }
    report(
      UiMigrationDiagnosticKind.decision,
      path,
      'card content became ZfaCardNode children',
      'ZfaCardNode.children',
    );
    return ZfaCardNode.fromTrusted(contractId: id, children: children);
  }

  UiNode _toggle(Map<String, Object?> raw, String path, String id) {
    if (raw['value'] != null) {
      dropped('$path/value', 'value', 'InteractiveUiNode.bind');
    }
    return InteractiveUiNode.fromTrusted(
      contractId: id,
      enabled: _bool(raw, 'enabled', path) ?? true,
      interactiveType: 'toggle',
      label: _string(raw, 'label', path),
      onTapIntent: _intent(raw, 'action', path),
    );
  }

  UiNode _tabs(Map<String, Object?> raw, String path, String id) {
    report(
      UiMigrationDiagnosticKind.approximatedNode,
      path,
      'v8 has no tabs node; the tab strip was dropped and every pane '
          'content flattened',
      'ZfaColumnNode children / ZfaScrollNode',
    );
    if (raw['value'] != null) {
      dropped('$path/value', 'value', 'InteractiveUiNode.bind');
    }
    if (raw['action'] != null) {
      dropped('$path/action', 'action', 'UiActionDispatcher');
    }
    final panes = _list(raw, 'panes', path);
    final children = <UiNode>[];
    for (var i = 0; i < panes.length; i++) {
      final pane = panes[i];
      if (pane is! Map) continue;
      final paneMap = _asMap(pane);
      children.addAll(nodes(paneMap['content'], '$path/panes[$i]/content'));
    }
    return ZfaColumnNode.fromTrusted(contractId: id, children: children);
  }

  UiNode _overlay(
    Map<String, Object?> raw,
    String path,
    String id,
    String kind,
    List<String> droppedFields, {
    required String contentKey,
    required String triggerKey,
  }) {
    for (final field in droppedFields) {
      if (raw[field] != null) {
        dropped(
          '$path/$field',
          field,
          field == 'action'
              ? 'UiActionDispatcher / InteractiveUiNode.onTapIntent'
              : 'host route / overlay',
        );
      }
    }
    report(
      UiMigrationDiagnosticKind.approximatedNode,
      path,
      'v8 has no $kind node; its content was folded into the tree',
      'ZfaColumnNode / host overlay',
    );
    final children = <UiNode>[
      ...nodes(raw[contentKey], '$path/$contentKey'),
      if (raw[triggerKey] is Map)
        node(_objectOrNull(raw[triggerKey])!, '$path/$triggerKey'),
    ];
    return ZfaColumnNode.fromTrusted(contractId: id, children: children);
  }
}
