part of '../ui_v8_codemod.dart';

// The v7-to-v8 dispatcher: the widgetType switch over the leaf mappings in
// _MigrationNodeLeaf, on _MigrationSupport for the shared diagnostics and
// typed reads.
mixin _MigrationNodes on _MigrationNodeLeaf {
  @override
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
        final rawOrientation = raw['orientation'];
        String? orientation;
        if (rawOrientation != null) {
          if (rawOrientation is String &&
              (rawOrientation == 'horizontal' ||
                  rawOrientation == 'vertical')) {
            orientation = rawOrientation;
          } else {
            dropped(
              '$path/orientation',
              'orientation',
              'ZfaDividerNode.orientation',
            );
          }
        }
        return ZfaDividerNode.fromTrusted(
          contractId: id,
          orientation: orientation,
          thickness: _double(raw, 'thickness', path),
        );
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
}
