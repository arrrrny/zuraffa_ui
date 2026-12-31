part of '../ui_v8_codemod.dart';

// The v7-to-v8 leaf mappings: the per-widgetType node conversions and the
// list mapper they are built from, on _MigrationSupport for the shared
// diagnostics and typed reads. They recurse through the dispatcher `node`,
// declared abstract here and concretized by _MigrationNodes
// (migration_nodes.dart).
mixin _MigrationNodeLeaf on _MigrationSupport {
  /// The v7-to-v8 dispatcher, concretized by `_MigrationNodes`.
  UiNode node(Map<String, Object?> raw, String path);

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
        ZfaTextNode.fromTrusted(
          contractId: contractId(null, '$path/title'),
          text: _string(raw, 'title', path),
        ),
      );
    }
    if (raw['description'] != null) {
      children.add(
        ZfaTextNode.fromTrusted(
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

  UiNode _tabs(Map<String, Object?> raw, String path, String id) {
    if (raw['value'] != null) {
      dropped('$path/value', 'value', 'InteractiveUiNode.bind');
    }
    if (raw['action'] != null) {
      dropped('$path/action', 'action', 'UiActionDispatcher');
    }
    // v7 tabs carries its labels on a parallel `tabs` array
    // (`{value, label}`); the panes carry the matching `value`. A pane's own
    // `label` wins when present.
    final labelsByValue = <String, String>{};
    for (final tab in _list(raw, 'tabs', path)) {
      if (tab is! Map) continue;
      final tabMap = _asMap(tab);
      final value = tabMap['value'];
      final label = tabMap['label'];
      if (value is String && label is String) labelsByValue[value] = label;
    }
    final labels = <String>[];
    final panels = <UiNode>[];
    final panes = _list(raw, 'panes', path);
    for (var i = 0; i < panes.length; i++) {
      final pane = panes[i];
      if (pane is! Map) continue;
      final paneMap = _asMap(pane);
      final content = nodes(paneMap['content'], '$path/panes[$i]/content');
      final paneLabel = paneMap['label'];
      final paneValue = paneMap['value'];
      labels.add(
        paneLabel is String
            ? paneLabel
            : (paneValue is String ? labelsByValue[paneValue] ?? '' : ''),
      );
      panels.add(
        content.length == 1
            ? content.single
            : ZfaColumnNode.fromTrusted(
                contractId: contractId(null, '$path/panes[$i]'),
                children: content,
              ),
      );
    }
    return ZfaTabsNode.fromTrusted(
      contractId: id,
      labels: labels,
      children: panels,
    );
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
