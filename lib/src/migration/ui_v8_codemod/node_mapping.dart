part of '../ui_v8_codemod.dart';

class _NodeMapper {
  _NodeMapper(this._m) : _builders = _CompositeBuilders(_m);

  final _Migration _m;
  final _CompositeBuilders _builders;

  // ── the node mapping ────────────────────────────────────────────────────

  /// Converts one v7 wire node at [path].
  UiNode node(Map<String, Object?> raw, String path) {
    final widgetType = raw['widgetType'];
    if (widgetType is! String) {
      _m.report(
        UiMigrationDiagnosticKind.unsupportedNode,
        path,
        'node carries no string widgetType',
        'UiNode.fromWire',
      );
      return ZfaTextNode.fromTrusted(
        contractId: _m.contractId(raw['id'], path),
        text: '[malformed v7 node]',
      );
    }
    final id = _m.contractId(raw['id'], path);
    switch (widgetType) {
      case 'row':
        return ZfaRowNode.fromTrusted(
          contractId: id,
          children: _m.nodes(raw['children'], '$path/children'),
          gap: _m._double(raw, 'gap', path),
          mainAxisAlignment: _m._string(raw, 'mainAxisAlignment', path),
          crossAxisAlignment: _m._string(raw, 'crossAxisAlignment', path),
        );
      case 'column':
        return ZfaColumnNode.fromTrusted(
          contractId: id,
          children: _m.nodes(raw['children'], '$path/children'),
          gap: _m._double(raw, 'gap', path),
          mainAxisAlignment: _m._string(raw, 'mainAxisAlignment', path),
          crossAxisAlignment: _m._string(raw, 'crossAxisAlignment', path),
        );
      case 'stack':
        return ZfaStackNode.fromTrusted(
          contractId: id,
          children: _m.nodes(raw['children'], '$path/children'),
          alignment: _m._string(raw, 'alignment', path),
        );
      case 'padding':
        return _builders._padding(raw, path, id);
      case 'expanded':
        return _builders._expanded(raw, path, id);
      case 'sizedBox':
        return _builders._sizedBox(raw, path, id);
      case 'card':
        return _builders._card(raw, path, id);
      case 'cardHeader':
        _m.report(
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
                contractId: _m.contractId(null, '$path/title'),
                text: _m._string(raw, 'title', path),
              ),
            if (raw['description'] != null)
              ZfaTextNode.fromTrusted(
                contractId: _m.contractId(null, '$path/description'),
                text: _m._string(raw, 'description', path),
              ),
          ],
        );
      case 'cardFooter':
        _m.report(
          UiMigrationDiagnosticKind.decision,
          path,
          'the card.footer slot is registered by no default builder; its '
              'content was folded into the card',
          'ZfaCardNode.children',
        );
        return ZfaColumnNode.fromTrusted(
          contractId: id,
          children: _m.nodes(raw['content'], '$path/content'),
        );
      case 'progress':
        return ZfaProgressNode.fromTrusted(
          contractId: id,
          value: _m._double(raw, 'value', path),
          indeterminate: _m._bool(raw, 'indeterminate', path),
        );
      case 'separator':
        if (raw['orientation'] != null) {
          _m.dropped('$path/orientation', 'orientation', 'ZfaSlotNode');
        }
        return ZfaTextNode.fromTrusted(contractId: id, text: '');
      case 'text':
        if (raw['style'] != null) {
          _m.dropped('$path/style', 'style', 'UiStyle (theme token)');
        }
        if (raw['align'] != null) {
          _m.dropped('$path/align', 'align', 'UiStyle');
        }
        return ZfaTextNode.fromTrusted(
          contractId: id,
          text: _m._string(raw, 'text', path),
        );
      case 'badge':
        return ZfaBadgeNode.fromTrusted(
          contractId: id,
          text: _m._string(raw, 'label', path),
          variant: _m._string(raw, 'variant', path),
        );
      case 'image':
        return ZfaImageNode.fromTrusted(
          contractId: id,
          src: _m._string(raw, 'src', path),
          alt: _m._string(raw, 'alt', path),
          fit: _m._string(raw, 'fit', path),
          width: _m._double(raw, 'width', path),
          height: _m._double(raw, 'height', path),
        );
      case 'icon':
        if (raw['style'] != null) {
          _m.dropped('$path/style', 'style', 'UiStyle');
        }
        return ZfaIconNode.fromTrusted(
          contractId: id,
          icon: _m._string(raw, 'name', path),
          size: _m._double(raw, 'size', path),
        );
      case 'button':
        if (raw['size'] != null) {
          _m.dropped('$path/size', 'size', 'InteractiveUiNode.variant');
        }
        final intent = _m._intent(raw, 'action', path);
        if (intent != null) {
          _m.report(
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
          label: _m._string(raw, 'label', path),
          variant: _m._string(raw, 'variant', path),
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
            _m.dropped('$path/$field', field, 'ZfaUiStateBinder (bind:)');
          }
        }
        final intent = _m._intent(raw, 'action', path);
        if (intent != null) {
          _m.report(
            UiMigrationDiagnosticKind.decision,
            '$path/action',
            'the v7 ActionId became an onSubmittedIntent template',
            'InteractiveUiNode.onSubmittedIntent',
          );
        }
        return InteractiveUiNode.fromTrusted(
          contractId: id,
          enabled: _m._bool(raw, 'enabled', path) ?? true,
          interactiveType: 'input',
          label: _m._string(raw, 'label', path),
          placeholder: _m._string(raw, 'placeholder', path),
          helperText: _m._string(raw, 'helper', path),
          onSubmittedIntent: intent,
        );
      case 'select':
        final options = _m._list(raw, 'options', path);
        if (options.isNotEmpty) {
          _m.report(
            UiMigrationDiagnosticKind.decision,
            '$path/options',
            'option labels were dropped; v8 select options are their values',
            'InteractiveUiNode.options',
          );
        }
        if (raw['value'] != null) {
          _m.dropped('$path/value', 'value', 'InteractiveUiNode.bind');
        }
        return InteractiveUiNode.fromTrusted(
          contractId: id,
          enabled: _m._bool(raw, 'enabled', path) ?? true,
          interactiveType: 'select',
          label: _m._string(raw, 'label', path),
          placeholder: _m._string(raw, 'placeholder', path),
          options: <String>[
            for (final option in options)
              if (option is Map && option['value'] is String)
                option['value']! as String,
          ],
        );
      case 'selectOption':
        _m.report(
          UiMigrationDiagnosticKind.approximatedNode,
          path,
          'selectOption is only meaningful inside a select options list',
          'InteractiveUiNode.options',
        );
        return ZfaTextNode.fromTrusted(
          contractId: id,
          text: _m._string(raw, 'label', path),
        );
      case 'checkbox':
        return _builders._toggle(raw, path, id);
      case 'switch':
        return _builders._toggle(raw, path, id);
      case 'radioGroup':
        if (raw['value'] != null) {
          _m.dropped('$path/value', 'value', 'InteractiveUiNode.bind');
        }
        final options = _m._list(raw, 'options', path);
        if (options.isNotEmpty) {
          _m.report(
            UiMigrationDiagnosticKind.decision,
            '$path/options',
            'option labels were dropped; v8 select options are their values',
            'InteractiveUiNode.options',
          );
        }
        return InteractiveUiNode.fromTrusted(
          contractId: id,
          enabled: _m._bool(raw, 'enabled', path) ?? true,
          interactiveType: 'select',
          options: <String>[
            for (final option in options)
              if (option is Map && option['value'] is String)
                option['value']! as String,
          ],
          onTapIntent: _m._intent(raw, 'action', path),
        );
      case 'radioOption':
        for (final field in <String>['value', 'enabled']) {
          if (raw[field] != null) {
            _m.dropped('$path/$field', field, 'InteractiveUiNode.options');
          }
        }
        return ZfaTextNode.fromTrusted(
          contractId: id,
          text: _m._string(raw, 'label', path),
        );
      case 'formItem':
        if (raw['required'] != null) {
          _m.dropped('$path/required', 'required', 'UiStyle');
        }
        return ZfaColumnNode.fromTrusted(
          contractId: id,
          children: <UiNode>[
            ZfaTextNode.fromTrusted(
              contractId: _m.contractId(null, '$path/label'),
              text: _m._string(raw, 'label', path),
            ),
            if (raw['field'] is Map)
              node(_objectOrNull(raw['field'])!, '$path/field'),
            if (raw['helper'] != null)
              ZfaTextNode.fromTrusted(
                contractId: _m.contractId(null, '$path/helper'),
                text: _m._string(raw, 'helper', path),
              ),
            if (raw['errorText'] != null)
              ZfaTextNode.fromTrusted(
                contractId: _m.contractId(null, '$path/errorText'),
                text: _m._string(raw, 'errorText', path),
              ),
          ],
        );
      case 'tabs':
        return _builders._tabs(raw, path, id);
      case 'tab':
        _m.report(
          UiMigrationDiagnosticKind.approximatedNode,
          path,
          'a tab label is not a v8 node; it was rendered as text',
          'ZfaColumnNode children',
        );
        return ZfaTextNode.fromTrusted(
          contractId: id,
          text: _m._string(raw, 'label', path),
        );
      case 'tabPane':
        return ZfaColumnNode.fromTrusted(
          contractId: id,
          children: _m.nodes(raw['content'], '$path/content'),
        );
      case 'tooltip':
        _m.dropped('$path/message', 'message', 'host Tooltip wrapper');
        return ZfaColumnNode.fromTrusted(
          contractId: id,
          children: <UiNode>[
            if (raw['child'] is Map)
              node(_objectOrNull(raw['child'])!, '$path/child'),
          ],
        );
      case 'sheet':
        return _builders._overlay(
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
            _m.dropped('$path/$field', field, 'host route / overlay');
          }
        }
        _m.report(
          UiMigrationDiagnosticKind.approximatedNode,
          path,
          'v8 has no dialog node; its content was folded into the tree',
          'ZfaColumnNode / host overlay',
        );
        final actions = _m.nodes(raw['actions'], '$path/actions');
        final content = _m.nodes(raw['content'], '$path/content');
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
        return _builders._overlay(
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
            _m.dropped('$path/$field', field, 'host SnackBar / toast service');
          }
        }
        return ZfaColumnNode.fromTrusted(
          contractId: id,
          children: <UiNode>[
            ZfaTextNode.fromTrusted(
              contractId: _m.contractId(null, '$path/title'),
              text: _m._string(raw, 'title', path),
            ),
            if (raw['description'] != null)
              ZfaTextNode.fromTrusted(
                contractId: _m.contractId(null, '$path/description'),
                text: _m._string(raw, 'description', path),
              ),
          ],
        );
      case 'listView':
        for (final field in <String>['spacing', 'shrinkWrap', 'reverse']) {
          if (raw[field] != null) {
            _m.dropped('$path/$field', field, 'ZfaScrollNode');
          }
        }
        return CollectionUiNode.fromTrusted(
          contractId: id,
          collectionType: 'listView',
          items: _m.nodes(raw['children'], '$path/children'),
        );
      default:
        _m.report(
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
}
