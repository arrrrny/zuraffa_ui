part of '../ui_v8_codemod.dart';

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
  _Migration(this.document) {
    _mapper = _NodeMapper(this);
  }

  final String document;
  final List<UiMigrationDiagnostic> diagnostics = <UiMigrationDiagnostic>[];
  final Set<String> _contractIds = <String>{};
  late final _NodeMapper _mapper;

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

  /// Entry point: delegates the mapping to the mapping half,
  /// so callers keep the original [UiV8Codemod] call shape.
  UiNode node(Map<String, Object?> raw, String path) => _mapper.node(raw, path);
}

class _CompositeBuilders {
  _CompositeBuilders(this._m);

  final _Migration _m;

  // ── composite mappings ──────────────────────────────────────────────────

  UiNode _padding(Map<String, Object?> raw, String path, String id) {
    final child = raw['child'] is Map
        ? _m.node(_objectOrNull(raw['child'])!, '$path/child')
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
          _m.report(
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
    final flex = _m._int(raw, 'flex', path);
    final child = raw['child'] is Map
        ? _m.node(_objectOrNull(raw['child'])!, '$path/child')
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
        _m.dropped('$path/$field', field, 'host constraints / ZfaStackNode');
      }
    }
    return ZfaColumnNode.fromTrusted(
      contractId: id,
      children: <UiNode>[
        if (raw['child'] is Map)
          _m.node(_objectOrNull(raw['child'])!, '$path/child'),
      ],
    );
  }

  UiNode _card(Map<String, Object?> raw, String path, String id) {
    final children = <UiNode>[];
    if (raw['title'] != null) {
      children.add(
        ZfaTextNode.fromTrusted(
          contractId: _m.contractId(null, '$path/title'),
          text: _m._string(raw, 'title', path),
        ),
      );
    }
    if (raw['description'] != null) {
      children.add(
        ZfaTextNode.fromTrusted(
          contractId: _m.contractId(null, '$path/description'),
          text: _m._string(raw, 'description', path),
        ),
      );
    }
    children.addAll(_m.nodes(raw['content'], '$path/content'));
    if (raw['header'] is Map) {
      children.add(_m.node(_objectOrNull(raw['header'])!, '$path/header'));
    }
    if (raw['footer'] is Map) {
      children.add(_m.node(_objectOrNull(raw['footer'])!, '$path/footer'));
    }
    _m.report(
      UiMigrationDiagnosticKind.decision,
      path,
      'card content became ZfaCardNode children',
      'ZfaCardNode.children',
    );
    return ZfaCardNode.fromTrusted(contractId: id, children: children);
  }

  UiNode _toggle(Map<String, Object?> raw, String path, String id) {
    if (raw['value'] != null) {
      _m.dropped('$path/value', 'value', 'InteractiveUiNode.bind');
    }
    return InteractiveUiNode.fromTrusted(
      contractId: id,
      enabled: _m._bool(raw, 'enabled', path) ?? true,
      interactiveType: 'toggle',
      label: _m._string(raw, 'label', path),
      onTapIntent: _m._intent(raw, 'action', path),
    );
  }

  UiNode _tabs(Map<String, Object?> raw, String path, String id) {
    _m.report(
      UiMigrationDiagnosticKind.approximatedNode,
      path,
      'v8 has no tabs node; the tab strip was dropped and every pane '
          'content flattened',
      'ZfaColumnNode children / ZfaScrollNode',
    );
    if (raw['value'] != null) {
      _m.dropped('$path/value', 'value', 'InteractiveUiNode.bind');
    }
    if (raw['action'] != null) {
      _m.dropped('$path/action', 'action', 'UiActionDispatcher');
    }
    final panes = _m._list(raw, 'panes', path);
    final children = <UiNode>[];
    for (var i = 0; i < panes.length; i++) {
      final pane = panes[i];
      if (pane is! Map) continue;
      final paneMap = _asMap(pane);
      children.addAll(_m.nodes(paneMap['content'], '$path/panes[$i]/content'));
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
        _m.dropped(
          '$path/$field',
          field,
          field == 'action'
              ? 'UiActionDispatcher / InteractiveUiNode.onTapIntent'
              : 'host route / overlay',
        );
      }
    }
    _m.report(
      UiMigrationDiagnosticKind.approximatedNode,
      path,
      'v8 has no $kind node; its content was folded into the tree',
      'ZfaColumnNode / host overlay',
    );
    final children = <UiNode>[
      ..._m.nodes(raw[contentKey], '$path/$contentKey'),
      if (raw[triggerKey] is Map)
        _m.node(_objectOrNull(raw[triggerKey])!, '$path/$triggerKey'),
    ];
    return ZfaColumnNode.fromTrusted(contractId: id, children: children);
  }
}
