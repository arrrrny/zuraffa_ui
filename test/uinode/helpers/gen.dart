/// Deterministic tree generator over the node prop space (research D9).
///
/// Seeded so every run — local or CI — explores the same variations. Used
/// by the round-trip suite (SC-2 / behavior A1).
library;

import 'dart:math';

import 'package:zuraffa_ui/uinode.dart';

final Random _rng = Random(1100);

int _pick(int max) => _rng.nextInt(max);

String _slug(String prefix, int i) => '$prefix-$i';

/// A random prop-filled instance of every node kind.
List<ShadNode> generateEveryNodeType({int variationsPerType = 3}) => [
  for (var v = 0; v < variationsPerType; v++) ..._oneOfEach(v),
];

List<ShadNode> _oneOfEach(int v) {
  final flag = _pick(2) == 0;
  final n = _pick(100);
  return [
    ButtonNode.fromTrusted(
      id: _slug('btn', v),
      label: _slug('Go', n),
      variant: [
        'primary',
        'secondary',
        'destructive',
        'outline',
        'ghost',
        'link',
      ][_pick(6)],
      size: ['sm', 'md', 'lg'][_pick(3)],
      action: ActionId('a$v', args: {'k': n}),
    ),
    BadgeNode.fromTrusted(
      label: _slug('badge', v),
      variant: ['default', 'secondary', 'destructive', 'outline'][_pick(4)],
    ),
    TextNode.fromTrusted(
      text: _slug('text', v),
      style: [
        'h1',
        'h2',
        'h3',
        'h4',
        'p',
        'muted',
        'small',
        'large',
        'bold',
      ][_pick(9)],
      align: ['start', 'center', 'end', 'justify'][_pick(4)],
    ),
    CardHeaderNode.fromTrusted(
      title: _slug('h', v),
      description: _slug('d', v),
    ),
    CardFooterNode.fromTrusted(
      content: [TextNode.fromTrusted(text: _slug('f', v))],
    ),
    CardNode.fromTrusted(
      title: _slug('card', v),
      description: flag ? _slug('desc', v) : null,
      content: [TextNode.fromTrusted(text: _slug('c', v))],
      header: CardHeaderNode.fromTrusted(title: _slug('ch', v)),
    ),
    InputNode.fromTrusted(
      id: _slug('in', v),
      value: _slug('v', v),
      placeholder: _slug('ph', v),
      label: _slug('l', v),
      helper: _slug('h', v),
      errorText: flag ? _slug('e', v) : null,
      enabled: flag,
      obscure: !flag,
      keyboard: ['text', 'number', 'emailAddress'][_pick(3)],
    ),
    SelectNode.fromTrusted(
      options: [
        SelectOptionNode.fromTrusted(value: 'a$v', label: 'A$v'),
        SelectOptionNode.fromTrusted(value: 'b$v', label: 'B$v', enabled: flag),
      ],
      value: 'a$v',
      placeholder: _slug('sel', v),
      enabled: flag,
    ),
    SelectOptionNode.fromTrusted(
      value: _slug('o', v),
      label: _slug('O', v),
      enabled: flag,
    ),
    CheckboxNode.fromTrusted(value: flag, label: _slug('cb', v), enabled: flag),
    SwitchNode.fromTrusted(value: !flag, label: _slug('sw', v)),
    RadioGroupNode.fromTrusted(
      options: [
        RadioOptionNode.fromTrusted(value: 'r$v', label: 'R$v'),
        RadioOptionNode.fromTrusted(value: 's$v', label: 'S$v'),
      ],
      value: 'r$v',
      action: ActionId('radio$v'),
    ),
    RadioOptionNode.fromTrusted(value: _slug('ro', v), label: _slug('RO', v)),
    FormItemNode.fromTrusted(
      label: _slug('fi', v),
      field: InputNode.fromTrusted(placeholder: _slug('fip', v)),
      required_: flag,
    ),
    TabsNode.fromTrusted(
      tabs: [
        TabNode.fromTrusted(value: 't$v', label: 'T$v'),
        TabNode.fromTrusted(value: 'u$v', label: 'U$v'),
      ],
      panes: [
        TabPaneNode.fromTrusted(
          value: 't$v',
          content: [TextNode.fromTrusted(text: _slug('tp', v))],
        ),
        TabPaneNode.fromTrusted(
          value: 'u$v',
          content: [TextNode.fromTrusted(text: _slug('up', v))],
        ),
      ],
      value: 't$v',
    ),
    TabNode.fromTrusted(value: _slug('t', v), label: _slug('T', v)),
    TabPaneNode.fromTrusted(
      value: _slug('p', v),
      content: [TextNode.fromTrusted(text: _slug('pc', v))],
    ),
    ProgressNode.fromTrusted(
      value: _pick(101) / 100,
      indeterminate: flag,
    ),
    SeparatorNode.fromTrusted(orientation: flag ? 'horizontal' : 'vertical'),
    TooltipNode.fromTrusted(
      message: _slug('tip', v),
      child: TextNode.fromTrusted(text: _slug('tc', v)),
    ),
    SheetNode.fromTrusted(
      side: ['top', 'bottom', 'left', 'right'][_pick(4)],
      title: _slug('sheet', v),
      open: flag,
      content: [TextNode.fromTrusted(text: _slug('sc', v))],
      trigger: ButtonNode.fromTrusted(label: _slug('open', v)),
    ),
    DialogNode.fromTrusted(
      title: _slug('dlg', v),
      open: flag,
      actions: [ButtonNode.fromTrusted(label: _slug('ok', v))],
      content: [TextNode.fromTrusted(text: _slug('dc', v))],
      trigger: ButtonNode.fromTrusted(label: _slug('dl', v)),
    ),
    PopoverNode.fromTrusted(
      open: flag,
      content: [TextNode.fromTrusted(text: _slug('pc', v))],
      trigger: ButtonNode.fromTrusted(label: _slug('po', v)),
    ),
    ToastNode.fromTrusted(
      title: _slug('toast', v),
      description: _slug('td', v),
      variant: [
        'default',
        'destructive',
        'success',
        'warning',
        'info',
      ][_pick(5)],
    ),
    RowNode.fromTrusted(
      children: [TextNode.fromTrusted(text: _slug('r', v))],
      mainAxisAlignment: ['start', 'center', 'spaceBetween'][_pick(3)],
      crossAxisAlignment: ['start', 'center', 'stretch'][_pick(3)],
      gap: n.toDouble(),
    ),
    ColumnNode.fromTrusted(
      children: [TextNode.fromTrusted(text: _slug('c2', v))],
      mainAxisAlignment: 'start',
      gap: n.toDouble(),
    ),
    StackNode.fromTrusted(
      children: [TextNode.fromTrusted(text: _slug('st', v))],
      alignment: ['center', 'topLeft', 'bottomRight'][_pick(3)],
    ),
    PaddingNode.fromTrusted(
      padding: flag
          ? const PaddingSpec.all(8)
          : const PaddingSpec.only(left: 2),
      child: TextNode.fromTrusted(text: _slug('pd', v)),
    ),
    ExpandedNode.fromTrusted(
      child: TextNode.fromTrusted(text: _slug('ex', v)),
      flex: 1 + _pick(4),
    ),
    SizedBoxNode.fromTrusted(width: n.toDouble(), height: _pick(50).toDouble()),
    ListViewNode.fromTrusted(
      children: [TextNode.fromTrusted(text: _slug('lv', v))],
      spacing: _pick(20).toDouble(),
      shrinkWrap: true,
      reverse: flag,
    ),
    ImageNode.fromTrusted(
      src: 'https://example.com/$v.png',
      fit: ['cover', 'contain', 'fill'][_pick(3)],
      width: _pick(200).toDouble(),
      alt: _slug('alt', v),
    ),
    IconNode.fromTrusted(
      name: 'plus',
      size: _pick(32).toDouble(),
      style: 'primary',
    ),
    UnknownNode.fromTrusted(
      widgetType: 'mystery$v',
      raw: {'widgetType': 'mystery$v', 'level': n},
    ),
  ];
}
