part of '../ui_v8_codemod.dart';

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
      return ZfaTextNode.fromTrusted(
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
              ZfaTextNode.fromTrusted(
                contractId: contractId(null, '$path/title'),
                text: _string(raw, 'title', path),
              ),
            if (raw['description'] != null)
              ZfaTextNode.fromTrusted(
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
        return ZfaProgressNode.fromTrusted(
          contractId: id,
          value: _double(raw, 'value', path),
          indeterminate: _bool(raw, 'indeterminate', path),
        );
      case 'separator':
        if (raw['orientation'] != null) {
          dropped('$path/orientation', 'orientation', 'ZfaSlotNode');
        }
        return ZfaTextNode.fromTrusted(contractId: id, text: '');
      case 'text':
        if (raw['style'] != null) {
          dropped('$path/style', 'style', 'UiStyle (theme token)');
        }
        if (raw['align'] != null) {
          dropped('$path/align', 'align', 'UiStyle');
        }
        return ZfaTextNode.fromTrusted(
          contractId: id,
          text: _string(raw, 'text', path),
        );
      case 'badge':
        return ZfaBadgeNode.fromTrusted(
          contractId: id,
          text: _string(raw, 'label', path),
          variant: _string(raw, 'variant', path),
        );
      case 'image':
        return ZfaImageNode.fromTrusted(
          contractId: id,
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
        return ZfaIconNode.fromTrusted(
          contractId: id,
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
        return ZfaTextNode.fromTrusted(
          contractId: id,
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
        return ZfaTextNode.fromTrusted(
          contractId: id,
          text: _string(raw, 'label', path),
        );
      case 'formItem':
        if (raw['required'] != null) {
          dropped('$path/required', 'required', 'UiStyle');
        }
        return ZfaColumnNode.fromTrusted(
          contractId: id,
          children: <UiNode>[
            ZfaTextNode.fromTrusted(
              contractId: contractId(null, '$path/label'),
              text: _string(raw, 'label', path),
            ),
            if (raw['field'] is Map)
              node(_objectOrNull(raw['field'])!, '$path/field'),
            if (raw['helper'] != null)
              ZfaTextNode.fromTrusted(
                contractId: contractId(null, '$path/helper'),
                text: _string(raw, 'helper', path),
              ),
            if (raw['errorText'] != null)
              ZfaTextNode.fromTrusted(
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
        return ZfaTextNode.fromTrusted(
          contractId: id,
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
            ZfaTextNode.fromTrusted(
              contractId: contractId(null, '$path/title'),
              text: _string(raw, 'title', path),
            ),
            if (raw['description'] != null)
              ZfaTextNode.fromTrusted(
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
        return ZfaTextNode.fromTrusted(
          contractId: id,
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
