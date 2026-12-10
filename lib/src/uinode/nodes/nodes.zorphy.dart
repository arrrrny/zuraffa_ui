// dart format width=80
part of 'nodes.dart';

// ignore_for_file: UNNECESSARY_CAST
// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

sealed class ShadNode implements ZorphyUnionBase {
  const ShadNode();

  static const String idPointer = '/id';

  static const String widgetTypePointer = '/widgetType';

  static const String rawPointer = '/raw';

  static const String labelPointer = '/label';

  static const String variantPointer = '/variant';

  static const String sizePointer = '/size';

  static const String actionPointer = '/action';

  static const String textPointer = '/text';

  static const String stylePointer = '/style';

  static const String alignPointer = '/align';

  static const String titlePointer = '/title';

  static const String descriptionPointer = '/description';

  static const String contentPointer = '/content';

  static const String headerPointer = '/header';

  static const String footerPointer = '/footer';

  static const String valuePointer = '/value';

  static const String indeterminatePointer = '/indeterminate';

  static const String orientationPointer = '/orientation';

  static const String placeholderPointer = '/placeholder';

  static const String helperPointer = '/helper';

  static const String errorTextPointer = '/errorText';

  static const String enabledPointer = '/enabled';

  static const String obscurePointer = '/obscure';

  static const String keyboardPointer = '/keyboard';

  static const String optionsPointer = '/options';

  static const String fieldPointer = '/field';

  static const String required_Pointer = '/required_';

  static const String tabsPointer = '/tabs';

  static const String panesPointer = '/panes';

  static const String messagePointer = '/message';

  static const String childPointer = '/child';

  static const String sidePointer = '/side';

  static const String openPointer = '/open';

  static const String triggerPointer = '/trigger';

  static const String actionsPointer = '/actions';

  static const String childrenPointer = '/children';

  static const String mainAxisAlignmentPointer = '/mainAxisAlignment';

  static const String crossAxisAlignmentPointer = '/crossAxisAlignment';

  static const String gapPointer = '/gap';

  static const String alignmentPointer = '/alignment';

  static const String paddingPointer = '/padding';

  static const String flexPointer = '/flex';

  static const String widthPointer = '/width';

  static const String heightPointer = '/height';

  static const String spacingPointer = '/spacing';

  static const String shrinkWrapPointer = '/shrinkWrap';

  static const String reversePointer = '/reverse';

  static const String srcPointer = '/src';

  static const String fitPointer = '/fit';

  static const String altPointer = '/alt';

  static const String namePointer = '/name';

  String? get id;
  static ZorphyBoundaryResult<ShadNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final Object? tag = raw['kind'];
    if (tag is String) {
      switch (tag) {
        case 'unknown_node':
          return UnknownNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ShadNode>>(
            (value) => BoundaryOk<ShadNode>(value),
            (error) => BoundaryErr<ShadNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'button_node':
          return ButtonNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ShadNode>>(
            (value) => BoundaryOk<ShadNode>(value),
            (error) => BoundaryErr<ShadNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'badge_node':
          return BadgeNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ShadNode>>(
            (value) => BoundaryOk<ShadNode>(value),
            (error) => BoundaryErr<ShadNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'text_node':
          return TextNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ShadNode>>(
            (value) => BoundaryOk<ShadNode>(value),
            (error) => BoundaryErr<ShadNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'card_node':
          return CardNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ShadNode>>(
            (value) => BoundaryOk<ShadNode>(value),
            (error) => BoundaryErr<ShadNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'card_header_node':
          return CardHeaderNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ShadNode>>(
            (value) => BoundaryOk<ShadNode>(value),
            (error) => BoundaryErr<ShadNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'card_footer_node':
          return CardFooterNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ShadNode>>(
            (value) => BoundaryOk<ShadNode>(value),
            (error) => BoundaryErr<ShadNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'progress_node':
          return ProgressNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ShadNode>>(
            (value) => BoundaryOk<ShadNode>(value),
            (error) => BoundaryErr<ShadNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'separator_node':
          return SeparatorNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ShadNode>>(
            (value) => BoundaryOk<ShadNode>(value),
            (error) => BoundaryErr<ShadNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'input_node':
          return InputNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ShadNode>>(
            (value) => BoundaryOk<ShadNode>(value),
            (error) => BoundaryErr<ShadNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'select_node':
          return SelectNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ShadNode>>(
            (value) => BoundaryOk<ShadNode>(value),
            (error) => BoundaryErr<ShadNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'select_option_node':
          return SelectOptionNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ShadNode>>(
            (value) => BoundaryOk<ShadNode>(value),
            (error) => BoundaryErr<ShadNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'checkbox_node':
          return CheckboxNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ShadNode>>(
            (value) => BoundaryOk<ShadNode>(value),
            (error) => BoundaryErr<ShadNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'switch_node':
          return SwitchNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ShadNode>>(
            (value) => BoundaryOk<ShadNode>(value),
            (error) => BoundaryErr<ShadNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'radio_group_node':
          return RadioGroupNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ShadNode>>(
            (value) => BoundaryOk<ShadNode>(value),
            (error) => BoundaryErr<ShadNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'radio_option_node':
          return RadioOptionNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ShadNode>>(
            (value) => BoundaryOk<ShadNode>(value),
            (error) => BoundaryErr<ShadNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'form_item_node':
          return FormItemNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ShadNode>>(
            (value) => BoundaryOk<ShadNode>(value),
            (error) => BoundaryErr<ShadNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'tabs_node':
          return TabsNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ShadNode>>(
            (value) => BoundaryOk<ShadNode>(value),
            (error) => BoundaryErr<ShadNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'tab_node':
          return TabNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ShadNode>>(
            (value) => BoundaryOk<ShadNode>(value),
            (error) => BoundaryErr<ShadNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'tab_pane_node':
          return TabPaneNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ShadNode>>(
            (value) => BoundaryOk<ShadNode>(value),
            (error) => BoundaryErr<ShadNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'tooltip_node':
          return TooltipNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ShadNode>>(
            (value) => BoundaryOk<ShadNode>(value),
            (error) => BoundaryErr<ShadNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'sheet_node':
          return SheetNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ShadNode>>(
            (value) => BoundaryOk<ShadNode>(value),
            (error) => BoundaryErr<ShadNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'dialog_node':
          return DialogNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ShadNode>>(
            (value) => BoundaryOk<ShadNode>(value),
            (error) => BoundaryErr<ShadNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'popover_node':
          return PopoverNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ShadNode>>(
            (value) => BoundaryOk<ShadNode>(value),
            (error) => BoundaryErr<ShadNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'toast_node':
          return ToastNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ShadNode>>(
            (value) => BoundaryOk<ShadNode>(value),
            (error) => BoundaryErr<ShadNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'row_node':
          return RowNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ShadNode>>(
            (value) => BoundaryOk<ShadNode>(value),
            (error) => BoundaryErr<ShadNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'column_node':
          return ColumnNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ShadNode>>(
            (value) => BoundaryOk<ShadNode>(value),
            (error) => BoundaryErr<ShadNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'stack_node':
          return StackNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ShadNode>>(
            (value) => BoundaryOk<ShadNode>(value),
            (error) => BoundaryErr<ShadNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'padding_node':
          return PaddingNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ShadNode>>(
            (value) => BoundaryOk<ShadNode>(value),
            (error) => BoundaryErr<ShadNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'expanded_node':
          return ExpandedNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ShadNode>>(
            (value) => BoundaryOk<ShadNode>(value),
            (error) => BoundaryErr<ShadNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'sized_box_node':
          return SizedBoxNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ShadNode>>(
            (value) => BoundaryOk<ShadNode>(value),
            (error) => BoundaryErr<ShadNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'list_view_node':
          return ListViewNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ShadNode>>(
            (value) => BoundaryOk<ShadNode>(value),
            (error) => BoundaryErr<ShadNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'image_node':
          return ImageNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ShadNode>>(
            (value) => BoundaryOk<ShadNode>(value),
            (error) => BoundaryErr<ShadNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'icon_node':
          return IconNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<ShadNode>>(
            (value) => BoundaryOk<ShadNode>(value),
            (error) => BoundaryErr<ShadNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
      }
    }
    return BoundaryErr<ShadNode>(
      targetType: 'ShadNode',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/kind',
          expected: 'String (one of: unknown_node, button_node, badge_node, text_node, card_node, card_header_node, card_footer_node, progress_node, separator_node, input_node, select_node, select_option_node, checkbox_node, switch_node, radio_group_node, radio_option_node, form_item_node, tabs_node, tab_node, tab_pane_node, tooltip_node, sheet_node, dialog_node, popover_node, toast_node, row_node, column_node, stack_node, padding_node, expanded_node, sized_box_node, list_view_node, image_node, icon_node)',
          actual: _boundaryDescribe(tag),
        ),
      ],
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64});
  static ZorphyBoundaryResult<ShadNode> fromJson(Map<String, dynamic> json) {
    return ShadNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ShadNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ShadNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      idPointer => ZorphyLens<ShadNode, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => switch (root) {
          UnknownNode _node => _node.copyWith(id: value as String?),
          ButtonNode _node => _node.copyWith(id: value as String?),
          BadgeNode _node => _node.copyWith(id: value as String?),
          TextNode _node => _node.copyWith(id: value as String?),
          CardNode _node => _node.copyWith(id: value as String?),
          CardHeaderNode _node => _node.copyWith(id: value as String?),
          CardFooterNode _node => _node.copyWith(id: value as String?),
          ProgressNode _node => _node.copyWith(id: value as String?),
          SeparatorNode _node => _node.copyWith(id: value as String?),
          InputNode _node => _node.copyWith(id: value as String?),
          SelectNode _node => _node.copyWith(id: value as String?),
          SelectOptionNode _node => _node.copyWith(id: value as String?),
          CheckboxNode _node => _node.copyWith(id: value as String?),
          SwitchNode _node => _node.copyWith(id: value as String?),
          RadioGroupNode _node => _node.copyWith(id: value as String?),
          RadioOptionNode _node => _node.copyWith(id: value as String?),
          FormItemNode _node => _node.copyWith(id: value as String?),
          TabsNode _node => _node.copyWith(id: value as String?),
          TabNode _node => _node.copyWith(id: value as String?),
          TabPaneNode _node => _node.copyWith(id: value as String?),
          TooltipNode _node => _node.copyWith(id: value as String?),
          SheetNode _node => _node.copyWith(id: value as String?),
          DialogNode _node => _node.copyWith(id: value as String?),
          PopoverNode _node => _node.copyWith(id: value as String?),
          ToastNode _node => _node.copyWith(id: value as String?),
          RowNode _node => _node.copyWith(id: value as String?),
          ColumnNode _node => _node.copyWith(id: value as String?),
          StackNode _node => _node.copyWith(id: value as String?),
          PaddingNode _node => _node.copyWith(id: value as String?),
          ExpandedNode _node => _node.copyWith(id: value as String?),
          SizedBoxNode _node => _node.copyWith(id: value as String?),
          ListViewNode _node => _node.copyWith(id: value as String?),
          ImageNode _node => _node.copyWith(id: value as String?),
          IconNode _node => _node.copyWith(id: value as String?),
        },
      ),
      widgetTypePointer => ZorphyLens<ShadNode, Object?>(
        path: widgetTypePointer,
        get: (root) => switch (root) {
          UnknownNode _node => _node.widgetType,
          _ => null,
        },
        set: (root, value) => switch (root) {
          UnknownNode _node => _node.copyWith(widgetType: value as String),
          _ => root,
        },
      ),
      rawPointer => ZorphyLens<ShadNode, Object?>(
        path: rawPointer,
        get: (root) => switch (root) {
          UnknownNode _node => _node.raw,
          _ => null,
        },
        set: (root, value) => switch (root) {
          UnknownNode _node => _node.copyWith(
            raw: value as Map<String, dynamic>,
          ),
          _ => root,
        },
      ),
      labelPointer => ZorphyLens<ShadNode, Object?>(
        path: labelPointer,
        get: (root) => switch (root) {
          ButtonNode _node => _node.label,
          BadgeNode _node => _node.label,
          InputNode _node => _node.label,
          SelectNode _node => _node.label,
          SelectOptionNode _node => _node.label,
          CheckboxNode _node => _node.label,
          SwitchNode _node => _node.label,
          RadioOptionNode _node => _node.label,
          FormItemNode _node => _node.label,
          TabNode _node => _node.label,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ButtonNode _node => _node.copyWith(label: value as String?),
          BadgeNode _node => _node.copyWith(label: value as String),
          InputNode _node => _node.copyWith(label: value as String?),
          SelectNode _node => _node.copyWith(label: value as String?),
          SelectOptionNode _node => _node.copyWith(label: value as String),
          CheckboxNode _node => _node.copyWith(label: value as String?),
          SwitchNode _node => _node.copyWith(label: value as String?),
          RadioOptionNode _node => _node.copyWith(label: value as String),
          FormItemNode _node => _node.copyWith(label: value as String),
          TabNode _node => _node.copyWith(label: value as String),
          _ => root,
        },
      ),
      variantPointer => ZorphyLens<ShadNode, Object?>(
        path: variantPointer,
        get: (root) => switch (root) {
          ButtonNode _node => _node.variant,
          BadgeNode _node => _node.variant,
          ToastNode _node => _node.variant,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ButtonNode _node => _node.copyWith(variant: value as String?),
          BadgeNode _node => _node.copyWith(variant: value as String?),
          ToastNode _node => _node.copyWith(variant: value as String?),
          _ => root,
        },
      ),
      sizePointer => ZorphyLens<ShadNode, Object?>(
        path: sizePointer,
        get: (root) => switch (root) {
          ButtonNode _node => _node.size,
          IconNode _node => _node.size,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ButtonNode _node => _node.copyWith(size: value as String?),
          IconNode _node => _node.copyWith(size: value as double?),
          _ => root,
        },
      ),
      actionPointer => ZorphyLens<ShadNode, Object?>(
        path: actionPointer,
        get: (root) => switch (root) {
          ButtonNode _node => _node.action,
          InputNode _node => _node.action,
          CheckboxNode _node => _node.action,
          SwitchNode _node => _node.action,
          RadioGroupNode _node => _node.action,
          TabsNode _node => _node.action,
          TabNode _node => _node.action,
          SheetNode _node => _node.action,
          DialogNode _node => _node.action,
          PopoverNode _node => _node.action,
          ToastNode _node => _node.action,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ButtonNode _node => _node.copyWith(action: value as ActionId?),
          InputNode _node => _node.copyWith(action: value as ActionId?),
          CheckboxNode _node => _node.copyWith(action: value as ActionId?),
          SwitchNode _node => _node.copyWith(action: value as ActionId?),
          RadioGroupNode _node => _node.copyWith(action: value as ActionId?),
          TabsNode _node => _node.copyWith(action: value as ActionId?),
          TabNode _node => _node.copyWith(action: value as ActionId?),
          SheetNode _node => _node.copyWith(action: value as ActionId?),
          DialogNode _node => _node.copyWith(action: value as ActionId?),
          PopoverNode _node => _node.copyWith(action: value as ActionId?),
          ToastNode _node => _node.copyWith(action: value as ActionId?),
          _ => root,
        },
      ),
      textPointer => ZorphyLens<ShadNode, Object?>(
        path: textPointer,
        get: (root) => switch (root) {
          TextNode _node => _node.text,
          _ => null,
        },
        set: (root, value) => switch (root) {
          TextNode _node => _node.copyWith(text: value as String),
          _ => root,
        },
      ),
      stylePointer => ZorphyLens<ShadNode, Object?>(
        path: stylePointer,
        get: (root) => switch (root) {
          TextNode _node => _node.style,
          IconNode _node => _node.style,
          _ => null,
        },
        set: (root, value) => switch (root) {
          TextNode _node => _node.copyWith(style: value as String?),
          IconNode _node => _node.copyWith(style: value as String?),
          _ => root,
        },
      ),
      alignPointer => ZorphyLens<ShadNode, Object?>(
        path: alignPointer,
        get: (root) => switch (root) {
          TextNode _node => _node.align,
          _ => null,
        },
        set: (root, value) => switch (root) {
          TextNode _node => _node.copyWith(align: value as String?),
          _ => root,
        },
      ),
      titlePointer => ZorphyLens<ShadNode, Object?>(
        path: titlePointer,
        get: (root) => switch (root) {
          CardNode _node => _node.title,
          CardHeaderNode _node => _node.title,
          SheetNode _node => _node.title,
          DialogNode _node => _node.title,
          ToastNode _node => _node.title,
          _ => null,
        },
        set: (root, value) => switch (root) {
          CardNode _node => _node.copyWith(title: value as String?),
          CardHeaderNode _node => _node.copyWith(title: value as String?),
          SheetNode _node => _node.copyWith(title: value as String?),
          DialogNode _node => _node.copyWith(title: value as String?),
          ToastNode _node => _node.copyWith(title: value as String),
          _ => root,
        },
      ),
      descriptionPointer => ZorphyLens<ShadNode, Object?>(
        path: descriptionPointer,
        get: (root) => switch (root) {
          CardNode _node => _node.description,
          CardHeaderNode _node => _node.description,
          SheetNode _node => _node.description,
          DialogNode _node => _node.description,
          ToastNode _node => _node.description,
          _ => null,
        },
        set: (root, value) => switch (root) {
          CardNode _node => _node.copyWith(description: value as String?),
          CardHeaderNode _node => _node.copyWith(description: value as String?),
          SheetNode _node => _node.copyWith(description: value as String?),
          DialogNode _node => _node.copyWith(description: value as String?),
          ToastNode _node => _node.copyWith(description: value as String?),
          _ => root,
        },
      ),
      contentPointer => ZorphyLens<ShadNode, Object?>(
        path: contentPointer,
        get: (root) => switch (root) {
          CardNode _node => _node.content,
          CardFooterNode _node => _node.content,
          TabPaneNode _node => _node.content,
          SheetNode _node => _node.content,
          DialogNode _node => _node.content,
          PopoverNode _node => _node.content,
          _ => null,
        },
        set: (root, value) => switch (root) {
          CardNode _node => _node.copyWith(content: value as List<ShadNode>),
          CardFooterNode _node => _node.copyWith(
            content: value as List<ShadNode>,
          ),
          TabPaneNode _node => _node.copyWith(content: value as List<ShadNode>),
          SheetNode _node => _node.copyWith(content: value as List<ShadNode>),
          DialogNode _node => _node.copyWith(content: value as List<ShadNode>),
          PopoverNode _node => _node.copyWith(content: value as List<ShadNode>),
          _ => root,
        },
      ),
      headerPointer => ZorphyLens<ShadNode, Object?>(
        path: headerPointer,
        get: (root) => switch (root) {
          CardNode _node => _node.header,
          _ => null,
        },
        set: (root, value) => switch (root) {
          CardNode _node => _node.copyWith(header: value as ShadNode?),
          _ => root,
        },
      ),
      footerPointer => ZorphyLens<ShadNode, Object?>(
        path: footerPointer,
        get: (root) => switch (root) {
          CardNode _node => _node.footer,
          _ => null,
        },
        set: (root, value) => switch (root) {
          CardNode _node => _node.copyWith(footer: value as ShadNode?),
          _ => root,
        },
      ),
      valuePointer => ZorphyLens<ShadNode, Object?>(
        path: valuePointer,
        get: (root) => switch (root) {
          ProgressNode _node => _node.value,
          InputNode _node => _node.value,
          SelectNode _node => _node.value,
          SelectOptionNode _node => _node.value,
          CheckboxNode _node => _node.value,
          SwitchNode _node => _node.value,
          RadioGroupNode _node => _node.value,
          RadioOptionNode _node => _node.value,
          TabsNode _node => _node.value,
          TabNode _node => _node.value,
          TabPaneNode _node => _node.value,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ProgressNode _node => _node.copyWith(value: value as double),
          InputNode _node => _node.copyWith(value: value as String?),
          SelectNode _node => _node.copyWith(value: value as String?),
          SelectOptionNode _node => _node.copyWith(value: value as String),
          CheckboxNode _node => _node.copyWith(value: value as bool?),
          SwitchNode _node => _node.copyWith(value: value as bool?),
          RadioGroupNode _node => _node.copyWith(value: value as String?),
          RadioOptionNode _node => _node.copyWith(value: value as String),
          TabsNode _node => _node.copyWith(value: value as String?),
          TabNode _node => _node.copyWith(value: value as String),
          TabPaneNode _node => _node.copyWith(value: value as String),
          _ => root,
        },
      ),
      indeterminatePointer => ZorphyLens<ShadNode, Object?>(
        path: indeterminatePointer,
        get: (root) => switch (root) {
          ProgressNode _node => _node.indeterminate,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ProgressNode _node => _node.copyWith(indeterminate: value as bool?),
          _ => root,
        },
      ),
      orientationPointer => ZorphyLens<ShadNode, Object?>(
        path: orientationPointer,
        get: (root) => switch (root) {
          SeparatorNode _node => _node.orientation,
          _ => null,
        },
        set: (root, value) => switch (root) {
          SeparatorNode _node => _node.copyWith(orientation: value as String?),
          _ => root,
        },
      ),
      placeholderPointer => ZorphyLens<ShadNode, Object?>(
        path: placeholderPointer,
        get: (root) => switch (root) {
          InputNode _node => _node.placeholder,
          SelectNode _node => _node.placeholder,
          _ => null,
        },
        set: (root, value) => switch (root) {
          InputNode _node => _node.copyWith(placeholder: value as String?),
          SelectNode _node => _node.copyWith(placeholder: value as String?),
          _ => root,
        },
      ),
      helperPointer => ZorphyLens<ShadNode, Object?>(
        path: helperPointer,
        get: (root) => switch (root) {
          InputNode _node => _node.helper,
          FormItemNode _node => _node.helper,
          _ => null,
        },
        set: (root, value) => switch (root) {
          InputNode _node => _node.copyWith(helper: value as String?),
          FormItemNode _node => _node.copyWith(helper: value as String?),
          _ => root,
        },
      ),
      errorTextPointer => ZorphyLens<ShadNode, Object?>(
        path: errorTextPointer,
        get: (root) => switch (root) {
          InputNode _node => _node.errorText,
          FormItemNode _node => _node.errorText,
          _ => null,
        },
        set: (root, value) => switch (root) {
          InputNode _node => _node.copyWith(errorText: value as String?),
          FormItemNode _node => _node.copyWith(errorText: value as String?),
          _ => root,
        },
      ),
      enabledPointer => ZorphyLens<ShadNode, Object?>(
        path: enabledPointer,
        get: (root) => switch (root) {
          InputNode _node => _node.enabled,
          SelectNode _node => _node.enabled,
          SelectOptionNode _node => _node.enabled,
          CheckboxNode _node => _node.enabled,
          SwitchNode _node => _node.enabled,
          RadioGroupNode _node => _node.enabled,
          RadioOptionNode _node => _node.enabled,
          TabNode _node => _node.enabled,
          _ => null,
        },
        set: (root, value) => switch (root) {
          InputNode _node => _node.copyWith(enabled: value as bool?),
          SelectNode _node => _node.copyWith(enabled: value as bool?),
          SelectOptionNode _node => _node.copyWith(enabled: value as bool?),
          CheckboxNode _node => _node.copyWith(enabled: value as bool?),
          SwitchNode _node => _node.copyWith(enabled: value as bool?),
          RadioGroupNode _node => _node.copyWith(enabled: value as bool?),
          RadioOptionNode _node => _node.copyWith(enabled: value as bool?),
          TabNode _node => _node.copyWith(enabled: value as bool?),
          _ => root,
        },
      ),
      obscurePointer => ZorphyLens<ShadNode, Object?>(
        path: obscurePointer,
        get: (root) => switch (root) {
          InputNode _node => _node.obscure,
          _ => null,
        },
        set: (root, value) => switch (root) {
          InputNode _node => _node.copyWith(obscure: value as bool?),
          _ => root,
        },
      ),
      keyboardPointer => ZorphyLens<ShadNode, Object?>(
        path: keyboardPointer,
        get: (root) => switch (root) {
          InputNode _node => _node.keyboard,
          _ => null,
        },
        set: (root, value) => switch (root) {
          InputNode _node => _node.copyWith(keyboard: value as String?),
          _ => root,
        },
      ),
      optionsPointer => ZorphyLens<ShadNode, Object?>(
        path: optionsPointer,
        get: (root) => switch (root) {
          SelectNode _node => _node.options,
          RadioGroupNode _node => _node.options,
          _ => null,
        },
        set: (root, value) => switch (root) {
          SelectNode _node => _node.copyWith(
            options: value as List<SelectOptionNode>,
          ),
          RadioGroupNode _node => _node.copyWith(
            options: value as List<RadioOptionNode>,
          ),
          _ => root,
        },
      ),
      fieldPointer => ZorphyLens<ShadNode, Object?>(
        path: fieldPointer,
        get: (root) => switch (root) {
          FormItemNode _node => _node.field,
          _ => null,
        },
        set: (root, value) => switch (root) {
          FormItemNode _node => _node.copyWith(field: value as ShadNode),
          _ => root,
        },
      ),
      required_Pointer => ZorphyLens<ShadNode, Object?>(
        path: required_Pointer,
        get: (root) => switch (root) {
          FormItemNode _node => _node.required_,
          _ => null,
        },
        set: (root, value) => switch (root) {
          FormItemNode _node => _node.copyWith(required_: value as bool?),
          _ => root,
        },
      ),
      tabsPointer => ZorphyLens<ShadNode, Object?>(
        path: tabsPointer,
        get: (root) => switch (root) {
          TabsNode _node => _node.tabs,
          _ => null,
        },
        set: (root, value) => switch (root) {
          TabsNode _node => _node.copyWith(tabs: value as List<TabNode>),
          _ => root,
        },
      ),
      panesPointer => ZorphyLens<ShadNode, Object?>(
        path: panesPointer,
        get: (root) => switch (root) {
          TabsNode _node => _node.panes,
          _ => null,
        },
        set: (root, value) => switch (root) {
          TabsNode _node => _node.copyWith(panes: value as List<TabPaneNode>),
          _ => root,
        },
      ),
      messagePointer => ZorphyLens<ShadNode, Object?>(
        path: messagePointer,
        get: (root) => switch (root) {
          TooltipNode _node => _node.message,
          _ => null,
        },
        set: (root, value) => switch (root) {
          TooltipNode _node => _node.copyWith(message: value as String),
          _ => root,
        },
      ),
      childPointer => ZorphyLens<ShadNode, Object?>(
        path: childPointer,
        get: (root) => switch (root) {
          TooltipNode _node => _node.child,
          PaddingNode _node => _node.child,
          ExpandedNode _node => _node.child,
          SizedBoxNode _node => _node.child,
          _ => null,
        },
        set: (root, value) => switch (root) {
          TooltipNode _node => _node.copyWith(child: value as ShadNode?),
          PaddingNode _node => _node.copyWith(child: value as ShadNode?),
          ExpandedNode _node => _node.copyWith(child: value as ShadNode),
          SizedBoxNode _node => _node.copyWith(child: value as ShadNode?),
          _ => root,
        },
      ),
      sidePointer => ZorphyLens<ShadNode, Object?>(
        path: sidePointer,
        get: (root) => switch (root) {
          SheetNode _node => _node.side,
          _ => null,
        },
        set: (root, value) => switch (root) {
          SheetNode _node => _node.copyWith(side: value as String?),
          _ => root,
        },
      ),
      openPointer => ZorphyLens<ShadNode, Object?>(
        path: openPointer,
        get: (root) => switch (root) {
          SheetNode _node => _node.open,
          DialogNode _node => _node.open,
          PopoverNode _node => _node.open,
          _ => null,
        },
        set: (root, value) => switch (root) {
          SheetNode _node => _node.copyWith(open: value as bool?),
          DialogNode _node => _node.copyWith(open: value as bool?),
          PopoverNode _node => _node.copyWith(open: value as bool?),
          _ => root,
        },
      ),
      triggerPointer => ZorphyLens<ShadNode, Object?>(
        path: triggerPointer,
        get: (root) => switch (root) {
          SheetNode _node => _node.trigger,
          DialogNode _node => _node.trigger,
          PopoverNode _node => _node.trigger,
          _ => null,
        },
        set: (root, value) => switch (root) {
          SheetNode _node => _node.copyWith(trigger: value as ShadNode?),
          DialogNode _node => _node.copyWith(trigger: value as ShadNode?),
          PopoverNode _node => _node.copyWith(trigger: value as ShadNode?),
          _ => root,
        },
      ),
      actionsPointer => ZorphyLens<ShadNode, Object?>(
        path: actionsPointer,
        get: (root) => switch (root) {
          DialogNode _node => _node.actions,
          _ => null,
        },
        set: (root, value) => switch (root) {
          DialogNode _node => _node.copyWith(
            actions: value as List<ButtonNode>,
          ),
          _ => root,
        },
      ),
      childrenPointer => ZorphyLens<ShadNode, Object?>(
        path: childrenPointer,
        get: (root) => switch (root) {
          RowNode _node => _node.children,
          ColumnNode _node => _node.children,
          StackNode _node => _node.children,
          ListViewNode _node => _node.children,
          _ => null,
        },
        set: (root, value) => switch (root) {
          RowNode _node => _node.copyWith(children: value as List<ShadNode>),
          ColumnNode _node => _node.copyWith(children: value as List<ShadNode>),
          StackNode _node => _node.copyWith(children: value as List<ShadNode>),
          ListViewNode _node => _node.copyWith(
            children: value as List<ShadNode>,
          ),
          _ => root,
        },
      ),
      mainAxisAlignmentPointer => ZorphyLens<ShadNode, Object?>(
        path: mainAxisAlignmentPointer,
        get: (root) => switch (root) {
          RowNode _node => _node.mainAxisAlignment,
          ColumnNode _node => _node.mainAxisAlignment,
          _ => null,
        },
        set: (root, value) => switch (root) {
          RowNode _node => _node.copyWith(mainAxisAlignment: value as String?),
          ColumnNode _node => _node.copyWith(
            mainAxisAlignment: value as String?,
          ),
          _ => root,
        },
      ),
      crossAxisAlignmentPointer => ZorphyLens<ShadNode, Object?>(
        path: crossAxisAlignmentPointer,
        get: (root) => switch (root) {
          RowNode _node => _node.crossAxisAlignment,
          ColumnNode _node => _node.crossAxisAlignment,
          _ => null,
        },
        set: (root, value) => switch (root) {
          RowNode _node => _node.copyWith(crossAxisAlignment: value as String?),
          ColumnNode _node => _node.copyWith(
            crossAxisAlignment: value as String?,
          ),
          _ => root,
        },
      ),
      gapPointer => ZorphyLens<ShadNode, Object?>(
        path: gapPointer,
        get: (root) => switch (root) {
          RowNode _node => _node.gap,
          ColumnNode _node => _node.gap,
          _ => null,
        },
        set: (root, value) => switch (root) {
          RowNode _node => _node.copyWith(gap: value as double?),
          ColumnNode _node => _node.copyWith(gap: value as double?),
          _ => root,
        },
      ),
      alignmentPointer => ZorphyLens<ShadNode, Object?>(
        path: alignmentPointer,
        get: (root) => switch (root) {
          StackNode _node => _node.alignment,
          _ => null,
        },
        set: (root, value) => switch (root) {
          StackNode _node => _node.copyWith(alignment: value as String?),
          _ => root,
        },
      ),
      paddingPointer => ZorphyLens<ShadNode, Object?>(
        path: paddingPointer,
        get: (root) => switch (root) {
          PaddingNode _node => _node.padding,
          _ => null,
        },
        set: (root, value) => switch (root) {
          PaddingNode _node => _node.copyWith(padding: value as PaddingSpec),
          _ => root,
        },
      ),
      flexPointer => ZorphyLens<ShadNode, Object?>(
        path: flexPointer,
        get: (root) => switch (root) {
          ExpandedNode _node => _node.flex,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ExpandedNode _node => _node.copyWith(flex: value as int?),
          _ => root,
        },
      ),
      widthPointer => ZorphyLens<ShadNode, Object?>(
        path: widthPointer,
        get: (root) => switch (root) {
          SizedBoxNode _node => _node.width,
          ImageNode _node => _node.width,
          _ => null,
        },
        set: (root, value) => switch (root) {
          SizedBoxNode _node => _node.copyWith(width: value as double?),
          ImageNode _node => _node.copyWith(width: value as double?),
          _ => root,
        },
      ),
      heightPointer => ZorphyLens<ShadNode, Object?>(
        path: heightPointer,
        get: (root) => switch (root) {
          SizedBoxNode _node => _node.height,
          ImageNode _node => _node.height,
          _ => null,
        },
        set: (root, value) => switch (root) {
          SizedBoxNode _node => _node.copyWith(height: value as double?),
          ImageNode _node => _node.copyWith(height: value as double?),
          _ => root,
        },
      ),
      spacingPointer => ZorphyLens<ShadNode, Object?>(
        path: spacingPointer,
        get: (root) => switch (root) {
          ListViewNode _node => _node.spacing,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ListViewNode _node => _node.copyWith(spacing: value as double?),
          _ => root,
        },
      ),
      shrinkWrapPointer => ZorphyLens<ShadNode, Object?>(
        path: shrinkWrapPointer,
        get: (root) => switch (root) {
          ListViewNode _node => _node.shrinkWrap,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ListViewNode _node => _node.copyWith(shrinkWrap: value as bool?),
          _ => root,
        },
      ),
      reversePointer => ZorphyLens<ShadNode, Object?>(
        path: reversePointer,
        get: (root) => switch (root) {
          ListViewNode _node => _node.reverse,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ListViewNode _node => _node.copyWith(reverse: value as bool?),
          _ => root,
        },
      ),
      srcPointer => ZorphyLens<ShadNode, Object?>(
        path: srcPointer,
        get: (root) => switch (root) {
          ImageNode _node => _node.src,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ImageNode _node => _node.copyWith(src: value as String),
          _ => root,
        },
      ),
      fitPointer => ZorphyLens<ShadNode, Object?>(
        path: fitPointer,
        get: (root) => switch (root) {
          ImageNode _node => _node.fit,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ImageNode _node => _node.copyWith(fit: value as String?),
          _ => root,
        },
      ),
      altPointer => ZorphyLens<ShadNode, Object?>(
        path: altPointer,
        get: (root) => switch (root) {
          ImageNode _node => _node.alt,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ImageNode _node => _node.copyWith(alt: value as String?),
          _ => root,
        },
      ),
      namePointer => ZorphyLens<ShadNode, Object?>(
        path: namePointer,
        get: (root) => switch (root) {
          IconNode _node => _node.name,
          _ => null,
        },
        set: (root, value) => switch (root) {
          IconNode _node => _node.copyWith(name: value as String),
          _ => root,
        },
      ),
      _ => null,
    };
  }
}

final class UnknownNode extends ShadNode implements ZorphyValueBase {
  UnknownNode.fromTrusted({
    this.id,
    required this.widgetType,
    required Map<String, dynamic> raw,
  }) : raw = Map<String, dynamic>.of(raw);

  @override
  final String? id;

  final String widgetType;

  final Map<String, dynamic> raw;

  static const UnknownNodeLenses lenses = UnknownNodeLenses();

  static const String widgetTypePointer = '/widgetType';

  static const String rawPointer = '/raw';

  static const String idPointer = '/id';

  UnknownNodeCopyWith get copyWith => _UnknownNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UnknownNode &&
        this.id == other.id &&
        this.widgetType == other.widgetType &&
        ZorphyCollections.equals(this.raw, other.raw);
  }

  @override
  int get hashCode =>
      Object.hashAll([id, widgetType, ZorphyCollections.hash(raw)]);

  @override
  String toString() =>
      'UnknownNode(id: ${id}, widgetType: ${widgetType}, raw: ${raw})';

  static ZorphyBoundaryResult<UnknownNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<UnknownNode>(
        targetType: 'UnknownNode',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'widgetType', 'raw', 'id', 'kind'}.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_widgetType = rawMap['widgetType'];
    final String? _widgetType = _boundaryAs<String>(
      raw_widgetType,
      widgetTypePointer,
      violations,
    );
    final Object? raw_raw = rawMap['raw'];
    Map<String, dynamic>? _raw;
    final map_raw = _boundaryObject(raw_raw, rawPointer, violations);
    if (map_raw != null) {
      final decoded_raw = <String, dynamic>{};
      for (final entry in map_raw.entries) {
        final path_raw =
            rawPointer + '/' + ZorphyPatchWire.pointerToken(entry.key);
        if (map_raw[entry.key] == null) {
          decoded_raw[entry.key] = null;
        } else {
          final element_raw = _boundaryAs<dynamic>(
            map_raw[entry.key],
            path_raw,
            violations,
          );
          if (element_raw != null) {
            decoded_raw[entry.key] = element_raw;
          }
        }
      }
      _raw = decoded_raw;
    }
    final Object? raw_id = rawMap['id'];
    String? _id;
    if (raw_id != null) {
      _id = _boundaryAs<String>(raw_id, idPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<UnknownNode>(
        targetType: 'UnknownNode',
        violations: violations,
      );
    }
    return BoundaryOk<UnknownNode>(
      UnknownNode.fromTrusted(widgetType: _widgetType!, raw: _raw!, id: _id),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding UnknownNode',
      );
    }
    final map = <String, Object?>{'kind': 'unknown_node'};
    map['widgetType'] = this.widgetType;
    map['raw'] = this.raw;
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id;
    }
    return map;
  }

  static ZorphyBoundaryResult<UnknownNode> fromJson(Map<String, dynamic> json) {
    return UnknownNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UnknownNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UnknownNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      widgetTypePointer => ZorphyLens<UnknownNode, Object?>(
        path: widgetTypePointer,
        get: (root) => root.widgetType,
        set: (root, value) => root.copyWith(widgetType: value as String),
      ),
      rawPointer => ZorphyLens<UnknownNode, Object?>(
        path: rawPointer,
        get: (root) => root.raw,
        set: (root, value) => root.copyWith(raw: value as Map<String, dynamic>),
      ),
      idPointer => ZorphyLens<UnknownNode, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class UnknownNodeCopyWith {
  UnknownNode call({String? id, String? widgetType, Map<String, dynamic>? raw});
}

final class _UnknownNodeCopyWith implements UnknownNodeCopyWith {
  const _UnknownNodeCopyWith(this._value);

  final UnknownNode _value;

  @override
  UnknownNode call({Object? id = _sentinel, Object? widgetType, Object? raw}) {
    _value;
    return UnknownNode.fromTrusted(
      id: _zorphyCopyWithIdentical(id, _sentinel) ? _value.id : id as String?,
      widgetType: widgetType == null ? _value.widgetType : widgetType as String,
      raw: raw == null ? _value.raw : raw as Map<String, dynamic>,
    );
  }
}

final class ButtonNode extends ShadNode implements ZorphyValueBase {
  const ButtonNode.fromTrusted({
    this.id,
    this.label,
    this.variant,
    this.size,
    this.action,
  });

  @override
  final String? id;

  final String? label;

  final String? variant;

  final String? size;

  final ActionId? action;

  static const ButtonNodeLenses lenses = ButtonNodeLenses();

  static const String labelPointer = '/label';

  static const String variantPointer = '/variant';

  static const String sizePointer = '/size';

  static const String actionPointer = '/action';

  static const String idPointer = '/id';

  ButtonNodeCopyWith get copyWith => _ButtonNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ButtonNode &&
        this.id == other.id &&
        this.label == other.label &&
        this.variant == other.variant &&
        this.size == other.size &&
        this.action == other.action;
  }

  @override
  int get hashCode => Object.hashAll([id, label, variant, size, action]);

  @override
  String toString() =>
      'ButtonNode(id: ${id}, label: ${label}, variant: ${variant}, size: ${size}, action: ${action})';

  static ZorphyBoundaryResult<ButtonNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<ButtonNode>(
        targetType: 'ButtonNode',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{
          'label',
          'variant',
          'size',
          'action',
          'id',
          'kind',
        }.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_label = rawMap['label'];
    String? _label;
    if (raw_label != null) {
      _label = _boundaryAs<String>(raw_label, labelPointer, violations);
    }
    final Object? raw_variant = rawMap['variant'];
    String? _variant;
    if (raw_variant != null) {
      _variant = _boundaryAs<String>(raw_variant, variantPointer, violations);
    }
    final Object? raw_size = rawMap['size'];
    String? _size;
    if (raw_size != null) {
      _size = _boundaryAs<String>(raw_size, sizePointer, violations);
    }
    final Object? raw_action = rawMap['action'];
    ActionId? _action;
    if (raw_action != null) {
      _action = _boundaryAs<ActionId>(raw_action, actionPointer, violations);
    }
    final Object? raw_id = rawMap['id'];
    String? _id;
    if (raw_id != null) {
      _id = _boundaryAs<String>(raw_id, idPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ButtonNode>(
        targetType: 'ButtonNode',
        violations: violations,
      );
    }
    return BoundaryOk<ButtonNode>(
      ButtonNode.fromTrusted(
        label: _label,
        variant: _variant,
        size: _size,
        action: _action,
        id: _id,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ButtonNode',
      );
    }
    final map = <String, Object?>{'kind': 'button_node'};
    final _label = this.label;
    if (_label != null) {
      map['label'] = _label;
    }
    final _variant = this.variant;
    if (_variant != null) {
      map['variant'] = _variant;
    }
    final _size = this.size;
    if (_size != null) {
      map['size'] = _size;
    }
    final _action = this.action;
    if (_action != null) {
      map['action'] = _action;
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id;
    }
    return map;
  }

  static ZorphyBoundaryResult<ButtonNode> fromJson(Map<String, dynamic> json) {
    return ButtonNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ButtonNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ButtonNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      labelPointer => ZorphyLens<ButtonNode, Object?>(
        path: labelPointer,
        get: (root) => root.label,
        set: (root, value) => root.copyWith(label: value as String?),
      ),
      variantPointer => ZorphyLens<ButtonNode, Object?>(
        path: variantPointer,
        get: (root) => root.variant,
        set: (root, value) => root.copyWith(variant: value as String?),
      ),
      sizePointer => ZorphyLens<ButtonNode, Object?>(
        path: sizePointer,
        get: (root) => root.size,
        set: (root, value) => root.copyWith(size: value as String?),
      ),
      actionPointer => ZorphyLens<ButtonNode, Object?>(
        path: actionPointer,
        get: (root) => root.action,
        set: (root, value) => root.copyWith(action: value as ActionId?),
      ),
      idPointer => ZorphyLens<ButtonNode, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class ButtonNodeCopyWith {
  ButtonNode call({
    String? id,
    String? label,
    String? variant,
    String? size,
    ActionId? action,
  });
}

final class _ButtonNodeCopyWith implements ButtonNodeCopyWith {
  const _ButtonNodeCopyWith(this._value);

  final ButtonNode _value;

  @override
  ButtonNode call({
    Object? id = _sentinel,
    Object? label = _sentinel,
    Object? variant = _sentinel,
    Object? size = _sentinel,
    Object? action = _sentinel,
  }) {
    _value;
    return ButtonNode.fromTrusted(
      id: _zorphyCopyWithIdentical(id, _sentinel) ? _value.id : id as String?,
      label: _zorphyCopyWithIdentical(label, _sentinel)
          ? _value.label
          : label as String?,
      variant: _zorphyCopyWithIdentical(variant, _sentinel)
          ? _value.variant
          : variant as String?,
      size: _zorphyCopyWithIdentical(size, _sentinel)
          ? _value.size
          : size as String?,
      action: _zorphyCopyWithIdentical(action, _sentinel)
          ? _value.action
          : action as ActionId?,
    );
  }
}

final class BadgeNode extends ShadNode implements ZorphyValueBase {
  const BadgeNode.fromTrusted({this.id, required this.label, this.variant});

  @override
  final String? id;

  final String label;

  final String? variant;

  static const BadgeNodeLenses lenses = BadgeNodeLenses();

  static const String labelPointer = '/label';

  static const String variantPointer = '/variant';

  static const String idPointer = '/id';

  BadgeNodeCopyWith get copyWith => _BadgeNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BadgeNode &&
        this.id == other.id &&
        this.label == other.label &&
        this.variant == other.variant;
  }

  @override
  int get hashCode => Object.hashAll([id, label, variant]);

  @override
  String toString() =>
      'BadgeNode(id: ${id}, label: ${label}, variant: ${variant})';

  static ZorphyBoundaryResult<BadgeNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<BadgeNode>(
        targetType: 'BadgeNode',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'label', 'variant', 'id', 'kind'}.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_label = rawMap['label'];
    final String? _label = _boundaryAs<String>(
      raw_label,
      labelPointer,
      violations,
    );
    final Object? raw_variant = rawMap['variant'];
    String? _variant;
    if (raw_variant != null) {
      _variant = _boundaryAs<String>(raw_variant, variantPointer, violations);
    }
    final Object? raw_id = rawMap['id'];
    String? _id;
    if (raw_id != null) {
      _id = _boundaryAs<String>(raw_id, idPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<BadgeNode>(
        targetType: 'BadgeNode',
        violations: violations,
      );
    }
    return BoundaryOk<BadgeNode>(
      BadgeNode.fromTrusted(label: _label!, variant: _variant, id: _id),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding BadgeNode',
      );
    }
    final map = <String, Object?>{'kind': 'badge_node'};
    map['label'] = this.label;
    final _variant = this.variant;
    if (_variant != null) {
      map['variant'] = _variant;
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id;
    }
    return map;
  }

  static ZorphyBoundaryResult<BadgeNode> fromJson(Map<String, dynamic> json) {
    return BadgeNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [BadgeNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<BadgeNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      labelPointer => ZorphyLens<BadgeNode, Object?>(
        path: labelPointer,
        get: (root) => root.label,
        set: (root, value) => root.copyWith(label: value as String),
      ),
      variantPointer => ZorphyLens<BadgeNode, Object?>(
        path: variantPointer,
        get: (root) => root.variant,
        set: (root, value) => root.copyWith(variant: value as String?),
      ),
      idPointer => ZorphyLens<BadgeNode, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class BadgeNodeCopyWith {
  BadgeNode call({String? id, String? label, String? variant});
}

final class _BadgeNodeCopyWith implements BadgeNodeCopyWith {
  const _BadgeNodeCopyWith(this._value);

  final BadgeNode _value;

  @override
  BadgeNode call({
    Object? id = _sentinel,
    Object? label,
    Object? variant = _sentinel,
  }) {
    _value;
    return BadgeNode.fromTrusted(
      id: _zorphyCopyWithIdentical(id, _sentinel) ? _value.id : id as String?,
      label: label == null ? _value.label : label as String,
      variant: _zorphyCopyWithIdentical(variant, _sentinel)
          ? _value.variant
          : variant as String?,
    );
  }
}

final class TextNode extends ShadNode implements ZorphyValueBase {
  const TextNode.fromTrusted({
    this.id,
    required this.text,
    this.style,
    this.align,
  });

  @override
  final String? id;

  final String text;

  final String? style;

  final String? align;

  static const TextNodeLenses lenses = TextNodeLenses();

  static const String textPointer = '/text';

  static const String stylePointer = '/style';

  static const String alignPointer = '/align';

  static const String idPointer = '/id';

  TextNodeCopyWith get copyWith => _TextNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TextNode &&
        this.id == other.id &&
        this.text == other.text &&
        this.style == other.style &&
        this.align == other.align;
  }

  @override
  int get hashCode => Object.hashAll([id, text, style, align]);

  @override
  String toString() =>
      'TextNode(id: ${id}, text: ${text}, style: ${style}, align: ${align})';

  static ZorphyBoundaryResult<TextNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<TextNode>(
        targetType: 'TextNode',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'text', 'style', 'align', 'id', 'kind'}.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_text = rawMap['text'];
    final String? _text = _boundaryAs<String>(
      raw_text,
      textPointer,
      violations,
    );
    final Object? raw_style = rawMap['style'];
    String? _style;
    if (raw_style != null) {
      _style = _boundaryAs<String>(raw_style, stylePointer, violations);
    }
    final Object? raw_align = rawMap['align'];
    String? _align;
    if (raw_align != null) {
      _align = _boundaryAs<String>(raw_align, alignPointer, violations);
    }
    final Object? raw_id = rawMap['id'];
    String? _id;
    if (raw_id != null) {
      _id = _boundaryAs<String>(raw_id, idPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<TextNode>(
        targetType: 'TextNode',
        violations: violations,
      );
    }
    return BoundaryOk<TextNode>(
      TextNode.fromTrusted(text: _text!, style: _style, align: _align, id: _id),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding TextNode',
      );
    }
    final map = <String, Object?>{'kind': 'text_node'};
    map['text'] = this.text;
    final _style = this.style;
    if (_style != null) {
      map['style'] = _style;
    }
    final _align = this.align;
    if (_align != null) {
      map['align'] = _align;
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id;
    }
    return map;
  }

  static ZorphyBoundaryResult<TextNode> fromJson(Map<String, dynamic> json) {
    return TextNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [TextNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<TextNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      textPointer => ZorphyLens<TextNode, Object?>(
        path: textPointer,
        get: (root) => root.text,
        set: (root, value) => root.copyWith(text: value as String),
      ),
      stylePointer => ZorphyLens<TextNode, Object?>(
        path: stylePointer,
        get: (root) => root.style,
        set: (root, value) => root.copyWith(style: value as String?),
      ),
      alignPointer => ZorphyLens<TextNode, Object?>(
        path: alignPointer,
        get: (root) => root.align,
        set: (root, value) => root.copyWith(align: value as String?),
      ),
      idPointer => ZorphyLens<TextNode, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class TextNodeCopyWith {
  TextNode call({String? id, String? text, String? style, String? align});
}

final class _TextNodeCopyWith implements TextNodeCopyWith {
  const _TextNodeCopyWith(this._value);

  final TextNode _value;

  @override
  TextNode call({
    Object? id = _sentinel,
    Object? text,
    Object? style = _sentinel,
    Object? align = _sentinel,
  }) {
    _value;
    return TextNode.fromTrusted(
      id: _zorphyCopyWithIdentical(id, _sentinel) ? _value.id : id as String?,
      text: text == null ? _value.text : text as String,
      style: _zorphyCopyWithIdentical(style, _sentinel)
          ? _value.style
          : style as String?,
      align: _zorphyCopyWithIdentical(align, _sentinel)
          ? _value.align
          : align as String?,
    );
  }
}

final class CardNode extends ShadNode implements ZorphyValueBase {
  CardNode.fromTrusted({
    this.id,
    this.title,
    this.description,
    required List<ShadNode> content,
    this.header,
    this.footer,
  }) : content = List<ShadNode>.of(content);

  @override
  final String? id;

  final String? title;

  final String? description;

  final List<ShadNode> content;

  final ShadNode? header;

  final ShadNode? footer;

  static const CardNodeLenses lenses = CardNodeLenses();

  static const String titlePointer = '/title';

  static const String descriptionPointer = '/description';

  static const String contentPointer = '/content';

  static const String headerPointer = '/header';

  static const String footerPointer = '/footer';

  static const String idPointer = '/id';

  CardNodeCopyWith get copyWith => _CardNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CardNode &&
        this.id == other.id &&
        this.title == other.title &&
        this.description == other.description &&
        ZorphyCollections.equals(this.content, other.content) &&
        this.header == other.header &&
        this.footer == other.footer;
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    title,
    description,
    ZorphyCollections.hash(content),
    header,
    footer,
  ]);

  @override
  String toString() =>
      'CardNode(id: ${id}, title: ${title}, description: ${description}, content: ${content}, header: ${header}, footer: ${footer})';

  static ZorphyBoundaryResult<CardNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<CardNode>(
        targetType: 'CardNode',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{
          'title',
          'description',
          'content',
          'header',
          'footer',
          'id',
          'kind',
        }.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_title = rawMap['title'];
    String? _title;
    if (raw_title != null) {
      _title = _boundaryAs<String>(raw_title, titlePointer, violations);
    }
    final Object? raw_description = rawMap['description'];
    String? _description;
    if (raw_description != null) {
      _description = _boundaryAs<String>(
        raw_description,
        descriptionPointer,
        violations,
      );
    }
    final Object? raw_content = rawMap['content'];
    List<ShadNode>? _content;
    final list_content = _boundaryList(raw_content, contentPointer, violations);
    if (list_content != null) {
      final decoded_content = <ShadNode>[];
      for (var i = 0; i < list_content.length; i++) {
        final path_content = contentPointer + '[$i]';
        final element_content = _boundaryObject(
          list_content[i],
          path_content,
          violations,
        );
        if (element_content != null) {
          ShadNode.fromWire(
            element_content,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_content.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_content),
            ),
          );
        }
      }
      _content = decoded_content;
    }
    final Object? raw_header = rawMap['header'];
    ShadNode? _header;
    if (raw_header != null) {
      final map_header = _boundaryObject(raw_header, headerPointer, violations);
      if (map_header != null) {
        ShadNode.fromWire(
          map_header,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _header = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, headerPointer),
          ),
        );
      }
    }
    final Object? raw_footer = rawMap['footer'];
    ShadNode? _footer;
    if (raw_footer != null) {
      final map_footer = _boundaryObject(raw_footer, footerPointer, violations);
      if (map_footer != null) {
        ShadNode.fromWire(
          map_footer,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _footer = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, footerPointer),
          ),
        );
      }
    }
    final Object? raw_id = rawMap['id'];
    String? _id;
    if (raw_id != null) {
      _id = _boundaryAs<String>(raw_id, idPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CardNode>(
        targetType: 'CardNode',
        violations: violations,
      );
    }
    return BoundaryOk<CardNode>(
      CardNode.fromTrusted(
        title: _title,
        description: _description,
        content: _content!,
        header: _header,
        footer: _footer,
        id: _id,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CardNode',
      );
    }
    final map = <String, Object?>{'kind': 'card_node'};
    final _title = this.title;
    if (_title != null) {
      map['title'] = _title;
    }
    final _description = this.description;
    if (_description != null) {
      map['description'] = _description;
    }
    map['content'] = this.content
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    final _header = this.header;
    if (_header != null) {
      map['header'] = _header.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _footer = this.footer;
    if (_footer != null) {
      map['footer'] = _footer.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id;
    }
    return map;
  }

  static ZorphyBoundaryResult<CardNode> fromJson(Map<String, dynamic> json) {
    return CardNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CardNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CardNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      titlePointer => ZorphyLens<CardNode, Object?>(
        path: titlePointer,
        get: (root) => root.title,
        set: (root, value) => root.copyWith(title: value as String?),
      ),
      descriptionPointer => ZorphyLens<CardNode, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) => root.copyWith(description: value as String?),
      ),
      contentPointer => ZorphyLens<CardNode, Object?>(
        path: contentPointer,
        get: (root) => root.content,
        set: (root, value) => root.copyWith(content: value as List<ShadNode>),
      ),
      headerPointer => ZorphyLens<CardNode, Object?>(
        path: headerPointer,
        get: (root) => root.header,
        set: (root, value) => root.copyWith(header: value as ShadNode?),
      ),
      footerPointer => ZorphyLens<CardNode, Object?>(
        path: footerPointer,
        get: (root) => root.footer,
        set: (root, value) => root.copyWith(footer: value as ShadNode?),
      ),
      idPointer => ZorphyLens<CardNode, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class CardNodeCopyWith {
  CardNode call({
    String? id,
    String? title,
    String? description,
    List<ShadNode>? content,
    ShadNode? header,
    ShadNode? footer,
  });
}

final class _CardNodeCopyWith implements CardNodeCopyWith {
  const _CardNodeCopyWith(this._value);

  final CardNode _value;

  @override
  CardNode call({
    Object? id = _sentinel,
    Object? title = _sentinel,
    Object? description = _sentinel,
    Object? content,
    Object? header = _sentinel,
    Object? footer = _sentinel,
  }) {
    _value;
    return CardNode.fromTrusted(
      id: _zorphyCopyWithIdentical(id, _sentinel) ? _value.id : id as String?,
      title: _zorphyCopyWithIdentical(title, _sentinel)
          ? _value.title
          : title as String?,
      description: _zorphyCopyWithIdentical(description, _sentinel)
          ? _value.description
          : description as String?,
      content: content == null ? _value.content : content as List<ShadNode>,
      header: _zorphyCopyWithIdentical(header, _sentinel)
          ? _value.header
          : header as ShadNode?,
      footer: _zorphyCopyWithIdentical(footer, _sentinel)
          ? _value.footer
          : footer as ShadNode?,
    );
  }
}

final class CardHeaderNode extends ShadNode implements ZorphyValueBase {
  const CardHeaderNode.fromTrusted({this.id, this.title, this.description});

  @override
  final String? id;

  final String? title;

  final String? description;

  static const CardHeaderNodeLenses lenses = CardHeaderNodeLenses();

  static const String titlePointer = '/title';

  static const String descriptionPointer = '/description';

  static const String idPointer = '/id';

  CardHeaderNodeCopyWith get copyWith => _CardHeaderNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CardHeaderNode &&
        this.id == other.id &&
        this.title == other.title &&
        this.description == other.description;
  }

  @override
  int get hashCode => Object.hashAll([id, title, description]);

  @override
  String toString() =>
      'CardHeaderNode(id: ${id}, title: ${title}, description: ${description})';

  static ZorphyBoundaryResult<CardHeaderNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<CardHeaderNode>(
        targetType: 'CardHeaderNode',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'title', 'description', 'id', 'kind'}.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_title = rawMap['title'];
    String? _title;
    if (raw_title != null) {
      _title = _boundaryAs<String>(raw_title, titlePointer, violations);
    }
    final Object? raw_description = rawMap['description'];
    String? _description;
    if (raw_description != null) {
      _description = _boundaryAs<String>(
        raw_description,
        descriptionPointer,
        violations,
      );
    }
    final Object? raw_id = rawMap['id'];
    String? _id;
    if (raw_id != null) {
      _id = _boundaryAs<String>(raw_id, idPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CardHeaderNode>(
        targetType: 'CardHeaderNode',
        violations: violations,
      );
    }
    return BoundaryOk<CardHeaderNode>(
      CardHeaderNode.fromTrusted(
        title: _title,
        description: _description,
        id: _id,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CardHeaderNode',
      );
    }
    final map = <String, Object?>{'kind': 'card_header_node'};
    final _title = this.title;
    if (_title != null) {
      map['title'] = _title;
    }
    final _description = this.description;
    if (_description != null) {
      map['description'] = _description;
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id;
    }
    return map;
  }

  static ZorphyBoundaryResult<CardHeaderNode> fromJson(
    Map<String, dynamic> json,
  ) {
    return CardHeaderNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CardHeaderNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CardHeaderNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      titlePointer => ZorphyLens<CardHeaderNode, Object?>(
        path: titlePointer,
        get: (root) => root.title,
        set: (root, value) => root.copyWith(title: value as String?),
      ),
      descriptionPointer => ZorphyLens<CardHeaderNode, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) => root.copyWith(description: value as String?),
      ),
      idPointer => ZorphyLens<CardHeaderNode, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class CardHeaderNodeCopyWith {
  CardHeaderNode call({String? id, String? title, String? description});
}

final class _CardHeaderNodeCopyWith implements CardHeaderNodeCopyWith {
  const _CardHeaderNodeCopyWith(this._value);

  final CardHeaderNode _value;

  @override
  CardHeaderNode call({
    Object? id = _sentinel,
    Object? title = _sentinel,
    Object? description = _sentinel,
  }) {
    _value;
    return CardHeaderNode.fromTrusted(
      id: _zorphyCopyWithIdentical(id, _sentinel) ? _value.id : id as String?,
      title: _zorphyCopyWithIdentical(title, _sentinel)
          ? _value.title
          : title as String?,
      description: _zorphyCopyWithIdentical(description, _sentinel)
          ? _value.description
          : description as String?,
    );
  }
}

final class CardFooterNode extends ShadNode implements ZorphyValueBase {
  CardFooterNode.fromTrusted({this.id, required List<ShadNode> content})
    : content = List<ShadNode>.of(content);

  @override
  final String? id;

  final List<ShadNode> content;

  static const CardFooterNodeLenses lenses = CardFooterNodeLenses();

  static const String contentPointer = '/content';

  static const String idPointer = '/id';

  CardFooterNodeCopyWith get copyWith => _CardFooterNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CardFooterNode &&
        this.id == other.id &&
        ZorphyCollections.equals(this.content, other.content);
  }

  @override
  int get hashCode => Object.hashAll([id, ZorphyCollections.hash(content)]);

  @override
  String toString() => 'CardFooterNode(id: ${id}, content: ${content})';

  static ZorphyBoundaryResult<CardFooterNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<CardFooterNode>(
        targetType: 'CardFooterNode',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'content', 'id', 'kind'}.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_content = rawMap['content'];
    List<ShadNode>? _content;
    final list_content = _boundaryList(raw_content, contentPointer, violations);
    if (list_content != null) {
      final decoded_content = <ShadNode>[];
      for (var i = 0; i < list_content.length; i++) {
        final path_content = contentPointer + '[$i]';
        final element_content = _boundaryObject(
          list_content[i],
          path_content,
          violations,
        );
        if (element_content != null) {
          ShadNode.fromWire(
            element_content,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_content.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_content),
            ),
          );
        }
      }
      _content = decoded_content;
    }
    final Object? raw_id = rawMap['id'];
    String? _id;
    if (raw_id != null) {
      _id = _boundaryAs<String>(raw_id, idPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CardFooterNode>(
        targetType: 'CardFooterNode',
        violations: violations,
      );
    }
    return BoundaryOk<CardFooterNode>(
      CardFooterNode.fromTrusted(content: _content!, id: _id),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CardFooterNode',
      );
    }
    final map = <String, Object?>{'kind': 'card_footer_node'};
    map['content'] = this.content
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id;
    }
    return map;
  }

  static ZorphyBoundaryResult<CardFooterNode> fromJson(
    Map<String, dynamic> json,
  ) {
    return CardFooterNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CardFooterNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CardFooterNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      contentPointer => ZorphyLens<CardFooterNode, Object?>(
        path: contentPointer,
        get: (root) => root.content,
        set: (root, value) => root.copyWith(content: value as List<ShadNode>),
      ),
      idPointer => ZorphyLens<CardFooterNode, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class CardFooterNodeCopyWith {
  CardFooterNode call({String? id, List<ShadNode>? content});
}

final class _CardFooterNodeCopyWith implements CardFooterNodeCopyWith {
  const _CardFooterNodeCopyWith(this._value);

  final CardFooterNode _value;

  @override
  CardFooterNode call({Object? id = _sentinel, Object? content}) {
    _value;
    return CardFooterNode.fromTrusted(
      id: _zorphyCopyWithIdentical(id, _sentinel) ? _value.id : id as String?,
      content: content == null ? _value.content : content as List<ShadNode>,
    );
  }
}

final class ProgressNode extends ShadNode implements ZorphyValueBase {
  const ProgressNode.fromTrusted({
    this.id,
    required this.value,
    this.indeterminate,
  });

  @override
  final String? id;

  final double value;

  final bool? indeterminate;

  static const ProgressNodeLenses lenses = ProgressNodeLenses();

  static const String valuePointer = '/value';

  static const String indeterminatePointer = '/indeterminate';

  static const String idPointer = '/id';

  ProgressNodeCopyWith get copyWith => _ProgressNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProgressNode &&
        this.id == other.id &&
        this.value == other.value &&
        this.indeterminate == other.indeterminate;
  }

  @override
  int get hashCode => Object.hashAll([id, value, indeterminate]);

  @override
  String toString() =>
      'ProgressNode(id: ${id}, value: ${value}, indeterminate: ${indeterminate})';

  static ZorphyBoundaryResult<ProgressNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<ProgressNode>(
        targetType: 'ProgressNode',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'value', 'indeterminate', 'id', 'kind'}.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_value = rawMap['value'];
    final double? _value = _boundaryDouble(raw_value, valuePointer, violations);
    final Object? raw_indeterminate = rawMap['indeterminate'];
    bool? _indeterminate;
    if (raw_indeterminate != null) {
      _indeterminate = _boundaryAs<bool>(
        raw_indeterminate,
        indeterminatePointer,
        violations,
      );
    }
    final Object? raw_id = rawMap['id'];
    String? _id;
    if (raw_id != null) {
      _id = _boundaryAs<String>(raw_id, idPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ProgressNode>(
        targetType: 'ProgressNode',
        violations: violations,
      );
    }
    return BoundaryOk<ProgressNode>(
      ProgressNode.fromTrusted(
        value: _value!,
        indeterminate: _indeterminate,
        id: _id,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ProgressNode',
      );
    }
    final map = <String, Object?>{'kind': 'progress_node'};
    map['value'] = this.value;
    final _indeterminate = this.indeterminate;
    if (_indeterminate != null) {
      map['indeterminate'] = _indeterminate;
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id;
    }
    return map;
  }

  static ZorphyBoundaryResult<ProgressNode> fromJson(
    Map<String, dynamic> json,
  ) {
    return ProgressNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ProgressNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ProgressNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      valuePointer => ZorphyLens<ProgressNode, Object?>(
        path: valuePointer,
        get: (root) => root.value,
        set: (root, value) => root.copyWith(value: value as double),
      ),
      indeterminatePointer => ZorphyLens<ProgressNode, Object?>(
        path: indeterminatePointer,
        get: (root) => root.indeterminate,
        set: (root, value) => root.copyWith(indeterminate: value as bool?),
      ),
      idPointer => ZorphyLens<ProgressNode, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class ProgressNodeCopyWith {
  ProgressNode call({String? id, double? value, bool? indeterminate});
}

final class _ProgressNodeCopyWith implements ProgressNodeCopyWith {
  const _ProgressNodeCopyWith(this._value);

  final ProgressNode _value;

  @override
  ProgressNode call({
    Object? id = _sentinel,
    Object? value,
    Object? indeterminate = _sentinel,
  }) {
    _value;
    return ProgressNode.fromTrusted(
      id: _zorphyCopyWithIdentical(id, _sentinel) ? _value.id : id as String?,
      value: value == null ? _value.value : value as double,
      indeterminate: _zorphyCopyWithIdentical(indeterminate, _sentinel)
          ? _value.indeterminate
          : indeterminate as bool?,
    );
  }
}

final class SeparatorNode extends ShadNode implements ZorphyValueBase {
  const SeparatorNode.fromTrusted({this.id, this.orientation});

  @override
  final String? id;

  final String? orientation;

  static const SeparatorNodeLenses lenses = SeparatorNodeLenses();

  static const String orientationPointer = '/orientation';

  static const String idPointer = '/id';

  SeparatorNodeCopyWith get copyWith => _SeparatorNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SeparatorNode &&
        this.id == other.id &&
        this.orientation == other.orientation;
  }

  @override
  int get hashCode => Object.hashAll([id, orientation]);

  @override
  String toString() => 'SeparatorNode(id: ${id}, orientation: ${orientation})';

  static ZorphyBoundaryResult<SeparatorNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<SeparatorNode>(
        targetType: 'SeparatorNode',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'orientation', 'id', 'kind'}.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_orientation = rawMap['orientation'];
    String? _orientation;
    if (raw_orientation != null) {
      _orientation = _boundaryAs<String>(
        raw_orientation,
        orientationPointer,
        violations,
      );
    }
    final Object? raw_id = rawMap['id'];
    String? _id;
    if (raw_id != null) {
      _id = _boundaryAs<String>(raw_id, idPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SeparatorNode>(
        targetType: 'SeparatorNode',
        violations: violations,
      );
    }
    return BoundaryOk<SeparatorNode>(
      SeparatorNode.fromTrusted(orientation: _orientation, id: _id),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SeparatorNode',
      );
    }
    final map = <String, Object?>{'kind': 'separator_node'};
    final _orientation = this.orientation;
    if (_orientation != null) {
      map['orientation'] = _orientation;
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id;
    }
    return map;
  }

  static ZorphyBoundaryResult<SeparatorNode> fromJson(
    Map<String, dynamic> json,
  ) {
    return SeparatorNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SeparatorNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SeparatorNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      orientationPointer => ZorphyLens<SeparatorNode, Object?>(
        path: orientationPointer,
        get: (root) => root.orientation,
        set: (root, value) => root.copyWith(orientation: value as String?),
      ),
      idPointer => ZorphyLens<SeparatorNode, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class SeparatorNodeCopyWith {
  SeparatorNode call({String? id, String? orientation});
}

final class _SeparatorNodeCopyWith implements SeparatorNodeCopyWith {
  const _SeparatorNodeCopyWith(this._value);

  final SeparatorNode _value;

  @override
  SeparatorNode call({
    Object? id = _sentinel,
    Object? orientation = _sentinel,
  }) {
    _value;
    return SeparatorNode.fromTrusted(
      id: _zorphyCopyWithIdentical(id, _sentinel) ? _value.id : id as String?,
      orientation: _zorphyCopyWithIdentical(orientation, _sentinel)
          ? _value.orientation
          : orientation as String?,
    );
  }
}

final class InputNode extends ShadNode implements ZorphyValueBase {
  const InputNode.fromTrusted({
    this.id,
    this.value,
    this.placeholder,
    this.label,
    this.helper,
    this.errorText,
    this.enabled,
    this.obscure,
    this.keyboard,
    this.action,
  });

  @override
  final String? id;

  final String? value;

  final String? placeholder;

  final String? label;

  final String? helper;

  final String? errorText;

  final bool? enabled;

  final bool? obscure;

  final String? keyboard;

  final ActionId? action;

  static const InputNodeLenses lenses = InputNodeLenses();

  static const String valuePointer = '/value';

  static const String placeholderPointer = '/placeholder';

  static const String labelPointer = '/label';

  static const String helperPointer = '/helper';

  static const String errorTextPointer = '/errorText';

  static const String enabledPointer = '/enabled';

  static const String obscurePointer = '/obscure';

  static const String keyboardPointer = '/keyboard';

  static const String actionPointer = '/action';

  static const String idPointer = '/id';

  InputNodeCopyWith get copyWith => _InputNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is InputNode &&
        this.id == other.id &&
        this.value == other.value &&
        this.placeholder == other.placeholder &&
        this.label == other.label &&
        this.helper == other.helper &&
        this.errorText == other.errorText &&
        this.enabled == other.enabled &&
        this.obscure == other.obscure &&
        this.keyboard == other.keyboard &&
        this.action == other.action;
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    value,
    placeholder,
    label,
    helper,
    errorText,
    enabled,
    obscure,
    keyboard,
    action,
  ]);

  @override
  String toString() =>
      'InputNode(id: ${id}, value: ${value}, placeholder: ${placeholder}, label: ${label}, helper: ${helper}, errorText: ${errorText}, enabled: ${enabled}, obscure: ${obscure}, keyboard: ${keyboard}, action: ${action})';

  static ZorphyBoundaryResult<InputNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<InputNode>(
        targetType: 'InputNode',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{
          'value',
          'placeholder',
          'label',
          'helper',
          'errorText',
          'enabled',
          'obscure',
          'keyboard',
          'action',
          'id',
          'kind',
        }.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_value = rawMap['value'];
    String? _value;
    if (raw_value != null) {
      _value = _boundaryAs<String>(raw_value, valuePointer, violations);
    }
    final Object? raw_placeholder = rawMap['placeholder'];
    String? _placeholder;
    if (raw_placeholder != null) {
      _placeholder = _boundaryAs<String>(
        raw_placeholder,
        placeholderPointer,
        violations,
      );
    }
    final Object? raw_label = rawMap['label'];
    String? _label;
    if (raw_label != null) {
      _label = _boundaryAs<String>(raw_label, labelPointer, violations);
    }
    final Object? raw_helper = rawMap['helper'];
    String? _helper;
    if (raw_helper != null) {
      _helper = _boundaryAs<String>(raw_helper, helperPointer, violations);
    }
    final Object? raw_errorText = rawMap['errorText'];
    String? _errorText;
    if (raw_errorText != null) {
      _errorText = _boundaryAs<String>(
        raw_errorText,
        errorTextPointer,
        violations,
      );
    }
    final Object? raw_enabled = rawMap['enabled'];
    bool? _enabled;
    if (raw_enabled != null) {
      _enabled = _boundaryAs<bool>(raw_enabled, enabledPointer, violations);
    }
    final Object? raw_obscure = rawMap['obscure'];
    bool? _obscure;
    if (raw_obscure != null) {
      _obscure = _boundaryAs<bool>(raw_obscure, obscurePointer, violations);
    }
    final Object? raw_keyboard = rawMap['keyboard'];
    String? _keyboard;
    if (raw_keyboard != null) {
      _keyboard = _boundaryAs<String>(
        raw_keyboard,
        keyboardPointer,
        violations,
      );
    }
    final Object? raw_action = rawMap['action'];
    ActionId? _action;
    if (raw_action != null) {
      _action = _boundaryAs<ActionId>(raw_action, actionPointer, violations);
    }
    final Object? raw_id = rawMap['id'];
    String? _id;
    if (raw_id != null) {
      _id = _boundaryAs<String>(raw_id, idPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<InputNode>(
        targetType: 'InputNode',
        violations: violations,
      );
    }
    return BoundaryOk<InputNode>(
      InputNode.fromTrusted(
        value: _value,
        placeholder: _placeholder,
        label: _label,
        helper: _helper,
        errorText: _errorText,
        enabled: _enabled,
        obscure: _obscure,
        keyboard: _keyboard,
        action: _action,
        id: _id,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding InputNode',
      );
    }
    final map = <String, Object?>{'kind': 'input_node'};
    final _value = this.value;
    if (_value != null) {
      map['value'] = _value;
    }
    final _placeholder = this.placeholder;
    if (_placeholder != null) {
      map['placeholder'] = _placeholder;
    }
    final _label = this.label;
    if (_label != null) {
      map['label'] = _label;
    }
    final _helper = this.helper;
    if (_helper != null) {
      map['helper'] = _helper;
    }
    final _errorText = this.errorText;
    if (_errorText != null) {
      map['errorText'] = _errorText;
    }
    final _enabled = this.enabled;
    if (_enabled != null) {
      map['enabled'] = _enabled;
    }
    final _obscure = this.obscure;
    if (_obscure != null) {
      map['obscure'] = _obscure;
    }
    final _keyboard = this.keyboard;
    if (_keyboard != null) {
      map['keyboard'] = _keyboard;
    }
    final _action = this.action;
    if (_action != null) {
      map['action'] = _action;
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id;
    }
    return map;
  }

  static ZorphyBoundaryResult<InputNode> fromJson(Map<String, dynamic> json) {
    return InputNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [InputNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<InputNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      valuePointer => ZorphyLens<InputNode, Object?>(
        path: valuePointer,
        get: (root) => root.value,
        set: (root, value) => root.copyWith(value: value as String?),
      ),
      placeholderPointer => ZorphyLens<InputNode, Object?>(
        path: placeholderPointer,
        get: (root) => root.placeholder,
        set: (root, value) => root.copyWith(placeholder: value as String?),
      ),
      labelPointer => ZorphyLens<InputNode, Object?>(
        path: labelPointer,
        get: (root) => root.label,
        set: (root, value) => root.copyWith(label: value as String?),
      ),
      helperPointer => ZorphyLens<InputNode, Object?>(
        path: helperPointer,
        get: (root) => root.helper,
        set: (root, value) => root.copyWith(helper: value as String?),
      ),
      errorTextPointer => ZorphyLens<InputNode, Object?>(
        path: errorTextPointer,
        get: (root) => root.errorText,
        set: (root, value) => root.copyWith(errorText: value as String?),
      ),
      enabledPointer => ZorphyLens<InputNode, Object?>(
        path: enabledPointer,
        get: (root) => root.enabled,
        set: (root, value) => root.copyWith(enabled: value as bool?),
      ),
      obscurePointer => ZorphyLens<InputNode, Object?>(
        path: obscurePointer,
        get: (root) => root.obscure,
        set: (root, value) => root.copyWith(obscure: value as bool?),
      ),
      keyboardPointer => ZorphyLens<InputNode, Object?>(
        path: keyboardPointer,
        get: (root) => root.keyboard,
        set: (root, value) => root.copyWith(keyboard: value as String?),
      ),
      actionPointer => ZorphyLens<InputNode, Object?>(
        path: actionPointer,
        get: (root) => root.action,
        set: (root, value) => root.copyWith(action: value as ActionId?),
      ),
      idPointer => ZorphyLens<InputNode, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class InputNodeCopyWith {
  InputNode call({
    String? id,
    String? value,
    String? placeholder,
    String? label,
    String? helper,
    String? errorText,
    bool? enabled,
    bool? obscure,
    String? keyboard,
    ActionId? action,
  });
}

final class _InputNodeCopyWith implements InputNodeCopyWith {
  const _InputNodeCopyWith(this._value);

  final InputNode _value;

  @override
  InputNode call({
    Object? id = _sentinel,
    Object? value = _sentinel,
    Object? placeholder = _sentinel,
    Object? label = _sentinel,
    Object? helper = _sentinel,
    Object? errorText = _sentinel,
    Object? enabled = _sentinel,
    Object? obscure = _sentinel,
    Object? keyboard = _sentinel,
    Object? action = _sentinel,
  }) {
    _value;
    return InputNode.fromTrusted(
      id: _zorphyCopyWithIdentical(id, _sentinel) ? _value.id : id as String?,
      value: _zorphyCopyWithIdentical(value, _sentinel)
          ? _value.value
          : value as String?,
      placeholder: _zorphyCopyWithIdentical(placeholder, _sentinel)
          ? _value.placeholder
          : placeholder as String?,
      label: _zorphyCopyWithIdentical(label, _sentinel)
          ? _value.label
          : label as String?,
      helper: _zorphyCopyWithIdentical(helper, _sentinel)
          ? _value.helper
          : helper as String?,
      errorText: _zorphyCopyWithIdentical(errorText, _sentinel)
          ? _value.errorText
          : errorText as String?,
      enabled: _zorphyCopyWithIdentical(enabled, _sentinel)
          ? _value.enabled
          : enabled as bool?,
      obscure: _zorphyCopyWithIdentical(obscure, _sentinel)
          ? _value.obscure
          : obscure as bool?,
      keyboard: _zorphyCopyWithIdentical(keyboard, _sentinel)
          ? _value.keyboard
          : keyboard as String?,
      action: _zorphyCopyWithIdentical(action, _sentinel)
          ? _value.action
          : action as ActionId?,
    );
  }
}

final class SelectNode extends ShadNode implements ZorphyValueBase {
  SelectNode.fromTrusted({
    this.id,
    required List<SelectOptionNode> options,
    this.value,
    this.placeholder,
    this.label,
    this.enabled,
  }) : options = List<SelectOptionNode>.of(options);

  @override
  final String? id;

  final List<SelectOptionNode> options;

  final String? value;

  final String? placeholder;

  final String? label;

  final bool? enabled;

  static const SelectNodeLenses lenses = SelectNodeLenses();

  static const String optionsPointer = '/options';

  static const String valuePointer = '/value';

  static const String placeholderPointer = '/placeholder';

  static const String labelPointer = '/label';

  static const String enabledPointer = '/enabled';

  static const String idPointer = '/id';

  SelectNodeCopyWith get copyWith => _SelectNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SelectNode &&
        this.id == other.id &&
        ZorphyCollections.equals(this.options, other.options) &&
        this.value == other.value &&
        this.placeholder == other.placeholder &&
        this.label == other.label &&
        this.enabled == other.enabled;
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    ZorphyCollections.hash(options),
    value,
    placeholder,
    label,
    enabled,
  ]);

  @override
  String toString() =>
      'SelectNode(id: ${id}, options: ${options}, value: ${value}, placeholder: ${placeholder}, label: ${label}, enabled: ${enabled})';

  static ZorphyBoundaryResult<SelectNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<SelectNode>(
        targetType: 'SelectNode',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{
          'options',
          'value',
          'placeholder',
          'label',
          'enabled',
          'id',
          'kind',
        }.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_options = rawMap['options'];
    List<SelectOptionNode>? _options;
    final list_options = _boundaryList(raw_options, optionsPointer, violations);
    if (list_options != null) {
      final decoded_options = <SelectOptionNode>[];
      for (var i = 0; i < list_options.length; i++) {
        final path_options = optionsPointer + '[$i]';
        final element_options = _boundaryObject(
          list_options[i],
          path_options,
          violations,
        );
        if (element_options != null) {
          SelectOptionNode.fromWire(
            element_options,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_options.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_options),
            ),
          );
        }
      }
      _options = decoded_options;
    }
    final Object? raw_value = rawMap['value'];
    String? _value;
    if (raw_value != null) {
      _value = _boundaryAs<String>(raw_value, valuePointer, violations);
    }
    final Object? raw_placeholder = rawMap['placeholder'];
    String? _placeholder;
    if (raw_placeholder != null) {
      _placeholder = _boundaryAs<String>(
        raw_placeholder,
        placeholderPointer,
        violations,
      );
    }
    final Object? raw_label = rawMap['label'];
    String? _label;
    if (raw_label != null) {
      _label = _boundaryAs<String>(raw_label, labelPointer, violations);
    }
    final Object? raw_enabled = rawMap['enabled'];
    bool? _enabled;
    if (raw_enabled != null) {
      _enabled = _boundaryAs<bool>(raw_enabled, enabledPointer, violations);
    }
    final Object? raw_id = rawMap['id'];
    String? _id;
    if (raw_id != null) {
      _id = _boundaryAs<String>(raw_id, idPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SelectNode>(
        targetType: 'SelectNode',
        violations: violations,
      );
    }
    return BoundaryOk<SelectNode>(
      SelectNode.fromTrusted(
        options: _options!,
        value: _value,
        placeholder: _placeholder,
        label: _label,
        enabled: _enabled,
        id: _id,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SelectNode',
      );
    }
    final map = <String, Object?>{'kind': 'select_node'};
    map['options'] = this.options
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    final _value = this.value;
    if (_value != null) {
      map['value'] = _value;
    }
    final _placeholder = this.placeholder;
    if (_placeholder != null) {
      map['placeholder'] = _placeholder;
    }
    final _label = this.label;
    if (_label != null) {
      map['label'] = _label;
    }
    final _enabled = this.enabled;
    if (_enabled != null) {
      map['enabled'] = _enabled;
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id;
    }
    return map;
  }

  static ZorphyBoundaryResult<SelectNode> fromJson(Map<String, dynamic> json) {
    return SelectNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SelectNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SelectNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      optionsPointer => ZorphyLens<SelectNode, Object?>(
        path: optionsPointer,
        get: (root) => root.options,
        set: (root, value) =>
            root.copyWith(options: value as List<SelectOptionNode>),
      ),
      valuePointer => ZorphyLens<SelectNode, Object?>(
        path: valuePointer,
        get: (root) => root.value,
        set: (root, value) => root.copyWith(value: value as String?),
      ),
      placeholderPointer => ZorphyLens<SelectNode, Object?>(
        path: placeholderPointer,
        get: (root) => root.placeholder,
        set: (root, value) => root.copyWith(placeholder: value as String?),
      ),
      labelPointer => ZorphyLens<SelectNode, Object?>(
        path: labelPointer,
        get: (root) => root.label,
        set: (root, value) => root.copyWith(label: value as String?),
      ),
      enabledPointer => ZorphyLens<SelectNode, Object?>(
        path: enabledPointer,
        get: (root) => root.enabled,
        set: (root, value) => root.copyWith(enabled: value as bool?),
      ),
      idPointer => ZorphyLens<SelectNode, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class SelectNodeCopyWith {
  SelectNode call({
    String? id,
    List<SelectOptionNode>? options,
    String? value,
    String? placeholder,
    String? label,
    bool? enabled,
  });
}

final class _SelectNodeCopyWith implements SelectNodeCopyWith {
  const _SelectNodeCopyWith(this._value);

  final SelectNode _value;

  @override
  SelectNode call({
    Object? id = _sentinel,
    Object? options,
    Object? value = _sentinel,
    Object? placeholder = _sentinel,
    Object? label = _sentinel,
    Object? enabled = _sentinel,
  }) {
    _value;
    return SelectNode.fromTrusted(
      id: _zorphyCopyWithIdentical(id, _sentinel) ? _value.id : id as String?,
      options: options == null
          ? _value.options
          : options as List<SelectOptionNode>,
      value: _zorphyCopyWithIdentical(value, _sentinel)
          ? _value.value
          : value as String?,
      placeholder: _zorphyCopyWithIdentical(placeholder, _sentinel)
          ? _value.placeholder
          : placeholder as String?,
      label: _zorphyCopyWithIdentical(label, _sentinel)
          ? _value.label
          : label as String?,
      enabled: _zorphyCopyWithIdentical(enabled, _sentinel)
          ? _value.enabled
          : enabled as bool?,
    );
  }
}

final class SelectOptionNode extends ShadNode implements ZorphyValueBase {
  const SelectOptionNode.fromTrusted({
    this.id,
    required this.value,
    required this.label,
    this.enabled,
  });

  @override
  final String? id;

  final String value;

  final String label;

  final bool? enabled;

  static const SelectOptionNodeLenses lenses = SelectOptionNodeLenses();

  static const String valuePointer = '/value';

  static const String labelPointer = '/label';

  static const String enabledPointer = '/enabled';

  static const String idPointer = '/id';

  SelectOptionNodeCopyWith get copyWith => _SelectOptionNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SelectOptionNode &&
        this.id == other.id &&
        this.value == other.value &&
        this.label == other.label &&
        this.enabled == other.enabled;
  }

  @override
  int get hashCode => Object.hashAll([id, value, label, enabled]);

  @override
  String toString() =>
      'SelectOptionNode(id: ${id}, value: ${value}, label: ${label}, enabled: ${enabled})';

  static ZorphyBoundaryResult<SelectOptionNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<SelectOptionNode>(
        targetType: 'SelectOptionNode',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{
          'value',
          'label',
          'enabled',
          'id',
          'kind',
        }.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_value = rawMap['value'];
    final String? _value = _boundaryAs<String>(
      raw_value,
      valuePointer,
      violations,
    );
    final Object? raw_label = rawMap['label'];
    final String? _label = _boundaryAs<String>(
      raw_label,
      labelPointer,
      violations,
    );
    final Object? raw_enabled = rawMap['enabled'];
    bool? _enabled;
    if (raw_enabled != null) {
      _enabled = _boundaryAs<bool>(raw_enabled, enabledPointer, violations);
    }
    final Object? raw_id = rawMap['id'];
    String? _id;
    if (raw_id != null) {
      _id = _boundaryAs<String>(raw_id, idPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SelectOptionNode>(
        targetType: 'SelectOptionNode',
        violations: violations,
      );
    }
    return BoundaryOk<SelectOptionNode>(
      SelectOptionNode.fromTrusted(
        value: _value!,
        label: _label!,
        enabled: _enabled,
        id: _id,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SelectOptionNode',
      );
    }
    final map = <String, Object?>{'kind': 'select_option_node'};
    map['value'] = this.value;
    map['label'] = this.label;
    final _enabled = this.enabled;
    if (_enabled != null) {
      map['enabled'] = _enabled;
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id;
    }
    return map;
  }

  static ZorphyBoundaryResult<SelectOptionNode> fromJson(
    Map<String, dynamic> json,
  ) {
    return SelectOptionNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SelectOptionNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SelectOptionNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      valuePointer => ZorphyLens<SelectOptionNode, Object?>(
        path: valuePointer,
        get: (root) => root.value,
        set: (root, value) => root.copyWith(value: value as String),
      ),
      labelPointer => ZorphyLens<SelectOptionNode, Object?>(
        path: labelPointer,
        get: (root) => root.label,
        set: (root, value) => root.copyWith(label: value as String),
      ),
      enabledPointer => ZorphyLens<SelectOptionNode, Object?>(
        path: enabledPointer,
        get: (root) => root.enabled,
        set: (root, value) => root.copyWith(enabled: value as bool?),
      ),
      idPointer => ZorphyLens<SelectOptionNode, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class SelectOptionNodeCopyWith {
  SelectOptionNode call({
    String? id,
    String? value,
    String? label,
    bool? enabled,
  });
}

final class _SelectOptionNodeCopyWith implements SelectOptionNodeCopyWith {
  const _SelectOptionNodeCopyWith(this._value);

  final SelectOptionNode _value;

  @override
  SelectOptionNode call({
    Object? id = _sentinel,
    Object? value,
    Object? label,
    Object? enabled = _sentinel,
  }) {
    _value;
    return SelectOptionNode.fromTrusted(
      id: _zorphyCopyWithIdentical(id, _sentinel) ? _value.id : id as String?,
      value: value == null ? _value.value : value as String,
      label: label == null ? _value.label : label as String,
      enabled: _zorphyCopyWithIdentical(enabled, _sentinel)
          ? _value.enabled
          : enabled as bool?,
    );
  }
}

final class CheckboxNode extends ShadNode implements ZorphyValueBase {
  const CheckboxNode.fromTrusted({
    this.id,
    this.value,
    this.label,
    this.enabled,
    this.action,
  });

  @override
  final String? id;

  final bool? value;

  final String? label;

  final bool? enabled;

  final ActionId? action;

  static const CheckboxNodeLenses lenses = CheckboxNodeLenses();

  static const String valuePointer = '/value';

  static const String labelPointer = '/label';

  static const String enabledPointer = '/enabled';

  static const String actionPointer = '/action';

  static const String idPointer = '/id';

  CheckboxNodeCopyWith get copyWith => _CheckboxNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CheckboxNode &&
        this.id == other.id &&
        this.value == other.value &&
        this.label == other.label &&
        this.enabled == other.enabled &&
        this.action == other.action;
  }

  @override
  int get hashCode => Object.hashAll([id, value, label, enabled, action]);

  @override
  String toString() =>
      'CheckboxNode(id: ${id}, value: ${value}, label: ${label}, enabled: ${enabled}, action: ${action})';

  static ZorphyBoundaryResult<CheckboxNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<CheckboxNode>(
        targetType: 'CheckboxNode',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{
          'value',
          'label',
          'enabled',
          'action',
          'id',
          'kind',
        }.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_value = rawMap['value'];
    bool? _value;
    if (raw_value != null) {
      _value = _boundaryAs<bool>(raw_value, valuePointer, violations);
    }
    final Object? raw_label = rawMap['label'];
    String? _label;
    if (raw_label != null) {
      _label = _boundaryAs<String>(raw_label, labelPointer, violations);
    }
    final Object? raw_enabled = rawMap['enabled'];
    bool? _enabled;
    if (raw_enabled != null) {
      _enabled = _boundaryAs<bool>(raw_enabled, enabledPointer, violations);
    }
    final Object? raw_action = rawMap['action'];
    ActionId? _action;
    if (raw_action != null) {
      _action = _boundaryAs<ActionId>(raw_action, actionPointer, violations);
    }
    final Object? raw_id = rawMap['id'];
    String? _id;
    if (raw_id != null) {
      _id = _boundaryAs<String>(raw_id, idPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CheckboxNode>(
        targetType: 'CheckboxNode',
        violations: violations,
      );
    }
    return BoundaryOk<CheckboxNode>(
      CheckboxNode.fromTrusted(
        value: _value,
        label: _label,
        enabled: _enabled,
        action: _action,
        id: _id,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CheckboxNode',
      );
    }
    final map = <String, Object?>{'kind': 'checkbox_node'};
    final _value = this.value;
    if (_value != null) {
      map['value'] = _value;
    }
    final _label = this.label;
    if (_label != null) {
      map['label'] = _label;
    }
    final _enabled = this.enabled;
    if (_enabled != null) {
      map['enabled'] = _enabled;
    }
    final _action = this.action;
    if (_action != null) {
      map['action'] = _action;
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id;
    }
    return map;
  }

  static ZorphyBoundaryResult<CheckboxNode> fromJson(
    Map<String, dynamic> json,
  ) {
    return CheckboxNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CheckboxNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CheckboxNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      valuePointer => ZorphyLens<CheckboxNode, Object?>(
        path: valuePointer,
        get: (root) => root.value,
        set: (root, value) => root.copyWith(value: value as bool?),
      ),
      labelPointer => ZorphyLens<CheckboxNode, Object?>(
        path: labelPointer,
        get: (root) => root.label,
        set: (root, value) => root.copyWith(label: value as String?),
      ),
      enabledPointer => ZorphyLens<CheckboxNode, Object?>(
        path: enabledPointer,
        get: (root) => root.enabled,
        set: (root, value) => root.copyWith(enabled: value as bool?),
      ),
      actionPointer => ZorphyLens<CheckboxNode, Object?>(
        path: actionPointer,
        get: (root) => root.action,
        set: (root, value) => root.copyWith(action: value as ActionId?),
      ),
      idPointer => ZorphyLens<CheckboxNode, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class CheckboxNodeCopyWith {
  CheckboxNode call({
    String? id,
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
  });
}

final class _CheckboxNodeCopyWith implements CheckboxNodeCopyWith {
  const _CheckboxNodeCopyWith(this._value);

  final CheckboxNode _value;

  @override
  CheckboxNode call({
    Object? id = _sentinel,
    Object? value = _sentinel,
    Object? label = _sentinel,
    Object? enabled = _sentinel,
    Object? action = _sentinel,
  }) {
    _value;
    return CheckboxNode.fromTrusted(
      id: _zorphyCopyWithIdentical(id, _sentinel) ? _value.id : id as String?,
      value: _zorphyCopyWithIdentical(value, _sentinel)
          ? _value.value
          : value as bool?,
      label: _zorphyCopyWithIdentical(label, _sentinel)
          ? _value.label
          : label as String?,
      enabled: _zorphyCopyWithIdentical(enabled, _sentinel)
          ? _value.enabled
          : enabled as bool?,
      action: _zorphyCopyWithIdentical(action, _sentinel)
          ? _value.action
          : action as ActionId?,
    );
  }
}

final class SwitchNode extends ShadNode implements ZorphyValueBase {
  const SwitchNode.fromTrusted({
    this.id,
    this.value,
    this.label,
    this.enabled,
    this.action,
  });

  @override
  final String? id;

  final bool? value;

  final String? label;

  final bool? enabled;

  final ActionId? action;

  static const SwitchNodeLenses lenses = SwitchNodeLenses();

  static const String valuePointer = '/value';

  static const String labelPointer = '/label';

  static const String enabledPointer = '/enabled';

  static const String actionPointer = '/action';

  static const String idPointer = '/id';

  SwitchNodeCopyWith get copyWith => _SwitchNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SwitchNode &&
        this.id == other.id &&
        this.value == other.value &&
        this.label == other.label &&
        this.enabled == other.enabled &&
        this.action == other.action;
  }

  @override
  int get hashCode => Object.hashAll([id, value, label, enabled, action]);

  @override
  String toString() =>
      'SwitchNode(id: ${id}, value: ${value}, label: ${label}, enabled: ${enabled}, action: ${action})';

  static ZorphyBoundaryResult<SwitchNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<SwitchNode>(
        targetType: 'SwitchNode',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{
          'value',
          'label',
          'enabled',
          'action',
          'id',
          'kind',
        }.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_value = rawMap['value'];
    bool? _value;
    if (raw_value != null) {
      _value = _boundaryAs<bool>(raw_value, valuePointer, violations);
    }
    final Object? raw_label = rawMap['label'];
    String? _label;
    if (raw_label != null) {
      _label = _boundaryAs<String>(raw_label, labelPointer, violations);
    }
    final Object? raw_enabled = rawMap['enabled'];
    bool? _enabled;
    if (raw_enabled != null) {
      _enabled = _boundaryAs<bool>(raw_enabled, enabledPointer, violations);
    }
    final Object? raw_action = rawMap['action'];
    ActionId? _action;
    if (raw_action != null) {
      _action = _boundaryAs<ActionId>(raw_action, actionPointer, violations);
    }
    final Object? raw_id = rawMap['id'];
    String? _id;
    if (raw_id != null) {
      _id = _boundaryAs<String>(raw_id, idPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SwitchNode>(
        targetType: 'SwitchNode',
        violations: violations,
      );
    }
    return BoundaryOk<SwitchNode>(
      SwitchNode.fromTrusted(
        value: _value,
        label: _label,
        enabled: _enabled,
        action: _action,
        id: _id,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SwitchNode',
      );
    }
    final map = <String, Object?>{'kind': 'switch_node'};
    final _value = this.value;
    if (_value != null) {
      map['value'] = _value;
    }
    final _label = this.label;
    if (_label != null) {
      map['label'] = _label;
    }
    final _enabled = this.enabled;
    if (_enabled != null) {
      map['enabled'] = _enabled;
    }
    final _action = this.action;
    if (_action != null) {
      map['action'] = _action;
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id;
    }
    return map;
  }

  static ZorphyBoundaryResult<SwitchNode> fromJson(Map<String, dynamic> json) {
    return SwitchNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SwitchNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SwitchNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      valuePointer => ZorphyLens<SwitchNode, Object?>(
        path: valuePointer,
        get: (root) => root.value,
        set: (root, value) => root.copyWith(value: value as bool?),
      ),
      labelPointer => ZorphyLens<SwitchNode, Object?>(
        path: labelPointer,
        get: (root) => root.label,
        set: (root, value) => root.copyWith(label: value as String?),
      ),
      enabledPointer => ZorphyLens<SwitchNode, Object?>(
        path: enabledPointer,
        get: (root) => root.enabled,
        set: (root, value) => root.copyWith(enabled: value as bool?),
      ),
      actionPointer => ZorphyLens<SwitchNode, Object?>(
        path: actionPointer,
        get: (root) => root.action,
        set: (root, value) => root.copyWith(action: value as ActionId?),
      ),
      idPointer => ZorphyLens<SwitchNode, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class SwitchNodeCopyWith {
  SwitchNode call({
    String? id,
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
  });
}

final class _SwitchNodeCopyWith implements SwitchNodeCopyWith {
  const _SwitchNodeCopyWith(this._value);

  final SwitchNode _value;

  @override
  SwitchNode call({
    Object? id = _sentinel,
    Object? value = _sentinel,
    Object? label = _sentinel,
    Object? enabled = _sentinel,
    Object? action = _sentinel,
  }) {
    _value;
    return SwitchNode.fromTrusted(
      id: _zorphyCopyWithIdentical(id, _sentinel) ? _value.id : id as String?,
      value: _zorphyCopyWithIdentical(value, _sentinel)
          ? _value.value
          : value as bool?,
      label: _zorphyCopyWithIdentical(label, _sentinel)
          ? _value.label
          : label as String?,
      enabled: _zorphyCopyWithIdentical(enabled, _sentinel)
          ? _value.enabled
          : enabled as bool?,
      action: _zorphyCopyWithIdentical(action, _sentinel)
          ? _value.action
          : action as ActionId?,
    );
  }
}

final class RadioGroupNode extends ShadNode implements ZorphyValueBase {
  RadioGroupNode.fromTrusted({
    this.id,
    required List<RadioOptionNode> options,
    this.value,
    this.enabled,
    this.action,
  }) : options = List<RadioOptionNode>.of(options);

  @override
  final String? id;

  final List<RadioOptionNode> options;

  final String? value;

  final bool? enabled;

  final ActionId? action;

  static const RadioGroupNodeLenses lenses = RadioGroupNodeLenses();

  static const String optionsPointer = '/options';

  static const String valuePointer = '/value';

  static const String enabledPointer = '/enabled';

  static const String actionPointer = '/action';

  static const String idPointer = '/id';

  RadioGroupNodeCopyWith get copyWith => _RadioGroupNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RadioGroupNode &&
        this.id == other.id &&
        ZorphyCollections.equals(this.options, other.options) &&
        this.value == other.value &&
        this.enabled == other.enabled &&
        this.action == other.action;
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    ZorphyCollections.hash(options),
    value,
    enabled,
    action,
  ]);

  @override
  String toString() =>
      'RadioGroupNode(id: ${id}, options: ${options}, value: ${value}, enabled: ${enabled}, action: ${action})';

  static ZorphyBoundaryResult<RadioGroupNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<RadioGroupNode>(
        targetType: 'RadioGroupNode',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{
          'options',
          'value',
          'enabled',
          'action',
          'id',
          'kind',
        }.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_options = rawMap['options'];
    List<RadioOptionNode>? _options;
    final list_options = _boundaryList(raw_options, optionsPointer, violations);
    if (list_options != null) {
      final decoded_options = <RadioOptionNode>[];
      for (var i = 0; i < list_options.length; i++) {
        final path_options = optionsPointer + '[$i]';
        final element_options = _boundaryObject(
          list_options[i],
          path_options,
          violations,
        );
        if (element_options != null) {
          RadioOptionNode.fromWire(
            element_options,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_options.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_options),
            ),
          );
        }
      }
      _options = decoded_options;
    }
    final Object? raw_value = rawMap['value'];
    String? _value;
    if (raw_value != null) {
      _value = _boundaryAs<String>(raw_value, valuePointer, violations);
    }
    final Object? raw_enabled = rawMap['enabled'];
    bool? _enabled;
    if (raw_enabled != null) {
      _enabled = _boundaryAs<bool>(raw_enabled, enabledPointer, violations);
    }
    final Object? raw_action = rawMap['action'];
    ActionId? _action;
    if (raw_action != null) {
      _action = _boundaryAs<ActionId>(raw_action, actionPointer, violations);
    }
    final Object? raw_id = rawMap['id'];
    String? _id;
    if (raw_id != null) {
      _id = _boundaryAs<String>(raw_id, idPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<RadioGroupNode>(
        targetType: 'RadioGroupNode',
        violations: violations,
      );
    }
    return BoundaryOk<RadioGroupNode>(
      RadioGroupNode.fromTrusted(
        options: _options!,
        value: _value,
        enabled: _enabled,
        action: _action,
        id: _id,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding RadioGroupNode',
      );
    }
    final map = <String, Object?>{'kind': 'radio_group_node'};
    map['options'] = this.options
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    final _value = this.value;
    if (_value != null) {
      map['value'] = _value;
    }
    final _enabled = this.enabled;
    if (_enabled != null) {
      map['enabled'] = _enabled;
    }
    final _action = this.action;
    if (_action != null) {
      map['action'] = _action;
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id;
    }
    return map;
  }

  static ZorphyBoundaryResult<RadioGroupNode> fromJson(
    Map<String, dynamic> json,
  ) {
    return RadioGroupNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RadioGroupNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<RadioGroupNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      optionsPointer => ZorphyLens<RadioGroupNode, Object?>(
        path: optionsPointer,
        get: (root) => root.options,
        set: (root, value) =>
            root.copyWith(options: value as List<RadioOptionNode>),
      ),
      valuePointer => ZorphyLens<RadioGroupNode, Object?>(
        path: valuePointer,
        get: (root) => root.value,
        set: (root, value) => root.copyWith(value: value as String?),
      ),
      enabledPointer => ZorphyLens<RadioGroupNode, Object?>(
        path: enabledPointer,
        get: (root) => root.enabled,
        set: (root, value) => root.copyWith(enabled: value as bool?),
      ),
      actionPointer => ZorphyLens<RadioGroupNode, Object?>(
        path: actionPointer,
        get: (root) => root.action,
        set: (root, value) => root.copyWith(action: value as ActionId?),
      ),
      idPointer => ZorphyLens<RadioGroupNode, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class RadioGroupNodeCopyWith {
  RadioGroupNode call({
    String? id,
    List<RadioOptionNode>? options,
    String? value,
    bool? enabled,
    ActionId? action,
  });
}

final class _RadioGroupNodeCopyWith implements RadioGroupNodeCopyWith {
  const _RadioGroupNodeCopyWith(this._value);

  final RadioGroupNode _value;

  @override
  RadioGroupNode call({
    Object? id = _sentinel,
    Object? options,
    Object? value = _sentinel,
    Object? enabled = _sentinel,
    Object? action = _sentinel,
  }) {
    _value;
    return RadioGroupNode.fromTrusted(
      id: _zorphyCopyWithIdentical(id, _sentinel) ? _value.id : id as String?,
      options: options == null
          ? _value.options
          : options as List<RadioOptionNode>,
      value: _zorphyCopyWithIdentical(value, _sentinel)
          ? _value.value
          : value as String?,
      enabled: _zorphyCopyWithIdentical(enabled, _sentinel)
          ? _value.enabled
          : enabled as bool?,
      action: _zorphyCopyWithIdentical(action, _sentinel)
          ? _value.action
          : action as ActionId?,
    );
  }
}

final class RadioOptionNode extends ShadNode implements ZorphyValueBase {
  const RadioOptionNode.fromTrusted({
    this.id,
    required this.value,
    required this.label,
    this.enabled,
  });

  @override
  final String? id;

  final String value;

  final String label;

  final bool? enabled;

  static const RadioOptionNodeLenses lenses = RadioOptionNodeLenses();

  static const String valuePointer = '/value';

  static const String labelPointer = '/label';

  static const String enabledPointer = '/enabled';

  static const String idPointer = '/id';

  RadioOptionNodeCopyWith get copyWith => _RadioOptionNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RadioOptionNode &&
        this.id == other.id &&
        this.value == other.value &&
        this.label == other.label &&
        this.enabled == other.enabled;
  }

  @override
  int get hashCode => Object.hashAll([id, value, label, enabled]);

  @override
  String toString() =>
      'RadioOptionNode(id: ${id}, value: ${value}, label: ${label}, enabled: ${enabled})';

  static ZorphyBoundaryResult<RadioOptionNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<RadioOptionNode>(
        targetType: 'RadioOptionNode',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{
          'value',
          'label',
          'enabled',
          'id',
          'kind',
        }.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_value = rawMap['value'];
    final String? _value = _boundaryAs<String>(
      raw_value,
      valuePointer,
      violations,
    );
    final Object? raw_label = rawMap['label'];
    final String? _label = _boundaryAs<String>(
      raw_label,
      labelPointer,
      violations,
    );
    final Object? raw_enabled = rawMap['enabled'];
    bool? _enabled;
    if (raw_enabled != null) {
      _enabled = _boundaryAs<bool>(raw_enabled, enabledPointer, violations);
    }
    final Object? raw_id = rawMap['id'];
    String? _id;
    if (raw_id != null) {
      _id = _boundaryAs<String>(raw_id, idPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<RadioOptionNode>(
        targetType: 'RadioOptionNode',
        violations: violations,
      );
    }
    return BoundaryOk<RadioOptionNode>(
      RadioOptionNode.fromTrusted(
        value: _value!,
        label: _label!,
        enabled: _enabled,
        id: _id,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding RadioOptionNode',
      );
    }
    final map = <String, Object?>{'kind': 'radio_option_node'};
    map['value'] = this.value;
    map['label'] = this.label;
    final _enabled = this.enabled;
    if (_enabled != null) {
      map['enabled'] = _enabled;
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id;
    }
    return map;
  }

  static ZorphyBoundaryResult<RadioOptionNode> fromJson(
    Map<String, dynamic> json,
  ) {
    return RadioOptionNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RadioOptionNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<RadioOptionNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      valuePointer => ZorphyLens<RadioOptionNode, Object?>(
        path: valuePointer,
        get: (root) => root.value,
        set: (root, value) => root.copyWith(value: value as String),
      ),
      labelPointer => ZorphyLens<RadioOptionNode, Object?>(
        path: labelPointer,
        get: (root) => root.label,
        set: (root, value) => root.copyWith(label: value as String),
      ),
      enabledPointer => ZorphyLens<RadioOptionNode, Object?>(
        path: enabledPointer,
        get: (root) => root.enabled,
        set: (root, value) => root.copyWith(enabled: value as bool?),
      ),
      idPointer => ZorphyLens<RadioOptionNode, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class RadioOptionNodeCopyWith {
  RadioOptionNode call({
    String? id,
    String? value,
    String? label,
    bool? enabled,
  });
}

final class _RadioOptionNodeCopyWith implements RadioOptionNodeCopyWith {
  const _RadioOptionNodeCopyWith(this._value);

  final RadioOptionNode _value;

  @override
  RadioOptionNode call({
    Object? id = _sentinel,
    Object? value,
    Object? label,
    Object? enabled = _sentinel,
  }) {
    _value;
    return RadioOptionNode.fromTrusted(
      id: _zorphyCopyWithIdentical(id, _sentinel) ? _value.id : id as String?,
      value: value == null ? _value.value : value as String,
      label: label == null ? _value.label : label as String,
      enabled: _zorphyCopyWithIdentical(enabled, _sentinel)
          ? _value.enabled
          : enabled as bool?,
    );
  }
}

final class FormItemNode extends ShadNode implements ZorphyValueBase {
  const FormItemNode.fromTrusted({
    this.id,
    required this.label,
    required this.field,
    this.helper,
    this.errorText,
    this.required_,
  });

  @override
  final String? id;

  final String label;

  final ShadNode field;

  final String? helper;

  final String? errorText;

  final bool? required_;

  static const FormItemNodeLenses lenses = FormItemNodeLenses();

  static const String labelPointer = '/label';

  static const String fieldPointer = '/field';

  static const String helperPointer = '/helper';

  static const String errorTextPointer = '/errorText';

  static const String required_Pointer = '/required_';

  static const String idPointer = '/id';

  FormItemNodeCopyWith get copyWith => _FormItemNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FormItemNode &&
        this.id == other.id &&
        this.label == other.label &&
        this.field == other.field &&
        this.helper == other.helper &&
        this.errorText == other.errorText &&
        this.required_ == other.required_;
  }

  @override
  int get hashCode =>
      Object.hashAll([id, label, field, helper, errorText, required_]);

  @override
  String toString() =>
      'FormItemNode(id: ${id}, label: ${label}, field: ${field}, helper: ${helper}, errorText: ${errorText}, required_: ${required_})';

  static ZorphyBoundaryResult<FormItemNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<FormItemNode>(
        targetType: 'FormItemNode',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{
          'label',
          'field',
          'helper',
          'errorText',
          'required_',
          'id',
          'kind',
        }.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_label = rawMap['label'];
    final String? _label = _boundaryAs<String>(
      raw_label,
      labelPointer,
      violations,
    );
    final Object? raw_field = rawMap['field'];
    ShadNode? _field;
    final map_field = _boundaryObject(raw_field, fieldPointer, violations);
    if (map_field != null) {
      ShadNode.fromWire(
        map_field,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _field = value;
        },
        (error) =>
            violations.addAll(_boundaryPrefix(error.violations, fieldPointer)),
      );
    }
    final Object? raw_helper = rawMap['helper'];
    String? _helper;
    if (raw_helper != null) {
      _helper = _boundaryAs<String>(raw_helper, helperPointer, violations);
    }
    final Object? raw_errorText = rawMap['errorText'];
    String? _errorText;
    if (raw_errorText != null) {
      _errorText = _boundaryAs<String>(
        raw_errorText,
        errorTextPointer,
        violations,
      );
    }
    final Object? raw_required_ = rawMap['required_'];
    bool? _required_;
    if (raw_required_ != null) {
      _required_ = _boundaryAs<bool>(
        raw_required_,
        required_Pointer,
        violations,
      );
    }
    final Object? raw_id = rawMap['id'];
    String? _id;
    if (raw_id != null) {
      _id = _boundaryAs<String>(raw_id, idPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<FormItemNode>(
        targetType: 'FormItemNode',
        violations: violations,
      );
    }
    return BoundaryOk<FormItemNode>(
      FormItemNode.fromTrusted(
        label: _label!,
        field: _field!,
        helper: _helper,
        errorText: _errorText,
        required_: _required_,
        id: _id,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding FormItemNode',
      );
    }
    final map = <String, Object?>{'kind': 'form_item_node'};
    map['label'] = this.label;
    map['field'] = this.field.toWire(depth: depth + 1, maxDepth: maxDepth);
    final _helper = this.helper;
    if (_helper != null) {
      map['helper'] = _helper;
    }
    final _errorText = this.errorText;
    if (_errorText != null) {
      map['errorText'] = _errorText;
    }
    final _required_ = this.required_;
    if (_required_ != null) {
      map['required_'] = _required_;
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id;
    }
    return map;
  }

  static ZorphyBoundaryResult<FormItemNode> fromJson(
    Map<String, dynamic> json,
  ) {
    return FormItemNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [FormItemNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<FormItemNode, Object?>? resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/field/')) {
        final nested = ShadNode.resolvePath(remainder);
        if (nested == null) return null;
        return ZorphyLens<FormItemNode, ShadNode>(
          path: fieldPointer,
          get: (root) => root.field,
          set: (root, value) => root.copyWith(field: value as ShadNode),
        ).then(nested);
      }
    }
    return switch (pointer) {
      labelPointer => ZorphyLens<FormItemNode, Object?>(
        path: labelPointer,
        get: (root) => root.label,
        set: (root, value) => root.copyWith(label: value as String),
      ),
      fieldPointer => ZorphyLens<FormItemNode, Object?>(
        path: fieldPointer,
        get: (root) => root.field,
        set: (root, value) => root.copyWith(field: value as ShadNode),
      ),
      helperPointer => ZorphyLens<FormItemNode, Object?>(
        path: helperPointer,
        get: (root) => root.helper,
        set: (root, value) => root.copyWith(helper: value as String?),
      ),
      errorTextPointer => ZorphyLens<FormItemNode, Object?>(
        path: errorTextPointer,
        get: (root) => root.errorText,
        set: (root, value) => root.copyWith(errorText: value as String?),
      ),
      required_Pointer => ZorphyLens<FormItemNode, Object?>(
        path: required_Pointer,
        get: (root) => root.required_,
        set: (root, value) => root.copyWith(required_: value as bool?),
      ),
      idPointer => ZorphyLens<FormItemNode, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class FormItemNodeCopyWith {
  FormItemNode call({
    String? id,
    String? label,
    ShadNode? field,
    String? helper,
    String? errorText,
    bool? required_,
  });
}

final class _FormItemNodeCopyWith implements FormItemNodeCopyWith {
  const _FormItemNodeCopyWith(this._value);

  final FormItemNode _value;

  @override
  FormItemNode call({
    Object? id = _sentinel,
    Object? label,
    Object? field,
    Object? helper = _sentinel,
    Object? errorText = _sentinel,
    Object? required_ = _sentinel,
  }) {
    _value;
    return FormItemNode.fromTrusted(
      id: _zorphyCopyWithIdentical(id, _sentinel) ? _value.id : id as String?,
      label: label == null ? _value.label : label as String,
      field: field == null ? _value.field : field as ShadNode,
      helper: _zorphyCopyWithIdentical(helper, _sentinel)
          ? _value.helper
          : helper as String?,
      errorText: _zorphyCopyWithIdentical(errorText, _sentinel)
          ? _value.errorText
          : errorText as String?,
      required_: _zorphyCopyWithIdentical(required_, _sentinel)
          ? _value.required_
          : required_ as bool?,
    );
  }
}

final class TabsNode extends ShadNode implements ZorphyValueBase {
  TabsNode.fromTrusted({
    this.id,
    required List<TabNode> tabs,
    required List<TabPaneNode> panes,
    this.value,
    this.action,
  }) : tabs = List<TabNode>.of(tabs),
       panes = List<TabPaneNode>.of(panes);

  @override
  final String? id;

  final List<TabNode> tabs;

  final List<TabPaneNode> panes;

  final String? value;

  final ActionId? action;

  static const TabsNodeLenses lenses = TabsNodeLenses();

  static const String tabsPointer = '/tabs';

  static const String panesPointer = '/panes';

  static const String valuePointer = '/value';

  static const String actionPointer = '/action';

  static const String idPointer = '/id';

  TabsNodeCopyWith get copyWith => _TabsNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TabsNode &&
        this.id == other.id &&
        ZorphyCollections.equals(this.tabs, other.tabs) &&
        ZorphyCollections.equals(this.panes, other.panes) &&
        this.value == other.value &&
        this.action == other.action;
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    ZorphyCollections.hash(tabs),
    ZorphyCollections.hash(panes),
    value,
    action,
  ]);

  @override
  String toString() =>
      'TabsNode(id: ${id}, tabs: ${tabs}, panes: ${panes}, value: ${value}, action: ${action})';

  static ZorphyBoundaryResult<TabsNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<TabsNode>(
        targetType: 'TabsNode',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{
          'tabs',
          'panes',
          'value',
          'action',
          'id',
          'kind',
        }.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_tabs = rawMap['tabs'];
    List<TabNode>? _tabs;
    final list_tabs = _boundaryList(raw_tabs, tabsPointer, violations);
    if (list_tabs != null) {
      final decoded_tabs = <TabNode>[];
      for (var i = 0; i < list_tabs.length; i++) {
        final path_tabs = tabsPointer + '[$i]';
        final element_tabs = _boundaryObject(
          list_tabs[i],
          path_tabs,
          violations,
        );
        if (element_tabs != null) {
          TabNode.fromWire(
            element_tabs,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_tabs.add(value),
            (error) =>
                violations.addAll(_boundaryPrefix(error.violations, path_tabs)),
          );
        }
      }
      _tabs = decoded_tabs;
    }
    final Object? raw_panes = rawMap['panes'];
    List<TabPaneNode>? _panes;
    final list_panes = _boundaryList(raw_panes, panesPointer, violations);
    if (list_panes != null) {
      final decoded_panes = <TabPaneNode>[];
      for (var i = 0; i < list_panes.length; i++) {
        final path_panes = panesPointer + '[$i]';
        final element_panes = _boundaryObject(
          list_panes[i],
          path_panes,
          violations,
        );
        if (element_panes != null) {
          TabPaneNode.fromWire(
            element_panes,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_panes.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_panes),
            ),
          );
        }
      }
      _panes = decoded_panes;
    }
    final Object? raw_value = rawMap['value'];
    String? _value;
    if (raw_value != null) {
      _value = _boundaryAs<String>(raw_value, valuePointer, violations);
    }
    final Object? raw_action = rawMap['action'];
    ActionId? _action;
    if (raw_action != null) {
      _action = _boundaryAs<ActionId>(raw_action, actionPointer, violations);
    }
    final Object? raw_id = rawMap['id'];
    String? _id;
    if (raw_id != null) {
      _id = _boundaryAs<String>(raw_id, idPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<TabsNode>(
        targetType: 'TabsNode',
        violations: violations,
      );
    }
    return BoundaryOk<TabsNode>(
      TabsNode.fromTrusted(
        tabs: _tabs!,
        panes: _panes!,
        value: _value,
        action: _action,
        id: _id,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding TabsNode',
      );
    }
    final map = <String, Object?>{'kind': 'tabs_node'};
    map['tabs'] = this.tabs
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['panes'] = this.panes
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    final _value = this.value;
    if (_value != null) {
      map['value'] = _value;
    }
    final _action = this.action;
    if (_action != null) {
      map['action'] = _action;
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id;
    }
    return map;
  }

  static ZorphyBoundaryResult<TabsNode> fromJson(Map<String, dynamic> json) {
    return TabsNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [TabsNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<TabsNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      tabsPointer => ZorphyLens<TabsNode, Object?>(
        path: tabsPointer,
        get: (root) => root.tabs,
        set: (root, value) => root.copyWith(tabs: value as List<TabNode>),
      ),
      panesPointer => ZorphyLens<TabsNode, Object?>(
        path: panesPointer,
        get: (root) => root.panes,
        set: (root, value) => root.copyWith(panes: value as List<TabPaneNode>),
      ),
      valuePointer => ZorphyLens<TabsNode, Object?>(
        path: valuePointer,
        get: (root) => root.value,
        set: (root, value) => root.copyWith(value: value as String?),
      ),
      actionPointer => ZorphyLens<TabsNode, Object?>(
        path: actionPointer,
        get: (root) => root.action,
        set: (root, value) => root.copyWith(action: value as ActionId?),
      ),
      idPointer => ZorphyLens<TabsNode, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class TabsNodeCopyWith {
  TabsNode call({
    String? id,
    List<TabNode>? tabs,
    List<TabPaneNode>? panes,
    String? value,
    ActionId? action,
  });
}

final class _TabsNodeCopyWith implements TabsNodeCopyWith {
  const _TabsNodeCopyWith(this._value);

  final TabsNode _value;

  @override
  TabsNode call({
    Object? id = _sentinel,
    Object? tabs,
    Object? panes,
    Object? value = _sentinel,
    Object? action = _sentinel,
  }) {
    _value;
    return TabsNode.fromTrusted(
      id: _zorphyCopyWithIdentical(id, _sentinel) ? _value.id : id as String?,
      tabs: tabs == null ? _value.tabs : tabs as List<TabNode>,
      panes: panes == null ? _value.panes : panes as List<TabPaneNode>,
      value: _zorphyCopyWithIdentical(value, _sentinel)
          ? _value.value
          : value as String?,
      action: _zorphyCopyWithIdentical(action, _sentinel)
          ? _value.action
          : action as ActionId?,
    );
  }
}

final class TabNode extends ShadNode implements ZorphyValueBase {
  const TabNode.fromTrusted({
    this.id,
    required this.value,
    required this.label,
    this.enabled,
    this.action,
  });

  @override
  final String? id;

  final String value;

  final String label;

  final bool? enabled;

  final ActionId? action;

  static const TabNodeLenses lenses = TabNodeLenses();

  static const String valuePointer = '/value';

  static const String labelPointer = '/label';

  static const String enabledPointer = '/enabled';

  static const String actionPointer = '/action';

  static const String idPointer = '/id';

  TabNodeCopyWith get copyWith => _TabNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TabNode &&
        this.id == other.id &&
        this.value == other.value &&
        this.label == other.label &&
        this.enabled == other.enabled &&
        this.action == other.action;
  }

  @override
  int get hashCode => Object.hashAll([id, value, label, enabled, action]);

  @override
  String toString() =>
      'TabNode(id: ${id}, value: ${value}, label: ${label}, enabled: ${enabled}, action: ${action})';

  static ZorphyBoundaryResult<TabNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<TabNode>(
        targetType: 'TabNode',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{
          'value',
          'label',
          'enabled',
          'action',
          'id',
          'kind',
        }.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_value = rawMap['value'];
    final String? _value = _boundaryAs<String>(
      raw_value,
      valuePointer,
      violations,
    );
    final Object? raw_label = rawMap['label'];
    final String? _label = _boundaryAs<String>(
      raw_label,
      labelPointer,
      violations,
    );
    final Object? raw_enabled = rawMap['enabled'];
    bool? _enabled;
    if (raw_enabled != null) {
      _enabled = _boundaryAs<bool>(raw_enabled, enabledPointer, violations);
    }
    final Object? raw_action = rawMap['action'];
    ActionId? _action;
    if (raw_action != null) {
      _action = _boundaryAs<ActionId>(raw_action, actionPointer, violations);
    }
    final Object? raw_id = rawMap['id'];
    String? _id;
    if (raw_id != null) {
      _id = _boundaryAs<String>(raw_id, idPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<TabNode>(
        targetType: 'TabNode',
        violations: violations,
      );
    }
    return BoundaryOk<TabNode>(
      TabNode.fromTrusted(
        value: _value!,
        label: _label!,
        enabled: _enabled,
        action: _action,
        id: _id,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding TabNode',
      );
    }
    final map = <String, Object?>{'kind': 'tab_node'};
    map['value'] = this.value;
    map['label'] = this.label;
    final _enabled = this.enabled;
    if (_enabled != null) {
      map['enabled'] = _enabled;
    }
    final _action = this.action;
    if (_action != null) {
      map['action'] = _action;
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id;
    }
    return map;
  }

  static ZorphyBoundaryResult<TabNode> fromJson(Map<String, dynamic> json) {
    return TabNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [TabNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<TabNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      valuePointer => ZorphyLens<TabNode, Object?>(
        path: valuePointer,
        get: (root) => root.value,
        set: (root, value) => root.copyWith(value: value as String),
      ),
      labelPointer => ZorphyLens<TabNode, Object?>(
        path: labelPointer,
        get: (root) => root.label,
        set: (root, value) => root.copyWith(label: value as String),
      ),
      enabledPointer => ZorphyLens<TabNode, Object?>(
        path: enabledPointer,
        get: (root) => root.enabled,
        set: (root, value) => root.copyWith(enabled: value as bool?),
      ),
      actionPointer => ZorphyLens<TabNode, Object?>(
        path: actionPointer,
        get: (root) => root.action,
        set: (root, value) => root.copyWith(action: value as ActionId?),
      ),
      idPointer => ZorphyLens<TabNode, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class TabNodeCopyWith {
  TabNode call({
    String? id,
    String? value,
    String? label,
    bool? enabled,
    ActionId? action,
  });
}

final class _TabNodeCopyWith implements TabNodeCopyWith {
  const _TabNodeCopyWith(this._value);

  final TabNode _value;

  @override
  TabNode call({
    Object? id = _sentinel,
    Object? value,
    Object? label,
    Object? enabled = _sentinel,
    Object? action = _sentinel,
  }) {
    _value;
    return TabNode.fromTrusted(
      id: _zorphyCopyWithIdentical(id, _sentinel) ? _value.id : id as String?,
      value: value == null ? _value.value : value as String,
      label: label == null ? _value.label : label as String,
      enabled: _zorphyCopyWithIdentical(enabled, _sentinel)
          ? _value.enabled
          : enabled as bool?,
      action: _zorphyCopyWithIdentical(action, _sentinel)
          ? _value.action
          : action as ActionId?,
    );
  }
}

final class TabPaneNode extends ShadNode implements ZorphyValueBase {
  TabPaneNode.fromTrusted({
    this.id,
    required this.value,
    required List<ShadNode> content,
  }) : content = List<ShadNode>.of(content);

  @override
  final String? id;

  final String value;

  final List<ShadNode> content;

  static const TabPaneNodeLenses lenses = TabPaneNodeLenses();

  static const String valuePointer = '/value';

  static const String contentPointer = '/content';

  static const String idPointer = '/id';

  TabPaneNodeCopyWith get copyWith => _TabPaneNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TabPaneNode &&
        this.id == other.id &&
        this.value == other.value &&
        ZorphyCollections.equals(this.content, other.content);
  }

  @override
  int get hashCode =>
      Object.hashAll([id, value, ZorphyCollections.hash(content)]);

  @override
  String toString() =>
      'TabPaneNode(id: ${id}, value: ${value}, content: ${content})';

  static ZorphyBoundaryResult<TabPaneNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<TabPaneNode>(
        targetType: 'TabPaneNode',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'value', 'content', 'id', 'kind'}.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_value = rawMap['value'];
    final String? _value = _boundaryAs<String>(
      raw_value,
      valuePointer,
      violations,
    );
    final Object? raw_content = rawMap['content'];
    List<ShadNode>? _content;
    final list_content = _boundaryList(raw_content, contentPointer, violations);
    if (list_content != null) {
      final decoded_content = <ShadNode>[];
      for (var i = 0; i < list_content.length; i++) {
        final path_content = contentPointer + '[$i]';
        final element_content = _boundaryObject(
          list_content[i],
          path_content,
          violations,
        );
        if (element_content != null) {
          ShadNode.fromWire(
            element_content,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_content.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_content),
            ),
          );
        }
      }
      _content = decoded_content;
    }
    final Object? raw_id = rawMap['id'];
    String? _id;
    if (raw_id != null) {
      _id = _boundaryAs<String>(raw_id, idPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<TabPaneNode>(
        targetType: 'TabPaneNode',
        violations: violations,
      );
    }
    return BoundaryOk<TabPaneNode>(
      TabPaneNode.fromTrusted(value: _value!, content: _content!, id: _id),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding TabPaneNode',
      );
    }
    final map = <String, Object?>{'kind': 'tab_pane_node'};
    map['value'] = this.value;
    map['content'] = this.content
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id;
    }
    return map;
  }

  static ZorphyBoundaryResult<TabPaneNode> fromJson(Map<String, dynamic> json) {
    return TabPaneNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [TabPaneNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<TabPaneNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      valuePointer => ZorphyLens<TabPaneNode, Object?>(
        path: valuePointer,
        get: (root) => root.value,
        set: (root, value) => root.copyWith(value: value as String),
      ),
      contentPointer => ZorphyLens<TabPaneNode, Object?>(
        path: contentPointer,
        get: (root) => root.content,
        set: (root, value) => root.copyWith(content: value as List<ShadNode>),
      ),
      idPointer => ZorphyLens<TabPaneNode, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class TabPaneNodeCopyWith {
  TabPaneNode call({String? id, String? value, List<ShadNode>? content});
}

final class _TabPaneNodeCopyWith implements TabPaneNodeCopyWith {
  const _TabPaneNodeCopyWith(this._value);

  final TabPaneNode _value;

  @override
  TabPaneNode call({Object? id = _sentinel, Object? value, Object? content}) {
    _value;
    return TabPaneNode.fromTrusted(
      id: _zorphyCopyWithIdentical(id, _sentinel) ? _value.id : id as String?,
      value: value == null ? _value.value : value as String,
      content: content == null ? _value.content : content as List<ShadNode>,
    );
  }
}

final class TooltipNode extends ShadNode implements ZorphyValueBase {
  const TooltipNode.fromTrusted({this.id, required this.message, this.child});

  @override
  final String? id;

  final String message;

  final ShadNode? child;

  static const TooltipNodeLenses lenses = TooltipNodeLenses();

  static const String messagePointer = '/message';

  static const String childPointer = '/child';

  static const String idPointer = '/id';

  TooltipNodeCopyWith get copyWith => _TooltipNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TooltipNode &&
        this.id == other.id &&
        this.message == other.message &&
        this.child == other.child;
  }

  @override
  int get hashCode => Object.hashAll([id, message, child]);

  @override
  String toString() =>
      'TooltipNode(id: ${id}, message: ${message}, child: ${child})';

  static ZorphyBoundaryResult<TooltipNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<TooltipNode>(
        targetType: 'TooltipNode',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'message', 'child', 'id', 'kind'}.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_message = rawMap['message'];
    final String? _message = _boundaryAs<String>(
      raw_message,
      messagePointer,
      violations,
    );
    final Object? raw_child = rawMap['child'];
    ShadNode? _child;
    if (raw_child != null) {
      final map_child = _boundaryObject(raw_child, childPointer, violations);
      if (map_child != null) {
        ShadNode.fromWire(
          map_child,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _child = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, childPointer),
          ),
        );
      }
    }
    final Object? raw_id = rawMap['id'];
    String? _id;
    if (raw_id != null) {
      _id = _boundaryAs<String>(raw_id, idPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<TooltipNode>(
        targetType: 'TooltipNode',
        violations: violations,
      );
    }
    return BoundaryOk<TooltipNode>(
      TooltipNode.fromTrusted(message: _message!, child: _child, id: _id),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding TooltipNode',
      );
    }
    final map = <String, Object?>{'kind': 'tooltip_node'};
    map['message'] = this.message;
    final _child = this.child;
    if (_child != null) {
      map['child'] = _child.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id;
    }
    return map;
  }

  static ZorphyBoundaryResult<TooltipNode> fromJson(Map<String, dynamic> json) {
    return TooltipNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [TooltipNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<TooltipNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      messagePointer => ZorphyLens<TooltipNode, Object?>(
        path: messagePointer,
        get: (root) => root.message,
        set: (root, value) => root.copyWith(message: value as String),
      ),
      childPointer => ZorphyLens<TooltipNode, Object?>(
        path: childPointer,
        get: (root) => root.child,
        set: (root, value) => root.copyWith(child: value as ShadNode?),
      ),
      idPointer => ZorphyLens<TooltipNode, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class TooltipNodeCopyWith {
  TooltipNode call({String? id, String? message, ShadNode? child});
}

final class _TooltipNodeCopyWith implements TooltipNodeCopyWith {
  const _TooltipNodeCopyWith(this._value);

  final TooltipNode _value;

  @override
  TooltipNode call({
    Object? id = _sentinel,
    Object? message,
    Object? child = _sentinel,
  }) {
    _value;
    return TooltipNode.fromTrusted(
      id: _zorphyCopyWithIdentical(id, _sentinel) ? _value.id : id as String?,
      message: message == null ? _value.message : message as String,
      child: _zorphyCopyWithIdentical(child, _sentinel)
          ? _value.child
          : child as ShadNode?,
    );
  }
}

final class SheetNode extends ShadNode implements ZorphyValueBase {
  SheetNode.fromTrusted({
    this.id,
    this.side,
    this.title,
    this.description,
    this.open,
    required List<ShadNode> content,
    this.trigger,
    this.action,
  }) : content = List<ShadNode>.of(content);

  @override
  final String? id;

  final String? side;

  final String? title;

  final String? description;

  final bool? open;

  final List<ShadNode> content;

  final ShadNode? trigger;

  final ActionId? action;

  static const SheetNodeLenses lenses = SheetNodeLenses();

  static const String sidePointer = '/side';

  static const String titlePointer = '/title';

  static const String descriptionPointer = '/description';

  static const String openPointer = '/open';

  static const String contentPointer = '/content';

  static const String triggerPointer = '/trigger';

  static const String actionPointer = '/action';

  static const String idPointer = '/id';

  SheetNodeCopyWith get copyWith => _SheetNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SheetNode &&
        this.id == other.id &&
        this.side == other.side &&
        this.title == other.title &&
        this.description == other.description &&
        this.open == other.open &&
        ZorphyCollections.equals(this.content, other.content) &&
        this.trigger == other.trigger &&
        this.action == other.action;
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    side,
    title,
    description,
    open,
    ZorphyCollections.hash(content),
    trigger,
    action,
  ]);

  @override
  String toString() =>
      'SheetNode(id: ${id}, side: ${side}, title: ${title}, description: ${description}, open: ${open}, content: ${content}, trigger: ${trigger}, action: ${action})';

  static ZorphyBoundaryResult<SheetNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<SheetNode>(
        targetType: 'SheetNode',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{
          'side',
          'title',
          'description',
          'open',
          'content',
          'trigger',
          'action',
          'id',
          'kind',
        }.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_side = rawMap['side'];
    String? _side;
    if (raw_side != null) {
      _side = _boundaryAs<String>(raw_side, sidePointer, violations);
    }
    final Object? raw_title = rawMap['title'];
    String? _title;
    if (raw_title != null) {
      _title = _boundaryAs<String>(raw_title, titlePointer, violations);
    }
    final Object? raw_description = rawMap['description'];
    String? _description;
    if (raw_description != null) {
      _description = _boundaryAs<String>(
        raw_description,
        descriptionPointer,
        violations,
      );
    }
    final Object? raw_open = rawMap['open'];
    bool? _open;
    if (raw_open != null) {
      _open = _boundaryAs<bool>(raw_open, openPointer, violations);
    }
    final Object? raw_content = rawMap['content'];
    List<ShadNode>? _content;
    final list_content = _boundaryList(raw_content, contentPointer, violations);
    if (list_content != null) {
      final decoded_content = <ShadNode>[];
      for (var i = 0; i < list_content.length; i++) {
        final path_content = contentPointer + '[$i]';
        final element_content = _boundaryObject(
          list_content[i],
          path_content,
          violations,
        );
        if (element_content != null) {
          ShadNode.fromWire(
            element_content,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_content.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_content),
            ),
          );
        }
      }
      _content = decoded_content;
    }
    final Object? raw_trigger = rawMap['trigger'];
    ShadNode? _trigger;
    if (raw_trigger != null) {
      final map_trigger = _boundaryObject(
        raw_trigger,
        triggerPointer,
        violations,
      );
      if (map_trigger != null) {
        ShadNode.fromWire(
          map_trigger,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _trigger = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, triggerPointer),
          ),
        );
      }
    }
    final Object? raw_action = rawMap['action'];
    ActionId? _action;
    if (raw_action != null) {
      _action = _boundaryAs<ActionId>(raw_action, actionPointer, violations);
    }
    final Object? raw_id = rawMap['id'];
    String? _id;
    if (raw_id != null) {
      _id = _boundaryAs<String>(raw_id, idPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SheetNode>(
        targetType: 'SheetNode',
        violations: violations,
      );
    }
    return BoundaryOk<SheetNode>(
      SheetNode.fromTrusted(
        side: _side,
        title: _title,
        description: _description,
        open: _open,
        content: _content!,
        trigger: _trigger,
        action: _action,
        id: _id,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SheetNode',
      );
    }
    final map = <String, Object?>{'kind': 'sheet_node'};
    final _side = this.side;
    if (_side != null) {
      map['side'] = _side;
    }
    final _title = this.title;
    if (_title != null) {
      map['title'] = _title;
    }
    final _description = this.description;
    if (_description != null) {
      map['description'] = _description;
    }
    final _open = this.open;
    if (_open != null) {
      map['open'] = _open;
    }
    map['content'] = this.content
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    final _trigger = this.trigger;
    if (_trigger != null) {
      map['trigger'] = _trigger.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _action = this.action;
    if (_action != null) {
      map['action'] = _action;
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id;
    }
    return map;
  }

  static ZorphyBoundaryResult<SheetNode> fromJson(Map<String, dynamic> json) {
    return SheetNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SheetNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SheetNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      sidePointer => ZorphyLens<SheetNode, Object?>(
        path: sidePointer,
        get: (root) => root.side,
        set: (root, value) => root.copyWith(side: value as String?),
      ),
      titlePointer => ZorphyLens<SheetNode, Object?>(
        path: titlePointer,
        get: (root) => root.title,
        set: (root, value) => root.copyWith(title: value as String?),
      ),
      descriptionPointer => ZorphyLens<SheetNode, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) => root.copyWith(description: value as String?),
      ),
      openPointer => ZorphyLens<SheetNode, Object?>(
        path: openPointer,
        get: (root) => root.open,
        set: (root, value) => root.copyWith(open: value as bool?),
      ),
      contentPointer => ZorphyLens<SheetNode, Object?>(
        path: contentPointer,
        get: (root) => root.content,
        set: (root, value) => root.copyWith(content: value as List<ShadNode>),
      ),
      triggerPointer => ZorphyLens<SheetNode, Object?>(
        path: triggerPointer,
        get: (root) => root.trigger,
        set: (root, value) => root.copyWith(trigger: value as ShadNode?),
      ),
      actionPointer => ZorphyLens<SheetNode, Object?>(
        path: actionPointer,
        get: (root) => root.action,
        set: (root, value) => root.copyWith(action: value as ActionId?),
      ),
      idPointer => ZorphyLens<SheetNode, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class SheetNodeCopyWith {
  SheetNode call({
    String? id,
    String? side,
    String? title,
    String? description,
    bool? open,
    List<ShadNode>? content,
    ShadNode? trigger,
    ActionId? action,
  });
}

final class _SheetNodeCopyWith implements SheetNodeCopyWith {
  const _SheetNodeCopyWith(this._value);

  final SheetNode _value;

  @override
  SheetNode call({
    Object? id = _sentinel,
    Object? side = _sentinel,
    Object? title = _sentinel,
    Object? description = _sentinel,
    Object? open = _sentinel,
    Object? content,
    Object? trigger = _sentinel,
    Object? action = _sentinel,
  }) {
    _value;
    return SheetNode.fromTrusted(
      id: _zorphyCopyWithIdentical(id, _sentinel) ? _value.id : id as String?,
      side: _zorphyCopyWithIdentical(side, _sentinel)
          ? _value.side
          : side as String?,
      title: _zorphyCopyWithIdentical(title, _sentinel)
          ? _value.title
          : title as String?,
      description: _zorphyCopyWithIdentical(description, _sentinel)
          ? _value.description
          : description as String?,
      open: _zorphyCopyWithIdentical(open, _sentinel)
          ? _value.open
          : open as bool?,
      content: content == null ? _value.content : content as List<ShadNode>,
      trigger: _zorphyCopyWithIdentical(trigger, _sentinel)
          ? _value.trigger
          : trigger as ShadNode?,
      action: _zorphyCopyWithIdentical(action, _sentinel)
          ? _value.action
          : action as ActionId?,
    );
  }
}

final class DialogNode extends ShadNode implements ZorphyValueBase {
  DialogNode.fromTrusted({
    this.id,
    this.title,
    this.description,
    this.open,
    required List<ButtonNode> actions,
    required List<ShadNode> content,
    this.trigger,
    this.action,
  }) : actions = List<ButtonNode>.of(actions),
       content = List<ShadNode>.of(content);

  @override
  final String? id;

  final String? title;

  final String? description;

  final bool? open;

  final List<ButtonNode> actions;

  final List<ShadNode> content;

  final ShadNode? trigger;

  final ActionId? action;

  static const DialogNodeLenses lenses = DialogNodeLenses();

  static const String titlePointer = '/title';

  static const String descriptionPointer = '/description';

  static const String openPointer = '/open';

  static const String actionsPointer = '/actions';

  static const String contentPointer = '/content';

  static const String triggerPointer = '/trigger';

  static const String actionPointer = '/action';

  static const String idPointer = '/id';

  DialogNodeCopyWith get copyWith => _DialogNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DialogNode &&
        this.id == other.id &&
        this.title == other.title &&
        this.description == other.description &&
        this.open == other.open &&
        ZorphyCollections.equals(this.actions, other.actions) &&
        ZorphyCollections.equals(this.content, other.content) &&
        this.trigger == other.trigger &&
        this.action == other.action;
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    title,
    description,
    open,
    ZorphyCollections.hash(actions),
    ZorphyCollections.hash(content),
    trigger,
    action,
  ]);

  @override
  String toString() =>
      'DialogNode(id: ${id}, title: ${title}, description: ${description}, open: ${open}, actions: ${actions}, content: ${content}, trigger: ${trigger}, action: ${action})';

  static ZorphyBoundaryResult<DialogNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<DialogNode>(
        targetType: 'DialogNode',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{
          'title',
          'description',
          'open',
          'actions',
          'content',
          'trigger',
          'action',
          'id',
          'kind',
        }.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_title = rawMap['title'];
    String? _title;
    if (raw_title != null) {
      _title = _boundaryAs<String>(raw_title, titlePointer, violations);
    }
    final Object? raw_description = rawMap['description'];
    String? _description;
    if (raw_description != null) {
      _description = _boundaryAs<String>(
        raw_description,
        descriptionPointer,
        violations,
      );
    }
    final Object? raw_open = rawMap['open'];
    bool? _open;
    if (raw_open != null) {
      _open = _boundaryAs<bool>(raw_open, openPointer, violations);
    }
    final Object? raw_actions = rawMap['actions'];
    List<ButtonNode>? _actions;
    final list_actions = _boundaryList(raw_actions, actionsPointer, violations);
    if (list_actions != null) {
      final decoded_actions = <ButtonNode>[];
      for (var i = 0; i < list_actions.length; i++) {
        final path_actions = actionsPointer + '[$i]';
        final element_actions = _boundaryObject(
          list_actions[i],
          path_actions,
          violations,
        );
        if (element_actions != null) {
          ButtonNode.fromWire(
            element_actions,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_actions.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_actions),
            ),
          );
        }
      }
      _actions = decoded_actions;
    }
    final Object? raw_content = rawMap['content'];
    List<ShadNode>? _content;
    final list_content = _boundaryList(raw_content, contentPointer, violations);
    if (list_content != null) {
      final decoded_content = <ShadNode>[];
      for (var i = 0; i < list_content.length; i++) {
        final path_content = contentPointer + '[$i]';
        final element_content = _boundaryObject(
          list_content[i],
          path_content,
          violations,
        );
        if (element_content != null) {
          ShadNode.fromWire(
            element_content,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_content.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_content),
            ),
          );
        }
      }
      _content = decoded_content;
    }
    final Object? raw_trigger = rawMap['trigger'];
    ShadNode? _trigger;
    if (raw_trigger != null) {
      final map_trigger = _boundaryObject(
        raw_trigger,
        triggerPointer,
        violations,
      );
      if (map_trigger != null) {
        ShadNode.fromWire(
          map_trigger,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _trigger = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, triggerPointer),
          ),
        );
      }
    }
    final Object? raw_action = rawMap['action'];
    ActionId? _action;
    if (raw_action != null) {
      _action = _boundaryAs<ActionId>(raw_action, actionPointer, violations);
    }
    final Object? raw_id = rawMap['id'];
    String? _id;
    if (raw_id != null) {
      _id = _boundaryAs<String>(raw_id, idPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<DialogNode>(
        targetType: 'DialogNode',
        violations: violations,
      );
    }
    return BoundaryOk<DialogNode>(
      DialogNode.fromTrusted(
        title: _title,
        description: _description,
        open: _open,
        actions: _actions!,
        content: _content!,
        trigger: _trigger,
        action: _action,
        id: _id,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding DialogNode',
      );
    }
    final map = <String, Object?>{'kind': 'dialog_node'};
    final _title = this.title;
    if (_title != null) {
      map['title'] = _title;
    }
    final _description = this.description;
    if (_description != null) {
      map['description'] = _description;
    }
    final _open = this.open;
    if (_open != null) {
      map['open'] = _open;
    }
    map['actions'] = this.actions
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['content'] = this.content
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    final _trigger = this.trigger;
    if (_trigger != null) {
      map['trigger'] = _trigger.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _action = this.action;
    if (_action != null) {
      map['action'] = _action;
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id;
    }
    return map;
  }

  static ZorphyBoundaryResult<DialogNode> fromJson(Map<String, dynamic> json) {
    return DialogNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [DialogNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<DialogNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      titlePointer => ZorphyLens<DialogNode, Object?>(
        path: titlePointer,
        get: (root) => root.title,
        set: (root, value) => root.copyWith(title: value as String?),
      ),
      descriptionPointer => ZorphyLens<DialogNode, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) => root.copyWith(description: value as String?),
      ),
      openPointer => ZorphyLens<DialogNode, Object?>(
        path: openPointer,
        get: (root) => root.open,
        set: (root, value) => root.copyWith(open: value as bool?),
      ),
      actionsPointer => ZorphyLens<DialogNode, Object?>(
        path: actionsPointer,
        get: (root) => root.actions,
        set: (root, value) => root.copyWith(actions: value as List<ButtonNode>),
      ),
      contentPointer => ZorphyLens<DialogNode, Object?>(
        path: contentPointer,
        get: (root) => root.content,
        set: (root, value) => root.copyWith(content: value as List<ShadNode>),
      ),
      triggerPointer => ZorphyLens<DialogNode, Object?>(
        path: triggerPointer,
        get: (root) => root.trigger,
        set: (root, value) => root.copyWith(trigger: value as ShadNode?),
      ),
      actionPointer => ZorphyLens<DialogNode, Object?>(
        path: actionPointer,
        get: (root) => root.action,
        set: (root, value) => root.copyWith(action: value as ActionId?),
      ),
      idPointer => ZorphyLens<DialogNode, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class DialogNodeCopyWith {
  DialogNode call({
    String? id,
    String? title,
    String? description,
    bool? open,
    List<ButtonNode>? actions,
    List<ShadNode>? content,
    ShadNode? trigger,
    ActionId? action,
  });
}

final class _DialogNodeCopyWith implements DialogNodeCopyWith {
  const _DialogNodeCopyWith(this._value);

  final DialogNode _value;

  @override
  DialogNode call({
    Object? id = _sentinel,
    Object? title = _sentinel,
    Object? description = _sentinel,
    Object? open = _sentinel,
    Object? actions,
    Object? content,
    Object? trigger = _sentinel,
    Object? action = _sentinel,
  }) {
    _value;
    return DialogNode.fromTrusted(
      id: _zorphyCopyWithIdentical(id, _sentinel) ? _value.id : id as String?,
      title: _zorphyCopyWithIdentical(title, _sentinel)
          ? _value.title
          : title as String?,
      description: _zorphyCopyWithIdentical(description, _sentinel)
          ? _value.description
          : description as String?,
      open: _zorphyCopyWithIdentical(open, _sentinel)
          ? _value.open
          : open as bool?,
      actions: actions == null ? _value.actions : actions as List<ButtonNode>,
      content: content == null ? _value.content : content as List<ShadNode>,
      trigger: _zorphyCopyWithIdentical(trigger, _sentinel)
          ? _value.trigger
          : trigger as ShadNode?,
      action: _zorphyCopyWithIdentical(action, _sentinel)
          ? _value.action
          : action as ActionId?,
    );
  }
}

final class PopoverNode extends ShadNode implements ZorphyValueBase {
  PopoverNode.fromTrusted({
    this.id,
    this.open,
    required List<ShadNode> content,
    this.trigger,
    this.action,
  }) : content = List<ShadNode>.of(content);

  @override
  final String? id;

  final bool? open;

  final List<ShadNode> content;

  final ShadNode? trigger;

  final ActionId? action;

  static const PopoverNodeLenses lenses = PopoverNodeLenses();

  static const String openPointer = '/open';

  static const String contentPointer = '/content';

  static const String triggerPointer = '/trigger';

  static const String actionPointer = '/action';

  static const String idPointer = '/id';

  PopoverNodeCopyWith get copyWith => _PopoverNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PopoverNode &&
        this.id == other.id &&
        this.open == other.open &&
        ZorphyCollections.equals(this.content, other.content) &&
        this.trigger == other.trigger &&
        this.action == other.action;
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    open,
    ZorphyCollections.hash(content),
    trigger,
    action,
  ]);

  @override
  String toString() =>
      'PopoverNode(id: ${id}, open: ${open}, content: ${content}, trigger: ${trigger}, action: ${action})';

  static ZorphyBoundaryResult<PopoverNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<PopoverNode>(
        targetType: 'PopoverNode',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{
          'open',
          'content',
          'trigger',
          'action',
          'id',
          'kind',
        }.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_open = rawMap['open'];
    bool? _open;
    if (raw_open != null) {
      _open = _boundaryAs<bool>(raw_open, openPointer, violations);
    }
    final Object? raw_content = rawMap['content'];
    List<ShadNode>? _content;
    final list_content = _boundaryList(raw_content, contentPointer, violations);
    if (list_content != null) {
      final decoded_content = <ShadNode>[];
      for (var i = 0; i < list_content.length; i++) {
        final path_content = contentPointer + '[$i]';
        final element_content = _boundaryObject(
          list_content[i],
          path_content,
          violations,
        );
        if (element_content != null) {
          ShadNode.fromWire(
            element_content,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_content.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_content),
            ),
          );
        }
      }
      _content = decoded_content;
    }
    final Object? raw_trigger = rawMap['trigger'];
    ShadNode? _trigger;
    if (raw_trigger != null) {
      final map_trigger = _boundaryObject(
        raw_trigger,
        triggerPointer,
        violations,
      );
      if (map_trigger != null) {
        ShadNode.fromWire(
          map_trigger,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _trigger = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, triggerPointer),
          ),
        );
      }
    }
    final Object? raw_action = rawMap['action'];
    ActionId? _action;
    if (raw_action != null) {
      _action = _boundaryAs<ActionId>(raw_action, actionPointer, violations);
    }
    final Object? raw_id = rawMap['id'];
    String? _id;
    if (raw_id != null) {
      _id = _boundaryAs<String>(raw_id, idPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<PopoverNode>(
        targetType: 'PopoverNode',
        violations: violations,
      );
    }
    return BoundaryOk<PopoverNode>(
      PopoverNode.fromTrusted(
        open: _open,
        content: _content!,
        trigger: _trigger,
        action: _action,
        id: _id,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding PopoverNode',
      );
    }
    final map = <String, Object?>{'kind': 'popover_node'};
    final _open = this.open;
    if (_open != null) {
      map['open'] = _open;
    }
    map['content'] = this.content
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    final _trigger = this.trigger;
    if (_trigger != null) {
      map['trigger'] = _trigger.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _action = this.action;
    if (_action != null) {
      map['action'] = _action;
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id;
    }
    return map;
  }

  static ZorphyBoundaryResult<PopoverNode> fromJson(Map<String, dynamic> json) {
    return PopoverNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [PopoverNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<PopoverNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      openPointer => ZorphyLens<PopoverNode, Object?>(
        path: openPointer,
        get: (root) => root.open,
        set: (root, value) => root.copyWith(open: value as bool?),
      ),
      contentPointer => ZorphyLens<PopoverNode, Object?>(
        path: contentPointer,
        get: (root) => root.content,
        set: (root, value) => root.copyWith(content: value as List<ShadNode>),
      ),
      triggerPointer => ZorphyLens<PopoverNode, Object?>(
        path: triggerPointer,
        get: (root) => root.trigger,
        set: (root, value) => root.copyWith(trigger: value as ShadNode?),
      ),
      actionPointer => ZorphyLens<PopoverNode, Object?>(
        path: actionPointer,
        get: (root) => root.action,
        set: (root, value) => root.copyWith(action: value as ActionId?),
      ),
      idPointer => ZorphyLens<PopoverNode, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class PopoverNodeCopyWith {
  PopoverNode call({
    String? id,
    bool? open,
    List<ShadNode>? content,
    ShadNode? trigger,
    ActionId? action,
  });
}

final class _PopoverNodeCopyWith implements PopoverNodeCopyWith {
  const _PopoverNodeCopyWith(this._value);

  final PopoverNode _value;

  @override
  PopoverNode call({
    Object? id = _sentinel,
    Object? open = _sentinel,
    Object? content,
    Object? trigger = _sentinel,
    Object? action = _sentinel,
  }) {
    _value;
    return PopoverNode.fromTrusted(
      id: _zorphyCopyWithIdentical(id, _sentinel) ? _value.id : id as String?,
      open: _zorphyCopyWithIdentical(open, _sentinel)
          ? _value.open
          : open as bool?,
      content: content == null ? _value.content : content as List<ShadNode>,
      trigger: _zorphyCopyWithIdentical(trigger, _sentinel)
          ? _value.trigger
          : trigger as ShadNode?,
      action: _zorphyCopyWithIdentical(action, _sentinel)
          ? _value.action
          : action as ActionId?,
    );
  }
}

final class ToastNode extends ShadNode implements ZorphyValueBase {
  const ToastNode.fromTrusted({
    this.id,
    required this.title,
    this.description,
    this.variant,
    this.action,
  });

  @override
  final String? id;

  final String title;

  final String? description;

  final String? variant;

  final ActionId? action;

  static const ToastNodeLenses lenses = ToastNodeLenses();

  static const String titlePointer = '/title';

  static const String descriptionPointer = '/description';

  static const String variantPointer = '/variant';

  static const String actionPointer = '/action';

  static const String idPointer = '/id';

  ToastNodeCopyWith get copyWith => _ToastNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ToastNode &&
        this.id == other.id &&
        this.title == other.title &&
        this.description == other.description &&
        this.variant == other.variant &&
        this.action == other.action;
  }

  @override
  int get hashCode => Object.hashAll([id, title, description, variant, action]);

  @override
  String toString() =>
      'ToastNode(id: ${id}, title: ${title}, description: ${description}, variant: ${variant}, action: ${action})';

  static ZorphyBoundaryResult<ToastNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<ToastNode>(
        targetType: 'ToastNode',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{
          'title',
          'description',
          'variant',
          'action',
          'id',
          'kind',
        }.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_title = rawMap['title'];
    final String? _title = _boundaryAs<String>(
      raw_title,
      titlePointer,
      violations,
    );
    final Object? raw_description = rawMap['description'];
    String? _description;
    if (raw_description != null) {
      _description = _boundaryAs<String>(
        raw_description,
        descriptionPointer,
        violations,
      );
    }
    final Object? raw_variant = rawMap['variant'];
    String? _variant;
    if (raw_variant != null) {
      _variant = _boundaryAs<String>(raw_variant, variantPointer, violations);
    }
    final Object? raw_action = rawMap['action'];
    ActionId? _action;
    if (raw_action != null) {
      _action = _boundaryAs<ActionId>(raw_action, actionPointer, violations);
    }
    final Object? raw_id = rawMap['id'];
    String? _id;
    if (raw_id != null) {
      _id = _boundaryAs<String>(raw_id, idPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ToastNode>(
        targetType: 'ToastNode',
        violations: violations,
      );
    }
    return BoundaryOk<ToastNode>(
      ToastNode.fromTrusted(
        title: _title!,
        description: _description,
        variant: _variant,
        action: _action,
        id: _id,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ToastNode',
      );
    }
    final map = <String, Object?>{'kind': 'toast_node'};
    map['title'] = this.title;
    final _description = this.description;
    if (_description != null) {
      map['description'] = _description;
    }
    final _variant = this.variant;
    if (_variant != null) {
      map['variant'] = _variant;
    }
    final _action = this.action;
    if (_action != null) {
      map['action'] = _action;
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id;
    }
    return map;
  }

  static ZorphyBoundaryResult<ToastNode> fromJson(Map<String, dynamic> json) {
    return ToastNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ToastNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ToastNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      titlePointer => ZorphyLens<ToastNode, Object?>(
        path: titlePointer,
        get: (root) => root.title,
        set: (root, value) => root.copyWith(title: value as String),
      ),
      descriptionPointer => ZorphyLens<ToastNode, Object?>(
        path: descriptionPointer,
        get: (root) => root.description,
        set: (root, value) => root.copyWith(description: value as String?),
      ),
      variantPointer => ZorphyLens<ToastNode, Object?>(
        path: variantPointer,
        get: (root) => root.variant,
        set: (root, value) => root.copyWith(variant: value as String?),
      ),
      actionPointer => ZorphyLens<ToastNode, Object?>(
        path: actionPointer,
        get: (root) => root.action,
        set: (root, value) => root.copyWith(action: value as ActionId?),
      ),
      idPointer => ZorphyLens<ToastNode, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class ToastNodeCopyWith {
  ToastNode call({
    String? id,
    String? title,
    String? description,
    String? variant,
    ActionId? action,
  });
}

final class _ToastNodeCopyWith implements ToastNodeCopyWith {
  const _ToastNodeCopyWith(this._value);

  final ToastNode _value;

  @override
  ToastNode call({
    Object? id = _sentinel,
    Object? title,
    Object? description = _sentinel,
    Object? variant = _sentinel,
    Object? action = _sentinel,
  }) {
    _value;
    return ToastNode.fromTrusted(
      id: _zorphyCopyWithIdentical(id, _sentinel) ? _value.id : id as String?,
      title: title == null ? _value.title : title as String,
      description: _zorphyCopyWithIdentical(description, _sentinel)
          ? _value.description
          : description as String?,
      variant: _zorphyCopyWithIdentical(variant, _sentinel)
          ? _value.variant
          : variant as String?,
      action: _zorphyCopyWithIdentical(action, _sentinel)
          ? _value.action
          : action as ActionId?,
    );
  }
}

final class RowNode extends ShadNode implements ZorphyValueBase {
  RowNode.fromTrusted({
    this.id,
    required List<ShadNode> children,
    this.mainAxisAlignment,
    this.crossAxisAlignment,
    this.gap,
  }) : children = List<ShadNode>.of(children);

  @override
  final String? id;

  final List<ShadNode> children;

  final String? mainAxisAlignment;

  final String? crossAxisAlignment;

  final double? gap;

  static const RowNodeLenses lenses = RowNodeLenses();

  static const String childrenPointer = '/children';

  static const String mainAxisAlignmentPointer = '/mainAxisAlignment';

  static const String crossAxisAlignmentPointer = '/crossAxisAlignment';

  static const String gapPointer = '/gap';

  static const String idPointer = '/id';

  RowNodeCopyWith get copyWith => _RowNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RowNode &&
        this.id == other.id &&
        ZorphyCollections.equals(this.children, other.children) &&
        this.mainAxisAlignment == other.mainAxisAlignment &&
        this.crossAxisAlignment == other.crossAxisAlignment &&
        this.gap == other.gap;
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    ZorphyCollections.hash(children),
    mainAxisAlignment,
    crossAxisAlignment,
    gap,
  ]);

  @override
  String toString() =>
      'RowNode(id: ${id}, children: ${children}, mainAxisAlignment: ${mainAxisAlignment}, crossAxisAlignment: ${crossAxisAlignment}, gap: ${gap})';

  static ZorphyBoundaryResult<RowNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<RowNode>(
        targetType: 'RowNode',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{
          'children',
          'mainAxisAlignment',
          'crossAxisAlignment',
          'gap',
          'id',
          'kind',
        }.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_children = rawMap['children'];
    List<ShadNode>? _children;
    final list_children = _boundaryList(
      raw_children,
      childrenPointer,
      violations,
    );
    if (list_children != null) {
      final decoded_children = <ShadNode>[];
      for (var i = 0; i < list_children.length; i++) {
        final path_children = childrenPointer + '[$i]';
        final element_children = _boundaryObject(
          list_children[i],
          path_children,
          violations,
        );
        if (element_children != null) {
          ShadNode.fromWire(
            element_children,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_children.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_children),
            ),
          );
        }
      }
      _children = decoded_children;
    }
    final Object? raw_mainAxisAlignment = rawMap['mainAxisAlignment'];
    String? _mainAxisAlignment;
    if (raw_mainAxisAlignment != null) {
      _mainAxisAlignment = _boundaryAs<String>(
        raw_mainAxisAlignment,
        mainAxisAlignmentPointer,
        violations,
      );
    }
    final Object? raw_crossAxisAlignment = rawMap['crossAxisAlignment'];
    String? _crossAxisAlignment;
    if (raw_crossAxisAlignment != null) {
      _crossAxisAlignment = _boundaryAs<String>(
        raw_crossAxisAlignment,
        crossAxisAlignmentPointer,
        violations,
      );
    }
    final Object? raw_gap = rawMap['gap'];
    double? _gap;
    if (raw_gap != null) {
      _gap = _boundaryDouble(raw_gap, gapPointer, violations);
    }
    final Object? raw_id = rawMap['id'];
    String? _id;
    if (raw_id != null) {
      _id = _boundaryAs<String>(raw_id, idPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<RowNode>(
        targetType: 'RowNode',
        violations: violations,
      );
    }
    return BoundaryOk<RowNode>(
      RowNode.fromTrusted(
        children: _children!,
        mainAxisAlignment: _mainAxisAlignment,
        crossAxisAlignment: _crossAxisAlignment,
        gap: _gap,
        id: _id,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding RowNode',
      );
    }
    final map = <String, Object?>{'kind': 'row_node'};
    map['children'] = this.children
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    final _mainAxisAlignment = this.mainAxisAlignment;
    if (_mainAxisAlignment != null) {
      map['mainAxisAlignment'] = _mainAxisAlignment;
    }
    final _crossAxisAlignment = this.crossAxisAlignment;
    if (_crossAxisAlignment != null) {
      map['crossAxisAlignment'] = _crossAxisAlignment;
    }
    final _gap = this.gap;
    if (_gap != null) {
      map['gap'] = _gap;
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id;
    }
    return map;
  }

  static ZorphyBoundaryResult<RowNode> fromJson(Map<String, dynamic> json) {
    return RowNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RowNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<RowNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      childrenPointer => ZorphyLens<RowNode, Object?>(
        path: childrenPointer,
        get: (root) => root.children,
        set: (root, value) => root.copyWith(children: value as List<ShadNode>),
      ),
      mainAxisAlignmentPointer => ZorphyLens<RowNode, Object?>(
        path: mainAxisAlignmentPointer,
        get: (root) => root.mainAxisAlignment,
        set: (root, value) =>
            root.copyWith(mainAxisAlignment: value as String?),
      ),
      crossAxisAlignmentPointer => ZorphyLens<RowNode, Object?>(
        path: crossAxisAlignmentPointer,
        get: (root) => root.crossAxisAlignment,
        set: (root, value) =>
            root.copyWith(crossAxisAlignment: value as String?),
      ),
      gapPointer => ZorphyLens<RowNode, Object?>(
        path: gapPointer,
        get: (root) => root.gap,
        set: (root, value) => root.copyWith(gap: value as double?),
      ),
      idPointer => ZorphyLens<RowNode, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class RowNodeCopyWith {
  RowNode call({
    String? id,
    List<ShadNode>? children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
  });
}

final class _RowNodeCopyWith implements RowNodeCopyWith {
  const _RowNodeCopyWith(this._value);

  final RowNode _value;

  @override
  RowNode call({
    Object? id = _sentinel,
    Object? children,
    Object? mainAxisAlignment = _sentinel,
    Object? crossAxisAlignment = _sentinel,
    Object? gap = _sentinel,
  }) {
    _value;
    return RowNode.fromTrusted(
      id: _zorphyCopyWithIdentical(id, _sentinel) ? _value.id : id as String?,
      children: children == null ? _value.children : children as List<ShadNode>,
      mainAxisAlignment: _zorphyCopyWithIdentical(mainAxisAlignment, _sentinel)
          ? _value.mainAxisAlignment
          : mainAxisAlignment as String?,
      crossAxisAlignment:
          _zorphyCopyWithIdentical(crossAxisAlignment, _sentinel)
          ? _value.crossAxisAlignment
          : crossAxisAlignment as String?,
      gap: _zorphyCopyWithIdentical(gap, _sentinel)
          ? _value.gap
          : gap as double?,
    );
  }
}

final class ColumnNode extends ShadNode implements ZorphyValueBase {
  ColumnNode.fromTrusted({
    this.id,
    required List<ShadNode> children,
    this.mainAxisAlignment,
    this.crossAxisAlignment,
    this.gap,
  }) : children = List<ShadNode>.of(children);

  @override
  final String? id;

  final List<ShadNode> children;

  final String? mainAxisAlignment;

  final String? crossAxisAlignment;

  final double? gap;

  static const ColumnNodeLenses lenses = ColumnNodeLenses();

  static const String childrenPointer = '/children';

  static const String mainAxisAlignmentPointer = '/mainAxisAlignment';

  static const String crossAxisAlignmentPointer = '/crossAxisAlignment';

  static const String gapPointer = '/gap';

  static const String idPointer = '/id';

  ColumnNodeCopyWith get copyWith => _ColumnNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ColumnNode &&
        this.id == other.id &&
        ZorphyCollections.equals(this.children, other.children) &&
        this.mainAxisAlignment == other.mainAxisAlignment &&
        this.crossAxisAlignment == other.crossAxisAlignment &&
        this.gap == other.gap;
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    ZorphyCollections.hash(children),
    mainAxisAlignment,
    crossAxisAlignment,
    gap,
  ]);

  @override
  String toString() =>
      'ColumnNode(id: ${id}, children: ${children}, mainAxisAlignment: ${mainAxisAlignment}, crossAxisAlignment: ${crossAxisAlignment}, gap: ${gap})';

  static ZorphyBoundaryResult<ColumnNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<ColumnNode>(
        targetType: 'ColumnNode',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{
          'children',
          'mainAxisAlignment',
          'crossAxisAlignment',
          'gap',
          'id',
          'kind',
        }.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_children = rawMap['children'];
    List<ShadNode>? _children;
    final list_children = _boundaryList(
      raw_children,
      childrenPointer,
      violations,
    );
    if (list_children != null) {
      final decoded_children = <ShadNode>[];
      for (var i = 0; i < list_children.length; i++) {
        final path_children = childrenPointer + '[$i]';
        final element_children = _boundaryObject(
          list_children[i],
          path_children,
          violations,
        );
        if (element_children != null) {
          ShadNode.fromWire(
            element_children,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_children.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_children),
            ),
          );
        }
      }
      _children = decoded_children;
    }
    final Object? raw_mainAxisAlignment = rawMap['mainAxisAlignment'];
    String? _mainAxisAlignment;
    if (raw_mainAxisAlignment != null) {
      _mainAxisAlignment = _boundaryAs<String>(
        raw_mainAxisAlignment,
        mainAxisAlignmentPointer,
        violations,
      );
    }
    final Object? raw_crossAxisAlignment = rawMap['crossAxisAlignment'];
    String? _crossAxisAlignment;
    if (raw_crossAxisAlignment != null) {
      _crossAxisAlignment = _boundaryAs<String>(
        raw_crossAxisAlignment,
        crossAxisAlignmentPointer,
        violations,
      );
    }
    final Object? raw_gap = rawMap['gap'];
    double? _gap;
    if (raw_gap != null) {
      _gap = _boundaryDouble(raw_gap, gapPointer, violations);
    }
    final Object? raw_id = rawMap['id'];
    String? _id;
    if (raw_id != null) {
      _id = _boundaryAs<String>(raw_id, idPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ColumnNode>(
        targetType: 'ColumnNode',
        violations: violations,
      );
    }
    return BoundaryOk<ColumnNode>(
      ColumnNode.fromTrusted(
        children: _children!,
        mainAxisAlignment: _mainAxisAlignment,
        crossAxisAlignment: _crossAxisAlignment,
        gap: _gap,
        id: _id,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ColumnNode',
      );
    }
    final map = <String, Object?>{'kind': 'column_node'};
    map['children'] = this.children
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    final _mainAxisAlignment = this.mainAxisAlignment;
    if (_mainAxisAlignment != null) {
      map['mainAxisAlignment'] = _mainAxisAlignment;
    }
    final _crossAxisAlignment = this.crossAxisAlignment;
    if (_crossAxisAlignment != null) {
      map['crossAxisAlignment'] = _crossAxisAlignment;
    }
    final _gap = this.gap;
    if (_gap != null) {
      map['gap'] = _gap;
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id;
    }
    return map;
  }

  static ZorphyBoundaryResult<ColumnNode> fromJson(Map<String, dynamic> json) {
    return ColumnNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ColumnNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ColumnNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      childrenPointer => ZorphyLens<ColumnNode, Object?>(
        path: childrenPointer,
        get: (root) => root.children,
        set: (root, value) => root.copyWith(children: value as List<ShadNode>),
      ),
      mainAxisAlignmentPointer => ZorphyLens<ColumnNode, Object?>(
        path: mainAxisAlignmentPointer,
        get: (root) => root.mainAxisAlignment,
        set: (root, value) =>
            root.copyWith(mainAxisAlignment: value as String?),
      ),
      crossAxisAlignmentPointer => ZorphyLens<ColumnNode, Object?>(
        path: crossAxisAlignmentPointer,
        get: (root) => root.crossAxisAlignment,
        set: (root, value) =>
            root.copyWith(crossAxisAlignment: value as String?),
      ),
      gapPointer => ZorphyLens<ColumnNode, Object?>(
        path: gapPointer,
        get: (root) => root.gap,
        set: (root, value) => root.copyWith(gap: value as double?),
      ),
      idPointer => ZorphyLens<ColumnNode, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class ColumnNodeCopyWith {
  ColumnNode call({
    String? id,
    List<ShadNode>? children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
  });
}

final class _ColumnNodeCopyWith implements ColumnNodeCopyWith {
  const _ColumnNodeCopyWith(this._value);

  final ColumnNode _value;

  @override
  ColumnNode call({
    Object? id = _sentinel,
    Object? children,
    Object? mainAxisAlignment = _sentinel,
    Object? crossAxisAlignment = _sentinel,
    Object? gap = _sentinel,
  }) {
    _value;
    return ColumnNode.fromTrusted(
      id: _zorphyCopyWithIdentical(id, _sentinel) ? _value.id : id as String?,
      children: children == null ? _value.children : children as List<ShadNode>,
      mainAxisAlignment: _zorphyCopyWithIdentical(mainAxisAlignment, _sentinel)
          ? _value.mainAxisAlignment
          : mainAxisAlignment as String?,
      crossAxisAlignment:
          _zorphyCopyWithIdentical(crossAxisAlignment, _sentinel)
          ? _value.crossAxisAlignment
          : crossAxisAlignment as String?,
      gap: _zorphyCopyWithIdentical(gap, _sentinel)
          ? _value.gap
          : gap as double?,
    );
  }
}

final class StackNode extends ShadNode implements ZorphyValueBase {
  StackNode.fromTrusted({
    this.id,
    required List<ShadNode> children,
    this.alignment,
  }) : children = List<ShadNode>.of(children);

  @override
  final String? id;

  final List<ShadNode> children;

  final String? alignment;

  static const StackNodeLenses lenses = StackNodeLenses();

  static const String childrenPointer = '/children';

  static const String alignmentPointer = '/alignment';

  static const String idPointer = '/id';

  StackNodeCopyWith get copyWith => _StackNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StackNode &&
        this.id == other.id &&
        ZorphyCollections.equals(this.children, other.children) &&
        this.alignment == other.alignment;
  }

  @override
  int get hashCode =>
      Object.hashAll([id, ZorphyCollections.hash(children), alignment]);

  @override
  String toString() =>
      'StackNode(id: ${id}, children: ${children}, alignment: ${alignment})';

  static ZorphyBoundaryResult<StackNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<StackNode>(
        targetType: 'StackNode',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'children', 'alignment', 'id', 'kind'}.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_children = rawMap['children'];
    List<ShadNode>? _children;
    final list_children = _boundaryList(
      raw_children,
      childrenPointer,
      violations,
    );
    if (list_children != null) {
      final decoded_children = <ShadNode>[];
      for (var i = 0; i < list_children.length; i++) {
        final path_children = childrenPointer + '[$i]';
        final element_children = _boundaryObject(
          list_children[i],
          path_children,
          violations,
        );
        if (element_children != null) {
          ShadNode.fromWire(
            element_children,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_children.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_children),
            ),
          );
        }
      }
      _children = decoded_children;
    }
    final Object? raw_alignment = rawMap['alignment'];
    String? _alignment;
    if (raw_alignment != null) {
      _alignment = _boundaryAs<String>(
        raw_alignment,
        alignmentPointer,
        violations,
      );
    }
    final Object? raw_id = rawMap['id'];
    String? _id;
    if (raw_id != null) {
      _id = _boundaryAs<String>(raw_id, idPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<StackNode>(
        targetType: 'StackNode',
        violations: violations,
      );
    }
    return BoundaryOk<StackNode>(
      StackNode.fromTrusted(
        children: _children!,
        alignment: _alignment,
        id: _id,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding StackNode',
      );
    }
    final map = <String, Object?>{'kind': 'stack_node'};
    map['children'] = this.children
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    final _alignment = this.alignment;
    if (_alignment != null) {
      map['alignment'] = _alignment;
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id;
    }
    return map;
  }

  static ZorphyBoundaryResult<StackNode> fromJson(Map<String, dynamic> json) {
    return StackNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [StackNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<StackNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      childrenPointer => ZorphyLens<StackNode, Object?>(
        path: childrenPointer,
        get: (root) => root.children,
        set: (root, value) => root.copyWith(children: value as List<ShadNode>),
      ),
      alignmentPointer => ZorphyLens<StackNode, Object?>(
        path: alignmentPointer,
        get: (root) => root.alignment,
        set: (root, value) => root.copyWith(alignment: value as String?),
      ),
      idPointer => ZorphyLens<StackNode, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class StackNodeCopyWith {
  StackNode call({String? id, List<ShadNode>? children, String? alignment});
}

final class _StackNodeCopyWith implements StackNodeCopyWith {
  const _StackNodeCopyWith(this._value);

  final StackNode _value;

  @override
  StackNode call({
    Object? id = _sentinel,
    Object? children,
    Object? alignment = _sentinel,
  }) {
    _value;
    return StackNode.fromTrusted(
      id: _zorphyCopyWithIdentical(id, _sentinel) ? _value.id : id as String?,
      children: children == null ? _value.children : children as List<ShadNode>,
      alignment: _zorphyCopyWithIdentical(alignment, _sentinel)
          ? _value.alignment
          : alignment as String?,
    );
  }
}

final class PaddingNode extends ShadNode implements ZorphyValueBase {
  const PaddingNode.fromTrusted({this.id, required this.padding, this.child});

  @override
  final String? id;

  final PaddingSpec padding;

  final ShadNode? child;

  static const PaddingNodeLenses lenses = PaddingNodeLenses();

  static const String paddingPointer = '/padding';

  static const String childPointer = '/child';

  static const String idPointer = '/id';

  PaddingNodeCopyWith get copyWith => _PaddingNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PaddingNode &&
        this.id == other.id &&
        this.padding == other.padding &&
        this.child == other.child;
  }

  @override
  int get hashCode => Object.hashAll([id, padding, child]);

  @override
  String toString() =>
      'PaddingNode(id: ${id}, padding: ${padding}, child: ${child})';

  static ZorphyBoundaryResult<PaddingNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<PaddingNode>(
        targetType: 'PaddingNode',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'padding', 'child', 'id', 'kind'}.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_padding = rawMap['padding'];
    final PaddingSpec? _padding = _boundaryAs<PaddingSpec>(
      raw_padding,
      paddingPointer,
      violations,
    );
    final Object? raw_child = rawMap['child'];
    ShadNode? _child;
    if (raw_child != null) {
      final map_child = _boundaryObject(raw_child, childPointer, violations);
      if (map_child != null) {
        ShadNode.fromWire(
          map_child,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _child = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, childPointer),
          ),
        );
      }
    }
    final Object? raw_id = rawMap['id'];
    String? _id;
    if (raw_id != null) {
      _id = _boundaryAs<String>(raw_id, idPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<PaddingNode>(
        targetType: 'PaddingNode',
        violations: violations,
      );
    }
    return BoundaryOk<PaddingNode>(
      PaddingNode.fromTrusted(padding: _padding!, child: _child, id: _id),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding PaddingNode',
      );
    }
    final map = <String, Object?>{'kind': 'padding_node'};
    map['padding'] = this.padding;
    final _child = this.child;
    if (_child != null) {
      map['child'] = _child.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id;
    }
    return map;
  }

  static ZorphyBoundaryResult<PaddingNode> fromJson(Map<String, dynamic> json) {
    return PaddingNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [PaddingNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<PaddingNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      paddingPointer => ZorphyLens<PaddingNode, Object?>(
        path: paddingPointer,
        get: (root) => root.padding,
        set: (root, value) => root.copyWith(padding: value as PaddingSpec),
      ),
      childPointer => ZorphyLens<PaddingNode, Object?>(
        path: childPointer,
        get: (root) => root.child,
        set: (root, value) => root.copyWith(child: value as ShadNode?),
      ),
      idPointer => ZorphyLens<PaddingNode, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class PaddingNodeCopyWith {
  PaddingNode call({String? id, PaddingSpec? padding, ShadNode? child});
}

final class _PaddingNodeCopyWith implements PaddingNodeCopyWith {
  const _PaddingNodeCopyWith(this._value);

  final PaddingNode _value;

  @override
  PaddingNode call({
    Object? id = _sentinel,
    Object? padding,
    Object? child = _sentinel,
  }) {
    _value;
    return PaddingNode.fromTrusted(
      id: _zorphyCopyWithIdentical(id, _sentinel) ? _value.id : id as String?,
      padding: padding == null ? _value.padding : padding as PaddingSpec,
      child: _zorphyCopyWithIdentical(child, _sentinel)
          ? _value.child
          : child as ShadNode?,
    );
  }
}

final class ExpandedNode extends ShadNode implements ZorphyValueBase {
  const ExpandedNode.fromTrusted({this.id, required this.child, this.flex});

  @override
  final String? id;

  final ShadNode child;

  final int? flex;

  static const ExpandedNodeLenses lenses = ExpandedNodeLenses();

  static const String childPointer = '/child';

  static const String flexPointer = '/flex';

  static const String idPointer = '/id';

  ExpandedNodeCopyWith get copyWith => _ExpandedNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ExpandedNode &&
        this.id == other.id &&
        this.child == other.child &&
        this.flex == other.flex;
  }

  @override
  int get hashCode => Object.hashAll([id, child, flex]);

  @override
  String toString() =>
      'ExpandedNode(id: ${id}, child: ${child}, flex: ${flex})';

  static ZorphyBoundaryResult<ExpandedNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<ExpandedNode>(
        targetType: 'ExpandedNode',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'child', 'flex', 'id', 'kind'}.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_child = rawMap['child'];
    ShadNode? _child;
    final map_child = _boundaryObject(raw_child, childPointer, violations);
    if (map_child != null) {
      ShadNode.fromWire(
        map_child,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _child = value;
        },
        (error) =>
            violations.addAll(_boundaryPrefix(error.violations, childPointer)),
      );
    }
    final Object? raw_flex = rawMap['flex'];
    int? _flex;
    if (raw_flex != null) {
      _flex = _boundaryAs<int>(raw_flex, flexPointer, violations);
    }
    final Object? raw_id = rawMap['id'];
    String? _id;
    if (raw_id != null) {
      _id = _boundaryAs<String>(raw_id, idPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ExpandedNode>(
        targetType: 'ExpandedNode',
        violations: violations,
      );
    }
    return BoundaryOk<ExpandedNode>(
      ExpandedNode.fromTrusted(child: _child!, flex: _flex, id: _id),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ExpandedNode',
      );
    }
    final map = <String, Object?>{'kind': 'expanded_node'};
    map['child'] = this.child.toWire(depth: depth + 1, maxDepth: maxDepth);
    final _flex = this.flex;
    if (_flex != null) {
      map['flex'] = _flex;
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id;
    }
    return map;
  }

  static ZorphyBoundaryResult<ExpandedNode> fromJson(
    Map<String, dynamic> json,
  ) {
    return ExpandedNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ExpandedNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ExpandedNode, Object?>? resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/child/')) {
        final nested = ShadNode.resolvePath(remainder);
        if (nested == null) return null;
        return ZorphyLens<ExpandedNode, ShadNode>(
          path: childPointer,
          get: (root) => root.child,
          set: (root, value) => root.copyWith(child: value as ShadNode),
        ).then(nested);
      }
    }
    return switch (pointer) {
      childPointer => ZorphyLens<ExpandedNode, Object?>(
        path: childPointer,
        get: (root) => root.child,
        set: (root, value) => root.copyWith(child: value as ShadNode),
      ),
      flexPointer => ZorphyLens<ExpandedNode, Object?>(
        path: flexPointer,
        get: (root) => root.flex,
        set: (root, value) => root.copyWith(flex: value as int?),
      ),
      idPointer => ZorphyLens<ExpandedNode, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class ExpandedNodeCopyWith {
  ExpandedNode call({String? id, ShadNode? child, int? flex});
}

final class _ExpandedNodeCopyWith implements ExpandedNodeCopyWith {
  const _ExpandedNodeCopyWith(this._value);

  final ExpandedNode _value;

  @override
  ExpandedNode call({
    Object? id = _sentinel,
    Object? child,
    Object? flex = _sentinel,
  }) {
    _value;
    return ExpandedNode.fromTrusted(
      id: _zorphyCopyWithIdentical(id, _sentinel) ? _value.id : id as String?,
      child: child == null ? _value.child : child as ShadNode,
      flex: _zorphyCopyWithIdentical(flex, _sentinel)
          ? _value.flex
          : flex as int?,
    );
  }
}

final class SizedBoxNode extends ShadNode implements ZorphyValueBase {
  const SizedBoxNode.fromTrusted({
    this.id,
    this.child,
    this.width,
    this.height,
  });

  @override
  final String? id;

  final ShadNode? child;

  final double? width;

  final double? height;

  static const SizedBoxNodeLenses lenses = SizedBoxNodeLenses();

  static const String childPointer = '/child';

  static const String widthPointer = '/width';

  static const String heightPointer = '/height';

  static const String idPointer = '/id';

  SizedBoxNodeCopyWith get copyWith => _SizedBoxNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SizedBoxNode &&
        this.id == other.id &&
        this.child == other.child &&
        this.width == other.width &&
        this.height == other.height;
  }

  @override
  int get hashCode => Object.hashAll([id, child, width, height]);

  @override
  String toString() =>
      'SizedBoxNode(id: ${id}, child: ${child}, width: ${width}, height: ${height})';

  static ZorphyBoundaryResult<SizedBoxNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<SizedBoxNode>(
        targetType: 'SizedBoxNode',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'child', 'width', 'height', 'id', 'kind'}.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_child = rawMap['child'];
    ShadNode? _child;
    if (raw_child != null) {
      final map_child = _boundaryObject(raw_child, childPointer, violations);
      if (map_child != null) {
        ShadNode.fromWire(
          map_child,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _child = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, childPointer),
          ),
        );
      }
    }
    final Object? raw_width = rawMap['width'];
    double? _width;
    if (raw_width != null) {
      _width = _boundaryDouble(raw_width, widthPointer, violations);
    }
    final Object? raw_height = rawMap['height'];
    double? _height;
    if (raw_height != null) {
      _height = _boundaryDouble(raw_height, heightPointer, violations);
    }
    final Object? raw_id = rawMap['id'];
    String? _id;
    if (raw_id != null) {
      _id = _boundaryAs<String>(raw_id, idPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SizedBoxNode>(
        targetType: 'SizedBoxNode',
        violations: violations,
      );
    }
    return BoundaryOk<SizedBoxNode>(
      SizedBoxNode.fromTrusted(
        child: _child,
        width: _width,
        height: _height,
        id: _id,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SizedBoxNode',
      );
    }
    final map = <String, Object?>{'kind': 'sized_box_node'};
    final _child = this.child;
    if (_child != null) {
      map['child'] = _child.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _width = this.width;
    if (_width != null) {
      map['width'] = _width;
    }
    final _height = this.height;
    if (_height != null) {
      map['height'] = _height;
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id;
    }
    return map;
  }

  static ZorphyBoundaryResult<SizedBoxNode> fromJson(
    Map<String, dynamic> json,
  ) {
    return SizedBoxNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SizedBoxNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SizedBoxNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      childPointer => ZorphyLens<SizedBoxNode, Object?>(
        path: childPointer,
        get: (root) => root.child,
        set: (root, value) => root.copyWith(child: value as ShadNode?),
      ),
      widthPointer => ZorphyLens<SizedBoxNode, Object?>(
        path: widthPointer,
        get: (root) => root.width,
        set: (root, value) => root.copyWith(width: value as double?),
      ),
      heightPointer => ZorphyLens<SizedBoxNode, Object?>(
        path: heightPointer,
        get: (root) => root.height,
        set: (root, value) => root.copyWith(height: value as double?),
      ),
      idPointer => ZorphyLens<SizedBoxNode, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class SizedBoxNodeCopyWith {
  SizedBoxNode call({
    String? id,
    ShadNode? child,
    double? width,
    double? height,
  });
}

final class _SizedBoxNodeCopyWith implements SizedBoxNodeCopyWith {
  const _SizedBoxNodeCopyWith(this._value);

  final SizedBoxNode _value;

  @override
  SizedBoxNode call({
    Object? id = _sentinel,
    Object? child = _sentinel,
    Object? width = _sentinel,
    Object? height = _sentinel,
  }) {
    _value;
    return SizedBoxNode.fromTrusted(
      id: _zorphyCopyWithIdentical(id, _sentinel) ? _value.id : id as String?,
      child: _zorphyCopyWithIdentical(child, _sentinel)
          ? _value.child
          : child as ShadNode?,
      width: _zorphyCopyWithIdentical(width, _sentinel)
          ? _value.width
          : width as double?,
      height: _zorphyCopyWithIdentical(height, _sentinel)
          ? _value.height
          : height as double?,
    );
  }
}

final class ListViewNode extends ShadNode implements ZorphyValueBase {
  ListViewNode.fromTrusted({
    this.id,
    required List<ShadNode> children,
    this.spacing,
    this.shrinkWrap,
    this.reverse,
  }) : children = List<ShadNode>.of(children);

  @override
  final String? id;

  final List<ShadNode> children;

  final double? spacing;

  final bool? shrinkWrap;

  final bool? reverse;

  static const ListViewNodeLenses lenses = ListViewNodeLenses();

  static const String childrenPointer = '/children';

  static const String spacingPointer = '/spacing';

  static const String shrinkWrapPointer = '/shrinkWrap';

  static const String reversePointer = '/reverse';

  static const String idPointer = '/id';

  ListViewNodeCopyWith get copyWith => _ListViewNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ListViewNode &&
        this.id == other.id &&
        ZorphyCollections.equals(this.children, other.children) &&
        this.spacing == other.spacing &&
        this.shrinkWrap == other.shrinkWrap &&
        this.reverse == other.reverse;
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    ZorphyCollections.hash(children),
    spacing,
    shrinkWrap,
    reverse,
  ]);

  @override
  String toString() =>
      'ListViewNode(id: ${id}, children: ${children}, spacing: ${spacing}, shrinkWrap: ${shrinkWrap}, reverse: ${reverse})';

  static ZorphyBoundaryResult<ListViewNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<ListViewNode>(
        targetType: 'ListViewNode',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{
          'children',
          'spacing',
          'shrinkWrap',
          'reverse',
          'id',
          'kind',
        }.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_children = rawMap['children'];
    List<ShadNode>? _children;
    final list_children = _boundaryList(
      raw_children,
      childrenPointer,
      violations,
    );
    if (list_children != null) {
      final decoded_children = <ShadNode>[];
      for (var i = 0; i < list_children.length; i++) {
        final path_children = childrenPointer + '[$i]';
        final element_children = _boundaryObject(
          list_children[i],
          path_children,
          violations,
        );
        if (element_children != null) {
          ShadNode.fromWire(
            element_children,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_children.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_children),
            ),
          );
        }
      }
      _children = decoded_children;
    }
    final Object? raw_spacing = rawMap['spacing'];
    double? _spacing;
    if (raw_spacing != null) {
      _spacing = _boundaryDouble(raw_spacing, spacingPointer, violations);
    }
    final Object? raw_shrinkWrap = rawMap['shrinkWrap'];
    bool? _shrinkWrap;
    if (raw_shrinkWrap != null) {
      _shrinkWrap = _boundaryAs<bool>(
        raw_shrinkWrap,
        shrinkWrapPointer,
        violations,
      );
    }
    final Object? raw_reverse = rawMap['reverse'];
    bool? _reverse;
    if (raw_reverse != null) {
      _reverse = _boundaryAs<bool>(raw_reverse, reversePointer, violations);
    }
    final Object? raw_id = rawMap['id'];
    String? _id;
    if (raw_id != null) {
      _id = _boundaryAs<String>(raw_id, idPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ListViewNode>(
        targetType: 'ListViewNode',
        violations: violations,
      );
    }
    return BoundaryOk<ListViewNode>(
      ListViewNode.fromTrusted(
        children: _children!,
        spacing: _spacing,
        shrinkWrap: _shrinkWrap,
        reverse: _reverse,
        id: _id,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ListViewNode',
      );
    }
    final map = <String, Object?>{'kind': 'list_view_node'};
    map['children'] = this.children
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    final _spacing = this.spacing;
    if (_spacing != null) {
      map['spacing'] = _spacing;
    }
    final _shrinkWrap = this.shrinkWrap;
    if (_shrinkWrap != null) {
      map['shrinkWrap'] = _shrinkWrap;
    }
    final _reverse = this.reverse;
    if (_reverse != null) {
      map['reverse'] = _reverse;
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id;
    }
    return map;
  }

  static ZorphyBoundaryResult<ListViewNode> fromJson(
    Map<String, dynamic> json,
  ) {
    return ListViewNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ListViewNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ListViewNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      childrenPointer => ZorphyLens<ListViewNode, Object?>(
        path: childrenPointer,
        get: (root) => root.children,
        set: (root, value) => root.copyWith(children: value as List<ShadNode>),
      ),
      spacingPointer => ZorphyLens<ListViewNode, Object?>(
        path: spacingPointer,
        get: (root) => root.spacing,
        set: (root, value) => root.copyWith(spacing: value as double?),
      ),
      shrinkWrapPointer => ZorphyLens<ListViewNode, Object?>(
        path: shrinkWrapPointer,
        get: (root) => root.shrinkWrap,
        set: (root, value) => root.copyWith(shrinkWrap: value as bool?),
      ),
      reversePointer => ZorphyLens<ListViewNode, Object?>(
        path: reversePointer,
        get: (root) => root.reverse,
        set: (root, value) => root.copyWith(reverse: value as bool?),
      ),
      idPointer => ZorphyLens<ListViewNode, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class ListViewNodeCopyWith {
  ListViewNode call({
    String? id,
    List<ShadNode>? children,
    double? spacing,
    bool? shrinkWrap,
    bool? reverse,
  });
}

final class _ListViewNodeCopyWith implements ListViewNodeCopyWith {
  const _ListViewNodeCopyWith(this._value);

  final ListViewNode _value;

  @override
  ListViewNode call({
    Object? id = _sentinel,
    Object? children,
    Object? spacing = _sentinel,
    Object? shrinkWrap = _sentinel,
    Object? reverse = _sentinel,
  }) {
    _value;
    return ListViewNode.fromTrusted(
      id: _zorphyCopyWithIdentical(id, _sentinel) ? _value.id : id as String?,
      children: children == null ? _value.children : children as List<ShadNode>,
      spacing: _zorphyCopyWithIdentical(spacing, _sentinel)
          ? _value.spacing
          : spacing as double?,
      shrinkWrap: _zorphyCopyWithIdentical(shrinkWrap, _sentinel)
          ? _value.shrinkWrap
          : shrinkWrap as bool?,
      reverse: _zorphyCopyWithIdentical(reverse, _sentinel)
          ? _value.reverse
          : reverse as bool?,
    );
  }
}

final class ImageNode extends ShadNode implements ZorphyValueBase {
  const ImageNode.fromTrusted({
    this.id,
    required this.src,
    this.fit,
    this.width,
    this.height,
    this.alt,
  });

  @override
  final String? id;

  final String src;

  final String? fit;

  final double? width;

  final double? height;

  final String? alt;

  static const ImageNodeLenses lenses = ImageNodeLenses();

  static const String srcPointer = '/src';

  static const String fitPointer = '/fit';

  static const String widthPointer = '/width';

  static const String heightPointer = '/height';

  static const String altPointer = '/alt';

  static const String idPointer = '/id';

  ImageNodeCopyWith get copyWith => _ImageNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ImageNode &&
        this.id == other.id &&
        this.src == other.src &&
        this.fit == other.fit &&
        this.width == other.width &&
        this.height == other.height &&
        this.alt == other.alt;
  }

  @override
  int get hashCode => Object.hashAll([id, src, fit, width, height, alt]);

  @override
  String toString() =>
      'ImageNode(id: ${id}, src: ${src}, fit: ${fit}, width: ${width}, height: ${height}, alt: ${alt})';

  static ZorphyBoundaryResult<ImageNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<ImageNode>(
        targetType: 'ImageNode',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{
          'src',
          'fit',
          'width',
          'height',
          'alt',
          'id',
          'kind',
        }.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_src = rawMap['src'];
    final String? _src = _boundaryAs<String>(raw_src, srcPointer, violations);
    final Object? raw_fit = rawMap['fit'];
    String? _fit;
    if (raw_fit != null) {
      _fit = _boundaryAs<String>(raw_fit, fitPointer, violations);
    }
    final Object? raw_width = rawMap['width'];
    double? _width;
    if (raw_width != null) {
      _width = _boundaryDouble(raw_width, widthPointer, violations);
    }
    final Object? raw_height = rawMap['height'];
    double? _height;
    if (raw_height != null) {
      _height = _boundaryDouble(raw_height, heightPointer, violations);
    }
    final Object? raw_alt = rawMap['alt'];
    String? _alt;
    if (raw_alt != null) {
      _alt = _boundaryAs<String>(raw_alt, altPointer, violations);
    }
    final Object? raw_id = rawMap['id'];
    String? _id;
    if (raw_id != null) {
      _id = _boundaryAs<String>(raw_id, idPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ImageNode>(
        targetType: 'ImageNode',
        violations: violations,
      );
    }
    return BoundaryOk<ImageNode>(
      ImageNode.fromTrusted(
        src: _src!,
        fit: _fit,
        width: _width,
        height: _height,
        alt: _alt,
        id: _id,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ImageNode',
      );
    }
    final map = <String, Object?>{'kind': 'image_node'};
    map['src'] = this.src;
    final _fit = this.fit;
    if (_fit != null) {
      map['fit'] = _fit;
    }
    final _width = this.width;
    if (_width != null) {
      map['width'] = _width;
    }
    final _height = this.height;
    if (_height != null) {
      map['height'] = _height;
    }
    final _alt = this.alt;
    if (_alt != null) {
      map['alt'] = _alt;
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id;
    }
    return map;
  }

  static ZorphyBoundaryResult<ImageNode> fromJson(Map<String, dynamic> json) {
    return ImageNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ImageNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ImageNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      srcPointer => ZorphyLens<ImageNode, Object?>(
        path: srcPointer,
        get: (root) => root.src,
        set: (root, value) => root.copyWith(src: value as String),
      ),
      fitPointer => ZorphyLens<ImageNode, Object?>(
        path: fitPointer,
        get: (root) => root.fit,
        set: (root, value) => root.copyWith(fit: value as String?),
      ),
      widthPointer => ZorphyLens<ImageNode, Object?>(
        path: widthPointer,
        get: (root) => root.width,
        set: (root, value) => root.copyWith(width: value as double?),
      ),
      heightPointer => ZorphyLens<ImageNode, Object?>(
        path: heightPointer,
        get: (root) => root.height,
        set: (root, value) => root.copyWith(height: value as double?),
      ),
      altPointer => ZorphyLens<ImageNode, Object?>(
        path: altPointer,
        get: (root) => root.alt,
        set: (root, value) => root.copyWith(alt: value as String?),
      ),
      idPointer => ZorphyLens<ImageNode, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class ImageNodeCopyWith {
  ImageNode call({
    String? id,
    String? src,
    String? fit,
    double? width,
    double? height,
    String? alt,
  });
}

final class _ImageNodeCopyWith implements ImageNodeCopyWith {
  const _ImageNodeCopyWith(this._value);

  final ImageNode _value;

  @override
  ImageNode call({
    Object? id = _sentinel,
    Object? src,
    Object? fit = _sentinel,
    Object? width = _sentinel,
    Object? height = _sentinel,
    Object? alt = _sentinel,
  }) {
    _value;
    return ImageNode.fromTrusted(
      id: _zorphyCopyWithIdentical(id, _sentinel) ? _value.id : id as String?,
      src: src == null ? _value.src : src as String,
      fit: _zorphyCopyWithIdentical(fit, _sentinel)
          ? _value.fit
          : fit as String?,
      width: _zorphyCopyWithIdentical(width, _sentinel)
          ? _value.width
          : width as double?,
      height: _zorphyCopyWithIdentical(height, _sentinel)
          ? _value.height
          : height as double?,
      alt: _zorphyCopyWithIdentical(alt, _sentinel)
          ? _value.alt
          : alt as String?,
    );
  }
}

final class IconNode extends ShadNode implements ZorphyValueBase {
  const IconNode.fromTrusted({
    this.id,
    required this.name,
    this.size,
    this.style,
  });

  @override
  final String? id;

  final String name;

  final double? size;

  final String? style;

  static const IconNodeLenses lenses = IconNodeLenses();

  static const String namePointer = '/name';

  static const String sizePointer = '/size';

  static const String stylePointer = '/style';

  static const String idPointer = '/id';

  IconNodeCopyWith get copyWith => _IconNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is IconNode &&
        this.id == other.id &&
        this.name == other.name &&
        this.size == other.size &&
        this.style == other.style;
  }

  @override
  int get hashCode => Object.hashAll([id, name, size, style]);

  @override
  String toString() =>
      'IconNode(id: ${id}, name: ${name}, size: ${size}, style: ${style})';

  static ZorphyBoundaryResult<IconNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<IconNode>(
        targetType: 'IconNode',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'name', 'size', 'style', 'id', 'kind'}.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_name = rawMap['name'];
    final String? _name = _boundaryAs<String>(
      raw_name,
      namePointer,
      violations,
    );
    final Object? raw_size = rawMap['size'];
    double? _size;
    if (raw_size != null) {
      _size = _boundaryDouble(raw_size, sizePointer, violations);
    }
    final Object? raw_style = rawMap['style'];
    String? _style;
    if (raw_style != null) {
      _style = _boundaryAs<String>(raw_style, stylePointer, violations);
    }
    final Object? raw_id = rawMap['id'];
    String? _id;
    if (raw_id != null) {
      _id = _boundaryAs<String>(raw_id, idPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<IconNode>(
        targetType: 'IconNode',
        violations: violations,
      );
    }
    return BoundaryOk<IconNode>(
      IconNode.fromTrusted(name: _name!, size: _size, style: _style, id: _id),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding IconNode',
      );
    }
    final map = <String, Object?>{'kind': 'icon_node'};
    map['name'] = this.name;
    final _size = this.size;
    if (_size != null) {
      map['size'] = _size;
    }
    final _style = this.style;
    if (_style != null) {
      map['style'] = _style;
    }
    final _id = this.id;
    if (_id != null) {
      map['id'] = _id;
    }
    return map;
  }

  static ZorphyBoundaryResult<IconNode> fromJson(Map<String, dynamic> json) {
    return IconNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [IconNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<IconNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      namePointer => ZorphyLens<IconNode, Object?>(
        path: namePointer,
        get: (root) => root.name,
        set: (root, value) => root.copyWith(name: value as String),
      ),
      sizePointer => ZorphyLens<IconNode, Object?>(
        path: sizePointer,
        get: (root) => root.size,
        set: (root, value) => root.copyWith(size: value as double?),
      ),
      stylePointer => ZorphyLens<IconNode, Object?>(
        path: stylePointer,
        get: (root) => root.style,
        set: (root, value) => root.copyWith(style: value as String?),
      ),
      idPointer => ZorphyLens<IconNode, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class IconNodeCopyWith {
  IconNode call({String? id, String? name, double? size, String? style});
}

final class _IconNodeCopyWith implements IconNodeCopyWith {
  const _IconNodeCopyWith(this._value);

  final IconNode _value;

  @override
  IconNode call({
    Object? id = _sentinel,
    Object? name,
    Object? size = _sentinel,
    Object? style = _sentinel,
  }) {
    _value;
    return IconNode.fromTrusted(
      id: _zorphyCopyWithIdentical(id, _sentinel) ? _value.id : id as String?,
      name: name == null ? _value.name : name as String,
      size: _zorphyCopyWithIdentical(size, _sentinel)
          ? _value.size
          : size as double?,
      style: _zorphyCopyWithIdentical(style, _sentinel)
          ? _value.style
          : style as String?,
    );
  }
}

class ShadNodeMockData {
  ShadNodeMockData._();

  static ShadNode single({int seed = 0, int depth = 0}) {
    return switch (seed % 34) {
      0 => UnknownNodeMockData.single(seed: seed, depth: depth),
      1 => ButtonNodeMockData.single(seed: seed, depth: depth),
      2 => BadgeNodeMockData.single(seed: seed, depth: depth),
      3 => TextNodeMockData.single(seed: seed, depth: depth),
      4 => CardNodeMockData.single(seed: seed, depth: depth),
      5 => CardHeaderNodeMockData.single(seed: seed, depth: depth),
      6 => CardFooterNodeMockData.single(seed: seed, depth: depth),
      7 => ProgressNodeMockData.single(seed: seed, depth: depth),
      8 => SeparatorNodeMockData.single(seed: seed, depth: depth),
      9 => InputNodeMockData.single(seed: seed, depth: depth),
      10 => SelectNodeMockData.single(seed: seed, depth: depth),
      11 => SelectOptionNodeMockData.single(seed: seed, depth: depth),
      12 => CheckboxNodeMockData.single(seed: seed, depth: depth),
      13 => SwitchNodeMockData.single(seed: seed, depth: depth),
      14 => RadioGroupNodeMockData.single(seed: seed, depth: depth),
      15 => RadioOptionNodeMockData.single(seed: seed, depth: depth),
      16 => FormItemNodeMockData.single(seed: seed, depth: depth),
      17 => TabsNodeMockData.single(seed: seed, depth: depth),
      18 => TabNodeMockData.single(seed: seed, depth: depth),
      19 => TabPaneNodeMockData.single(seed: seed, depth: depth),
      20 => TooltipNodeMockData.single(seed: seed, depth: depth),
      21 => SheetNodeMockData.single(seed: seed, depth: depth),
      22 => DialogNodeMockData.single(seed: seed, depth: depth),
      23 => PopoverNodeMockData.single(seed: seed, depth: depth),
      24 => ToastNodeMockData.single(seed: seed, depth: depth),
      25 => RowNodeMockData.single(seed: seed, depth: depth),
      26 => ColumnNodeMockData.single(seed: seed, depth: depth),
      27 => StackNodeMockData.single(seed: seed, depth: depth),
      28 => PaddingNodeMockData.single(seed: seed, depth: depth),
      29 => ExpandedNodeMockData.single(seed: seed, depth: depth),
      30 => SizedBoxNodeMockData.single(seed: seed, depth: depth),
      31 => ListViewNodeMockData.single(seed: seed, depth: depth),
      32 => ImageNodeMockData.single(seed: seed, depth: depth),
      33 => IconNodeMockData.single(seed: seed, depth: depth),
      _ => throw StateError('seed outside the rotation'),
    };
  }

  static ShadNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ShadNode> list({int count = 10}) {
    return List<ShadNode>.generate(count, (index) => single(seed: index));
  }
}

class UnknownNodeMockData {
  UnknownNodeMockData._();

  static UnknownNode single({int seed = 0, int depth = 0}) {
    return UnknownNode.fromTrusted(
      widgetType: 'widgettype-${seed}',
      raw: {},
      id: 'id-${seed}',
    );
  }

  static UnknownNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UnknownNode> list({int count = 10}) {
    return List<UnknownNode>.generate(count, (index) => single(seed: index));
  }
}

class ButtonNodeMockData {
  ButtonNodeMockData._();

  static ButtonNode single({int seed = 0, int depth = 0}) {
    return ButtonNode.fromTrusted(
      label: 'label-${seed}',
      variant: 'variant-${seed}',
      size: 'size-${seed}',
      id: 'id-${seed}',
    );
  }

  static ButtonNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ButtonNode> list({int count = 10}) {
    return List<ButtonNode>.generate(count, (index) => single(seed: index));
  }
}

class BadgeNodeMockData {
  BadgeNodeMockData._();

  static BadgeNode single({int seed = 0, int depth = 0}) {
    return BadgeNode.fromTrusted(
      label: 'label-${seed}',
      variant: 'variant-${seed}',
      id: 'id-${seed}',
    );
  }

  static BadgeNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<BadgeNode> list({int count = 10}) {
    return List<BadgeNode>.generate(count, (index) => single(seed: index));
  }
}

class TextNodeMockData {
  TextNodeMockData._();

  static TextNode single({int seed = 0, int depth = 0}) {
    return TextNode.fromTrusted(
      text: 'text-${seed}',
      style: 'style-${seed}',
      align: 'align-${seed}',
      id: 'id-${seed}',
    );
  }

  static TextNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<TextNode> list({int count = 10}) {
    return List<TextNode>.generate(count, (index) => single(seed: index));
  }
}

class CardNodeMockData {
  CardNodeMockData._();

  static CardNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'CardNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return CardNode.fromTrusted(
      title: 'title-${seed}',
      description: 'description-${seed}',
      content: [],
      id: 'id-${seed}',
    );
  }

  static CardNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CardNode> list({int count = 10}) {
    return List<CardNode>.generate(count, (index) => single(seed: index));
  }
}

class CardHeaderNodeMockData {
  CardHeaderNodeMockData._();

  static CardHeaderNode single({int seed = 0, int depth = 0}) {
    return CardHeaderNode.fromTrusted(
      title: 'title-${seed}',
      description: 'description-${seed}',
      id: 'id-${seed}',
    );
  }

  static CardHeaderNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CardHeaderNode> list({int count = 10}) {
    return List<CardHeaderNode>.generate(count, (index) => single(seed: index));
  }
}

class CardFooterNodeMockData {
  CardFooterNodeMockData._();

  static CardFooterNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'CardFooterNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return CardFooterNode.fromTrusted(content: [], id: 'id-${seed}');
  }

  static CardFooterNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CardFooterNode> list({int count = 10}) {
    return List<CardFooterNode>.generate(count, (index) => single(seed: index));
  }
}

class ProgressNodeMockData {
  ProgressNodeMockData._();

  static ProgressNode single({int seed = 0, int depth = 0}) {
    return ProgressNode.fromTrusted(
      value: (seed % 97 + 721).toDouble() + 0.5,
      indeterminate: (seed + 275) % 2 == 0,
      id: 'id-${seed}',
    );
  }

  static ProgressNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ProgressNode> list({int count = 10}) {
    return List<ProgressNode>.generate(count, (index) => single(seed: index));
  }
}

class SeparatorNodeMockData {
  SeparatorNodeMockData._();

  static SeparatorNode single({int seed = 0, int depth = 0}) {
    return SeparatorNode.fromTrusted(
      orientation: 'orientation-${seed}',
      id: 'id-${seed}',
    );
  }

  static SeparatorNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SeparatorNode> list({int count = 10}) {
    return List<SeparatorNode>.generate(count, (index) => single(seed: index));
  }
}

class InputNodeMockData {
  InputNodeMockData._();

  static InputNode single({int seed = 0, int depth = 0}) {
    return InputNode.fromTrusted(
      value: 'value-${seed}',
      placeholder: 'placeholder-${seed}',
      label: 'label-${seed}',
      helper: 'helper-${seed}',
      errorText: 'errortext-${seed}',
      enabled: (seed + 465) % 2 == 0,
      obscure: (seed + 685) % 2 == 0,
      keyboard: 'keyboard-${seed}',
      id: 'id-${seed}',
    );
  }

  static InputNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<InputNode> list({int count = 10}) {
    return List<InputNode>.generate(count, (index) => single(seed: index));
  }
}

class SelectNodeMockData {
  SelectNodeMockData._();

  static SelectNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'SelectNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return SelectNode.fromTrusted(
      options: [
        ?SelectOptionNodeMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      value: 'value-${seed}',
      placeholder: 'placeholder-${seed}',
      label: 'label-${seed}',
      enabled: (seed + 465) % 2 == 0,
      id: 'id-${seed}',
    );
  }

  static SelectNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SelectNode> list({int count = 10}) {
    return List<SelectNode>.generate(count, (index) => single(seed: index));
  }
}

class SelectOptionNodeMockData {
  SelectOptionNodeMockData._();

  static SelectOptionNode single({int seed = 0, int depth = 0}) {
    return SelectOptionNode.fromTrusted(
      value: 'value-${seed}',
      label: 'label-${seed}',
      enabled: (seed + 465) % 2 == 0,
      id: 'id-${seed}',
    );
  }

  static SelectOptionNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SelectOptionNode> list({int count = 10}) {
    return List<SelectOptionNode>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class CheckboxNodeMockData {
  CheckboxNodeMockData._();

  static CheckboxNode single({int seed = 0, int depth = 0}) {
    return CheckboxNode.fromTrusted(
      value: (seed + 721) % 2 == 0,
      label: 'label-${seed}',
      enabled: (seed + 465) % 2 == 0,
      id: 'id-${seed}',
    );
  }

  static CheckboxNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CheckboxNode> list({int count = 10}) {
    return List<CheckboxNode>.generate(count, (index) => single(seed: index));
  }
}

class SwitchNodeMockData {
  SwitchNodeMockData._();

  static SwitchNode single({int seed = 0, int depth = 0}) {
    return SwitchNode.fromTrusted(
      value: (seed + 721) % 2 == 0,
      label: 'label-${seed}',
      enabled: (seed + 465) % 2 == 0,
      id: 'id-${seed}',
    );
  }

  static SwitchNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SwitchNode> list({int count = 10}) {
    return List<SwitchNode>.generate(count, (index) => single(seed: index));
  }
}

class RadioGroupNodeMockData {
  RadioGroupNodeMockData._();

  static RadioGroupNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'RadioGroupNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return RadioGroupNode.fromTrusted(
      options: [
        ?RadioOptionNodeMockData.maybeSingle(seed: seed, depth: depth + 1),
      ],
      value: 'value-${seed}',
      enabled: (seed + 465) % 2 == 0,
      id: 'id-${seed}',
    );
  }

  static RadioGroupNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RadioGroupNode> list({int count = 10}) {
    return List<RadioGroupNode>.generate(count, (index) => single(seed: index));
  }
}

class RadioOptionNodeMockData {
  RadioOptionNodeMockData._();

  static RadioOptionNode single({int seed = 0, int depth = 0}) {
    return RadioOptionNode.fromTrusted(
      value: 'value-${seed}',
      label: 'label-${seed}',
      enabled: (seed + 465) % 2 == 0,
      id: 'id-${seed}',
    );
  }

  static RadioOptionNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RadioOptionNode> list({int count = 10}) {
    return List<RadioOptionNode>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class FormItemNodeMockData {
  FormItemNodeMockData._();

  static FormItemNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'FormItemNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    throw UnsupportedError(
      'FormItemNodeMockData has no seedable value: field is \$\$ShadNode, which this emitter cannot seed',
    );
  }

  static FormItemNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<FormItemNode> list({int count = 10}) {
    return List<FormItemNode>.generate(count, (index) => single(seed: index));
  }
}

class TabsNodeMockData {
  TabsNodeMockData._();

  static TabsNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'TabsNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return TabsNode.fromTrusted(
      tabs: [?TabNodeMockData.maybeSingle(seed: seed, depth: depth + 1)],
      panes: [?TabPaneNodeMockData.maybeSingle(seed: seed, depth: depth + 1)],
      value: 'value-${seed}',
      id: 'id-${seed}',
    );
  }

  static TabsNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<TabsNode> list({int count = 10}) {
    return List<TabsNode>.generate(count, (index) => single(seed: index));
  }
}

class TabNodeMockData {
  TabNodeMockData._();

  static TabNode single({int seed = 0, int depth = 0}) {
    return TabNode.fromTrusted(
      value: 'value-${seed}',
      label: 'label-${seed}',
      enabled: (seed + 465) % 2 == 0,
      id: 'id-${seed}',
    );
  }

  static TabNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<TabNode> list({int count = 10}) {
    return List<TabNode>.generate(count, (index) => single(seed: index));
  }
}

class TabPaneNodeMockData {
  TabPaneNodeMockData._();

  static TabPaneNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'TabPaneNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return TabPaneNode.fromTrusted(
      value: 'value-${seed}',
      content: [],
      id: 'id-${seed}',
    );
  }

  static TabPaneNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<TabPaneNode> list({int count = 10}) {
    return List<TabPaneNode>.generate(count, (index) => single(seed: index));
  }
}

class TooltipNodeMockData {
  TooltipNodeMockData._();

  static TooltipNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'TooltipNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return TooltipNode.fromTrusted(
      message: 'message-${seed}',
      id: 'id-${seed}',
    );
  }

  static TooltipNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<TooltipNode> list({int count = 10}) {
    return List<TooltipNode>.generate(count, (index) => single(seed: index));
  }
}

class SheetNodeMockData {
  SheetNodeMockData._();

  static SheetNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'SheetNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return SheetNode.fromTrusted(
      side: 'side-${seed}',
      title: 'title-${seed}',
      description: 'description-${seed}',
      open: seed.isEven,
      content: [],
      id: 'id-${seed}',
    );
  }

  static SheetNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SheetNode> list({int count = 10}) {
    return List<SheetNode>.generate(count, (index) => single(seed: index));
  }
}

class DialogNodeMockData {
  DialogNodeMockData._();

  static DialogNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'DialogNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return DialogNode.fromTrusted(
      title: 'title-${seed}',
      description: 'description-${seed}',
      open: seed.isEven,
      actions: [?ButtonNodeMockData.maybeSingle(seed: seed, depth: depth + 1)],
      content: [],
      id: 'id-${seed}',
    );
  }

  static DialogNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<DialogNode> list({int count = 10}) {
    return List<DialogNode>.generate(count, (index) => single(seed: index));
  }
}

class PopoverNodeMockData {
  PopoverNodeMockData._();

  static PopoverNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'PopoverNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return PopoverNode.fromTrusted(
      open: seed.isEven,
      content: [],
      id: 'id-${seed}',
    );
  }

  static PopoverNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<PopoverNode> list({int count = 10}) {
    return List<PopoverNode>.generate(count, (index) => single(seed: index));
  }
}

class ToastNodeMockData {
  ToastNodeMockData._();

  static ToastNode single({int seed = 0, int depth = 0}) {
    return ToastNode.fromTrusted(
      title: 'title-${seed}',
      description: 'description-${seed}',
      variant: 'variant-${seed}',
      id: 'id-${seed}',
    );
  }

  static ToastNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ToastNode> list({int count = 10}) {
    return List<ToastNode>.generate(count, (index) => single(seed: index));
  }
}

class RowNodeMockData {
  RowNodeMockData._();

  static RowNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'RowNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return RowNode.fromTrusted(
      children: [],
      mainAxisAlignment: 'mainaxisalignment-${seed}',
      crossAxisAlignment: 'crossaxisalignment-${seed}',
      gap: (seed % 97 + 102).toDouble() + 0.5,
      id: 'id-${seed}',
    );
  }

  static RowNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RowNode> list({int count = 10}) {
    return List<RowNode>.generate(count, (index) => single(seed: index));
  }
}

class ColumnNodeMockData {
  ColumnNodeMockData._();

  static ColumnNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ColumnNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ColumnNode.fromTrusted(
      children: [],
      mainAxisAlignment: 'mainaxisalignment-${seed}',
      crossAxisAlignment: 'crossaxisalignment-${seed}',
      gap: (seed % 97 + 102).toDouble() + 0.5,
      id: 'id-${seed}',
    );
  }

  static ColumnNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ColumnNode> list({int count = 10}) {
    return List<ColumnNode>.generate(count, (index) => single(seed: index));
  }
}

class StackNodeMockData {
  StackNodeMockData._();

  static StackNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'StackNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return StackNode.fromTrusted(
      children: [],
      alignment: 'alignment-${seed}',
      id: 'id-${seed}',
    );
  }

  static StackNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<StackNode> list({int count = 10}) {
    return List<StackNode>.generate(count, (index) => single(seed: index));
  }
}

class PaddingNodeMockData {
  PaddingNodeMockData._();

  static PaddingNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'PaddingNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    throw UnsupportedError(
      'PaddingNodeMockData has no seedable value: padding is PaddingSpec, which this emitter cannot seed',
    );
  }

  static PaddingNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<PaddingNode> list({int count = 10}) {
    return List<PaddingNode>.generate(count, (index) => single(seed: index));
  }
}

class ExpandedNodeMockData {
  ExpandedNodeMockData._();

  static ExpandedNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ExpandedNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    throw UnsupportedError(
      'ExpandedNodeMockData has no seedable value: child is \$\$ShadNode, which this emitter cannot seed',
    );
  }

  static ExpandedNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ExpandedNode> list({int count = 10}) {
    return List<ExpandedNode>.generate(count, (index) => single(seed: index));
  }
}

class SizedBoxNodeMockData {
  SizedBoxNodeMockData._();

  static SizedBoxNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'SizedBoxNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return SizedBoxNode.fromTrusted(
      width: (seed % 97 + 854).toDouble() + 0.5,
      height: (seed % 97 + 703).toDouble() + 0.5,
      id: 'id-${seed}',
    );
  }

  static SizedBoxNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SizedBoxNode> list({int count = 10}) {
    return List<SizedBoxNode>.generate(count, (index) => single(seed: index));
  }
}

class ListViewNodeMockData {
  ListViewNodeMockData._();

  static ListViewNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ListViewNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ListViewNode.fromTrusted(
      children: [],
      spacing: (seed % 97 + 491).toDouble() + 0.5,
      shrinkWrap: (seed + 35) % 2 == 0,
      reverse: seed.isEven,
      id: 'id-${seed}',
    );
  }

  static ListViewNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ListViewNode> list({int count = 10}) {
    return List<ListViewNode>.generate(count, (index) => single(seed: index));
  }
}

class ImageNodeMockData {
  ImageNodeMockData._();

  static ImageNode single({int seed = 0, int depth = 0}) {
    return ImageNode.fromTrusted(
      src: 'src-${seed}',
      fit: 'fit-${seed}',
      width: (seed % 97 + 854).toDouble() + 0.5,
      height: (seed % 97 + 703).toDouble() + 0.5,
      alt: 'alt-${seed}',
      id: 'id-${seed}',
    );
  }

  static ImageNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ImageNode> list({int count = 10}) {
    return List<ImageNode>.generate(count, (index) => single(seed: index));
  }
}

class IconNodeMockData {
  IconNodeMockData._();

  static IconNode single({int seed = 0, int depth = 0}) {
    return IconNode.fromTrusted(
      name: 'name-${seed}',
      size: (seed % 97 + 753).toDouble() + 0.5,
      style: 'style-${seed}',
      id: 'id-${seed}',
    );
  }

  static IconNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<IconNode> list({int count = 10}) {
    return List<IconNode>.generate(count, (index) => single(seed: index));
  }
}

String _boundaryDescribe(Object? value) {
  if (value == null) return 'null';
  final text = value.toString();
  final clipped = text.length > 60 ? '${text.substring(0, 60)}…' : text;
  return '${value.runtimeType} ("$clipped")';
}

List<FieldViolation> _boundaryPrefix(
  List<FieldViolation> violations,
  String path,
) {
  return violations
      .map(
        (violation) => FieldViolation(
          path: path + violation.path,
          expected: violation.expected,
          actual: violation.actual,
          code: violation.code,
        ),
      )
      .toList();
}

T? _boundaryAs<T>(Object? value, String path, List<FieldViolation> violations) {
  if (value is T) return value;
  violations.add(
    FieldViolation(
      path: path,
      expected: '$T',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

Map<String, Object?>? _boundaryObject(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is Map<String, Object?>) return value;
  violations.add(
    FieldViolation(
      path: path,
      expected: 'Map<String, Object?>',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

List<Object?>? _boundaryList(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is List<Object?>) return value;
  if (value is List) return List<Object?>.of(value);
  violations.add(
    FieldViolation(
      path: path,
      expected: 'List<Object?>',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

double? _boundaryDouble(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  violations.add(
    FieldViolation(
      path: path,
      expected: 'double',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [UnknownNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `UnknownNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class UnknownNodeLenses {
  const UnknownNodeLenses();

  ZorphyLens<UnknownNode, String> get widgetType =>
      const ZorphyLens<UnknownNode, String>(
        path: UnknownNode.widgetTypePointer,
        get: _getWidgetType,
        set: _setWidgetType,
      );

  static String _getWidgetType(UnknownNode root) => root.widgetType;

  static UnknownNode _setWidgetType(UnknownNode root, String value) =>
      root.copyWith(widgetType: value);

  ZorphyLens<UnknownNode, Map<String, dynamic>> get raw =>
      const ZorphyLens<UnknownNode, Map<String, dynamic>>(
        path: UnknownNode.rawPointer,
        get: _getRaw,
        set: _setRaw,
      );

  static Map<String, dynamic> _getRaw(UnknownNode root) => root.raw;

  static UnknownNode _setRaw(UnknownNode root, Map<String, dynamic> value) =>
      root.copyWith(raw: value);

  ZorphyLens<UnknownNode, String?> get id =>
      const ZorphyLens<UnknownNode, String?>(
        path: UnknownNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static String? _getId(UnknownNode root) => root.id;

  static UnknownNode _setId(UnknownNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed lenses over [ButtonNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ButtonNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ButtonNodeLenses {
  const ButtonNodeLenses();

  ZorphyLens<ButtonNode, String?> get label =>
      const ZorphyLens<ButtonNode, String?>(
        path: ButtonNode.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static String? _getLabel(ButtonNode root) => root.label;

  static ButtonNode _setLabel(ButtonNode root, String? value) =>
      root.copyWith(label: value);

  ZorphyLens<ButtonNode, String?> get variant =>
      const ZorphyLens<ButtonNode, String?>(
        path: ButtonNode.variantPointer,
        get: _getVariant,
        set: _setVariant,
      );

  static String? _getVariant(ButtonNode root) => root.variant;

  static ButtonNode _setVariant(ButtonNode root, String? value) =>
      root.copyWith(variant: value);

  ZorphyLens<ButtonNode, String?> get size =>
      const ZorphyLens<ButtonNode, String?>(
        path: ButtonNode.sizePointer,
        get: _getSize,
        set: _setSize,
      );

  static String? _getSize(ButtonNode root) => root.size;

  static ButtonNode _setSize(ButtonNode root, String? value) =>
      root.copyWith(size: value);

  ZorphyLens<ButtonNode, ActionId?> get action =>
      const ZorphyLens<ButtonNode, ActionId?>(
        path: ButtonNode.actionPointer,
        get: _getAction,
        set: _setAction,
      );

  static ActionId? _getAction(ButtonNode root) => root.action;

  static ButtonNode _setAction(ButtonNode root, ActionId? value) =>
      root.copyWith(action: value);

  ZorphyLens<ButtonNode, String?> get id =>
      const ZorphyLens<ButtonNode, String?>(
        path: ButtonNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static String? _getId(ButtonNode root) => root.id;

  static ButtonNode _setId(ButtonNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed lenses over [BadgeNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `BadgeNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class BadgeNodeLenses {
  const BadgeNodeLenses();

  ZorphyLens<BadgeNode, String> get label =>
      const ZorphyLens<BadgeNode, String>(
        path: BadgeNode.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static String _getLabel(BadgeNode root) => root.label;

  static BadgeNode _setLabel(BadgeNode root, String value) =>
      root.copyWith(label: value);

  ZorphyLens<BadgeNode, String?> get variant =>
      const ZorphyLens<BadgeNode, String?>(
        path: BadgeNode.variantPointer,
        get: _getVariant,
        set: _setVariant,
      );

  static String? _getVariant(BadgeNode root) => root.variant;

  static BadgeNode _setVariant(BadgeNode root, String? value) =>
      root.copyWith(variant: value);

  ZorphyLens<BadgeNode, String?> get id => const ZorphyLens<BadgeNode, String?>(
    path: BadgeNode.idPointer,
    get: _getId,
    set: _setId,
  );

  static String? _getId(BadgeNode root) => root.id;

  static BadgeNode _setId(BadgeNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed lenses over [TextNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `TextNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class TextNodeLenses {
  const TextNodeLenses();

  ZorphyLens<TextNode, String> get text => const ZorphyLens<TextNode, String>(
    path: TextNode.textPointer,
    get: _getText,
    set: _setText,
  );

  static String _getText(TextNode root) => root.text;

  static TextNode _setText(TextNode root, String value) =>
      root.copyWith(text: value);

  ZorphyLens<TextNode, String?> get style =>
      const ZorphyLens<TextNode, String?>(
        path: TextNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static String? _getStyle(TextNode root) => root.style;

  static TextNode _setStyle(TextNode root, String? value) =>
      root.copyWith(style: value);

  ZorphyLens<TextNode, String?> get align =>
      const ZorphyLens<TextNode, String?>(
        path: TextNode.alignPointer,
        get: _getAlign,
        set: _setAlign,
      );

  static String? _getAlign(TextNode root) => root.align;

  static TextNode _setAlign(TextNode root, String? value) =>
      root.copyWith(align: value);

  ZorphyLens<TextNode, String?> get id => const ZorphyLens<TextNode, String?>(
    path: TextNode.idPointer,
    get: _getId,
    set: _setId,
  );

  static String? _getId(TextNode root) => root.id;

  static TextNode _setId(TextNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed lenses over [CardNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CardNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CardNodeLenses {
  const CardNodeLenses();

  ZorphyLens<CardNode, String?> get title =>
      const ZorphyLens<CardNode, String?>(
        path: CardNode.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static String? _getTitle(CardNode root) => root.title;

  static CardNode _setTitle(CardNode root, String? value) =>
      root.copyWith(title: value);

  ZorphyLens<CardNode, String?> get description =>
      const ZorphyLens<CardNode, String?>(
        path: CardNode.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static String? _getDescription(CardNode root) => root.description;

  static CardNode _setDescription(CardNode root, String? value) =>
      root.copyWith(description: value);

  ZorphyLens<CardNode, List<ShadNode>> get content =>
      const ZorphyLens<CardNode, List<ShadNode>>(
        path: CardNode.contentPointer,
        get: _getContent,
        set: _setContent,
      );

  static List<ShadNode> _getContent(CardNode root) => root.content;

  static CardNode _setContent(CardNode root, List<ShadNode> value) =>
      root.copyWith(content: value);

  ZorphyLens<CardNode, ShadNode?> get header =>
      const ZorphyLens<CardNode, ShadNode?>(
        path: CardNode.headerPointer,
        get: _getHeader,
        set: _setHeader,
      );

  static ShadNode? _getHeader(CardNode root) => root.header;

  static CardNode _setHeader(CardNode root, ShadNode? value) =>
      root.copyWith(header: value);

  ZorphyLens<CardNode, ShadNode?> get footer =>
      const ZorphyLens<CardNode, ShadNode?>(
        path: CardNode.footerPointer,
        get: _getFooter,
        set: _setFooter,
      );

  static ShadNode? _getFooter(CardNode root) => root.footer;

  static CardNode _setFooter(CardNode root, ShadNode? value) =>
      root.copyWith(footer: value);

  ZorphyLens<CardNode, String?> get id => const ZorphyLens<CardNode, String?>(
    path: CardNode.idPointer,
    get: _getId,
    set: _setId,
  );

  static String? _getId(CardNode root) => root.id;

  static CardNode _setId(CardNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed lenses over [CardHeaderNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CardHeaderNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CardHeaderNodeLenses {
  const CardHeaderNodeLenses();

  ZorphyLens<CardHeaderNode, String?> get title =>
      const ZorphyLens<CardHeaderNode, String?>(
        path: CardHeaderNode.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static String? _getTitle(CardHeaderNode root) => root.title;

  static CardHeaderNode _setTitle(CardHeaderNode root, String? value) =>
      root.copyWith(title: value);

  ZorphyLens<CardHeaderNode, String?> get description =>
      const ZorphyLens<CardHeaderNode, String?>(
        path: CardHeaderNode.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static String? _getDescription(CardHeaderNode root) => root.description;

  static CardHeaderNode _setDescription(CardHeaderNode root, String? value) =>
      root.copyWith(description: value);

  ZorphyLens<CardHeaderNode, String?> get id =>
      const ZorphyLens<CardHeaderNode, String?>(
        path: CardHeaderNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static String? _getId(CardHeaderNode root) => root.id;

  static CardHeaderNode _setId(CardHeaderNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed lenses over [CardFooterNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CardFooterNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CardFooterNodeLenses {
  const CardFooterNodeLenses();

  ZorphyLens<CardFooterNode, List<ShadNode>> get content =>
      const ZorphyLens<CardFooterNode, List<ShadNode>>(
        path: CardFooterNode.contentPointer,
        get: _getContent,
        set: _setContent,
      );

  static List<ShadNode> _getContent(CardFooterNode root) => root.content;

  static CardFooterNode _setContent(
    CardFooterNode root,
    List<ShadNode> value,
  ) => root.copyWith(content: value);

  ZorphyLens<CardFooterNode, String?> get id =>
      const ZorphyLens<CardFooterNode, String?>(
        path: CardFooterNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static String? _getId(CardFooterNode root) => root.id;

  static CardFooterNode _setId(CardFooterNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed lenses over [ProgressNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ProgressNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ProgressNodeLenses {
  const ProgressNodeLenses();

  ZorphyLens<ProgressNode, double> get value =>
      const ZorphyLens<ProgressNode, double>(
        path: ProgressNode.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static double _getValue(ProgressNode root) => root.value;

  static ProgressNode _setValue(ProgressNode root, double value) =>
      root.copyWith(value: value);

  ZorphyLens<ProgressNode, bool?> get indeterminate =>
      const ZorphyLens<ProgressNode, bool?>(
        path: ProgressNode.indeterminatePointer,
        get: _getIndeterminate,
        set: _setIndeterminate,
      );

  static bool? _getIndeterminate(ProgressNode root) => root.indeterminate;

  static ProgressNode _setIndeterminate(ProgressNode root, bool? value) =>
      root.copyWith(indeterminate: value);

  ZorphyLens<ProgressNode, String?> get id =>
      const ZorphyLens<ProgressNode, String?>(
        path: ProgressNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static String? _getId(ProgressNode root) => root.id;

  static ProgressNode _setId(ProgressNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed lenses over [SeparatorNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SeparatorNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SeparatorNodeLenses {
  const SeparatorNodeLenses();

  ZorphyLens<SeparatorNode, String?> get orientation =>
      const ZorphyLens<SeparatorNode, String?>(
        path: SeparatorNode.orientationPointer,
        get: _getOrientation,
        set: _setOrientation,
      );

  static String? _getOrientation(SeparatorNode root) => root.orientation;

  static SeparatorNode _setOrientation(SeparatorNode root, String? value) =>
      root.copyWith(orientation: value);

  ZorphyLens<SeparatorNode, String?> get id =>
      const ZorphyLens<SeparatorNode, String?>(
        path: SeparatorNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static String? _getId(SeparatorNode root) => root.id;

  static SeparatorNode _setId(SeparatorNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed lenses over [InputNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `InputNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class InputNodeLenses {
  const InputNodeLenses();

  ZorphyLens<InputNode, String?> get value =>
      const ZorphyLens<InputNode, String?>(
        path: InputNode.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static String? _getValue(InputNode root) => root.value;

  static InputNode _setValue(InputNode root, String? value) =>
      root.copyWith(value: value);

  ZorphyLens<InputNode, String?> get placeholder =>
      const ZorphyLens<InputNode, String?>(
        path: InputNode.placeholderPointer,
        get: _getPlaceholder,
        set: _setPlaceholder,
      );

  static String? _getPlaceholder(InputNode root) => root.placeholder;

  static InputNode _setPlaceholder(InputNode root, String? value) =>
      root.copyWith(placeholder: value);

  ZorphyLens<InputNode, String?> get label =>
      const ZorphyLens<InputNode, String?>(
        path: InputNode.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static String? _getLabel(InputNode root) => root.label;

  static InputNode _setLabel(InputNode root, String? value) =>
      root.copyWith(label: value);

  ZorphyLens<InputNode, String?> get helper =>
      const ZorphyLens<InputNode, String?>(
        path: InputNode.helperPointer,
        get: _getHelper,
        set: _setHelper,
      );

  static String? _getHelper(InputNode root) => root.helper;

  static InputNode _setHelper(InputNode root, String? value) =>
      root.copyWith(helper: value);

  ZorphyLens<InputNode, String?> get errorText =>
      const ZorphyLens<InputNode, String?>(
        path: InputNode.errorTextPointer,
        get: _getErrorText,
        set: _setErrorText,
      );

  static String? _getErrorText(InputNode root) => root.errorText;

  static InputNode _setErrorText(InputNode root, String? value) =>
      root.copyWith(errorText: value);

  ZorphyLens<InputNode, bool?> get enabled =>
      const ZorphyLens<InputNode, bool?>(
        path: InputNode.enabledPointer,
        get: _getEnabled,
        set: _setEnabled,
      );

  static bool? _getEnabled(InputNode root) => root.enabled;

  static InputNode _setEnabled(InputNode root, bool? value) =>
      root.copyWith(enabled: value);

  ZorphyLens<InputNode, bool?> get obscure =>
      const ZorphyLens<InputNode, bool?>(
        path: InputNode.obscurePointer,
        get: _getObscure,
        set: _setObscure,
      );

  static bool? _getObscure(InputNode root) => root.obscure;

  static InputNode _setObscure(InputNode root, bool? value) =>
      root.copyWith(obscure: value);

  ZorphyLens<InputNode, String?> get keyboard =>
      const ZorphyLens<InputNode, String?>(
        path: InputNode.keyboardPointer,
        get: _getKeyboard,
        set: _setKeyboard,
      );

  static String? _getKeyboard(InputNode root) => root.keyboard;

  static InputNode _setKeyboard(InputNode root, String? value) =>
      root.copyWith(keyboard: value);

  ZorphyLens<InputNode, ActionId?> get action =>
      const ZorphyLens<InputNode, ActionId?>(
        path: InputNode.actionPointer,
        get: _getAction,
        set: _setAction,
      );

  static ActionId? _getAction(InputNode root) => root.action;

  static InputNode _setAction(InputNode root, ActionId? value) =>
      root.copyWith(action: value);

  ZorphyLens<InputNode, String?> get id => const ZorphyLens<InputNode, String?>(
    path: InputNode.idPointer,
    get: _getId,
    set: _setId,
  );

  static String? _getId(InputNode root) => root.id;

  static InputNode _setId(InputNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed lenses over [SelectNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SelectNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SelectNodeLenses {
  const SelectNodeLenses();

  ZorphyLens<SelectNode, List<SelectOptionNode>> get options =>
      const ZorphyLens<SelectNode, List<SelectOptionNode>>(
        path: SelectNode.optionsPointer,
        get: _getOptions,
        set: _setOptions,
      );

  static List<SelectOptionNode> _getOptions(SelectNode root) => root.options;

  static SelectNode _setOptions(
    SelectNode root,
    List<SelectOptionNode> value,
  ) => root.copyWith(options: value);

  ZorphyLens<SelectNode, String?> get value =>
      const ZorphyLens<SelectNode, String?>(
        path: SelectNode.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static String? _getValue(SelectNode root) => root.value;

  static SelectNode _setValue(SelectNode root, String? value) =>
      root.copyWith(value: value);

  ZorphyLens<SelectNode, String?> get placeholder =>
      const ZorphyLens<SelectNode, String?>(
        path: SelectNode.placeholderPointer,
        get: _getPlaceholder,
        set: _setPlaceholder,
      );

  static String? _getPlaceholder(SelectNode root) => root.placeholder;

  static SelectNode _setPlaceholder(SelectNode root, String? value) =>
      root.copyWith(placeholder: value);

  ZorphyLens<SelectNode, String?> get label =>
      const ZorphyLens<SelectNode, String?>(
        path: SelectNode.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static String? _getLabel(SelectNode root) => root.label;

  static SelectNode _setLabel(SelectNode root, String? value) =>
      root.copyWith(label: value);

  ZorphyLens<SelectNode, bool?> get enabled =>
      const ZorphyLens<SelectNode, bool?>(
        path: SelectNode.enabledPointer,
        get: _getEnabled,
        set: _setEnabled,
      );

  static bool? _getEnabled(SelectNode root) => root.enabled;

  static SelectNode _setEnabled(SelectNode root, bool? value) =>
      root.copyWith(enabled: value);

  ZorphyLens<SelectNode, String?> get id =>
      const ZorphyLens<SelectNode, String?>(
        path: SelectNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static String? _getId(SelectNode root) => root.id;

  static SelectNode _setId(SelectNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed lenses over [SelectOptionNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SelectOptionNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SelectOptionNodeLenses {
  const SelectOptionNodeLenses();

  ZorphyLens<SelectOptionNode, String> get value =>
      const ZorphyLens<SelectOptionNode, String>(
        path: SelectOptionNode.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static String _getValue(SelectOptionNode root) => root.value;

  static SelectOptionNode _setValue(SelectOptionNode root, String value) =>
      root.copyWith(value: value);

  ZorphyLens<SelectOptionNode, String> get label =>
      const ZorphyLens<SelectOptionNode, String>(
        path: SelectOptionNode.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static String _getLabel(SelectOptionNode root) => root.label;

  static SelectOptionNode _setLabel(SelectOptionNode root, String value) =>
      root.copyWith(label: value);

  ZorphyLens<SelectOptionNode, bool?> get enabled =>
      const ZorphyLens<SelectOptionNode, bool?>(
        path: SelectOptionNode.enabledPointer,
        get: _getEnabled,
        set: _setEnabled,
      );

  static bool? _getEnabled(SelectOptionNode root) => root.enabled;

  static SelectOptionNode _setEnabled(SelectOptionNode root, bool? value) =>
      root.copyWith(enabled: value);

  ZorphyLens<SelectOptionNode, String?> get id =>
      const ZorphyLens<SelectOptionNode, String?>(
        path: SelectOptionNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static String? _getId(SelectOptionNode root) => root.id;

  static SelectOptionNode _setId(SelectOptionNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed lenses over [CheckboxNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CheckboxNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CheckboxNodeLenses {
  const CheckboxNodeLenses();

  ZorphyLens<CheckboxNode, bool?> get value =>
      const ZorphyLens<CheckboxNode, bool?>(
        path: CheckboxNode.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static bool? _getValue(CheckboxNode root) => root.value;

  static CheckboxNode _setValue(CheckboxNode root, bool? value) =>
      root.copyWith(value: value);

  ZorphyLens<CheckboxNode, String?> get label =>
      const ZorphyLens<CheckboxNode, String?>(
        path: CheckboxNode.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static String? _getLabel(CheckboxNode root) => root.label;

  static CheckboxNode _setLabel(CheckboxNode root, String? value) =>
      root.copyWith(label: value);

  ZorphyLens<CheckboxNode, bool?> get enabled =>
      const ZorphyLens<CheckboxNode, bool?>(
        path: CheckboxNode.enabledPointer,
        get: _getEnabled,
        set: _setEnabled,
      );

  static bool? _getEnabled(CheckboxNode root) => root.enabled;

  static CheckboxNode _setEnabled(CheckboxNode root, bool? value) =>
      root.copyWith(enabled: value);

  ZorphyLens<CheckboxNode, ActionId?> get action =>
      const ZorphyLens<CheckboxNode, ActionId?>(
        path: CheckboxNode.actionPointer,
        get: _getAction,
        set: _setAction,
      );

  static ActionId? _getAction(CheckboxNode root) => root.action;

  static CheckboxNode _setAction(CheckboxNode root, ActionId? value) =>
      root.copyWith(action: value);

  ZorphyLens<CheckboxNode, String?> get id =>
      const ZorphyLens<CheckboxNode, String?>(
        path: CheckboxNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static String? _getId(CheckboxNode root) => root.id;

  static CheckboxNode _setId(CheckboxNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed lenses over [SwitchNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SwitchNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SwitchNodeLenses {
  const SwitchNodeLenses();

  ZorphyLens<SwitchNode, bool?> get value =>
      const ZorphyLens<SwitchNode, bool?>(
        path: SwitchNode.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static bool? _getValue(SwitchNode root) => root.value;

  static SwitchNode _setValue(SwitchNode root, bool? value) =>
      root.copyWith(value: value);

  ZorphyLens<SwitchNode, String?> get label =>
      const ZorphyLens<SwitchNode, String?>(
        path: SwitchNode.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static String? _getLabel(SwitchNode root) => root.label;

  static SwitchNode _setLabel(SwitchNode root, String? value) =>
      root.copyWith(label: value);

  ZorphyLens<SwitchNode, bool?> get enabled =>
      const ZorphyLens<SwitchNode, bool?>(
        path: SwitchNode.enabledPointer,
        get: _getEnabled,
        set: _setEnabled,
      );

  static bool? _getEnabled(SwitchNode root) => root.enabled;

  static SwitchNode _setEnabled(SwitchNode root, bool? value) =>
      root.copyWith(enabled: value);

  ZorphyLens<SwitchNode, ActionId?> get action =>
      const ZorphyLens<SwitchNode, ActionId?>(
        path: SwitchNode.actionPointer,
        get: _getAction,
        set: _setAction,
      );

  static ActionId? _getAction(SwitchNode root) => root.action;

  static SwitchNode _setAction(SwitchNode root, ActionId? value) =>
      root.copyWith(action: value);

  ZorphyLens<SwitchNode, String?> get id =>
      const ZorphyLens<SwitchNode, String?>(
        path: SwitchNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static String? _getId(SwitchNode root) => root.id;

  static SwitchNode _setId(SwitchNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed lenses over [RadioGroupNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `RadioGroupNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RadioGroupNodeLenses {
  const RadioGroupNodeLenses();

  ZorphyLens<RadioGroupNode, List<RadioOptionNode>> get options =>
      const ZorphyLens<RadioGroupNode, List<RadioOptionNode>>(
        path: RadioGroupNode.optionsPointer,
        get: _getOptions,
        set: _setOptions,
      );

  static List<RadioOptionNode> _getOptions(RadioGroupNode root) => root.options;

  static RadioGroupNode _setOptions(
    RadioGroupNode root,
    List<RadioOptionNode> value,
  ) => root.copyWith(options: value);

  ZorphyLens<RadioGroupNode, String?> get value =>
      const ZorphyLens<RadioGroupNode, String?>(
        path: RadioGroupNode.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static String? _getValue(RadioGroupNode root) => root.value;

  static RadioGroupNode _setValue(RadioGroupNode root, String? value) =>
      root.copyWith(value: value);

  ZorphyLens<RadioGroupNode, bool?> get enabled =>
      const ZorphyLens<RadioGroupNode, bool?>(
        path: RadioGroupNode.enabledPointer,
        get: _getEnabled,
        set: _setEnabled,
      );

  static bool? _getEnabled(RadioGroupNode root) => root.enabled;

  static RadioGroupNode _setEnabled(RadioGroupNode root, bool? value) =>
      root.copyWith(enabled: value);

  ZorphyLens<RadioGroupNode, ActionId?> get action =>
      const ZorphyLens<RadioGroupNode, ActionId?>(
        path: RadioGroupNode.actionPointer,
        get: _getAction,
        set: _setAction,
      );

  static ActionId? _getAction(RadioGroupNode root) => root.action;

  static RadioGroupNode _setAction(RadioGroupNode root, ActionId? value) =>
      root.copyWith(action: value);

  ZorphyLens<RadioGroupNode, String?> get id =>
      const ZorphyLens<RadioGroupNode, String?>(
        path: RadioGroupNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static String? _getId(RadioGroupNode root) => root.id;

  static RadioGroupNode _setId(RadioGroupNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed lenses over [RadioOptionNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `RadioOptionNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RadioOptionNodeLenses {
  const RadioOptionNodeLenses();

  ZorphyLens<RadioOptionNode, String> get value =>
      const ZorphyLens<RadioOptionNode, String>(
        path: RadioOptionNode.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static String _getValue(RadioOptionNode root) => root.value;

  static RadioOptionNode _setValue(RadioOptionNode root, String value) =>
      root.copyWith(value: value);

  ZorphyLens<RadioOptionNode, String> get label =>
      const ZorphyLens<RadioOptionNode, String>(
        path: RadioOptionNode.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static String _getLabel(RadioOptionNode root) => root.label;

  static RadioOptionNode _setLabel(RadioOptionNode root, String value) =>
      root.copyWith(label: value);

  ZorphyLens<RadioOptionNode, bool?> get enabled =>
      const ZorphyLens<RadioOptionNode, bool?>(
        path: RadioOptionNode.enabledPointer,
        get: _getEnabled,
        set: _setEnabled,
      );

  static bool? _getEnabled(RadioOptionNode root) => root.enabled;

  static RadioOptionNode _setEnabled(RadioOptionNode root, bool? value) =>
      root.copyWith(enabled: value);

  ZorphyLens<RadioOptionNode, String?> get id =>
      const ZorphyLens<RadioOptionNode, String?>(
        path: RadioOptionNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static String? _getId(RadioOptionNode root) => root.id;

  static RadioOptionNode _setId(RadioOptionNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed lenses over [FormItemNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `FormItemNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class FormItemNodeLenses {
  const FormItemNodeLenses();

  ZorphyLens<FormItemNode, String> get label =>
      const ZorphyLens<FormItemNode, String>(
        path: FormItemNode.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static String _getLabel(FormItemNode root) => root.label;

  static FormItemNode _setLabel(FormItemNode root, String value) =>
      root.copyWith(label: value);

  ZorphyLens<FormItemNode, ShadNode> get field =>
      const ZorphyLens<FormItemNode, ShadNode>(
        path: FormItemNode.fieldPointer,
        get: _getField,
        set: _setField,
      );

  static ShadNode _getField(FormItemNode root) => root.field;

  static FormItemNode _setField(FormItemNode root, ShadNode value) =>
      root.copyWith(field: value);

  ZorphyLens<FormItemNode, String?> get helper =>
      const ZorphyLens<FormItemNode, String?>(
        path: FormItemNode.helperPointer,
        get: _getHelper,
        set: _setHelper,
      );

  static String? _getHelper(FormItemNode root) => root.helper;

  static FormItemNode _setHelper(FormItemNode root, String? value) =>
      root.copyWith(helper: value);

  ZorphyLens<FormItemNode, String?> get errorText =>
      const ZorphyLens<FormItemNode, String?>(
        path: FormItemNode.errorTextPointer,
        get: _getErrorText,
        set: _setErrorText,
      );

  static String? _getErrorText(FormItemNode root) => root.errorText;

  static FormItemNode _setErrorText(FormItemNode root, String? value) =>
      root.copyWith(errorText: value);

  ZorphyLens<FormItemNode, bool?> get required_ =>
      const ZorphyLens<FormItemNode, bool?>(
        path: FormItemNode.required_Pointer,
        get: _getRequired_,
        set: _setRequired_,
      );

  static bool? _getRequired_(FormItemNode root) => root.required_;

  static FormItemNode _setRequired_(FormItemNode root, bool? value) =>
      root.copyWith(required_: value);

  ZorphyLens<FormItemNode, String?> get id =>
      const ZorphyLens<FormItemNode, String?>(
        path: FormItemNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static String? _getId(FormItemNode root) => root.id;

  static FormItemNode _setId(FormItemNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed lenses over [TabsNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `TabsNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class TabsNodeLenses {
  const TabsNodeLenses();

  ZorphyLens<TabsNode, List<TabNode>> get tabs =>
      const ZorphyLens<TabsNode, List<TabNode>>(
        path: TabsNode.tabsPointer,
        get: _getTabs,
        set: _setTabs,
      );

  static List<TabNode> _getTabs(TabsNode root) => root.tabs;

  static TabsNode _setTabs(TabsNode root, List<TabNode> value) =>
      root.copyWith(tabs: value);

  ZorphyLens<TabsNode, List<TabPaneNode>> get panes =>
      const ZorphyLens<TabsNode, List<TabPaneNode>>(
        path: TabsNode.panesPointer,
        get: _getPanes,
        set: _setPanes,
      );

  static List<TabPaneNode> _getPanes(TabsNode root) => root.panes;

  static TabsNode _setPanes(TabsNode root, List<TabPaneNode> value) =>
      root.copyWith(panes: value);

  ZorphyLens<TabsNode, String?> get value =>
      const ZorphyLens<TabsNode, String?>(
        path: TabsNode.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static String? _getValue(TabsNode root) => root.value;

  static TabsNode _setValue(TabsNode root, String? value) =>
      root.copyWith(value: value);

  ZorphyLens<TabsNode, ActionId?> get action =>
      const ZorphyLens<TabsNode, ActionId?>(
        path: TabsNode.actionPointer,
        get: _getAction,
        set: _setAction,
      );

  static ActionId? _getAction(TabsNode root) => root.action;

  static TabsNode _setAction(TabsNode root, ActionId? value) =>
      root.copyWith(action: value);

  ZorphyLens<TabsNode, String?> get id => const ZorphyLens<TabsNode, String?>(
    path: TabsNode.idPointer,
    get: _getId,
    set: _setId,
  );

  static String? _getId(TabsNode root) => root.id;

  static TabsNode _setId(TabsNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed lenses over [TabNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `TabNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class TabNodeLenses {
  const TabNodeLenses();

  ZorphyLens<TabNode, String> get value => const ZorphyLens<TabNode, String>(
    path: TabNode.valuePointer,
    get: _getValue,
    set: _setValue,
  );

  static String _getValue(TabNode root) => root.value;

  static TabNode _setValue(TabNode root, String value) =>
      root.copyWith(value: value);

  ZorphyLens<TabNode, String> get label => const ZorphyLens<TabNode, String>(
    path: TabNode.labelPointer,
    get: _getLabel,
    set: _setLabel,
  );

  static String _getLabel(TabNode root) => root.label;

  static TabNode _setLabel(TabNode root, String value) =>
      root.copyWith(label: value);

  ZorphyLens<TabNode, bool?> get enabled => const ZorphyLens<TabNode, bool?>(
    path: TabNode.enabledPointer,
    get: _getEnabled,
    set: _setEnabled,
  );

  static bool? _getEnabled(TabNode root) => root.enabled;

  static TabNode _setEnabled(TabNode root, bool? value) =>
      root.copyWith(enabled: value);

  ZorphyLens<TabNode, ActionId?> get action =>
      const ZorphyLens<TabNode, ActionId?>(
        path: TabNode.actionPointer,
        get: _getAction,
        set: _setAction,
      );

  static ActionId? _getAction(TabNode root) => root.action;

  static TabNode _setAction(TabNode root, ActionId? value) =>
      root.copyWith(action: value);

  ZorphyLens<TabNode, String?> get id => const ZorphyLens<TabNode, String?>(
    path: TabNode.idPointer,
    get: _getId,
    set: _setId,
  );

  static String? _getId(TabNode root) => root.id;

  static TabNode _setId(TabNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed lenses over [TabPaneNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `TabPaneNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class TabPaneNodeLenses {
  const TabPaneNodeLenses();

  ZorphyLens<TabPaneNode, String> get value =>
      const ZorphyLens<TabPaneNode, String>(
        path: TabPaneNode.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static String _getValue(TabPaneNode root) => root.value;

  static TabPaneNode _setValue(TabPaneNode root, String value) =>
      root.copyWith(value: value);

  ZorphyLens<TabPaneNode, List<ShadNode>> get content =>
      const ZorphyLens<TabPaneNode, List<ShadNode>>(
        path: TabPaneNode.contentPointer,
        get: _getContent,
        set: _setContent,
      );

  static List<ShadNode> _getContent(TabPaneNode root) => root.content;

  static TabPaneNode _setContent(TabPaneNode root, List<ShadNode> value) =>
      root.copyWith(content: value);

  ZorphyLens<TabPaneNode, String?> get id =>
      const ZorphyLens<TabPaneNode, String?>(
        path: TabPaneNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static String? _getId(TabPaneNode root) => root.id;

  static TabPaneNode _setId(TabPaneNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed lenses over [TooltipNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `TooltipNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class TooltipNodeLenses {
  const TooltipNodeLenses();

  ZorphyLens<TooltipNode, String> get message =>
      const ZorphyLens<TooltipNode, String>(
        path: TooltipNode.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static String _getMessage(TooltipNode root) => root.message;

  static TooltipNode _setMessage(TooltipNode root, String value) =>
      root.copyWith(message: value);

  ZorphyLens<TooltipNode, ShadNode?> get child =>
      const ZorphyLens<TooltipNode, ShadNode?>(
        path: TooltipNode.childPointer,
        get: _getChild,
        set: _setChild,
      );

  static ShadNode? _getChild(TooltipNode root) => root.child;

  static TooltipNode _setChild(TooltipNode root, ShadNode? value) =>
      root.copyWith(child: value);

  ZorphyLens<TooltipNode, String?> get id =>
      const ZorphyLens<TooltipNode, String?>(
        path: TooltipNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static String? _getId(TooltipNode root) => root.id;

  static TooltipNode _setId(TooltipNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed lenses over [SheetNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SheetNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SheetNodeLenses {
  const SheetNodeLenses();

  ZorphyLens<SheetNode, String?> get side =>
      const ZorphyLens<SheetNode, String?>(
        path: SheetNode.sidePointer,
        get: _getSide,
        set: _setSide,
      );

  static String? _getSide(SheetNode root) => root.side;

  static SheetNode _setSide(SheetNode root, String? value) =>
      root.copyWith(side: value);

  ZorphyLens<SheetNode, String?> get title =>
      const ZorphyLens<SheetNode, String?>(
        path: SheetNode.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static String? _getTitle(SheetNode root) => root.title;

  static SheetNode _setTitle(SheetNode root, String? value) =>
      root.copyWith(title: value);

  ZorphyLens<SheetNode, String?> get description =>
      const ZorphyLens<SheetNode, String?>(
        path: SheetNode.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static String? _getDescription(SheetNode root) => root.description;

  static SheetNode _setDescription(SheetNode root, String? value) =>
      root.copyWith(description: value);

  ZorphyLens<SheetNode, bool?> get open => const ZorphyLens<SheetNode, bool?>(
    path: SheetNode.openPointer,
    get: _getOpen,
    set: _setOpen,
  );

  static bool? _getOpen(SheetNode root) => root.open;

  static SheetNode _setOpen(SheetNode root, bool? value) =>
      root.copyWith(open: value);

  ZorphyLens<SheetNode, List<ShadNode>> get content =>
      const ZorphyLens<SheetNode, List<ShadNode>>(
        path: SheetNode.contentPointer,
        get: _getContent,
        set: _setContent,
      );

  static List<ShadNode> _getContent(SheetNode root) => root.content;

  static SheetNode _setContent(SheetNode root, List<ShadNode> value) =>
      root.copyWith(content: value);

  ZorphyLens<SheetNode, ShadNode?> get trigger =>
      const ZorphyLens<SheetNode, ShadNode?>(
        path: SheetNode.triggerPointer,
        get: _getTrigger,
        set: _setTrigger,
      );

  static ShadNode? _getTrigger(SheetNode root) => root.trigger;

  static SheetNode _setTrigger(SheetNode root, ShadNode? value) =>
      root.copyWith(trigger: value);

  ZorphyLens<SheetNode, ActionId?> get action =>
      const ZorphyLens<SheetNode, ActionId?>(
        path: SheetNode.actionPointer,
        get: _getAction,
        set: _setAction,
      );

  static ActionId? _getAction(SheetNode root) => root.action;

  static SheetNode _setAction(SheetNode root, ActionId? value) =>
      root.copyWith(action: value);

  ZorphyLens<SheetNode, String?> get id => const ZorphyLens<SheetNode, String?>(
    path: SheetNode.idPointer,
    get: _getId,
    set: _setId,
  );

  static String? _getId(SheetNode root) => root.id;

  static SheetNode _setId(SheetNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed lenses over [DialogNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `DialogNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class DialogNodeLenses {
  const DialogNodeLenses();

  ZorphyLens<DialogNode, String?> get title =>
      const ZorphyLens<DialogNode, String?>(
        path: DialogNode.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static String? _getTitle(DialogNode root) => root.title;

  static DialogNode _setTitle(DialogNode root, String? value) =>
      root.copyWith(title: value);

  ZorphyLens<DialogNode, String?> get description =>
      const ZorphyLens<DialogNode, String?>(
        path: DialogNode.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static String? _getDescription(DialogNode root) => root.description;

  static DialogNode _setDescription(DialogNode root, String? value) =>
      root.copyWith(description: value);

  ZorphyLens<DialogNode, bool?> get open => const ZorphyLens<DialogNode, bool?>(
    path: DialogNode.openPointer,
    get: _getOpen,
    set: _setOpen,
  );

  static bool? _getOpen(DialogNode root) => root.open;

  static DialogNode _setOpen(DialogNode root, bool? value) =>
      root.copyWith(open: value);

  ZorphyLens<DialogNode, List<ButtonNode>> get actions =>
      const ZorphyLens<DialogNode, List<ButtonNode>>(
        path: DialogNode.actionsPointer,
        get: _getActions,
        set: _setActions,
      );

  static List<ButtonNode> _getActions(DialogNode root) => root.actions;

  static DialogNode _setActions(DialogNode root, List<ButtonNode> value) =>
      root.copyWith(actions: value);

  ZorphyLens<DialogNode, List<ShadNode>> get content =>
      const ZorphyLens<DialogNode, List<ShadNode>>(
        path: DialogNode.contentPointer,
        get: _getContent,
        set: _setContent,
      );

  static List<ShadNode> _getContent(DialogNode root) => root.content;

  static DialogNode _setContent(DialogNode root, List<ShadNode> value) =>
      root.copyWith(content: value);

  ZorphyLens<DialogNode, ShadNode?> get trigger =>
      const ZorphyLens<DialogNode, ShadNode?>(
        path: DialogNode.triggerPointer,
        get: _getTrigger,
        set: _setTrigger,
      );

  static ShadNode? _getTrigger(DialogNode root) => root.trigger;

  static DialogNode _setTrigger(DialogNode root, ShadNode? value) =>
      root.copyWith(trigger: value);

  ZorphyLens<DialogNode, ActionId?> get action =>
      const ZorphyLens<DialogNode, ActionId?>(
        path: DialogNode.actionPointer,
        get: _getAction,
        set: _setAction,
      );

  static ActionId? _getAction(DialogNode root) => root.action;

  static DialogNode _setAction(DialogNode root, ActionId? value) =>
      root.copyWith(action: value);

  ZorphyLens<DialogNode, String?> get id =>
      const ZorphyLens<DialogNode, String?>(
        path: DialogNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static String? _getId(DialogNode root) => root.id;

  static DialogNode _setId(DialogNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed lenses over [PopoverNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `PopoverNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class PopoverNodeLenses {
  const PopoverNodeLenses();

  ZorphyLens<PopoverNode, bool?> get open =>
      const ZorphyLens<PopoverNode, bool?>(
        path: PopoverNode.openPointer,
        get: _getOpen,
        set: _setOpen,
      );

  static bool? _getOpen(PopoverNode root) => root.open;

  static PopoverNode _setOpen(PopoverNode root, bool? value) =>
      root.copyWith(open: value);

  ZorphyLens<PopoverNode, List<ShadNode>> get content =>
      const ZorphyLens<PopoverNode, List<ShadNode>>(
        path: PopoverNode.contentPointer,
        get: _getContent,
        set: _setContent,
      );

  static List<ShadNode> _getContent(PopoverNode root) => root.content;

  static PopoverNode _setContent(PopoverNode root, List<ShadNode> value) =>
      root.copyWith(content: value);

  ZorphyLens<PopoverNode, ShadNode?> get trigger =>
      const ZorphyLens<PopoverNode, ShadNode?>(
        path: PopoverNode.triggerPointer,
        get: _getTrigger,
        set: _setTrigger,
      );

  static ShadNode? _getTrigger(PopoverNode root) => root.trigger;

  static PopoverNode _setTrigger(PopoverNode root, ShadNode? value) =>
      root.copyWith(trigger: value);

  ZorphyLens<PopoverNode, ActionId?> get action =>
      const ZorphyLens<PopoverNode, ActionId?>(
        path: PopoverNode.actionPointer,
        get: _getAction,
        set: _setAction,
      );

  static ActionId? _getAction(PopoverNode root) => root.action;

  static PopoverNode _setAction(PopoverNode root, ActionId? value) =>
      root.copyWith(action: value);

  ZorphyLens<PopoverNode, String?> get id =>
      const ZorphyLens<PopoverNode, String?>(
        path: PopoverNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static String? _getId(PopoverNode root) => root.id;

  static PopoverNode _setId(PopoverNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed lenses over [ToastNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ToastNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ToastNodeLenses {
  const ToastNodeLenses();

  ZorphyLens<ToastNode, String> get title =>
      const ZorphyLens<ToastNode, String>(
        path: ToastNode.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static String _getTitle(ToastNode root) => root.title;

  static ToastNode _setTitle(ToastNode root, String value) =>
      root.copyWith(title: value);

  ZorphyLens<ToastNode, String?> get description =>
      const ZorphyLens<ToastNode, String?>(
        path: ToastNode.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static String? _getDescription(ToastNode root) => root.description;

  static ToastNode _setDescription(ToastNode root, String? value) =>
      root.copyWith(description: value);

  ZorphyLens<ToastNode, String?> get variant =>
      const ZorphyLens<ToastNode, String?>(
        path: ToastNode.variantPointer,
        get: _getVariant,
        set: _setVariant,
      );

  static String? _getVariant(ToastNode root) => root.variant;

  static ToastNode _setVariant(ToastNode root, String? value) =>
      root.copyWith(variant: value);

  ZorphyLens<ToastNode, ActionId?> get action =>
      const ZorphyLens<ToastNode, ActionId?>(
        path: ToastNode.actionPointer,
        get: _getAction,
        set: _setAction,
      );

  static ActionId? _getAction(ToastNode root) => root.action;

  static ToastNode _setAction(ToastNode root, ActionId? value) =>
      root.copyWith(action: value);

  ZorphyLens<ToastNode, String?> get id => const ZorphyLens<ToastNode, String?>(
    path: ToastNode.idPointer,
    get: _getId,
    set: _setId,
  );

  static String? _getId(ToastNode root) => root.id;

  static ToastNode _setId(ToastNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed lenses over [RowNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `RowNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RowNodeLenses {
  const RowNodeLenses();

  ZorphyLens<RowNode, List<ShadNode>> get children =>
      const ZorphyLens<RowNode, List<ShadNode>>(
        path: RowNode.childrenPointer,
        get: _getChildren,
        set: _setChildren,
      );

  static List<ShadNode> _getChildren(RowNode root) => root.children;

  static RowNode _setChildren(RowNode root, List<ShadNode> value) =>
      root.copyWith(children: value);

  ZorphyLens<RowNode, String?> get mainAxisAlignment =>
      const ZorphyLens<RowNode, String?>(
        path: RowNode.mainAxisAlignmentPointer,
        get: _getMainAxisAlignment,
        set: _setMainAxisAlignment,
      );

  static String? _getMainAxisAlignment(RowNode root) => root.mainAxisAlignment;

  static RowNode _setMainAxisAlignment(RowNode root, String? value) =>
      root.copyWith(mainAxisAlignment: value);

  ZorphyLens<RowNode, String?> get crossAxisAlignment =>
      const ZorphyLens<RowNode, String?>(
        path: RowNode.crossAxisAlignmentPointer,
        get: _getCrossAxisAlignment,
        set: _setCrossAxisAlignment,
      );

  static String? _getCrossAxisAlignment(RowNode root) =>
      root.crossAxisAlignment;

  static RowNode _setCrossAxisAlignment(RowNode root, String? value) =>
      root.copyWith(crossAxisAlignment: value);

  ZorphyLens<RowNode, double?> get gap => const ZorphyLens<RowNode, double?>(
    path: RowNode.gapPointer,
    get: _getGap,
    set: _setGap,
  );

  static double? _getGap(RowNode root) => root.gap;

  static RowNode _setGap(RowNode root, double? value) =>
      root.copyWith(gap: value);

  ZorphyLens<RowNode, String?> get id => const ZorphyLens<RowNode, String?>(
    path: RowNode.idPointer,
    get: _getId,
    set: _setId,
  );

  static String? _getId(RowNode root) => root.id;

  static RowNode _setId(RowNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed lenses over [ColumnNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ColumnNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ColumnNodeLenses {
  const ColumnNodeLenses();

  ZorphyLens<ColumnNode, List<ShadNode>> get children =>
      const ZorphyLens<ColumnNode, List<ShadNode>>(
        path: ColumnNode.childrenPointer,
        get: _getChildren,
        set: _setChildren,
      );

  static List<ShadNode> _getChildren(ColumnNode root) => root.children;

  static ColumnNode _setChildren(ColumnNode root, List<ShadNode> value) =>
      root.copyWith(children: value);

  ZorphyLens<ColumnNode, String?> get mainAxisAlignment =>
      const ZorphyLens<ColumnNode, String?>(
        path: ColumnNode.mainAxisAlignmentPointer,
        get: _getMainAxisAlignment,
        set: _setMainAxisAlignment,
      );

  static String? _getMainAxisAlignment(ColumnNode root) =>
      root.mainAxisAlignment;

  static ColumnNode _setMainAxisAlignment(ColumnNode root, String? value) =>
      root.copyWith(mainAxisAlignment: value);

  ZorphyLens<ColumnNode, String?> get crossAxisAlignment =>
      const ZorphyLens<ColumnNode, String?>(
        path: ColumnNode.crossAxisAlignmentPointer,
        get: _getCrossAxisAlignment,
        set: _setCrossAxisAlignment,
      );

  static String? _getCrossAxisAlignment(ColumnNode root) =>
      root.crossAxisAlignment;

  static ColumnNode _setCrossAxisAlignment(ColumnNode root, String? value) =>
      root.copyWith(crossAxisAlignment: value);

  ZorphyLens<ColumnNode, double?> get gap =>
      const ZorphyLens<ColumnNode, double?>(
        path: ColumnNode.gapPointer,
        get: _getGap,
        set: _setGap,
      );

  static double? _getGap(ColumnNode root) => root.gap;

  static ColumnNode _setGap(ColumnNode root, double? value) =>
      root.copyWith(gap: value);

  ZorphyLens<ColumnNode, String?> get id =>
      const ZorphyLens<ColumnNode, String?>(
        path: ColumnNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static String? _getId(ColumnNode root) => root.id;

  static ColumnNode _setId(ColumnNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed lenses over [StackNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `StackNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class StackNodeLenses {
  const StackNodeLenses();

  ZorphyLens<StackNode, List<ShadNode>> get children =>
      const ZorphyLens<StackNode, List<ShadNode>>(
        path: StackNode.childrenPointer,
        get: _getChildren,
        set: _setChildren,
      );

  static List<ShadNode> _getChildren(StackNode root) => root.children;

  static StackNode _setChildren(StackNode root, List<ShadNode> value) =>
      root.copyWith(children: value);

  ZorphyLens<StackNode, String?> get alignment =>
      const ZorphyLens<StackNode, String?>(
        path: StackNode.alignmentPointer,
        get: _getAlignment,
        set: _setAlignment,
      );

  static String? _getAlignment(StackNode root) => root.alignment;

  static StackNode _setAlignment(StackNode root, String? value) =>
      root.copyWith(alignment: value);

  ZorphyLens<StackNode, String?> get id => const ZorphyLens<StackNode, String?>(
    path: StackNode.idPointer,
    get: _getId,
    set: _setId,
  );

  static String? _getId(StackNode root) => root.id;

  static StackNode _setId(StackNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed lenses over [PaddingNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `PaddingNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class PaddingNodeLenses {
  const PaddingNodeLenses();

  ZorphyLens<PaddingNode, PaddingSpec> get padding =>
      const ZorphyLens<PaddingNode, PaddingSpec>(
        path: PaddingNode.paddingPointer,
        get: _getPadding,
        set: _setPadding,
      );

  static PaddingSpec _getPadding(PaddingNode root) => root.padding;

  static PaddingNode _setPadding(PaddingNode root, PaddingSpec value) =>
      root.copyWith(padding: value);

  ZorphyLens<PaddingNode, ShadNode?> get child =>
      const ZorphyLens<PaddingNode, ShadNode?>(
        path: PaddingNode.childPointer,
        get: _getChild,
        set: _setChild,
      );

  static ShadNode? _getChild(PaddingNode root) => root.child;

  static PaddingNode _setChild(PaddingNode root, ShadNode? value) =>
      root.copyWith(child: value);

  ZorphyLens<PaddingNode, String?> get id =>
      const ZorphyLens<PaddingNode, String?>(
        path: PaddingNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static String? _getId(PaddingNode root) => root.id;

  static PaddingNode _setId(PaddingNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed lenses over [ExpandedNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ExpandedNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ExpandedNodeLenses {
  const ExpandedNodeLenses();

  ZorphyLens<ExpandedNode, ShadNode> get child =>
      const ZorphyLens<ExpandedNode, ShadNode>(
        path: ExpandedNode.childPointer,
        get: _getChild,
        set: _setChild,
      );

  static ShadNode _getChild(ExpandedNode root) => root.child;

  static ExpandedNode _setChild(ExpandedNode root, ShadNode value) =>
      root.copyWith(child: value);

  ZorphyLens<ExpandedNode, int?> get flex =>
      const ZorphyLens<ExpandedNode, int?>(
        path: ExpandedNode.flexPointer,
        get: _getFlex,
        set: _setFlex,
      );

  static int? _getFlex(ExpandedNode root) => root.flex;

  static ExpandedNode _setFlex(ExpandedNode root, int? value) =>
      root.copyWith(flex: value);

  ZorphyLens<ExpandedNode, String?> get id =>
      const ZorphyLens<ExpandedNode, String?>(
        path: ExpandedNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static String? _getId(ExpandedNode root) => root.id;

  static ExpandedNode _setId(ExpandedNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed lenses over [SizedBoxNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SizedBoxNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SizedBoxNodeLenses {
  const SizedBoxNodeLenses();

  ZorphyLens<SizedBoxNode, ShadNode?> get child =>
      const ZorphyLens<SizedBoxNode, ShadNode?>(
        path: SizedBoxNode.childPointer,
        get: _getChild,
        set: _setChild,
      );

  static ShadNode? _getChild(SizedBoxNode root) => root.child;

  static SizedBoxNode _setChild(SizedBoxNode root, ShadNode? value) =>
      root.copyWith(child: value);

  ZorphyLens<SizedBoxNode, double?> get width =>
      const ZorphyLens<SizedBoxNode, double?>(
        path: SizedBoxNode.widthPointer,
        get: _getWidth,
        set: _setWidth,
      );

  static double? _getWidth(SizedBoxNode root) => root.width;

  static SizedBoxNode _setWidth(SizedBoxNode root, double? value) =>
      root.copyWith(width: value);

  ZorphyLens<SizedBoxNode, double?> get height =>
      const ZorphyLens<SizedBoxNode, double?>(
        path: SizedBoxNode.heightPointer,
        get: _getHeight,
        set: _setHeight,
      );

  static double? _getHeight(SizedBoxNode root) => root.height;

  static SizedBoxNode _setHeight(SizedBoxNode root, double? value) =>
      root.copyWith(height: value);

  ZorphyLens<SizedBoxNode, String?> get id =>
      const ZorphyLens<SizedBoxNode, String?>(
        path: SizedBoxNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static String? _getId(SizedBoxNode root) => root.id;

  static SizedBoxNode _setId(SizedBoxNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed lenses over [ListViewNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ListViewNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ListViewNodeLenses {
  const ListViewNodeLenses();

  ZorphyLens<ListViewNode, List<ShadNode>> get children =>
      const ZorphyLens<ListViewNode, List<ShadNode>>(
        path: ListViewNode.childrenPointer,
        get: _getChildren,
        set: _setChildren,
      );

  static List<ShadNode> _getChildren(ListViewNode root) => root.children;

  static ListViewNode _setChildren(ListViewNode root, List<ShadNode> value) =>
      root.copyWith(children: value);

  ZorphyLens<ListViewNode, double?> get spacing =>
      const ZorphyLens<ListViewNode, double?>(
        path: ListViewNode.spacingPointer,
        get: _getSpacing,
        set: _setSpacing,
      );

  static double? _getSpacing(ListViewNode root) => root.spacing;

  static ListViewNode _setSpacing(ListViewNode root, double? value) =>
      root.copyWith(spacing: value);

  ZorphyLens<ListViewNode, bool?> get shrinkWrap =>
      const ZorphyLens<ListViewNode, bool?>(
        path: ListViewNode.shrinkWrapPointer,
        get: _getShrinkWrap,
        set: _setShrinkWrap,
      );

  static bool? _getShrinkWrap(ListViewNode root) => root.shrinkWrap;

  static ListViewNode _setShrinkWrap(ListViewNode root, bool? value) =>
      root.copyWith(shrinkWrap: value);

  ZorphyLens<ListViewNode, bool?> get reverse =>
      const ZorphyLens<ListViewNode, bool?>(
        path: ListViewNode.reversePointer,
        get: _getReverse,
        set: _setReverse,
      );

  static bool? _getReverse(ListViewNode root) => root.reverse;

  static ListViewNode _setReverse(ListViewNode root, bool? value) =>
      root.copyWith(reverse: value);

  ZorphyLens<ListViewNode, String?> get id =>
      const ZorphyLens<ListViewNode, String?>(
        path: ListViewNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static String? _getId(ListViewNode root) => root.id;

  static ListViewNode _setId(ListViewNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed lenses over [ImageNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ImageNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ImageNodeLenses {
  const ImageNodeLenses();

  ZorphyLens<ImageNode, String> get src => const ZorphyLens<ImageNode, String>(
    path: ImageNode.srcPointer,
    get: _getSrc,
    set: _setSrc,
  );

  static String _getSrc(ImageNode root) => root.src;

  static ImageNode _setSrc(ImageNode root, String value) =>
      root.copyWith(src: value);

  ZorphyLens<ImageNode, String?> get fit =>
      const ZorphyLens<ImageNode, String?>(
        path: ImageNode.fitPointer,
        get: _getFit,
        set: _setFit,
      );

  static String? _getFit(ImageNode root) => root.fit;

  static ImageNode _setFit(ImageNode root, String? value) =>
      root.copyWith(fit: value);

  ZorphyLens<ImageNode, double?> get width =>
      const ZorphyLens<ImageNode, double?>(
        path: ImageNode.widthPointer,
        get: _getWidth,
        set: _setWidth,
      );

  static double? _getWidth(ImageNode root) => root.width;

  static ImageNode _setWidth(ImageNode root, double? value) =>
      root.copyWith(width: value);

  ZorphyLens<ImageNode, double?> get height =>
      const ZorphyLens<ImageNode, double?>(
        path: ImageNode.heightPointer,
        get: _getHeight,
        set: _setHeight,
      );

  static double? _getHeight(ImageNode root) => root.height;

  static ImageNode _setHeight(ImageNode root, double? value) =>
      root.copyWith(height: value);

  ZorphyLens<ImageNode, String?> get alt =>
      const ZorphyLens<ImageNode, String?>(
        path: ImageNode.altPointer,
        get: _getAlt,
        set: _setAlt,
      );

  static String? _getAlt(ImageNode root) => root.alt;

  static ImageNode _setAlt(ImageNode root, String? value) =>
      root.copyWith(alt: value);

  ZorphyLens<ImageNode, String?> get id => const ZorphyLens<ImageNode, String?>(
    path: ImageNode.idPointer,
    get: _getId,
    set: _setId,
  );

  static String? _getId(ImageNode root) => root.id;

  static ImageNode _setId(ImageNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed lenses over [IconNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `IconNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class IconNodeLenses {
  const IconNodeLenses();

  ZorphyLens<IconNode, String> get name => const ZorphyLens<IconNode, String>(
    path: IconNode.namePointer,
    get: _getName,
    set: _setName,
  );

  static String _getName(IconNode root) => root.name;

  static IconNode _setName(IconNode root, String value) =>
      root.copyWith(name: value);

  ZorphyLens<IconNode, double?> get size => const ZorphyLens<IconNode, double?>(
    path: IconNode.sizePointer,
    get: _getSize,
    set: _setSize,
  );

  static double? _getSize(IconNode root) => root.size;

  static IconNode _setSize(IconNode root, double? value) =>
      root.copyWith(size: value);

  ZorphyLens<IconNode, String?> get style =>
      const ZorphyLens<IconNode, String?>(
        path: IconNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static String? _getStyle(IconNode root) => root.style;

  static IconNode _setStyle(IconNode root, String? value) =>
      root.copyWith(style: value);

  ZorphyLens<IconNode, String?> get id => const ZorphyLens<IconNode, String?>(
    path: IconNode.idPointer,
    get: _getId,
    set: _setId,
  );

  static String? _getId(IconNode root) => root.id;

  static IconNode _setId(IconNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed field descriptors over [UnknownNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `UnknownNodeFields.all`.
abstract final class UnknownNodeFields {
  static const ZorphyField<UnknownNode, String> widgetType =
      ZorphyField<UnknownNode, String>(
        name: 'widgetType',
        jsonKey: 'widgetType',
        pointer: UnknownNode.widgetTypePointer,
        get: _getWidgetType,
        set: _setWidgetType,
      );

  static const ZorphyField<UnknownNode, Map<String, dynamic>> raw =
      ZorphyField<UnknownNode, Map<String, dynamic>>(
        name: 'raw',
        jsonKey: 'raw',
        pointer: UnknownNode.rawPointer,
        get: _getRaw,
        set: _setRaw,
      );

  static const ZorphyField<UnknownNode, String?> id =
      ZorphyField<UnknownNode, String?>(
        name: 'id',
        jsonKey: 'id',
        pointer: UnknownNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static final List<ZorphyField<UnknownNode, Object?>> all = List.unmodifiable([
    widgetType.asObject,
    raw.asObject,
    id.asObject,
  ]);

  static String _getWidgetType(UnknownNode root) => root.widgetType;

  static UnknownNode _setWidgetType(UnknownNode root, String value) =>
      root.copyWith(widgetType: value);

  static Map<String, dynamic> _getRaw(UnknownNode root) => root.raw;

  static UnknownNode _setRaw(UnknownNode root, Map<String, dynamic> value) =>
      root.copyWith(raw: value);

  static String? _getId(UnknownNode root) => root.id;

  static UnknownNode _setId(UnknownNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed field descriptors over [ButtonNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ButtonNodeFields.all`.
abstract final class ButtonNodeFields {
  static const ZorphyField<ButtonNode, String?> label =
      ZorphyField<ButtonNode, String?>(
        name: 'label',
        jsonKey: 'label',
        pointer: ButtonNode.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static const ZorphyField<ButtonNode, String?> variant =
      ZorphyField<ButtonNode, String?>(
        name: 'variant',
        jsonKey: 'variant',
        pointer: ButtonNode.variantPointer,
        get: _getVariant,
        set: _setVariant,
      );

  static const ZorphyField<ButtonNode, String?> size =
      ZorphyField<ButtonNode, String?>(
        name: 'size',
        jsonKey: 'size',
        pointer: ButtonNode.sizePointer,
        get: _getSize,
        set: _setSize,
      );

  static const ZorphyField<ButtonNode, ActionId?> action =
      ZorphyField<ButtonNode, ActionId?>(
        name: 'action',
        jsonKey: 'action',
        pointer: ButtonNode.actionPointer,
        get: _getAction,
        set: _setAction,
      );

  static const ZorphyField<ButtonNode, String?> id =
      ZorphyField<ButtonNode, String?>(
        name: 'id',
        jsonKey: 'id',
        pointer: ButtonNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static final List<ZorphyField<ButtonNode, Object?>> all = List.unmodifiable([
    label.asObject,
    variant.asObject,
    size.asObject,
    action.asObject,
    id.asObject,
  ]);

  static String? _getLabel(ButtonNode root) => root.label;

  static ButtonNode _setLabel(ButtonNode root, String? value) =>
      root.copyWith(label: value);

  static String? _getVariant(ButtonNode root) => root.variant;

  static ButtonNode _setVariant(ButtonNode root, String? value) =>
      root.copyWith(variant: value);

  static String? _getSize(ButtonNode root) => root.size;

  static ButtonNode _setSize(ButtonNode root, String? value) =>
      root.copyWith(size: value);

  static ActionId? _getAction(ButtonNode root) => root.action;

  static ButtonNode _setAction(ButtonNode root, ActionId? value) =>
      root.copyWith(action: value);

  static String? _getId(ButtonNode root) => root.id;

  static ButtonNode _setId(ButtonNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed field descriptors over [BadgeNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `BadgeNodeFields.all`.
abstract final class BadgeNodeFields {
  static const ZorphyField<BadgeNode, String> label =
      ZorphyField<BadgeNode, String>(
        name: 'label',
        jsonKey: 'label',
        pointer: BadgeNode.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static const ZorphyField<BadgeNode, String?> variant =
      ZorphyField<BadgeNode, String?>(
        name: 'variant',
        jsonKey: 'variant',
        pointer: BadgeNode.variantPointer,
        get: _getVariant,
        set: _setVariant,
      );

  static const ZorphyField<BadgeNode, String?> id =
      ZorphyField<BadgeNode, String?>(
        name: 'id',
        jsonKey: 'id',
        pointer: BadgeNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static final List<ZorphyField<BadgeNode, Object?>> all = List.unmodifiable([
    label.asObject,
    variant.asObject,
    id.asObject,
  ]);

  static String _getLabel(BadgeNode root) => root.label;

  static BadgeNode _setLabel(BadgeNode root, String value) =>
      root.copyWith(label: value);

  static String? _getVariant(BadgeNode root) => root.variant;

  static BadgeNode _setVariant(BadgeNode root, String? value) =>
      root.copyWith(variant: value);

  static String? _getId(BadgeNode root) => root.id;

  static BadgeNode _setId(BadgeNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed field descriptors over [TextNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `TextNodeFields.all`.
abstract final class TextNodeFields {
  static const ZorphyField<TextNode, String> text =
      ZorphyField<TextNode, String>(
        name: 'text',
        jsonKey: 'text',
        pointer: TextNode.textPointer,
        get: _getText,
        set: _setText,
      );

  static const ZorphyField<TextNode, String?> style =
      ZorphyField<TextNode, String?>(
        name: 'style',
        jsonKey: 'style',
        pointer: TextNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static const ZorphyField<TextNode, String?> align =
      ZorphyField<TextNode, String?>(
        name: 'align',
        jsonKey: 'align',
        pointer: TextNode.alignPointer,
        get: _getAlign,
        set: _setAlign,
      );

  static const ZorphyField<TextNode, String?> id =
      ZorphyField<TextNode, String?>(
        name: 'id',
        jsonKey: 'id',
        pointer: TextNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static final List<ZorphyField<TextNode, Object?>> all = List.unmodifiable([
    text.asObject,
    style.asObject,
    align.asObject,
    id.asObject,
  ]);

  static String _getText(TextNode root) => root.text;

  static TextNode _setText(TextNode root, String value) =>
      root.copyWith(text: value);

  static String? _getStyle(TextNode root) => root.style;

  static TextNode _setStyle(TextNode root, String? value) =>
      root.copyWith(style: value);

  static String? _getAlign(TextNode root) => root.align;

  static TextNode _setAlign(TextNode root, String? value) =>
      root.copyWith(align: value);

  static String? _getId(TextNode root) => root.id;

  static TextNode _setId(TextNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed field descriptors over [CardNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CardNodeFields.all`.
abstract final class CardNodeFields {
  static const ZorphyField<CardNode, String?> title =
      ZorphyField<CardNode, String?>(
        name: 'title',
        jsonKey: 'title',
        pointer: CardNode.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static const ZorphyField<CardNode, String?> description =
      ZorphyField<CardNode, String?>(
        name: 'description',
        jsonKey: 'description',
        pointer: CardNode.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static const ZorphyField<CardNode, List<ShadNode>> content =
      ZorphyField<CardNode, List<ShadNode>>(
        name: 'content',
        jsonKey: 'content',
        pointer: CardNode.contentPointer,
        get: _getContent,
        set: _setContent,
      );

  static const ZorphyField<CardNode, ShadNode?> header =
      ZorphyField<CardNode, ShadNode?>(
        name: 'header',
        jsonKey: 'header',
        pointer: CardNode.headerPointer,
        get: _getHeader,
        set: _setHeader,
      );

  static const ZorphyField<CardNode, ShadNode?> footer =
      ZorphyField<CardNode, ShadNode?>(
        name: 'footer',
        jsonKey: 'footer',
        pointer: CardNode.footerPointer,
        get: _getFooter,
        set: _setFooter,
      );

  static const ZorphyField<CardNode, String?> id =
      ZorphyField<CardNode, String?>(
        name: 'id',
        jsonKey: 'id',
        pointer: CardNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static final List<ZorphyField<CardNode, Object?>> all = List.unmodifiable([
    title.asObject,
    description.asObject,
    content.asObject,
    header.asObject,
    footer.asObject,
    id.asObject,
  ]);

  static String? _getTitle(CardNode root) => root.title;

  static CardNode _setTitle(CardNode root, String? value) =>
      root.copyWith(title: value);

  static String? _getDescription(CardNode root) => root.description;

  static CardNode _setDescription(CardNode root, String? value) =>
      root.copyWith(description: value);

  static List<ShadNode> _getContent(CardNode root) => root.content;

  static CardNode _setContent(CardNode root, List<ShadNode> value) =>
      root.copyWith(content: value);

  static ShadNode? _getHeader(CardNode root) => root.header;

  static CardNode _setHeader(CardNode root, ShadNode? value) =>
      root.copyWith(header: value);

  static ShadNode? _getFooter(CardNode root) => root.footer;

  static CardNode _setFooter(CardNode root, ShadNode? value) =>
      root.copyWith(footer: value);

  static String? _getId(CardNode root) => root.id;

  static CardNode _setId(CardNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed field descriptors over [CardHeaderNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CardHeaderNodeFields.all`.
abstract final class CardHeaderNodeFields {
  static const ZorphyField<CardHeaderNode, String?> title =
      ZorphyField<CardHeaderNode, String?>(
        name: 'title',
        jsonKey: 'title',
        pointer: CardHeaderNode.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static const ZorphyField<CardHeaderNode, String?> description =
      ZorphyField<CardHeaderNode, String?>(
        name: 'description',
        jsonKey: 'description',
        pointer: CardHeaderNode.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static const ZorphyField<CardHeaderNode, String?> id =
      ZorphyField<CardHeaderNode, String?>(
        name: 'id',
        jsonKey: 'id',
        pointer: CardHeaderNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static final List<ZorphyField<CardHeaderNode, Object?>> all =
      List.unmodifiable([title.asObject, description.asObject, id.asObject]);

  static String? _getTitle(CardHeaderNode root) => root.title;

  static CardHeaderNode _setTitle(CardHeaderNode root, String? value) =>
      root.copyWith(title: value);

  static String? _getDescription(CardHeaderNode root) => root.description;

  static CardHeaderNode _setDescription(CardHeaderNode root, String? value) =>
      root.copyWith(description: value);

  static String? _getId(CardHeaderNode root) => root.id;

  static CardHeaderNode _setId(CardHeaderNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed field descriptors over [CardFooterNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CardFooterNodeFields.all`.
abstract final class CardFooterNodeFields {
  static const ZorphyField<CardFooterNode, List<ShadNode>> content =
      ZorphyField<CardFooterNode, List<ShadNode>>(
        name: 'content',
        jsonKey: 'content',
        pointer: CardFooterNode.contentPointer,
        get: _getContent,
        set: _setContent,
      );

  static const ZorphyField<CardFooterNode, String?> id =
      ZorphyField<CardFooterNode, String?>(
        name: 'id',
        jsonKey: 'id',
        pointer: CardFooterNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static final List<ZorphyField<CardFooterNode, Object?>> all =
      List.unmodifiable([content.asObject, id.asObject]);

  static List<ShadNode> _getContent(CardFooterNode root) => root.content;

  static CardFooterNode _setContent(
    CardFooterNode root,
    List<ShadNode> value,
  ) => root.copyWith(content: value);

  static String? _getId(CardFooterNode root) => root.id;

  static CardFooterNode _setId(CardFooterNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed field descriptors over [ProgressNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ProgressNodeFields.all`.
abstract final class ProgressNodeFields {
  static const ZorphyField<ProgressNode, double> value =
      ZorphyField<ProgressNode, double>(
        name: 'value',
        jsonKey: 'value',
        pointer: ProgressNode.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static const ZorphyField<ProgressNode, bool?> indeterminate =
      ZorphyField<ProgressNode, bool?>(
        name: 'indeterminate',
        jsonKey: 'indeterminate',
        pointer: ProgressNode.indeterminatePointer,
        get: _getIndeterminate,
        set: _setIndeterminate,
      );

  static const ZorphyField<ProgressNode, String?> id =
      ZorphyField<ProgressNode, String?>(
        name: 'id',
        jsonKey: 'id',
        pointer: ProgressNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static final List<ZorphyField<ProgressNode, Object?>> all = List.unmodifiable(
    [value.asObject, indeterminate.asObject, id.asObject],
  );

  static double _getValue(ProgressNode root) => root.value;

  static ProgressNode _setValue(ProgressNode root, double value) =>
      root.copyWith(value: value);

  static bool? _getIndeterminate(ProgressNode root) => root.indeterminate;

  static ProgressNode _setIndeterminate(ProgressNode root, bool? value) =>
      root.copyWith(indeterminate: value);

  static String? _getId(ProgressNode root) => root.id;

  static ProgressNode _setId(ProgressNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed field descriptors over [SeparatorNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SeparatorNodeFields.all`.
abstract final class SeparatorNodeFields {
  static const ZorphyField<SeparatorNode, String?> orientation =
      ZorphyField<SeparatorNode, String?>(
        name: 'orientation',
        jsonKey: 'orientation',
        pointer: SeparatorNode.orientationPointer,
        get: _getOrientation,
        set: _setOrientation,
      );

  static const ZorphyField<SeparatorNode, String?> id =
      ZorphyField<SeparatorNode, String?>(
        name: 'id',
        jsonKey: 'id',
        pointer: SeparatorNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static final List<ZorphyField<SeparatorNode, Object?>> all =
      List.unmodifiable([orientation.asObject, id.asObject]);

  static String? _getOrientation(SeparatorNode root) => root.orientation;

  static SeparatorNode _setOrientation(SeparatorNode root, String? value) =>
      root.copyWith(orientation: value);

  static String? _getId(SeparatorNode root) => root.id;

  static SeparatorNode _setId(SeparatorNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed field descriptors over [InputNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `InputNodeFields.all`.
abstract final class InputNodeFields {
  static const ZorphyField<InputNode, String?> value =
      ZorphyField<InputNode, String?>(
        name: 'value',
        jsonKey: 'value',
        pointer: InputNode.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static const ZorphyField<InputNode, String?> placeholder =
      ZorphyField<InputNode, String?>(
        name: 'placeholder',
        jsonKey: 'placeholder',
        pointer: InputNode.placeholderPointer,
        get: _getPlaceholder,
        set: _setPlaceholder,
      );

  static const ZorphyField<InputNode, String?> label =
      ZorphyField<InputNode, String?>(
        name: 'label',
        jsonKey: 'label',
        pointer: InputNode.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static const ZorphyField<InputNode, String?> helper =
      ZorphyField<InputNode, String?>(
        name: 'helper',
        jsonKey: 'helper',
        pointer: InputNode.helperPointer,
        get: _getHelper,
        set: _setHelper,
      );

  static const ZorphyField<InputNode, String?> errorText =
      ZorphyField<InputNode, String?>(
        name: 'errorText',
        jsonKey: 'errorText',
        pointer: InputNode.errorTextPointer,
        get: _getErrorText,
        set: _setErrorText,
      );

  static const ZorphyField<InputNode, bool?> enabled =
      ZorphyField<InputNode, bool?>(
        name: 'enabled',
        jsonKey: 'enabled',
        pointer: InputNode.enabledPointer,
        get: _getEnabled,
        set: _setEnabled,
      );

  static const ZorphyField<InputNode, bool?> obscure =
      ZorphyField<InputNode, bool?>(
        name: 'obscure',
        jsonKey: 'obscure',
        pointer: InputNode.obscurePointer,
        get: _getObscure,
        set: _setObscure,
      );

  static const ZorphyField<InputNode, String?> keyboard =
      ZorphyField<InputNode, String?>(
        name: 'keyboard',
        jsonKey: 'keyboard',
        pointer: InputNode.keyboardPointer,
        get: _getKeyboard,
        set: _setKeyboard,
      );

  static const ZorphyField<InputNode, ActionId?> action =
      ZorphyField<InputNode, ActionId?>(
        name: 'action',
        jsonKey: 'action',
        pointer: InputNode.actionPointer,
        get: _getAction,
        set: _setAction,
      );

  static const ZorphyField<InputNode, String?> id =
      ZorphyField<InputNode, String?>(
        name: 'id',
        jsonKey: 'id',
        pointer: InputNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static final List<ZorphyField<InputNode, Object?>> all = List.unmodifiable([
    value.asObject,
    placeholder.asObject,
    label.asObject,
    helper.asObject,
    errorText.asObject,
    enabled.asObject,
    obscure.asObject,
    keyboard.asObject,
    action.asObject,
    id.asObject,
  ]);

  static String? _getValue(InputNode root) => root.value;

  static InputNode _setValue(InputNode root, String? value) =>
      root.copyWith(value: value);

  static String? _getPlaceholder(InputNode root) => root.placeholder;

  static InputNode _setPlaceholder(InputNode root, String? value) =>
      root.copyWith(placeholder: value);

  static String? _getLabel(InputNode root) => root.label;

  static InputNode _setLabel(InputNode root, String? value) =>
      root.copyWith(label: value);

  static String? _getHelper(InputNode root) => root.helper;

  static InputNode _setHelper(InputNode root, String? value) =>
      root.copyWith(helper: value);

  static String? _getErrorText(InputNode root) => root.errorText;

  static InputNode _setErrorText(InputNode root, String? value) =>
      root.copyWith(errorText: value);

  static bool? _getEnabled(InputNode root) => root.enabled;

  static InputNode _setEnabled(InputNode root, bool? value) =>
      root.copyWith(enabled: value);

  static bool? _getObscure(InputNode root) => root.obscure;

  static InputNode _setObscure(InputNode root, bool? value) =>
      root.copyWith(obscure: value);

  static String? _getKeyboard(InputNode root) => root.keyboard;

  static InputNode _setKeyboard(InputNode root, String? value) =>
      root.copyWith(keyboard: value);

  static ActionId? _getAction(InputNode root) => root.action;

  static InputNode _setAction(InputNode root, ActionId? value) =>
      root.copyWith(action: value);

  static String? _getId(InputNode root) => root.id;

  static InputNode _setId(InputNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed field descriptors over [SelectNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SelectNodeFields.all`.
abstract final class SelectNodeFields {
  static const ZorphyField<SelectNode, List<SelectOptionNode>> options =
      ZorphyField<SelectNode, List<SelectOptionNode>>(
        name: 'options',
        jsonKey: 'options',
        pointer: SelectNode.optionsPointer,
        get: _getOptions,
        set: _setOptions,
      );

  static const ZorphyField<SelectNode, String?> value =
      ZorphyField<SelectNode, String?>(
        name: 'value',
        jsonKey: 'value',
        pointer: SelectNode.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static const ZorphyField<SelectNode, String?> placeholder =
      ZorphyField<SelectNode, String?>(
        name: 'placeholder',
        jsonKey: 'placeholder',
        pointer: SelectNode.placeholderPointer,
        get: _getPlaceholder,
        set: _setPlaceholder,
      );

  static const ZorphyField<SelectNode, String?> label =
      ZorphyField<SelectNode, String?>(
        name: 'label',
        jsonKey: 'label',
        pointer: SelectNode.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static const ZorphyField<SelectNode, bool?> enabled =
      ZorphyField<SelectNode, bool?>(
        name: 'enabled',
        jsonKey: 'enabled',
        pointer: SelectNode.enabledPointer,
        get: _getEnabled,
        set: _setEnabled,
      );

  static const ZorphyField<SelectNode, String?> id =
      ZorphyField<SelectNode, String?>(
        name: 'id',
        jsonKey: 'id',
        pointer: SelectNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static final List<ZorphyField<SelectNode, Object?>> all = List.unmodifiable([
    options.asObject,
    value.asObject,
    placeholder.asObject,
    label.asObject,
    enabled.asObject,
    id.asObject,
  ]);

  static List<SelectOptionNode> _getOptions(SelectNode root) => root.options;

  static SelectNode _setOptions(
    SelectNode root,
    List<SelectOptionNode> value,
  ) => root.copyWith(options: value);

  static String? _getValue(SelectNode root) => root.value;

  static SelectNode _setValue(SelectNode root, String? value) =>
      root.copyWith(value: value);

  static String? _getPlaceholder(SelectNode root) => root.placeholder;

  static SelectNode _setPlaceholder(SelectNode root, String? value) =>
      root.copyWith(placeholder: value);

  static String? _getLabel(SelectNode root) => root.label;

  static SelectNode _setLabel(SelectNode root, String? value) =>
      root.copyWith(label: value);

  static bool? _getEnabled(SelectNode root) => root.enabled;

  static SelectNode _setEnabled(SelectNode root, bool? value) =>
      root.copyWith(enabled: value);

  static String? _getId(SelectNode root) => root.id;

  static SelectNode _setId(SelectNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed field descriptors over [SelectOptionNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SelectOptionNodeFields.all`.
abstract final class SelectOptionNodeFields {
  static const ZorphyField<SelectOptionNode, String> value =
      ZorphyField<SelectOptionNode, String>(
        name: 'value',
        jsonKey: 'value',
        pointer: SelectOptionNode.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static const ZorphyField<SelectOptionNode, String> label =
      ZorphyField<SelectOptionNode, String>(
        name: 'label',
        jsonKey: 'label',
        pointer: SelectOptionNode.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static const ZorphyField<SelectOptionNode, bool?> enabled =
      ZorphyField<SelectOptionNode, bool?>(
        name: 'enabled',
        jsonKey: 'enabled',
        pointer: SelectOptionNode.enabledPointer,
        get: _getEnabled,
        set: _setEnabled,
      );

  static const ZorphyField<SelectOptionNode, String?> id =
      ZorphyField<SelectOptionNode, String?>(
        name: 'id',
        jsonKey: 'id',
        pointer: SelectOptionNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static final List<ZorphyField<SelectOptionNode, Object?>> all =
      List.unmodifiable([
        value.asObject,
        label.asObject,
        enabled.asObject,
        id.asObject,
      ]);

  static String _getValue(SelectOptionNode root) => root.value;

  static SelectOptionNode _setValue(SelectOptionNode root, String value) =>
      root.copyWith(value: value);

  static String _getLabel(SelectOptionNode root) => root.label;

  static SelectOptionNode _setLabel(SelectOptionNode root, String value) =>
      root.copyWith(label: value);

  static bool? _getEnabled(SelectOptionNode root) => root.enabled;

  static SelectOptionNode _setEnabled(SelectOptionNode root, bool? value) =>
      root.copyWith(enabled: value);

  static String? _getId(SelectOptionNode root) => root.id;

  static SelectOptionNode _setId(SelectOptionNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed field descriptors over [CheckboxNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CheckboxNodeFields.all`.
abstract final class CheckboxNodeFields {
  static const ZorphyField<CheckboxNode, bool?> value =
      ZorphyField<CheckboxNode, bool?>(
        name: 'value',
        jsonKey: 'value',
        pointer: CheckboxNode.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static const ZorphyField<CheckboxNode, String?> label =
      ZorphyField<CheckboxNode, String?>(
        name: 'label',
        jsonKey: 'label',
        pointer: CheckboxNode.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static const ZorphyField<CheckboxNode, bool?> enabled =
      ZorphyField<CheckboxNode, bool?>(
        name: 'enabled',
        jsonKey: 'enabled',
        pointer: CheckboxNode.enabledPointer,
        get: _getEnabled,
        set: _setEnabled,
      );

  static const ZorphyField<CheckboxNode, ActionId?> action =
      ZorphyField<CheckboxNode, ActionId?>(
        name: 'action',
        jsonKey: 'action',
        pointer: CheckboxNode.actionPointer,
        get: _getAction,
        set: _setAction,
      );

  static const ZorphyField<CheckboxNode, String?> id =
      ZorphyField<CheckboxNode, String?>(
        name: 'id',
        jsonKey: 'id',
        pointer: CheckboxNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static final List<ZorphyField<CheckboxNode, Object?>> all = List.unmodifiable(
    [
      value.asObject,
      label.asObject,
      enabled.asObject,
      action.asObject,
      id.asObject,
    ],
  );

  static bool? _getValue(CheckboxNode root) => root.value;

  static CheckboxNode _setValue(CheckboxNode root, bool? value) =>
      root.copyWith(value: value);

  static String? _getLabel(CheckboxNode root) => root.label;

  static CheckboxNode _setLabel(CheckboxNode root, String? value) =>
      root.copyWith(label: value);

  static bool? _getEnabled(CheckboxNode root) => root.enabled;

  static CheckboxNode _setEnabled(CheckboxNode root, bool? value) =>
      root.copyWith(enabled: value);

  static ActionId? _getAction(CheckboxNode root) => root.action;

  static CheckboxNode _setAction(CheckboxNode root, ActionId? value) =>
      root.copyWith(action: value);

  static String? _getId(CheckboxNode root) => root.id;

  static CheckboxNode _setId(CheckboxNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed field descriptors over [SwitchNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SwitchNodeFields.all`.
abstract final class SwitchNodeFields {
  static const ZorphyField<SwitchNode, bool?> value =
      ZorphyField<SwitchNode, bool?>(
        name: 'value',
        jsonKey: 'value',
        pointer: SwitchNode.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static const ZorphyField<SwitchNode, String?> label =
      ZorphyField<SwitchNode, String?>(
        name: 'label',
        jsonKey: 'label',
        pointer: SwitchNode.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static const ZorphyField<SwitchNode, bool?> enabled =
      ZorphyField<SwitchNode, bool?>(
        name: 'enabled',
        jsonKey: 'enabled',
        pointer: SwitchNode.enabledPointer,
        get: _getEnabled,
        set: _setEnabled,
      );

  static const ZorphyField<SwitchNode, ActionId?> action =
      ZorphyField<SwitchNode, ActionId?>(
        name: 'action',
        jsonKey: 'action',
        pointer: SwitchNode.actionPointer,
        get: _getAction,
        set: _setAction,
      );

  static const ZorphyField<SwitchNode, String?> id =
      ZorphyField<SwitchNode, String?>(
        name: 'id',
        jsonKey: 'id',
        pointer: SwitchNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static final List<ZorphyField<SwitchNode, Object?>> all = List.unmodifiable([
    value.asObject,
    label.asObject,
    enabled.asObject,
    action.asObject,
    id.asObject,
  ]);

  static bool? _getValue(SwitchNode root) => root.value;

  static SwitchNode _setValue(SwitchNode root, bool? value) =>
      root.copyWith(value: value);

  static String? _getLabel(SwitchNode root) => root.label;

  static SwitchNode _setLabel(SwitchNode root, String? value) =>
      root.copyWith(label: value);

  static bool? _getEnabled(SwitchNode root) => root.enabled;

  static SwitchNode _setEnabled(SwitchNode root, bool? value) =>
      root.copyWith(enabled: value);

  static ActionId? _getAction(SwitchNode root) => root.action;

  static SwitchNode _setAction(SwitchNode root, ActionId? value) =>
      root.copyWith(action: value);

  static String? _getId(SwitchNode root) => root.id;

  static SwitchNode _setId(SwitchNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed field descriptors over [RadioGroupNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RadioGroupNodeFields.all`.
abstract final class RadioGroupNodeFields {
  static const ZorphyField<RadioGroupNode, List<RadioOptionNode>> options =
      ZorphyField<RadioGroupNode, List<RadioOptionNode>>(
        name: 'options',
        jsonKey: 'options',
        pointer: RadioGroupNode.optionsPointer,
        get: _getOptions,
        set: _setOptions,
      );

  static const ZorphyField<RadioGroupNode, String?> value =
      ZorphyField<RadioGroupNode, String?>(
        name: 'value',
        jsonKey: 'value',
        pointer: RadioGroupNode.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static const ZorphyField<RadioGroupNode, bool?> enabled =
      ZorphyField<RadioGroupNode, bool?>(
        name: 'enabled',
        jsonKey: 'enabled',
        pointer: RadioGroupNode.enabledPointer,
        get: _getEnabled,
        set: _setEnabled,
      );

  static const ZorphyField<RadioGroupNode, ActionId?> action =
      ZorphyField<RadioGroupNode, ActionId?>(
        name: 'action',
        jsonKey: 'action',
        pointer: RadioGroupNode.actionPointer,
        get: _getAction,
        set: _setAction,
      );

  static const ZorphyField<RadioGroupNode, String?> id =
      ZorphyField<RadioGroupNode, String?>(
        name: 'id',
        jsonKey: 'id',
        pointer: RadioGroupNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static final List<ZorphyField<RadioGroupNode, Object?>> all =
      List.unmodifiable([
        options.asObject,
        value.asObject,
        enabled.asObject,
        action.asObject,
        id.asObject,
      ]);

  static List<RadioOptionNode> _getOptions(RadioGroupNode root) => root.options;

  static RadioGroupNode _setOptions(
    RadioGroupNode root,
    List<RadioOptionNode> value,
  ) => root.copyWith(options: value);

  static String? _getValue(RadioGroupNode root) => root.value;

  static RadioGroupNode _setValue(RadioGroupNode root, String? value) =>
      root.copyWith(value: value);

  static bool? _getEnabled(RadioGroupNode root) => root.enabled;

  static RadioGroupNode _setEnabled(RadioGroupNode root, bool? value) =>
      root.copyWith(enabled: value);

  static ActionId? _getAction(RadioGroupNode root) => root.action;

  static RadioGroupNode _setAction(RadioGroupNode root, ActionId? value) =>
      root.copyWith(action: value);

  static String? _getId(RadioGroupNode root) => root.id;

  static RadioGroupNode _setId(RadioGroupNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed field descriptors over [RadioOptionNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RadioOptionNodeFields.all`.
abstract final class RadioOptionNodeFields {
  static const ZorphyField<RadioOptionNode, String> value =
      ZorphyField<RadioOptionNode, String>(
        name: 'value',
        jsonKey: 'value',
        pointer: RadioOptionNode.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static const ZorphyField<RadioOptionNode, String> label =
      ZorphyField<RadioOptionNode, String>(
        name: 'label',
        jsonKey: 'label',
        pointer: RadioOptionNode.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static const ZorphyField<RadioOptionNode, bool?> enabled =
      ZorphyField<RadioOptionNode, bool?>(
        name: 'enabled',
        jsonKey: 'enabled',
        pointer: RadioOptionNode.enabledPointer,
        get: _getEnabled,
        set: _setEnabled,
      );

  static const ZorphyField<RadioOptionNode, String?> id =
      ZorphyField<RadioOptionNode, String?>(
        name: 'id',
        jsonKey: 'id',
        pointer: RadioOptionNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static final List<ZorphyField<RadioOptionNode, Object?>> all =
      List.unmodifiable([
        value.asObject,
        label.asObject,
        enabled.asObject,
        id.asObject,
      ]);

  static String _getValue(RadioOptionNode root) => root.value;

  static RadioOptionNode _setValue(RadioOptionNode root, String value) =>
      root.copyWith(value: value);

  static String _getLabel(RadioOptionNode root) => root.label;

  static RadioOptionNode _setLabel(RadioOptionNode root, String value) =>
      root.copyWith(label: value);

  static bool? _getEnabled(RadioOptionNode root) => root.enabled;

  static RadioOptionNode _setEnabled(RadioOptionNode root, bool? value) =>
      root.copyWith(enabled: value);

  static String? _getId(RadioOptionNode root) => root.id;

  static RadioOptionNode _setId(RadioOptionNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed field descriptors over [FormItemNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `FormItemNodeFields.all`.
abstract final class FormItemNodeFields {
  static const ZorphyField<FormItemNode, String> label =
      ZorphyField<FormItemNode, String>(
        name: 'label',
        jsonKey: 'label',
        pointer: FormItemNode.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static const ZorphyField<FormItemNode, ShadNode> field =
      ZorphyField<FormItemNode, ShadNode>(
        name: 'field',
        jsonKey: 'field',
        pointer: FormItemNode.fieldPointer,
        get: _getField,
        set: _setField,
      );

  static const ZorphyField<FormItemNode, String?> helper =
      ZorphyField<FormItemNode, String?>(
        name: 'helper',
        jsonKey: 'helper',
        pointer: FormItemNode.helperPointer,
        get: _getHelper,
        set: _setHelper,
      );

  static const ZorphyField<FormItemNode, String?> errorText =
      ZorphyField<FormItemNode, String?>(
        name: 'errorText',
        jsonKey: 'errorText',
        pointer: FormItemNode.errorTextPointer,
        get: _getErrorText,
        set: _setErrorText,
      );

  static const ZorphyField<FormItemNode, bool?> required_ =
      ZorphyField<FormItemNode, bool?>(
        name: 'required_',
        jsonKey: 'required_',
        pointer: FormItemNode.required_Pointer,
        get: _getRequired_,
        set: _setRequired_,
      );

  static const ZorphyField<FormItemNode, String?> id =
      ZorphyField<FormItemNode, String?>(
        name: 'id',
        jsonKey: 'id',
        pointer: FormItemNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static final List<ZorphyField<FormItemNode, Object?>> all = List.unmodifiable(
    [
      label.asObject,
      field.asObject,
      helper.asObject,
      errorText.asObject,
      required_.asObject,
      id.asObject,
    ],
  );

  static String _getLabel(FormItemNode root) => root.label;

  static FormItemNode _setLabel(FormItemNode root, String value) =>
      root.copyWith(label: value);

  static ShadNode _getField(FormItemNode root) => root.field;

  static FormItemNode _setField(FormItemNode root, ShadNode value) =>
      root.copyWith(field: value);

  static String? _getHelper(FormItemNode root) => root.helper;

  static FormItemNode _setHelper(FormItemNode root, String? value) =>
      root.copyWith(helper: value);

  static String? _getErrorText(FormItemNode root) => root.errorText;

  static FormItemNode _setErrorText(FormItemNode root, String? value) =>
      root.copyWith(errorText: value);

  static bool? _getRequired_(FormItemNode root) => root.required_;

  static FormItemNode _setRequired_(FormItemNode root, bool? value) =>
      root.copyWith(required_: value);

  static String? _getId(FormItemNode root) => root.id;

  static FormItemNode _setId(FormItemNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed field descriptors over [TabsNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `TabsNodeFields.all`.
abstract final class TabsNodeFields {
  static const ZorphyField<TabsNode, List<TabNode>> tabs =
      ZorphyField<TabsNode, List<TabNode>>(
        name: 'tabs',
        jsonKey: 'tabs',
        pointer: TabsNode.tabsPointer,
        get: _getTabs,
        set: _setTabs,
      );

  static const ZorphyField<TabsNode, List<TabPaneNode>> panes =
      ZorphyField<TabsNode, List<TabPaneNode>>(
        name: 'panes',
        jsonKey: 'panes',
        pointer: TabsNode.panesPointer,
        get: _getPanes,
        set: _setPanes,
      );

  static const ZorphyField<TabsNode, String?> value =
      ZorphyField<TabsNode, String?>(
        name: 'value',
        jsonKey: 'value',
        pointer: TabsNode.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static const ZorphyField<TabsNode, ActionId?> action =
      ZorphyField<TabsNode, ActionId?>(
        name: 'action',
        jsonKey: 'action',
        pointer: TabsNode.actionPointer,
        get: _getAction,
        set: _setAction,
      );

  static const ZorphyField<TabsNode, String?> id =
      ZorphyField<TabsNode, String?>(
        name: 'id',
        jsonKey: 'id',
        pointer: TabsNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static final List<ZorphyField<TabsNode, Object?>> all = List.unmodifiable([
    tabs.asObject,
    panes.asObject,
    value.asObject,
    action.asObject,
    id.asObject,
  ]);

  static List<TabNode> _getTabs(TabsNode root) => root.tabs;

  static TabsNode _setTabs(TabsNode root, List<TabNode> value) =>
      root.copyWith(tabs: value);

  static List<TabPaneNode> _getPanes(TabsNode root) => root.panes;

  static TabsNode _setPanes(TabsNode root, List<TabPaneNode> value) =>
      root.copyWith(panes: value);

  static String? _getValue(TabsNode root) => root.value;

  static TabsNode _setValue(TabsNode root, String? value) =>
      root.copyWith(value: value);

  static ActionId? _getAction(TabsNode root) => root.action;

  static TabsNode _setAction(TabsNode root, ActionId? value) =>
      root.copyWith(action: value);

  static String? _getId(TabsNode root) => root.id;

  static TabsNode _setId(TabsNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed field descriptors over [TabNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `TabNodeFields.all`.
abstract final class TabNodeFields {
  static const ZorphyField<TabNode, String> value =
      ZorphyField<TabNode, String>(
        name: 'value',
        jsonKey: 'value',
        pointer: TabNode.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static const ZorphyField<TabNode, String> label =
      ZorphyField<TabNode, String>(
        name: 'label',
        jsonKey: 'label',
        pointer: TabNode.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static const ZorphyField<TabNode, bool?> enabled =
      ZorphyField<TabNode, bool?>(
        name: 'enabled',
        jsonKey: 'enabled',
        pointer: TabNode.enabledPointer,
        get: _getEnabled,
        set: _setEnabled,
      );

  static const ZorphyField<TabNode, ActionId?> action =
      ZorphyField<TabNode, ActionId?>(
        name: 'action',
        jsonKey: 'action',
        pointer: TabNode.actionPointer,
        get: _getAction,
        set: _setAction,
      );

  static const ZorphyField<TabNode, String?> id = ZorphyField<TabNode, String?>(
    name: 'id',
    jsonKey: 'id',
    pointer: TabNode.idPointer,
    get: _getId,
    set: _setId,
  );

  static final List<ZorphyField<TabNode, Object?>> all = List.unmodifiable([
    value.asObject,
    label.asObject,
    enabled.asObject,
    action.asObject,
    id.asObject,
  ]);

  static String _getValue(TabNode root) => root.value;

  static TabNode _setValue(TabNode root, String value) =>
      root.copyWith(value: value);

  static String _getLabel(TabNode root) => root.label;

  static TabNode _setLabel(TabNode root, String value) =>
      root.copyWith(label: value);

  static bool? _getEnabled(TabNode root) => root.enabled;

  static TabNode _setEnabled(TabNode root, bool? value) =>
      root.copyWith(enabled: value);

  static ActionId? _getAction(TabNode root) => root.action;

  static TabNode _setAction(TabNode root, ActionId? value) =>
      root.copyWith(action: value);

  static String? _getId(TabNode root) => root.id;

  static TabNode _setId(TabNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed field descriptors over [TabPaneNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `TabPaneNodeFields.all`.
abstract final class TabPaneNodeFields {
  static const ZorphyField<TabPaneNode, String> value =
      ZorphyField<TabPaneNode, String>(
        name: 'value',
        jsonKey: 'value',
        pointer: TabPaneNode.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static const ZorphyField<TabPaneNode, List<ShadNode>> content =
      ZorphyField<TabPaneNode, List<ShadNode>>(
        name: 'content',
        jsonKey: 'content',
        pointer: TabPaneNode.contentPointer,
        get: _getContent,
        set: _setContent,
      );

  static const ZorphyField<TabPaneNode, String?> id =
      ZorphyField<TabPaneNode, String?>(
        name: 'id',
        jsonKey: 'id',
        pointer: TabPaneNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static final List<ZorphyField<TabPaneNode, Object?>> all = List.unmodifiable([
    value.asObject,
    content.asObject,
    id.asObject,
  ]);

  static String _getValue(TabPaneNode root) => root.value;

  static TabPaneNode _setValue(TabPaneNode root, String value) =>
      root.copyWith(value: value);

  static List<ShadNode> _getContent(TabPaneNode root) => root.content;

  static TabPaneNode _setContent(TabPaneNode root, List<ShadNode> value) =>
      root.copyWith(content: value);

  static String? _getId(TabPaneNode root) => root.id;

  static TabPaneNode _setId(TabPaneNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed field descriptors over [TooltipNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `TooltipNodeFields.all`.
abstract final class TooltipNodeFields {
  static const ZorphyField<TooltipNode, String> message =
      ZorphyField<TooltipNode, String>(
        name: 'message',
        jsonKey: 'message',
        pointer: TooltipNode.messagePointer,
        get: _getMessage,
        set: _setMessage,
      );

  static const ZorphyField<TooltipNode, ShadNode?> child =
      ZorphyField<TooltipNode, ShadNode?>(
        name: 'child',
        jsonKey: 'child',
        pointer: TooltipNode.childPointer,
        get: _getChild,
        set: _setChild,
      );

  static const ZorphyField<TooltipNode, String?> id =
      ZorphyField<TooltipNode, String?>(
        name: 'id',
        jsonKey: 'id',
        pointer: TooltipNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static final List<ZorphyField<TooltipNode, Object?>> all = List.unmodifiable([
    message.asObject,
    child.asObject,
    id.asObject,
  ]);

  static String _getMessage(TooltipNode root) => root.message;

  static TooltipNode _setMessage(TooltipNode root, String value) =>
      root.copyWith(message: value);

  static ShadNode? _getChild(TooltipNode root) => root.child;

  static TooltipNode _setChild(TooltipNode root, ShadNode? value) =>
      root.copyWith(child: value);

  static String? _getId(TooltipNode root) => root.id;

  static TooltipNode _setId(TooltipNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed field descriptors over [SheetNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SheetNodeFields.all`.
abstract final class SheetNodeFields {
  static const ZorphyField<SheetNode, String?> side =
      ZorphyField<SheetNode, String?>(
        name: 'side',
        jsonKey: 'side',
        pointer: SheetNode.sidePointer,
        get: _getSide,
        set: _setSide,
      );

  static const ZorphyField<SheetNode, String?> title =
      ZorphyField<SheetNode, String?>(
        name: 'title',
        jsonKey: 'title',
        pointer: SheetNode.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static const ZorphyField<SheetNode, String?> description =
      ZorphyField<SheetNode, String?>(
        name: 'description',
        jsonKey: 'description',
        pointer: SheetNode.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static const ZorphyField<SheetNode, bool?> open =
      ZorphyField<SheetNode, bool?>(
        name: 'open',
        jsonKey: 'open',
        pointer: SheetNode.openPointer,
        get: _getOpen,
        set: _setOpen,
      );

  static const ZorphyField<SheetNode, List<ShadNode>> content =
      ZorphyField<SheetNode, List<ShadNode>>(
        name: 'content',
        jsonKey: 'content',
        pointer: SheetNode.contentPointer,
        get: _getContent,
        set: _setContent,
      );

  static const ZorphyField<SheetNode, ShadNode?> trigger =
      ZorphyField<SheetNode, ShadNode?>(
        name: 'trigger',
        jsonKey: 'trigger',
        pointer: SheetNode.triggerPointer,
        get: _getTrigger,
        set: _setTrigger,
      );

  static const ZorphyField<SheetNode, ActionId?> action =
      ZorphyField<SheetNode, ActionId?>(
        name: 'action',
        jsonKey: 'action',
        pointer: SheetNode.actionPointer,
        get: _getAction,
        set: _setAction,
      );

  static const ZorphyField<SheetNode, String?> id =
      ZorphyField<SheetNode, String?>(
        name: 'id',
        jsonKey: 'id',
        pointer: SheetNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static final List<ZorphyField<SheetNode, Object?>> all = List.unmodifiable([
    side.asObject,
    title.asObject,
    description.asObject,
    open.asObject,
    content.asObject,
    trigger.asObject,
    action.asObject,
    id.asObject,
  ]);

  static String? _getSide(SheetNode root) => root.side;

  static SheetNode _setSide(SheetNode root, String? value) =>
      root.copyWith(side: value);

  static String? _getTitle(SheetNode root) => root.title;

  static SheetNode _setTitle(SheetNode root, String? value) =>
      root.copyWith(title: value);

  static String? _getDescription(SheetNode root) => root.description;

  static SheetNode _setDescription(SheetNode root, String? value) =>
      root.copyWith(description: value);

  static bool? _getOpen(SheetNode root) => root.open;

  static SheetNode _setOpen(SheetNode root, bool? value) =>
      root.copyWith(open: value);

  static List<ShadNode> _getContent(SheetNode root) => root.content;

  static SheetNode _setContent(SheetNode root, List<ShadNode> value) =>
      root.copyWith(content: value);

  static ShadNode? _getTrigger(SheetNode root) => root.trigger;

  static SheetNode _setTrigger(SheetNode root, ShadNode? value) =>
      root.copyWith(trigger: value);

  static ActionId? _getAction(SheetNode root) => root.action;

  static SheetNode _setAction(SheetNode root, ActionId? value) =>
      root.copyWith(action: value);

  static String? _getId(SheetNode root) => root.id;

  static SheetNode _setId(SheetNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed field descriptors over [DialogNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `DialogNodeFields.all`.
abstract final class DialogNodeFields {
  static const ZorphyField<DialogNode, String?> title =
      ZorphyField<DialogNode, String?>(
        name: 'title',
        jsonKey: 'title',
        pointer: DialogNode.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static const ZorphyField<DialogNode, String?> description =
      ZorphyField<DialogNode, String?>(
        name: 'description',
        jsonKey: 'description',
        pointer: DialogNode.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static const ZorphyField<DialogNode, bool?> open =
      ZorphyField<DialogNode, bool?>(
        name: 'open',
        jsonKey: 'open',
        pointer: DialogNode.openPointer,
        get: _getOpen,
        set: _setOpen,
      );

  static const ZorphyField<DialogNode, List<ButtonNode>> actions =
      ZorphyField<DialogNode, List<ButtonNode>>(
        name: 'actions',
        jsonKey: 'actions',
        pointer: DialogNode.actionsPointer,
        get: _getActions,
        set: _setActions,
      );

  static const ZorphyField<DialogNode, List<ShadNode>> content =
      ZorphyField<DialogNode, List<ShadNode>>(
        name: 'content',
        jsonKey: 'content',
        pointer: DialogNode.contentPointer,
        get: _getContent,
        set: _setContent,
      );

  static const ZorphyField<DialogNode, ShadNode?> trigger =
      ZorphyField<DialogNode, ShadNode?>(
        name: 'trigger',
        jsonKey: 'trigger',
        pointer: DialogNode.triggerPointer,
        get: _getTrigger,
        set: _setTrigger,
      );

  static const ZorphyField<DialogNode, ActionId?> action =
      ZorphyField<DialogNode, ActionId?>(
        name: 'action',
        jsonKey: 'action',
        pointer: DialogNode.actionPointer,
        get: _getAction,
        set: _setAction,
      );

  static const ZorphyField<DialogNode, String?> id =
      ZorphyField<DialogNode, String?>(
        name: 'id',
        jsonKey: 'id',
        pointer: DialogNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static final List<ZorphyField<DialogNode, Object?>> all = List.unmodifiable([
    title.asObject,
    description.asObject,
    open.asObject,
    actions.asObject,
    content.asObject,
    trigger.asObject,
    action.asObject,
    id.asObject,
  ]);

  static String? _getTitle(DialogNode root) => root.title;

  static DialogNode _setTitle(DialogNode root, String? value) =>
      root.copyWith(title: value);

  static String? _getDescription(DialogNode root) => root.description;

  static DialogNode _setDescription(DialogNode root, String? value) =>
      root.copyWith(description: value);

  static bool? _getOpen(DialogNode root) => root.open;

  static DialogNode _setOpen(DialogNode root, bool? value) =>
      root.copyWith(open: value);

  static List<ButtonNode> _getActions(DialogNode root) => root.actions;

  static DialogNode _setActions(DialogNode root, List<ButtonNode> value) =>
      root.copyWith(actions: value);

  static List<ShadNode> _getContent(DialogNode root) => root.content;

  static DialogNode _setContent(DialogNode root, List<ShadNode> value) =>
      root.copyWith(content: value);

  static ShadNode? _getTrigger(DialogNode root) => root.trigger;

  static DialogNode _setTrigger(DialogNode root, ShadNode? value) =>
      root.copyWith(trigger: value);

  static ActionId? _getAction(DialogNode root) => root.action;

  static DialogNode _setAction(DialogNode root, ActionId? value) =>
      root.copyWith(action: value);

  static String? _getId(DialogNode root) => root.id;

  static DialogNode _setId(DialogNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed field descriptors over [PopoverNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `PopoverNodeFields.all`.
abstract final class PopoverNodeFields {
  static const ZorphyField<PopoverNode, bool?> open =
      ZorphyField<PopoverNode, bool?>(
        name: 'open',
        jsonKey: 'open',
        pointer: PopoverNode.openPointer,
        get: _getOpen,
        set: _setOpen,
      );

  static const ZorphyField<PopoverNode, List<ShadNode>> content =
      ZorphyField<PopoverNode, List<ShadNode>>(
        name: 'content',
        jsonKey: 'content',
        pointer: PopoverNode.contentPointer,
        get: _getContent,
        set: _setContent,
      );

  static const ZorphyField<PopoverNode, ShadNode?> trigger =
      ZorphyField<PopoverNode, ShadNode?>(
        name: 'trigger',
        jsonKey: 'trigger',
        pointer: PopoverNode.triggerPointer,
        get: _getTrigger,
        set: _setTrigger,
      );

  static const ZorphyField<PopoverNode, ActionId?> action =
      ZorphyField<PopoverNode, ActionId?>(
        name: 'action',
        jsonKey: 'action',
        pointer: PopoverNode.actionPointer,
        get: _getAction,
        set: _setAction,
      );

  static const ZorphyField<PopoverNode, String?> id =
      ZorphyField<PopoverNode, String?>(
        name: 'id',
        jsonKey: 'id',
        pointer: PopoverNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static final List<ZorphyField<PopoverNode, Object?>> all = List.unmodifiable([
    open.asObject,
    content.asObject,
    trigger.asObject,
    action.asObject,
    id.asObject,
  ]);

  static bool? _getOpen(PopoverNode root) => root.open;

  static PopoverNode _setOpen(PopoverNode root, bool? value) =>
      root.copyWith(open: value);

  static List<ShadNode> _getContent(PopoverNode root) => root.content;

  static PopoverNode _setContent(PopoverNode root, List<ShadNode> value) =>
      root.copyWith(content: value);

  static ShadNode? _getTrigger(PopoverNode root) => root.trigger;

  static PopoverNode _setTrigger(PopoverNode root, ShadNode? value) =>
      root.copyWith(trigger: value);

  static ActionId? _getAction(PopoverNode root) => root.action;

  static PopoverNode _setAction(PopoverNode root, ActionId? value) =>
      root.copyWith(action: value);

  static String? _getId(PopoverNode root) => root.id;

  static PopoverNode _setId(PopoverNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed field descriptors over [ToastNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ToastNodeFields.all`.
abstract final class ToastNodeFields {
  static const ZorphyField<ToastNode, String> title =
      ZorphyField<ToastNode, String>(
        name: 'title',
        jsonKey: 'title',
        pointer: ToastNode.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static const ZorphyField<ToastNode, String?> description =
      ZorphyField<ToastNode, String?>(
        name: 'description',
        jsonKey: 'description',
        pointer: ToastNode.descriptionPointer,
        get: _getDescription,
        set: _setDescription,
      );

  static const ZorphyField<ToastNode, String?> variant =
      ZorphyField<ToastNode, String?>(
        name: 'variant',
        jsonKey: 'variant',
        pointer: ToastNode.variantPointer,
        get: _getVariant,
        set: _setVariant,
      );

  static const ZorphyField<ToastNode, ActionId?> action =
      ZorphyField<ToastNode, ActionId?>(
        name: 'action',
        jsonKey: 'action',
        pointer: ToastNode.actionPointer,
        get: _getAction,
        set: _setAction,
      );

  static const ZorphyField<ToastNode, String?> id =
      ZorphyField<ToastNode, String?>(
        name: 'id',
        jsonKey: 'id',
        pointer: ToastNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static final List<ZorphyField<ToastNode, Object?>> all = List.unmodifiable([
    title.asObject,
    description.asObject,
    variant.asObject,
    action.asObject,
    id.asObject,
  ]);

  static String _getTitle(ToastNode root) => root.title;

  static ToastNode _setTitle(ToastNode root, String value) =>
      root.copyWith(title: value);

  static String? _getDescription(ToastNode root) => root.description;

  static ToastNode _setDescription(ToastNode root, String? value) =>
      root.copyWith(description: value);

  static String? _getVariant(ToastNode root) => root.variant;

  static ToastNode _setVariant(ToastNode root, String? value) =>
      root.copyWith(variant: value);

  static ActionId? _getAction(ToastNode root) => root.action;

  static ToastNode _setAction(ToastNode root, ActionId? value) =>
      root.copyWith(action: value);

  static String? _getId(ToastNode root) => root.id;

  static ToastNode _setId(ToastNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed field descriptors over [RowNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `RowNodeFields.all`.
abstract final class RowNodeFields {
  static const ZorphyField<RowNode, List<ShadNode>> children =
      ZorphyField<RowNode, List<ShadNode>>(
        name: 'children',
        jsonKey: 'children',
        pointer: RowNode.childrenPointer,
        get: _getChildren,
        set: _setChildren,
      );

  static const ZorphyField<RowNode, String?> mainAxisAlignment =
      ZorphyField<RowNode, String?>(
        name: 'mainAxisAlignment',
        jsonKey: 'mainAxisAlignment',
        pointer: RowNode.mainAxisAlignmentPointer,
        get: _getMainAxisAlignment,
        set: _setMainAxisAlignment,
      );

  static const ZorphyField<RowNode, String?> crossAxisAlignment =
      ZorphyField<RowNode, String?>(
        name: 'crossAxisAlignment',
        jsonKey: 'crossAxisAlignment',
        pointer: RowNode.crossAxisAlignmentPointer,
        get: _getCrossAxisAlignment,
        set: _setCrossAxisAlignment,
      );

  static const ZorphyField<RowNode, double?> gap =
      ZorphyField<RowNode, double?>(
        name: 'gap',
        jsonKey: 'gap',
        pointer: RowNode.gapPointer,
        get: _getGap,
        set: _setGap,
      );

  static const ZorphyField<RowNode, String?> id = ZorphyField<RowNode, String?>(
    name: 'id',
    jsonKey: 'id',
    pointer: RowNode.idPointer,
    get: _getId,
    set: _setId,
  );

  static final List<ZorphyField<RowNode, Object?>> all = List.unmodifiable([
    children.asObject,
    mainAxisAlignment.asObject,
    crossAxisAlignment.asObject,
    gap.asObject,
    id.asObject,
  ]);

  static List<ShadNode> _getChildren(RowNode root) => root.children;

  static RowNode _setChildren(RowNode root, List<ShadNode> value) =>
      root.copyWith(children: value);

  static String? _getMainAxisAlignment(RowNode root) => root.mainAxisAlignment;

  static RowNode _setMainAxisAlignment(RowNode root, String? value) =>
      root.copyWith(mainAxisAlignment: value);

  static String? _getCrossAxisAlignment(RowNode root) =>
      root.crossAxisAlignment;

  static RowNode _setCrossAxisAlignment(RowNode root, String? value) =>
      root.copyWith(crossAxisAlignment: value);

  static double? _getGap(RowNode root) => root.gap;

  static RowNode _setGap(RowNode root, double? value) =>
      root.copyWith(gap: value);

  static String? _getId(RowNode root) => root.id;

  static RowNode _setId(RowNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed field descriptors over [ColumnNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ColumnNodeFields.all`.
abstract final class ColumnNodeFields {
  static const ZorphyField<ColumnNode, List<ShadNode>> children =
      ZorphyField<ColumnNode, List<ShadNode>>(
        name: 'children',
        jsonKey: 'children',
        pointer: ColumnNode.childrenPointer,
        get: _getChildren,
        set: _setChildren,
      );

  static const ZorphyField<ColumnNode, String?> mainAxisAlignment =
      ZorphyField<ColumnNode, String?>(
        name: 'mainAxisAlignment',
        jsonKey: 'mainAxisAlignment',
        pointer: ColumnNode.mainAxisAlignmentPointer,
        get: _getMainAxisAlignment,
        set: _setMainAxisAlignment,
      );

  static const ZorphyField<ColumnNode, String?> crossAxisAlignment =
      ZorphyField<ColumnNode, String?>(
        name: 'crossAxisAlignment',
        jsonKey: 'crossAxisAlignment',
        pointer: ColumnNode.crossAxisAlignmentPointer,
        get: _getCrossAxisAlignment,
        set: _setCrossAxisAlignment,
      );

  static const ZorphyField<ColumnNode, double?> gap =
      ZorphyField<ColumnNode, double?>(
        name: 'gap',
        jsonKey: 'gap',
        pointer: ColumnNode.gapPointer,
        get: _getGap,
        set: _setGap,
      );

  static const ZorphyField<ColumnNode, String?> id =
      ZorphyField<ColumnNode, String?>(
        name: 'id',
        jsonKey: 'id',
        pointer: ColumnNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static final List<ZorphyField<ColumnNode, Object?>> all = List.unmodifiable([
    children.asObject,
    mainAxisAlignment.asObject,
    crossAxisAlignment.asObject,
    gap.asObject,
    id.asObject,
  ]);

  static List<ShadNode> _getChildren(ColumnNode root) => root.children;

  static ColumnNode _setChildren(ColumnNode root, List<ShadNode> value) =>
      root.copyWith(children: value);

  static String? _getMainAxisAlignment(ColumnNode root) =>
      root.mainAxisAlignment;

  static ColumnNode _setMainAxisAlignment(ColumnNode root, String? value) =>
      root.copyWith(mainAxisAlignment: value);

  static String? _getCrossAxisAlignment(ColumnNode root) =>
      root.crossAxisAlignment;

  static ColumnNode _setCrossAxisAlignment(ColumnNode root, String? value) =>
      root.copyWith(crossAxisAlignment: value);

  static double? _getGap(ColumnNode root) => root.gap;

  static ColumnNode _setGap(ColumnNode root, double? value) =>
      root.copyWith(gap: value);

  static String? _getId(ColumnNode root) => root.id;

  static ColumnNode _setId(ColumnNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed field descriptors over [StackNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `StackNodeFields.all`.
abstract final class StackNodeFields {
  static const ZorphyField<StackNode, List<ShadNode>> children =
      ZorphyField<StackNode, List<ShadNode>>(
        name: 'children',
        jsonKey: 'children',
        pointer: StackNode.childrenPointer,
        get: _getChildren,
        set: _setChildren,
      );

  static const ZorphyField<StackNode, String?> alignment =
      ZorphyField<StackNode, String?>(
        name: 'alignment',
        jsonKey: 'alignment',
        pointer: StackNode.alignmentPointer,
        get: _getAlignment,
        set: _setAlignment,
      );

  static const ZorphyField<StackNode, String?> id =
      ZorphyField<StackNode, String?>(
        name: 'id',
        jsonKey: 'id',
        pointer: StackNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static final List<ZorphyField<StackNode, Object?>> all = List.unmodifiable([
    children.asObject,
    alignment.asObject,
    id.asObject,
  ]);

  static List<ShadNode> _getChildren(StackNode root) => root.children;

  static StackNode _setChildren(StackNode root, List<ShadNode> value) =>
      root.copyWith(children: value);

  static String? _getAlignment(StackNode root) => root.alignment;

  static StackNode _setAlignment(StackNode root, String? value) =>
      root.copyWith(alignment: value);

  static String? _getId(StackNode root) => root.id;

  static StackNode _setId(StackNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed field descriptors over [PaddingNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `PaddingNodeFields.all`.
abstract final class PaddingNodeFields {
  static const ZorphyField<PaddingNode, PaddingSpec> padding =
      ZorphyField<PaddingNode, PaddingSpec>(
        name: 'padding',
        jsonKey: 'padding',
        pointer: PaddingNode.paddingPointer,
        get: _getPadding,
        set: _setPadding,
      );

  static const ZorphyField<PaddingNode, ShadNode?> child =
      ZorphyField<PaddingNode, ShadNode?>(
        name: 'child',
        jsonKey: 'child',
        pointer: PaddingNode.childPointer,
        get: _getChild,
        set: _setChild,
      );

  static const ZorphyField<PaddingNode, String?> id =
      ZorphyField<PaddingNode, String?>(
        name: 'id',
        jsonKey: 'id',
        pointer: PaddingNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static final List<ZorphyField<PaddingNode, Object?>> all = List.unmodifiable([
    padding.asObject,
    child.asObject,
    id.asObject,
  ]);

  static PaddingSpec _getPadding(PaddingNode root) => root.padding;

  static PaddingNode _setPadding(PaddingNode root, PaddingSpec value) =>
      root.copyWith(padding: value);

  static ShadNode? _getChild(PaddingNode root) => root.child;

  static PaddingNode _setChild(PaddingNode root, ShadNode? value) =>
      root.copyWith(child: value);

  static String? _getId(PaddingNode root) => root.id;

  static PaddingNode _setId(PaddingNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed field descriptors over [ExpandedNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ExpandedNodeFields.all`.
abstract final class ExpandedNodeFields {
  static const ZorphyField<ExpandedNode, ShadNode> child =
      ZorphyField<ExpandedNode, ShadNode>(
        name: 'child',
        jsonKey: 'child',
        pointer: ExpandedNode.childPointer,
        get: _getChild,
        set: _setChild,
      );

  static const ZorphyField<ExpandedNode, int?> flex =
      ZorphyField<ExpandedNode, int?>(
        name: 'flex',
        jsonKey: 'flex',
        pointer: ExpandedNode.flexPointer,
        get: _getFlex,
        set: _setFlex,
      );

  static const ZorphyField<ExpandedNode, String?> id =
      ZorphyField<ExpandedNode, String?>(
        name: 'id',
        jsonKey: 'id',
        pointer: ExpandedNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static final List<ZorphyField<ExpandedNode, Object?>> all = List.unmodifiable(
    [child.asObject, flex.asObject, id.asObject],
  );

  static ShadNode _getChild(ExpandedNode root) => root.child;

  static ExpandedNode _setChild(ExpandedNode root, ShadNode value) =>
      root.copyWith(child: value);

  static int? _getFlex(ExpandedNode root) => root.flex;

  static ExpandedNode _setFlex(ExpandedNode root, int? value) =>
      root.copyWith(flex: value);

  static String? _getId(ExpandedNode root) => root.id;

  static ExpandedNode _setId(ExpandedNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed field descriptors over [SizedBoxNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SizedBoxNodeFields.all`.
abstract final class SizedBoxNodeFields {
  static const ZorphyField<SizedBoxNode, ShadNode?> child =
      ZorphyField<SizedBoxNode, ShadNode?>(
        name: 'child',
        jsonKey: 'child',
        pointer: SizedBoxNode.childPointer,
        get: _getChild,
        set: _setChild,
      );

  static const ZorphyField<SizedBoxNode, double?> width =
      ZorphyField<SizedBoxNode, double?>(
        name: 'width',
        jsonKey: 'width',
        pointer: SizedBoxNode.widthPointer,
        get: _getWidth,
        set: _setWidth,
      );

  static const ZorphyField<SizedBoxNode, double?> height =
      ZorphyField<SizedBoxNode, double?>(
        name: 'height',
        jsonKey: 'height',
        pointer: SizedBoxNode.heightPointer,
        get: _getHeight,
        set: _setHeight,
      );

  static const ZorphyField<SizedBoxNode, String?> id =
      ZorphyField<SizedBoxNode, String?>(
        name: 'id',
        jsonKey: 'id',
        pointer: SizedBoxNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static final List<ZorphyField<SizedBoxNode, Object?>> all = List.unmodifiable(
    [child.asObject, width.asObject, height.asObject, id.asObject],
  );

  static ShadNode? _getChild(SizedBoxNode root) => root.child;

  static SizedBoxNode _setChild(SizedBoxNode root, ShadNode? value) =>
      root.copyWith(child: value);

  static double? _getWidth(SizedBoxNode root) => root.width;

  static SizedBoxNode _setWidth(SizedBoxNode root, double? value) =>
      root.copyWith(width: value);

  static double? _getHeight(SizedBoxNode root) => root.height;

  static SizedBoxNode _setHeight(SizedBoxNode root, double? value) =>
      root.copyWith(height: value);

  static String? _getId(SizedBoxNode root) => root.id;

  static SizedBoxNode _setId(SizedBoxNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed field descriptors over [ListViewNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ListViewNodeFields.all`.
abstract final class ListViewNodeFields {
  static const ZorphyField<ListViewNode, List<ShadNode>> children =
      ZorphyField<ListViewNode, List<ShadNode>>(
        name: 'children',
        jsonKey: 'children',
        pointer: ListViewNode.childrenPointer,
        get: _getChildren,
        set: _setChildren,
      );

  static const ZorphyField<ListViewNode, double?> spacing =
      ZorphyField<ListViewNode, double?>(
        name: 'spacing',
        jsonKey: 'spacing',
        pointer: ListViewNode.spacingPointer,
        get: _getSpacing,
        set: _setSpacing,
      );

  static const ZorphyField<ListViewNode, bool?> shrinkWrap =
      ZorphyField<ListViewNode, bool?>(
        name: 'shrinkWrap',
        jsonKey: 'shrinkWrap',
        pointer: ListViewNode.shrinkWrapPointer,
        get: _getShrinkWrap,
        set: _setShrinkWrap,
      );

  static const ZorphyField<ListViewNode, bool?> reverse =
      ZorphyField<ListViewNode, bool?>(
        name: 'reverse',
        jsonKey: 'reverse',
        pointer: ListViewNode.reversePointer,
        get: _getReverse,
        set: _setReverse,
      );

  static const ZorphyField<ListViewNode, String?> id =
      ZorphyField<ListViewNode, String?>(
        name: 'id',
        jsonKey: 'id',
        pointer: ListViewNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static final List<ZorphyField<ListViewNode, Object?>> all = List.unmodifiable(
    [
      children.asObject,
      spacing.asObject,
      shrinkWrap.asObject,
      reverse.asObject,
      id.asObject,
    ],
  );

  static List<ShadNode> _getChildren(ListViewNode root) => root.children;

  static ListViewNode _setChildren(ListViewNode root, List<ShadNode> value) =>
      root.copyWith(children: value);

  static double? _getSpacing(ListViewNode root) => root.spacing;

  static ListViewNode _setSpacing(ListViewNode root, double? value) =>
      root.copyWith(spacing: value);

  static bool? _getShrinkWrap(ListViewNode root) => root.shrinkWrap;

  static ListViewNode _setShrinkWrap(ListViewNode root, bool? value) =>
      root.copyWith(shrinkWrap: value);

  static bool? _getReverse(ListViewNode root) => root.reverse;

  static ListViewNode _setReverse(ListViewNode root, bool? value) =>
      root.copyWith(reverse: value);

  static String? _getId(ListViewNode root) => root.id;

  static ListViewNode _setId(ListViewNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed field descriptors over [ImageNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ImageNodeFields.all`.
abstract final class ImageNodeFields {
  static const ZorphyField<ImageNode, String> src =
      ZorphyField<ImageNode, String>(
        name: 'src',
        jsonKey: 'src',
        pointer: ImageNode.srcPointer,
        get: _getSrc,
        set: _setSrc,
      );

  static const ZorphyField<ImageNode, String?> fit =
      ZorphyField<ImageNode, String?>(
        name: 'fit',
        jsonKey: 'fit',
        pointer: ImageNode.fitPointer,
        get: _getFit,
        set: _setFit,
      );

  static const ZorphyField<ImageNode, double?> width =
      ZorphyField<ImageNode, double?>(
        name: 'width',
        jsonKey: 'width',
        pointer: ImageNode.widthPointer,
        get: _getWidth,
        set: _setWidth,
      );

  static const ZorphyField<ImageNode, double?> height =
      ZorphyField<ImageNode, double?>(
        name: 'height',
        jsonKey: 'height',
        pointer: ImageNode.heightPointer,
        get: _getHeight,
        set: _setHeight,
      );

  static const ZorphyField<ImageNode, String?> alt =
      ZorphyField<ImageNode, String?>(
        name: 'alt',
        jsonKey: 'alt',
        pointer: ImageNode.altPointer,
        get: _getAlt,
        set: _setAlt,
      );

  static const ZorphyField<ImageNode, String?> id =
      ZorphyField<ImageNode, String?>(
        name: 'id',
        jsonKey: 'id',
        pointer: ImageNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static final List<ZorphyField<ImageNode, Object?>> all = List.unmodifiable([
    src.asObject,
    fit.asObject,
    width.asObject,
    height.asObject,
    alt.asObject,
    id.asObject,
  ]);

  static String _getSrc(ImageNode root) => root.src;

  static ImageNode _setSrc(ImageNode root, String value) =>
      root.copyWith(src: value);

  static String? _getFit(ImageNode root) => root.fit;

  static ImageNode _setFit(ImageNode root, String? value) =>
      root.copyWith(fit: value);

  static double? _getWidth(ImageNode root) => root.width;

  static ImageNode _setWidth(ImageNode root, double? value) =>
      root.copyWith(width: value);

  static double? _getHeight(ImageNode root) => root.height;

  static ImageNode _setHeight(ImageNode root, double? value) =>
      root.copyWith(height: value);

  static String? _getAlt(ImageNode root) => root.alt;

  static ImageNode _setAlt(ImageNode root, String? value) =>
      root.copyWith(alt: value);

  static String? _getId(ImageNode root) => root.id;

  static ImageNode _setId(ImageNode root, String? value) =>
      root.copyWith(id: value);
}

/// Typed field descriptors over [IconNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `IconNodeFields.all`.
abstract final class IconNodeFields {
  static const ZorphyField<IconNode, String> name =
      ZorphyField<IconNode, String>(
        name: 'name',
        jsonKey: 'name',
        pointer: IconNode.namePointer,
        get: _getName,
        set: _setName,
      );

  static const ZorphyField<IconNode, double?> size =
      ZorphyField<IconNode, double?>(
        name: 'size',
        jsonKey: 'size',
        pointer: IconNode.sizePointer,
        get: _getSize,
        set: _setSize,
      );

  static const ZorphyField<IconNode, String?> style =
      ZorphyField<IconNode, String?>(
        name: 'style',
        jsonKey: 'style',
        pointer: IconNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static const ZorphyField<IconNode, String?> id =
      ZorphyField<IconNode, String?>(
        name: 'id',
        jsonKey: 'id',
        pointer: IconNode.idPointer,
        get: _getId,
        set: _setId,
      );

  static final List<ZorphyField<IconNode, Object?>> all = List.unmodifiable([
    name.asObject,
    size.asObject,
    style.asObject,
    id.asObject,
  ]);

  static String _getName(IconNode root) => root.name;

  static IconNode _setName(IconNode root, String value) =>
      root.copyWith(name: value);

  static double? _getSize(IconNode root) => root.size;

  static IconNode _setSize(IconNode root, double? value) =>
      root.copyWith(size: value);

  static String? _getStyle(IconNode root) => root.style;

  static IconNode _setStyle(IconNode root, String? value) =>
      root.copyWith(style: value);

  static String? _getId(IconNode root) => root.id;

  static IconNode _setId(IconNode root, String? value) =>
      root.copyWith(id: value);
}

extension ShadNodeWhenE on ShadNode {
  T when<T>({
    required T Function(UnknownNode) unknownNode,
    required T Function(ButtonNode) buttonNode,
    required T Function(BadgeNode) badgeNode,
    required T Function(TextNode) textNode,
    required T Function(CardNode) cardNode,
    required T Function(CardHeaderNode) cardHeaderNode,
    required T Function(CardFooterNode) cardFooterNode,
    required T Function(ProgressNode) progressNode,
    required T Function(SeparatorNode) separatorNode,
    required T Function(InputNode) inputNode,
    required T Function(SelectNode) selectNode,
    required T Function(SelectOptionNode) selectOptionNode,
    required T Function(CheckboxNode) checkboxNode,
    required T Function(SwitchNode) switchNode,
    required T Function(RadioGroupNode) radioGroupNode,
    required T Function(RadioOptionNode) radioOptionNode,
    required T Function(FormItemNode) formItemNode,
    required T Function(TabsNode) tabsNode,
    required T Function(TabNode) tabNode,
    required T Function(TabPaneNode) tabPaneNode,
    required T Function(TooltipNode) tooltipNode,
    required T Function(SheetNode) sheetNode,
    required T Function(DialogNode) dialogNode,
    required T Function(PopoverNode) popoverNode,
    required T Function(ToastNode) toastNode,
    required T Function(RowNode) rowNode,
    required T Function(ColumnNode) columnNode,
    required T Function(StackNode) stackNode,
    required T Function(PaddingNode) paddingNode,
    required T Function(ExpandedNode) expandedNode,
    required T Function(SizedBoxNode) sizedBoxNode,
    required T Function(ListViewNode) listViewNode,
    required T Function(ImageNode) imageNode,
    required T Function(IconNode) iconNode,
  }) {
    return switch (this) {
      UnknownNode value => unknownNode(value),
      ButtonNode value => buttonNode(value),
      BadgeNode value => badgeNode(value),
      TextNode value => textNode(value),
      CardNode value => cardNode(value),
      CardHeaderNode value => cardHeaderNode(value),
      CardFooterNode value => cardFooterNode(value),
      ProgressNode value => progressNode(value),
      SeparatorNode value => separatorNode(value),
      InputNode value => inputNode(value),
      SelectNode value => selectNode(value),
      SelectOptionNode value => selectOptionNode(value),
      CheckboxNode value => checkboxNode(value),
      SwitchNode value => switchNode(value),
      RadioGroupNode value => radioGroupNode(value),
      RadioOptionNode value => radioOptionNode(value),
      FormItemNode value => formItemNode(value),
      TabsNode value => tabsNode(value),
      TabNode value => tabNode(value),
      TabPaneNode value => tabPaneNode(value),
      TooltipNode value => tooltipNode(value),
      SheetNode value => sheetNode(value),
      DialogNode value => dialogNode(value),
      PopoverNode value => popoverNode(value),
      ToastNode value => toastNode(value),
      RowNode value => rowNode(value),
      ColumnNode value => columnNode(value),
      StackNode value => stackNode(value),
      PaddingNode value => paddingNode(value),
      ExpandedNode value => expandedNode(value),
      SizedBoxNode value => sizedBoxNode(value),
      ListViewNode value => listViewNode(value),
      ImageNode value => imageNode(value),
      IconNode value => iconNode(value),
    };
  }

  T maybeWhen<T>({
    T Function(UnknownNode)? unknownNode,
    T Function(ButtonNode)? buttonNode,
    T Function(BadgeNode)? badgeNode,
    T Function(TextNode)? textNode,
    T Function(CardNode)? cardNode,
    T Function(CardHeaderNode)? cardHeaderNode,
    T Function(CardFooterNode)? cardFooterNode,
    T Function(ProgressNode)? progressNode,
    T Function(SeparatorNode)? separatorNode,
    T Function(InputNode)? inputNode,
    T Function(SelectNode)? selectNode,
    T Function(SelectOptionNode)? selectOptionNode,
    T Function(CheckboxNode)? checkboxNode,
    T Function(SwitchNode)? switchNode,
    T Function(RadioGroupNode)? radioGroupNode,
    T Function(RadioOptionNode)? radioOptionNode,
    T Function(FormItemNode)? formItemNode,
    T Function(TabsNode)? tabsNode,
    T Function(TabNode)? tabNode,
    T Function(TabPaneNode)? tabPaneNode,
    T Function(TooltipNode)? tooltipNode,
    T Function(SheetNode)? sheetNode,
    T Function(DialogNode)? dialogNode,
    T Function(PopoverNode)? popoverNode,
    T Function(ToastNode)? toastNode,
    T Function(RowNode)? rowNode,
    T Function(ColumnNode)? columnNode,
    T Function(StackNode)? stackNode,
    T Function(PaddingNode)? paddingNode,
    T Function(ExpandedNode)? expandedNode,
    T Function(SizedBoxNode)? sizedBoxNode,
    T Function(ListViewNode)? listViewNode,
    T Function(ImageNode)? imageNode,
    T Function(IconNode)? iconNode,
    required T Function() orElse,
  }) {
    final self = this;
    if (self is UnknownNode) {
      final callback = unknownNode;
      return callback == null ? orElse() : callback(self);
    }
    if (self is ButtonNode) {
      final callback = buttonNode;
      return callback == null ? orElse() : callback(self);
    }
    if (self is BadgeNode) {
      final callback = badgeNode;
      return callback == null ? orElse() : callback(self);
    }
    if (self is TextNode) {
      final callback = textNode;
      return callback == null ? orElse() : callback(self);
    }
    if (self is CardNode) {
      final callback = cardNode;
      return callback == null ? orElse() : callback(self);
    }
    if (self is CardHeaderNode) {
      final callback = cardHeaderNode;
      return callback == null ? orElse() : callback(self);
    }
    if (self is CardFooterNode) {
      final callback = cardFooterNode;
      return callback == null ? orElse() : callback(self);
    }
    if (self is ProgressNode) {
      final callback = progressNode;
      return callback == null ? orElse() : callback(self);
    }
    if (self is SeparatorNode) {
      final callback = separatorNode;
      return callback == null ? orElse() : callback(self);
    }
    if (self is InputNode) {
      final callback = inputNode;
      return callback == null ? orElse() : callback(self);
    }
    if (self is SelectNode) {
      final callback = selectNode;
      return callback == null ? orElse() : callback(self);
    }
    if (self is SelectOptionNode) {
      final callback = selectOptionNode;
      return callback == null ? orElse() : callback(self);
    }
    if (self is CheckboxNode) {
      final callback = checkboxNode;
      return callback == null ? orElse() : callback(self);
    }
    if (self is SwitchNode) {
      final callback = switchNode;
      return callback == null ? orElse() : callback(self);
    }
    if (self is RadioGroupNode) {
      final callback = radioGroupNode;
      return callback == null ? orElse() : callback(self);
    }
    if (self is RadioOptionNode) {
      final callback = radioOptionNode;
      return callback == null ? orElse() : callback(self);
    }
    if (self is FormItemNode) {
      final callback = formItemNode;
      return callback == null ? orElse() : callback(self);
    }
    if (self is TabsNode) {
      final callback = tabsNode;
      return callback == null ? orElse() : callback(self);
    }
    if (self is TabNode) {
      final callback = tabNode;
      return callback == null ? orElse() : callback(self);
    }
    if (self is TabPaneNode) {
      final callback = tabPaneNode;
      return callback == null ? orElse() : callback(self);
    }
    if (self is TooltipNode) {
      final callback = tooltipNode;
      return callback == null ? orElse() : callback(self);
    }
    if (self is SheetNode) {
      final callback = sheetNode;
      return callback == null ? orElse() : callback(self);
    }
    if (self is DialogNode) {
      final callback = dialogNode;
      return callback == null ? orElse() : callback(self);
    }
    if (self is PopoverNode) {
      final callback = popoverNode;
      return callback == null ? orElse() : callback(self);
    }
    if (self is ToastNode) {
      final callback = toastNode;
      return callback == null ? orElse() : callback(self);
    }
    if (self is RowNode) {
      final callback = rowNode;
      return callback == null ? orElse() : callback(self);
    }
    if (self is ColumnNode) {
      final callback = columnNode;
      return callback == null ? orElse() : callback(self);
    }
    if (self is StackNode) {
      final callback = stackNode;
      return callback == null ? orElse() : callback(self);
    }
    if (self is PaddingNode) {
      final callback = paddingNode;
      return callback == null ? orElse() : callback(self);
    }
    if (self is ExpandedNode) {
      final callback = expandedNode;
      return callback == null ? orElse() : callback(self);
    }
    if (self is SizedBoxNode) {
      final callback = sizedBoxNode;
      return callback == null ? orElse() : callback(self);
    }
    if (self is ListViewNode) {
      final callback = listViewNode;
      return callback == null ? orElse() : callback(self);
    }
    if (self is ImageNode) {
      final callback = imageNode;
      return callback == null ? orElse() : callback(self);
    }
    if (self is IconNode) {
      final callback = iconNode;
      return callback == null ? orElse() : callback(self);
    }
    return orElse();
  }
}

extension UnknownNodeMorphing on UnknownNode {
  ButtonNode changeToButtonNode({
    String? label,
    String? variant,
    String? size,
    ActionId? action,
    String? id,
  }) {
    return ButtonNode.fromTrusted(
      label: label,
      variant: variant,
      size: size,
      action: action,
      id: id ?? this.id,
    );
  }

  BadgeNode changeToBadgeNode({
    required String label,
    String? variant,
    String? id,
  }) {
    return BadgeNode.fromTrusted(
      label: label,
      variant: variant,
      id: id ?? this.id,
    );
  }

  TextNode changeToTextNode({
    required String text,
    String? style,
    String? align,
    String? id,
  }) {
    return TextNode.fromTrusted(
      text: text,
      style: style,
      align: align,
      id: id ?? this.id,
    );
  }

  CardNode changeToCardNode({
    String? title,
    String? description,
    required List<ShadNode> content,
    ShadNode? header,
    ShadNode? footer,
    String? id,
  }) {
    return CardNode.fromTrusted(
      title: title,
      description: description,
      content: content,
      header: header,
      footer: footer,
      id: id ?? this.id,
    );
  }

  CardHeaderNode changeToCardHeaderNode({
    String? title,
    String? description,
    String? id,
  }) {
    return CardHeaderNode.fromTrusted(
      title: title,
      description: description,
      id: id ?? this.id,
    );
  }

  CardFooterNode changeToCardFooterNode({
    required List<ShadNode> content,
    String? id,
  }) {
    return CardFooterNode.fromTrusted(content: content, id: id ?? this.id);
  }

  ProgressNode changeToProgressNode({
    required double value,
    bool? indeterminate,
    String? id,
  }) {
    return ProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      id: id ?? this.id,
    );
  }

  SeparatorNode changeToSeparatorNode({String? orientation, String? id}) {
    return SeparatorNode.fromTrusted(
      orientation: orientation,
      id: id ?? this.id,
    );
  }

  InputNode changeToInputNode({
    String? value,
    String? placeholder,
    String? label,
    String? helper,
    String? errorText,
    bool? enabled,
    bool? obscure,
    String? keyboard,
    ActionId? action,
    String? id,
  }) {
    return InputNode.fromTrusted(
      value: value,
      placeholder: placeholder,
      label: label,
      helper: helper,
      errorText: errorText,
      enabled: enabled,
      obscure: obscure,
      keyboard: keyboard,
      action: action,
      id: id ?? this.id,
    );
  }

  SelectNode changeToSelectNode({
    required List<SelectOptionNode> options,
    String? value,
    String? placeholder,
    String? label,
    bool? enabled,
    String? id,
  }) {
    return SelectNode.fromTrusted(
      options: options,
      value: value,
      placeholder: placeholder,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  SelectOptionNode changeToSelectOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return SelectOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  CheckboxNode changeToCheckboxNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return CheckboxNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  SwitchNode changeToSwitchNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return SwitchNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioGroupNode changeToRadioGroupNode({
    required List<RadioOptionNode> options,
    String? value,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return RadioGroupNode.fromTrusted(
      options: options,
      value: value,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioOptionNode changeToRadioOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return RadioOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  FormItemNode changeToFormItemNode({
    required String label,
    required ShadNode field,
    String? helper,
    String? errorText,
    bool? required_,
    String? id,
  }) {
    return FormItemNode.fromTrusted(
      label: label,
      field: field,
      helper: helper,
      errorText: errorText,
      required_: required_,
      id: id ?? this.id,
    );
  }

  TabsNode changeToTabsNode({
    required List<TabNode> tabs,
    required List<TabPaneNode> panes,
    String? value,
    ActionId? action,
    String? id,
  }) {
    return TabsNode.fromTrusted(
      tabs: tabs,
      panes: panes,
      value: value,
      action: action,
      id: id ?? this.id,
    );
  }

  TabNode changeToTabNode({
    required String value,
    required String label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return TabNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  TabPaneNode changeToTabPaneNode({
    required String value,
    required List<ShadNode> content,
    String? id,
  }) {
    return TabPaneNode.fromTrusted(
      value: value,
      content: content,
      id: id ?? this.id,
    );
  }

  TooltipNode changeToTooltipNode({
    required String message,
    ShadNode? child,
    String? id,
  }) {
    return TooltipNode.fromTrusted(
      message: message,
      child: child,
      id: id ?? this.id,
    );
  }

  SheetNode changeToSheetNode({
    String? side,
    String? title,
    String? description,
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return SheetNode.fromTrusted(
      side: side,
      title: title,
      description: description,
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  DialogNode changeToDialogNode({
    String? title,
    String? description,
    bool? open,
    required List<ButtonNode> actions,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return DialogNode.fromTrusted(
      title: title,
      description: description,
      open: open,
      actions: actions,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  PopoverNode changeToPopoverNode({
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return PopoverNode.fromTrusted(
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  ToastNode changeToToastNode({
    required String title,
    String? description,
    String? variant,
    ActionId? action,
    String? id,
  }) {
    return ToastNode.fromTrusted(
      title: title,
      description: description,
      variant: variant,
      action: action,
      id: id ?? this.id,
    );
  }

  RowNode changeToRowNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return RowNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  ColumnNode changeToColumnNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return ColumnNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  StackNode changeToStackNode({
    required List<ShadNode> children,
    String? alignment,
    String? id,
  }) {
    return StackNode.fromTrusted(
      children: children,
      alignment: alignment,
      id: id ?? this.id,
    );
  }

  PaddingNode changeToPaddingNode({
    required PaddingSpec padding,
    ShadNode? child,
    String? id,
  }) {
    return PaddingNode.fromTrusted(
      padding: padding,
      child: child,
      id: id ?? this.id,
    );
  }

  ExpandedNode changeToExpandedNode({
    required ShadNode child,
    int? flex,
    String? id,
  }) {
    return ExpandedNode.fromTrusted(
      child: child,
      flex: flex,
      id: id ?? this.id,
    );
  }

  SizedBoxNode changeToSizedBoxNode({
    ShadNode? child,
    double? width,
    double? height,
    String? id,
  }) {
    return SizedBoxNode.fromTrusted(
      child: child,
      width: width,
      height: height,
      id: id ?? this.id,
    );
  }

  ListViewNode changeToListViewNode({
    required List<ShadNode> children,
    double? spacing,
    bool? shrinkWrap,
    bool? reverse,
    String? id,
  }) {
    return ListViewNode.fromTrusted(
      children: children,
      spacing: spacing,
      shrinkWrap: shrinkWrap,
      reverse: reverse,
      id: id ?? this.id,
    );
  }

  ImageNode changeToImageNode({
    required String src,
    String? fit,
    double? width,
    double? height,
    String? alt,
    String? id,
  }) {
    return ImageNode.fromTrusted(
      src: src,
      fit: fit,
      width: width,
      height: height,
      alt: alt,
      id: id ?? this.id,
    );
  }

  IconNode changeToIconNode({
    required String name,
    double? size,
    String? style,
    String? id,
  }) {
    return IconNode.fromTrusted(
      name: name,
      size: size,
      style: style,
      id: id ?? this.id,
    );
  }
}

extension ButtonNodeMorphing on ButtonNode {
  UnknownNode changeToUnknownNode({
    required String widgetType,
    required Map<String, dynamic> raw,
    String? id,
  }) {
    return UnknownNode.fromTrusted(
      widgetType: widgetType,
      raw: raw,
      id: id ?? this.id,
    );
  }

  BadgeNode changeToBadgeNode({
    required String label,
    String? variant,
    String? id,
  }) {
    return BadgeNode.fromTrusted(
      label: label,
      variant: variant ?? this.variant,
      id: id ?? this.id,
    );
  }

  TextNode changeToTextNode({
    required String text,
    String? style,
    String? align,
    String? id,
  }) {
    return TextNode.fromTrusted(
      text: text,
      style: style,
      align: align,
      id: id ?? this.id,
    );
  }

  CardNode changeToCardNode({
    String? title,
    String? description,
    required List<ShadNode> content,
    ShadNode? header,
    ShadNode? footer,
    String? id,
  }) {
    return CardNode.fromTrusted(
      title: title,
      description: description,
      content: content,
      header: header,
      footer: footer,
      id: id ?? this.id,
    );
  }

  CardHeaderNode changeToCardHeaderNode({
    String? title,
    String? description,
    String? id,
  }) {
    return CardHeaderNode.fromTrusted(
      title: title,
      description: description,
      id: id ?? this.id,
    );
  }

  CardFooterNode changeToCardFooterNode({
    required List<ShadNode> content,
    String? id,
  }) {
    return CardFooterNode.fromTrusted(content: content, id: id ?? this.id);
  }

  ProgressNode changeToProgressNode({
    required double value,
    bool? indeterminate,
    String? id,
  }) {
    return ProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      id: id ?? this.id,
    );
  }

  SeparatorNode changeToSeparatorNode({String? orientation, String? id}) {
    return SeparatorNode.fromTrusted(
      orientation: orientation,
      id: id ?? this.id,
    );
  }

  InputNode changeToInputNode({
    String? value,
    String? placeholder,
    String? label,
    String? helper,
    String? errorText,
    bool? enabled,
    bool? obscure,
    String? keyboard,
    ActionId? action,
    String? id,
  }) {
    return InputNode.fromTrusted(
      value: value,
      placeholder: placeholder,
      label: label ?? this.label,
      helper: helper,
      errorText: errorText,
      enabled: enabled,
      obscure: obscure,
      keyboard: keyboard,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  SelectNode changeToSelectNode({
    required List<SelectOptionNode> options,
    String? value,
    String? placeholder,
    String? label,
    bool? enabled,
    String? id,
  }) {
    return SelectNode.fromTrusted(
      options: options,
      value: value,
      placeholder: placeholder,
      label: label ?? this.label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  SelectOptionNode changeToSelectOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return SelectOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  CheckboxNode changeToCheckboxNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return CheckboxNode.fromTrusted(
      value: value,
      label: label ?? this.label,
      enabled: enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  SwitchNode changeToSwitchNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return SwitchNode.fromTrusted(
      value: value,
      label: label ?? this.label,
      enabled: enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  RadioGroupNode changeToRadioGroupNode({
    required List<RadioOptionNode> options,
    String? value,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return RadioGroupNode.fromTrusted(
      options: options,
      value: value,
      enabled: enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  RadioOptionNode changeToRadioOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return RadioOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  FormItemNode changeToFormItemNode({
    required String label,
    required ShadNode field,
    String? helper,
    String? errorText,
    bool? required_,
    String? id,
  }) {
    return FormItemNode.fromTrusted(
      label: label,
      field: field,
      helper: helper,
      errorText: errorText,
      required_: required_,
      id: id ?? this.id,
    );
  }

  TabsNode changeToTabsNode({
    required List<TabNode> tabs,
    required List<TabPaneNode> panes,
    String? value,
    ActionId? action,
    String? id,
  }) {
    return TabsNode.fromTrusted(
      tabs: tabs,
      panes: panes,
      value: value,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  TabNode changeToTabNode({
    required String value,
    required String label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return TabNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  TabPaneNode changeToTabPaneNode({
    required String value,
    required List<ShadNode> content,
    String? id,
  }) {
    return TabPaneNode.fromTrusted(
      value: value,
      content: content,
      id: id ?? this.id,
    );
  }

  TooltipNode changeToTooltipNode({
    required String message,
    ShadNode? child,
    String? id,
  }) {
    return TooltipNode.fromTrusted(
      message: message,
      child: child,
      id: id ?? this.id,
    );
  }

  SheetNode changeToSheetNode({
    String? side,
    String? title,
    String? description,
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return SheetNode.fromTrusted(
      side: side,
      title: title,
      description: description,
      open: open,
      content: content,
      trigger: trigger,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  DialogNode changeToDialogNode({
    String? title,
    String? description,
    bool? open,
    required List<ButtonNode> actions,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return DialogNode.fromTrusted(
      title: title,
      description: description,
      open: open,
      actions: actions,
      content: content,
      trigger: trigger,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  PopoverNode changeToPopoverNode({
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return PopoverNode.fromTrusted(
      open: open,
      content: content,
      trigger: trigger,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  ToastNode changeToToastNode({
    required String title,
    String? description,
    String? variant,
    ActionId? action,
    String? id,
  }) {
    return ToastNode.fromTrusted(
      title: title,
      description: description,
      variant: variant ?? this.variant,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  RowNode changeToRowNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return RowNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  ColumnNode changeToColumnNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return ColumnNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  StackNode changeToStackNode({
    required List<ShadNode> children,
    String? alignment,
    String? id,
  }) {
    return StackNode.fromTrusted(
      children: children,
      alignment: alignment,
      id: id ?? this.id,
    );
  }

  PaddingNode changeToPaddingNode({
    required PaddingSpec padding,
    ShadNode? child,
    String? id,
  }) {
    return PaddingNode.fromTrusted(
      padding: padding,
      child: child,
      id: id ?? this.id,
    );
  }

  ExpandedNode changeToExpandedNode({
    required ShadNode child,
    int? flex,
    String? id,
  }) {
    return ExpandedNode.fromTrusted(
      child: child,
      flex: flex,
      id: id ?? this.id,
    );
  }

  SizedBoxNode changeToSizedBoxNode({
    ShadNode? child,
    double? width,
    double? height,
    String? id,
  }) {
    return SizedBoxNode.fromTrusted(
      child: child,
      width: width,
      height: height,
      id: id ?? this.id,
    );
  }

  ListViewNode changeToListViewNode({
    required List<ShadNode> children,
    double? spacing,
    bool? shrinkWrap,
    bool? reverse,
    String? id,
  }) {
    return ListViewNode.fromTrusted(
      children: children,
      spacing: spacing,
      shrinkWrap: shrinkWrap,
      reverse: reverse,
      id: id ?? this.id,
    );
  }

  ImageNode changeToImageNode({
    required String src,
    String? fit,
    double? width,
    double? height,
    String? alt,
    String? id,
  }) {
    return ImageNode.fromTrusted(
      src: src,
      fit: fit,
      width: width,
      height: height,
      alt: alt,
      id: id ?? this.id,
    );
  }

  IconNode changeToIconNode({
    required String name,
    double? size,
    String? style,
    String? id,
  }) {
    return IconNode.fromTrusted(
      name: name,
      size: size,
      style: style,
      id: id ?? this.id,
    );
  }
}

extension BadgeNodeMorphing on BadgeNode {
  UnknownNode changeToUnknownNode({
    required String widgetType,
    required Map<String, dynamic> raw,
    String? id,
  }) {
    return UnknownNode.fromTrusted(
      widgetType: widgetType,
      raw: raw,
      id: id ?? this.id,
    );
  }

  ButtonNode changeToButtonNode({
    String? label,
    String? variant,
    String? size,
    ActionId? action,
    String? id,
  }) {
    return ButtonNode.fromTrusted(
      label: label ?? this.label,
      variant: variant ?? this.variant,
      size: size,
      action: action,
      id: id ?? this.id,
    );
  }

  TextNode changeToTextNode({
    required String text,
    String? style,
    String? align,
    String? id,
  }) {
    return TextNode.fromTrusted(
      text: text,
      style: style,
      align: align,
      id: id ?? this.id,
    );
  }

  CardNode changeToCardNode({
    String? title,
    String? description,
    required List<ShadNode> content,
    ShadNode? header,
    ShadNode? footer,
    String? id,
  }) {
    return CardNode.fromTrusted(
      title: title,
      description: description,
      content: content,
      header: header,
      footer: footer,
      id: id ?? this.id,
    );
  }

  CardHeaderNode changeToCardHeaderNode({
    String? title,
    String? description,
    String? id,
  }) {
    return CardHeaderNode.fromTrusted(
      title: title,
      description: description,
      id: id ?? this.id,
    );
  }

  CardFooterNode changeToCardFooterNode({
    required List<ShadNode> content,
    String? id,
  }) {
    return CardFooterNode.fromTrusted(content: content, id: id ?? this.id);
  }

  ProgressNode changeToProgressNode({
    required double value,
    bool? indeterminate,
    String? id,
  }) {
    return ProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      id: id ?? this.id,
    );
  }

  SeparatorNode changeToSeparatorNode({String? orientation, String? id}) {
    return SeparatorNode.fromTrusted(
      orientation: orientation,
      id: id ?? this.id,
    );
  }

  InputNode changeToInputNode({
    String? value,
    String? placeholder,
    String? label,
    String? helper,
    String? errorText,
    bool? enabled,
    bool? obscure,
    String? keyboard,
    ActionId? action,
    String? id,
  }) {
    return InputNode.fromTrusted(
      value: value,
      placeholder: placeholder,
      label: label ?? this.label,
      helper: helper,
      errorText: errorText,
      enabled: enabled,
      obscure: obscure,
      keyboard: keyboard,
      action: action,
      id: id ?? this.id,
    );
  }

  SelectNode changeToSelectNode({
    required List<SelectOptionNode> options,
    String? value,
    String? placeholder,
    String? label,
    bool? enabled,
    String? id,
  }) {
    return SelectNode.fromTrusted(
      options: options,
      value: value,
      placeholder: placeholder,
      label: label ?? this.label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  SelectOptionNode changeToSelectOptionNode({
    required String value,
    bool? enabled,
    String? id,
  }) {
    return SelectOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  CheckboxNode changeToCheckboxNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return CheckboxNode.fromTrusted(
      value: value,
      label: label ?? this.label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  SwitchNode changeToSwitchNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return SwitchNode.fromTrusted(
      value: value,
      label: label ?? this.label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioGroupNode changeToRadioGroupNode({
    required List<RadioOptionNode> options,
    String? value,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return RadioGroupNode.fromTrusted(
      options: options,
      value: value,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioOptionNode changeToRadioOptionNode({
    required String value,
    bool? enabled,
    String? id,
  }) {
    return RadioOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  FormItemNode changeToFormItemNode({
    required ShadNode field,
    String? helper,
    String? errorText,
    bool? required_,
    String? id,
  }) {
    return FormItemNode.fromTrusted(
      label: label,
      field: field,
      helper: helper,
      errorText: errorText,
      required_: required_,
      id: id ?? this.id,
    );
  }

  TabsNode changeToTabsNode({
    required List<TabNode> tabs,
    required List<TabPaneNode> panes,
    String? value,
    ActionId? action,
    String? id,
  }) {
    return TabsNode.fromTrusted(
      tabs: tabs,
      panes: panes,
      value: value,
      action: action,
      id: id ?? this.id,
    );
  }

  TabNode changeToTabNode({
    required String value,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return TabNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  TabPaneNode changeToTabPaneNode({
    required String value,
    required List<ShadNode> content,
    String? id,
  }) {
    return TabPaneNode.fromTrusted(
      value: value,
      content: content,
      id: id ?? this.id,
    );
  }

  TooltipNode changeToTooltipNode({
    required String message,
    ShadNode? child,
    String? id,
  }) {
    return TooltipNode.fromTrusted(
      message: message,
      child: child,
      id: id ?? this.id,
    );
  }

  SheetNode changeToSheetNode({
    String? side,
    String? title,
    String? description,
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return SheetNode.fromTrusted(
      side: side,
      title: title,
      description: description,
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  DialogNode changeToDialogNode({
    String? title,
    String? description,
    bool? open,
    required List<ButtonNode> actions,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return DialogNode.fromTrusted(
      title: title,
      description: description,
      open: open,
      actions: actions,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  PopoverNode changeToPopoverNode({
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return PopoverNode.fromTrusted(
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  ToastNode changeToToastNode({
    required String title,
    String? description,
    String? variant,
    ActionId? action,
    String? id,
  }) {
    return ToastNode.fromTrusted(
      title: title,
      description: description,
      variant: variant ?? this.variant,
      action: action,
      id: id ?? this.id,
    );
  }

  RowNode changeToRowNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return RowNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  ColumnNode changeToColumnNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return ColumnNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  StackNode changeToStackNode({
    required List<ShadNode> children,
    String? alignment,
    String? id,
  }) {
    return StackNode.fromTrusted(
      children: children,
      alignment: alignment,
      id: id ?? this.id,
    );
  }

  PaddingNode changeToPaddingNode({
    required PaddingSpec padding,
    ShadNode? child,
    String? id,
  }) {
    return PaddingNode.fromTrusted(
      padding: padding,
      child: child,
      id: id ?? this.id,
    );
  }

  ExpandedNode changeToExpandedNode({
    required ShadNode child,
    int? flex,
    String? id,
  }) {
    return ExpandedNode.fromTrusted(
      child: child,
      flex: flex,
      id: id ?? this.id,
    );
  }

  SizedBoxNode changeToSizedBoxNode({
    ShadNode? child,
    double? width,
    double? height,
    String? id,
  }) {
    return SizedBoxNode.fromTrusted(
      child: child,
      width: width,
      height: height,
      id: id ?? this.id,
    );
  }

  ListViewNode changeToListViewNode({
    required List<ShadNode> children,
    double? spacing,
    bool? shrinkWrap,
    bool? reverse,
    String? id,
  }) {
    return ListViewNode.fromTrusted(
      children: children,
      spacing: spacing,
      shrinkWrap: shrinkWrap,
      reverse: reverse,
      id: id ?? this.id,
    );
  }

  ImageNode changeToImageNode({
    required String src,
    String? fit,
    double? width,
    double? height,
    String? alt,
    String? id,
  }) {
    return ImageNode.fromTrusted(
      src: src,
      fit: fit,
      width: width,
      height: height,
      alt: alt,
      id: id ?? this.id,
    );
  }

  IconNode changeToIconNode({
    required String name,
    double? size,
    String? style,
    String? id,
  }) {
    return IconNode.fromTrusted(
      name: name,
      size: size,
      style: style,
      id: id ?? this.id,
    );
  }
}

extension TextNodeMorphing on TextNode {
  UnknownNode changeToUnknownNode({
    required String widgetType,
    required Map<String, dynamic> raw,
    String? id,
  }) {
    return UnknownNode.fromTrusted(
      widgetType: widgetType,
      raw: raw,
      id: id ?? this.id,
    );
  }

  ButtonNode changeToButtonNode({
    String? label,
    String? variant,
    String? size,
    ActionId? action,
    String? id,
  }) {
    return ButtonNode.fromTrusted(
      label: label,
      variant: variant,
      size: size,
      action: action,
      id: id ?? this.id,
    );
  }

  BadgeNode changeToBadgeNode({
    required String label,
    String? variant,
    String? id,
  }) {
    return BadgeNode.fromTrusted(
      label: label,
      variant: variant,
      id: id ?? this.id,
    );
  }

  CardNode changeToCardNode({
    String? title,
    String? description,
    required List<ShadNode> content,
    ShadNode? header,
    ShadNode? footer,
    String? id,
  }) {
    return CardNode.fromTrusted(
      title: title,
      description: description,
      content: content,
      header: header,
      footer: footer,
      id: id ?? this.id,
    );
  }

  CardHeaderNode changeToCardHeaderNode({
    String? title,
    String? description,
    String? id,
  }) {
    return CardHeaderNode.fromTrusted(
      title: title,
      description: description,
      id: id ?? this.id,
    );
  }

  CardFooterNode changeToCardFooterNode({
    required List<ShadNode> content,
    String? id,
  }) {
    return CardFooterNode.fromTrusted(content: content, id: id ?? this.id);
  }

  ProgressNode changeToProgressNode({
    required double value,
    bool? indeterminate,
    String? id,
  }) {
    return ProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      id: id ?? this.id,
    );
  }

  SeparatorNode changeToSeparatorNode({String? orientation, String? id}) {
    return SeparatorNode.fromTrusted(
      orientation: orientation,
      id: id ?? this.id,
    );
  }

  InputNode changeToInputNode({
    String? value,
    String? placeholder,
    String? label,
    String? helper,
    String? errorText,
    bool? enabled,
    bool? obscure,
    String? keyboard,
    ActionId? action,
    String? id,
  }) {
    return InputNode.fromTrusted(
      value: value,
      placeholder: placeholder,
      label: label,
      helper: helper,
      errorText: errorText,
      enabled: enabled,
      obscure: obscure,
      keyboard: keyboard,
      action: action,
      id: id ?? this.id,
    );
  }

  SelectNode changeToSelectNode({
    required List<SelectOptionNode> options,
    String? value,
    String? placeholder,
    String? label,
    bool? enabled,
    String? id,
  }) {
    return SelectNode.fromTrusted(
      options: options,
      value: value,
      placeholder: placeholder,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  SelectOptionNode changeToSelectOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return SelectOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  CheckboxNode changeToCheckboxNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return CheckboxNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  SwitchNode changeToSwitchNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return SwitchNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioGroupNode changeToRadioGroupNode({
    required List<RadioOptionNode> options,
    String? value,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return RadioGroupNode.fromTrusted(
      options: options,
      value: value,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioOptionNode changeToRadioOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return RadioOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  FormItemNode changeToFormItemNode({
    required String label,
    required ShadNode field,
    String? helper,
    String? errorText,
    bool? required_,
    String? id,
  }) {
    return FormItemNode.fromTrusted(
      label: label,
      field: field,
      helper: helper,
      errorText: errorText,
      required_: required_,
      id: id ?? this.id,
    );
  }

  TabsNode changeToTabsNode({
    required List<TabNode> tabs,
    required List<TabPaneNode> panes,
    String? value,
    ActionId? action,
    String? id,
  }) {
    return TabsNode.fromTrusted(
      tabs: tabs,
      panes: panes,
      value: value,
      action: action,
      id: id ?? this.id,
    );
  }

  TabNode changeToTabNode({
    required String value,
    required String label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return TabNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  TabPaneNode changeToTabPaneNode({
    required String value,
    required List<ShadNode> content,
    String? id,
  }) {
    return TabPaneNode.fromTrusted(
      value: value,
      content: content,
      id: id ?? this.id,
    );
  }

  TooltipNode changeToTooltipNode({
    required String message,
    ShadNode? child,
    String? id,
  }) {
    return TooltipNode.fromTrusted(
      message: message,
      child: child,
      id: id ?? this.id,
    );
  }

  SheetNode changeToSheetNode({
    String? side,
    String? title,
    String? description,
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return SheetNode.fromTrusted(
      side: side,
      title: title,
      description: description,
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  DialogNode changeToDialogNode({
    String? title,
    String? description,
    bool? open,
    required List<ButtonNode> actions,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return DialogNode.fromTrusted(
      title: title,
      description: description,
      open: open,
      actions: actions,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  PopoverNode changeToPopoverNode({
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return PopoverNode.fromTrusted(
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  ToastNode changeToToastNode({
    required String title,
    String? description,
    String? variant,
    ActionId? action,
    String? id,
  }) {
    return ToastNode.fromTrusted(
      title: title,
      description: description,
      variant: variant,
      action: action,
      id: id ?? this.id,
    );
  }

  RowNode changeToRowNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return RowNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  ColumnNode changeToColumnNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return ColumnNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  StackNode changeToStackNode({
    required List<ShadNode> children,
    String? alignment,
    String? id,
  }) {
    return StackNode.fromTrusted(
      children: children,
      alignment: alignment,
      id: id ?? this.id,
    );
  }

  PaddingNode changeToPaddingNode({
    required PaddingSpec padding,
    ShadNode? child,
    String? id,
  }) {
    return PaddingNode.fromTrusted(
      padding: padding,
      child: child,
      id: id ?? this.id,
    );
  }

  ExpandedNode changeToExpandedNode({
    required ShadNode child,
    int? flex,
    String? id,
  }) {
    return ExpandedNode.fromTrusted(
      child: child,
      flex: flex,
      id: id ?? this.id,
    );
  }

  SizedBoxNode changeToSizedBoxNode({
    ShadNode? child,
    double? width,
    double? height,
    String? id,
  }) {
    return SizedBoxNode.fromTrusted(
      child: child,
      width: width,
      height: height,
      id: id ?? this.id,
    );
  }

  ListViewNode changeToListViewNode({
    required List<ShadNode> children,
    double? spacing,
    bool? shrinkWrap,
    bool? reverse,
    String? id,
  }) {
    return ListViewNode.fromTrusted(
      children: children,
      spacing: spacing,
      shrinkWrap: shrinkWrap,
      reverse: reverse,
      id: id ?? this.id,
    );
  }

  ImageNode changeToImageNode({
    required String src,
    String? fit,
    double? width,
    double? height,
    String? alt,
    String? id,
  }) {
    return ImageNode.fromTrusted(
      src: src,
      fit: fit,
      width: width,
      height: height,
      alt: alt,
      id: id ?? this.id,
    );
  }

  IconNode changeToIconNode({
    required String name,
    double? size,
    String? style,
    String? id,
  }) {
    return IconNode.fromTrusted(
      name: name,
      size: size,
      style: style ?? this.style,
      id: id ?? this.id,
    );
  }
}

extension CardNodeMorphing on CardNode {
  UnknownNode changeToUnknownNode({
    required String widgetType,
    required Map<String, dynamic> raw,
    String? id,
  }) {
    return UnknownNode.fromTrusted(
      widgetType: widgetType,
      raw: raw,
      id: id ?? this.id,
    );
  }

  ButtonNode changeToButtonNode({
    String? label,
    String? variant,
    String? size,
    ActionId? action,
    String? id,
  }) {
    return ButtonNode.fromTrusted(
      label: label,
      variant: variant,
      size: size,
      action: action,
      id: id ?? this.id,
    );
  }

  BadgeNode changeToBadgeNode({
    required String label,
    String? variant,
    String? id,
  }) {
    return BadgeNode.fromTrusted(
      label: label,
      variant: variant,
      id: id ?? this.id,
    );
  }

  TextNode changeToTextNode({
    required String text,
    String? style,
    String? align,
    String? id,
  }) {
    return TextNode.fromTrusted(
      text: text,
      style: style,
      align: align,
      id: id ?? this.id,
    );
  }

  CardHeaderNode changeToCardHeaderNode({
    String? title,
    String? description,
    String? id,
  }) {
    return CardHeaderNode.fromTrusted(
      title: title ?? this.title,
      description: description ?? this.description,
      id: id ?? this.id,
    );
  }

  CardFooterNode changeToCardFooterNode({String? id}) {
    return CardFooterNode.fromTrusted(content: content, id: id ?? this.id);
  }

  ProgressNode changeToProgressNode({
    required double value,
    bool? indeterminate,
    String? id,
  }) {
    return ProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      id: id ?? this.id,
    );
  }

  SeparatorNode changeToSeparatorNode({String? orientation, String? id}) {
    return SeparatorNode.fromTrusted(
      orientation: orientation,
      id: id ?? this.id,
    );
  }

  InputNode changeToInputNode({
    String? value,
    String? placeholder,
    String? label,
    String? helper,
    String? errorText,
    bool? enabled,
    bool? obscure,
    String? keyboard,
    ActionId? action,
    String? id,
  }) {
    return InputNode.fromTrusted(
      value: value,
      placeholder: placeholder,
      label: label,
      helper: helper,
      errorText: errorText,
      enabled: enabled,
      obscure: obscure,
      keyboard: keyboard,
      action: action,
      id: id ?? this.id,
    );
  }

  SelectNode changeToSelectNode({
    required List<SelectOptionNode> options,
    String? value,
    String? placeholder,
    String? label,
    bool? enabled,
    String? id,
  }) {
    return SelectNode.fromTrusted(
      options: options,
      value: value,
      placeholder: placeholder,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  SelectOptionNode changeToSelectOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return SelectOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  CheckboxNode changeToCheckboxNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return CheckboxNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  SwitchNode changeToSwitchNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return SwitchNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioGroupNode changeToRadioGroupNode({
    required List<RadioOptionNode> options,
    String? value,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return RadioGroupNode.fromTrusted(
      options: options,
      value: value,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioOptionNode changeToRadioOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return RadioOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  FormItemNode changeToFormItemNode({
    required String label,
    required ShadNode field,
    String? helper,
    String? errorText,
    bool? required_,
    String? id,
  }) {
    return FormItemNode.fromTrusted(
      label: label,
      field: field,
      helper: helper,
      errorText: errorText,
      required_: required_,
      id: id ?? this.id,
    );
  }

  TabsNode changeToTabsNode({
    required List<TabNode> tabs,
    required List<TabPaneNode> panes,
    String? value,
    ActionId? action,
    String? id,
  }) {
    return TabsNode.fromTrusted(
      tabs: tabs,
      panes: panes,
      value: value,
      action: action,
      id: id ?? this.id,
    );
  }

  TabNode changeToTabNode({
    required String value,
    required String label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return TabNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  TabPaneNode changeToTabPaneNode({required String value, String? id}) {
    return TabPaneNode.fromTrusted(
      value: value,
      content: content,
      id: id ?? this.id,
    );
  }

  TooltipNode changeToTooltipNode({
    required String message,
    ShadNode? child,
    String? id,
  }) {
    return TooltipNode.fromTrusted(
      message: message,
      child: child,
      id: id ?? this.id,
    );
  }

  SheetNode changeToSheetNode({
    String? side,
    String? title,
    String? description,
    bool? open,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return SheetNode.fromTrusted(
      side: side,
      title: title ?? this.title,
      description: description ?? this.description,
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  DialogNode changeToDialogNode({
    String? title,
    String? description,
    bool? open,
    required List<ButtonNode> actions,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return DialogNode.fromTrusted(
      title: title ?? this.title,
      description: description ?? this.description,
      open: open,
      actions: actions,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  PopoverNode changeToPopoverNode({
    bool? open,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return PopoverNode.fromTrusted(
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  ToastNode changeToToastNode({
    required String title,
    String? description,
    String? variant,
    ActionId? action,
    String? id,
  }) {
    return ToastNode.fromTrusted(
      title: title,
      description: description ?? this.description,
      variant: variant,
      action: action,
      id: id ?? this.id,
    );
  }

  RowNode changeToRowNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return RowNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  ColumnNode changeToColumnNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return ColumnNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  StackNode changeToStackNode({
    required List<ShadNode> children,
    String? alignment,
    String? id,
  }) {
    return StackNode.fromTrusted(
      children: children,
      alignment: alignment,
      id: id ?? this.id,
    );
  }

  PaddingNode changeToPaddingNode({
    required PaddingSpec padding,
    ShadNode? child,
    String? id,
  }) {
    return PaddingNode.fromTrusted(
      padding: padding,
      child: child,
      id: id ?? this.id,
    );
  }

  ExpandedNode changeToExpandedNode({
    required ShadNode child,
    int? flex,
    String? id,
  }) {
    return ExpandedNode.fromTrusted(
      child: child,
      flex: flex,
      id: id ?? this.id,
    );
  }

  SizedBoxNode changeToSizedBoxNode({
    ShadNode? child,
    double? width,
    double? height,
    String? id,
  }) {
    return SizedBoxNode.fromTrusted(
      child: child,
      width: width,
      height: height,
      id: id ?? this.id,
    );
  }

  ListViewNode changeToListViewNode({
    required List<ShadNode> children,
    double? spacing,
    bool? shrinkWrap,
    bool? reverse,
    String? id,
  }) {
    return ListViewNode.fromTrusted(
      children: children,
      spacing: spacing,
      shrinkWrap: shrinkWrap,
      reverse: reverse,
      id: id ?? this.id,
    );
  }

  ImageNode changeToImageNode({
    required String src,
    String? fit,
    double? width,
    double? height,
    String? alt,
    String? id,
  }) {
    return ImageNode.fromTrusted(
      src: src,
      fit: fit,
      width: width,
      height: height,
      alt: alt,
      id: id ?? this.id,
    );
  }

  IconNode changeToIconNode({
    required String name,
    double? size,
    String? style,
    String? id,
  }) {
    return IconNode.fromTrusted(
      name: name,
      size: size,
      style: style,
      id: id ?? this.id,
    );
  }
}

extension CardHeaderNodeMorphing on CardHeaderNode {
  UnknownNode changeToUnknownNode({
    required String widgetType,
    required Map<String, dynamic> raw,
    String? id,
  }) {
    return UnknownNode.fromTrusted(
      widgetType: widgetType,
      raw: raw,
      id: id ?? this.id,
    );
  }

  ButtonNode changeToButtonNode({
    String? label,
    String? variant,
    String? size,
    ActionId? action,
    String? id,
  }) {
    return ButtonNode.fromTrusted(
      label: label,
      variant: variant,
      size: size,
      action: action,
      id: id ?? this.id,
    );
  }

  BadgeNode changeToBadgeNode({
    required String label,
    String? variant,
    String? id,
  }) {
    return BadgeNode.fromTrusted(
      label: label,
      variant: variant,
      id: id ?? this.id,
    );
  }

  TextNode changeToTextNode({
    required String text,
    String? style,
    String? align,
    String? id,
  }) {
    return TextNode.fromTrusted(
      text: text,
      style: style,
      align: align,
      id: id ?? this.id,
    );
  }

  CardNode changeToCardNode({
    String? title,
    String? description,
    required List<ShadNode> content,
    ShadNode? header,
    ShadNode? footer,
    String? id,
  }) {
    return CardNode.fromTrusted(
      title: title ?? this.title,
      description: description ?? this.description,
      content: content,
      header: header,
      footer: footer,
      id: id ?? this.id,
    );
  }

  CardFooterNode changeToCardFooterNode({
    required List<ShadNode> content,
    String? id,
  }) {
    return CardFooterNode.fromTrusted(content: content, id: id ?? this.id);
  }

  ProgressNode changeToProgressNode({
    required double value,
    bool? indeterminate,
    String? id,
  }) {
    return ProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      id: id ?? this.id,
    );
  }

  SeparatorNode changeToSeparatorNode({String? orientation, String? id}) {
    return SeparatorNode.fromTrusted(
      orientation: orientation,
      id: id ?? this.id,
    );
  }

  InputNode changeToInputNode({
    String? value,
    String? placeholder,
    String? label,
    String? helper,
    String? errorText,
    bool? enabled,
    bool? obscure,
    String? keyboard,
    ActionId? action,
    String? id,
  }) {
    return InputNode.fromTrusted(
      value: value,
      placeholder: placeholder,
      label: label,
      helper: helper,
      errorText: errorText,
      enabled: enabled,
      obscure: obscure,
      keyboard: keyboard,
      action: action,
      id: id ?? this.id,
    );
  }

  SelectNode changeToSelectNode({
    required List<SelectOptionNode> options,
    String? value,
    String? placeholder,
    String? label,
    bool? enabled,
    String? id,
  }) {
    return SelectNode.fromTrusted(
      options: options,
      value: value,
      placeholder: placeholder,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  SelectOptionNode changeToSelectOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return SelectOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  CheckboxNode changeToCheckboxNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return CheckboxNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  SwitchNode changeToSwitchNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return SwitchNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioGroupNode changeToRadioGroupNode({
    required List<RadioOptionNode> options,
    String? value,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return RadioGroupNode.fromTrusted(
      options: options,
      value: value,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioOptionNode changeToRadioOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return RadioOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  FormItemNode changeToFormItemNode({
    required String label,
    required ShadNode field,
    String? helper,
    String? errorText,
    bool? required_,
    String? id,
  }) {
    return FormItemNode.fromTrusted(
      label: label,
      field: field,
      helper: helper,
      errorText: errorText,
      required_: required_,
      id: id ?? this.id,
    );
  }

  TabsNode changeToTabsNode({
    required List<TabNode> tabs,
    required List<TabPaneNode> panes,
    String? value,
    ActionId? action,
    String? id,
  }) {
    return TabsNode.fromTrusted(
      tabs: tabs,
      panes: panes,
      value: value,
      action: action,
      id: id ?? this.id,
    );
  }

  TabNode changeToTabNode({
    required String value,
    required String label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return TabNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  TabPaneNode changeToTabPaneNode({
    required String value,
    required List<ShadNode> content,
    String? id,
  }) {
    return TabPaneNode.fromTrusted(
      value: value,
      content: content,
      id: id ?? this.id,
    );
  }

  TooltipNode changeToTooltipNode({
    required String message,
    ShadNode? child,
    String? id,
  }) {
    return TooltipNode.fromTrusted(
      message: message,
      child: child,
      id: id ?? this.id,
    );
  }

  SheetNode changeToSheetNode({
    String? side,
    String? title,
    String? description,
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return SheetNode.fromTrusted(
      side: side,
      title: title ?? this.title,
      description: description ?? this.description,
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  DialogNode changeToDialogNode({
    String? title,
    String? description,
    bool? open,
    required List<ButtonNode> actions,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return DialogNode.fromTrusted(
      title: title ?? this.title,
      description: description ?? this.description,
      open: open,
      actions: actions,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  PopoverNode changeToPopoverNode({
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return PopoverNode.fromTrusted(
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  ToastNode changeToToastNode({
    required String title,
    String? description,
    String? variant,
    ActionId? action,
    String? id,
  }) {
    return ToastNode.fromTrusted(
      title: title,
      description: description ?? this.description,
      variant: variant,
      action: action,
      id: id ?? this.id,
    );
  }

  RowNode changeToRowNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return RowNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  ColumnNode changeToColumnNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return ColumnNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  StackNode changeToStackNode({
    required List<ShadNode> children,
    String? alignment,
    String? id,
  }) {
    return StackNode.fromTrusted(
      children: children,
      alignment: alignment,
      id: id ?? this.id,
    );
  }

  PaddingNode changeToPaddingNode({
    required PaddingSpec padding,
    ShadNode? child,
    String? id,
  }) {
    return PaddingNode.fromTrusted(
      padding: padding,
      child: child,
      id: id ?? this.id,
    );
  }

  ExpandedNode changeToExpandedNode({
    required ShadNode child,
    int? flex,
    String? id,
  }) {
    return ExpandedNode.fromTrusted(
      child: child,
      flex: flex,
      id: id ?? this.id,
    );
  }

  SizedBoxNode changeToSizedBoxNode({
    ShadNode? child,
    double? width,
    double? height,
    String? id,
  }) {
    return SizedBoxNode.fromTrusted(
      child: child,
      width: width,
      height: height,
      id: id ?? this.id,
    );
  }

  ListViewNode changeToListViewNode({
    required List<ShadNode> children,
    double? spacing,
    bool? shrinkWrap,
    bool? reverse,
    String? id,
  }) {
    return ListViewNode.fromTrusted(
      children: children,
      spacing: spacing,
      shrinkWrap: shrinkWrap,
      reverse: reverse,
      id: id ?? this.id,
    );
  }

  ImageNode changeToImageNode({
    required String src,
    String? fit,
    double? width,
    double? height,
    String? alt,
    String? id,
  }) {
    return ImageNode.fromTrusted(
      src: src,
      fit: fit,
      width: width,
      height: height,
      alt: alt,
      id: id ?? this.id,
    );
  }

  IconNode changeToIconNode({
    required String name,
    double? size,
    String? style,
    String? id,
  }) {
    return IconNode.fromTrusted(
      name: name,
      size: size,
      style: style,
      id: id ?? this.id,
    );
  }
}

extension CardFooterNodeMorphing on CardFooterNode {
  UnknownNode changeToUnknownNode({
    required String widgetType,
    required Map<String, dynamic> raw,
    String? id,
  }) {
    return UnknownNode.fromTrusted(
      widgetType: widgetType,
      raw: raw,
      id: id ?? this.id,
    );
  }

  ButtonNode changeToButtonNode({
    String? label,
    String? variant,
    String? size,
    ActionId? action,
    String? id,
  }) {
    return ButtonNode.fromTrusted(
      label: label,
      variant: variant,
      size: size,
      action: action,
      id: id ?? this.id,
    );
  }

  BadgeNode changeToBadgeNode({
    required String label,
    String? variant,
    String? id,
  }) {
    return BadgeNode.fromTrusted(
      label: label,
      variant: variant,
      id: id ?? this.id,
    );
  }

  TextNode changeToTextNode({
    required String text,
    String? style,
    String? align,
    String? id,
  }) {
    return TextNode.fromTrusted(
      text: text,
      style: style,
      align: align,
      id: id ?? this.id,
    );
  }

  CardNode changeToCardNode({
    String? title,
    String? description,
    ShadNode? header,
    ShadNode? footer,
    String? id,
  }) {
    return CardNode.fromTrusted(
      title: title,
      description: description,
      content: content,
      header: header,
      footer: footer,
      id: id ?? this.id,
    );
  }

  CardHeaderNode changeToCardHeaderNode({
    String? title,
    String? description,
    String? id,
  }) {
    return CardHeaderNode.fromTrusted(
      title: title,
      description: description,
      id: id ?? this.id,
    );
  }

  ProgressNode changeToProgressNode({
    required double value,
    bool? indeterminate,
    String? id,
  }) {
    return ProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      id: id ?? this.id,
    );
  }

  SeparatorNode changeToSeparatorNode({String? orientation, String? id}) {
    return SeparatorNode.fromTrusted(
      orientation: orientation,
      id: id ?? this.id,
    );
  }

  InputNode changeToInputNode({
    String? value,
    String? placeholder,
    String? label,
    String? helper,
    String? errorText,
    bool? enabled,
    bool? obscure,
    String? keyboard,
    ActionId? action,
    String? id,
  }) {
    return InputNode.fromTrusted(
      value: value,
      placeholder: placeholder,
      label: label,
      helper: helper,
      errorText: errorText,
      enabled: enabled,
      obscure: obscure,
      keyboard: keyboard,
      action: action,
      id: id ?? this.id,
    );
  }

  SelectNode changeToSelectNode({
    required List<SelectOptionNode> options,
    String? value,
    String? placeholder,
    String? label,
    bool? enabled,
    String? id,
  }) {
    return SelectNode.fromTrusted(
      options: options,
      value: value,
      placeholder: placeholder,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  SelectOptionNode changeToSelectOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return SelectOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  CheckboxNode changeToCheckboxNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return CheckboxNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  SwitchNode changeToSwitchNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return SwitchNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioGroupNode changeToRadioGroupNode({
    required List<RadioOptionNode> options,
    String? value,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return RadioGroupNode.fromTrusted(
      options: options,
      value: value,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioOptionNode changeToRadioOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return RadioOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  FormItemNode changeToFormItemNode({
    required String label,
    required ShadNode field,
    String? helper,
    String? errorText,
    bool? required_,
    String? id,
  }) {
    return FormItemNode.fromTrusted(
      label: label,
      field: field,
      helper: helper,
      errorText: errorText,
      required_: required_,
      id: id ?? this.id,
    );
  }

  TabsNode changeToTabsNode({
    required List<TabNode> tabs,
    required List<TabPaneNode> panes,
    String? value,
    ActionId? action,
    String? id,
  }) {
    return TabsNode.fromTrusted(
      tabs: tabs,
      panes: panes,
      value: value,
      action: action,
      id: id ?? this.id,
    );
  }

  TabNode changeToTabNode({
    required String value,
    required String label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return TabNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  TabPaneNode changeToTabPaneNode({required String value, String? id}) {
    return TabPaneNode.fromTrusted(
      value: value,
      content: content,
      id: id ?? this.id,
    );
  }

  TooltipNode changeToTooltipNode({
    required String message,
    ShadNode? child,
    String? id,
  }) {
    return TooltipNode.fromTrusted(
      message: message,
      child: child,
      id: id ?? this.id,
    );
  }

  SheetNode changeToSheetNode({
    String? side,
    String? title,
    String? description,
    bool? open,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return SheetNode.fromTrusted(
      side: side,
      title: title,
      description: description,
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  DialogNode changeToDialogNode({
    String? title,
    String? description,
    bool? open,
    required List<ButtonNode> actions,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return DialogNode.fromTrusted(
      title: title,
      description: description,
      open: open,
      actions: actions,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  PopoverNode changeToPopoverNode({
    bool? open,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return PopoverNode.fromTrusted(
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  ToastNode changeToToastNode({
    required String title,
    String? description,
    String? variant,
    ActionId? action,
    String? id,
  }) {
    return ToastNode.fromTrusted(
      title: title,
      description: description,
      variant: variant,
      action: action,
      id: id ?? this.id,
    );
  }

  RowNode changeToRowNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return RowNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  ColumnNode changeToColumnNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return ColumnNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  StackNode changeToStackNode({
    required List<ShadNode> children,
    String? alignment,
    String? id,
  }) {
    return StackNode.fromTrusted(
      children: children,
      alignment: alignment,
      id: id ?? this.id,
    );
  }

  PaddingNode changeToPaddingNode({
    required PaddingSpec padding,
    ShadNode? child,
    String? id,
  }) {
    return PaddingNode.fromTrusted(
      padding: padding,
      child: child,
      id: id ?? this.id,
    );
  }

  ExpandedNode changeToExpandedNode({
    required ShadNode child,
    int? flex,
    String? id,
  }) {
    return ExpandedNode.fromTrusted(
      child: child,
      flex: flex,
      id: id ?? this.id,
    );
  }

  SizedBoxNode changeToSizedBoxNode({
    ShadNode? child,
    double? width,
    double? height,
    String? id,
  }) {
    return SizedBoxNode.fromTrusted(
      child: child,
      width: width,
      height: height,
      id: id ?? this.id,
    );
  }

  ListViewNode changeToListViewNode({
    required List<ShadNode> children,
    double? spacing,
    bool? shrinkWrap,
    bool? reverse,
    String? id,
  }) {
    return ListViewNode.fromTrusted(
      children: children,
      spacing: spacing,
      shrinkWrap: shrinkWrap,
      reverse: reverse,
      id: id ?? this.id,
    );
  }

  ImageNode changeToImageNode({
    required String src,
    String? fit,
    double? width,
    double? height,
    String? alt,
    String? id,
  }) {
    return ImageNode.fromTrusted(
      src: src,
      fit: fit,
      width: width,
      height: height,
      alt: alt,
      id: id ?? this.id,
    );
  }

  IconNode changeToIconNode({
    required String name,
    double? size,
    String? style,
    String? id,
  }) {
    return IconNode.fromTrusted(
      name: name,
      size: size,
      style: style,
      id: id ?? this.id,
    );
  }
}

extension ProgressNodeMorphing on ProgressNode {
  UnknownNode changeToUnknownNode({
    required String widgetType,
    required Map<String, dynamic> raw,
    String? id,
  }) {
    return UnknownNode.fromTrusted(
      widgetType: widgetType,
      raw: raw,
      id: id ?? this.id,
    );
  }

  ButtonNode changeToButtonNode({
    String? label,
    String? variant,
    String? size,
    ActionId? action,
    String? id,
  }) {
    return ButtonNode.fromTrusted(
      label: label,
      variant: variant,
      size: size,
      action: action,
      id: id ?? this.id,
    );
  }

  BadgeNode changeToBadgeNode({
    required String label,
    String? variant,
    String? id,
  }) {
    return BadgeNode.fromTrusted(
      label: label,
      variant: variant,
      id: id ?? this.id,
    );
  }

  TextNode changeToTextNode({
    required String text,
    String? style,
    String? align,
    String? id,
  }) {
    return TextNode.fromTrusted(
      text: text,
      style: style,
      align: align,
      id: id ?? this.id,
    );
  }

  CardNode changeToCardNode({
    String? title,
    String? description,
    required List<ShadNode> content,
    ShadNode? header,
    ShadNode? footer,
    String? id,
  }) {
    return CardNode.fromTrusted(
      title: title,
      description: description,
      content: content,
      header: header,
      footer: footer,
      id: id ?? this.id,
    );
  }

  CardHeaderNode changeToCardHeaderNode({
    String? title,
    String? description,
    String? id,
  }) {
    return CardHeaderNode.fromTrusted(
      title: title,
      description: description,
      id: id ?? this.id,
    );
  }

  CardFooterNode changeToCardFooterNode({
    required List<ShadNode> content,
    String? id,
  }) {
    return CardFooterNode.fromTrusted(content: content, id: id ?? this.id);
  }

  SeparatorNode changeToSeparatorNode({String? orientation, String? id}) {
    return SeparatorNode.fromTrusted(
      orientation: orientation,
      id: id ?? this.id,
    );
  }

  InputNode changeToInputNode({
    String? value,
    String? placeholder,
    String? label,
    String? helper,
    String? errorText,
    bool? enabled,
    bool? obscure,
    String? keyboard,
    ActionId? action,
    String? id,
  }) {
    return InputNode.fromTrusted(
      value: value,
      placeholder: placeholder,
      label: label,
      helper: helper,
      errorText: errorText,
      enabled: enabled,
      obscure: obscure,
      keyboard: keyboard,
      action: action,
      id: id ?? this.id,
    );
  }

  SelectNode changeToSelectNode({
    required List<SelectOptionNode> options,
    String? value,
    String? placeholder,
    String? label,
    bool? enabled,
    String? id,
  }) {
    return SelectNode.fromTrusted(
      options: options,
      value: value,
      placeholder: placeholder,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  SelectOptionNode changeToSelectOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return SelectOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  CheckboxNode changeToCheckboxNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return CheckboxNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  SwitchNode changeToSwitchNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return SwitchNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioGroupNode changeToRadioGroupNode({
    required List<RadioOptionNode> options,
    String? value,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return RadioGroupNode.fromTrusted(
      options: options,
      value: value,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioOptionNode changeToRadioOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return RadioOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  FormItemNode changeToFormItemNode({
    required String label,
    required ShadNode field,
    String? helper,
    String? errorText,
    bool? required_,
    String? id,
  }) {
    return FormItemNode.fromTrusted(
      label: label,
      field: field,
      helper: helper,
      errorText: errorText,
      required_: required_,
      id: id ?? this.id,
    );
  }

  TabsNode changeToTabsNode({
    required List<TabNode> tabs,
    required List<TabPaneNode> panes,
    String? value,
    ActionId? action,
    String? id,
  }) {
    return TabsNode.fromTrusted(
      tabs: tabs,
      panes: panes,
      value: value,
      action: action,
      id: id ?? this.id,
    );
  }

  TabNode changeToTabNode({
    required String value,
    required String label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return TabNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  TabPaneNode changeToTabPaneNode({
    required String value,
    required List<ShadNode> content,
    String? id,
  }) {
    return TabPaneNode.fromTrusted(
      value: value,
      content: content,
      id: id ?? this.id,
    );
  }

  TooltipNode changeToTooltipNode({
    required String message,
    ShadNode? child,
    String? id,
  }) {
    return TooltipNode.fromTrusted(
      message: message,
      child: child,
      id: id ?? this.id,
    );
  }

  SheetNode changeToSheetNode({
    String? side,
    String? title,
    String? description,
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return SheetNode.fromTrusted(
      side: side,
      title: title,
      description: description,
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  DialogNode changeToDialogNode({
    String? title,
    String? description,
    bool? open,
    required List<ButtonNode> actions,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return DialogNode.fromTrusted(
      title: title,
      description: description,
      open: open,
      actions: actions,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  PopoverNode changeToPopoverNode({
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return PopoverNode.fromTrusted(
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  ToastNode changeToToastNode({
    required String title,
    String? description,
    String? variant,
    ActionId? action,
    String? id,
  }) {
    return ToastNode.fromTrusted(
      title: title,
      description: description,
      variant: variant,
      action: action,
      id: id ?? this.id,
    );
  }

  RowNode changeToRowNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return RowNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  ColumnNode changeToColumnNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return ColumnNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  StackNode changeToStackNode({
    required List<ShadNode> children,
    String? alignment,
    String? id,
  }) {
    return StackNode.fromTrusted(
      children: children,
      alignment: alignment,
      id: id ?? this.id,
    );
  }

  PaddingNode changeToPaddingNode({
    required PaddingSpec padding,
    ShadNode? child,
    String? id,
  }) {
    return PaddingNode.fromTrusted(
      padding: padding,
      child: child,
      id: id ?? this.id,
    );
  }

  ExpandedNode changeToExpandedNode({
    required ShadNode child,
    int? flex,
    String? id,
  }) {
    return ExpandedNode.fromTrusted(
      child: child,
      flex: flex,
      id: id ?? this.id,
    );
  }

  SizedBoxNode changeToSizedBoxNode({
    ShadNode? child,
    double? width,
    double? height,
    String? id,
  }) {
    return SizedBoxNode.fromTrusted(
      child: child,
      width: width,
      height: height,
      id: id ?? this.id,
    );
  }

  ListViewNode changeToListViewNode({
    required List<ShadNode> children,
    double? spacing,
    bool? shrinkWrap,
    bool? reverse,
    String? id,
  }) {
    return ListViewNode.fromTrusted(
      children: children,
      spacing: spacing,
      shrinkWrap: shrinkWrap,
      reverse: reverse,
      id: id ?? this.id,
    );
  }

  ImageNode changeToImageNode({
    required String src,
    String? fit,
    double? width,
    double? height,
    String? alt,
    String? id,
  }) {
    return ImageNode.fromTrusted(
      src: src,
      fit: fit,
      width: width,
      height: height,
      alt: alt,
      id: id ?? this.id,
    );
  }

  IconNode changeToIconNode({
    required String name,
    double? size,
    String? style,
    String? id,
  }) {
    return IconNode.fromTrusted(
      name: name,
      size: size,
      style: style,
      id: id ?? this.id,
    );
  }
}

extension SeparatorNodeMorphing on SeparatorNode {
  UnknownNode changeToUnknownNode({
    required String widgetType,
    required Map<String, dynamic> raw,
    String? id,
  }) {
    return UnknownNode.fromTrusted(
      widgetType: widgetType,
      raw: raw,
      id: id ?? this.id,
    );
  }

  ButtonNode changeToButtonNode({
    String? label,
    String? variant,
    String? size,
    ActionId? action,
    String? id,
  }) {
    return ButtonNode.fromTrusted(
      label: label,
      variant: variant,
      size: size,
      action: action,
      id: id ?? this.id,
    );
  }

  BadgeNode changeToBadgeNode({
    required String label,
    String? variant,
    String? id,
  }) {
    return BadgeNode.fromTrusted(
      label: label,
      variant: variant,
      id: id ?? this.id,
    );
  }

  TextNode changeToTextNode({
    required String text,
    String? style,
    String? align,
    String? id,
  }) {
    return TextNode.fromTrusted(
      text: text,
      style: style,
      align: align,
      id: id ?? this.id,
    );
  }

  CardNode changeToCardNode({
    String? title,
    String? description,
    required List<ShadNode> content,
    ShadNode? header,
    ShadNode? footer,
    String? id,
  }) {
    return CardNode.fromTrusted(
      title: title,
      description: description,
      content: content,
      header: header,
      footer: footer,
      id: id ?? this.id,
    );
  }

  CardHeaderNode changeToCardHeaderNode({
    String? title,
    String? description,
    String? id,
  }) {
    return CardHeaderNode.fromTrusted(
      title: title,
      description: description,
      id: id ?? this.id,
    );
  }

  CardFooterNode changeToCardFooterNode({
    required List<ShadNode> content,
    String? id,
  }) {
    return CardFooterNode.fromTrusted(content: content, id: id ?? this.id);
  }

  ProgressNode changeToProgressNode({
    required double value,
    bool? indeterminate,
    String? id,
  }) {
    return ProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      id: id ?? this.id,
    );
  }

  InputNode changeToInputNode({
    String? value,
    String? placeholder,
    String? label,
    String? helper,
    String? errorText,
    bool? enabled,
    bool? obscure,
    String? keyboard,
    ActionId? action,
    String? id,
  }) {
    return InputNode.fromTrusted(
      value: value,
      placeholder: placeholder,
      label: label,
      helper: helper,
      errorText: errorText,
      enabled: enabled,
      obscure: obscure,
      keyboard: keyboard,
      action: action,
      id: id ?? this.id,
    );
  }

  SelectNode changeToSelectNode({
    required List<SelectOptionNode> options,
    String? value,
    String? placeholder,
    String? label,
    bool? enabled,
    String? id,
  }) {
    return SelectNode.fromTrusted(
      options: options,
      value: value,
      placeholder: placeholder,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  SelectOptionNode changeToSelectOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return SelectOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  CheckboxNode changeToCheckboxNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return CheckboxNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  SwitchNode changeToSwitchNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return SwitchNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioGroupNode changeToRadioGroupNode({
    required List<RadioOptionNode> options,
    String? value,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return RadioGroupNode.fromTrusted(
      options: options,
      value: value,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioOptionNode changeToRadioOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return RadioOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  FormItemNode changeToFormItemNode({
    required String label,
    required ShadNode field,
    String? helper,
    String? errorText,
    bool? required_,
    String? id,
  }) {
    return FormItemNode.fromTrusted(
      label: label,
      field: field,
      helper: helper,
      errorText: errorText,
      required_: required_,
      id: id ?? this.id,
    );
  }

  TabsNode changeToTabsNode({
    required List<TabNode> tabs,
    required List<TabPaneNode> panes,
    String? value,
    ActionId? action,
    String? id,
  }) {
    return TabsNode.fromTrusted(
      tabs: tabs,
      panes: panes,
      value: value,
      action: action,
      id: id ?? this.id,
    );
  }

  TabNode changeToTabNode({
    required String value,
    required String label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return TabNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  TabPaneNode changeToTabPaneNode({
    required String value,
    required List<ShadNode> content,
    String? id,
  }) {
    return TabPaneNode.fromTrusted(
      value: value,
      content: content,
      id: id ?? this.id,
    );
  }

  TooltipNode changeToTooltipNode({
    required String message,
    ShadNode? child,
    String? id,
  }) {
    return TooltipNode.fromTrusted(
      message: message,
      child: child,
      id: id ?? this.id,
    );
  }

  SheetNode changeToSheetNode({
    String? side,
    String? title,
    String? description,
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return SheetNode.fromTrusted(
      side: side,
      title: title,
      description: description,
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  DialogNode changeToDialogNode({
    String? title,
    String? description,
    bool? open,
    required List<ButtonNode> actions,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return DialogNode.fromTrusted(
      title: title,
      description: description,
      open: open,
      actions: actions,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  PopoverNode changeToPopoverNode({
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return PopoverNode.fromTrusted(
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  ToastNode changeToToastNode({
    required String title,
    String? description,
    String? variant,
    ActionId? action,
    String? id,
  }) {
    return ToastNode.fromTrusted(
      title: title,
      description: description,
      variant: variant,
      action: action,
      id: id ?? this.id,
    );
  }

  RowNode changeToRowNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return RowNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  ColumnNode changeToColumnNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return ColumnNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  StackNode changeToStackNode({
    required List<ShadNode> children,
    String? alignment,
    String? id,
  }) {
    return StackNode.fromTrusted(
      children: children,
      alignment: alignment,
      id: id ?? this.id,
    );
  }

  PaddingNode changeToPaddingNode({
    required PaddingSpec padding,
    ShadNode? child,
    String? id,
  }) {
    return PaddingNode.fromTrusted(
      padding: padding,
      child: child,
      id: id ?? this.id,
    );
  }

  ExpandedNode changeToExpandedNode({
    required ShadNode child,
    int? flex,
    String? id,
  }) {
    return ExpandedNode.fromTrusted(
      child: child,
      flex: flex,
      id: id ?? this.id,
    );
  }

  SizedBoxNode changeToSizedBoxNode({
    ShadNode? child,
    double? width,
    double? height,
    String? id,
  }) {
    return SizedBoxNode.fromTrusted(
      child: child,
      width: width,
      height: height,
      id: id ?? this.id,
    );
  }

  ListViewNode changeToListViewNode({
    required List<ShadNode> children,
    double? spacing,
    bool? shrinkWrap,
    bool? reverse,
    String? id,
  }) {
    return ListViewNode.fromTrusted(
      children: children,
      spacing: spacing,
      shrinkWrap: shrinkWrap,
      reverse: reverse,
      id: id ?? this.id,
    );
  }

  ImageNode changeToImageNode({
    required String src,
    String? fit,
    double? width,
    double? height,
    String? alt,
    String? id,
  }) {
    return ImageNode.fromTrusted(
      src: src,
      fit: fit,
      width: width,
      height: height,
      alt: alt,
      id: id ?? this.id,
    );
  }

  IconNode changeToIconNode({
    required String name,
    double? size,
    String? style,
    String? id,
  }) {
    return IconNode.fromTrusted(
      name: name,
      size: size,
      style: style,
      id: id ?? this.id,
    );
  }
}

extension InputNodeMorphing on InputNode {
  UnknownNode changeToUnknownNode({
    required String widgetType,
    required Map<String, dynamic> raw,
    String? id,
  }) {
    return UnknownNode.fromTrusted(
      widgetType: widgetType,
      raw: raw,
      id: id ?? this.id,
    );
  }

  ButtonNode changeToButtonNode({
    String? label,
    String? variant,
    String? size,
    ActionId? action,
    String? id,
  }) {
    return ButtonNode.fromTrusted(
      label: label ?? this.label,
      variant: variant,
      size: size,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  BadgeNode changeToBadgeNode({
    required String label,
    String? variant,
    String? id,
  }) {
    return BadgeNode.fromTrusted(
      label: label,
      variant: variant,
      id: id ?? this.id,
    );
  }

  TextNode changeToTextNode({
    required String text,
    String? style,
    String? align,
    String? id,
  }) {
    return TextNode.fromTrusted(
      text: text,
      style: style,
      align: align,
      id: id ?? this.id,
    );
  }

  CardNode changeToCardNode({
    String? title,
    String? description,
    required List<ShadNode> content,
    ShadNode? header,
    ShadNode? footer,
    String? id,
  }) {
    return CardNode.fromTrusted(
      title: title,
      description: description,
      content: content,
      header: header,
      footer: footer,
      id: id ?? this.id,
    );
  }

  CardHeaderNode changeToCardHeaderNode({
    String? title,
    String? description,
    String? id,
  }) {
    return CardHeaderNode.fromTrusted(
      title: title,
      description: description,
      id: id ?? this.id,
    );
  }

  CardFooterNode changeToCardFooterNode({
    required List<ShadNode> content,
    String? id,
  }) {
    return CardFooterNode.fromTrusted(content: content, id: id ?? this.id);
  }

  ProgressNode changeToProgressNode({
    required double value,
    bool? indeterminate,
    String? id,
  }) {
    return ProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      id: id ?? this.id,
    );
  }

  SeparatorNode changeToSeparatorNode({String? orientation, String? id}) {
    return SeparatorNode.fromTrusted(
      orientation: orientation,
      id: id ?? this.id,
    );
  }

  SelectNode changeToSelectNode({
    required List<SelectOptionNode> options,
    String? value,
    String? placeholder,
    String? label,
    bool? enabled,
    String? id,
  }) {
    return SelectNode.fromTrusted(
      options: options,
      value: value ?? this.value,
      placeholder: placeholder ?? this.placeholder,
      label: label ?? this.label,
      enabled: enabled ?? this.enabled,
      id: id ?? this.id,
    );
  }

  SelectOptionNode changeToSelectOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return SelectOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled ?? this.enabled,
      id: id ?? this.id,
    );
  }

  CheckboxNode changeToCheckboxNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return CheckboxNode.fromTrusted(
      value: value,
      label: label ?? this.label,
      enabled: enabled ?? this.enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  SwitchNode changeToSwitchNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return SwitchNode.fromTrusted(
      value: value,
      label: label ?? this.label,
      enabled: enabled ?? this.enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  RadioGroupNode changeToRadioGroupNode({
    required List<RadioOptionNode> options,
    String? value,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return RadioGroupNode.fromTrusted(
      options: options,
      value: value ?? this.value,
      enabled: enabled ?? this.enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  RadioOptionNode changeToRadioOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return RadioOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled ?? this.enabled,
      id: id ?? this.id,
    );
  }

  FormItemNode changeToFormItemNode({
    required String label,
    required ShadNode field,
    String? helper,
    String? errorText,
    bool? required_,
    String? id,
  }) {
    return FormItemNode.fromTrusted(
      label: label,
      field: field,
      helper: helper ?? this.helper,
      errorText: errorText ?? this.errorText,
      required_: required_,
      id: id ?? this.id,
    );
  }

  TabsNode changeToTabsNode({
    required List<TabNode> tabs,
    required List<TabPaneNode> panes,
    String? value,
    ActionId? action,
    String? id,
  }) {
    return TabsNode.fromTrusted(
      tabs: tabs,
      panes: panes,
      value: value ?? this.value,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  TabNode changeToTabNode({
    required String value,
    required String label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return TabNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled ?? this.enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  TabPaneNode changeToTabPaneNode({
    required String value,
    required List<ShadNode> content,
    String? id,
  }) {
    return TabPaneNode.fromTrusted(
      value: value,
      content: content,
      id: id ?? this.id,
    );
  }

  TooltipNode changeToTooltipNode({
    required String message,
    ShadNode? child,
    String? id,
  }) {
    return TooltipNode.fromTrusted(
      message: message,
      child: child,
      id: id ?? this.id,
    );
  }

  SheetNode changeToSheetNode({
    String? side,
    String? title,
    String? description,
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return SheetNode.fromTrusted(
      side: side,
      title: title,
      description: description,
      open: open,
      content: content,
      trigger: trigger,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  DialogNode changeToDialogNode({
    String? title,
    String? description,
    bool? open,
    required List<ButtonNode> actions,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return DialogNode.fromTrusted(
      title: title,
      description: description,
      open: open,
      actions: actions,
      content: content,
      trigger: trigger,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  PopoverNode changeToPopoverNode({
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return PopoverNode.fromTrusted(
      open: open,
      content: content,
      trigger: trigger,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  ToastNode changeToToastNode({
    required String title,
    String? description,
    String? variant,
    ActionId? action,
    String? id,
  }) {
    return ToastNode.fromTrusted(
      title: title,
      description: description,
      variant: variant,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  RowNode changeToRowNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return RowNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  ColumnNode changeToColumnNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return ColumnNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  StackNode changeToStackNode({
    required List<ShadNode> children,
    String? alignment,
    String? id,
  }) {
    return StackNode.fromTrusted(
      children: children,
      alignment: alignment,
      id: id ?? this.id,
    );
  }

  PaddingNode changeToPaddingNode({
    required PaddingSpec padding,
    ShadNode? child,
    String? id,
  }) {
    return PaddingNode.fromTrusted(
      padding: padding,
      child: child,
      id: id ?? this.id,
    );
  }

  ExpandedNode changeToExpandedNode({
    required ShadNode child,
    int? flex,
    String? id,
  }) {
    return ExpandedNode.fromTrusted(
      child: child,
      flex: flex,
      id: id ?? this.id,
    );
  }

  SizedBoxNode changeToSizedBoxNode({
    ShadNode? child,
    double? width,
    double? height,
    String? id,
  }) {
    return SizedBoxNode.fromTrusted(
      child: child,
      width: width,
      height: height,
      id: id ?? this.id,
    );
  }

  ListViewNode changeToListViewNode({
    required List<ShadNode> children,
    double? spacing,
    bool? shrinkWrap,
    bool? reverse,
    String? id,
  }) {
    return ListViewNode.fromTrusted(
      children: children,
      spacing: spacing,
      shrinkWrap: shrinkWrap,
      reverse: reverse,
      id: id ?? this.id,
    );
  }

  ImageNode changeToImageNode({
    required String src,
    String? fit,
    double? width,
    double? height,
    String? alt,
    String? id,
  }) {
    return ImageNode.fromTrusted(
      src: src,
      fit: fit,
      width: width,
      height: height,
      alt: alt,
      id: id ?? this.id,
    );
  }

  IconNode changeToIconNode({
    required String name,
    double? size,
    String? style,
    String? id,
  }) {
    return IconNode.fromTrusted(
      name: name,
      size: size,
      style: style,
      id: id ?? this.id,
    );
  }
}

extension SelectNodeMorphing on SelectNode {
  UnknownNode changeToUnknownNode({
    required String widgetType,
    required Map<String, dynamic> raw,
    String? id,
  }) {
    return UnknownNode.fromTrusted(
      widgetType: widgetType,
      raw: raw,
      id: id ?? this.id,
    );
  }

  ButtonNode changeToButtonNode({
    String? label,
    String? variant,
    String? size,
    ActionId? action,
    String? id,
  }) {
    return ButtonNode.fromTrusted(
      label: label ?? this.label,
      variant: variant,
      size: size,
      action: action,
      id: id ?? this.id,
    );
  }

  BadgeNode changeToBadgeNode({
    required String label,
    String? variant,
    String? id,
  }) {
    return BadgeNode.fromTrusted(
      label: label,
      variant: variant,
      id: id ?? this.id,
    );
  }

  TextNode changeToTextNode({
    required String text,
    String? style,
    String? align,
    String? id,
  }) {
    return TextNode.fromTrusted(
      text: text,
      style: style,
      align: align,
      id: id ?? this.id,
    );
  }

  CardNode changeToCardNode({
    String? title,
    String? description,
    required List<ShadNode> content,
    ShadNode? header,
    ShadNode? footer,
    String? id,
  }) {
    return CardNode.fromTrusted(
      title: title,
      description: description,
      content: content,
      header: header,
      footer: footer,
      id: id ?? this.id,
    );
  }

  CardHeaderNode changeToCardHeaderNode({
    String? title,
    String? description,
    String? id,
  }) {
    return CardHeaderNode.fromTrusted(
      title: title,
      description: description,
      id: id ?? this.id,
    );
  }

  CardFooterNode changeToCardFooterNode({
    required List<ShadNode> content,
    String? id,
  }) {
    return CardFooterNode.fromTrusted(content: content, id: id ?? this.id);
  }

  ProgressNode changeToProgressNode({
    required double value,
    bool? indeterminate,
    String? id,
  }) {
    return ProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      id: id ?? this.id,
    );
  }

  SeparatorNode changeToSeparatorNode({String? orientation, String? id}) {
    return SeparatorNode.fromTrusted(
      orientation: orientation,
      id: id ?? this.id,
    );
  }

  InputNode changeToInputNode({
    String? value,
    String? placeholder,
    String? label,
    String? helper,
    String? errorText,
    bool? enabled,
    bool? obscure,
    String? keyboard,
    ActionId? action,
    String? id,
  }) {
    return InputNode.fromTrusted(
      value: value ?? this.value,
      placeholder: placeholder ?? this.placeholder,
      label: label ?? this.label,
      helper: helper,
      errorText: errorText,
      enabled: enabled ?? this.enabled,
      obscure: obscure,
      keyboard: keyboard,
      action: action,
      id: id ?? this.id,
    );
  }

  SelectOptionNode changeToSelectOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return SelectOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled ?? this.enabled,
      id: id ?? this.id,
    );
  }

  CheckboxNode changeToCheckboxNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return CheckboxNode.fromTrusted(
      value: value,
      label: label ?? this.label,
      enabled: enabled ?? this.enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  SwitchNode changeToSwitchNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return SwitchNode.fromTrusted(
      value: value,
      label: label ?? this.label,
      enabled: enabled ?? this.enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioGroupNode changeToRadioGroupNode({
    required List<RadioOptionNode> options,
    String? value,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return RadioGroupNode.fromTrusted(
      options: options,
      value: value ?? this.value,
      enabled: enabled ?? this.enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioOptionNode changeToRadioOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return RadioOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled ?? this.enabled,
      id: id ?? this.id,
    );
  }

  FormItemNode changeToFormItemNode({
    required String label,
    required ShadNode field,
    String? helper,
    String? errorText,
    bool? required_,
    String? id,
  }) {
    return FormItemNode.fromTrusted(
      label: label,
      field: field,
      helper: helper,
      errorText: errorText,
      required_: required_,
      id: id ?? this.id,
    );
  }

  TabsNode changeToTabsNode({
    required List<TabNode> tabs,
    required List<TabPaneNode> panes,
    String? value,
    ActionId? action,
    String? id,
  }) {
    return TabsNode.fromTrusted(
      tabs: tabs,
      panes: panes,
      value: value ?? this.value,
      action: action,
      id: id ?? this.id,
    );
  }

  TabNode changeToTabNode({
    required String value,
    required String label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return TabNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled ?? this.enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  TabPaneNode changeToTabPaneNode({
    required String value,
    required List<ShadNode> content,
    String? id,
  }) {
    return TabPaneNode.fromTrusted(
      value: value,
      content: content,
      id: id ?? this.id,
    );
  }

  TooltipNode changeToTooltipNode({
    required String message,
    ShadNode? child,
    String? id,
  }) {
    return TooltipNode.fromTrusted(
      message: message,
      child: child,
      id: id ?? this.id,
    );
  }

  SheetNode changeToSheetNode({
    String? side,
    String? title,
    String? description,
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return SheetNode.fromTrusted(
      side: side,
      title: title,
      description: description,
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  DialogNode changeToDialogNode({
    String? title,
    String? description,
    bool? open,
    required List<ButtonNode> actions,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return DialogNode.fromTrusted(
      title: title,
      description: description,
      open: open,
      actions: actions,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  PopoverNode changeToPopoverNode({
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return PopoverNode.fromTrusted(
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  ToastNode changeToToastNode({
    required String title,
    String? description,
    String? variant,
    ActionId? action,
    String? id,
  }) {
    return ToastNode.fromTrusted(
      title: title,
      description: description,
      variant: variant,
      action: action,
      id: id ?? this.id,
    );
  }

  RowNode changeToRowNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return RowNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  ColumnNode changeToColumnNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return ColumnNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  StackNode changeToStackNode({
    required List<ShadNode> children,
    String? alignment,
    String? id,
  }) {
    return StackNode.fromTrusted(
      children: children,
      alignment: alignment,
      id: id ?? this.id,
    );
  }

  PaddingNode changeToPaddingNode({
    required PaddingSpec padding,
    ShadNode? child,
    String? id,
  }) {
    return PaddingNode.fromTrusted(
      padding: padding,
      child: child,
      id: id ?? this.id,
    );
  }

  ExpandedNode changeToExpandedNode({
    required ShadNode child,
    int? flex,
    String? id,
  }) {
    return ExpandedNode.fromTrusted(
      child: child,
      flex: flex,
      id: id ?? this.id,
    );
  }

  SizedBoxNode changeToSizedBoxNode({
    ShadNode? child,
    double? width,
    double? height,
    String? id,
  }) {
    return SizedBoxNode.fromTrusted(
      child: child,
      width: width,
      height: height,
      id: id ?? this.id,
    );
  }

  ListViewNode changeToListViewNode({
    required List<ShadNode> children,
    double? spacing,
    bool? shrinkWrap,
    bool? reverse,
    String? id,
  }) {
    return ListViewNode.fromTrusted(
      children: children,
      spacing: spacing,
      shrinkWrap: shrinkWrap,
      reverse: reverse,
      id: id ?? this.id,
    );
  }

  ImageNode changeToImageNode({
    required String src,
    String? fit,
    double? width,
    double? height,
    String? alt,
    String? id,
  }) {
    return ImageNode.fromTrusted(
      src: src,
      fit: fit,
      width: width,
      height: height,
      alt: alt,
      id: id ?? this.id,
    );
  }

  IconNode changeToIconNode({
    required String name,
    double? size,
    String? style,
    String? id,
  }) {
    return IconNode.fromTrusted(
      name: name,
      size: size,
      style: style,
      id: id ?? this.id,
    );
  }
}

extension SelectOptionNodeMorphing on SelectOptionNode {
  UnknownNode changeToUnknownNode({
    required String widgetType,
    required Map<String, dynamic> raw,
    String? id,
  }) {
    return UnknownNode.fromTrusted(
      widgetType: widgetType,
      raw: raw,
      id: id ?? this.id,
    );
  }

  ButtonNode changeToButtonNode({
    String? label,
    String? variant,
    String? size,
    ActionId? action,
    String? id,
  }) {
    return ButtonNode.fromTrusted(
      label: label ?? this.label,
      variant: variant,
      size: size,
      action: action,
      id: id ?? this.id,
    );
  }

  BadgeNode changeToBadgeNode({String? variant, String? id}) {
    return BadgeNode.fromTrusted(
      label: label,
      variant: variant,
      id: id ?? this.id,
    );
  }

  TextNode changeToTextNode({
    required String text,
    String? style,
    String? align,
    String? id,
  }) {
    return TextNode.fromTrusted(
      text: text,
      style: style,
      align: align,
      id: id ?? this.id,
    );
  }

  CardNode changeToCardNode({
    String? title,
    String? description,
    required List<ShadNode> content,
    ShadNode? header,
    ShadNode? footer,
    String? id,
  }) {
    return CardNode.fromTrusted(
      title: title,
      description: description,
      content: content,
      header: header,
      footer: footer,
      id: id ?? this.id,
    );
  }

  CardHeaderNode changeToCardHeaderNode({
    String? title,
    String? description,
    String? id,
  }) {
    return CardHeaderNode.fromTrusted(
      title: title,
      description: description,
      id: id ?? this.id,
    );
  }

  CardFooterNode changeToCardFooterNode({
    required List<ShadNode> content,
    String? id,
  }) {
    return CardFooterNode.fromTrusted(content: content, id: id ?? this.id);
  }

  ProgressNode changeToProgressNode({
    required double value,
    bool? indeterminate,
    String? id,
  }) {
    return ProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      id: id ?? this.id,
    );
  }

  SeparatorNode changeToSeparatorNode({String? orientation, String? id}) {
    return SeparatorNode.fromTrusted(
      orientation: orientation,
      id: id ?? this.id,
    );
  }

  InputNode changeToInputNode({
    String? value,
    String? placeholder,
    String? label,
    String? helper,
    String? errorText,
    bool? enabled,
    bool? obscure,
    String? keyboard,
    ActionId? action,
    String? id,
  }) {
    return InputNode.fromTrusted(
      value: value ?? this.value,
      placeholder: placeholder,
      label: label ?? this.label,
      helper: helper,
      errorText: errorText,
      enabled: enabled ?? this.enabled,
      obscure: obscure,
      keyboard: keyboard,
      action: action,
      id: id ?? this.id,
    );
  }

  SelectNode changeToSelectNode({
    required List<SelectOptionNode> options,
    String? value,
    String? placeholder,
    String? label,
    bool? enabled,
    String? id,
  }) {
    return SelectNode.fromTrusted(
      options: options,
      value: value ?? this.value,
      placeholder: placeholder,
      label: label ?? this.label,
      enabled: enabled ?? this.enabled,
      id: id ?? this.id,
    );
  }

  CheckboxNode changeToCheckboxNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return CheckboxNode.fromTrusted(
      value: value,
      label: label ?? this.label,
      enabled: enabled ?? this.enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  SwitchNode changeToSwitchNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return SwitchNode.fromTrusted(
      value: value,
      label: label ?? this.label,
      enabled: enabled ?? this.enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioGroupNode changeToRadioGroupNode({
    required List<RadioOptionNode> options,
    String? value,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return RadioGroupNode.fromTrusted(
      options: options,
      value: value ?? this.value,
      enabled: enabled ?? this.enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioOptionNode changeToRadioOptionNode({bool? enabled, String? id}) {
    return RadioOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled ?? this.enabled,
      id: id ?? this.id,
    );
  }

  FormItemNode changeToFormItemNode({
    required ShadNode field,
    String? helper,
    String? errorText,
    bool? required_,
    String? id,
  }) {
    return FormItemNode.fromTrusted(
      label: label,
      field: field,
      helper: helper,
      errorText: errorText,
      required_: required_,
      id: id ?? this.id,
    );
  }

  TabsNode changeToTabsNode({
    required List<TabNode> tabs,
    required List<TabPaneNode> panes,
    String? value,
    ActionId? action,
    String? id,
  }) {
    return TabsNode.fromTrusted(
      tabs: tabs,
      panes: panes,
      value: value ?? this.value,
      action: action,
      id: id ?? this.id,
    );
  }

  TabNode changeToTabNode({bool? enabled, ActionId? action, String? id}) {
    return TabNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled ?? this.enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  TabPaneNode changeToTabPaneNode({
    required List<ShadNode> content,
    String? id,
  }) {
    return TabPaneNode.fromTrusted(
      value: value,
      content: content,
      id: id ?? this.id,
    );
  }

  TooltipNode changeToTooltipNode({
    required String message,
    ShadNode? child,
    String? id,
  }) {
    return TooltipNode.fromTrusted(
      message: message,
      child: child,
      id: id ?? this.id,
    );
  }

  SheetNode changeToSheetNode({
    String? side,
    String? title,
    String? description,
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return SheetNode.fromTrusted(
      side: side,
      title: title,
      description: description,
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  DialogNode changeToDialogNode({
    String? title,
    String? description,
    bool? open,
    required List<ButtonNode> actions,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return DialogNode.fromTrusted(
      title: title,
      description: description,
      open: open,
      actions: actions,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  PopoverNode changeToPopoverNode({
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return PopoverNode.fromTrusted(
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  ToastNode changeToToastNode({
    required String title,
    String? description,
    String? variant,
    ActionId? action,
    String? id,
  }) {
    return ToastNode.fromTrusted(
      title: title,
      description: description,
      variant: variant,
      action: action,
      id: id ?? this.id,
    );
  }

  RowNode changeToRowNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return RowNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  ColumnNode changeToColumnNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return ColumnNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  StackNode changeToStackNode({
    required List<ShadNode> children,
    String? alignment,
    String? id,
  }) {
    return StackNode.fromTrusted(
      children: children,
      alignment: alignment,
      id: id ?? this.id,
    );
  }

  PaddingNode changeToPaddingNode({
    required PaddingSpec padding,
    ShadNode? child,
    String? id,
  }) {
    return PaddingNode.fromTrusted(
      padding: padding,
      child: child,
      id: id ?? this.id,
    );
  }

  ExpandedNode changeToExpandedNode({
    required ShadNode child,
    int? flex,
    String? id,
  }) {
    return ExpandedNode.fromTrusted(
      child: child,
      flex: flex,
      id: id ?? this.id,
    );
  }

  SizedBoxNode changeToSizedBoxNode({
    ShadNode? child,
    double? width,
    double? height,
    String? id,
  }) {
    return SizedBoxNode.fromTrusted(
      child: child,
      width: width,
      height: height,
      id: id ?? this.id,
    );
  }

  ListViewNode changeToListViewNode({
    required List<ShadNode> children,
    double? spacing,
    bool? shrinkWrap,
    bool? reverse,
    String? id,
  }) {
    return ListViewNode.fromTrusted(
      children: children,
      spacing: spacing,
      shrinkWrap: shrinkWrap,
      reverse: reverse,
      id: id ?? this.id,
    );
  }

  ImageNode changeToImageNode({
    required String src,
    String? fit,
    double? width,
    double? height,
    String? alt,
    String? id,
  }) {
    return ImageNode.fromTrusted(
      src: src,
      fit: fit,
      width: width,
      height: height,
      alt: alt,
      id: id ?? this.id,
    );
  }

  IconNode changeToIconNode({
    required String name,
    double? size,
    String? style,
    String? id,
  }) {
    return IconNode.fromTrusted(
      name: name,
      size: size,
      style: style,
      id: id ?? this.id,
    );
  }
}

extension CheckboxNodeMorphing on CheckboxNode {
  UnknownNode changeToUnknownNode({
    required String widgetType,
    required Map<String, dynamic> raw,
    String? id,
  }) {
    return UnknownNode.fromTrusted(
      widgetType: widgetType,
      raw: raw,
      id: id ?? this.id,
    );
  }

  ButtonNode changeToButtonNode({
    String? label,
    String? variant,
    String? size,
    ActionId? action,
    String? id,
  }) {
    return ButtonNode.fromTrusted(
      label: label ?? this.label,
      variant: variant,
      size: size,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  BadgeNode changeToBadgeNode({
    required String label,
    String? variant,
    String? id,
  }) {
    return BadgeNode.fromTrusted(
      label: label,
      variant: variant,
      id: id ?? this.id,
    );
  }

  TextNode changeToTextNode({
    required String text,
    String? style,
    String? align,
    String? id,
  }) {
    return TextNode.fromTrusted(
      text: text,
      style: style,
      align: align,
      id: id ?? this.id,
    );
  }

  CardNode changeToCardNode({
    String? title,
    String? description,
    required List<ShadNode> content,
    ShadNode? header,
    ShadNode? footer,
    String? id,
  }) {
    return CardNode.fromTrusted(
      title: title,
      description: description,
      content: content,
      header: header,
      footer: footer,
      id: id ?? this.id,
    );
  }

  CardHeaderNode changeToCardHeaderNode({
    String? title,
    String? description,
    String? id,
  }) {
    return CardHeaderNode.fromTrusted(
      title: title,
      description: description,
      id: id ?? this.id,
    );
  }

  CardFooterNode changeToCardFooterNode({
    required List<ShadNode> content,
    String? id,
  }) {
    return CardFooterNode.fromTrusted(content: content, id: id ?? this.id);
  }

  ProgressNode changeToProgressNode({
    required double value,
    bool? indeterminate,
    String? id,
  }) {
    return ProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      id: id ?? this.id,
    );
  }

  SeparatorNode changeToSeparatorNode({String? orientation, String? id}) {
    return SeparatorNode.fromTrusted(
      orientation: orientation,
      id: id ?? this.id,
    );
  }

  InputNode changeToInputNode({
    String? value,
    String? placeholder,
    String? label,
    String? helper,
    String? errorText,
    bool? enabled,
    bool? obscure,
    String? keyboard,
    ActionId? action,
    String? id,
  }) {
    return InputNode.fromTrusted(
      value: value,
      placeholder: placeholder,
      label: label ?? this.label,
      helper: helper,
      errorText: errorText,
      enabled: enabled ?? this.enabled,
      obscure: obscure,
      keyboard: keyboard,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  SelectNode changeToSelectNode({
    required List<SelectOptionNode> options,
    String? value,
    String? placeholder,
    String? label,
    bool? enabled,
    String? id,
  }) {
    return SelectNode.fromTrusted(
      options: options,
      value: value,
      placeholder: placeholder,
      label: label ?? this.label,
      enabled: enabled ?? this.enabled,
      id: id ?? this.id,
    );
  }

  SelectOptionNode changeToSelectOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return SelectOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled ?? this.enabled,
      id: id ?? this.id,
    );
  }

  SwitchNode changeToSwitchNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return SwitchNode.fromTrusted(
      value: value ?? this.value,
      label: label ?? this.label,
      enabled: enabled ?? this.enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  RadioGroupNode changeToRadioGroupNode({
    required List<RadioOptionNode> options,
    String? value,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return RadioGroupNode.fromTrusted(
      options: options,
      value: value,
      enabled: enabled ?? this.enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  RadioOptionNode changeToRadioOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return RadioOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled ?? this.enabled,
      id: id ?? this.id,
    );
  }

  FormItemNode changeToFormItemNode({
    required String label,
    required ShadNode field,
    String? helper,
    String? errorText,
    bool? required_,
    String? id,
  }) {
    return FormItemNode.fromTrusted(
      label: label,
      field: field,
      helper: helper,
      errorText: errorText,
      required_: required_,
      id: id ?? this.id,
    );
  }

  TabsNode changeToTabsNode({
    required List<TabNode> tabs,
    required List<TabPaneNode> panes,
    String? value,
    ActionId? action,
    String? id,
  }) {
    return TabsNode.fromTrusted(
      tabs: tabs,
      panes: panes,
      value: value,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  TabNode changeToTabNode({
    required String value,
    required String label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return TabNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled ?? this.enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  TabPaneNode changeToTabPaneNode({
    required String value,
    required List<ShadNode> content,
    String? id,
  }) {
    return TabPaneNode.fromTrusted(
      value: value,
      content: content,
      id: id ?? this.id,
    );
  }

  TooltipNode changeToTooltipNode({
    required String message,
    ShadNode? child,
    String? id,
  }) {
    return TooltipNode.fromTrusted(
      message: message,
      child: child,
      id: id ?? this.id,
    );
  }

  SheetNode changeToSheetNode({
    String? side,
    String? title,
    String? description,
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return SheetNode.fromTrusted(
      side: side,
      title: title,
      description: description,
      open: open,
      content: content,
      trigger: trigger,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  DialogNode changeToDialogNode({
    String? title,
    String? description,
    bool? open,
    required List<ButtonNode> actions,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return DialogNode.fromTrusted(
      title: title,
      description: description,
      open: open,
      actions: actions,
      content: content,
      trigger: trigger,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  PopoverNode changeToPopoverNode({
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return PopoverNode.fromTrusted(
      open: open,
      content: content,
      trigger: trigger,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  ToastNode changeToToastNode({
    required String title,
    String? description,
    String? variant,
    ActionId? action,
    String? id,
  }) {
    return ToastNode.fromTrusted(
      title: title,
      description: description,
      variant: variant,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  RowNode changeToRowNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return RowNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  ColumnNode changeToColumnNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return ColumnNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  StackNode changeToStackNode({
    required List<ShadNode> children,
    String? alignment,
    String? id,
  }) {
    return StackNode.fromTrusted(
      children: children,
      alignment: alignment,
      id: id ?? this.id,
    );
  }

  PaddingNode changeToPaddingNode({
    required PaddingSpec padding,
    ShadNode? child,
    String? id,
  }) {
    return PaddingNode.fromTrusted(
      padding: padding,
      child: child,
      id: id ?? this.id,
    );
  }

  ExpandedNode changeToExpandedNode({
    required ShadNode child,
    int? flex,
    String? id,
  }) {
    return ExpandedNode.fromTrusted(
      child: child,
      flex: flex,
      id: id ?? this.id,
    );
  }

  SizedBoxNode changeToSizedBoxNode({
    ShadNode? child,
    double? width,
    double? height,
    String? id,
  }) {
    return SizedBoxNode.fromTrusted(
      child: child,
      width: width,
      height: height,
      id: id ?? this.id,
    );
  }

  ListViewNode changeToListViewNode({
    required List<ShadNode> children,
    double? spacing,
    bool? shrinkWrap,
    bool? reverse,
    String? id,
  }) {
    return ListViewNode.fromTrusted(
      children: children,
      spacing: spacing,
      shrinkWrap: shrinkWrap,
      reverse: reverse,
      id: id ?? this.id,
    );
  }

  ImageNode changeToImageNode({
    required String src,
    String? fit,
    double? width,
    double? height,
    String? alt,
    String? id,
  }) {
    return ImageNode.fromTrusted(
      src: src,
      fit: fit,
      width: width,
      height: height,
      alt: alt,
      id: id ?? this.id,
    );
  }

  IconNode changeToIconNode({
    required String name,
    double? size,
    String? style,
    String? id,
  }) {
    return IconNode.fromTrusted(
      name: name,
      size: size,
      style: style,
      id: id ?? this.id,
    );
  }
}

extension SwitchNodeMorphing on SwitchNode {
  UnknownNode changeToUnknownNode({
    required String widgetType,
    required Map<String, dynamic> raw,
    String? id,
  }) {
    return UnknownNode.fromTrusted(
      widgetType: widgetType,
      raw: raw,
      id: id ?? this.id,
    );
  }

  ButtonNode changeToButtonNode({
    String? label,
    String? variant,
    String? size,
    ActionId? action,
    String? id,
  }) {
    return ButtonNode.fromTrusted(
      label: label ?? this.label,
      variant: variant,
      size: size,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  BadgeNode changeToBadgeNode({
    required String label,
    String? variant,
    String? id,
  }) {
    return BadgeNode.fromTrusted(
      label: label,
      variant: variant,
      id: id ?? this.id,
    );
  }

  TextNode changeToTextNode({
    required String text,
    String? style,
    String? align,
    String? id,
  }) {
    return TextNode.fromTrusted(
      text: text,
      style: style,
      align: align,
      id: id ?? this.id,
    );
  }

  CardNode changeToCardNode({
    String? title,
    String? description,
    required List<ShadNode> content,
    ShadNode? header,
    ShadNode? footer,
    String? id,
  }) {
    return CardNode.fromTrusted(
      title: title,
      description: description,
      content: content,
      header: header,
      footer: footer,
      id: id ?? this.id,
    );
  }

  CardHeaderNode changeToCardHeaderNode({
    String? title,
    String? description,
    String? id,
  }) {
    return CardHeaderNode.fromTrusted(
      title: title,
      description: description,
      id: id ?? this.id,
    );
  }

  CardFooterNode changeToCardFooterNode({
    required List<ShadNode> content,
    String? id,
  }) {
    return CardFooterNode.fromTrusted(content: content, id: id ?? this.id);
  }

  ProgressNode changeToProgressNode({
    required double value,
    bool? indeterminate,
    String? id,
  }) {
    return ProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      id: id ?? this.id,
    );
  }

  SeparatorNode changeToSeparatorNode({String? orientation, String? id}) {
    return SeparatorNode.fromTrusted(
      orientation: orientation,
      id: id ?? this.id,
    );
  }

  InputNode changeToInputNode({
    String? value,
    String? placeholder,
    String? label,
    String? helper,
    String? errorText,
    bool? enabled,
    bool? obscure,
    String? keyboard,
    ActionId? action,
    String? id,
  }) {
    return InputNode.fromTrusted(
      value: value,
      placeholder: placeholder,
      label: label ?? this.label,
      helper: helper,
      errorText: errorText,
      enabled: enabled ?? this.enabled,
      obscure: obscure,
      keyboard: keyboard,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  SelectNode changeToSelectNode({
    required List<SelectOptionNode> options,
    String? value,
    String? placeholder,
    String? label,
    bool? enabled,
    String? id,
  }) {
    return SelectNode.fromTrusted(
      options: options,
      value: value,
      placeholder: placeholder,
      label: label ?? this.label,
      enabled: enabled ?? this.enabled,
      id: id ?? this.id,
    );
  }

  SelectOptionNode changeToSelectOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return SelectOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled ?? this.enabled,
      id: id ?? this.id,
    );
  }

  CheckboxNode changeToCheckboxNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return CheckboxNode.fromTrusted(
      value: value ?? this.value,
      label: label ?? this.label,
      enabled: enabled ?? this.enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  RadioGroupNode changeToRadioGroupNode({
    required List<RadioOptionNode> options,
    String? value,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return RadioGroupNode.fromTrusted(
      options: options,
      value: value,
      enabled: enabled ?? this.enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  RadioOptionNode changeToRadioOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return RadioOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled ?? this.enabled,
      id: id ?? this.id,
    );
  }

  FormItemNode changeToFormItemNode({
    required String label,
    required ShadNode field,
    String? helper,
    String? errorText,
    bool? required_,
    String? id,
  }) {
    return FormItemNode.fromTrusted(
      label: label,
      field: field,
      helper: helper,
      errorText: errorText,
      required_: required_,
      id: id ?? this.id,
    );
  }

  TabsNode changeToTabsNode({
    required List<TabNode> tabs,
    required List<TabPaneNode> panes,
    String? value,
    ActionId? action,
    String? id,
  }) {
    return TabsNode.fromTrusted(
      tabs: tabs,
      panes: panes,
      value: value,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  TabNode changeToTabNode({
    required String value,
    required String label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return TabNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled ?? this.enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  TabPaneNode changeToTabPaneNode({
    required String value,
    required List<ShadNode> content,
    String? id,
  }) {
    return TabPaneNode.fromTrusted(
      value: value,
      content: content,
      id: id ?? this.id,
    );
  }

  TooltipNode changeToTooltipNode({
    required String message,
    ShadNode? child,
    String? id,
  }) {
    return TooltipNode.fromTrusted(
      message: message,
      child: child,
      id: id ?? this.id,
    );
  }

  SheetNode changeToSheetNode({
    String? side,
    String? title,
    String? description,
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return SheetNode.fromTrusted(
      side: side,
      title: title,
      description: description,
      open: open,
      content: content,
      trigger: trigger,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  DialogNode changeToDialogNode({
    String? title,
    String? description,
    bool? open,
    required List<ButtonNode> actions,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return DialogNode.fromTrusted(
      title: title,
      description: description,
      open: open,
      actions: actions,
      content: content,
      trigger: trigger,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  PopoverNode changeToPopoverNode({
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return PopoverNode.fromTrusted(
      open: open,
      content: content,
      trigger: trigger,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  ToastNode changeToToastNode({
    required String title,
    String? description,
    String? variant,
    ActionId? action,
    String? id,
  }) {
    return ToastNode.fromTrusted(
      title: title,
      description: description,
      variant: variant,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  RowNode changeToRowNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return RowNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  ColumnNode changeToColumnNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return ColumnNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  StackNode changeToStackNode({
    required List<ShadNode> children,
    String? alignment,
    String? id,
  }) {
    return StackNode.fromTrusted(
      children: children,
      alignment: alignment,
      id: id ?? this.id,
    );
  }

  PaddingNode changeToPaddingNode({
    required PaddingSpec padding,
    ShadNode? child,
    String? id,
  }) {
    return PaddingNode.fromTrusted(
      padding: padding,
      child: child,
      id: id ?? this.id,
    );
  }

  ExpandedNode changeToExpandedNode({
    required ShadNode child,
    int? flex,
    String? id,
  }) {
    return ExpandedNode.fromTrusted(
      child: child,
      flex: flex,
      id: id ?? this.id,
    );
  }

  SizedBoxNode changeToSizedBoxNode({
    ShadNode? child,
    double? width,
    double? height,
    String? id,
  }) {
    return SizedBoxNode.fromTrusted(
      child: child,
      width: width,
      height: height,
      id: id ?? this.id,
    );
  }

  ListViewNode changeToListViewNode({
    required List<ShadNode> children,
    double? spacing,
    bool? shrinkWrap,
    bool? reverse,
    String? id,
  }) {
    return ListViewNode.fromTrusted(
      children: children,
      spacing: spacing,
      shrinkWrap: shrinkWrap,
      reverse: reverse,
      id: id ?? this.id,
    );
  }

  ImageNode changeToImageNode({
    required String src,
    String? fit,
    double? width,
    double? height,
    String? alt,
    String? id,
  }) {
    return ImageNode.fromTrusted(
      src: src,
      fit: fit,
      width: width,
      height: height,
      alt: alt,
      id: id ?? this.id,
    );
  }

  IconNode changeToIconNode({
    required String name,
    double? size,
    String? style,
    String? id,
  }) {
    return IconNode.fromTrusted(
      name: name,
      size: size,
      style: style,
      id: id ?? this.id,
    );
  }
}

extension RadioGroupNodeMorphing on RadioGroupNode {
  UnknownNode changeToUnknownNode({
    required String widgetType,
    required Map<String, dynamic> raw,
    String? id,
  }) {
    return UnknownNode.fromTrusted(
      widgetType: widgetType,
      raw: raw,
      id: id ?? this.id,
    );
  }

  ButtonNode changeToButtonNode({
    String? label,
    String? variant,
    String? size,
    ActionId? action,
    String? id,
  }) {
    return ButtonNode.fromTrusted(
      label: label,
      variant: variant,
      size: size,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  BadgeNode changeToBadgeNode({
    required String label,
    String? variant,
    String? id,
  }) {
    return BadgeNode.fromTrusted(
      label: label,
      variant: variant,
      id: id ?? this.id,
    );
  }

  TextNode changeToTextNode({
    required String text,
    String? style,
    String? align,
    String? id,
  }) {
    return TextNode.fromTrusted(
      text: text,
      style: style,
      align: align,
      id: id ?? this.id,
    );
  }

  CardNode changeToCardNode({
    String? title,
    String? description,
    required List<ShadNode> content,
    ShadNode? header,
    ShadNode? footer,
    String? id,
  }) {
    return CardNode.fromTrusted(
      title: title,
      description: description,
      content: content,
      header: header,
      footer: footer,
      id: id ?? this.id,
    );
  }

  CardHeaderNode changeToCardHeaderNode({
    String? title,
    String? description,
    String? id,
  }) {
    return CardHeaderNode.fromTrusted(
      title: title,
      description: description,
      id: id ?? this.id,
    );
  }

  CardFooterNode changeToCardFooterNode({
    required List<ShadNode> content,
    String? id,
  }) {
    return CardFooterNode.fromTrusted(content: content, id: id ?? this.id);
  }

  ProgressNode changeToProgressNode({
    required double value,
    bool? indeterminate,
    String? id,
  }) {
    return ProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      id: id ?? this.id,
    );
  }

  SeparatorNode changeToSeparatorNode({String? orientation, String? id}) {
    return SeparatorNode.fromTrusted(
      orientation: orientation,
      id: id ?? this.id,
    );
  }

  InputNode changeToInputNode({
    String? value,
    String? placeholder,
    String? label,
    String? helper,
    String? errorText,
    bool? enabled,
    bool? obscure,
    String? keyboard,
    ActionId? action,
    String? id,
  }) {
    return InputNode.fromTrusted(
      value: value ?? this.value,
      placeholder: placeholder,
      label: label,
      helper: helper,
      errorText: errorText,
      enabled: enabled ?? this.enabled,
      obscure: obscure,
      keyboard: keyboard,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  SelectNode changeToSelectNode({
    required List<SelectOptionNode> options,
    String? value,
    String? placeholder,
    String? label,
    bool? enabled,
    String? id,
  }) {
    return SelectNode.fromTrusted(
      options: options,
      value: value ?? this.value,
      placeholder: placeholder,
      label: label,
      enabled: enabled ?? this.enabled,
      id: id ?? this.id,
    );
  }

  SelectOptionNode changeToSelectOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return SelectOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled ?? this.enabled,
      id: id ?? this.id,
    );
  }

  CheckboxNode changeToCheckboxNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return CheckboxNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled ?? this.enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  SwitchNode changeToSwitchNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return SwitchNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled ?? this.enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  RadioOptionNode changeToRadioOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return RadioOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled ?? this.enabled,
      id: id ?? this.id,
    );
  }

  FormItemNode changeToFormItemNode({
    required String label,
    required ShadNode field,
    String? helper,
    String? errorText,
    bool? required_,
    String? id,
  }) {
    return FormItemNode.fromTrusted(
      label: label,
      field: field,
      helper: helper,
      errorText: errorText,
      required_: required_,
      id: id ?? this.id,
    );
  }

  TabsNode changeToTabsNode({
    required List<TabNode> tabs,
    required List<TabPaneNode> panes,
    String? value,
    ActionId? action,
    String? id,
  }) {
    return TabsNode.fromTrusted(
      tabs: tabs,
      panes: panes,
      value: value ?? this.value,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  TabNode changeToTabNode({
    required String value,
    required String label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return TabNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled ?? this.enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  TabPaneNode changeToTabPaneNode({
    required String value,
    required List<ShadNode> content,
    String? id,
  }) {
    return TabPaneNode.fromTrusted(
      value: value,
      content: content,
      id: id ?? this.id,
    );
  }

  TooltipNode changeToTooltipNode({
    required String message,
    ShadNode? child,
    String? id,
  }) {
    return TooltipNode.fromTrusted(
      message: message,
      child: child,
      id: id ?? this.id,
    );
  }

  SheetNode changeToSheetNode({
    String? side,
    String? title,
    String? description,
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return SheetNode.fromTrusted(
      side: side,
      title: title,
      description: description,
      open: open,
      content: content,
      trigger: trigger,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  DialogNode changeToDialogNode({
    String? title,
    String? description,
    bool? open,
    required List<ButtonNode> actions,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return DialogNode.fromTrusted(
      title: title,
      description: description,
      open: open,
      actions: actions,
      content: content,
      trigger: trigger,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  PopoverNode changeToPopoverNode({
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return PopoverNode.fromTrusted(
      open: open,
      content: content,
      trigger: trigger,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  ToastNode changeToToastNode({
    required String title,
    String? description,
    String? variant,
    ActionId? action,
    String? id,
  }) {
    return ToastNode.fromTrusted(
      title: title,
      description: description,
      variant: variant,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  RowNode changeToRowNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return RowNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  ColumnNode changeToColumnNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return ColumnNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  StackNode changeToStackNode({
    required List<ShadNode> children,
    String? alignment,
    String? id,
  }) {
    return StackNode.fromTrusted(
      children: children,
      alignment: alignment,
      id: id ?? this.id,
    );
  }

  PaddingNode changeToPaddingNode({
    required PaddingSpec padding,
    ShadNode? child,
    String? id,
  }) {
    return PaddingNode.fromTrusted(
      padding: padding,
      child: child,
      id: id ?? this.id,
    );
  }

  ExpandedNode changeToExpandedNode({
    required ShadNode child,
    int? flex,
    String? id,
  }) {
    return ExpandedNode.fromTrusted(
      child: child,
      flex: flex,
      id: id ?? this.id,
    );
  }

  SizedBoxNode changeToSizedBoxNode({
    ShadNode? child,
    double? width,
    double? height,
    String? id,
  }) {
    return SizedBoxNode.fromTrusted(
      child: child,
      width: width,
      height: height,
      id: id ?? this.id,
    );
  }

  ListViewNode changeToListViewNode({
    required List<ShadNode> children,
    double? spacing,
    bool? shrinkWrap,
    bool? reverse,
    String? id,
  }) {
    return ListViewNode.fromTrusted(
      children: children,
      spacing: spacing,
      shrinkWrap: shrinkWrap,
      reverse: reverse,
      id: id ?? this.id,
    );
  }

  ImageNode changeToImageNode({
    required String src,
    String? fit,
    double? width,
    double? height,
    String? alt,
    String? id,
  }) {
    return ImageNode.fromTrusted(
      src: src,
      fit: fit,
      width: width,
      height: height,
      alt: alt,
      id: id ?? this.id,
    );
  }

  IconNode changeToIconNode({
    required String name,
    double? size,
    String? style,
    String? id,
  }) {
    return IconNode.fromTrusted(
      name: name,
      size: size,
      style: style,
      id: id ?? this.id,
    );
  }
}

extension RadioOptionNodeMorphing on RadioOptionNode {
  UnknownNode changeToUnknownNode({
    required String widgetType,
    required Map<String, dynamic> raw,
    String? id,
  }) {
    return UnknownNode.fromTrusted(
      widgetType: widgetType,
      raw: raw,
      id: id ?? this.id,
    );
  }

  ButtonNode changeToButtonNode({
    String? label,
    String? variant,
    String? size,
    ActionId? action,
    String? id,
  }) {
    return ButtonNode.fromTrusted(
      label: label ?? this.label,
      variant: variant,
      size: size,
      action: action,
      id: id ?? this.id,
    );
  }

  BadgeNode changeToBadgeNode({String? variant, String? id}) {
    return BadgeNode.fromTrusted(
      label: label,
      variant: variant,
      id: id ?? this.id,
    );
  }

  TextNode changeToTextNode({
    required String text,
    String? style,
    String? align,
    String? id,
  }) {
    return TextNode.fromTrusted(
      text: text,
      style: style,
      align: align,
      id: id ?? this.id,
    );
  }

  CardNode changeToCardNode({
    String? title,
    String? description,
    required List<ShadNode> content,
    ShadNode? header,
    ShadNode? footer,
    String? id,
  }) {
    return CardNode.fromTrusted(
      title: title,
      description: description,
      content: content,
      header: header,
      footer: footer,
      id: id ?? this.id,
    );
  }

  CardHeaderNode changeToCardHeaderNode({
    String? title,
    String? description,
    String? id,
  }) {
    return CardHeaderNode.fromTrusted(
      title: title,
      description: description,
      id: id ?? this.id,
    );
  }

  CardFooterNode changeToCardFooterNode({
    required List<ShadNode> content,
    String? id,
  }) {
    return CardFooterNode.fromTrusted(content: content, id: id ?? this.id);
  }

  ProgressNode changeToProgressNode({
    required double value,
    bool? indeterminate,
    String? id,
  }) {
    return ProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      id: id ?? this.id,
    );
  }

  SeparatorNode changeToSeparatorNode({String? orientation, String? id}) {
    return SeparatorNode.fromTrusted(
      orientation: orientation,
      id: id ?? this.id,
    );
  }

  InputNode changeToInputNode({
    String? value,
    String? placeholder,
    String? label,
    String? helper,
    String? errorText,
    bool? enabled,
    bool? obscure,
    String? keyboard,
    ActionId? action,
    String? id,
  }) {
    return InputNode.fromTrusted(
      value: value ?? this.value,
      placeholder: placeholder,
      label: label ?? this.label,
      helper: helper,
      errorText: errorText,
      enabled: enabled ?? this.enabled,
      obscure: obscure,
      keyboard: keyboard,
      action: action,
      id: id ?? this.id,
    );
  }

  SelectNode changeToSelectNode({
    required List<SelectOptionNode> options,
    String? value,
    String? placeholder,
    String? label,
    bool? enabled,
    String? id,
  }) {
    return SelectNode.fromTrusted(
      options: options,
      value: value ?? this.value,
      placeholder: placeholder,
      label: label ?? this.label,
      enabled: enabled ?? this.enabled,
      id: id ?? this.id,
    );
  }

  SelectOptionNode changeToSelectOptionNode({bool? enabled, String? id}) {
    return SelectOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled ?? this.enabled,
      id: id ?? this.id,
    );
  }

  CheckboxNode changeToCheckboxNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return CheckboxNode.fromTrusted(
      value: value,
      label: label ?? this.label,
      enabled: enabled ?? this.enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  SwitchNode changeToSwitchNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return SwitchNode.fromTrusted(
      value: value,
      label: label ?? this.label,
      enabled: enabled ?? this.enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioGroupNode changeToRadioGroupNode({
    required List<RadioOptionNode> options,
    String? value,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return RadioGroupNode.fromTrusted(
      options: options,
      value: value ?? this.value,
      enabled: enabled ?? this.enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  FormItemNode changeToFormItemNode({
    required ShadNode field,
    String? helper,
    String? errorText,
    bool? required_,
    String? id,
  }) {
    return FormItemNode.fromTrusted(
      label: label,
      field: field,
      helper: helper,
      errorText: errorText,
      required_: required_,
      id: id ?? this.id,
    );
  }

  TabsNode changeToTabsNode({
    required List<TabNode> tabs,
    required List<TabPaneNode> panes,
    String? value,
    ActionId? action,
    String? id,
  }) {
    return TabsNode.fromTrusted(
      tabs: tabs,
      panes: panes,
      value: value ?? this.value,
      action: action,
      id: id ?? this.id,
    );
  }

  TabNode changeToTabNode({bool? enabled, ActionId? action, String? id}) {
    return TabNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled ?? this.enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  TabPaneNode changeToTabPaneNode({
    required List<ShadNode> content,
    String? id,
  }) {
    return TabPaneNode.fromTrusted(
      value: value,
      content: content,
      id: id ?? this.id,
    );
  }

  TooltipNode changeToTooltipNode({
    required String message,
    ShadNode? child,
    String? id,
  }) {
    return TooltipNode.fromTrusted(
      message: message,
      child: child,
      id: id ?? this.id,
    );
  }

  SheetNode changeToSheetNode({
    String? side,
    String? title,
    String? description,
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return SheetNode.fromTrusted(
      side: side,
      title: title,
      description: description,
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  DialogNode changeToDialogNode({
    String? title,
    String? description,
    bool? open,
    required List<ButtonNode> actions,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return DialogNode.fromTrusted(
      title: title,
      description: description,
      open: open,
      actions: actions,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  PopoverNode changeToPopoverNode({
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return PopoverNode.fromTrusted(
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  ToastNode changeToToastNode({
    required String title,
    String? description,
    String? variant,
    ActionId? action,
    String? id,
  }) {
    return ToastNode.fromTrusted(
      title: title,
      description: description,
      variant: variant,
      action: action,
      id: id ?? this.id,
    );
  }

  RowNode changeToRowNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return RowNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  ColumnNode changeToColumnNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return ColumnNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  StackNode changeToStackNode({
    required List<ShadNode> children,
    String? alignment,
    String? id,
  }) {
    return StackNode.fromTrusted(
      children: children,
      alignment: alignment,
      id: id ?? this.id,
    );
  }

  PaddingNode changeToPaddingNode({
    required PaddingSpec padding,
    ShadNode? child,
    String? id,
  }) {
    return PaddingNode.fromTrusted(
      padding: padding,
      child: child,
      id: id ?? this.id,
    );
  }

  ExpandedNode changeToExpandedNode({
    required ShadNode child,
    int? flex,
    String? id,
  }) {
    return ExpandedNode.fromTrusted(
      child: child,
      flex: flex,
      id: id ?? this.id,
    );
  }

  SizedBoxNode changeToSizedBoxNode({
    ShadNode? child,
    double? width,
    double? height,
    String? id,
  }) {
    return SizedBoxNode.fromTrusted(
      child: child,
      width: width,
      height: height,
      id: id ?? this.id,
    );
  }

  ListViewNode changeToListViewNode({
    required List<ShadNode> children,
    double? spacing,
    bool? shrinkWrap,
    bool? reverse,
    String? id,
  }) {
    return ListViewNode.fromTrusted(
      children: children,
      spacing: spacing,
      shrinkWrap: shrinkWrap,
      reverse: reverse,
      id: id ?? this.id,
    );
  }

  ImageNode changeToImageNode({
    required String src,
    String? fit,
    double? width,
    double? height,
    String? alt,
    String? id,
  }) {
    return ImageNode.fromTrusted(
      src: src,
      fit: fit,
      width: width,
      height: height,
      alt: alt,
      id: id ?? this.id,
    );
  }

  IconNode changeToIconNode({
    required String name,
    double? size,
    String? style,
    String? id,
  }) {
    return IconNode.fromTrusted(
      name: name,
      size: size,
      style: style,
      id: id ?? this.id,
    );
  }
}

extension FormItemNodeMorphing on FormItemNode {
  UnknownNode changeToUnknownNode({
    required String widgetType,
    required Map<String, dynamic> raw,
    String? id,
  }) {
    return UnknownNode.fromTrusted(
      widgetType: widgetType,
      raw: raw,
      id: id ?? this.id,
    );
  }

  ButtonNode changeToButtonNode({
    String? label,
    String? variant,
    String? size,
    ActionId? action,
    String? id,
  }) {
    return ButtonNode.fromTrusted(
      label: label ?? this.label,
      variant: variant,
      size: size,
      action: action,
      id: id ?? this.id,
    );
  }

  BadgeNode changeToBadgeNode({String? variant, String? id}) {
    return BadgeNode.fromTrusted(
      label: label,
      variant: variant,
      id: id ?? this.id,
    );
  }

  TextNode changeToTextNode({
    required String text,
    String? style,
    String? align,
    String? id,
  }) {
    return TextNode.fromTrusted(
      text: text,
      style: style,
      align: align,
      id: id ?? this.id,
    );
  }

  CardNode changeToCardNode({
    String? title,
    String? description,
    required List<ShadNode> content,
    ShadNode? header,
    ShadNode? footer,
    String? id,
  }) {
    return CardNode.fromTrusted(
      title: title,
      description: description,
      content: content,
      header: header,
      footer: footer,
      id: id ?? this.id,
    );
  }

  CardHeaderNode changeToCardHeaderNode({
    String? title,
    String? description,
    String? id,
  }) {
    return CardHeaderNode.fromTrusted(
      title: title,
      description: description,
      id: id ?? this.id,
    );
  }

  CardFooterNode changeToCardFooterNode({
    required List<ShadNode> content,
    String? id,
  }) {
    return CardFooterNode.fromTrusted(content: content, id: id ?? this.id);
  }

  ProgressNode changeToProgressNode({
    required double value,
    bool? indeterminate,
    String? id,
  }) {
    return ProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      id: id ?? this.id,
    );
  }

  SeparatorNode changeToSeparatorNode({String? orientation, String? id}) {
    return SeparatorNode.fromTrusted(
      orientation: orientation,
      id: id ?? this.id,
    );
  }

  InputNode changeToInputNode({
    String? value,
    String? placeholder,
    String? label,
    String? helper,
    String? errorText,
    bool? enabled,
    bool? obscure,
    String? keyboard,
    ActionId? action,
    String? id,
  }) {
    return InputNode.fromTrusted(
      value: value,
      placeholder: placeholder,
      label: label ?? this.label,
      helper: helper ?? this.helper,
      errorText: errorText ?? this.errorText,
      enabled: enabled,
      obscure: obscure,
      keyboard: keyboard,
      action: action,
      id: id ?? this.id,
    );
  }

  SelectNode changeToSelectNode({
    required List<SelectOptionNode> options,
    String? value,
    String? placeholder,
    String? label,
    bool? enabled,
    String? id,
  }) {
    return SelectNode.fromTrusted(
      options: options,
      value: value,
      placeholder: placeholder,
      label: label ?? this.label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  SelectOptionNode changeToSelectOptionNode({
    required String value,
    bool? enabled,
    String? id,
  }) {
    return SelectOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  CheckboxNode changeToCheckboxNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return CheckboxNode.fromTrusted(
      value: value,
      label: label ?? this.label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  SwitchNode changeToSwitchNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return SwitchNode.fromTrusted(
      value: value,
      label: label ?? this.label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioGroupNode changeToRadioGroupNode({
    required List<RadioOptionNode> options,
    String? value,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return RadioGroupNode.fromTrusted(
      options: options,
      value: value,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioOptionNode changeToRadioOptionNode({
    required String value,
    bool? enabled,
    String? id,
  }) {
    return RadioOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  TabsNode changeToTabsNode({
    required List<TabNode> tabs,
    required List<TabPaneNode> panes,
    String? value,
    ActionId? action,
    String? id,
  }) {
    return TabsNode.fromTrusted(
      tabs: tabs,
      panes: panes,
      value: value,
      action: action,
      id: id ?? this.id,
    );
  }

  TabNode changeToTabNode({
    required String value,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return TabNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  TabPaneNode changeToTabPaneNode({
    required String value,
    required List<ShadNode> content,
    String? id,
  }) {
    return TabPaneNode.fromTrusted(
      value: value,
      content: content,
      id: id ?? this.id,
    );
  }

  TooltipNode changeToTooltipNode({
    required String message,
    ShadNode? child,
    String? id,
  }) {
    return TooltipNode.fromTrusted(
      message: message,
      child: child,
      id: id ?? this.id,
    );
  }

  SheetNode changeToSheetNode({
    String? side,
    String? title,
    String? description,
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return SheetNode.fromTrusted(
      side: side,
      title: title,
      description: description,
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  DialogNode changeToDialogNode({
    String? title,
    String? description,
    bool? open,
    required List<ButtonNode> actions,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return DialogNode.fromTrusted(
      title: title,
      description: description,
      open: open,
      actions: actions,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  PopoverNode changeToPopoverNode({
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return PopoverNode.fromTrusted(
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  ToastNode changeToToastNode({
    required String title,
    String? description,
    String? variant,
    ActionId? action,
    String? id,
  }) {
    return ToastNode.fromTrusted(
      title: title,
      description: description,
      variant: variant,
      action: action,
      id: id ?? this.id,
    );
  }

  RowNode changeToRowNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return RowNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  ColumnNode changeToColumnNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return ColumnNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  StackNode changeToStackNode({
    required List<ShadNode> children,
    String? alignment,
    String? id,
  }) {
    return StackNode.fromTrusted(
      children: children,
      alignment: alignment,
      id: id ?? this.id,
    );
  }

  PaddingNode changeToPaddingNode({
    required PaddingSpec padding,
    ShadNode? child,
    String? id,
  }) {
    return PaddingNode.fromTrusted(
      padding: padding,
      child: child,
      id: id ?? this.id,
    );
  }

  ExpandedNode changeToExpandedNode({
    required ShadNode child,
    int? flex,
    String? id,
  }) {
    return ExpandedNode.fromTrusted(
      child: child,
      flex: flex,
      id: id ?? this.id,
    );
  }

  SizedBoxNode changeToSizedBoxNode({
    ShadNode? child,
    double? width,
    double? height,
    String? id,
  }) {
    return SizedBoxNode.fromTrusted(
      child: child,
      width: width,
      height: height,
      id: id ?? this.id,
    );
  }

  ListViewNode changeToListViewNode({
    required List<ShadNode> children,
    double? spacing,
    bool? shrinkWrap,
    bool? reverse,
    String? id,
  }) {
    return ListViewNode.fromTrusted(
      children: children,
      spacing: spacing,
      shrinkWrap: shrinkWrap,
      reverse: reverse,
      id: id ?? this.id,
    );
  }

  ImageNode changeToImageNode({
    required String src,
    String? fit,
    double? width,
    double? height,
    String? alt,
    String? id,
  }) {
    return ImageNode.fromTrusted(
      src: src,
      fit: fit,
      width: width,
      height: height,
      alt: alt,
      id: id ?? this.id,
    );
  }

  IconNode changeToIconNode({
    required String name,
    double? size,
    String? style,
    String? id,
  }) {
    return IconNode.fromTrusted(
      name: name,
      size: size,
      style: style,
      id: id ?? this.id,
    );
  }
}

extension TabsNodeMorphing on TabsNode {
  UnknownNode changeToUnknownNode({
    required String widgetType,
    required Map<String, dynamic> raw,
    String? id,
  }) {
    return UnknownNode.fromTrusted(
      widgetType: widgetType,
      raw: raw,
      id: id ?? this.id,
    );
  }

  ButtonNode changeToButtonNode({
    String? label,
    String? variant,
    String? size,
    ActionId? action,
    String? id,
  }) {
    return ButtonNode.fromTrusted(
      label: label,
      variant: variant,
      size: size,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  BadgeNode changeToBadgeNode({
    required String label,
    String? variant,
    String? id,
  }) {
    return BadgeNode.fromTrusted(
      label: label,
      variant: variant,
      id: id ?? this.id,
    );
  }

  TextNode changeToTextNode({
    required String text,
    String? style,
    String? align,
    String? id,
  }) {
    return TextNode.fromTrusted(
      text: text,
      style: style,
      align: align,
      id: id ?? this.id,
    );
  }

  CardNode changeToCardNode({
    String? title,
    String? description,
    required List<ShadNode> content,
    ShadNode? header,
    ShadNode? footer,
    String? id,
  }) {
    return CardNode.fromTrusted(
      title: title,
      description: description,
      content: content,
      header: header,
      footer: footer,
      id: id ?? this.id,
    );
  }

  CardHeaderNode changeToCardHeaderNode({
    String? title,
    String? description,
    String? id,
  }) {
    return CardHeaderNode.fromTrusted(
      title: title,
      description: description,
      id: id ?? this.id,
    );
  }

  CardFooterNode changeToCardFooterNode({
    required List<ShadNode> content,
    String? id,
  }) {
    return CardFooterNode.fromTrusted(content: content, id: id ?? this.id);
  }

  ProgressNode changeToProgressNode({
    required double value,
    bool? indeterminate,
    String? id,
  }) {
    return ProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      id: id ?? this.id,
    );
  }

  SeparatorNode changeToSeparatorNode({String? orientation, String? id}) {
    return SeparatorNode.fromTrusted(
      orientation: orientation,
      id: id ?? this.id,
    );
  }

  InputNode changeToInputNode({
    String? value,
    String? placeholder,
    String? label,
    String? helper,
    String? errorText,
    bool? enabled,
    bool? obscure,
    String? keyboard,
    ActionId? action,
    String? id,
  }) {
    return InputNode.fromTrusted(
      value: value ?? this.value,
      placeholder: placeholder,
      label: label,
      helper: helper,
      errorText: errorText,
      enabled: enabled,
      obscure: obscure,
      keyboard: keyboard,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  SelectNode changeToSelectNode({
    required List<SelectOptionNode> options,
    String? value,
    String? placeholder,
    String? label,
    bool? enabled,
    String? id,
  }) {
    return SelectNode.fromTrusted(
      options: options,
      value: value ?? this.value,
      placeholder: placeholder,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  SelectOptionNode changeToSelectOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return SelectOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  CheckboxNode changeToCheckboxNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return CheckboxNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  SwitchNode changeToSwitchNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return SwitchNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  RadioGroupNode changeToRadioGroupNode({
    required List<RadioOptionNode> options,
    String? value,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return RadioGroupNode.fromTrusted(
      options: options,
      value: value ?? this.value,
      enabled: enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  RadioOptionNode changeToRadioOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return RadioOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  FormItemNode changeToFormItemNode({
    required String label,
    required ShadNode field,
    String? helper,
    String? errorText,
    bool? required_,
    String? id,
  }) {
    return FormItemNode.fromTrusted(
      label: label,
      field: field,
      helper: helper,
      errorText: errorText,
      required_: required_,
      id: id ?? this.id,
    );
  }

  TabNode changeToTabNode({
    required String value,
    required String label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return TabNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  TabPaneNode changeToTabPaneNode({
    required String value,
    required List<ShadNode> content,
    String? id,
  }) {
    return TabPaneNode.fromTrusted(
      value: value,
      content: content,
      id: id ?? this.id,
    );
  }

  TooltipNode changeToTooltipNode({
    required String message,
    ShadNode? child,
    String? id,
  }) {
    return TooltipNode.fromTrusted(
      message: message,
      child: child,
      id: id ?? this.id,
    );
  }

  SheetNode changeToSheetNode({
    String? side,
    String? title,
    String? description,
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return SheetNode.fromTrusted(
      side: side,
      title: title,
      description: description,
      open: open,
      content: content,
      trigger: trigger,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  DialogNode changeToDialogNode({
    String? title,
    String? description,
    bool? open,
    required List<ButtonNode> actions,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return DialogNode.fromTrusted(
      title: title,
      description: description,
      open: open,
      actions: actions,
      content: content,
      trigger: trigger,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  PopoverNode changeToPopoverNode({
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return PopoverNode.fromTrusted(
      open: open,
      content: content,
      trigger: trigger,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  ToastNode changeToToastNode({
    required String title,
    String? description,
    String? variant,
    ActionId? action,
    String? id,
  }) {
    return ToastNode.fromTrusted(
      title: title,
      description: description,
      variant: variant,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  RowNode changeToRowNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return RowNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  ColumnNode changeToColumnNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return ColumnNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  StackNode changeToStackNode({
    required List<ShadNode> children,
    String? alignment,
    String? id,
  }) {
    return StackNode.fromTrusted(
      children: children,
      alignment: alignment,
      id: id ?? this.id,
    );
  }

  PaddingNode changeToPaddingNode({
    required PaddingSpec padding,
    ShadNode? child,
    String? id,
  }) {
    return PaddingNode.fromTrusted(
      padding: padding,
      child: child,
      id: id ?? this.id,
    );
  }

  ExpandedNode changeToExpandedNode({
    required ShadNode child,
    int? flex,
    String? id,
  }) {
    return ExpandedNode.fromTrusted(
      child: child,
      flex: flex,
      id: id ?? this.id,
    );
  }

  SizedBoxNode changeToSizedBoxNode({
    ShadNode? child,
    double? width,
    double? height,
    String? id,
  }) {
    return SizedBoxNode.fromTrusted(
      child: child,
      width: width,
      height: height,
      id: id ?? this.id,
    );
  }

  ListViewNode changeToListViewNode({
    required List<ShadNode> children,
    double? spacing,
    bool? shrinkWrap,
    bool? reverse,
    String? id,
  }) {
    return ListViewNode.fromTrusted(
      children: children,
      spacing: spacing,
      shrinkWrap: shrinkWrap,
      reverse: reverse,
      id: id ?? this.id,
    );
  }

  ImageNode changeToImageNode({
    required String src,
    String? fit,
    double? width,
    double? height,
    String? alt,
    String? id,
  }) {
    return ImageNode.fromTrusted(
      src: src,
      fit: fit,
      width: width,
      height: height,
      alt: alt,
      id: id ?? this.id,
    );
  }

  IconNode changeToIconNode({
    required String name,
    double? size,
    String? style,
    String? id,
  }) {
    return IconNode.fromTrusted(
      name: name,
      size: size,
      style: style,
      id: id ?? this.id,
    );
  }
}

extension TabNodeMorphing on TabNode {
  UnknownNode changeToUnknownNode({
    required String widgetType,
    required Map<String, dynamic> raw,
    String? id,
  }) {
    return UnknownNode.fromTrusted(
      widgetType: widgetType,
      raw: raw,
      id: id ?? this.id,
    );
  }

  ButtonNode changeToButtonNode({
    String? label,
    String? variant,
    String? size,
    ActionId? action,
    String? id,
  }) {
    return ButtonNode.fromTrusted(
      label: label ?? this.label,
      variant: variant,
      size: size,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  BadgeNode changeToBadgeNode({String? variant, String? id}) {
    return BadgeNode.fromTrusted(
      label: label,
      variant: variant,
      id: id ?? this.id,
    );
  }

  TextNode changeToTextNode({
    required String text,
    String? style,
    String? align,
    String? id,
  }) {
    return TextNode.fromTrusted(
      text: text,
      style: style,
      align: align,
      id: id ?? this.id,
    );
  }

  CardNode changeToCardNode({
    String? title,
    String? description,
    required List<ShadNode> content,
    ShadNode? header,
    ShadNode? footer,
    String? id,
  }) {
    return CardNode.fromTrusted(
      title: title,
      description: description,
      content: content,
      header: header,
      footer: footer,
      id: id ?? this.id,
    );
  }

  CardHeaderNode changeToCardHeaderNode({
    String? title,
    String? description,
    String? id,
  }) {
    return CardHeaderNode.fromTrusted(
      title: title,
      description: description,
      id: id ?? this.id,
    );
  }

  CardFooterNode changeToCardFooterNode({
    required List<ShadNode> content,
    String? id,
  }) {
    return CardFooterNode.fromTrusted(content: content, id: id ?? this.id);
  }

  ProgressNode changeToProgressNode({
    required double value,
    bool? indeterminate,
    String? id,
  }) {
    return ProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      id: id ?? this.id,
    );
  }

  SeparatorNode changeToSeparatorNode({String? orientation, String? id}) {
    return SeparatorNode.fromTrusted(
      orientation: orientation,
      id: id ?? this.id,
    );
  }

  InputNode changeToInputNode({
    String? value,
    String? placeholder,
    String? label,
    String? helper,
    String? errorText,
    bool? enabled,
    bool? obscure,
    String? keyboard,
    ActionId? action,
    String? id,
  }) {
    return InputNode.fromTrusted(
      value: value ?? this.value,
      placeholder: placeholder,
      label: label ?? this.label,
      helper: helper,
      errorText: errorText,
      enabled: enabled ?? this.enabled,
      obscure: obscure,
      keyboard: keyboard,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  SelectNode changeToSelectNode({
    required List<SelectOptionNode> options,
    String? value,
    String? placeholder,
    String? label,
    bool? enabled,
    String? id,
  }) {
    return SelectNode.fromTrusted(
      options: options,
      value: value ?? this.value,
      placeholder: placeholder,
      label: label ?? this.label,
      enabled: enabled ?? this.enabled,
      id: id ?? this.id,
    );
  }

  SelectOptionNode changeToSelectOptionNode({bool? enabled, String? id}) {
    return SelectOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled ?? this.enabled,
      id: id ?? this.id,
    );
  }

  CheckboxNode changeToCheckboxNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return CheckboxNode.fromTrusted(
      value: value,
      label: label ?? this.label,
      enabled: enabled ?? this.enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  SwitchNode changeToSwitchNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return SwitchNode.fromTrusted(
      value: value,
      label: label ?? this.label,
      enabled: enabled ?? this.enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  RadioGroupNode changeToRadioGroupNode({
    required List<RadioOptionNode> options,
    String? value,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return RadioGroupNode.fromTrusted(
      options: options,
      value: value ?? this.value,
      enabled: enabled ?? this.enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  RadioOptionNode changeToRadioOptionNode({bool? enabled, String? id}) {
    return RadioOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled ?? this.enabled,
      id: id ?? this.id,
    );
  }

  FormItemNode changeToFormItemNode({
    required ShadNode field,
    String? helper,
    String? errorText,
    bool? required_,
    String? id,
  }) {
    return FormItemNode.fromTrusted(
      label: label,
      field: field,
      helper: helper,
      errorText: errorText,
      required_: required_,
      id: id ?? this.id,
    );
  }

  TabsNode changeToTabsNode({
    required List<TabNode> tabs,
    required List<TabPaneNode> panes,
    String? value,
    ActionId? action,
    String? id,
  }) {
    return TabsNode.fromTrusted(
      tabs: tabs,
      panes: panes,
      value: value ?? this.value,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  TabPaneNode changeToTabPaneNode({
    required List<ShadNode> content,
    String? id,
  }) {
    return TabPaneNode.fromTrusted(
      value: value,
      content: content,
      id: id ?? this.id,
    );
  }

  TooltipNode changeToTooltipNode({
    required String message,
    ShadNode? child,
    String? id,
  }) {
    return TooltipNode.fromTrusted(
      message: message,
      child: child,
      id: id ?? this.id,
    );
  }

  SheetNode changeToSheetNode({
    String? side,
    String? title,
    String? description,
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return SheetNode.fromTrusted(
      side: side,
      title: title,
      description: description,
      open: open,
      content: content,
      trigger: trigger,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  DialogNode changeToDialogNode({
    String? title,
    String? description,
    bool? open,
    required List<ButtonNode> actions,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return DialogNode.fromTrusted(
      title: title,
      description: description,
      open: open,
      actions: actions,
      content: content,
      trigger: trigger,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  PopoverNode changeToPopoverNode({
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return PopoverNode.fromTrusted(
      open: open,
      content: content,
      trigger: trigger,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  ToastNode changeToToastNode({
    required String title,
    String? description,
    String? variant,
    ActionId? action,
    String? id,
  }) {
    return ToastNode.fromTrusted(
      title: title,
      description: description,
      variant: variant,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  RowNode changeToRowNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return RowNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  ColumnNode changeToColumnNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return ColumnNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  StackNode changeToStackNode({
    required List<ShadNode> children,
    String? alignment,
    String? id,
  }) {
    return StackNode.fromTrusted(
      children: children,
      alignment: alignment,
      id: id ?? this.id,
    );
  }

  PaddingNode changeToPaddingNode({
    required PaddingSpec padding,
    ShadNode? child,
    String? id,
  }) {
    return PaddingNode.fromTrusted(
      padding: padding,
      child: child,
      id: id ?? this.id,
    );
  }

  ExpandedNode changeToExpandedNode({
    required ShadNode child,
    int? flex,
    String? id,
  }) {
    return ExpandedNode.fromTrusted(
      child: child,
      flex: flex,
      id: id ?? this.id,
    );
  }

  SizedBoxNode changeToSizedBoxNode({
    ShadNode? child,
    double? width,
    double? height,
    String? id,
  }) {
    return SizedBoxNode.fromTrusted(
      child: child,
      width: width,
      height: height,
      id: id ?? this.id,
    );
  }

  ListViewNode changeToListViewNode({
    required List<ShadNode> children,
    double? spacing,
    bool? shrinkWrap,
    bool? reverse,
    String? id,
  }) {
    return ListViewNode.fromTrusted(
      children: children,
      spacing: spacing,
      shrinkWrap: shrinkWrap,
      reverse: reverse,
      id: id ?? this.id,
    );
  }

  ImageNode changeToImageNode({
    required String src,
    String? fit,
    double? width,
    double? height,
    String? alt,
    String? id,
  }) {
    return ImageNode.fromTrusted(
      src: src,
      fit: fit,
      width: width,
      height: height,
      alt: alt,
      id: id ?? this.id,
    );
  }

  IconNode changeToIconNode({
    required String name,
    double? size,
    String? style,
    String? id,
  }) {
    return IconNode.fromTrusted(
      name: name,
      size: size,
      style: style,
      id: id ?? this.id,
    );
  }
}

extension TabPaneNodeMorphing on TabPaneNode {
  UnknownNode changeToUnknownNode({
    required String widgetType,
    required Map<String, dynamic> raw,
    String? id,
  }) {
    return UnknownNode.fromTrusted(
      widgetType: widgetType,
      raw: raw,
      id: id ?? this.id,
    );
  }

  ButtonNode changeToButtonNode({
    String? label,
    String? variant,
    String? size,
    ActionId? action,
    String? id,
  }) {
    return ButtonNode.fromTrusted(
      label: label,
      variant: variant,
      size: size,
      action: action,
      id: id ?? this.id,
    );
  }

  BadgeNode changeToBadgeNode({
    required String label,
    String? variant,
    String? id,
  }) {
    return BadgeNode.fromTrusted(
      label: label,
      variant: variant,
      id: id ?? this.id,
    );
  }

  TextNode changeToTextNode({
    required String text,
    String? style,
    String? align,
    String? id,
  }) {
    return TextNode.fromTrusted(
      text: text,
      style: style,
      align: align,
      id: id ?? this.id,
    );
  }

  CardNode changeToCardNode({
    String? title,
    String? description,
    ShadNode? header,
    ShadNode? footer,
    String? id,
  }) {
    return CardNode.fromTrusted(
      title: title,
      description: description,
      content: content,
      header: header,
      footer: footer,
      id: id ?? this.id,
    );
  }

  CardHeaderNode changeToCardHeaderNode({
    String? title,
    String? description,
    String? id,
  }) {
    return CardHeaderNode.fromTrusted(
      title: title,
      description: description,
      id: id ?? this.id,
    );
  }

  CardFooterNode changeToCardFooterNode({String? id}) {
    return CardFooterNode.fromTrusted(content: content, id: id ?? this.id);
  }

  ProgressNode changeToProgressNode({
    required double value,
    bool? indeterminate,
    String? id,
  }) {
    return ProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      id: id ?? this.id,
    );
  }

  SeparatorNode changeToSeparatorNode({String? orientation, String? id}) {
    return SeparatorNode.fromTrusted(
      orientation: orientation,
      id: id ?? this.id,
    );
  }

  InputNode changeToInputNode({
    String? value,
    String? placeholder,
    String? label,
    String? helper,
    String? errorText,
    bool? enabled,
    bool? obscure,
    String? keyboard,
    ActionId? action,
    String? id,
  }) {
    return InputNode.fromTrusted(
      value: value ?? this.value,
      placeholder: placeholder,
      label: label,
      helper: helper,
      errorText: errorText,
      enabled: enabled,
      obscure: obscure,
      keyboard: keyboard,
      action: action,
      id: id ?? this.id,
    );
  }

  SelectNode changeToSelectNode({
    required List<SelectOptionNode> options,
    String? value,
    String? placeholder,
    String? label,
    bool? enabled,
    String? id,
  }) {
    return SelectNode.fromTrusted(
      options: options,
      value: value ?? this.value,
      placeholder: placeholder,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  SelectOptionNode changeToSelectOptionNode({
    required String label,
    bool? enabled,
    String? id,
  }) {
    return SelectOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  CheckboxNode changeToCheckboxNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return CheckboxNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  SwitchNode changeToSwitchNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return SwitchNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioGroupNode changeToRadioGroupNode({
    required List<RadioOptionNode> options,
    String? value,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return RadioGroupNode.fromTrusted(
      options: options,
      value: value ?? this.value,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioOptionNode changeToRadioOptionNode({
    required String label,
    bool? enabled,
    String? id,
  }) {
    return RadioOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  FormItemNode changeToFormItemNode({
    required String label,
    required ShadNode field,
    String? helper,
    String? errorText,
    bool? required_,
    String? id,
  }) {
    return FormItemNode.fromTrusted(
      label: label,
      field: field,
      helper: helper,
      errorText: errorText,
      required_: required_,
      id: id ?? this.id,
    );
  }

  TabsNode changeToTabsNode({
    required List<TabNode> tabs,
    required List<TabPaneNode> panes,
    String? value,
    ActionId? action,
    String? id,
  }) {
    return TabsNode.fromTrusted(
      tabs: tabs,
      panes: panes,
      value: value ?? this.value,
      action: action,
      id: id ?? this.id,
    );
  }

  TabNode changeToTabNode({
    required String label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return TabNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  TooltipNode changeToTooltipNode({
    required String message,
    ShadNode? child,
    String? id,
  }) {
    return TooltipNode.fromTrusted(
      message: message,
      child: child,
      id: id ?? this.id,
    );
  }

  SheetNode changeToSheetNode({
    String? side,
    String? title,
    String? description,
    bool? open,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return SheetNode.fromTrusted(
      side: side,
      title: title,
      description: description,
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  DialogNode changeToDialogNode({
    String? title,
    String? description,
    bool? open,
    required List<ButtonNode> actions,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return DialogNode.fromTrusted(
      title: title,
      description: description,
      open: open,
      actions: actions,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  PopoverNode changeToPopoverNode({
    bool? open,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return PopoverNode.fromTrusted(
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  ToastNode changeToToastNode({
    required String title,
    String? description,
    String? variant,
    ActionId? action,
    String? id,
  }) {
    return ToastNode.fromTrusted(
      title: title,
      description: description,
      variant: variant,
      action: action,
      id: id ?? this.id,
    );
  }

  RowNode changeToRowNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return RowNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  ColumnNode changeToColumnNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return ColumnNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  StackNode changeToStackNode({
    required List<ShadNode> children,
    String? alignment,
    String? id,
  }) {
    return StackNode.fromTrusted(
      children: children,
      alignment: alignment,
      id: id ?? this.id,
    );
  }

  PaddingNode changeToPaddingNode({
    required PaddingSpec padding,
    ShadNode? child,
    String? id,
  }) {
    return PaddingNode.fromTrusted(
      padding: padding,
      child: child,
      id: id ?? this.id,
    );
  }

  ExpandedNode changeToExpandedNode({
    required ShadNode child,
    int? flex,
    String? id,
  }) {
    return ExpandedNode.fromTrusted(
      child: child,
      flex: flex,
      id: id ?? this.id,
    );
  }

  SizedBoxNode changeToSizedBoxNode({
    ShadNode? child,
    double? width,
    double? height,
    String? id,
  }) {
    return SizedBoxNode.fromTrusted(
      child: child,
      width: width,
      height: height,
      id: id ?? this.id,
    );
  }

  ListViewNode changeToListViewNode({
    required List<ShadNode> children,
    double? spacing,
    bool? shrinkWrap,
    bool? reverse,
    String? id,
  }) {
    return ListViewNode.fromTrusted(
      children: children,
      spacing: spacing,
      shrinkWrap: shrinkWrap,
      reverse: reverse,
      id: id ?? this.id,
    );
  }

  ImageNode changeToImageNode({
    required String src,
    String? fit,
    double? width,
    double? height,
    String? alt,
    String? id,
  }) {
    return ImageNode.fromTrusted(
      src: src,
      fit: fit,
      width: width,
      height: height,
      alt: alt,
      id: id ?? this.id,
    );
  }

  IconNode changeToIconNode({
    required String name,
    double? size,
    String? style,
    String? id,
  }) {
    return IconNode.fromTrusted(
      name: name,
      size: size,
      style: style,
      id: id ?? this.id,
    );
  }
}

extension TooltipNodeMorphing on TooltipNode {
  UnknownNode changeToUnknownNode({
    required String widgetType,
    required Map<String, dynamic> raw,
    String? id,
  }) {
    return UnknownNode.fromTrusted(
      widgetType: widgetType,
      raw: raw,
      id: id ?? this.id,
    );
  }

  ButtonNode changeToButtonNode({
    String? label,
    String? variant,
    String? size,
    ActionId? action,
    String? id,
  }) {
    return ButtonNode.fromTrusted(
      label: label,
      variant: variant,
      size: size,
      action: action,
      id: id ?? this.id,
    );
  }

  BadgeNode changeToBadgeNode({
    required String label,
    String? variant,
    String? id,
  }) {
    return BadgeNode.fromTrusted(
      label: label,
      variant: variant,
      id: id ?? this.id,
    );
  }

  TextNode changeToTextNode({
    required String text,
    String? style,
    String? align,
    String? id,
  }) {
    return TextNode.fromTrusted(
      text: text,
      style: style,
      align: align,
      id: id ?? this.id,
    );
  }

  CardNode changeToCardNode({
    String? title,
    String? description,
    required List<ShadNode> content,
    ShadNode? header,
    ShadNode? footer,
    String? id,
  }) {
    return CardNode.fromTrusted(
      title: title,
      description: description,
      content: content,
      header: header,
      footer: footer,
      id: id ?? this.id,
    );
  }

  CardHeaderNode changeToCardHeaderNode({
    String? title,
    String? description,
    String? id,
  }) {
    return CardHeaderNode.fromTrusted(
      title: title,
      description: description,
      id: id ?? this.id,
    );
  }

  CardFooterNode changeToCardFooterNode({
    required List<ShadNode> content,
    String? id,
  }) {
    return CardFooterNode.fromTrusted(content: content, id: id ?? this.id);
  }

  ProgressNode changeToProgressNode({
    required double value,
    bool? indeterminate,
    String? id,
  }) {
    return ProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      id: id ?? this.id,
    );
  }

  SeparatorNode changeToSeparatorNode({String? orientation, String? id}) {
    return SeparatorNode.fromTrusted(
      orientation: orientation,
      id: id ?? this.id,
    );
  }

  InputNode changeToInputNode({
    String? value,
    String? placeholder,
    String? label,
    String? helper,
    String? errorText,
    bool? enabled,
    bool? obscure,
    String? keyboard,
    ActionId? action,
    String? id,
  }) {
    return InputNode.fromTrusted(
      value: value,
      placeholder: placeholder,
      label: label,
      helper: helper,
      errorText: errorText,
      enabled: enabled,
      obscure: obscure,
      keyboard: keyboard,
      action: action,
      id: id ?? this.id,
    );
  }

  SelectNode changeToSelectNode({
    required List<SelectOptionNode> options,
    String? value,
    String? placeholder,
    String? label,
    bool? enabled,
    String? id,
  }) {
    return SelectNode.fromTrusted(
      options: options,
      value: value,
      placeholder: placeholder,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  SelectOptionNode changeToSelectOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return SelectOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  CheckboxNode changeToCheckboxNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return CheckboxNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  SwitchNode changeToSwitchNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return SwitchNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioGroupNode changeToRadioGroupNode({
    required List<RadioOptionNode> options,
    String? value,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return RadioGroupNode.fromTrusted(
      options: options,
      value: value,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioOptionNode changeToRadioOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return RadioOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  FormItemNode changeToFormItemNode({
    required String label,
    required ShadNode field,
    String? helper,
    String? errorText,
    bool? required_,
    String? id,
  }) {
    return FormItemNode.fromTrusted(
      label: label,
      field: field,
      helper: helper,
      errorText: errorText,
      required_: required_,
      id: id ?? this.id,
    );
  }

  TabsNode changeToTabsNode({
    required List<TabNode> tabs,
    required List<TabPaneNode> panes,
    String? value,
    ActionId? action,
    String? id,
  }) {
    return TabsNode.fromTrusted(
      tabs: tabs,
      panes: panes,
      value: value,
      action: action,
      id: id ?? this.id,
    );
  }

  TabNode changeToTabNode({
    required String value,
    required String label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return TabNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  TabPaneNode changeToTabPaneNode({
    required String value,
    required List<ShadNode> content,
    String? id,
  }) {
    return TabPaneNode.fromTrusted(
      value: value,
      content: content,
      id: id ?? this.id,
    );
  }

  SheetNode changeToSheetNode({
    String? side,
    String? title,
    String? description,
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return SheetNode.fromTrusted(
      side: side,
      title: title,
      description: description,
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  DialogNode changeToDialogNode({
    String? title,
    String? description,
    bool? open,
    required List<ButtonNode> actions,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return DialogNode.fromTrusted(
      title: title,
      description: description,
      open: open,
      actions: actions,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  PopoverNode changeToPopoverNode({
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return PopoverNode.fromTrusted(
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  ToastNode changeToToastNode({
    required String title,
    String? description,
    String? variant,
    ActionId? action,
    String? id,
  }) {
    return ToastNode.fromTrusted(
      title: title,
      description: description,
      variant: variant,
      action: action,
      id: id ?? this.id,
    );
  }

  RowNode changeToRowNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return RowNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  ColumnNode changeToColumnNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return ColumnNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  StackNode changeToStackNode({
    required List<ShadNode> children,
    String? alignment,
    String? id,
  }) {
    return StackNode.fromTrusted(
      children: children,
      alignment: alignment,
      id: id ?? this.id,
    );
  }

  PaddingNode changeToPaddingNode({
    required PaddingSpec padding,
    ShadNode? child,
    String? id,
  }) {
    return PaddingNode.fromTrusted(
      padding: padding,
      child: child ?? this.child,
      id: id ?? this.id,
    );
  }

  ExpandedNode changeToExpandedNode({
    required ShadNode child,
    int? flex,
    String? id,
  }) {
    return ExpandedNode.fromTrusted(
      child: child,
      flex: flex,
      id: id ?? this.id,
    );
  }

  SizedBoxNode changeToSizedBoxNode({
    ShadNode? child,
    double? width,
    double? height,
    String? id,
  }) {
    return SizedBoxNode.fromTrusted(
      child: child ?? this.child,
      width: width,
      height: height,
      id: id ?? this.id,
    );
  }

  ListViewNode changeToListViewNode({
    required List<ShadNode> children,
    double? spacing,
    bool? shrinkWrap,
    bool? reverse,
    String? id,
  }) {
    return ListViewNode.fromTrusted(
      children: children,
      spacing: spacing,
      shrinkWrap: shrinkWrap,
      reverse: reverse,
      id: id ?? this.id,
    );
  }

  ImageNode changeToImageNode({
    required String src,
    String? fit,
    double? width,
    double? height,
    String? alt,
    String? id,
  }) {
    return ImageNode.fromTrusted(
      src: src,
      fit: fit,
      width: width,
      height: height,
      alt: alt,
      id: id ?? this.id,
    );
  }

  IconNode changeToIconNode({
    required String name,
    double? size,
    String? style,
    String? id,
  }) {
    return IconNode.fromTrusted(
      name: name,
      size: size,
      style: style,
      id: id ?? this.id,
    );
  }
}

extension SheetNodeMorphing on SheetNode {
  UnknownNode changeToUnknownNode({
    required String widgetType,
    required Map<String, dynamic> raw,
    String? id,
  }) {
    return UnknownNode.fromTrusted(
      widgetType: widgetType,
      raw: raw,
      id: id ?? this.id,
    );
  }

  ButtonNode changeToButtonNode({
    String? label,
    String? variant,
    String? size,
    ActionId? action,
    String? id,
  }) {
    return ButtonNode.fromTrusted(
      label: label,
      variant: variant,
      size: size,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  BadgeNode changeToBadgeNode({
    required String label,
    String? variant,
    String? id,
  }) {
    return BadgeNode.fromTrusted(
      label: label,
      variant: variant,
      id: id ?? this.id,
    );
  }

  TextNode changeToTextNode({
    required String text,
    String? style,
    String? align,
    String? id,
  }) {
    return TextNode.fromTrusted(
      text: text,
      style: style,
      align: align,
      id: id ?? this.id,
    );
  }

  CardNode changeToCardNode({
    String? title,
    String? description,
    ShadNode? header,
    ShadNode? footer,
    String? id,
  }) {
    return CardNode.fromTrusted(
      title: title ?? this.title,
      description: description ?? this.description,
      content: content,
      header: header,
      footer: footer,
      id: id ?? this.id,
    );
  }

  CardHeaderNode changeToCardHeaderNode({
    String? title,
    String? description,
    String? id,
  }) {
    return CardHeaderNode.fromTrusted(
      title: title ?? this.title,
      description: description ?? this.description,
      id: id ?? this.id,
    );
  }

  CardFooterNode changeToCardFooterNode({String? id}) {
    return CardFooterNode.fromTrusted(content: content, id: id ?? this.id);
  }

  ProgressNode changeToProgressNode({
    required double value,
    bool? indeterminate,
    String? id,
  }) {
    return ProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      id: id ?? this.id,
    );
  }

  SeparatorNode changeToSeparatorNode({String? orientation, String? id}) {
    return SeparatorNode.fromTrusted(
      orientation: orientation,
      id: id ?? this.id,
    );
  }

  InputNode changeToInputNode({
    String? value,
    String? placeholder,
    String? label,
    String? helper,
    String? errorText,
    bool? enabled,
    bool? obscure,
    String? keyboard,
    ActionId? action,
    String? id,
  }) {
    return InputNode.fromTrusted(
      value: value,
      placeholder: placeholder,
      label: label,
      helper: helper,
      errorText: errorText,
      enabled: enabled,
      obscure: obscure,
      keyboard: keyboard,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  SelectNode changeToSelectNode({
    required List<SelectOptionNode> options,
    String? value,
    String? placeholder,
    String? label,
    bool? enabled,
    String? id,
  }) {
    return SelectNode.fromTrusted(
      options: options,
      value: value,
      placeholder: placeholder,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  SelectOptionNode changeToSelectOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return SelectOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  CheckboxNode changeToCheckboxNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return CheckboxNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  SwitchNode changeToSwitchNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return SwitchNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  RadioGroupNode changeToRadioGroupNode({
    required List<RadioOptionNode> options,
    String? value,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return RadioGroupNode.fromTrusted(
      options: options,
      value: value,
      enabled: enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  RadioOptionNode changeToRadioOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return RadioOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  FormItemNode changeToFormItemNode({
    required String label,
    required ShadNode field,
    String? helper,
    String? errorText,
    bool? required_,
    String? id,
  }) {
    return FormItemNode.fromTrusted(
      label: label,
      field: field,
      helper: helper,
      errorText: errorText,
      required_: required_,
      id: id ?? this.id,
    );
  }

  TabsNode changeToTabsNode({
    required List<TabNode> tabs,
    required List<TabPaneNode> panes,
    String? value,
    ActionId? action,
    String? id,
  }) {
    return TabsNode.fromTrusted(
      tabs: tabs,
      panes: panes,
      value: value,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  TabNode changeToTabNode({
    required String value,
    required String label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return TabNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  TabPaneNode changeToTabPaneNode({required String value, String? id}) {
    return TabPaneNode.fromTrusted(
      value: value,
      content: content,
      id: id ?? this.id,
    );
  }

  TooltipNode changeToTooltipNode({
    required String message,
    ShadNode? child,
    String? id,
  }) {
    return TooltipNode.fromTrusted(
      message: message,
      child: child,
      id: id ?? this.id,
    );
  }

  DialogNode changeToDialogNode({
    String? title,
    String? description,
    bool? open,
    required List<ButtonNode> actions,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return DialogNode.fromTrusted(
      title: title ?? this.title,
      description: description ?? this.description,
      open: open ?? this.open,
      actions: actions,
      content: content,
      trigger: trigger ?? this.trigger,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  PopoverNode changeToPopoverNode({
    bool? open,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return PopoverNode.fromTrusted(
      open: open ?? this.open,
      content: content,
      trigger: trigger ?? this.trigger,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  ToastNode changeToToastNode({
    required String title,
    String? description,
    String? variant,
    ActionId? action,
    String? id,
  }) {
    return ToastNode.fromTrusted(
      title: title,
      description: description ?? this.description,
      variant: variant,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  RowNode changeToRowNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return RowNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  ColumnNode changeToColumnNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return ColumnNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  StackNode changeToStackNode({
    required List<ShadNode> children,
    String? alignment,
    String? id,
  }) {
    return StackNode.fromTrusted(
      children: children,
      alignment: alignment,
      id: id ?? this.id,
    );
  }

  PaddingNode changeToPaddingNode({
    required PaddingSpec padding,
    ShadNode? child,
    String? id,
  }) {
    return PaddingNode.fromTrusted(
      padding: padding,
      child: child,
      id: id ?? this.id,
    );
  }

  ExpandedNode changeToExpandedNode({
    required ShadNode child,
    int? flex,
    String? id,
  }) {
    return ExpandedNode.fromTrusted(
      child: child,
      flex: flex,
      id: id ?? this.id,
    );
  }

  SizedBoxNode changeToSizedBoxNode({
    ShadNode? child,
    double? width,
    double? height,
    String? id,
  }) {
    return SizedBoxNode.fromTrusted(
      child: child,
      width: width,
      height: height,
      id: id ?? this.id,
    );
  }

  ListViewNode changeToListViewNode({
    required List<ShadNode> children,
    double? spacing,
    bool? shrinkWrap,
    bool? reverse,
    String? id,
  }) {
    return ListViewNode.fromTrusted(
      children: children,
      spacing: spacing,
      shrinkWrap: shrinkWrap,
      reverse: reverse,
      id: id ?? this.id,
    );
  }

  ImageNode changeToImageNode({
    required String src,
    String? fit,
    double? width,
    double? height,
    String? alt,
    String? id,
  }) {
    return ImageNode.fromTrusted(
      src: src,
      fit: fit,
      width: width,
      height: height,
      alt: alt,
      id: id ?? this.id,
    );
  }

  IconNode changeToIconNode({
    required String name,
    double? size,
    String? style,
    String? id,
  }) {
    return IconNode.fromTrusted(
      name: name,
      size: size,
      style: style,
      id: id ?? this.id,
    );
  }
}

extension DialogNodeMorphing on DialogNode {
  UnknownNode changeToUnknownNode({
    required String widgetType,
    required Map<String, dynamic> raw,
    String? id,
  }) {
    return UnknownNode.fromTrusted(
      widgetType: widgetType,
      raw: raw,
      id: id ?? this.id,
    );
  }

  ButtonNode changeToButtonNode({
    String? label,
    String? variant,
    String? size,
    ActionId? action,
    String? id,
  }) {
    return ButtonNode.fromTrusted(
      label: label,
      variant: variant,
      size: size,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  BadgeNode changeToBadgeNode({
    required String label,
    String? variant,
    String? id,
  }) {
    return BadgeNode.fromTrusted(
      label: label,
      variant: variant,
      id: id ?? this.id,
    );
  }

  TextNode changeToTextNode({
    required String text,
    String? style,
    String? align,
    String? id,
  }) {
    return TextNode.fromTrusted(
      text: text,
      style: style,
      align: align,
      id: id ?? this.id,
    );
  }

  CardNode changeToCardNode({
    String? title,
    String? description,
    ShadNode? header,
    ShadNode? footer,
    String? id,
  }) {
    return CardNode.fromTrusted(
      title: title ?? this.title,
      description: description ?? this.description,
      content: content,
      header: header,
      footer: footer,
      id: id ?? this.id,
    );
  }

  CardHeaderNode changeToCardHeaderNode({
    String? title,
    String? description,
    String? id,
  }) {
    return CardHeaderNode.fromTrusted(
      title: title ?? this.title,
      description: description ?? this.description,
      id: id ?? this.id,
    );
  }

  CardFooterNode changeToCardFooterNode({String? id}) {
    return CardFooterNode.fromTrusted(content: content, id: id ?? this.id);
  }

  ProgressNode changeToProgressNode({
    required double value,
    bool? indeterminate,
    String? id,
  }) {
    return ProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      id: id ?? this.id,
    );
  }

  SeparatorNode changeToSeparatorNode({String? orientation, String? id}) {
    return SeparatorNode.fromTrusted(
      orientation: orientation,
      id: id ?? this.id,
    );
  }

  InputNode changeToInputNode({
    String? value,
    String? placeholder,
    String? label,
    String? helper,
    String? errorText,
    bool? enabled,
    bool? obscure,
    String? keyboard,
    ActionId? action,
    String? id,
  }) {
    return InputNode.fromTrusted(
      value: value,
      placeholder: placeholder,
      label: label,
      helper: helper,
      errorText: errorText,
      enabled: enabled,
      obscure: obscure,
      keyboard: keyboard,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  SelectNode changeToSelectNode({
    required List<SelectOptionNode> options,
    String? value,
    String? placeholder,
    String? label,
    bool? enabled,
    String? id,
  }) {
    return SelectNode.fromTrusted(
      options: options,
      value: value,
      placeholder: placeholder,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  SelectOptionNode changeToSelectOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return SelectOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  CheckboxNode changeToCheckboxNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return CheckboxNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  SwitchNode changeToSwitchNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return SwitchNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  RadioGroupNode changeToRadioGroupNode({
    required List<RadioOptionNode> options,
    String? value,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return RadioGroupNode.fromTrusted(
      options: options,
      value: value,
      enabled: enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  RadioOptionNode changeToRadioOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return RadioOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  FormItemNode changeToFormItemNode({
    required String label,
    required ShadNode field,
    String? helper,
    String? errorText,
    bool? required_,
    String? id,
  }) {
    return FormItemNode.fromTrusted(
      label: label,
      field: field,
      helper: helper,
      errorText: errorText,
      required_: required_,
      id: id ?? this.id,
    );
  }

  TabsNode changeToTabsNode({
    required List<TabNode> tabs,
    required List<TabPaneNode> panes,
    String? value,
    ActionId? action,
    String? id,
  }) {
    return TabsNode.fromTrusted(
      tabs: tabs,
      panes: panes,
      value: value,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  TabNode changeToTabNode({
    required String value,
    required String label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return TabNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  TabPaneNode changeToTabPaneNode({required String value, String? id}) {
    return TabPaneNode.fromTrusted(
      value: value,
      content: content,
      id: id ?? this.id,
    );
  }

  TooltipNode changeToTooltipNode({
    required String message,
    ShadNode? child,
    String? id,
  }) {
    return TooltipNode.fromTrusted(
      message: message,
      child: child,
      id: id ?? this.id,
    );
  }

  SheetNode changeToSheetNode({
    String? side,
    String? title,
    String? description,
    bool? open,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return SheetNode.fromTrusted(
      side: side,
      title: title ?? this.title,
      description: description ?? this.description,
      open: open ?? this.open,
      content: content,
      trigger: trigger ?? this.trigger,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  PopoverNode changeToPopoverNode({
    bool? open,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return PopoverNode.fromTrusted(
      open: open ?? this.open,
      content: content,
      trigger: trigger ?? this.trigger,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  ToastNode changeToToastNode({
    required String title,
    String? description,
    String? variant,
    ActionId? action,
    String? id,
  }) {
    return ToastNode.fromTrusted(
      title: title,
      description: description ?? this.description,
      variant: variant,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  RowNode changeToRowNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return RowNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  ColumnNode changeToColumnNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return ColumnNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  StackNode changeToStackNode({
    required List<ShadNode> children,
    String? alignment,
    String? id,
  }) {
    return StackNode.fromTrusted(
      children: children,
      alignment: alignment,
      id: id ?? this.id,
    );
  }

  PaddingNode changeToPaddingNode({
    required PaddingSpec padding,
    ShadNode? child,
    String? id,
  }) {
    return PaddingNode.fromTrusted(
      padding: padding,
      child: child,
      id: id ?? this.id,
    );
  }

  ExpandedNode changeToExpandedNode({
    required ShadNode child,
    int? flex,
    String? id,
  }) {
    return ExpandedNode.fromTrusted(
      child: child,
      flex: flex,
      id: id ?? this.id,
    );
  }

  SizedBoxNode changeToSizedBoxNode({
    ShadNode? child,
    double? width,
    double? height,
    String? id,
  }) {
    return SizedBoxNode.fromTrusted(
      child: child,
      width: width,
      height: height,
      id: id ?? this.id,
    );
  }

  ListViewNode changeToListViewNode({
    required List<ShadNode> children,
    double? spacing,
    bool? shrinkWrap,
    bool? reverse,
    String? id,
  }) {
    return ListViewNode.fromTrusted(
      children: children,
      spacing: spacing,
      shrinkWrap: shrinkWrap,
      reverse: reverse,
      id: id ?? this.id,
    );
  }

  ImageNode changeToImageNode({
    required String src,
    String? fit,
    double? width,
    double? height,
    String? alt,
    String? id,
  }) {
    return ImageNode.fromTrusted(
      src: src,
      fit: fit,
      width: width,
      height: height,
      alt: alt,
      id: id ?? this.id,
    );
  }

  IconNode changeToIconNode({
    required String name,
    double? size,
    String? style,
    String? id,
  }) {
    return IconNode.fromTrusted(
      name: name,
      size: size,
      style: style,
      id: id ?? this.id,
    );
  }
}

extension PopoverNodeMorphing on PopoverNode {
  UnknownNode changeToUnknownNode({
    required String widgetType,
    required Map<String, dynamic> raw,
    String? id,
  }) {
    return UnknownNode.fromTrusted(
      widgetType: widgetType,
      raw: raw,
      id: id ?? this.id,
    );
  }

  ButtonNode changeToButtonNode({
    String? label,
    String? variant,
    String? size,
    ActionId? action,
    String? id,
  }) {
    return ButtonNode.fromTrusted(
      label: label,
      variant: variant,
      size: size,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  BadgeNode changeToBadgeNode({
    required String label,
    String? variant,
    String? id,
  }) {
    return BadgeNode.fromTrusted(
      label: label,
      variant: variant,
      id: id ?? this.id,
    );
  }

  TextNode changeToTextNode({
    required String text,
    String? style,
    String? align,
    String? id,
  }) {
    return TextNode.fromTrusted(
      text: text,
      style: style,
      align: align,
      id: id ?? this.id,
    );
  }

  CardNode changeToCardNode({
    String? title,
    String? description,
    ShadNode? header,
    ShadNode? footer,
    String? id,
  }) {
    return CardNode.fromTrusted(
      title: title,
      description: description,
      content: content,
      header: header,
      footer: footer,
      id: id ?? this.id,
    );
  }

  CardHeaderNode changeToCardHeaderNode({
    String? title,
    String? description,
    String? id,
  }) {
    return CardHeaderNode.fromTrusted(
      title: title,
      description: description,
      id: id ?? this.id,
    );
  }

  CardFooterNode changeToCardFooterNode({String? id}) {
    return CardFooterNode.fromTrusted(content: content, id: id ?? this.id);
  }

  ProgressNode changeToProgressNode({
    required double value,
    bool? indeterminate,
    String? id,
  }) {
    return ProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      id: id ?? this.id,
    );
  }

  SeparatorNode changeToSeparatorNode({String? orientation, String? id}) {
    return SeparatorNode.fromTrusted(
      orientation: orientation,
      id: id ?? this.id,
    );
  }

  InputNode changeToInputNode({
    String? value,
    String? placeholder,
    String? label,
    String? helper,
    String? errorText,
    bool? enabled,
    bool? obscure,
    String? keyboard,
    ActionId? action,
    String? id,
  }) {
    return InputNode.fromTrusted(
      value: value,
      placeholder: placeholder,
      label: label,
      helper: helper,
      errorText: errorText,
      enabled: enabled,
      obscure: obscure,
      keyboard: keyboard,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  SelectNode changeToSelectNode({
    required List<SelectOptionNode> options,
    String? value,
    String? placeholder,
    String? label,
    bool? enabled,
    String? id,
  }) {
    return SelectNode.fromTrusted(
      options: options,
      value: value,
      placeholder: placeholder,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  SelectOptionNode changeToSelectOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return SelectOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  CheckboxNode changeToCheckboxNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return CheckboxNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  SwitchNode changeToSwitchNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return SwitchNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  RadioGroupNode changeToRadioGroupNode({
    required List<RadioOptionNode> options,
    String? value,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return RadioGroupNode.fromTrusted(
      options: options,
      value: value,
      enabled: enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  RadioOptionNode changeToRadioOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return RadioOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  FormItemNode changeToFormItemNode({
    required String label,
    required ShadNode field,
    String? helper,
    String? errorText,
    bool? required_,
    String? id,
  }) {
    return FormItemNode.fromTrusted(
      label: label,
      field: field,
      helper: helper,
      errorText: errorText,
      required_: required_,
      id: id ?? this.id,
    );
  }

  TabsNode changeToTabsNode({
    required List<TabNode> tabs,
    required List<TabPaneNode> panes,
    String? value,
    ActionId? action,
    String? id,
  }) {
    return TabsNode.fromTrusted(
      tabs: tabs,
      panes: panes,
      value: value,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  TabNode changeToTabNode({
    required String value,
    required String label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return TabNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  TabPaneNode changeToTabPaneNode({required String value, String? id}) {
    return TabPaneNode.fromTrusted(
      value: value,
      content: content,
      id: id ?? this.id,
    );
  }

  TooltipNode changeToTooltipNode({
    required String message,
    ShadNode? child,
    String? id,
  }) {
    return TooltipNode.fromTrusted(
      message: message,
      child: child,
      id: id ?? this.id,
    );
  }

  SheetNode changeToSheetNode({
    String? side,
    String? title,
    String? description,
    bool? open,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return SheetNode.fromTrusted(
      side: side,
      title: title,
      description: description,
      open: open ?? this.open,
      content: content,
      trigger: trigger ?? this.trigger,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  DialogNode changeToDialogNode({
    String? title,
    String? description,
    bool? open,
    required List<ButtonNode> actions,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return DialogNode.fromTrusted(
      title: title,
      description: description,
      open: open ?? this.open,
      actions: actions,
      content: content,
      trigger: trigger ?? this.trigger,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  ToastNode changeToToastNode({
    required String title,
    String? description,
    String? variant,
    ActionId? action,
    String? id,
  }) {
    return ToastNode.fromTrusted(
      title: title,
      description: description,
      variant: variant,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  RowNode changeToRowNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return RowNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  ColumnNode changeToColumnNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return ColumnNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  StackNode changeToStackNode({
    required List<ShadNode> children,
    String? alignment,
    String? id,
  }) {
    return StackNode.fromTrusted(
      children: children,
      alignment: alignment,
      id: id ?? this.id,
    );
  }

  PaddingNode changeToPaddingNode({
    required PaddingSpec padding,
    ShadNode? child,
    String? id,
  }) {
    return PaddingNode.fromTrusted(
      padding: padding,
      child: child,
      id: id ?? this.id,
    );
  }

  ExpandedNode changeToExpandedNode({
    required ShadNode child,
    int? flex,
    String? id,
  }) {
    return ExpandedNode.fromTrusted(
      child: child,
      flex: flex,
      id: id ?? this.id,
    );
  }

  SizedBoxNode changeToSizedBoxNode({
    ShadNode? child,
    double? width,
    double? height,
    String? id,
  }) {
    return SizedBoxNode.fromTrusted(
      child: child,
      width: width,
      height: height,
      id: id ?? this.id,
    );
  }

  ListViewNode changeToListViewNode({
    required List<ShadNode> children,
    double? spacing,
    bool? shrinkWrap,
    bool? reverse,
    String? id,
  }) {
    return ListViewNode.fromTrusted(
      children: children,
      spacing: spacing,
      shrinkWrap: shrinkWrap,
      reverse: reverse,
      id: id ?? this.id,
    );
  }

  ImageNode changeToImageNode({
    required String src,
    String? fit,
    double? width,
    double? height,
    String? alt,
    String? id,
  }) {
    return ImageNode.fromTrusted(
      src: src,
      fit: fit,
      width: width,
      height: height,
      alt: alt,
      id: id ?? this.id,
    );
  }

  IconNode changeToIconNode({
    required String name,
    double? size,
    String? style,
    String? id,
  }) {
    return IconNode.fromTrusted(
      name: name,
      size: size,
      style: style,
      id: id ?? this.id,
    );
  }
}

extension ToastNodeMorphing on ToastNode {
  UnknownNode changeToUnknownNode({
    required String widgetType,
    required Map<String, dynamic> raw,
    String? id,
  }) {
    return UnknownNode.fromTrusted(
      widgetType: widgetType,
      raw: raw,
      id: id ?? this.id,
    );
  }

  ButtonNode changeToButtonNode({
    String? label,
    String? variant,
    String? size,
    ActionId? action,
    String? id,
  }) {
    return ButtonNode.fromTrusted(
      label: label,
      variant: variant ?? this.variant,
      size: size,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  BadgeNode changeToBadgeNode({
    required String label,
    String? variant,
    String? id,
  }) {
    return BadgeNode.fromTrusted(
      label: label,
      variant: variant ?? this.variant,
      id: id ?? this.id,
    );
  }

  TextNode changeToTextNode({
    required String text,
    String? style,
    String? align,
    String? id,
  }) {
    return TextNode.fromTrusted(
      text: text,
      style: style,
      align: align,
      id: id ?? this.id,
    );
  }

  CardNode changeToCardNode({
    String? title,
    String? description,
    required List<ShadNode> content,
    ShadNode? header,
    ShadNode? footer,
    String? id,
  }) {
    return CardNode.fromTrusted(
      title: title ?? this.title,
      description: description ?? this.description,
      content: content,
      header: header,
      footer: footer,
      id: id ?? this.id,
    );
  }

  CardHeaderNode changeToCardHeaderNode({
    String? title,
    String? description,
    String? id,
  }) {
    return CardHeaderNode.fromTrusted(
      title: title ?? this.title,
      description: description ?? this.description,
      id: id ?? this.id,
    );
  }

  CardFooterNode changeToCardFooterNode({
    required List<ShadNode> content,
    String? id,
  }) {
    return CardFooterNode.fromTrusted(content: content, id: id ?? this.id);
  }

  ProgressNode changeToProgressNode({
    required double value,
    bool? indeterminate,
    String? id,
  }) {
    return ProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      id: id ?? this.id,
    );
  }

  SeparatorNode changeToSeparatorNode({String? orientation, String? id}) {
    return SeparatorNode.fromTrusted(
      orientation: orientation,
      id: id ?? this.id,
    );
  }

  InputNode changeToInputNode({
    String? value,
    String? placeholder,
    String? label,
    String? helper,
    String? errorText,
    bool? enabled,
    bool? obscure,
    String? keyboard,
    ActionId? action,
    String? id,
  }) {
    return InputNode.fromTrusted(
      value: value,
      placeholder: placeholder,
      label: label,
      helper: helper,
      errorText: errorText,
      enabled: enabled,
      obscure: obscure,
      keyboard: keyboard,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  SelectNode changeToSelectNode({
    required List<SelectOptionNode> options,
    String? value,
    String? placeholder,
    String? label,
    bool? enabled,
    String? id,
  }) {
    return SelectNode.fromTrusted(
      options: options,
      value: value,
      placeholder: placeholder,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  SelectOptionNode changeToSelectOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return SelectOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  CheckboxNode changeToCheckboxNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return CheckboxNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  SwitchNode changeToSwitchNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return SwitchNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  RadioGroupNode changeToRadioGroupNode({
    required List<RadioOptionNode> options,
    String? value,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return RadioGroupNode.fromTrusted(
      options: options,
      value: value,
      enabled: enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  RadioOptionNode changeToRadioOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return RadioOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  FormItemNode changeToFormItemNode({
    required String label,
    required ShadNode field,
    String? helper,
    String? errorText,
    bool? required_,
    String? id,
  }) {
    return FormItemNode.fromTrusted(
      label: label,
      field: field,
      helper: helper,
      errorText: errorText,
      required_: required_,
      id: id ?? this.id,
    );
  }

  TabsNode changeToTabsNode({
    required List<TabNode> tabs,
    required List<TabPaneNode> panes,
    String? value,
    ActionId? action,
    String? id,
  }) {
    return TabsNode.fromTrusted(
      tabs: tabs,
      panes: panes,
      value: value,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  TabNode changeToTabNode({
    required String value,
    required String label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return TabNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  TabPaneNode changeToTabPaneNode({
    required String value,
    required List<ShadNode> content,
    String? id,
  }) {
    return TabPaneNode.fromTrusted(
      value: value,
      content: content,
      id: id ?? this.id,
    );
  }

  TooltipNode changeToTooltipNode({
    required String message,
    ShadNode? child,
    String? id,
  }) {
    return TooltipNode.fromTrusted(
      message: message,
      child: child,
      id: id ?? this.id,
    );
  }

  SheetNode changeToSheetNode({
    String? side,
    String? title,
    String? description,
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return SheetNode.fromTrusted(
      side: side,
      title: title ?? this.title,
      description: description ?? this.description,
      open: open,
      content: content,
      trigger: trigger,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  DialogNode changeToDialogNode({
    String? title,
    String? description,
    bool? open,
    required List<ButtonNode> actions,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return DialogNode.fromTrusted(
      title: title ?? this.title,
      description: description ?? this.description,
      open: open,
      actions: actions,
      content: content,
      trigger: trigger,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  PopoverNode changeToPopoverNode({
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return PopoverNode.fromTrusted(
      open: open,
      content: content,
      trigger: trigger,
      action: action ?? this.action,
      id: id ?? this.id,
    );
  }

  RowNode changeToRowNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return RowNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  ColumnNode changeToColumnNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return ColumnNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  StackNode changeToStackNode({
    required List<ShadNode> children,
    String? alignment,
    String? id,
  }) {
    return StackNode.fromTrusted(
      children: children,
      alignment: alignment,
      id: id ?? this.id,
    );
  }

  PaddingNode changeToPaddingNode({
    required PaddingSpec padding,
    ShadNode? child,
    String? id,
  }) {
    return PaddingNode.fromTrusted(
      padding: padding,
      child: child,
      id: id ?? this.id,
    );
  }

  ExpandedNode changeToExpandedNode({
    required ShadNode child,
    int? flex,
    String? id,
  }) {
    return ExpandedNode.fromTrusted(
      child: child,
      flex: flex,
      id: id ?? this.id,
    );
  }

  SizedBoxNode changeToSizedBoxNode({
    ShadNode? child,
    double? width,
    double? height,
    String? id,
  }) {
    return SizedBoxNode.fromTrusted(
      child: child,
      width: width,
      height: height,
      id: id ?? this.id,
    );
  }

  ListViewNode changeToListViewNode({
    required List<ShadNode> children,
    double? spacing,
    bool? shrinkWrap,
    bool? reverse,
    String? id,
  }) {
    return ListViewNode.fromTrusted(
      children: children,
      spacing: spacing,
      shrinkWrap: shrinkWrap,
      reverse: reverse,
      id: id ?? this.id,
    );
  }

  ImageNode changeToImageNode({
    required String src,
    String? fit,
    double? width,
    double? height,
    String? alt,
    String? id,
  }) {
    return ImageNode.fromTrusted(
      src: src,
      fit: fit,
      width: width,
      height: height,
      alt: alt,
      id: id ?? this.id,
    );
  }

  IconNode changeToIconNode({
    required String name,
    double? size,
    String? style,
    String? id,
  }) {
    return IconNode.fromTrusted(
      name: name,
      size: size,
      style: style,
      id: id ?? this.id,
    );
  }
}

extension RowNodeMorphing on RowNode {
  UnknownNode changeToUnknownNode({
    required String widgetType,
    required Map<String, dynamic> raw,
    String? id,
  }) {
    return UnknownNode.fromTrusted(
      widgetType: widgetType,
      raw: raw,
      id: id ?? this.id,
    );
  }

  ButtonNode changeToButtonNode({
    String? label,
    String? variant,
    String? size,
    ActionId? action,
    String? id,
  }) {
    return ButtonNode.fromTrusted(
      label: label,
      variant: variant,
      size: size,
      action: action,
      id: id ?? this.id,
    );
  }

  BadgeNode changeToBadgeNode({
    required String label,
    String? variant,
    String? id,
  }) {
    return BadgeNode.fromTrusted(
      label: label,
      variant: variant,
      id: id ?? this.id,
    );
  }

  TextNode changeToTextNode({
    required String text,
    String? style,
    String? align,
    String? id,
  }) {
    return TextNode.fromTrusted(
      text: text,
      style: style,
      align: align,
      id: id ?? this.id,
    );
  }

  CardNode changeToCardNode({
    String? title,
    String? description,
    required List<ShadNode> content,
    ShadNode? header,
    ShadNode? footer,
    String? id,
  }) {
    return CardNode.fromTrusted(
      title: title,
      description: description,
      content: content,
      header: header,
      footer: footer,
      id: id ?? this.id,
    );
  }

  CardHeaderNode changeToCardHeaderNode({
    String? title,
    String? description,
    String? id,
  }) {
    return CardHeaderNode.fromTrusted(
      title: title,
      description: description,
      id: id ?? this.id,
    );
  }

  CardFooterNode changeToCardFooterNode({
    required List<ShadNode> content,
    String? id,
  }) {
    return CardFooterNode.fromTrusted(content: content, id: id ?? this.id);
  }

  ProgressNode changeToProgressNode({
    required double value,
    bool? indeterminate,
    String? id,
  }) {
    return ProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      id: id ?? this.id,
    );
  }

  SeparatorNode changeToSeparatorNode({String? orientation, String? id}) {
    return SeparatorNode.fromTrusted(
      orientation: orientation,
      id: id ?? this.id,
    );
  }

  InputNode changeToInputNode({
    String? value,
    String? placeholder,
    String? label,
    String? helper,
    String? errorText,
    bool? enabled,
    bool? obscure,
    String? keyboard,
    ActionId? action,
    String? id,
  }) {
    return InputNode.fromTrusted(
      value: value,
      placeholder: placeholder,
      label: label,
      helper: helper,
      errorText: errorText,
      enabled: enabled,
      obscure: obscure,
      keyboard: keyboard,
      action: action,
      id: id ?? this.id,
    );
  }

  SelectNode changeToSelectNode({
    required List<SelectOptionNode> options,
    String? value,
    String? placeholder,
    String? label,
    bool? enabled,
    String? id,
  }) {
    return SelectNode.fromTrusted(
      options: options,
      value: value,
      placeholder: placeholder,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  SelectOptionNode changeToSelectOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return SelectOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  CheckboxNode changeToCheckboxNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return CheckboxNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  SwitchNode changeToSwitchNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return SwitchNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioGroupNode changeToRadioGroupNode({
    required List<RadioOptionNode> options,
    String? value,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return RadioGroupNode.fromTrusted(
      options: options,
      value: value,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioOptionNode changeToRadioOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return RadioOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  FormItemNode changeToFormItemNode({
    required String label,
    required ShadNode field,
    String? helper,
    String? errorText,
    bool? required_,
    String? id,
  }) {
    return FormItemNode.fromTrusted(
      label: label,
      field: field,
      helper: helper,
      errorText: errorText,
      required_: required_,
      id: id ?? this.id,
    );
  }

  TabsNode changeToTabsNode({
    required List<TabNode> tabs,
    required List<TabPaneNode> panes,
    String? value,
    ActionId? action,
    String? id,
  }) {
    return TabsNode.fromTrusted(
      tabs: tabs,
      panes: panes,
      value: value,
      action: action,
      id: id ?? this.id,
    );
  }

  TabNode changeToTabNode({
    required String value,
    required String label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return TabNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  TabPaneNode changeToTabPaneNode({
    required String value,
    required List<ShadNode> content,
    String? id,
  }) {
    return TabPaneNode.fromTrusted(
      value: value,
      content: content,
      id: id ?? this.id,
    );
  }

  TooltipNode changeToTooltipNode({
    required String message,
    ShadNode? child,
    String? id,
  }) {
    return TooltipNode.fromTrusted(
      message: message,
      child: child,
      id: id ?? this.id,
    );
  }

  SheetNode changeToSheetNode({
    String? side,
    String? title,
    String? description,
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return SheetNode.fromTrusted(
      side: side,
      title: title,
      description: description,
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  DialogNode changeToDialogNode({
    String? title,
    String? description,
    bool? open,
    required List<ButtonNode> actions,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return DialogNode.fromTrusted(
      title: title,
      description: description,
      open: open,
      actions: actions,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  PopoverNode changeToPopoverNode({
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return PopoverNode.fromTrusted(
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  ToastNode changeToToastNode({
    required String title,
    String? description,
    String? variant,
    ActionId? action,
    String? id,
  }) {
    return ToastNode.fromTrusted(
      title: title,
      description: description,
      variant: variant,
      action: action,
      id: id ?? this.id,
    );
  }

  ColumnNode changeToColumnNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return ColumnNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment ?? this.mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment ?? this.crossAxisAlignment,
      gap: gap ?? this.gap,
      id: id ?? this.id,
    );
  }

  StackNode changeToStackNode({String? alignment, String? id}) {
    return StackNode.fromTrusted(
      children: children,
      alignment: alignment,
      id: id ?? this.id,
    );
  }

  PaddingNode changeToPaddingNode({
    required PaddingSpec padding,
    ShadNode? child,
    String? id,
  }) {
    return PaddingNode.fromTrusted(
      padding: padding,
      child: child,
      id: id ?? this.id,
    );
  }

  ExpandedNode changeToExpandedNode({
    required ShadNode child,
    int? flex,
    String? id,
  }) {
    return ExpandedNode.fromTrusted(
      child: child,
      flex: flex,
      id: id ?? this.id,
    );
  }

  SizedBoxNode changeToSizedBoxNode({
    ShadNode? child,
    double? width,
    double? height,
    String? id,
  }) {
    return SizedBoxNode.fromTrusted(
      child: child,
      width: width,
      height: height,
      id: id ?? this.id,
    );
  }

  ListViewNode changeToListViewNode({
    double? spacing,
    bool? shrinkWrap,
    bool? reverse,
    String? id,
  }) {
    return ListViewNode.fromTrusted(
      children: children,
      spacing: spacing,
      shrinkWrap: shrinkWrap,
      reverse: reverse,
      id: id ?? this.id,
    );
  }

  ImageNode changeToImageNode({
    required String src,
    String? fit,
    double? width,
    double? height,
    String? alt,
    String? id,
  }) {
    return ImageNode.fromTrusted(
      src: src,
      fit: fit,
      width: width,
      height: height,
      alt: alt,
      id: id ?? this.id,
    );
  }

  IconNode changeToIconNode({
    required String name,
    double? size,
    String? style,
    String? id,
  }) {
    return IconNode.fromTrusted(
      name: name,
      size: size,
      style: style,
      id: id ?? this.id,
    );
  }
}

extension ColumnNodeMorphing on ColumnNode {
  UnknownNode changeToUnknownNode({
    required String widgetType,
    required Map<String, dynamic> raw,
    String? id,
  }) {
    return UnknownNode.fromTrusted(
      widgetType: widgetType,
      raw: raw,
      id: id ?? this.id,
    );
  }

  ButtonNode changeToButtonNode({
    String? label,
    String? variant,
    String? size,
    ActionId? action,
    String? id,
  }) {
    return ButtonNode.fromTrusted(
      label: label,
      variant: variant,
      size: size,
      action: action,
      id: id ?? this.id,
    );
  }

  BadgeNode changeToBadgeNode({
    required String label,
    String? variant,
    String? id,
  }) {
    return BadgeNode.fromTrusted(
      label: label,
      variant: variant,
      id: id ?? this.id,
    );
  }

  TextNode changeToTextNode({
    required String text,
    String? style,
    String? align,
    String? id,
  }) {
    return TextNode.fromTrusted(
      text: text,
      style: style,
      align: align,
      id: id ?? this.id,
    );
  }

  CardNode changeToCardNode({
    String? title,
    String? description,
    required List<ShadNode> content,
    ShadNode? header,
    ShadNode? footer,
    String? id,
  }) {
    return CardNode.fromTrusted(
      title: title,
      description: description,
      content: content,
      header: header,
      footer: footer,
      id: id ?? this.id,
    );
  }

  CardHeaderNode changeToCardHeaderNode({
    String? title,
    String? description,
    String? id,
  }) {
    return CardHeaderNode.fromTrusted(
      title: title,
      description: description,
      id: id ?? this.id,
    );
  }

  CardFooterNode changeToCardFooterNode({
    required List<ShadNode> content,
    String? id,
  }) {
    return CardFooterNode.fromTrusted(content: content, id: id ?? this.id);
  }

  ProgressNode changeToProgressNode({
    required double value,
    bool? indeterminate,
    String? id,
  }) {
    return ProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      id: id ?? this.id,
    );
  }

  SeparatorNode changeToSeparatorNode({String? orientation, String? id}) {
    return SeparatorNode.fromTrusted(
      orientation: orientation,
      id: id ?? this.id,
    );
  }

  InputNode changeToInputNode({
    String? value,
    String? placeholder,
    String? label,
    String? helper,
    String? errorText,
    bool? enabled,
    bool? obscure,
    String? keyboard,
    ActionId? action,
    String? id,
  }) {
    return InputNode.fromTrusted(
      value: value,
      placeholder: placeholder,
      label: label,
      helper: helper,
      errorText: errorText,
      enabled: enabled,
      obscure: obscure,
      keyboard: keyboard,
      action: action,
      id: id ?? this.id,
    );
  }

  SelectNode changeToSelectNode({
    required List<SelectOptionNode> options,
    String? value,
    String? placeholder,
    String? label,
    bool? enabled,
    String? id,
  }) {
    return SelectNode.fromTrusted(
      options: options,
      value: value,
      placeholder: placeholder,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  SelectOptionNode changeToSelectOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return SelectOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  CheckboxNode changeToCheckboxNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return CheckboxNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  SwitchNode changeToSwitchNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return SwitchNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioGroupNode changeToRadioGroupNode({
    required List<RadioOptionNode> options,
    String? value,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return RadioGroupNode.fromTrusted(
      options: options,
      value: value,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioOptionNode changeToRadioOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return RadioOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  FormItemNode changeToFormItemNode({
    required String label,
    required ShadNode field,
    String? helper,
    String? errorText,
    bool? required_,
    String? id,
  }) {
    return FormItemNode.fromTrusted(
      label: label,
      field: field,
      helper: helper,
      errorText: errorText,
      required_: required_,
      id: id ?? this.id,
    );
  }

  TabsNode changeToTabsNode({
    required List<TabNode> tabs,
    required List<TabPaneNode> panes,
    String? value,
    ActionId? action,
    String? id,
  }) {
    return TabsNode.fromTrusted(
      tabs: tabs,
      panes: panes,
      value: value,
      action: action,
      id: id ?? this.id,
    );
  }

  TabNode changeToTabNode({
    required String value,
    required String label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return TabNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  TabPaneNode changeToTabPaneNode({
    required String value,
    required List<ShadNode> content,
    String? id,
  }) {
    return TabPaneNode.fromTrusted(
      value: value,
      content: content,
      id: id ?? this.id,
    );
  }

  TooltipNode changeToTooltipNode({
    required String message,
    ShadNode? child,
    String? id,
  }) {
    return TooltipNode.fromTrusted(
      message: message,
      child: child,
      id: id ?? this.id,
    );
  }

  SheetNode changeToSheetNode({
    String? side,
    String? title,
    String? description,
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return SheetNode.fromTrusted(
      side: side,
      title: title,
      description: description,
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  DialogNode changeToDialogNode({
    String? title,
    String? description,
    bool? open,
    required List<ButtonNode> actions,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return DialogNode.fromTrusted(
      title: title,
      description: description,
      open: open,
      actions: actions,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  PopoverNode changeToPopoverNode({
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return PopoverNode.fromTrusted(
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  ToastNode changeToToastNode({
    required String title,
    String? description,
    String? variant,
    ActionId? action,
    String? id,
  }) {
    return ToastNode.fromTrusted(
      title: title,
      description: description,
      variant: variant,
      action: action,
      id: id ?? this.id,
    );
  }

  RowNode changeToRowNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return RowNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment ?? this.mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment ?? this.crossAxisAlignment,
      gap: gap ?? this.gap,
      id: id ?? this.id,
    );
  }

  StackNode changeToStackNode({String? alignment, String? id}) {
    return StackNode.fromTrusted(
      children: children,
      alignment: alignment,
      id: id ?? this.id,
    );
  }

  PaddingNode changeToPaddingNode({
    required PaddingSpec padding,
    ShadNode? child,
    String? id,
  }) {
    return PaddingNode.fromTrusted(
      padding: padding,
      child: child,
      id: id ?? this.id,
    );
  }

  ExpandedNode changeToExpandedNode({
    required ShadNode child,
    int? flex,
    String? id,
  }) {
    return ExpandedNode.fromTrusted(
      child: child,
      flex: flex,
      id: id ?? this.id,
    );
  }

  SizedBoxNode changeToSizedBoxNode({
    ShadNode? child,
    double? width,
    double? height,
    String? id,
  }) {
    return SizedBoxNode.fromTrusted(
      child: child,
      width: width,
      height: height,
      id: id ?? this.id,
    );
  }

  ListViewNode changeToListViewNode({
    double? spacing,
    bool? shrinkWrap,
    bool? reverse,
    String? id,
  }) {
    return ListViewNode.fromTrusted(
      children: children,
      spacing: spacing,
      shrinkWrap: shrinkWrap,
      reverse: reverse,
      id: id ?? this.id,
    );
  }

  ImageNode changeToImageNode({
    required String src,
    String? fit,
    double? width,
    double? height,
    String? alt,
    String? id,
  }) {
    return ImageNode.fromTrusted(
      src: src,
      fit: fit,
      width: width,
      height: height,
      alt: alt,
      id: id ?? this.id,
    );
  }

  IconNode changeToIconNode({
    required String name,
    double? size,
    String? style,
    String? id,
  }) {
    return IconNode.fromTrusted(
      name: name,
      size: size,
      style: style,
      id: id ?? this.id,
    );
  }
}

extension StackNodeMorphing on StackNode {
  UnknownNode changeToUnknownNode({
    required String widgetType,
    required Map<String, dynamic> raw,
    String? id,
  }) {
    return UnknownNode.fromTrusted(
      widgetType: widgetType,
      raw: raw,
      id: id ?? this.id,
    );
  }

  ButtonNode changeToButtonNode({
    String? label,
    String? variant,
    String? size,
    ActionId? action,
    String? id,
  }) {
    return ButtonNode.fromTrusted(
      label: label,
      variant: variant,
      size: size,
      action: action,
      id: id ?? this.id,
    );
  }

  BadgeNode changeToBadgeNode({
    required String label,
    String? variant,
    String? id,
  }) {
    return BadgeNode.fromTrusted(
      label: label,
      variant: variant,
      id: id ?? this.id,
    );
  }

  TextNode changeToTextNode({
    required String text,
    String? style,
    String? align,
    String? id,
  }) {
    return TextNode.fromTrusted(
      text: text,
      style: style,
      align: align,
      id: id ?? this.id,
    );
  }

  CardNode changeToCardNode({
    String? title,
    String? description,
    required List<ShadNode> content,
    ShadNode? header,
    ShadNode? footer,
    String? id,
  }) {
    return CardNode.fromTrusted(
      title: title,
      description: description,
      content: content,
      header: header,
      footer: footer,
      id: id ?? this.id,
    );
  }

  CardHeaderNode changeToCardHeaderNode({
    String? title,
    String? description,
    String? id,
  }) {
    return CardHeaderNode.fromTrusted(
      title: title,
      description: description,
      id: id ?? this.id,
    );
  }

  CardFooterNode changeToCardFooterNode({
    required List<ShadNode> content,
    String? id,
  }) {
    return CardFooterNode.fromTrusted(content: content, id: id ?? this.id);
  }

  ProgressNode changeToProgressNode({
    required double value,
    bool? indeterminate,
    String? id,
  }) {
    return ProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      id: id ?? this.id,
    );
  }

  SeparatorNode changeToSeparatorNode({String? orientation, String? id}) {
    return SeparatorNode.fromTrusted(
      orientation: orientation,
      id: id ?? this.id,
    );
  }

  InputNode changeToInputNode({
    String? value,
    String? placeholder,
    String? label,
    String? helper,
    String? errorText,
    bool? enabled,
    bool? obscure,
    String? keyboard,
    ActionId? action,
    String? id,
  }) {
    return InputNode.fromTrusted(
      value: value,
      placeholder: placeholder,
      label: label,
      helper: helper,
      errorText: errorText,
      enabled: enabled,
      obscure: obscure,
      keyboard: keyboard,
      action: action,
      id: id ?? this.id,
    );
  }

  SelectNode changeToSelectNode({
    required List<SelectOptionNode> options,
    String? value,
    String? placeholder,
    String? label,
    bool? enabled,
    String? id,
  }) {
    return SelectNode.fromTrusted(
      options: options,
      value: value,
      placeholder: placeholder,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  SelectOptionNode changeToSelectOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return SelectOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  CheckboxNode changeToCheckboxNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return CheckboxNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  SwitchNode changeToSwitchNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return SwitchNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioGroupNode changeToRadioGroupNode({
    required List<RadioOptionNode> options,
    String? value,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return RadioGroupNode.fromTrusted(
      options: options,
      value: value,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioOptionNode changeToRadioOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return RadioOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  FormItemNode changeToFormItemNode({
    required String label,
    required ShadNode field,
    String? helper,
    String? errorText,
    bool? required_,
    String? id,
  }) {
    return FormItemNode.fromTrusted(
      label: label,
      field: field,
      helper: helper,
      errorText: errorText,
      required_: required_,
      id: id ?? this.id,
    );
  }

  TabsNode changeToTabsNode({
    required List<TabNode> tabs,
    required List<TabPaneNode> panes,
    String? value,
    ActionId? action,
    String? id,
  }) {
    return TabsNode.fromTrusted(
      tabs: tabs,
      panes: panes,
      value: value,
      action: action,
      id: id ?? this.id,
    );
  }

  TabNode changeToTabNode({
    required String value,
    required String label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return TabNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  TabPaneNode changeToTabPaneNode({
    required String value,
    required List<ShadNode> content,
    String? id,
  }) {
    return TabPaneNode.fromTrusted(
      value: value,
      content: content,
      id: id ?? this.id,
    );
  }

  TooltipNode changeToTooltipNode({
    required String message,
    ShadNode? child,
    String? id,
  }) {
    return TooltipNode.fromTrusted(
      message: message,
      child: child,
      id: id ?? this.id,
    );
  }

  SheetNode changeToSheetNode({
    String? side,
    String? title,
    String? description,
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return SheetNode.fromTrusted(
      side: side,
      title: title,
      description: description,
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  DialogNode changeToDialogNode({
    String? title,
    String? description,
    bool? open,
    required List<ButtonNode> actions,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return DialogNode.fromTrusted(
      title: title,
      description: description,
      open: open,
      actions: actions,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  PopoverNode changeToPopoverNode({
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return PopoverNode.fromTrusted(
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  ToastNode changeToToastNode({
    required String title,
    String? description,
    String? variant,
    ActionId? action,
    String? id,
  }) {
    return ToastNode.fromTrusted(
      title: title,
      description: description,
      variant: variant,
      action: action,
      id: id ?? this.id,
    );
  }

  RowNode changeToRowNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return RowNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  ColumnNode changeToColumnNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return ColumnNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  PaddingNode changeToPaddingNode({
    required PaddingSpec padding,
    ShadNode? child,
    String? id,
  }) {
    return PaddingNode.fromTrusted(
      padding: padding,
      child: child,
      id: id ?? this.id,
    );
  }

  ExpandedNode changeToExpandedNode({
    required ShadNode child,
    int? flex,
    String? id,
  }) {
    return ExpandedNode.fromTrusted(
      child: child,
      flex: flex,
      id: id ?? this.id,
    );
  }

  SizedBoxNode changeToSizedBoxNode({
    ShadNode? child,
    double? width,
    double? height,
    String? id,
  }) {
    return SizedBoxNode.fromTrusted(
      child: child,
      width: width,
      height: height,
      id: id ?? this.id,
    );
  }

  ListViewNode changeToListViewNode({
    double? spacing,
    bool? shrinkWrap,
    bool? reverse,
    String? id,
  }) {
    return ListViewNode.fromTrusted(
      children: children,
      spacing: spacing,
      shrinkWrap: shrinkWrap,
      reverse: reverse,
      id: id ?? this.id,
    );
  }

  ImageNode changeToImageNode({
    required String src,
    String? fit,
    double? width,
    double? height,
    String? alt,
    String? id,
  }) {
    return ImageNode.fromTrusted(
      src: src,
      fit: fit,
      width: width,
      height: height,
      alt: alt,
      id: id ?? this.id,
    );
  }

  IconNode changeToIconNode({
    required String name,
    double? size,
    String? style,
    String? id,
  }) {
    return IconNode.fromTrusted(
      name: name,
      size: size,
      style: style,
      id: id ?? this.id,
    );
  }
}

extension PaddingNodeMorphing on PaddingNode {
  UnknownNode changeToUnknownNode({
    required String widgetType,
    required Map<String, dynamic> raw,
    String? id,
  }) {
    return UnknownNode.fromTrusted(
      widgetType: widgetType,
      raw: raw,
      id: id ?? this.id,
    );
  }

  ButtonNode changeToButtonNode({
    String? label,
    String? variant,
    String? size,
    ActionId? action,
    String? id,
  }) {
    return ButtonNode.fromTrusted(
      label: label,
      variant: variant,
      size: size,
      action: action,
      id: id ?? this.id,
    );
  }

  BadgeNode changeToBadgeNode({
    required String label,
    String? variant,
    String? id,
  }) {
    return BadgeNode.fromTrusted(
      label: label,
      variant: variant,
      id: id ?? this.id,
    );
  }

  TextNode changeToTextNode({
    required String text,
    String? style,
    String? align,
    String? id,
  }) {
    return TextNode.fromTrusted(
      text: text,
      style: style,
      align: align,
      id: id ?? this.id,
    );
  }

  CardNode changeToCardNode({
    String? title,
    String? description,
    required List<ShadNode> content,
    ShadNode? header,
    ShadNode? footer,
    String? id,
  }) {
    return CardNode.fromTrusted(
      title: title,
      description: description,
      content: content,
      header: header,
      footer: footer,
      id: id ?? this.id,
    );
  }

  CardHeaderNode changeToCardHeaderNode({
    String? title,
    String? description,
    String? id,
  }) {
    return CardHeaderNode.fromTrusted(
      title: title,
      description: description,
      id: id ?? this.id,
    );
  }

  CardFooterNode changeToCardFooterNode({
    required List<ShadNode> content,
    String? id,
  }) {
    return CardFooterNode.fromTrusted(content: content, id: id ?? this.id);
  }

  ProgressNode changeToProgressNode({
    required double value,
    bool? indeterminate,
    String? id,
  }) {
    return ProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      id: id ?? this.id,
    );
  }

  SeparatorNode changeToSeparatorNode({String? orientation, String? id}) {
    return SeparatorNode.fromTrusted(
      orientation: orientation,
      id: id ?? this.id,
    );
  }

  InputNode changeToInputNode({
    String? value,
    String? placeholder,
    String? label,
    String? helper,
    String? errorText,
    bool? enabled,
    bool? obscure,
    String? keyboard,
    ActionId? action,
    String? id,
  }) {
    return InputNode.fromTrusted(
      value: value,
      placeholder: placeholder,
      label: label,
      helper: helper,
      errorText: errorText,
      enabled: enabled,
      obscure: obscure,
      keyboard: keyboard,
      action: action,
      id: id ?? this.id,
    );
  }

  SelectNode changeToSelectNode({
    required List<SelectOptionNode> options,
    String? value,
    String? placeholder,
    String? label,
    bool? enabled,
    String? id,
  }) {
    return SelectNode.fromTrusted(
      options: options,
      value: value,
      placeholder: placeholder,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  SelectOptionNode changeToSelectOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return SelectOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  CheckboxNode changeToCheckboxNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return CheckboxNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  SwitchNode changeToSwitchNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return SwitchNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioGroupNode changeToRadioGroupNode({
    required List<RadioOptionNode> options,
    String? value,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return RadioGroupNode.fromTrusted(
      options: options,
      value: value,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioOptionNode changeToRadioOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return RadioOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  FormItemNode changeToFormItemNode({
    required String label,
    required ShadNode field,
    String? helper,
    String? errorText,
    bool? required_,
    String? id,
  }) {
    return FormItemNode.fromTrusted(
      label: label,
      field: field,
      helper: helper,
      errorText: errorText,
      required_: required_,
      id: id ?? this.id,
    );
  }

  TabsNode changeToTabsNode({
    required List<TabNode> tabs,
    required List<TabPaneNode> panes,
    String? value,
    ActionId? action,
    String? id,
  }) {
    return TabsNode.fromTrusted(
      tabs: tabs,
      panes: panes,
      value: value,
      action: action,
      id: id ?? this.id,
    );
  }

  TabNode changeToTabNode({
    required String value,
    required String label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return TabNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  TabPaneNode changeToTabPaneNode({
    required String value,
    required List<ShadNode> content,
    String? id,
  }) {
    return TabPaneNode.fromTrusted(
      value: value,
      content: content,
      id: id ?? this.id,
    );
  }

  TooltipNode changeToTooltipNode({
    required String message,
    ShadNode? child,
    String? id,
  }) {
    return TooltipNode.fromTrusted(
      message: message,
      child: child ?? this.child,
      id: id ?? this.id,
    );
  }

  SheetNode changeToSheetNode({
    String? side,
    String? title,
    String? description,
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return SheetNode.fromTrusted(
      side: side,
      title: title,
      description: description,
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  DialogNode changeToDialogNode({
    String? title,
    String? description,
    bool? open,
    required List<ButtonNode> actions,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return DialogNode.fromTrusted(
      title: title,
      description: description,
      open: open,
      actions: actions,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  PopoverNode changeToPopoverNode({
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return PopoverNode.fromTrusted(
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  ToastNode changeToToastNode({
    required String title,
    String? description,
    String? variant,
    ActionId? action,
    String? id,
  }) {
    return ToastNode.fromTrusted(
      title: title,
      description: description,
      variant: variant,
      action: action,
      id: id ?? this.id,
    );
  }

  RowNode changeToRowNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return RowNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  ColumnNode changeToColumnNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return ColumnNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  StackNode changeToStackNode({
    required List<ShadNode> children,
    String? alignment,
    String? id,
  }) {
    return StackNode.fromTrusted(
      children: children,
      alignment: alignment,
      id: id ?? this.id,
    );
  }

  ExpandedNode changeToExpandedNode({
    required ShadNode child,
    int? flex,
    String? id,
  }) {
    return ExpandedNode.fromTrusted(
      child: child,
      flex: flex,
      id: id ?? this.id,
    );
  }

  SizedBoxNode changeToSizedBoxNode({
    ShadNode? child,
    double? width,
    double? height,
    String? id,
  }) {
    return SizedBoxNode.fromTrusted(
      child: child ?? this.child,
      width: width,
      height: height,
      id: id ?? this.id,
    );
  }

  ListViewNode changeToListViewNode({
    required List<ShadNode> children,
    double? spacing,
    bool? shrinkWrap,
    bool? reverse,
    String? id,
  }) {
    return ListViewNode.fromTrusted(
      children: children,
      spacing: spacing,
      shrinkWrap: shrinkWrap,
      reverse: reverse,
      id: id ?? this.id,
    );
  }

  ImageNode changeToImageNode({
    required String src,
    String? fit,
    double? width,
    double? height,
    String? alt,
    String? id,
  }) {
    return ImageNode.fromTrusted(
      src: src,
      fit: fit,
      width: width,
      height: height,
      alt: alt,
      id: id ?? this.id,
    );
  }

  IconNode changeToIconNode({
    required String name,
    double? size,
    String? style,
    String? id,
  }) {
    return IconNode.fromTrusted(
      name: name,
      size: size,
      style: style,
      id: id ?? this.id,
    );
  }
}

extension ExpandedNodeMorphing on ExpandedNode {
  UnknownNode changeToUnknownNode({
    required String widgetType,
    required Map<String, dynamic> raw,
    String? id,
  }) {
    return UnknownNode.fromTrusted(
      widgetType: widgetType,
      raw: raw,
      id: id ?? this.id,
    );
  }

  ButtonNode changeToButtonNode({
    String? label,
    String? variant,
    String? size,
    ActionId? action,
    String? id,
  }) {
    return ButtonNode.fromTrusted(
      label: label,
      variant: variant,
      size: size,
      action: action,
      id: id ?? this.id,
    );
  }

  BadgeNode changeToBadgeNode({
    required String label,
    String? variant,
    String? id,
  }) {
    return BadgeNode.fromTrusted(
      label: label,
      variant: variant,
      id: id ?? this.id,
    );
  }

  TextNode changeToTextNode({
    required String text,
    String? style,
    String? align,
    String? id,
  }) {
    return TextNode.fromTrusted(
      text: text,
      style: style,
      align: align,
      id: id ?? this.id,
    );
  }

  CardNode changeToCardNode({
    String? title,
    String? description,
    required List<ShadNode> content,
    ShadNode? header,
    ShadNode? footer,
    String? id,
  }) {
    return CardNode.fromTrusted(
      title: title,
      description: description,
      content: content,
      header: header,
      footer: footer,
      id: id ?? this.id,
    );
  }

  CardHeaderNode changeToCardHeaderNode({
    String? title,
    String? description,
    String? id,
  }) {
    return CardHeaderNode.fromTrusted(
      title: title,
      description: description,
      id: id ?? this.id,
    );
  }

  CardFooterNode changeToCardFooterNode({
    required List<ShadNode> content,
    String? id,
  }) {
    return CardFooterNode.fromTrusted(content: content, id: id ?? this.id);
  }

  ProgressNode changeToProgressNode({
    required double value,
    bool? indeterminate,
    String? id,
  }) {
    return ProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      id: id ?? this.id,
    );
  }

  SeparatorNode changeToSeparatorNode({String? orientation, String? id}) {
    return SeparatorNode.fromTrusted(
      orientation: orientation,
      id: id ?? this.id,
    );
  }

  InputNode changeToInputNode({
    String? value,
    String? placeholder,
    String? label,
    String? helper,
    String? errorText,
    bool? enabled,
    bool? obscure,
    String? keyboard,
    ActionId? action,
    String? id,
  }) {
    return InputNode.fromTrusted(
      value: value,
      placeholder: placeholder,
      label: label,
      helper: helper,
      errorText: errorText,
      enabled: enabled,
      obscure: obscure,
      keyboard: keyboard,
      action: action,
      id: id ?? this.id,
    );
  }

  SelectNode changeToSelectNode({
    required List<SelectOptionNode> options,
    String? value,
    String? placeholder,
    String? label,
    bool? enabled,
    String? id,
  }) {
    return SelectNode.fromTrusted(
      options: options,
      value: value,
      placeholder: placeholder,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  SelectOptionNode changeToSelectOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return SelectOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  CheckboxNode changeToCheckboxNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return CheckboxNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  SwitchNode changeToSwitchNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return SwitchNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioGroupNode changeToRadioGroupNode({
    required List<RadioOptionNode> options,
    String? value,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return RadioGroupNode.fromTrusted(
      options: options,
      value: value,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioOptionNode changeToRadioOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return RadioOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  FormItemNode changeToFormItemNode({
    required String label,
    required ShadNode field,
    String? helper,
    String? errorText,
    bool? required_,
    String? id,
  }) {
    return FormItemNode.fromTrusted(
      label: label,
      field: field,
      helper: helper,
      errorText: errorText,
      required_: required_,
      id: id ?? this.id,
    );
  }

  TabsNode changeToTabsNode({
    required List<TabNode> tabs,
    required List<TabPaneNode> panes,
    String? value,
    ActionId? action,
    String? id,
  }) {
    return TabsNode.fromTrusted(
      tabs: tabs,
      panes: panes,
      value: value,
      action: action,
      id: id ?? this.id,
    );
  }

  TabNode changeToTabNode({
    required String value,
    required String label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return TabNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  TabPaneNode changeToTabPaneNode({
    required String value,
    required List<ShadNode> content,
    String? id,
  }) {
    return TabPaneNode.fromTrusted(
      value: value,
      content: content,
      id: id ?? this.id,
    );
  }

  TooltipNode changeToTooltipNode({
    required String message,
    ShadNode? child,
    String? id,
  }) {
    return TooltipNode.fromTrusted(
      message: message,
      child: child ?? this.child,
      id: id ?? this.id,
    );
  }

  SheetNode changeToSheetNode({
    String? side,
    String? title,
    String? description,
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return SheetNode.fromTrusted(
      side: side,
      title: title,
      description: description,
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  DialogNode changeToDialogNode({
    String? title,
    String? description,
    bool? open,
    required List<ButtonNode> actions,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return DialogNode.fromTrusted(
      title: title,
      description: description,
      open: open,
      actions: actions,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  PopoverNode changeToPopoverNode({
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return PopoverNode.fromTrusted(
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  ToastNode changeToToastNode({
    required String title,
    String? description,
    String? variant,
    ActionId? action,
    String? id,
  }) {
    return ToastNode.fromTrusted(
      title: title,
      description: description,
      variant: variant,
      action: action,
      id: id ?? this.id,
    );
  }

  RowNode changeToRowNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return RowNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  ColumnNode changeToColumnNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return ColumnNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  StackNode changeToStackNode({
    required List<ShadNode> children,
    String? alignment,
    String? id,
  }) {
    return StackNode.fromTrusted(
      children: children,
      alignment: alignment,
      id: id ?? this.id,
    );
  }

  PaddingNode changeToPaddingNode({
    required PaddingSpec padding,
    ShadNode? child,
    String? id,
  }) {
    return PaddingNode.fromTrusted(
      padding: padding,
      child: child ?? this.child,
      id: id ?? this.id,
    );
  }

  SizedBoxNode changeToSizedBoxNode({
    ShadNode? child,
    double? width,
    double? height,
    String? id,
  }) {
    return SizedBoxNode.fromTrusted(
      child: child ?? this.child,
      width: width,
      height: height,
      id: id ?? this.id,
    );
  }

  ListViewNode changeToListViewNode({
    required List<ShadNode> children,
    double? spacing,
    bool? shrinkWrap,
    bool? reverse,
    String? id,
  }) {
    return ListViewNode.fromTrusted(
      children: children,
      spacing: spacing,
      shrinkWrap: shrinkWrap,
      reverse: reverse,
      id: id ?? this.id,
    );
  }

  ImageNode changeToImageNode({
    required String src,
    String? fit,
    double? width,
    double? height,
    String? alt,
    String? id,
  }) {
    return ImageNode.fromTrusted(
      src: src,
      fit: fit,
      width: width,
      height: height,
      alt: alt,
      id: id ?? this.id,
    );
  }

  IconNode changeToIconNode({
    required String name,
    double? size,
    String? style,
    String? id,
  }) {
    return IconNode.fromTrusted(
      name: name,
      size: size,
      style: style,
      id: id ?? this.id,
    );
  }
}

extension SizedBoxNodeMorphing on SizedBoxNode {
  UnknownNode changeToUnknownNode({
    required String widgetType,
    required Map<String, dynamic> raw,
    String? id,
  }) {
    return UnknownNode.fromTrusted(
      widgetType: widgetType,
      raw: raw,
      id: id ?? this.id,
    );
  }

  ButtonNode changeToButtonNode({
    String? label,
    String? variant,
    String? size,
    ActionId? action,
    String? id,
  }) {
    return ButtonNode.fromTrusted(
      label: label,
      variant: variant,
      size: size,
      action: action,
      id: id ?? this.id,
    );
  }

  BadgeNode changeToBadgeNode({
    required String label,
    String? variant,
    String? id,
  }) {
    return BadgeNode.fromTrusted(
      label: label,
      variant: variant,
      id: id ?? this.id,
    );
  }

  TextNode changeToTextNode({
    required String text,
    String? style,
    String? align,
    String? id,
  }) {
    return TextNode.fromTrusted(
      text: text,
      style: style,
      align: align,
      id: id ?? this.id,
    );
  }

  CardNode changeToCardNode({
    String? title,
    String? description,
    required List<ShadNode> content,
    ShadNode? header,
    ShadNode? footer,
    String? id,
  }) {
    return CardNode.fromTrusted(
      title: title,
      description: description,
      content: content,
      header: header,
      footer: footer,
      id: id ?? this.id,
    );
  }

  CardHeaderNode changeToCardHeaderNode({
    String? title,
    String? description,
    String? id,
  }) {
    return CardHeaderNode.fromTrusted(
      title: title,
      description: description,
      id: id ?? this.id,
    );
  }

  CardFooterNode changeToCardFooterNode({
    required List<ShadNode> content,
    String? id,
  }) {
    return CardFooterNode.fromTrusted(content: content, id: id ?? this.id);
  }

  ProgressNode changeToProgressNode({
    required double value,
    bool? indeterminate,
    String? id,
  }) {
    return ProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      id: id ?? this.id,
    );
  }

  SeparatorNode changeToSeparatorNode({String? orientation, String? id}) {
    return SeparatorNode.fromTrusted(
      orientation: orientation,
      id: id ?? this.id,
    );
  }

  InputNode changeToInputNode({
    String? value,
    String? placeholder,
    String? label,
    String? helper,
    String? errorText,
    bool? enabled,
    bool? obscure,
    String? keyboard,
    ActionId? action,
    String? id,
  }) {
    return InputNode.fromTrusted(
      value: value,
      placeholder: placeholder,
      label: label,
      helper: helper,
      errorText: errorText,
      enabled: enabled,
      obscure: obscure,
      keyboard: keyboard,
      action: action,
      id: id ?? this.id,
    );
  }

  SelectNode changeToSelectNode({
    required List<SelectOptionNode> options,
    String? value,
    String? placeholder,
    String? label,
    bool? enabled,
    String? id,
  }) {
    return SelectNode.fromTrusted(
      options: options,
      value: value,
      placeholder: placeholder,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  SelectOptionNode changeToSelectOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return SelectOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  CheckboxNode changeToCheckboxNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return CheckboxNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  SwitchNode changeToSwitchNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return SwitchNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioGroupNode changeToRadioGroupNode({
    required List<RadioOptionNode> options,
    String? value,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return RadioGroupNode.fromTrusted(
      options: options,
      value: value,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioOptionNode changeToRadioOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return RadioOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  FormItemNode changeToFormItemNode({
    required String label,
    required ShadNode field,
    String? helper,
    String? errorText,
    bool? required_,
    String? id,
  }) {
    return FormItemNode.fromTrusted(
      label: label,
      field: field,
      helper: helper,
      errorText: errorText,
      required_: required_,
      id: id ?? this.id,
    );
  }

  TabsNode changeToTabsNode({
    required List<TabNode> tabs,
    required List<TabPaneNode> panes,
    String? value,
    ActionId? action,
    String? id,
  }) {
    return TabsNode.fromTrusted(
      tabs: tabs,
      panes: panes,
      value: value,
      action: action,
      id: id ?? this.id,
    );
  }

  TabNode changeToTabNode({
    required String value,
    required String label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return TabNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  TabPaneNode changeToTabPaneNode({
    required String value,
    required List<ShadNode> content,
    String? id,
  }) {
    return TabPaneNode.fromTrusted(
      value: value,
      content: content,
      id: id ?? this.id,
    );
  }

  TooltipNode changeToTooltipNode({
    required String message,
    ShadNode? child,
    String? id,
  }) {
    return TooltipNode.fromTrusted(
      message: message,
      child: child ?? this.child,
      id: id ?? this.id,
    );
  }

  SheetNode changeToSheetNode({
    String? side,
    String? title,
    String? description,
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return SheetNode.fromTrusted(
      side: side,
      title: title,
      description: description,
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  DialogNode changeToDialogNode({
    String? title,
    String? description,
    bool? open,
    required List<ButtonNode> actions,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return DialogNode.fromTrusted(
      title: title,
      description: description,
      open: open,
      actions: actions,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  PopoverNode changeToPopoverNode({
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return PopoverNode.fromTrusted(
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  ToastNode changeToToastNode({
    required String title,
    String? description,
    String? variant,
    ActionId? action,
    String? id,
  }) {
    return ToastNode.fromTrusted(
      title: title,
      description: description,
      variant: variant,
      action: action,
      id: id ?? this.id,
    );
  }

  RowNode changeToRowNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return RowNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  ColumnNode changeToColumnNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return ColumnNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  StackNode changeToStackNode({
    required List<ShadNode> children,
    String? alignment,
    String? id,
  }) {
    return StackNode.fromTrusted(
      children: children,
      alignment: alignment,
      id: id ?? this.id,
    );
  }

  PaddingNode changeToPaddingNode({
    required PaddingSpec padding,
    ShadNode? child,
    String? id,
  }) {
    return PaddingNode.fromTrusted(
      padding: padding,
      child: child ?? this.child,
      id: id ?? this.id,
    );
  }

  ExpandedNode changeToExpandedNode({
    required ShadNode child,
    int? flex,
    String? id,
  }) {
    return ExpandedNode.fromTrusted(
      child: child,
      flex: flex,
      id: id ?? this.id,
    );
  }

  ListViewNode changeToListViewNode({
    required List<ShadNode> children,
    double? spacing,
    bool? shrinkWrap,
    bool? reverse,
    String? id,
  }) {
    return ListViewNode.fromTrusted(
      children: children,
      spacing: spacing,
      shrinkWrap: shrinkWrap,
      reverse: reverse,
      id: id ?? this.id,
    );
  }

  ImageNode changeToImageNode({
    required String src,
    String? fit,
    double? width,
    double? height,
    String? alt,
    String? id,
  }) {
    return ImageNode.fromTrusted(
      src: src,
      fit: fit,
      width: width ?? this.width,
      height: height ?? this.height,
      alt: alt,
      id: id ?? this.id,
    );
  }

  IconNode changeToIconNode({
    required String name,
    double? size,
    String? style,
    String? id,
  }) {
    return IconNode.fromTrusted(
      name: name,
      size: size,
      style: style,
      id: id ?? this.id,
    );
  }
}

extension ListViewNodeMorphing on ListViewNode {
  UnknownNode changeToUnknownNode({
    required String widgetType,
    required Map<String, dynamic> raw,
    String? id,
  }) {
    return UnknownNode.fromTrusted(
      widgetType: widgetType,
      raw: raw,
      id: id ?? this.id,
    );
  }

  ButtonNode changeToButtonNode({
    String? label,
    String? variant,
    String? size,
    ActionId? action,
    String? id,
  }) {
    return ButtonNode.fromTrusted(
      label: label,
      variant: variant,
      size: size,
      action: action,
      id: id ?? this.id,
    );
  }

  BadgeNode changeToBadgeNode({
    required String label,
    String? variant,
    String? id,
  }) {
    return BadgeNode.fromTrusted(
      label: label,
      variant: variant,
      id: id ?? this.id,
    );
  }

  TextNode changeToTextNode({
    required String text,
    String? style,
    String? align,
    String? id,
  }) {
    return TextNode.fromTrusted(
      text: text,
      style: style,
      align: align,
      id: id ?? this.id,
    );
  }

  CardNode changeToCardNode({
    String? title,
    String? description,
    required List<ShadNode> content,
    ShadNode? header,
    ShadNode? footer,
    String? id,
  }) {
    return CardNode.fromTrusted(
      title: title,
      description: description,
      content: content,
      header: header,
      footer: footer,
      id: id ?? this.id,
    );
  }

  CardHeaderNode changeToCardHeaderNode({
    String? title,
    String? description,
    String? id,
  }) {
    return CardHeaderNode.fromTrusted(
      title: title,
      description: description,
      id: id ?? this.id,
    );
  }

  CardFooterNode changeToCardFooterNode({
    required List<ShadNode> content,
    String? id,
  }) {
    return CardFooterNode.fromTrusted(content: content, id: id ?? this.id);
  }

  ProgressNode changeToProgressNode({
    required double value,
    bool? indeterminate,
    String? id,
  }) {
    return ProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      id: id ?? this.id,
    );
  }

  SeparatorNode changeToSeparatorNode({String? orientation, String? id}) {
    return SeparatorNode.fromTrusted(
      orientation: orientation,
      id: id ?? this.id,
    );
  }

  InputNode changeToInputNode({
    String? value,
    String? placeholder,
    String? label,
    String? helper,
    String? errorText,
    bool? enabled,
    bool? obscure,
    String? keyboard,
    ActionId? action,
    String? id,
  }) {
    return InputNode.fromTrusted(
      value: value,
      placeholder: placeholder,
      label: label,
      helper: helper,
      errorText: errorText,
      enabled: enabled,
      obscure: obscure,
      keyboard: keyboard,
      action: action,
      id: id ?? this.id,
    );
  }

  SelectNode changeToSelectNode({
    required List<SelectOptionNode> options,
    String? value,
    String? placeholder,
    String? label,
    bool? enabled,
    String? id,
  }) {
    return SelectNode.fromTrusted(
      options: options,
      value: value,
      placeholder: placeholder,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  SelectOptionNode changeToSelectOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return SelectOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  CheckboxNode changeToCheckboxNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return CheckboxNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  SwitchNode changeToSwitchNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return SwitchNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioGroupNode changeToRadioGroupNode({
    required List<RadioOptionNode> options,
    String? value,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return RadioGroupNode.fromTrusted(
      options: options,
      value: value,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioOptionNode changeToRadioOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return RadioOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  FormItemNode changeToFormItemNode({
    required String label,
    required ShadNode field,
    String? helper,
    String? errorText,
    bool? required_,
    String? id,
  }) {
    return FormItemNode.fromTrusted(
      label: label,
      field: field,
      helper: helper,
      errorText: errorText,
      required_: required_,
      id: id ?? this.id,
    );
  }

  TabsNode changeToTabsNode({
    required List<TabNode> tabs,
    required List<TabPaneNode> panes,
    String? value,
    ActionId? action,
    String? id,
  }) {
    return TabsNode.fromTrusted(
      tabs: tabs,
      panes: panes,
      value: value,
      action: action,
      id: id ?? this.id,
    );
  }

  TabNode changeToTabNode({
    required String value,
    required String label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return TabNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  TabPaneNode changeToTabPaneNode({
    required String value,
    required List<ShadNode> content,
    String? id,
  }) {
    return TabPaneNode.fromTrusted(
      value: value,
      content: content,
      id: id ?? this.id,
    );
  }

  TooltipNode changeToTooltipNode({
    required String message,
    ShadNode? child,
    String? id,
  }) {
    return TooltipNode.fromTrusted(
      message: message,
      child: child,
      id: id ?? this.id,
    );
  }

  SheetNode changeToSheetNode({
    String? side,
    String? title,
    String? description,
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return SheetNode.fromTrusted(
      side: side,
      title: title,
      description: description,
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  DialogNode changeToDialogNode({
    String? title,
    String? description,
    bool? open,
    required List<ButtonNode> actions,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return DialogNode.fromTrusted(
      title: title,
      description: description,
      open: open,
      actions: actions,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  PopoverNode changeToPopoverNode({
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return PopoverNode.fromTrusted(
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  ToastNode changeToToastNode({
    required String title,
    String? description,
    String? variant,
    ActionId? action,
    String? id,
  }) {
    return ToastNode.fromTrusted(
      title: title,
      description: description,
      variant: variant,
      action: action,
      id: id ?? this.id,
    );
  }

  RowNode changeToRowNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return RowNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  ColumnNode changeToColumnNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return ColumnNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  StackNode changeToStackNode({String? alignment, String? id}) {
    return StackNode.fromTrusted(
      children: children,
      alignment: alignment,
      id: id ?? this.id,
    );
  }

  PaddingNode changeToPaddingNode({
    required PaddingSpec padding,
    ShadNode? child,
    String? id,
  }) {
    return PaddingNode.fromTrusted(
      padding: padding,
      child: child,
      id: id ?? this.id,
    );
  }

  ExpandedNode changeToExpandedNode({
    required ShadNode child,
    int? flex,
    String? id,
  }) {
    return ExpandedNode.fromTrusted(
      child: child,
      flex: flex,
      id: id ?? this.id,
    );
  }

  SizedBoxNode changeToSizedBoxNode({
    ShadNode? child,
    double? width,
    double? height,
    String? id,
  }) {
    return SizedBoxNode.fromTrusted(
      child: child,
      width: width,
      height: height,
      id: id ?? this.id,
    );
  }

  ImageNode changeToImageNode({
    required String src,
    String? fit,
    double? width,
    double? height,
    String? alt,
    String? id,
  }) {
    return ImageNode.fromTrusted(
      src: src,
      fit: fit,
      width: width,
      height: height,
      alt: alt,
      id: id ?? this.id,
    );
  }

  IconNode changeToIconNode({
    required String name,
    double? size,
    String? style,
    String? id,
  }) {
    return IconNode.fromTrusted(
      name: name,
      size: size,
      style: style,
      id: id ?? this.id,
    );
  }
}

extension ImageNodeMorphing on ImageNode {
  UnknownNode changeToUnknownNode({
    required String widgetType,
    required Map<String, dynamic> raw,
    String? id,
  }) {
    return UnknownNode.fromTrusted(
      widgetType: widgetType,
      raw: raw,
      id: id ?? this.id,
    );
  }

  ButtonNode changeToButtonNode({
    String? label,
    String? variant,
    String? size,
    ActionId? action,
    String? id,
  }) {
    return ButtonNode.fromTrusted(
      label: label,
      variant: variant,
      size: size,
      action: action,
      id: id ?? this.id,
    );
  }

  BadgeNode changeToBadgeNode({
    required String label,
    String? variant,
    String? id,
  }) {
    return BadgeNode.fromTrusted(
      label: label,
      variant: variant,
      id: id ?? this.id,
    );
  }

  TextNode changeToTextNode({
    required String text,
    String? style,
    String? align,
    String? id,
  }) {
    return TextNode.fromTrusted(
      text: text,
      style: style,
      align: align,
      id: id ?? this.id,
    );
  }

  CardNode changeToCardNode({
    String? title,
    String? description,
    required List<ShadNode> content,
    ShadNode? header,
    ShadNode? footer,
    String? id,
  }) {
    return CardNode.fromTrusted(
      title: title,
      description: description,
      content: content,
      header: header,
      footer: footer,
      id: id ?? this.id,
    );
  }

  CardHeaderNode changeToCardHeaderNode({
    String? title,
    String? description,
    String? id,
  }) {
    return CardHeaderNode.fromTrusted(
      title: title,
      description: description,
      id: id ?? this.id,
    );
  }

  CardFooterNode changeToCardFooterNode({
    required List<ShadNode> content,
    String? id,
  }) {
    return CardFooterNode.fromTrusted(content: content, id: id ?? this.id);
  }

  ProgressNode changeToProgressNode({
    required double value,
    bool? indeterminate,
    String? id,
  }) {
    return ProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      id: id ?? this.id,
    );
  }

  SeparatorNode changeToSeparatorNode({String? orientation, String? id}) {
    return SeparatorNode.fromTrusted(
      orientation: orientation,
      id: id ?? this.id,
    );
  }

  InputNode changeToInputNode({
    String? value,
    String? placeholder,
    String? label,
    String? helper,
    String? errorText,
    bool? enabled,
    bool? obscure,
    String? keyboard,
    ActionId? action,
    String? id,
  }) {
    return InputNode.fromTrusted(
      value: value,
      placeholder: placeholder,
      label: label,
      helper: helper,
      errorText: errorText,
      enabled: enabled,
      obscure: obscure,
      keyboard: keyboard,
      action: action,
      id: id ?? this.id,
    );
  }

  SelectNode changeToSelectNode({
    required List<SelectOptionNode> options,
    String? value,
    String? placeholder,
    String? label,
    bool? enabled,
    String? id,
  }) {
    return SelectNode.fromTrusted(
      options: options,
      value: value,
      placeholder: placeholder,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  SelectOptionNode changeToSelectOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return SelectOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  CheckboxNode changeToCheckboxNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return CheckboxNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  SwitchNode changeToSwitchNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return SwitchNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioGroupNode changeToRadioGroupNode({
    required List<RadioOptionNode> options,
    String? value,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return RadioGroupNode.fromTrusted(
      options: options,
      value: value,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioOptionNode changeToRadioOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return RadioOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  FormItemNode changeToFormItemNode({
    required String label,
    required ShadNode field,
    String? helper,
    String? errorText,
    bool? required_,
    String? id,
  }) {
    return FormItemNode.fromTrusted(
      label: label,
      field: field,
      helper: helper,
      errorText: errorText,
      required_: required_,
      id: id ?? this.id,
    );
  }

  TabsNode changeToTabsNode({
    required List<TabNode> tabs,
    required List<TabPaneNode> panes,
    String? value,
    ActionId? action,
    String? id,
  }) {
    return TabsNode.fromTrusted(
      tabs: tabs,
      panes: panes,
      value: value,
      action: action,
      id: id ?? this.id,
    );
  }

  TabNode changeToTabNode({
    required String value,
    required String label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return TabNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  TabPaneNode changeToTabPaneNode({
    required String value,
    required List<ShadNode> content,
    String? id,
  }) {
    return TabPaneNode.fromTrusted(
      value: value,
      content: content,
      id: id ?? this.id,
    );
  }

  TooltipNode changeToTooltipNode({
    required String message,
    ShadNode? child,
    String? id,
  }) {
    return TooltipNode.fromTrusted(
      message: message,
      child: child,
      id: id ?? this.id,
    );
  }

  SheetNode changeToSheetNode({
    String? side,
    String? title,
    String? description,
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return SheetNode.fromTrusted(
      side: side,
      title: title,
      description: description,
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  DialogNode changeToDialogNode({
    String? title,
    String? description,
    bool? open,
    required List<ButtonNode> actions,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return DialogNode.fromTrusted(
      title: title,
      description: description,
      open: open,
      actions: actions,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  PopoverNode changeToPopoverNode({
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return PopoverNode.fromTrusted(
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  ToastNode changeToToastNode({
    required String title,
    String? description,
    String? variant,
    ActionId? action,
    String? id,
  }) {
    return ToastNode.fromTrusted(
      title: title,
      description: description,
      variant: variant,
      action: action,
      id: id ?? this.id,
    );
  }

  RowNode changeToRowNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return RowNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  ColumnNode changeToColumnNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return ColumnNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  StackNode changeToStackNode({
    required List<ShadNode> children,
    String? alignment,
    String? id,
  }) {
    return StackNode.fromTrusted(
      children: children,
      alignment: alignment,
      id: id ?? this.id,
    );
  }

  PaddingNode changeToPaddingNode({
    required PaddingSpec padding,
    ShadNode? child,
    String? id,
  }) {
    return PaddingNode.fromTrusted(
      padding: padding,
      child: child,
      id: id ?? this.id,
    );
  }

  ExpandedNode changeToExpandedNode({
    required ShadNode child,
    int? flex,
    String? id,
  }) {
    return ExpandedNode.fromTrusted(
      child: child,
      flex: flex,
      id: id ?? this.id,
    );
  }

  SizedBoxNode changeToSizedBoxNode({
    ShadNode? child,
    double? width,
    double? height,
    String? id,
  }) {
    return SizedBoxNode.fromTrusted(
      child: child,
      width: width ?? this.width,
      height: height ?? this.height,
      id: id ?? this.id,
    );
  }

  ListViewNode changeToListViewNode({
    required List<ShadNode> children,
    double? spacing,
    bool? shrinkWrap,
    bool? reverse,
    String? id,
  }) {
    return ListViewNode.fromTrusted(
      children: children,
      spacing: spacing,
      shrinkWrap: shrinkWrap,
      reverse: reverse,
      id: id ?? this.id,
    );
  }

  IconNode changeToIconNode({
    required String name,
    double? size,
    String? style,
    String? id,
  }) {
    return IconNode.fromTrusted(
      name: name,
      size: size,
      style: style,
      id: id ?? this.id,
    );
  }
}

extension IconNodeMorphing on IconNode {
  UnknownNode changeToUnknownNode({
    required String widgetType,
    required Map<String, dynamic> raw,
    String? id,
  }) {
    return UnknownNode.fromTrusted(
      widgetType: widgetType,
      raw: raw,
      id: id ?? this.id,
    );
  }

  ButtonNode changeToButtonNode({
    String? label,
    String? variant,
    String? size,
    ActionId? action,
    String? id,
  }) {
    return ButtonNode.fromTrusted(
      label: label,
      variant: variant,
      size: size,
      action: action,
      id: id ?? this.id,
    );
  }

  BadgeNode changeToBadgeNode({
    required String label,
    String? variant,
    String? id,
  }) {
    return BadgeNode.fromTrusted(
      label: label,
      variant: variant,
      id: id ?? this.id,
    );
  }

  TextNode changeToTextNode({
    required String text,
    String? style,
    String? align,
    String? id,
  }) {
    return TextNode.fromTrusted(
      text: text,
      style: style ?? this.style,
      align: align,
      id: id ?? this.id,
    );
  }

  CardNode changeToCardNode({
    String? title,
    String? description,
    required List<ShadNode> content,
    ShadNode? header,
    ShadNode? footer,
    String? id,
  }) {
    return CardNode.fromTrusted(
      title: title,
      description: description,
      content: content,
      header: header,
      footer: footer,
      id: id ?? this.id,
    );
  }

  CardHeaderNode changeToCardHeaderNode({
    String? title,
    String? description,
    String? id,
  }) {
    return CardHeaderNode.fromTrusted(
      title: title,
      description: description,
      id: id ?? this.id,
    );
  }

  CardFooterNode changeToCardFooterNode({
    required List<ShadNode> content,
    String? id,
  }) {
    return CardFooterNode.fromTrusted(content: content, id: id ?? this.id);
  }

  ProgressNode changeToProgressNode({
    required double value,
    bool? indeterminate,
    String? id,
  }) {
    return ProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      id: id ?? this.id,
    );
  }

  SeparatorNode changeToSeparatorNode({String? orientation, String? id}) {
    return SeparatorNode.fromTrusted(
      orientation: orientation,
      id: id ?? this.id,
    );
  }

  InputNode changeToInputNode({
    String? value,
    String? placeholder,
    String? label,
    String? helper,
    String? errorText,
    bool? enabled,
    bool? obscure,
    String? keyboard,
    ActionId? action,
    String? id,
  }) {
    return InputNode.fromTrusted(
      value: value,
      placeholder: placeholder,
      label: label,
      helper: helper,
      errorText: errorText,
      enabled: enabled,
      obscure: obscure,
      keyboard: keyboard,
      action: action,
      id: id ?? this.id,
    );
  }

  SelectNode changeToSelectNode({
    required List<SelectOptionNode> options,
    String? value,
    String? placeholder,
    String? label,
    bool? enabled,
    String? id,
  }) {
    return SelectNode.fromTrusted(
      options: options,
      value: value,
      placeholder: placeholder,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  SelectOptionNode changeToSelectOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return SelectOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  CheckboxNode changeToCheckboxNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return CheckboxNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  SwitchNode changeToSwitchNode({
    bool? value,
    String? label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return SwitchNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioGroupNode changeToRadioGroupNode({
    required List<RadioOptionNode> options,
    String? value,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return RadioGroupNode.fromTrusted(
      options: options,
      value: value,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  RadioOptionNode changeToRadioOptionNode({
    required String value,
    required String label,
    bool? enabled,
    String? id,
  }) {
    return RadioOptionNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      id: id ?? this.id,
    );
  }

  FormItemNode changeToFormItemNode({
    required String label,
    required ShadNode field,
    String? helper,
    String? errorText,
    bool? required_,
    String? id,
  }) {
    return FormItemNode.fromTrusted(
      label: label,
      field: field,
      helper: helper,
      errorText: errorText,
      required_: required_,
      id: id ?? this.id,
    );
  }

  TabsNode changeToTabsNode({
    required List<TabNode> tabs,
    required List<TabPaneNode> panes,
    String? value,
    ActionId? action,
    String? id,
  }) {
    return TabsNode.fromTrusted(
      tabs: tabs,
      panes: panes,
      value: value,
      action: action,
      id: id ?? this.id,
    );
  }

  TabNode changeToTabNode({
    required String value,
    required String label,
    bool? enabled,
    ActionId? action,
    String? id,
  }) {
    return TabNode.fromTrusted(
      value: value,
      label: label,
      enabled: enabled,
      action: action,
      id: id ?? this.id,
    );
  }

  TabPaneNode changeToTabPaneNode({
    required String value,
    required List<ShadNode> content,
    String? id,
  }) {
    return TabPaneNode.fromTrusted(
      value: value,
      content: content,
      id: id ?? this.id,
    );
  }

  TooltipNode changeToTooltipNode({
    required String message,
    ShadNode? child,
    String? id,
  }) {
    return TooltipNode.fromTrusted(
      message: message,
      child: child,
      id: id ?? this.id,
    );
  }

  SheetNode changeToSheetNode({
    String? side,
    String? title,
    String? description,
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return SheetNode.fromTrusted(
      side: side,
      title: title,
      description: description,
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  DialogNode changeToDialogNode({
    String? title,
    String? description,
    bool? open,
    required List<ButtonNode> actions,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return DialogNode.fromTrusted(
      title: title,
      description: description,
      open: open,
      actions: actions,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  PopoverNode changeToPopoverNode({
    bool? open,
    required List<ShadNode> content,
    ShadNode? trigger,
    ActionId? action,
    String? id,
  }) {
    return PopoverNode.fromTrusted(
      open: open,
      content: content,
      trigger: trigger,
      action: action,
      id: id ?? this.id,
    );
  }

  ToastNode changeToToastNode({
    required String title,
    String? description,
    String? variant,
    ActionId? action,
    String? id,
  }) {
    return ToastNode.fromTrusted(
      title: title,
      description: description,
      variant: variant,
      action: action,
      id: id ?? this.id,
    );
  }

  RowNode changeToRowNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return RowNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  ColumnNode changeToColumnNode({
    required List<ShadNode> children,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    String? id,
  }) {
    return ColumnNode.fromTrusted(
      children: children,
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      gap: gap,
      id: id ?? this.id,
    );
  }

  StackNode changeToStackNode({
    required List<ShadNode> children,
    String? alignment,
    String? id,
  }) {
    return StackNode.fromTrusted(
      children: children,
      alignment: alignment,
      id: id ?? this.id,
    );
  }

  PaddingNode changeToPaddingNode({
    required PaddingSpec padding,
    ShadNode? child,
    String? id,
  }) {
    return PaddingNode.fromTrusted(
      padding: padding,
      child: child,
      id: id ?? this.id,
    );
  }

  ExpandedNode changeToExpandedNode({
    required ShadNode child,
    int? flex,
    String? id,
  }) {
    return ExpandedNode.fromTrusted(
      child: child,
      flex: flex,
      id: id ?? this.id,
    );
  }

  SizedBoxNode changeToSizedBoxNode({
    ShadNode? child,
    double? width,
    double? height,
    String? id,
  }) {
    return SizedBoxNode.fromTrusted(
      child: child,
      width: width,
      height: height,
      id: id ?? this.id,
    );
  }

  ListViewNode changeToListViewNode({
    required List<ShadNode> children,
    double? spacing,
    bool? shrinkWrap,
    bool? reverse,
    String? id,
  }) {
    return ListViewNode.fromTrusted(
      children: children,
      spacing: spacing,
      shrinkWrap: shrinkWrap,
      reverse: reverse,
      id: id ?? this.id,
    );
  }

  ImageNode changeToImageNode({
    required String src,
    String? fit,
    double? width,
    double? height,
    String? alt,
    String? id,
  }) {
    return ImageNode.fromTrusted(
      src: src,
      fit: fit,
      width: width,
      height: height,
      alt: alt,
      id: id ?? this.id,
    );
  }
}
