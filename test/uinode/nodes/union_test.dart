import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_ui/uinode.dart';

// U1: every node class reports its const `widgetType` discriminator, carries
// an optional `id`, and the `ShadNode` union switches exhaustively.
// U2: `UnknownNode` preserves an unrecognized object's `widgetType` and raw
// JSON through parse → canonical → parse (round-trip proof lands with the
// parser/canonical behaviors; this file asserts the entity contract).

void main() {
  // Exhaustive switch over the union — a missing case is a compile error.
  String describe(ShadNode node) => switch (node) {
    ButtonNode() => 'button',
    BadgeNode() => 'badge',
    TextNode() => 'text',
    CardNode() => 'card',
    CardHeaderNode() => 'cardHeader',
    CardFooterNode() => 'cardFooter',
    InputNode() => 'input',
    SelectNode() => 'select',
    SelectOptionNode() => 'selectOption',
    CheckboxNode() => 'checkbox',
    SwitchNode() => 'switch',
    RadioGroupNode() => 'radioGroup',
    RadioOptionNode() => 'radioOption',
    FormItemNode() => 'formItem',
    TabsNode() => 'tabs',
    TabNode() => 'tab',
    TabPaneNode() => 'tabPane',
    ProgressNode() => 'progress',
    SeparatorNode() => 'separator',
    TooltipNode() => 'tooltip',
    SheetNode() => 'sheet',
    DialogNode() => 'dialog',
    PopoverNode() => 'popover',
    ToastNode() => 'toast',
    RowNode() => 'row',
    ColumnNode() => 'column',
    StackNode() => 'stack',
    PaddingNode() => 'padding',
    ExpandedNode() => 'expanded',
    SizedBoxNode() => 'sizedBox',
    ListViewNode() => 'listView',
    ImageNode() => 'image',
    IconNode() => 'icon',
    UnknownNode() => 'unknown',
  };

  test('every node class reports its const wire widgetType', () {
    final cases = <Object, String>{
      const ButtonNode.fromTrusted(label: 'Go'): 'button',
      const BadgeNode.fromTrusted(label: 'new'): 'badge',
      const TextNode.fromTrusted(text: 'hi'): 'text',
      CardNode.fromTrusted(content: const []): 'card',
      const CardHeaderNode.fromTrusted(): 'cardHeader',
      CardFooterNode.fromTrusted(content: const []): 'cardFooter',
      const InputNode.fromTrusted(): 'input',
      SelectNode.fromTrusted(options: const []): 'select',
      const SelectOptionNode.fromTrusted(value: 'a', label: 'A'):
          'selectOption',
      const CheckboxNode.fromTrusted(): 'checkbox',
      const SwitchNode.fromTrusted(): 'switch',
      RadioGroupNode.fromTrusted(options: const []): 'radioGroup',
      const RadioOptionNode.fromTrusted(value: 'a', label: 'A'): 'radioOption',
      const FormItemNode.fromTrusted(
        label: 'Email',
        field: TextNode.fromTrusted(text: 'x'),
      ): 'formItem',
      TabsNode.fromTrusted(tabs: const [], panes: const []): 'tabs',
      const TabNode.fromTrusted(value: 'a', label: 'A'): 'tab',
      TabPaneNode.fromTrusted(value: 'a', content: const []): 'tabPane',
      const ProgressNode.fromTrusted(value: 0.5): 'progress',
      const SeparatorNode.fromTrusted(): 'separator',
      const TooltipNode.fromTrusted(message: 'hi'): 'tooltip',
      SheetNode.fromTrusted(content: const []): 'sheet',
      DialogNode.fromTrusted(actions: const [], content: const []): 'dialog',
      PopoverNode.fromTrusted(content: const []): 'popover',
      const ToastNode.fromTrusted(title: 'Saved'): 'toast',
      RowNode.fromTrusted(children: const []): 'row',
      ColumnNode.fromTrusted(children: const []): 'column',
      StackNode.fromTrusted(children: const []): 'stack',
      const PaddingNode.fromTrusted(padding: PaddingSpec.all(8)): 'padding',
      const ExpandedNode.fromTrusted(child: TextNode.fromTrusted(text: 'x')):
          'expanded',
      const SizedBoxNode.fromTrusted(): 'sizedBox',
      ListViewNode.fromTrusted(children: const []): 'listView',
      const ImageNode.fromTrusted(src: 'https://example.com/a.png'): 'image',
      const IconNode.fromTrusted(name: 'plus'): 'icon',
    };
    for (final entry in cases.entries) {
      final node = entry.key as ShadNode;
      expect(
        node.widgetType,
        entry.value,
        reason: '${node.runtimeType} wire name',
      );
      expect(describe(node), entry.value, reason: 'exhaustive switch');
    }
  });

  test('id is optional on every node and preserved when set', () {
    const node = ButtonNode.fromTrusted(label: 'Go', id: 'submit-btn');
    expect(node.id, 'submit-btn');
    expect(const BadgeNode.fromTrusted(label: 'new').id, isNull);
  });

  test('UnknownNode keeps the offending widgetType and raw object', () {
    final raw = <String, dynamic>{
      'widgetType': 'hologram',
      'intensity': 11,
    };
    final node = UnknownNode.fromTrusted(widgetType: 'hologram', raw: raw);
    expect(node.widgetType, 'hologram');
    expect(node.raw['intensity'], 11);
    expect(describe(node), 'unknown');
  });
}
