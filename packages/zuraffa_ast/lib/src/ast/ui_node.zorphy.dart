// dart format width=80
part of 'ui_node.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

sealed class UiNode implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const UiNode();

  static const ZorphyValueDescriptor<UiNode> descriptor = _UiNodeDescriptor._();

  static const String contractIdPointer = '/contractId';

  static const String visibleWhenPointer = '/visibleWhen';

  static const String stylePointer = '/style';

  static const String mainAxisAlignmentPointer = '/mainAxisAlignment';

  static const String crossAxisAlignmentPointer = '/crossAxisAlignment';

  static const String childrenPointer = '/children';

  static const String gapPointer = '/gap';

  static const String flexPointer = '/flex';

  static const String paddingPointer = '/padding';

  static const String alignmentPointer = '/alignment';

  static const String fitPointer = '/fit';

  static const String crossAxisCountPointer = '/crossAxisCount';

  static const String mainAxisSpacingPointer = '/mainAxisSpacing';

  static const String crossAxisSpacingPointer = '/crossAxisSpacing';

  static const String childAspectRatioPointer = '/childAspectRatio';

  static const String elevationPointer = '/elevation';

  static const String axisPointer = '/axis';

  static const String appBarPointer = '/appBar';

  static const String bodyPointer = '/body';

  static const String bottomBarPointer = '/bottomBar';

  static const String drawerPointer = '/drawer';

  static const String railPointer = '/rail';

  static const String textPointer = '/text';

  static const String templatePointer = '/template';

  static const String bindPointer = '/bind';

  static const String variantPointer = '/variant';

  static const String srcPointer = '/src';

  static const String altPointer = '/alt';

  static const String widthPointer = '/width';

  static const String heightPointer = '/height';

  static const String sizePointer = '/size';

  static const String pricePointer = '/price';

  static const String compareAtPricePointer = '/compareAtPrice';

  static const String currencyPointer = '/currency';

  static const String compareAtBindPointer = '/compareAtBind';

  static const String iconPointer = '/icon';

  static const String valuePointer = '/value';

  static const String indeterminatePointer = '/indeterminate';

  static const String enabledPointer = '/enabled';

  static const String enabledWhenPointer = '/enabledWhen';

  static const String interactiveTypePointer = '/interactiveType';

  static const String labelPointer = '/label';

  static const String valueTypePointer = '/valueType';

  static const String placeholderPointer = '/placeholder';

  static const String helperTextPointer = '/helperText';

  static const String optionsPointer = '/options';

  static const String minPointer = '/min';

  static const String maxPointer = '/max';

  static const String stepPointer = '/step';

  static const String onTapIntentPointer = '/onTapIntent';

  static const String onSubmittedIntentPointer = '/onSubmittedIntent';

  static const String itemsPointer = '/items';

  static const String collectionTypePointer = '/collectionType';

  static const String entityTypePointer = '/entityType';

  static const String itemTemplatePointer = '/itemTemplate';

  static const String columnsPointer = '/columns';

  static const String sortIntentPointer = '/sortIntent';

  static const String onRowTapIntentPointer = '/onRowTapIntent';

  static const String slotNamePointer = '/slotName';

  static const String slotParamsPointer = '/slotParams';

  static const String loadingNodePointer = '/loadingNode';

  static const String errorNodePointer = '/errorNode';

  static const String contentNodePointer = '/contentNode';

  static const String retryIntentPointer = '/retryIntent';

  String get contractId;
  String? get visibleWhen;
  UiStyle? get style;
  static ZorphyBoundaryResult<UiNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final Object? tag = raw['nodeType'];
    if (tag is String) {
      switch (tag) {
        case 'zfa_column_node':
          return ZfaColumnNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<UiNode>>(
            (value) => BoundaryOk<UiNode>(value),
            (error) => BoundaryErr<UiNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'zfa_row_node':
          return ZfaRowNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<UiNode>>(
            (value) => BoundaryOk<UiNode>(value),
            (error) => BoundaryErr<UiNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'zfa_stack_node':
          return ZfaStackNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<UiNode>>(
            (value) => BoundaryOk<UiNode>(value),
            (error) => BoundaryErr<UiNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'zfa_grid_node':
          return ZfaGridNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<UiNode>>(
            (value) => BoundaryOk<UiNode>(value),
            (error) => BoundaryErr<UiNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'zfa_card_node':
          return ZfaCardNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<UiNode>>(
            (value) => BoundaryOk<UiNode>(value),
            (error) => BoundaryErr<UiNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'zfa_scroll_node':
          return ZfaScrollNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<UiNode>>(
            (value) => BoundaryOk<UiNode>(value),
            (error) => BoundaryErr<UiNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'zfa_responsive_scaffold_node':
          return ZfaResponsiveScaffoldNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<UiNode>>(
            (value) => BoundaryOk<UiNode>(value),
            (error) => BoundaryErr<UiNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'zfa_text_node':
          return ZfaTextNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<UiNode>>(
            (value) => BoundaryOk<UiNode>(value),
            (error) => BoundaryErr<UiNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'zfa_badge_node':
          return ZfaBadgeNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<UiNode>>(
            (value) => BoundaryOk<UiNode>(value),
            (error) => BoundaryErr<UiNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'zfa_image_node':
          return ZfaImageNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<UiNode>>(
            (value) => BoundaryOk<UiNode>(value),
            (error) => BoundaryErr<UiNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'zfa_price_tag_node':
          return ZfaPriceTagNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<UiNode>>(
            (value) => BoundaryOk<UiNode>(value),
            (error) => BoundaryErr<UiNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'zfa_icon_node':
          return ZfaIconNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<UiNode>>(
            (value) => BoundaryOk<UiNode>(value),
            (error) => BoundaryErr<UiNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'zfa_progress_node':
          return ZfaProgressNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<UiNode>>(
            (value) => BoundaryOk<UiNode>(value),
            (error) => BoundaryErr<UiNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'interactive_ui_node':
          return InteractiveUiNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<UiNode>>(
            (value) => BoundaryOk<UiNode>(value),
            (error) => BoundaryErr<UiNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'collection_ui_node':
          return CollectionUiNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<UiNode>>(
            (value) => BoundaryOk<UiNode>(value),
            (error) => BoundaryErr<UiNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'slot_ui_node':
          return SlotUiNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<UiNode>>(
            (value) => BoundaryOk<UiNode>(value),
            (error) => BoundaryErr<UiNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'async_boundary_ui_node':
          return AsyncBoundaryUiNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<UiNode>>(
            (value) => BoundaryOk<UiNode>(value),
            (error) => BoundaryErr<UiNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
      }
    }
    return BoundaryErr<UiNode>(
      targetType: 'UiNode',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/nodeType',
          expected:
              'String (one of: zfa_column_node, zfa_row_node, zfa_stack_node, zfa_grid_node, zfa_card_node, zfa_scroll_node, zfa_responsive_scaffold_node, zfa_text_node, zfa_badge_node, zfa_image_node, zfa_price_tag_node, zfa_icon_node, zfa_progress_node, interactive_ui_node, collection_ui_node, slot_ui_node, async_boundary_ui_node)',
          actual: _boundaryDescribe(tag),
        ),
      ],
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    final value = this;
    if (value is ZfaColumnNode)
      return value.toWire(depth: depth, maxDepth: maxDepth);
    if (value is ZfaRowNode)
      return value.toWire(depth: depth, maxDepth: maxDepth);
    if (value is ZfaStackNode)
      return value.toWire(depth: depth, maxDepth: maxDepth);
    if (value is ZfaGridNode)
      return value.toWire(depth: depth, maxDepth: maxDepth);
    if (value is ZfaCardNode)
      return value.toWire(depth: depth, maxDepth: maxDepth);
    if (value is ZfaScrollNode)
      return value.toWire(depth: depth, maxDepth: maxDepth);
    if (value is ZfaResponsiveScaffoldNode)
      return value.toWire(depth: depth, maxDepth: maxDepth);
    if (value is ZfaTextNode)
      return value.toWire(depth: depth, maxDepth: maxDepth);
    if (value is ZfaBadgeNode)
      return value.toWire(depth: depth, maxDepth: maxDepth);
    if (value is ZfaImageNode)
      return value.toWire(depth: depth, maxDepth: maxDepth);
    if (value is ZfaPriceTagNode)
      return value.toWire(depth: depth, maxDepth: maxDepth);
    if (value is ZfaIconNode)
      return value.toWire(depth: depth, maxDepth: maxDepth);
    if (value is ZfaProgressNode)
      return value.toWire(depth: depth, maxDepth: maxDepth);
    if (value is InteractiveUiNode)
      return value.toWire(depth: depth, maxDepth: maxDepth);
    if (value is CollectionUiNode)
      return value.toWire(depth: depth, maxDepth: maxDepth);
    if (value is SlotUiNode)
      return value.toWire(depth: depth, maxDepth: maxDepth);
    if (value is AsyncBoundaryUiNode)
      return value.toWire(depth: depth, maxDepth: maxDepth);
    return <String, Object?>{'nodeType': '$runtimeType'};
  }

  static ZorphyBoundaryResult<UiNode> fromJson(Map<String, dynamic> json) {
    return UiNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [UiNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<UiNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      contractIdPointer => ZorphyLens<UiNode, Object?>(
        path: contractIdPointer,
        get: (root) => root.contractId,
        set: (root, value) => switch (root) {
          ZfaColumnNode _node => _node.copyWith(contractId: value as String),
          ZfaRowNode _node => _node.copyWith(contractId: value as String),
          ZfaStackNode _node => _node.copyWith(contractId: value as String),
          ZfaGridNode _node => _node.copyWith(contractId: value as String),
          ZfaCardNode _node => _node.copyWith(contractId: value as String),
          ZfaScrollNode _node => _node.copyWith(contractId: value as String),
          ZfaResponsiveScaffoldNode _node => _node.copyWith(
            contractId: value as String,
          ),
          ZfaTextNode _node => _node.copyWith(contractId: value as String),
          ZfaBadgeNode _node => _node.copyWith(contractId: value as String),
          ZfaImageNode _node => _node.copyWith(contractId: value as String),
          ZfaPriceTagNode _node => _node.copyWith(contractId: value as String),
          ZfaIconNode _node => _node.copyWith(contractId: value as String),
          ZfaProgressNode _node => _node.copyWith(contractId: value as String),
          InteractiveUiNode _node => _node.copyWith(
            contractId: value as String,
          ),
          CollectionUiNode _node => _node.copyWith(contractId: value as String),
          SlotUiNode _node => _node.copyWith(contractId: value as String),
          AsyncBoundaryUiNode _node => _node.copyWith(
            contractId: value as String,
          ),
        },
      ),
      visibleWhenPointer => ZorphyLens<UiNode, Object?>(
        path: visibleWhenPointer,
        get: (root) => root.visibleWhen,
        set: (root, value) => switch (root) {
          ZfaColumnNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaRowNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaStackNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaGridNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaCardNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaScrollNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaResponsiveScaffoldNode _node => _node.copyWith(
            visibleWhen: value as String?,
          ),
          ZfaTextNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaBadgeNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaImageNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaPriceTagNode _node => _node.copyWith(
            visibleWhen: value as String?,
          ),
          ZfaIconNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaProgressNode _node => _node.copyWith(
            visibleWhen: value as String?,
          ),
          InteractiveUiNode _node => _node.copyWith(
            visibleWhen: value as String?,
          ),
          CollectionUiNode _node => _node.copyWith(
            visibleWhen: value as String?,
          ),
          SlotUiNode _node => _node.copyWith(visibleWhen: value as String?),
          AsyncBoundaryUiNode _node => _node.copyWith(
            visibleWhen: value as String?,
          ),
        },
      ),
      stylePointer => ZorphyLens<UiNode, Object?>(
        path: stylePointer,
        get: (root) => root.style,
        set: (root, value) => switch (root) {
          ZfaColumnNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaRowNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaStackNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaGridNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaCardNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaScrollNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaResponsiveScaffoldNode _node => _node.copyWith(
            style: value as UiStyle?,
          ),
          ZfaTextNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaBadgeNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaImageNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaPriceTagNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaIconNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaProgressNode _node => _node.copyWith(style: value as UiStyle?),
          InteractiveUiNode _node => _node.copyWith(style: value as UiStyle?),
          CollectionUiNode _node => _node.copyWith(style: value as UiStyle?),
          SlotUiNode _node => _node.copyWith(style: value as UiStyle?),
          AsyncBoundaryUiNode _node => _node.copyWith(style: value as UiStyle?),
        },
      ),
      mainAxisAlignmentPointer => ZorphyLens<UiNode, Object?>(
        path: mainAxisAlignmentPointer,
        get: (root) => switch (root) {
          ZfaColumnNode _node => _node.mainAxisAlignment,
          ZfaRowNode _node => _node.mainAxisAlignment,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaColumnNode _node => _node.copyWith(
            mainAxisAlignment: value as String?,
          ),
          ZfaRowNode _node => _node.copyWith(
            mainAxisAlignment: value as String?,
          ),
          _ => root,
        },
      ),
      crossAxisAlignmentPointer => ZorphyLens<UiNode, Object?>(
        path: crossAxisAlignmentPointer,
        get: (root) => switch (root) {
          ZfaColumnNode _node => _node.crossAxisAlignment,
          ZfaRowNode _node => _node.crossAxisAlignment,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaColumnNode _node => _node.copyWith(
            crossAxisAlignment: value as String?,
          ),
          ZfaRowNode _node => _node.copyWith(
            crossAxisAlignment: value as String?,
          ),
          _ => root,
        },
      ),
      childrenPointer => ZorphyLens<UiNode, Object?>(
        path: childrenPointer,
        get: (root) => switch (root) {
          ZfaColumnNode _node => _node.children,
          ZfaRowNode _node => _node.children,
          ZfaStackNode _node => _node.children,
          ZfaGridNode _node => _node.children,
          ZfaCardNode _node => _node.children,
          ZfaScrollNode _node => _node.children,
          ZfaResponsiveScaffoldNode _node => _node.children,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaColumnNode _node => _node.copyWith(
            children: value as List<UiNode>,
          ),
          ZfaRowNode _node => _node.copyWith(children: value as List<UiNode>),
          ZfaStackNode _node => _node.copyWith(children: value as List<UiNode>),
          ZfaGridNode _node => _node.copyWith(children: value as List<UiNode>),
          ZfaCardNode _node => _node.copyWith(children: value as List<UiNode>),
          ZfaScrollNode _node => _node.copyWith(
            children: value as List<UiNode>,
          ),
          ZfaResponsiveScaffoldNode _node => _node.copyWith(
            children: value as List<UiNode>,
          ),
          _ => root,
        },
      ),
      gapPointer => ZorphyLens<UiNode, Object?>(
        path: gapPointer,
        get: (root) => switch (root) {
          ZfaColumnNode _node => _node.gap,
          ZfaRowNode _node => _node.gap,
          ZfaStackNode _node => _node.gap,
          ZfaGridNode _node => _node.gap,
          ZfaCardNode _node => _node.gap,
          ZfaScrollNode _node => _node.gap,
          ZfaResponsiveScaffoldNode _node => _node.gap,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaColumnNode _node => _node.copyWith(gap: value as double?),
          ZfaRowNode _node => _node.copyWith(gap: value as double?),
          ZfaStackNode _node => _node.copyWith(gap: value as double?),
          ZfaGridNode _node => _node.copyWith(gap: value as double?),
          ZfaCardNode _node => _node.copyWith(gap: value as double?),
          ZfaScrollNode _node => _node.copyWith(gap: value as double?),
          ZfaResponsiveScaffoldNode _node => _node.copyWith(
            gap: value as double?,
          ),
          _ => root,
        },
      ),
      flexPointer => ZorphyLens<UiNode, Object?>(
        path: flexPointer,
        get: (root) => switch (root) {
          ZfaColumnNode _node => _node.flex,
          ZfaRowNode _node => _node.flex,
          ZfaStackNode _node => _node.flex,
          ZfaGridNode _node => _node.flex,
          ZfaCardNode _node => _node.flex,
          ZfaScrollNode _node => _node.flex,
          ZfaResponsiveScaffoldNode _node => _node.flex,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaColumnNode _node => _node.copyWith(flex: value as int?),
          ZfaRowNode _node => _node.copyWith(flex: value as int?),
          ZfaStackNode _node => _node.copyWith(flex: value as int?),
          ZfaGridNode _node => _node.copyWith(flex: value as int?),
          ZfaCardNode _node => _node.copyWith(flex: value as int?),
          ZfaScrollNode _node => _node.copyWith(flex: value as int?),
          ZfaResponsiveScaffoldNode _node => _node.copyWith(
            flex: value as int?,
          ),
          _ => root,
        },
      ),
      paddingPointer => ZorphyLens<UiNode, Object?>(
        path: paddingPointer,
        get: (root) => switch (root) {
          ZfaColumnNode _node => _node.padding,
          ZfaRowNode _node => _node.padding,
          ZfaStackNode _node => _node.padding,
          ZfaGridNode _node => _node.padding,
          ZfaCardNode _node => _node.padding,
          ZfaScrollNode _node => _node.padding,
          ZfaResponsiveScaffoldNode _node => _node.padding,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaColumnNode _node => _node.copyWith(padding: value as double?),
          ZfaRowNode _node => _node.copyWith(padding: value as double?),
          ZfaStackNode _node => _node.copyWith(padding: value as double?),
          ZfaGridNode _node => _node.copyWith(padding: value as double?),
          ZfaCardNode _node => _node.copyWith(padding: value as double?),
          ZfaScrollNode _node => _node.copyWith(padding: value as double?),
          ZfaResponsiveScaffoldNode _node => _node.copyWith(
            padding: value as double?,
          ),
          _ => root,
        },
      ),
      alignmentPointer => ZorphyLens<UiNode, Object?>(
        path: alignmentPointer,
        get: (root) => switch (root) {
          ZfaStackNode _node => _node.alignment,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaStackNode _node => _node.copyWith(alignment: value as String?),
          _ => root,
        },
      ),
      fitPointer => ZorphyLens<UiNode, Object?>(
        path: fitPointer,
        get: (root) => switch (root) {
          ZfaStackNode _node => _node.fit,
          ZfaImageNode _node => _node.fit,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaStackNode _node => _node.copyWith(fit: value as String?),
          ZfaImageNode _node => _node.copyWith(fit: value as String?),
          _ => root,
        },
      ),
      crossAxisCountPointer => ZorphyLens<UiNode, Object?>(
        path: crossAxisCountPointer,
        get: (root) => switch (root) {
          ZfaGridNode _node => _node.crossAxisCount,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaGridNode _node => _node.copyWith(crossAxisCount: value as int?),
          _ => root,
        },
      ),
      mainAxisSpacingPointer => ZorphyLens<UiNode, Object?>(
        path: mainAxisSpacingPointer,
        get: (root) => switch (root) {
          ZfaGridNode _node => _node.mainAxisSpacing,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaGridNode _node => _node.copyWith(
            mainAxisSpacing: value as double?,
          ),
          _ => root,
        },
      ),
      crossAxisSpacingPointer => ZorphyLens<UiNode, Object?>(
        path: crossAxisSpacingPointer,
        get: (root) => switch (root) {
          ZfaGridNode _node => _node.crossAxisSpacing,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaGridNode _node => _node.copyWith(
            crossAxisSpacing: value as double?,
          ),
          _ => root,
        },
      ),
      childAspectRatioPointer => ZorphyLens<UiNode, Object?>(
        path: childAspectRatioPointer,
        get: (root) => switch (root) {
          ZfaGridNode _node => _node.childAspectRatio,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaGridNode _node => _node.copyWith(
            childAspectRatio: value as double?,
          ),
          _ => root,
        },
      ),
      elevationPointer => ZorphyLens<UiNode, Object?>(
        path: elevationPointer,
        get: (root) => switch (root) {
          ZfaCardNode _node => _node.elevation,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaCardNode _node => _node.copyWith(elevation: value as double?),
          _ => root,
        },
      ),
      axisPointer => ZorphyLens<UiNode, Object?>(
        path: axisPointer,
        get: (root) => switch (root) {
          ZfaScrollNode _node => _node.axis,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaScrollNode _node => _node.copyWith(axis: value as String?),
          _ => root,
        },
      ),
      appBarPointer => ZorphyLens<UiNode, Object?>(
        path: appBarPointer,
        get: (root) => switch (root) {
          ZfaResponsiveScaffoldNode _node => _node.appBar,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaResponsiveScaffoldNode _node => _node.copyWith(
            appBar: value as UiNode?,
          ),
          _ => root,
        },
      ),
      bodyPointer => ZorphyLens<UiNode, Object?>(
        path: bodyPointer,
        get: (root) => switch (root) {
          ZfaResponsiveScaffoldNode _node => _node.body,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaResponsiveScaffoldNode _node => _node.copyWith(
            body: value as UiNode?,
          ),
          _ => root,
        },
      ),
      bottomBarPointer => ZorphyLens<UiNode, Object?>(
        path: bottomBarPointer,
        get: (root) => switch (root) {
          ZfaResponsiveScaffoldNode _node => _node.bottomBar,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaResponsiveScaffoldNode _node => _node.copyWith(
            bottomBar: value as UiNode?,
          ),
          _ => root,
        },
      ),
      drawerPointer => ZorphyLens<UiNode, Object?>(
        path: drawerPointer,
        get: (root) => switch (root) {
          ZfaResponsiveScaffoldNode _node => _node.drawer,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaResponsiveScaffoldNode _node => _node.copyWith(
            drawer: value as UiNode?,
          ),
          _ => root,
        },
      ),
      railPointer => ZorphyLens<UiNode, Object?>(
        path: railPointer,
        get: (root) => switch (root) {
          ZfaResponsiveScaffoldNode _node => _node.rail,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaResponsiveScaffoldNode _node => _node.copyWith(
            rail: value as UiNode?,
          ),
          _ => root,
        },
      ),
      textPointer => ZorphyLens<UiNode, Object?>(
        path: textPointer,
        get: (root) => switch (root) {
          ZfaTextNode _node => _node.text,
          ZfaBadgeNode _node => _node.text,
          ZfaIconNode _node => _node.text,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaTextNode _node => _node.copyWith(text: value as String?),
          ZfaBadgeNode _node => _node.copyWith(text: value as String?),
          ZfaIconNode _node => _node.copyWith(text: value as String?),
          _ => root,
        },
      ),
      templatePointer => ZorphyLens<UiNode, Object?>(
        path: templatePointer,
        get: (root) => switch (root) {
          ZfaTextNode _node => _node.template,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaTextNode _node => _node.copyWith(template: value as String?),
          _ => root,
        },
      ),
      bindPointer => ZorphyLens<UiNode, Object?>(
        path: bindPointer,
        get: (root) => switch (root) {
          ZfaTextNode _node => _node.bind,
          ZfaBadgeNode _node => _node.bind,
          ZfaImageNode _node => _node.bind,
          ZfaPriceTagNode _node => _node.bind,
          ZfaIconNode _node => _node.bind,
          ZfaProgressNode _node => _node.bind,
          InteractiveUiNode _node => _node.bind,
          CollectionUiNode _node => _node.bind,
          AsyncBoundaryUiNode _node => _node.bind,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaTextNode _node => _node.copyWith(bind: value as String?),
          ZfaBadgeNode _node => _node.copyWith(bind: value as String?),
          ZfaImageNode _node => _node.copyWith(bind: value as String?),
          ZfaPriceTagNode _node => _node.copyWith(bind: value as String?),
          ZfaIconNode _node => _node.copyWith(bind: value as String?),
          ZfaProgressNode _node => _node.copyWith(bind: value as String?),
          InteractiveUiNode _node => _node.copyWith(bind: value as String?),
          CollectionUiNode _node => _node.copyWith(bind: value as String?),
          AsyncBoundaryUiNode _node => _node.copyWith(bind: value as String),
          _ => root,
        },
      ),
      variantPointer => ZorphyLens<UiNode, Object?>(
        path: variantPointer,
        get: (root) => switch (root) {
          ZfaBadgeNode _node => _node.variant,
          ZfaIconNode _node => _node.variant,
          InteractiveUiNode _node => _node.variant,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaBadgeNode _node => _node.copyWith(variant: value as String?),
          ZfaIconNode _node => _node.copyWith(variant: value as String?),
          InteractiveUiNode _node => _node.copyWith(variant: value as String?),
          _ => root,
        },
      ),
      srcPointer => ZorphyLens<UiNode, Object?>(
        path: srcPointer,
        get: (root) => switch (root) {
          ZfaImageNode _node => _node.src,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaImageNode _node => _node.copyWith(src: value as String?),
          _ => root,
        },
      ),
      altPointer => ZorphyLens<UiNode, Object?>(
        path: altPointer,
        get: (root) => switch (root) {
          ZfaImageNode _node => _node.alt,
          ZfaIconNode _node => _node.alt,
          ZfaProgressNode _node => _node.alt,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaImageNode _node => _node.copyWith(alt: value as String?),
          ZfaIconNode _node => _node.copyWith(alt: value as String?),
          ZfaProgressNode _node => _node.copyWith(alt: value as String?),
          _ => root,
        },
      ),
      widthPointer => ZorphyLens<UiNode, Object?>(
        path: widthPointer,
        get: (root) => switch (root) {
          ZfaImageNode _node => _node.width,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaImageNode _node => _node.copyWith(width: value as double?),
          _ => root,
        },
      ),
      heightPointer => ZorphyLens<UiNode, Object?>(
        path: heightPointer,
        get: (root) => switch (root) {
          ZfaImageNode _node => _node.height,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaImageNode _node => _node.copyWith(height: value as double?),
          _ => root,
        },
      ),
      sizePointer => ZorphyLens<UiNode, Object?>(
        path: sizePointer,
        get: (root) => switch (root) {
          ZfaImageNode _node => _node.size,
          ZfaIconNode _node => _node.size,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaImageNode _node => _node.copyWith(size: value as double?),
          ZfaIconNode _node => _node.copyWith(size: value as double?),
          _ => root,
        },
      ),
      pricePointer => ZorphyLens<UiNode, Object?>(
        path: pricePointer,
        get: (root) => switch (root) {
          ZfaPriceTagNode _node => _node.price,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaPriceTagNode _node => _node.copyWith(price: value as double?),
          _ => root,
        },
      ),
      compareAtPricePointer => ZorphyLens<UiNode, Object?>(
        path: compareAtPricePointer,
        get: (root) => switch (root) {
          ZfaPriceTagNode _node => _node.compareAtPrice,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaPriceTagNode _node => _node.copyWith(
            compareAtPrice: value as double?,
          ),
          _ => root,
        },
      ),
      currencyPointer => ZorphyLens<UiNode, Object?>(
        path: currencyPointer,
        get: (root) => switch (root) {
          ZfaPriceTagNode _node => _node.currency,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaPriceTagNode _node => _node.copyWith(currency: value as String?),
          _ => root,
        },
      ),
      compareAtBindPointer => ZorphyLens<UiNode, Object?>(
        path: compareAtBindPointer,
        get: (root) => switch (root) {
          ZfaPriceTagNode _node => _node.compareAtBind,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaPriceTagNode _node => _node.copyWith(
            compareAtBind: value as String?,
          ),
          _ => root,
        },
      ),
      iconPointer => ZorphyLens<UiNode, Object?>(
        path: iconPointer,
        get: (root) => switch (root) {
          ZfaIconNode _node => _node.icon,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaIconNode _node => _node.copyWith(icon: value as String?),
          _ => root,
        },
      ),
      valuePointer => ZorphyLens<UiNode, Object?>(
        path: valuePointer,
        get: (root) => switch (root) {
          ZfaProgressNode _node => _node.value,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaProgressNode _node => _node.copyWith(value: value as double?),
          _ => root,
        },
      ),
      indeterminatePointer => ZorphyLens<UiNode, Object?>(
        path: indeterminatePointer,
        get: (root) => switch (root) {
          ZfaProgressNode _node => _node.indeterminate,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaProgressNode _node => _node.copyWith(
            indeterminate: value as bool?,
          ),
          _ => root,
        },
      ),
      enabledPointer => ZorphyLens<UiNode, Object?>(
        path: enabledPointer,
        get: (root) => switch (root) {
          InteractiveUiNode _node => _node.enabled,
          _ => null,
        },
        set: (root, value) => switch (root) {
          InteractiveUiNode _node => _node.copyWith(enabled: value as bool),
          _ => root,
        },
      ),
      enabledWhenPointer => ZorphyLens<UiNode, Object?>(
        path: enabledWhenPointer,
        get: (root) => switch (root) {
          InteractiveUiNode _node => _node.enabledWhen,
          _ => null,
        },
        set: (root, value) => switch (root) {
          InteractiveUiNode _node => _node.copyWith(
            enabledWhen: value as String?,
          ),
          _ => root,
        },
      ),
      interactiveTypePointer => ZorphyLens<UiNode, Object?>(
        path: interactiveTypePointer,
        get: (root) => switch (root) {
          InteractiveUiNode _node => _node.interactiveType,
          _ => null,
        },
        set: (root, value) => switch (root) {
          InteractiveUiNode _node => _node.copyWith(
            interactiveType: value as String?,
          ),
          _ => root,
        },
      ),
      labelPointer => ZorphyLens<UiNode, Object?>(
        path: labelPointer,
        get: (root) => switch (root) {
          InteractiveUiNode _node => _node.label,
          _ => null,
        },
        set: (root, value) => switch (root) {
          InteractiveUiNode _node => _node.copyWith(label: value as String?),
          _ => root,
        },
      ),
      valueTypePointer => ZorphyLens<UiNode, Object?>(
        path: valueTypePointer,
        get: (root) => switch (root) {
          InteractiveUiNode _node => _node.valueType,
          _ => null,
        },
        set: (root, value) => switch (root) {
          InteractiveUiNode _node => _node.copyWith(
            valueType: value as String?,
          ),
          _ => root,
        },
      ),
      placeholderPointer => ZorphyLens<UiNode, Object?>(
        path: placeholderPointer,
        get: (root) => switch (root) {
          InteractiveUiNode _node => _node.placeholder,
          _ => null,
        },
        set: (root, value) => switch (root) {
          InteractiveUiNode _node => _node.copyWith(
            placeholder: value as String?,
          ),
          _ => root,
        },
      ),
      helperTextPointer => ZorphyLens<UiNode, Object?>(
        path: helperTextPointer,
        get: (root) => switch (root) {
          InteractiveUiNode _node => _node.helperText,
          _ => null,
        },
        set: (root, value) => switch (root) {
          InteractiveUiNode _node => _node.copyWith(
            helperText: value as String?,
          ),
          _ => root,
        },
      ),
      optionsPointer => ZorphyLens<UiNode, Object?>(
        path: optionsPointer,
        get: (root) => switch (root) {
          InteractiveUiNode _node => _node.options,
          _ => null,
        },
        set: (root, value) => switch (root) {
          InteractiveUiNode _node => _node.copyWith(
            options: value as List<String>?,
          ),
          _ => root,
        },
      ),
      minPointer => ZorphyLens<UiNode, Object?>(
        path: minPointer,
        get: (root) => switch (root) {
          InteractiveUiNode _node => _node.min,
          _ => null,
        },
        set: (root, value) => switch (root) {
          InteractiveUiNode _node => _node.copyWith(min: value as double?),
          _ => root,
        },
      ),
      maxPointer => ZorphyLens<UiNode, Object?>(
        path: maxPointer,
        get: (root) => switch (root) {
          InteractiveUiNode _node => _node.max,
          _ => null,
        },
        set: (root, value) => switch (root) {
          InteractiveUiNode _node => _node.copyWith(max: value as double?),
          _ => root,
        },
      ),
      stepPointer => ZorphyLens<UiNode, Object?>(
        path: stepPointer,
        get: (root) => switch (root) {
          InteractiveUiNode _node => _node.step,
          _ => null,
        },
        set: (root, value) => switch (root) {
          InteractiveUiNode _node => _node.copyWith(step: value as double?),
          _ => root,
        },
      ),
      onTapIntentPointer => ZorphyLens<UiNode, Object?>(
        path: onTapIntentPointer,
        get: (root) => switch (root) {
          InteractiveUiNode _node => _node.onTapIntent,
          _ => null,
        },
        set: (root, value) => switch (root) {
          InteractiveUiNode _node => _node.copyWith(
            onTapIntent: value as Map<String, Object?>?,
          ),
          _ => root,
        },
      ),
      onSubmittedIntentPointer => ZorphyLens<UiNode, Object?>(
        path: onSubmittedIntentPointer,
        get: (root) => switch (root) {
          InteractiveUiNode _node => _node.onSubmittedIntent,
          _ => null,
        },
        set: (root, value) => switch (root) {
          InteractiveUiNode _node => _node.copyWith(
            onSubmittedIntent: value as Map<String, Object?>?,
          ),
          _ => root,
        },
      ),
      itemsPointer => ZorphyLens<UiNode, Object?>(
        path: itemsPointer,
        get: (root) => switch (root) {
          CollectionUiNode _node => _node.items,
          _ => null,
        },
        set: (root, value) => switch (root) {
          CollectionUiNode _node => _node.copyWith(
            items: value as List<UiNode>,
          ),
          _ => root,
        },
      ),
      collectionTypePointer => ZorphyLens<UiNode, Object?>(
        path: collectionTypePointer,
        get: (root) => switch (root) {
          CollectionUiNode _node => _node.collectionType,
          _ => null,
        },
        set: (root, value) => switch (root) {
          CollectionUiNode _node => _node.copyWith(
            collectionType: value as String?,
          ),
          _ => root,
        },
      ),
      entityTypePointer => ZorphyLens<UiNode, Object?>(
        path: entityTypePointer,
        get: (root) => switch (root) {
          CollectionUiNode _node => _node.entityType,
          _ => null,
        },
        set: (root, value) => switch (root) {
          CollectionUiNode _node => _node.copyWith(
            entityType: value as String?,
          ),
          _ => root,
        },
      ),
      itemTemplatePointer => ZorphyLens<UiNode, Object?>(
        path: itemTemplatePointer,
        get: (root) => switch (root) {
          CollectionUiNode _node => _node.itemTemplate,
          _ => null,
        },
        set: (root, value) => switch (root) {
          CollectionUiNode _node => _node.copyWith(
            itemTemplate: value as UiNode?,
          ),
          _ => root,
        },
      ),
      columnsPointer => ZorphyLens<UiNode, Object?>(
        path: columnsPointer,
        get: (root) => switch (root) {
          CollectionUiNode _node => _node.columns,
          _ => null,
        },
        set: (root, value) => switch (root) {
          CollectionUiNode _node => _node.copyWith(
            columns: value as List<String>?,
          ),
          _ => root,
        },
      ),
      sortIntentPointer => ZorphyLens<UiNode, Object?>(
        path: sortIntentPointer,
        get: (root) => switch (root) {
          CollectionUiNode _node => _node.sortIntent,
          _ => null,
        },
        set: (root, value) => switch (root) {
          CollectionUiNode _node => _node.copyWith(
            sortIntent: value as Map<String, Object?>?,
          ),
          _ => root,
        },
      ),
      onRowTapIntentPointer => ZorphyLens<UiNode, Object?>(
        path: onRowTapIntentPointer,
        get: (root) => switch (root) {
          CollectionUiNode _node => _node.onRowTapIntent,
          _ => null,
        },
        set: (root, value) => switch (root) {
          CollectionUiNode _node => _node.copyWith(
            onRowTapIntent: value as Map<String, Object?>?,
          ),
          _ => root,
        },
      ),
      slotNamePointer => ZorphyLens<UiNode, Object?>(
        path: slotNamePointer,
        get: (root) => switch (root) {
          SlotUiNode _node => _node.slotName,
          _ => null,
        },
        set: (root, value) => switch (root) {
          SlotUiNode _node => _node.copyWith(slotName: value as String),
          _ => root,
        },
      ),
      slotParamsPointer => ZorphyLens<UiNode, Object?>(
        path: slotParamsPointer,
        get: (root) => switch (root) {
          SlotUiNode _node => _node.slotParams,
          _ => null,
        },
        set: (root, value) => switch (root) {
          SlotUiNode _node => _node.copyWith(
            slotParams: value as Map<String, Object?>?,
          ),
          _ => root,
        },
      ),
      loadingNodePointer => ZorphyLens<UiNode, Object?>(
        path: loadingNodePointer,
        get: (root) => switch (root) {
          AsyncBoundaryUiNode _node => _node.loadingNode,
          _ => null,
        },
        set: (root, value) => switch (root) {
          AsyncBoundaryUiNode _node => _node.copyWith(
            loadingNode: value as UiNode?,
          ),
          _ => root,
        },
      ),
      errorNodePointer => ZorphyLens<UiNode, Object?>(
        path: errorNodePointer,
        get: (root) => switch (root) {
          AsyncBoundaryUiNode _node => _node.errorNode,
          _ => null,
        },
        set: (root, value) => switch (root) {
          AsyncBoundaryUiNode _node => _node.copyWith(
            errorNode: value as UiNode?,
          ),
          _ => root,
        },
      ),
      contentNodePointer => ZorphyLens<UiNode, Object?>(
        path: contentNodePointer,
        get: (root) => switch (root) {
          AsyncBoundaryUiNode _node => _node.contentNode,
          _ => null,
        },
        set: (root, value) => switch (root) {
          AsyncBoundaryUiNode _node => _node.copyWith(
            contentNode: value as UiNode?,
          ),
          _ => root,
        },
      ),
      retryIntentPointer => ZorphyLens<UiNode, Object?>(
        path: retryIntentPointer,
        get: (root) => switch (root) {
          AsyncBoundaryUiNode _node => _node.retryIntent,
          _ => null,
        },
        set: (root, value) => switch (root) {
          AsyncBoundaryUiNode _node => _node.copyWith(
            retryIntent: value as Map<String, Object?>?,
          ),
          _ => root,
        },
      ),
      _ => null,
    };
  }
}

sealed class LayoutUiNode extends UiNode
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const LayoutUiNode();

  static const ZorphyValueDescriptor<LayoutUiNode> descriptor =
      _LayoutUiNodeDescriptor._();

  static const String childrenPointer = '/children';

  static const String gapPointer = '/gap';

  static const String flexPointer = '/flex';

  static const String paddingPointer = '/padding';

  static const String contractIdPointer = '/contractId';

  static const String visibleWhenPointer = '/visibleWhen';

  static const String stylePointer = '/style';

  static const String mainAxisAlignmentPointer = '/mainAxisAlignment';

  static const String crossAxisAlignmentPointer = '/crossAxisAlignment';

  static const String alignmentPointer = '/alignment';

  static const String fitPointer = '/fit';

  static const String crossAxisCountPointer = '/crossAxisCount';

  static const String mainAxisSpacingPointer = '/mainAxisSpacing';

  static const String crossAxisSpacingPointer = '/crossAxisSpacing';

  static const String childAspectRatioPointer = '/childAspectRatio';

  static const String elevationPointer = '/elevation';

  static const String axisPointer = '/axis';

  static const String appBarPointer = '/appBar';

  static const String bodyPointer = '/body';

  static const String bottomBarPointer = '/bottomBar';

  static const String drawerPointer = '/drawer';

  static const String railPointer = '/rail';

  List<UiNode> get children;
  double? get gap;
  int? get flex;
  double? get padding;
  static ZorphyBoundaryResult<LayoutUiNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final Object? tag = raw['nodeType'];
    if (tag is String) {
      switch (tag) {
        case 'zfa_column_node':
          return ZfaColumnNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<LayoutUiNode>>(
            (value) => BoundaryOk<LayoutUiNode>(value),
            (error) => BoundaryErr<LayoutUiNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'zfa_row_node':
          return ZfaRowNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<LayoutUiNode>>(
            (value) => BoundaryOk<LayoutUiNode>(value),
            (error) => BoundaryErr<LayoutUiNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'zfa_stack_node':
          return ZfaStackNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<LayoutUiNode>>(
            (value) => BoundaryOk<LayoutUiNode>(value),
            (error) => BoundaryErr<LayoutUiNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'zfa_grid_node':
          return ZfaGridNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<LayoutUiNode>>(
            (value) => BoundaryOk<LayoutUiNode>(value),
            (error) => BoundaryErr<LayoutUiNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'zfa_card_node':
          return ZfaCardNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<LayoutUiNode>>(
            (value) => BoundaryOk<LayoutUiNode>(value),
            (error) => BoundaryErr<LayoutUiNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'zfa_scroll_node':
          return ZfaScrollNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<LayoutUiNode>>(
            (value) => BoundaryOk<LayoutUiNode>(value),
            (error) => BoundaryErr<LayoutUiNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'zfa_responsive_scaffold_node':
          return ZfaResponsiveScaffoldNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<LayoutUiNode>>(
            (value) => BoundaryOk<LayoutUiNode>(value),
            (error) => BoundaryErr<LayoutUiNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
      }
    }
    return BoundaryErr<LayoutUiNode>(
      targetType: 'LayoutUiNode',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/nodeType',
          expected:
              'String (one of: zfa_column_node, zfa_row_node, zfa_stack_node, zfa_grid_node, zfa_card_node, zfa_scroll_node, zfa_responsive_scaffold_node)',
          actual: _boundaryDescribe(tag),
        ),
      ],
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    final value = this;
    if (value is ZfaColumnNode)
      return value.toWire(depth: depth, maxDepth: maxDepth);
    if (value is ZfaRowNode)
      return value.toWire(depth: depth, maxDepth: maxDepth);
    if (value is ZfaStackNode)
      return value.toWire(depth: depth, maxDepth: maxDepth);
    if (value is ZfaGridNode)
      return value.toWire(depth: depth, maxDepth: maxDepth);
    if (value is ZfaCardNode)
      return value.toWire(depth: depth, maxDepth: maxDepth);
    if (value is ZfaScrollNode)
      return value.toWire(depth: depth, maxDepth: maxDepth);
    if (value is ZfaResponsiveScaffoldNode)
      return value.toWire(depth: depth, maxDepth: maxDepth);
    return <String, Object?>{'nodeType': '$runtimeType'};
  }

  static ZorphyBoundaryResult<LayoutUiNode> fromJson(
    Map<String, dynamic> json,
  ) {
    return LayoutUiNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [LayoutUiNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<LayoutUiNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      childrenPointer => ZorphyLens<LayoutUiNode, Object?>(
        path: childrenPointer,
        get: (root) => root.children,
        set: (root, value) => switch (root) {
          ZfaColumnNode _node => _node.copyWith(
            children: value as List<UiNode>,
          ),
          ZfaRowNode _node => _node.copyWith(children: value as List<UiNode>),
          ZfaStackNode _node => _node.copyWith(children: value as List<UiNode>),
          ZfaGridNode _node => _node.copyWith(children: value as List<UiNode>),
          ZfaCardNode _node => _node.copyWith(children: value as List<UiNode>),
          ZfaScrollNode _node => _node.copyWith(
            children: value as List<UiNode>,
          ),
          ZfaResponsiveScaffoldNode _node => _node.copyWith(
            children: value as List<UiNode>,
          ),
        },
      ),
      gapPointer => ZorphyLens<LayoutUiNode, Object?>(
        path: gapPointer,
        get: (root) => root.gap,
        set: (root, value) => switch (root) {
          ZfaColumnNode _node => _node.copyWith(gap: value as double?),
          ZfaRowNode _node => _node.copyWith(gap: value as double?),
          ZfaStackNode _node => _node.copyWith(gap: value as double?),
          ZfaGridNode _node => _node.copyWith(gap: value as double?),
          ZfaCardNode _node => _node.copyWith(gap: value as double?),
          ZfaScrollNode _node => _node.copyWith(gap: value as double?),
          ZfaResponsiveScaffoldNode _node => _node.copyWith(
            gap: value as double?,
          ),
        },
      ),
      flexPointer => ZorphyLens<LayoutUiNode, Object?>(
        path: flexPointer,
        get: (root) => root.flex,
        set: (root, value) => switch (root) {
          ZfaColumnNode _node => _node.copyWith(flex: value as int?),
          ZfaRowNode _node => _node.copyWith(flex: value as int?),
          ZfaStackNode _node => _node.copyWith(flex: value as int?),
          ZfaGridNode _node => _node.copyWith(flex: value as int?),
          ZfaCardNode _node => _node.copyWith(flex: value as int?),
          ZfaScrollNode _node => _node.copyWith(flex: value as int?),
          ZfaResponsiveScaffoldNode _node => _node.copyWith(
            flex: value as int?,
          ),
        },
      ),
      paddingPointer => ZorphyLens<LayoutUiNode, Object?>(
        path: paddingPointer,
        get: (root) => root.padding,
        set: (root, value) => switch (root) {
          ZfaColumnNode _node => _node.copyWith(padding: value as double?),
          ZfaRowNode _node => _node.copyWith(padding: value as double?),
          ZfaStackNode _node => _node.copyWith(padding: value as double?),
          ZfaGridNode _node => _node.copyWith(padding: value as double?),
          ZfaCardNode _node => _node.copyWith(padding: value as double?),
          ZfaScrollNode _node => _node.copyWith(padding: value as double?),
          ZfaResponsiveScaffoldNode _node => _node.copyWith(
            padding: value as double?,
          ),
        },
      ),
      contractIdPointer => ZorphyLens<LayoutUiNode, Object?>(
        path: contractIdPointer,
        get: (root) => root.contractId,
        set: (root, value) => switch (root) {
          ZfaColumnNode _node => _node.copyWith(contractId: value as String),
          ZfaRowNode _node => _node.copyWith(contractId: value as String),
          ZfaStackNode _node => _node.copyWith(contractId: value as String),
          ZfaGridNode _node => _node.copyWith(contractId: value as String),
          ZfaCardNode _node => _node.copyWith(contractId: value as String),
          ZfaScrollNode _node => _node.copyWith(contractId: value as String),
          ZfaResponsiveScaffoldNode _node => _node.copyWith(
            contractId: value as String,
          ),
        },
      ),
      visibleWhenPointer => ZorphyLens<LayoutUiNode, Object?>(
        path: visibleWhenPointer,
        get: (root) => root.visibleWhen,
        set: (root, value) => switch (root) {
          ZfaColumnNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaRowNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaStackNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaGridNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaCardNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaScrollNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaResponsiveScaffoldNode _node => _node.copyWith(
            visibleWhen: value as String?,
          ),
        },
      ),
      stylePointer => ZorphyLens<LayoutUiNode, Object?>(
        path: stylePointer,
        get: (root) => root.style,
        set: (root, value) => switch (root) {
          ZfaColumnNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaRowNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaStackNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaGridNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaCardNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaScrollNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaResponsiveScaffoldNode _node => _node.copyWith(
            style: value as UiStyle?,
          ),
        },
      ),
      mainAxisAlignmentPointer => ZorphyLens<LayoutUiNode, Object?>(
        path: mainAxisAlignmentPointer,
        get: (root) => switch (root) {
          ZfaColumnNode _node => _node.mainAxisAlignment,
          ZfaRowNode _node => _node.mainAxisAlignment,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaColumnNode _node => _node.copyWith(
            mainAxisAlignment: value as String?,
          ),
          ZfaRowNode _node => _node.copyWith(
            mainAxisAlignment: value as String?,
          ),
          _ => root,
        },
      ),
      crossAxisAlignmentPointer => ZorphyLens<LayoutUiNode, Object?>(
        path: crossAxisAlignmentPointer,
        get: (root) => switch (root) {
          ZfaColumnNode _node => _node.crossAxisAlignment,
          ZfaRowNode _node => _node.crossAxisAlignment,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaColumnNode _node => _node.copyWith(
            crossAxisAlignment: value as String?,
          ),
          ZfaRowNode _node => _node.copyWith(
            crossAxisAlignment: value as String?,
          ),
          _ => root,
        },
      ),
      alignmentPointer => ZorphyLens<LayoutUiNode, Object?>(
        path: alignmentPointer,
        get: (root) => switch (root) {
          ZfaStackNode _node => _node.alignment,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaStackNode _node => _node.copyWith(alignment: value as String?),
          _ => root,
        },
      ),
      fitPointer => ZorphyLens<LayoutUiNode, Object?>(
        path: fitPointer,
        get: (root) => switch (root) {
          ZfaStackNode _node => _node.fit,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaStackNode _node => _node.copyWith(fit: value as String?),
          _ => root,
        },
      ),
      crossAxisCountPointer => ZorphyLens<LayoutUiNode, Object?>(
        path: crossAxisCountPointer,
        get: (root) => switch (root) {
          ZfaGridNode _node => _node.crossAxisCount,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaGridNode _node => _node.copyWith(crossAxisCount: value as int?),
          _ => root,
        },
      ),
      mainAxisSpacingPointer => ZorphyLens<LayoutUiNode, Object?>(
        path: mainAxisSpacingPointer,
        get: (root) => switch (root) {
          ZfaGridNode _node => _node.mainAxisSpacing,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaGridNode _node => _node.copyWith(
            mainAxisSpacing: value as double?,
          ),
          _ => root,
        },
      ),
      crossAxisSpacingPointer => ZorphyLens<LayoutUiNode, Object?>(
        path: crossAxisSpacingPointer,
        get: (root) => switch (root) {
          ZfaGridNode _node => _node.crossAxisSpacing,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaGridNode _node => _node.copyWith(
            crossAxisSpacing: value as double?,
          ),
          _ => root,
        },
      ),
      childAspectRatioPointer => ZorphyLens<LayoutUiNode, Object?>(
        path: childAspectRatioPointer,
        get: (root) => switch (root) {
          ZfaGridNode _node => _node.childAspectRatio,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaGridNode _node => _node.copyWith(
            childAspectRatio: value as double?,
          ),
          _ => root,
        },
      ),
      elevationPointer => ZorphyLens<LayoutUiNode, Object?>(
        path: elevationPointer,
        get: (root) => switch (root) {
          ZfaCardNode _node => _node.elevation,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaCardNode _node => _node.copyWith(elevation: value as double?),
          _ => root,
        },
      ),
      axisPointer => ZorphyLens<LayoutUiNode, Object?>(
        path: axisPointer,
        get: (root) => switch (root) {
          ZfaScrollNode _node => _node.axis,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaScrollNode _node => _node.copyWith(axis: value as String?),
          _ => root,
        },
      ),
      appBarPointer => ZorphyLens<LayoutUiNode, Object?>(
        path: appBarPointer,
        get: (root) => switch (root) {
          ZfaResponsiveScaffoldNode _node => _node.appBar,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaResponsiveScaffoldNode _node => _node.copyWith(
            appBar: value as UiNode?,
          ),
          _ => root,
        },
      ),
      bodyPointer => ZorphyLens<LayoutUiNode, Object?>(
        path: bodyPointer,
        get: (root) => switch (root) {
          ZfaResponsiveScaffoldNode _node => _node.body,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaResponsiveScaffoldNode _node => _node.copyWith(
            body: value as UiNode?,
          ),
          _ => root,
        },
      ),
      bottomBarPointer => ZorphyLens<LayoutUiNode, Object?>(
        path: bottomBarPointer,
        get: (root) => switch (root) {
          ZfaResponsiveScaffoldNode _node => _node.bottomBar,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaResponsiveScaffoldNode _node => _node.copyWith(
            bottomBar: value as UiNode?,
          ),
          _ => root,
        },
      ),
      drawerPointer => ZorphyLens<LayoutUiNode, Object?>(
        path: drawerPointer,
        get: (root) => switch (root) {
          ZfaResponsiveScaffoldNode _node => _node.drawer,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaResponsiveScaffoldNode _node => _node.copyWith(
            drawer: value as UiNode?,
          ),
          _ => root,
        },
      ),
      railPointer => ZorphyLens<LayoutUiNode, Object?>(
        path: railPointer,
        get: (root) => switch (root) {
          ZfaResponsiveScaffoldNode _node => _node.rail,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaResponsiveScaffoldNode _node => _node.copyWith(
            rail: value as UiNode?,
          ),
          _ => root,
        },
      ),
      _ => null,
    };
  }
}

final class ZfaColumnNode extends LayoutUiNode
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  ZfaColumnNode.fromTrusted({
    required this.contractId,
    this.visibleWhen,
    this.style,
    required List<UiNode> children,
    this.gap,
    this.flex,
    this.padding,
    this.mainAxisAlignment,
    this.crossAxisAlignment,
  }) : children = List<UiNode>.unmodifiable(children);

  @override
  final String contractId;

  @override
  final String? visibleWhen;

  @override
  final UiStyle? style;

  @override
  final List<UiNode> children;

  @override
  final double? gap;

  @override
  final int? flex;

  @override
  final double? padding;

  final String? mainAxisAlignment;

  final String? crossAxisAlignment;

  static const ZfaColumnNodeLenses lenses = ZfaColumnNodeLenses();

  static const ZorphyValueDescriptor<ZfaColumnNode> descriptor =
      _ZfaColumnNodeDescriptor._();

  static const String mainAxisAlignmentPointer = '/mainAxisAlignment';

  static const String crossAxisAlignmentPointer = '/crossAxisAlignment';

  static const String childrenPointer = '/children';

  static const String gapPointer = '/gap';

  static const String flexPointer = '/flex';

  static const String paddingPointer = '/padding';

  static const String contractIdPointer = '/contractId';

  static const String visibleWhenPointer = '/visibleWhen';

  static const String stylePointer = '/style';

  ZfaColumnNodeCopyWith get copyWith => _ZfaColumnNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ZfaColumnNode &&
        this.contractId == other.contractId &&
        this.visibleWhen == other.visibleWhen &&
        this.style == other.style &&
        ZorphyCollections.equals(this.children, other.children) &&
        this.gap == other.gap &&
        this.flex == other.flex &&
        this.padding == other.padding &&
        this.mainAxisAlignment == other.mainAxisAlignment &&
        this.crossAxisAlignment == other.crossAxisAlignment;
  }

  @override
  int get hashCode => Object.hashAll([
    contractId,
    visibleWhen,
    style,
    ZorphyCollections.hash(children),
    gap,
    flex,
    padding,
    mainAxisAlignment,
    crossAxisAlignment,
  ]);

  @override
  String toString() =>
      'ZfaColumnNode(contractId: ${contractId}, visibleWhen: ${visibleWhen}, style: ${style}, children: ${children}, gap: ${gap}, flex: ${flex}, padding: ${padding}, mainAxisAlignment: ${mainAxisAlignment}, crossAxisAlignment: ${crossAxisAlignment})';

  static ZorphyBoundaryResult<ZfaColumnNode> fromWire(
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
      return BoundaryErr<ZfaColumnNode>(
        targetType: 'ZfaColumnNode',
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
          'mainAxisAlignment',
          'crossAxisAlignment',
          'children',
          'gap',
          'flex',
          'padding',
          'contractId',
          'visibleWhen',
          'style',
          'nodeType',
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
    final Object? raw_children = rawMap['children'];
    List<UiNode>? _children;
    final list_children = _boundaryList(
      raw_children,
      childrenPointer,
      violations,
    );
    if (list_children != null) {
      final decoded_children = <UiNode>[];
      for (var i = 0; i < list_children.length; i++) {
        final path_children = childrenPointer + '[$i]';
        final element_children = _boundaryObject(
          list_children[i],
          path_children,
          violations,
        );
        if (element_children != null) {
          UiNode.fromWire(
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
    final Object? raw_gap = rawMap['gap'];
    double? _gap;
    if (raw_gap != null) {
      _gap = _boundaryDouble(raw_gap, gapPointer, violations);
    }
    final Object? raw_flex = rawMap['flex'];
    int? _flex;
    if (raw_flex != null) {
      _flex = _boundaryAs<int>(raw_flex, flexPointer, violations);
    }
    final Object? raw_padding = rawMap['padding'];
    double? _padding;
    if (raw_padding != null) {
      _padding = _boundaryDouble(raw_padding, paddingPointer, violations);
    }
    final Object? raw_contractId = rawMap['contractId'];
    final String? _contractId = _boundaryAs<String>(
      raw_contractId,
      contractIdPointer,
      violations,
    );
    final Object? raw_visibleWhen = rawMap['visibleWhen'];
    String? _visibleWhen;
    if (raw_visibleWhen != null) {
      _visibleWhen = _boundaryAs<String>(
        raw_visibleWhen,
        visibleWhenPointer,
        violations,
      );
    }
    final Object? raw_style = rawMap['style'];
    UiStyle? _style;
    if (raw_style != null) {
      final map_style = _boundaryObject(raw_style, stylePointer, violations);
      if (map_style != null) {
        UiStyle.fromWire(
          map_style,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _style = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, stylePointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ZfaColumnNode>(
        targetType: 'ZfaColumnNode',
        violations: violations,
      );
    }
    return BoundaryOk<ZfaColumnNode>(
      ZfaColumnNode.fromTrusted(
        mainAxisAlignment: _mainAxisAlignment,
        crossAxisAlignment: _crossAxisAlignment,
        children: _children!,
        gap: _gap,
        flex: _flex,
        padding: _padding,
        contractId: _contractId!,
        visibleWhen: _visibleWhen,
        style: _style,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ZfaColumnNode',
      );
    }
    final map = <String, Object?>{'nodeType': 'zfa_column_node'};
    final _mainAxisAlignment = this.mainAxisAlignment;
    if (_mainAxisAlignment != null) {
      map['mainAxisAlignment'] = _mainAxisAlignment;
    }
    final _crossAxisAlignment = this.crossAxisAlignment;
    if (_crossAxisAlignment != null) {
      map['crossAxisAlignment'] = _crossAxisAlignment;
    }
    map['children'] = this.children
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    final _gap = this.gap;
    if (_gap != null) {
      map['gap'] = _gap;
    }
    final _flex = this.flex;
    if (_flex != null) {
      map['flex'] = _flex;
    }
    final _padding = this.padding;
    if (_padding != null) {
      map['padding'] = _padding;
    }
    map['contractId'] = this.contractId;
    final _visibleWhen = this.visibleWhen;
    if (_visibleWhen != null) {
      map['visibleWhen'] = _visibleWhen;
    }
    final _style = this.style;
    if (_style != null) {
      map['style'] = _style.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    return map;
  }

  static ZorphyBoundaryResult<ZfaColumnNode> fromJson(
    Map<String, dynamic> json,
  ) {
    return ZfaColumnNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ZfaColumnNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ZfaColumnNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      mainAxisAlignmentPointer => ZorphyLens<ZfaColumnNode, Object?>(
        path: mainAxisAlignmentPointer,
        get: (root) => root.mainAxisAlignment,
        set: (root, value) =>
            root.copyWith(mainAxisAlignment: value as String?),
      ),
      crossAxisAlignmentPointer => ZorphyLens<ZfaColumnNode, Object?>(
        path: crossAxisAlignmentPointer,
        get: (root) => root.crossAxisAlignment,
        set: (root, value) =>
            root.copyWith(crossAxisAlignment: value as String?),
      ),
      childrenPointer => ZorphyLens<ZfaColumnNode, Object?>(
        path: childrenPointer,
        get: (root) => root.children,
        set: (root, value) => root.copyWith(children: value as List<UiNode>),
      ),
      gapPointer => ZorphyLens<ZfaColumnNode, Object?>(
        path: gapPointer,
        get: (root) => root.gap,
        set: (root, value) => root.copyWith(gap: value as double?),
      ),
      flexPointer => ZorphyLens<ZfaColumnNode, Object?>(
        path: flexPointer,
        get: (root) => root.flex,
        set: (root, value) => root.copyWith(flex: value as int?),
      ),
      paddingPointer => ZorphyLens<ZfaColumnNode, Object?>(
        path: paddingPointer,
        get: (root) => root.padding,
        set: (root, value) => root.copyWith(padding: value as double?),
      ),
      contractIdPointer => ZorphyLens<ZfaColumnNode, Object?>(
        path: contractIdPointer,
        get: (root) => root.contractId,
        set: (root, value) => root.copyWith(contractId: value as String),
      ),
      visibleWhenPointer => ZorphyLens<ZfaColumnNode, Object?>(
        path: visibleWhenPointer,
        get: (root) => root.visibleWhen,
        set: (root, value) => root.copyWith(visibleWhen: value as String?),
      ),
      stylePointer => ZorphyLens<ZfaColumnNode, Object?>(
        path: stylePointer,
        get: (root) => root.style,
        set: (root, value) => root.copyWith(style: value as UiStyle?),
      ),
      _ => null,
    };
  }
}

abstract interface class ZfaColumnNodeCopyWith {
  ZfaColumnNode call({
    String? contractId,
    String? visibleWhen,
    UiStyle? style,
    List<UiNode>? children,
    double? gap,
    int? flex,
    double? padding,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
  });
}

final class _ZfaColumnNodeCopyWith implements ZfaColumnNodeCopyWith {
  const _ZfaColumnNodeCopyWith(this._value);

  final ZfaColumnNode _value;

  @override
  ZfaColumnNode call({
    Object? contractId,
    Object? visibleWhen = _sentinel,
    Object? style = _sentinel,
    Object? children,
    Object? gap = _sentinel,
    Object? flex = _sentinel,
    Object? padding = _sentinel,
    Object? mainAxisAlignment = _sentinel,
    Object? crossAxisAlignment = _sentinel,
  }) {
    _value;
    return ZfaColumnNode.fromTrusted(
      contractId: contractId == null ? _value.contractId : contractId as String,
      visibleWhen: _zorphyCopyWithIdentical(visibleWhen, _sentinel)
          ? _value.visibleWhen
          : visibleWhen as String?,
      style: _zorphyCopyWithIdentical(style, _sentinel)
          ? _value.style
          : style as UiStyle?,
      children: children == null ? _value.children : children as List<UiNode>,
      gap: _zorphyCopyWithIdentical(gap, _sentinel)
          ? _value.gap
          : gap as double?,
      flex: _zorphyCopyWithIdentical(flex, _sentinel)
          ? _value.flex
          : flex as int?,
      padding: _zorphyCopyWithIdentical(padding, _sentinel)
          ? _value.padding
          : padding as double?,
      mainAxisAlignment: _zorphyCopyWithIdentical(mainAxisAlignment, _sentinel)
          ? _value.mainAxisAlignment
          : mainAxisAlignment as String?,
      crossAxisAlignment:
          _zorphyCopyWithIdentical(crossAxisAlignment, _sentinel)
          ? _value.crossAxisAlignment
          : crossAxisAlignment as String?,
    );
  }
}

final class ZfaRowNode extends LayoutUiNode
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  ZfaRowNode.fromTrusted({
    required this.contractId,
    this.visibleWhen,
    this.style,
    required List<UiNode> children,
    this.gap,
    this.flex,
    this.padding,
    this.mainAxisAlignment,
    this.crossAxisAlignment,
  }) : children = List<UiNode>.unmodifiable(children);

  @override
  final String contractId;

  @override
  final String? visibleWhen;

  @override
  final UiStyle? style;

  @override
  final List<UiNode> children;

  @override
  final double? gap;

  @override
  final int? flex;

  @override
  final double? padding;

  final String? mainAxisAlignment;

  final String? crossAxisAlignment;

  static const ZfaRowNodeLenses lenses = ZfaRowNodeLenses();

  static const ZorphyValueDescriptor<ZfaRowNode> descriptor =
      _ZfaRowNodeDescriptor._();

  static const String mainAxisAlignmentPointer = '/mainAxisAlignment';

  static const String crossAxisAlignmentPointer = '/crossAxisAlignment';

  static const String childrenPointer = '/children';

  static const String gapPointer = '/gap';

  static const String flexPointer = '/flex';

  static const String paddingPointer = '/padding';

  static const String contractIdPointer = '/contractId';

  static const String visibleWhenPointer = '/visibleWhen';

  static const String stylePointer = '/style';

  ZfaRowNodeCopyWith get copyWith => _ZfaRowNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ZfaRowNode &&
        this.contractId == other.contractId &&
        this.visibleWhen == other.visibleWhen &&
        this.style == other.style &&
        ZorphyCollections.equals(this.children, other.children) &&
        this.gap == other.gap &&
        this.flex == other.flex &&
        this.padding == other.padding &&
        this.mainAxisAlignment == other.mainAxisAlignment &&
        this.crossAxisAlignment == other.crossAxisAlignment;
  }

  @override
  int get hashCode => Object.hashAll([
    contractId,
    visibleWhen,
    style,
    ZorphyCollections.hash(children),
    gap,
    flex,
    padding,
    mainAxisAlignment,
    crossAxisAlignment,
  ]);

  @override
  String toString() =>
      'ZfaRowNode(contractId: ${contractId}, visibleWhen: ${visibleWhen}, style: ${style}, children: ${children}, gap: ${gap}, flex: ${flex}, padding: ${padding}, mainAxisAlignment: ${mainAxisAlignment}, crossAxisAlignment: ${crossAxisAlignment})';

  static ZorphyBoundaryResult<ZfaRowNode> fromWire(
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
      return BoundaryErr<ZfaRowNode>(
        targetType: 'ZfaRowNode',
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
          'mainAxisAlignment',
          'crossAxisAlignment',
          'children',
          'gap',
          'flex',
          'padding',
          'contractId',
          'visibleWhen',
          'style',
          'nodeType',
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
    final Object? raw_children = rawMap['children'];
    List<UiNode>? _children;
    final list_children = _boundaryList(
      raw_children,
      childrenPointer,
      violations,
    );
    if (list_children != null) {
      final decoded_children = <UiNode>[];
      for (var i = 0; i < list_children.length; i++) {
        final path_children = childrenPointer + '[$i]';
        final element_children = _boundaryObject(
          list_children[i],
          path_children,
          violations,
        );
        if (element_children != null) {
          UiNode.fromWire(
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
    final Object? raw_gap = rawMap['gap'];
    double? _gap;
    if (raw_gap != null) {
      _gap = _boundaryDouble(raw_gap, gapPointer, violations);
    }
    final Object? raw_flex = rawMap['flex'];
    int? _flex;
    if (raw_flex != null) {
      _flex = _boundaryAs<int>(raw_flex, flexPointer, violations);
    }
    final Object? raw_padding = rawMap['padding'];
    double? _padding;
    if (raw_padding != null) {
      _padding = _boundaryDouble(raw_padding, paddingPointer, violations);
    }
    final Object? raw_contractId = rawMap['contractId'];
    final String? _contractId = _boundaryAs<String>(
      raw_contractId,
      contractIdPointer,
      violations,
    );
    final Object? raw_visibleWhen = rawMap['visibleWhen'];
    String? _visibleWhen;
    if (raw_visibleWhen != null) {
      _visibleWhen = _boundaryAs<String>(
        raw_visibleWhen,
        visibleWhenPointer,
        violations,
      );
    }
    final Object? raw_style = rawMap['style'];
    UiStyle? _style;
    if (raw_style != null) {
      final map_style = _boundaryObject(raw_style, stylePointer, violations);
      if (map_style != null) {
        UiStyle.fromWire(
          map_style,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _style = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, stylePointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ZfaRowNode>(
        targetType: 'ZfaRowNode',
        violations: violations,
      );
    }
    return BoundaryOk<ZfaRowNode>(
      ZfaRowNode.fromTrusted(
        mainAxisAlignment: _mainAxisAlignment,
        crossAxisAlignment: _crossAxisAlignment,
        children: _children!,
        gap: _gap,
        flex: _flex,
        padding: _padding,
        contractId: _contractId!,
        visibleWhen: _visibleWhen,
        style: _style,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ZfaRowNode',
      );
    }
    final map = <String, Object?>{'nodeType': 'zfa_row_node'};
    final _mainAxisAlignment = this.mainAxisAlignment;
    if (_mainAxisAlignment != null) {
      map['mainAxisAlignment'] = _mainAxisAlignment;
    }
    final _crossAxisAlignment = this.crossAxisAlignment;
    if (_crossAxisAlignment != null) {
      map['crossAxisAlignment'] = _crossAxisAlignment;
    }
    map['children'] = this.children
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    final _gap = this.gap;
    if (_gap != null) {
      map['gap'] = _gap;
    }
    final _flex = this.flex;
    if (_flex != null) {
      map['flex'] = _flex;
    }
    final _padding = this.padding;
    if (_padding != null) {
      map['padding'] = _padding;
    }
    map['contractId'] = this.contractId;
    final _visibleWhen = this.visibleWhen;
    if (_visibleWhen != null) {
      map['visibleWhen'] = _visibleWhen;
    }
    final _style = this.style;
    if (_style != null) {
      map['style'] = _style.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    return map;
  }

  static ZorphyBoundaryResult<ZfaRowNode> fromJson(Map<String, dynamic> json) {
    return ZfaRowNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ZfaRowNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ZfaRowNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      mainAxisAlignmentPointer => ZorphyLens<ZfaRowNode, Object?>(
        path: mainAxisAlignmentPointer,
        get: (root) => root.mainAxisAlignment,
        set: (root, value) =>
            root.copyWith(mainAxisAlignment: value as String?),
      ),
      crossAxisAlignmentPointer => ZorphyLens<ZfaRowNode, Object?>(
        path: crossAxisAlignmentPointer,
        get: (root) => root.crossAxisAlignment,
        set: (root, value) =>
            root.copyWith(crossAxisAlignment: value as String?),
      ),
      childrenPointer => ZorphyLens<ZfaRowNode, Object?>(
        path: childrenPointer,
        get: (root) => root.children,
        set: (root, value) => root.copyWith(children: value as List<UiNode>),
      ),
      gapPointer => ZorphyLens<ZfaRowNode, Object?>(
        path: gapPointer,
        get: (root) => root.gap,
        set: (root, value) => root.copyWith(gap: value as double?),
      ),
      flexPointer => ZorphyLens<ZfaRowNode, Object?>(
        path: flexPointer,
        get: (root) => root.flex,
        set: (root, value) => root.copyWith(flex: value as int?),
      ),
      paddingPointer => ZorphyLens<ZfaRowNode, Object?>(
        path: paddingPointer,
        get: (root) => root.padding,
        set: (root, value) => root.copyWith(padding: value as double?),
      ),
      contractIdPointer => ZorphyLens<ZfaRowNode, Object?>(
        path: contractIdPointer,
        get: (root) => root.contractId,
        set: (root, value) => root.copyWith(contractId: value as String),
      ),
      visibleWhenPointer => ZorphyLens<ZfaRowNode, Object?>(
        path: visibleWhenPointer,
        get: (root) => root.visibleWhen,
        set: (root, value) => root.copyWith(visibleWhen: value as String?),
      ),
      stylePointer => ZorphyLens<ZfaRowNode, Object?>(
        path: stylePointer,
        get: (root) => root.style,
        set: (root, value) => root.copyWith(style: value as UiStyle?),
      ),
      _ => null,
    };
  }
}

abstract interface class ZfaRowNodeCopyWith {
  ZfaRowNode call({
    String? contractId,
    String? visibleWhen,
    UiStyle? style,
    List<UiNode>? children,
    double? gap,
    int? flex,
    double? padding,
    String? mainAxisAlignment,
    String? crossAxisAlignment,
  });
}

final class _ZfaRowNodeCopyWith implements ZfaRowNodeCopyWith {
  const _ZfaRowNodeCopyWith(this._value);

  final ZfaRowNode _value;

  @override
  ZfaRowNode call({
    Object? contractId,
    Object? visibleWhen = _sentinel,
    Object? style = _sentinel,
    Object? children,
    Object? gap = _sentinel,
    Object? flex = _sentinel,
    Object? padding = _sentinel,
    Object? mainAxisAlignment = _sentinel,
    Object? crossAxisAlignment = _sentinel,
  }) {
    _value;
    return ZfaRowNode.fromTrusted(
      contractId: contractId == null ? _value.contractId : contractId as String,
      visibleWhen: _zorphyCopyWithIdentical(visibleWhen, _sentinel)
          ? _value.visibleWhen
          : visibleWhen as String?,
      style: _zorphyCopyWithIdentical(style, _sentinel)
          ? _value.style
          : style as UiStyle?,
      children: children == null ? _value.children : children as List<UiNode>,
      gap: _zorphyCopyWithIdentical(gap, _sentinel)
          ? _value.gap
          : gap as double?,
      flex: _zorphyCopyWithIdentical(flex, _sentinel)
          ? _value.flex
          : flex as int?,
      padding: _zorphyCopyWithIdentical(padding, _sentinel)
          ? _value.padding
          : padding as double?,
      mainAxisAlignment: _zorphyCopyWithIdentical(mainAxisAlignment, _sentinel)
          ? _value.mainAxisAlignment
          : mainAxisAlignment as String?,
      crossAxisAlignment:
          _zorphyCopyWithIdentical(crossAxisAlignment, _sentinel)
          ? _value.crossAxisAlignment
          : crossAxisAlignment as String?,
    );
  }
}

final class ZfaStackNode extends LayoutUiNode
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  ZfaStackNode.fromTrusted({
    required this.contractId,
    this.visibleWhen,
    this.style,
    required List<UiNode> children,
    this.gap,
    this.flex,
    this.padding,
    this.alignment,
    this.fit,
  }) : children = List<UiNode>.unmodifiable(children);

  @override
  final String contractId;

  @override
  final String? visibleWhen;

  @override
  final UiStyle? style;

  @override
  final List<UiNode> children;

  @override
  final double? gap;

  @override
  final int? flex;

  @override
  final double? padding;

  final String? alignment;

  final String? fit;

  static const ZfaStackNodeLenses lenses = ZfaStackNodeLenses();

  static const ZorphyValueDescriptor<ZfaStackNode> descriptor =
      _ZfaStackNodeDescriptor._();

  static const String alignmentPointer = '/alignment';

  static const String fitPointer = '/fit';

  static const String childrenPointer = '/children';

  static const String gapPointer = '/gap';

  static const String flexPointer = '/flex';

  static const String paddingPointer = '/padding';

  static const String contractIdPointer = '/contractId';

  static const String visibleWhenPointer = '/visibleWhen';

  static const String stylePointer = '/style';

  ZfaStackNodeCopyWith get copyWith => _ZfaStackNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ZfaStackNode &&
        this.contractId == other.contractId &&
        this.visibleWhen == other.visibleWhen &&
        this.style == other.style &&
        ZorphyCollections.equals(this.children, other.children) &&
        this.gap == other.gap &&
        this.flex == other.flex &&
        this.padding == other.padding &&
        this.alignment == other.alignment &&
        this.fit == other.fit;
  }

  @override
  int get hashCode => Object.hashAll([
    contractId,
    visibleWhen,
    style,
    ZorphyCollections.hash(children),
    gap,
    flex,
    padding,
    alignment,
    fit,
  ]);

  @override
  String toString() =>
      'ZfaStackNode(contractId: ${contractId}, visibleWhen: ${visibleWhen}, style: ${style}, children: ${children}, gap: ${gap}, flex: ${flex}, padding: ${padding}, alignment: ${alignment}, fit: ${fit})';

  static ZorphyBoundaryResult<ZfaStackNode> fromWire(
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
      return BoundaryErr<ZfaStackNode>(
        targetType: 'ZfaStackNode',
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
          'alignment',
          'fit',
          'children',
          'gap',
          'flex',
          'padding',
          'contractId',
          'visibleWhen',
          'style',
          'nodeType',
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
    final Object? raw_alignment = rawMap['alignment'];
    String? _alignment;
    if (raw_alignment != null) {
      _alignment = _boundaryAs<String>(
        raw_alignment,
        alignmentPointer,
        violations,
      );
    }
    final Object? raw_fit = rawMap['fit'];
    String? _fit;
    if (raw_fit != null) {
      _fit = _boundaryAs<String>(raw_fit, fitPointer, violations);
    }
    final Object? raw_children = rawMap['children'];
    List<UiNode>? _children;
    final list_children = _boundaryList(
      raw_children,
      childrenPointer,
      violations,
    );
    if (list_children != null) {
      final decoded_children = <UiNode>[];
      for (var i = 0; i < list_children.length; i++) {
        final path_children = childrenPointer + '[$i]';
        final element_children = _boundaryObject(
          list_children[i],
          path_children,
          violations,
        );
        if (element_children != null) {
          UiNode.fromWire(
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
    final Object? raw_gap = rawMap['gap'];
    double? _gap;
    if (raw_gap != null) {
      _gap = _boundaryDouble(raw_gap, gapPointer, violations);
    }
    final Object? raw_flex = rawMap['flex'];
    int? _flex;
    if (raw_flex != null) {
      _flex = _boundaryAs<int>(raw_flex, flexPointer, violations);
    }
    final Object? raw_padding = rawMap['padding'];
    double? _padding;
    if (raw_padding != null) {
      _padding = _boundaryDouble(raw_padding, paddingPointer, violations);
    }
    final Object? raw_contractId = rawMap['contractId'];
    final String? _contractId = _boundaryAs<String>(
      raw_contractId,
      contractIdPointer,
      violations,
    );
    final Object? raw_visibleWhen = rawMap['visibleWhen'];
    String? _visibleWhen;
    if (raw_visibleWhen != null) {
      _visibleWhen = _boundaryAs<String>(
        raw_visibleWhen,
        visibleWhenPointer,
        violations,
      );
    }
    final Object? raw_style = rawMap['style'];
    UiStyle? _style;
    if (raw_style != null) {
      final map_style = _boundaryObject(raw_style, stylePointer, violations);
      if (map_style != null) {
        UiStyle.fromWire(
          map_style,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _style = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, stylePointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ZfaStackNode>(
        targetType: 'ZfaStackNode',
        violations: violations,
      );
    }
    return BoundaryOk<ZfaStackNode>(
      ZfaStackNode.fromTrusted(
        alignment: _alignment,
        fit: _fit,
        children: _children!,
        gap: _gap,
        flex: _flex,
        padding: _padding,
        contractId: _contractId!,
        visibleWhen: _visibleWhen,
        style: _style,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ZfaStackNode',
      );
    }
    final map = <String, Object?>{'nodeType': 'zfa_stack_node'};
    final _alignment = this.alignment;
    if (_alignment != null) {
      map['alignment'] = _alignment;
    }
    final _fit = this.fit;
    if (_fit != null) {
      map['fit'] = _fit;
    }
    map['children'] = this.children
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    final _gap = this.gap;
    if (_gap != null) {
      map['gap'] = _gap;
    }
    final _flex = this.flex;
    if (_flex != null) {
      map['flex'] = _flex;
    }
    final _padding = this.padding;
    if (_padding != null) {
      map['padding'] = _padding;
    }
    map['contractId'] = this.contractId;
    final _visibleWhen = this.visibleWhen;
    if (_visibleWhen != null) {
      map['visibleWhen'] = _visibleWhen;
    }
    final _style = this.style;
    if (_style != null) {
      map['style'] = _style.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    return map;
  }

  static ZorphyBoundaryResult<ZfaStackNode> fromJson(
    Map<String, dynamic> json,
  ) {
    return ZfaStackNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ZfaStackNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ZfaStackNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      alignmentPointer => ZorphyLens<ZfaStackNode, Object?>(
        path: alignmentPointer,
        get: (root) => root.alignment,
        set: (root, value) => root.copyWith(alignment: value as String?),
      ),
      fitPointer => ZorphyLens<ZfaStackNode, Object?>(
        path: fitPointer,
        get: (root) => root.fit,
        set: (root, value) => root.copyWith(fit: value as String?),
      ),
      childrenPointer => ZorphyLens<ZfaStackNode, Object?>(
        path: childrenPointer,
        get: (root) => root.children,
        set: (root, value) => root.copyWith(children: value as List<UiNode>),
      ),
      gapPointer => ZorphyLens<ZfaStackNode, Object?>(
        path: gapPointer,
        get: (root) => root.gap,
        set: (root, value) => root.copyWith(gap: value as double?),
      ),
      flexPointer => ZorphyLens<ZfaStackNode, Object?>(
        path: flexPointer,
        get: (root) => root.flex,
        set: (root, value) => root.copyWith(flex: value as int?),
      ),
      paddingPointer => ZorphyLens<ZfaStackNode, Object?>(
        path: paddingPointer,
        get: (root) => root.padding,
        set: (root, value) => root.copyWith(padding: value as double?),
      ),
      contractIdPointer => ZorphyLens<ZfaStackNode, Object?>(
        path: contractIdPointer,
        get: (root) => root.contractId,
        set: (root, value) => root.copyWith(contractId: value as String),
      ),
      visibleWhenPointer => ZorphyLens<ZfaStackNode, Object?>(
        path: visibleWhenPointer,
        get: (root) => root.visibleWhen,
        set: (root, value) => root.copyWith(visibleWhen: value as String?),
      ),
      stylePointer => ZorphyLens<ZfaStackNode, Object?>(
        path: stylePointer,
        get: (root) => root.style,
        set: (root, value) => root.copyWith(style: value as UiStyle?),
      ),
      _ => null,
    };
  }
}

abstract interface class ZfaStackNodeCopyWith {
  ZfaStackNode call({
    String? contractId,
    String? visibleWhen,
    UiStyle? style,
    List<UiNode>? children,
    double? gap,
    int? flex,
    double? padding,
    String? alignment,
    String? fit,
  });
}

final class _ZfaStackNodeCopyWith implements ZfaStackNodeCopyWith {
  const _ZfaStackNodeCopyWith(this._value);

  final ZfaStackNode _value;

  @override
  ZfaStackNode call({
    Object? contractId,
    Object? visibleWhen = _sentinel,
    Object? style = _sentinel,
    Object? children,
    Object? gap = _sentinel,
    Object? flex = _sentinel,
    Object? padding = _sentinel,
    Object? alignment = _sentinel,
    Object? fit = _sentinel,
  }) {
    _value;
    return ZfaStackNode.fromTrusted(
      contractId: contractId == null ? _value.contractId : contractId as String,
      visibleWhen: _zorphyCopyWithIdentical(visibleWhen, _sentinel)
          ? _value.visibleWhen
          : visibleWhen as String?,
      style: _zorphyCopyWithIdentical(style, _sentinel)
          ? _value.style
          : style as UiStyle?,
      children: children == null ? _value.children : children as List<UiNode>,
      gap: _zorphyCopyWithIdentical(gap, _sentinel)
          ? _value.gap
          : gap as double?,
      flex: _zorphyCopyWithIdentical(flex, _sentinel)
          ? _value.flex
          : flex as int?,
      padding: _zorphyCopyWithIdentical(padding, _sentinel)
          ? _value.padding
          : padding as double?,
      alignment: _zorphyCopyWithIdentical(alignment, _sentinel)
          ? _value.alignment
          : alignment as String?,
      fit: _zorphyCopyWithIdentical(fit, _sentinel)
          ? _value.fit
          : fit as String?,
    );
  }
}

final class ZfaGridNode extends LayoutUiNode
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  ZfaGridNode.fromTrusted({
    required this.contractId,
    this.visibleWhen,
    this.style,
    required List<UiNode> children,
    this.gap,
    this.flex,
    this.padding,
    this.crossAxisCount,
    this.mainAxisSpacing,
    this.crossAxisSpacing,
    this.childAspectRatio,
  }) : children = List<UiNode>.unmodifiable(children);

  @override
  final String contractId;

  @override
  final String? visibleWhen;

  @override
  final UiStyle? style;

  @override
  final List<UiNode> children;

  @override
  final double? gap;

  @override
  final int? flex;

  @override
  final double? padding;

  final int? crossAxisCount;

  final double? mainAxisSpacing;

  final double? crossAxisSpacing;

  final double? childAspectRatio;

  static const ZfaGridNodeLenses lenses = ZfaGridNodeLenses();

  static const ZorphyValueDescriptor<ZfaGridNode> descriptor =
      _ZfaGridNodeDescriptor._();

  static const String crossAxisCountPointer = '/crossAxisCount';

  static const String mainAxisSpacingPointer = '/mainAxisSpacing';

  static const String crossAxisSpacingPointer = '/crossAxisSpacing';

  static const String childAspectRatioPointer = '/childAspectRatio';

  static const String childrenPointer = '/children';

  static const String gapPointer = '/gap';

  static const String flexPointer = '/flex';

  static const String paddingPointer = '/padding';

  static const String contractIdPointer = '/contractId';

  static const String visibleWhenPointer = '/visibleWhen';

  static const String stylePointer = '/style';

  ZfaGridNodeCopyWith get copyWith => _ZfaGridNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ZfaGridNode &&
        this.contractId == other.contractId &&
        this.visibleWhen == other.visibleWhen &&
        this.style == other.style &&
        ZorphyCollections.equals(this.children, other.children) &&
        this.gap == other.gap &&
        this.flex == other.flex &&
        this.padding == other.padding &&
        this.crossAxisCount == other.crossAxisCount &&
        this.mainAxisSpacing == other.mainAxisSpacing &&
        this.crossAxisSpacing == other.crossAxisSpacing &&
        this.childAspectRatio == other.childAspectRatio;
  }

  @override
  int get hashCode => Object.hashAll([
    contractId,
    visibleWhen,
    style,
    ZorphyCollections.hash(children),
    gap,
    flex,
    padding,
    crossAxisCount,
    mainAxisSpacing,
    crossAxisSpacing,
    childAspectRatio,
  ]);

  @override
  String toString() =>
      'ZfaGridNode(contractId: ${contractId}, visibleWhen: ${visibleWhen}, style: ${style}, children: ${children}, gap: ${gap}, flex: ${flex}, padding: ${padding}, crossAxisCount: ${crossAxisCount}, mainAxisSpacing: ${mainAxisSpacing}, crossAxisSpacing: ${crossAxisSpacing}, childAspectRatio: ${childAspectRatio})';

  static ZorphyBoundaryResult<ZfaGridNode> fromWire(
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
      return BoundaryErr<ZfaGridNode>(
        targetType: 'ZfaGridNode',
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
          'crossAxisCount',
          'mainAxisSpacing',
          'crossAxisSpacing',
          'childAspectRatio',
          'children',
          'gap',
          'flex',
          'padding',
          'contractId',
          'visibleWhen',
          'style',
          'nodeType',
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
    final Object? raw_crossAxisCount = rawMap['crossAxisCount'];
    int? _crossAxisCount;
    if (raw_crossAxisCount != null) {
      _crossAxisCount = _boundaryAs<int>(
        raw_crossAxisCount,
        crossAxisCountPointer,
        violations,
      );
    }
    final Object? raw_mainAxisSpacing = rawMap['mainAxisSpacing'];
    double? _mainAxisSpacing;
    if (raw_mainAxisSpacing != null) {
      _mainAxisSpacing = _boundaryDouble(
        raw_mainAxisSpacing,
        mainAxisSpacingPointer,
        violations,
      );
    }
    final Object? raw_crossAxisSpacing = rawMap['crossAxisSpacing'];
    double? _crossAxisSpacing;
    if (raw_crossAxisSpacing != null) {
      _crossAxisSpacing = _boundaryDouble(
        raw_crossAxisSpacing,
        crossAxisSpacingPointer,
        violations,
      );
    }
    final Object? raw_childAspectRatio = rawMap['childAspectRatio'];
    double? _childAspectRatio;
    if (raw_childAspectRatio != null) {
      _childAspectRatio = _boundaryDouble(
        raw_childAspectRatio,
        childAspectRatioPointer,
        violations,
      );
    }
    final Object? raw_children = rawMap['children'];
    List<UiNode>? _children;
    final list_children = _boundaryList(
      raw_children,
      childrenPointer,
      violations,
    );
    if (list_children != null) {
      final decoded_children = <UiNode>[];
      for (var i = 0; i < list_children.length; i++) {
        final path_children = childrenPointer + '[$i]';
        final element_children = _boundaryObject(
          list_children[i],
          path_children,
          violations,
        );
        if (element_children != null) {
          UiNode.fromWire(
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
    final Object? raw_gap = rawMap['gap'];
    double? _gap;
    if (raw_gap != null) {
      _gap = _boundaryDouble(raw_gap, gapPointer, violations);
    }
    final Object? raw_flex = rawMap['flex'];
    int? _flex;
    if (raw_flex != null) {
      _flex = _boundaryAs<int>(raw_flex, flexPointer, violations);
    }
    final Object? raw_padding = rawMap['padding'];
    double? _padding;
    if (raw_padding != null) {
      _padding = _boundaryDouble(raw_padding, paddingPointer, violations);
    }
    final Object? raw_contractId = rawMap['contractId'];
    final String? _contractId = _boundaryAs<String>(
      raw_contractId,
      contractIdPointer,
      violations,
    );
    final Object? raw_visibleWhen = rawMap['visibleWhen'];
    String? _visibleWhen;
    if (raw_visibleWhen != null) {
      _visibleWhen = _boundaryAs<String>(
        raw_visibleWhen,
        visibleWhenPointer,
        violations,
      );
    }
    final Object? raw_style = rawMap['style'];
    UiStyle? _style;
    if (raw_style != null) {
      final map_style = _boundaryObject(raw_style, stylePointer, violations);
      if (map_style != null) {
        UiStyle.fromWire(
          map_style,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _style = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, stylePointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ZfaGridNode>(
        targetType: 'ZfaGridNode',
        violations: violations,
      );
    }
    return BoundaryOk<ZfaGridNode>(
      ZfaGridNode.fromTrusted(
        crossAxisCount: _crossAxisCount,
        mainAxisSpacing: _mainAxisSpacing,
        crossAxisSpacing: _crossAxisSpacing,
        childAspectRatio: _childAspectRatio,
        children: _children!,
        gap: _gap,
        flex: _flex,
        padding: _padding,
        contractId: _contractId!,
        visibleWhen: _visibleWhen,
        style: _style,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ZfaGridNode',
      );
    }
    final map = <String, Object?>{'nodeType': 'zfa_grid_node'};
    final _crossAxisCount = this.crossAxisCount;
    if (_crossAxisCount != null) {
      map['crossAxisCount'] = _crossAxisCount;
    }
    final _mainAxisSpacing = this.mainAxisSpacing;
    if (_mainAxisSpacing != null) {
      map['mainAxisSpacing'] = _mainAxisSpacing;
    }
    final _crossAxisSpacing = this.crossAxisSpacing;
    if (_crossAxisSpacing != null) {
      map['crossAxisSpacing'] = _crossAxisSpacing;
    }
    final _childAspectRatio = this.childAspectRatio;
    if (_childAspectRatio != null) {
      map['childAspectRatio'] = _childAspectRatio;
    }
    map['children'] = this.children
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    final _gap = this.gap;
    if (_gap != null) {
      map['gap'] = _gap;
    }
    final _flex = this.flex;
    if (_flex != null) {
      map['flex'] = _flex;
    }
    final _padding = this.padding;
    if (_padding != null) {
      map['padding'] = _padding;
    }
    map['contractId'] = this.contractId;
    final _visibleWhen = this.visibleWhen;
    if (_visibleWhen != null) {
      map['visibleWhen'] = _visibleWhen;
    }
    final _style = this.style;
    if (_style != null) {
      map['style'] = _style.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    return map;
  }

  static ZorphyBoundaryResult<ZfaGridNode> fromJson(Map<String, dynamic> json) {
    return ZfaGridNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ZfaGridNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ZfaGridNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      crossAxisCountPointer => ZorphyLens<ZfaGridNode, Object?>(
        path: crossAxisCountPointer,
        get: (root) => root.crossAxisCount,
        set: (root, value) => root.copyWith(crossAxisCount: value as int?),
      ),
      mainAxisSpacingPointer => ZorphyLens<ZfaGridNode, Object?>(
        path: mainAxisSpacingPointer,
        get: (root) => root.mainAxisSpacing,
        set: (root, value) => root.copyWith(mainAxisSpacing: value as double?),
      ),
      crossAxisSpacingPointer => ZorphyLens<ZfaGridNode, Object?>(
        path: crossAxisSpacingPointer,
        get: (root) => root.crossAxisSpacing,
        set: (root, value) => root.copyWith(crossAxisSpacing: value as double?),
      ),
      childAspectRatioPointer => ZorphyLens<ZfaGridNode, Object?>(
        path: childAspectRatioPointer,
        get: (root) => root.childAspectRatio,
        set: (root, value) => root.copyWith(childAspectRatio: value as double?),
      ),
      childrenPointer => ZorphyLens<ZfaGridNode, Object?>(
        path: childrenPointer,
        get: (root) => root.children,
        set: (root, value) => root.copyWith(children: value as List<UiNode>),
      ),
      gapPointer => ZorphyLens<ZfaGridNode, Object?>(
        path: gapPointer,
        get: (root) => root.gap,
        set: (root, value) => root.copyWith(gap: value as double?),
      ),
      flexPointer => ZorphyLens<ZfaGridNode, Object?>(
        path: flexPointer,
        get: (root) => root.flex,
        set: (root, value) => root.copyWith(flex: value as int?),
      ),
      paddingPointer => ZorphyLens<ZfaGridNode, Object?>(
        path: paddingPointer,
        get: (root) => root.padding,
        set: (root, value) => root.copyWith(padding: value as double?),
      ),
      contractIdPointer => ZorphyLens<ZfaGridNode, Object?>(
        path: contractIdPointer,
        get: (root) => root.contractId,
        set: (root, value) => root.copyWith(contractId: value as String),
      ),
      visibleWhenPointer => ZorphyLens<ZfaGridNode, Object?>(
        path: visibleWhenPointer,
        get: (root) => root.visibleWhen,
        set: (root, value) => root.copyWith(visibleWhen: value as String?),
      ),
      stylePointer => ZorphyLens<ZfaGridNode, Object?>(
        path: stylePointer,
        get: (root) => root.style,
        set: (root, value) => root.copyWith(style: value as UiStyle?),
      ),
      _ => null,
    };
  }
}

abstract interface class ZfaGridNodeCopyWith {
  ZfaGridNode call({
    String? contractId,
    String? visibleWhen,
    UiStyle? style,
    List<UiNode>? children,
    double? gap,
    int? flex,
    double? padding,
    int? crossAxisCount,
    double? mainAxisSpacing,
    double? crossAxisSpacing,
    double? childAspectRatio,
  });
}

final class _ZfaGridNodeCopyWith implements ZfaGridNodeCopyWith {
  const _ZfaGridNodeCopyWith(this._value);

  final ZfaGridNode _value;

  @override
  ZfaGridNode call({
    Object? contractId,
    Object? visibleWhen = _sentinel,
    Object? style = _sentinel,
    Object? children,
    Object? gap = _sentinel,
    Object? flex = _sentinel,
    Object? padding = _sentinel,
    Object? crossAxisCount = _sentinel,
    Object? mainAxisSpacing = _sentinel,
    Object? crossAxisSpacing = _sentinel,
    Object? childAspectRatio = _sentinel,
  }) {
    _value;
    return ZfaGridNode.fromTrusted(
      contractId: contractId == null ? _value.contractId : contractId as String,
      visibleWhen: _zorphyCopyWithIdentical(visibleWhen, _sentinel)
          ? _value.visibleWhen
          : visibleWhen as String?,
      style: _zorphyCopyWithIdentical(style, _sentinel)
          ? _value.style
          : style as UiStyle?,
      children: children == null ? _value.children : children as List<UiNode>,
      gap: _zorphyCopyWithIdentical(gap, _sentinel)
          ? _value.gap
          : gap as double?,
      flex: _zorphyCopyWithIdentical(flex, _sentinel)
          ? _value.flex
          : flex as int?,
      padding: _zorphyCopyWithIdentical(padding, _sentinel)
          ? _value.padding
          : padding as double?,
      crossAxisCount: _zorphyCopyWithIdentical(crossAxisCount, _sentinel)
          ? _value.crossAxisCount
          : crossAxisCount as int?,
      mainAxisSpacing: _zorphyCopyWithIdentical(mainAxisSpacing, _sentinel)
          ? _value.mainAxisSpacing
          : mainAxisSpacing as double?,
      crossAxisSpacing: _zorphyCopyWithIdentical(crossAxisSpacing, _sentinel)
          ? _value.crossAxisSpacing
          : crossAxisSpacing as double?,
      childAspectRatio: _zorphyCopyWithIdentical(childAspectRatio, _sentinel)
          ? _value.childAspectRatio
          : childAspectRatio as double?,
    );
  }
}

final class ZfaCardNode extends LayoutUiNode
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  ZfaCardNode.fromTrusted({
    required this.contractId,
    this.visibleWhen,
    this.style,
    required List<UiNode> children,
    this.gap,
    this.flex,
    this.padding,
    this.elevation,
  }) : children = List<UiNode>.unmodifiable(children);

  @override
  final String contractId;

  @override
  final String? visibleWhen;

  @override
  final UiStyle? style;

  @override
  final List<UiNode> children;

  @override
  final double? gap;

  @override
  final int? flex;

  @override
  final double? padding;

  final double? elevation;

  static const ZfaCardNodeLenses lenses = ZfaCardNodeLenses();

  static const ZorphyValueDescriptor<ZfaCardNode> descriptor =
      _ZfaCardNodeDescriptor._();

  static const String elevationPointer = '/elevation';

  static const String childrenPointer = '/children';

  static const String gapPointer = '/gap';

  static const String flexPointer = '/flex';

  static const String paddingPointer = '/padding';

  static const String contractIdPointer = '/contractId';

  static const String visibleWhenPointer = '/visibleWhen';

  static const String stylePointer = '/style';

  ZfaCardNodeCopyWith get copyWith => _ZfaCardNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ZfaCardNode &&
        this.contractId == other.contractId &&
        this.visibleWhen == other.visibleWhen &&
        this.style == other.style &&
        ZorphyCollections.equals(this.children, other.children) &&
        this.gap == other.gap &&
        this.flex == other.flex &&
        this.padding == other.padding &&
        this.elevation == other.elevation;
  }

  @override
  int get hashCode => Object.hashAll([
    contractId,
    visibleWhen,
    style,
    ZorphyCollections.hash(children),
    gap,
    flex,
    padding,
    elevation,
  ]);

  @override
  String toString() =>
      'ZfaCardNode(contractId: ${contractId}, visibleWhen: ${visibleWhen}, style: ${style}, children: ${children}, gap: ${gap}, flex: ${flex}, padding: ${padding}, elevation: ${elevation})';

  static ZorphyBoundaryResult<ZfaCardNode> fromWire(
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
      return BoundaryErr<ZfaCardNode>(
        targetType: 'ZfaCardNode',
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
          'elevation',
          'children',
          'gap',
          'flex',
          'padding',
          'contractId',
          'visibleWhen',
          'style',
          'nodeType',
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
    final Object? raw_elevation = rawMap['elevation'];
    double? _elevation;
    if (raw_elevation != null) {
      _elevation = _boundaryDouble(raw_elevation, elevationPointer, violations);
    }
    final Object? raw_children = rawMap['children'];
    List<UiNode>? _children;
    final list_children = _boundaryList(
      raw_children,
      childrenPointer,
      violations,
    );
    if (list_children != null) {
      final decoded_children = <UiNode>[];
      for (var i = 0; i < list_children.length; i++) {
        final path_children = childrenPointer + '[$i]';
        final element_children = _boundaryObject(
          list_children[i],
          path_children,
          violations,
        );
        if (element_children != null) {
          UiNode.fromWire(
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
    final Object? raw_gap = rawMap['gap'];
    double? _gap;
    if (raw_gap != null) {
      _gap = _boundaryDouble(raw_gap, gapPointer, violations);
    }
    final Object? raw_flex = rawMap['flex'];
    int? _flex;
    if (raw_flex != null) {
      _flex = _boundaryAs<int>(raw_flex, flexPointer, violations);
    }
    final Object? raw_padding = rawMap['padding'];
    double? _padding;
    if (raw_padding != null) {
      _padding = _boundaryDouble(raw_padding, paddingPointer, violations);
    }
    final Object? raw_contractId = rawMap['contractId'];
    final String? _contractId = _boundaryAs<String>(
      raw_contractId,
      contractIdPointer,
      violations,
    );
    final Object? raw_visibleWhen = rawMap['visibleWhen'];
    String? _visibleWhen;
    if (raw_visibleWhen != null) {
      _visibleWhen = _boundaryAs<String>(
        raw_visibleWhen,
        visibleWhenPointer,
        violations,
      );
    }
    final Object? raw_style = rawMap['style'];
    UiStyle? _style;
    if (raw_style != null) {
      final map_style = _boundaryObject(raw_style, stylePointer, violations);
      if (map_style != null) {
        UiStyle.fromWire(
          map_style,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _style = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, stylePointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ZfaCardNode>(
        targetType: 'ZfaCardNode',
        violations: violations,
      );
    }
    return BoundaryOk<ZfaCardNode>(
      ZfaCardNode.fromTrusted(
        elevation: _elevation,
        children: _children!,
        gap: _gap,
        flex: _flex,
        padding: _padding,
        contractId: _contractId!,
        visibleWhen: _visibleWhen,
        style: _style,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ZfaCardNode',
      );
    }
    final map = <String, Object?>{'nodeType': 'zfa_card_node'};
    final _elevation = this.elevation;
    if (_elevation != null) {
      map['elevation'] = _elevation;
    }
    map['children'] = this.children
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    final _gap = this.gap;
    if (_gap != null) {
      map['gap'] = _gap;
    }
    final _flex = this.flex;
    if (_flex != null) {
      map['flex'] = _flex;
    }
    final _padding = this.padding;
    if (_padding != null) {
      map['padding'] = _padding;
    }
    map['contractId'] = this.contractId;
    final _visibleWhen = this.visibleWhen;
    if (_visibleWhen != null) {
      map['visibleWhen'] = _visibleWhen;
    }
    final _style = this.style;
    if (_style != null) {
      map['style'] = _style.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    return map;
  }

  static ZorphyBoundaryResult<ZfaCardNode> fromJson(Map<String, dynamic> json) {
    return ZfaCardNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ZfaCardNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ZfaCardNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      elevationPointer => ZorphyLens<ZfaCardNode, Object?>(
        path: elevationPointer,
        get: (root) => root.elevation,
        set: (root, value) => root.copyWith(elevation: value as double?),
      ),
      childrenPointer => ZorphyLens<ZfaCardNode, Object?>(
        path: childrenPointer,
        get: (root) => root.children,
        set: (root, value) => root.copyWith(children: value as List<UiNode>),
      ),
      gapPointer => ZorphyLens<ZfaCardNode, Object?>(
        path: gapPointer,
        get: (root) => root.gap,
        set: (root, value) => root.copyWith(gap: value as double?),
      ),
      flexPointer => ZorphyLens<ZfaCardNode, Object?>(
        path: flexPointer,
        get: (root) => root.flex,
        set: (root, value) => root.copyWith(flex: value as int?),
      ),
      paddingPointer => ZorphyLens<ZfaCardNode, Object?>(
        path: paddingPointer,
        get: (root) => root.padding,
        set: (root, value) => root.copyWith(padding: value as double?),
      ),
      contractIdPointer => ZorphyLens<ZfaCardNode, Object?>(
        path: contractIdPointer,
        get: (root) => root.contractId,
        set: (root, value) => root.copyWith(contractId: value as String),
      ),
      visibleWhenPointer => ZorphyLens<ZfaCardNode, Object?>(
        path: visibleWhenPointer,
        get: (root) => root.visibleWhen,
        set: (root, value) => root.copyWith(visibleWhen: value as String?),
      ),
      stylePointer => ZorphyLens<ZfaCardNode, Object?>(
        path: stylePointer,
        get: (root) => root.style,
        set: (root, value) => root.copyWith(style: value as UiStyle?),
      ),
      _ => null,
    };
  }
}

abstract interface class ZfaCardNodeCopyWith {
  ZfaCardNode call({
    String? contractId,
    String? visibleWhen,
    UiStyle? style,
    List<UiNode>? children,
    double? gap,
    int? flex,
    double? padding,
    double? elevation,
  });
}

final class _ZfaCardNodeCopyWith implements ZfaCardNodeCopyWith {
  const _ZfaCardNodeCopyWith(this._value);

  final ZfaCardNode _value;

  @override
  ZfaCardNode call({
    Object? contractId,
    Object? visibleWhen = _sentinel,
    Object? style = _sentinel,
    Object? children,
    Object? gap = _sentinel,
    Object? flex = _sentinel,
    Object? padding = _sentinel,
    Object? elevation = _sentinel,
  }) {
    _value;
    return ZfaCardNode.fromTrusted(
      contractId: contractId == null ? _value.contractId : contractId as String,
      visibleWhen: _zorphyCopyWithIdentical(visibleWhen, _sentinel)
          ? _value.visibleWhen
          : visibleWhen as String?,
      style: _zorphyCopyWithIdentical(style, _sentinel)
          ? _value.style
          : style as UiStyle?,
      children: children == null ? _value.children : children as List<UiNode>,
      gap: _zorphyCopyWithIdentical(gap, _sentinel)
          ? _value.gap
          : gap as double?,
      flex: _zorphyCopyWithIdentical(flex, _sentinel)
          ? _value.flex
          : flex as int?,
      padding: _zorphyCopyWithIdentical(padding, _sentinel)
          ? _value.padding
          : padding as double?,
      elevation: _zorphyCopyWithIdentical(elevation, _sentinel)
          ? _value.elevation
          : elevation as double?,
    );
  }
}

final class ZfaScrollNode extends LayoutUiNode
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  ZfaScrollNode.fromTrusted({
    required this.contractId,
    this.visibleWhen,
    this.style,
    required List<UiNode> children,
    this.gap,
    this.flex,
    this.padding,
    this.axis,
  }) : children = List<UiNode>.unmodifiable(children);

  @override
  final String contractId;

  @override
  final String? visibleWhen;

  @override
  final UiStyle? style;

  @override
  final List<UiNode> children;

  @override
  final double? gap;

  @override
  final int? flex;

  @override
  final double? padding;

  final String? axis;

  static const ZfaScrollNodeLenses lenses = ZfaScrollNodeLenses();

  static const ZorphyValueDescriptor<ZfaScrollNode> descriptor =
      _ZfaScrollNodeDescriptor._();

  static const String axisPointer = '/axis';

  static const String childrenPointer = '/children';

  static const String gapPointer = '/gap';

  static const String flexPointer = '/flex';

  static const String paddingPointer = '/padding';

  static const String contractIdPointer = '/contractId';

  static const String visibleWhenPointer = '/visibleWhen';

  static const String stylePointer = '/style';

  ZfaScrollNodeCopyWith get copyWith => _ZfaScrollNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ZfaScrollNode &&
        this.contractId == other.contractId &&
        this.visibleWhen == other.visibleWhen &&
        this.style == other.style &&
        ZorphyCollections.equals(this.children, other.children) &&
        this.gap == other.gap &&
        this.flex == other.flex &&
        this.padding == other.padding &&
        this.axis == other.axis;
  }

  @override
  int get hashCode => Object.hashAll([
    contractId,
    visibleWhen,
    style,
    ZorphyCollections.hash(children),
    gap,
    flex,
    padding,
    axis,
  ]);

  @override
  String toString() =>
      'ZfaScrollNode(contractId: ${contractId}, visibleWhen: ${visibleWhen}, style: ${style}, children: ${children}, gap: ${gap}, flex: ${flex}, padding: ${padding}, axis: ${axis})';

  static ZorphyBoundaryResult<ZfaScrollNode> fromWire(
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
      return BoundaryErr<ZfaScrollNode>(
        targetType: 'ZfaScrollNode',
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
          'axis',
          'children',
          'gap',
          'flex',
          'padding',
          'contractId',
          'visibleWhen',
          'style',
          'nodeType',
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
    final Object? raw_axis = rawMap['axis'];
    String? _axis;
    if (raw_axis != null) {
      _axis = _boundaryAs<String>(raw_axis, axisPointer, violations);
    }
    final Object? raw_children = rawMap['children'];
    List<UiNode>? _children;
    final list_children = _boundaryList(
      raw_children,
      childrenPointer,
      violations,
    );
    if (list_children != null) {
      final decoded_children = <UiNode>[];
      for (var i = 0; i < list_children.length; i++) {
        final path_children = childrenPointer + '[$i]';
        final element_children = _boundaryObject(
          list_children[i],
          path_children,
          violations,
        );
        if (element_children != null) {
          UiNode.fromWire(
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
    final Object? raw_gap = rawMap['gap'];
    double? _gap;
    if (raw_gap != null) {
      _gap = _boundaryDouble(raw_gap, gapPointer, violations);
    }
    final Object? raw_flex = rawMap['flex'];
    int? _flex;
    if (raw_flex != null) {
      _flex = _boundaryAs<int>(raw_flex, flexPointer, violations);
    }
    final Object? raw_padding = rawMap['padding'];
    double? _padding;
    if (raw_padding != null) {
      _padding = _boundaryDouble(raw_padding, paddingPointer, violations);
    }
    final Object? raw_contractId = rawMap['contractId'];
    final String? _contractId = _boundaryAs<String>(
      raw_contractId,
      contractIdPointer,
      violations,
    );
    final Object? raw_visibleWhen = rawMap['visibleWhen'];
    String? _visibleWhen;
    if (raw_visibleWhen != null) {
      _visibleWhen = _boundaryAs<String>(
        raw_visibleWhen,
        visibleWhenPointer,
        violations,
      );
    }
    final Object? raw_style = rawMap['style'];
    UiStyle? _style;
    if (raw_style != null) {
      final map_style = _boundaryObject(raw_style, stylePointer, violations);
      if (map_style != null) {
        UiStyle.fromWire(
          map_style,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _style = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, stylePointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ZfaScrollNode>(
        targetType: 'ZfaScrollNode',
        violations: violations,
      );
    }
    return BoundaryOk<ZfaScrollNode>(
      ZfaScrollNode.fromTrusted(
        axis: _axis,
        children: _children!,
        gap: _gap,
        flex: _flex,
        padding: _padding,
        contractId: _contractId!,
        visibleWhen: _visibleWhen,
        style: _style,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ZfaScrollNode',
      );
    }
    final map = <String, Object?>{'nodeType': 'zfa_scroll_node'};
    final _axis = this.axis;
    if (_axis != null) {
      map['axis'] = _axis;
    }
    map['children'] = this.children
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    final _gap = this.gap;
    if (_gap != null) {
      map['gap'] = _gap;
    }
    final _flex = this.flex;
    if (_flex != null) {
      map['flex'] = _flex;
    }
    final _padding = this.padding;
    if (_padding != null) {
      map['padding'] = _padding;
    }
    map['contractId'] = this.contractId;
    final _visibleWhen = this.visibleWhen;
    if (_visibleWhen != null) {
      map['visibleWhen'] = _visibleWhen;
    }
    final _style = this.style;
    if (_style != null) {
      map['style'] = _style.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    return map;
  }

  static ZorphyBoundaryResult<ZfaScrollNode> fromJson(
    Map<String, dynamic> json,
  ) {
    return ZfaScrollNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ZfaScrollNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ZfaScrollNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      axisPointer => ZorphyLens<ZfaScrollNode, Object?>(
        path: axisPointer,
        get: (root) => root.axis,
        set: (root, value) => root.copyWith(axis: value as String?),
      ),
      childrenPointer => ZorphyLens<ZfaScrollNode, Object?>(
        path: childrenPointer,
        get: (root) => root.children,
        set: (root, value) => root.copyWith(children: value as List<UiNode>),
      ),
      gapPointer => ZorphyLens<ZfaScrollNode, Object?>(
        path: gapPointer,
        get: (root) => root.gap,
        set: (root, value) => root.copyWith(gap: value as double?),
      ),
      flexPointer => ZorphyLens<ZfaScrollNode, Object?>(
        path: flexPointer,
        get: (root) => root.flex,
        set: (root, value) => root.copyWith(flex: value as int?),
      ),
      paddingPointer => ZorphyLens<ZfaScrollNode, Object?>(
        path: paddingPointer,
        get: (root) => root.padding,
        set: (root, value) => root.copyWith(padding: value as double?),
      ),
      contractIdPointer => ZorphyLens<ZfaScrollNode, Object?>(
        path: contractIdPointer,
        get: (root) => root.contractId,
        set: (root, value) => root.copyWith(contractId: value as String),
      ),
      visibleWhenPointer => ZorphyLens<ZfaScrollNode, Object?>(
        path: visibleWhenPointer,
        get: (root) => root.visibleWhen,
        set: (root, value) => root.copyWith(visibleWhen: value as String?),
      ),
      stylePointer => ZorphyLens<ZfaScrollNode, Object?>(
        path: stylePointer,
        get: (root) => root.style,
        set: (root, value) => root.copyWith(style: value as UiStyle?),
      ),
      _ => null,
    };
  }
}

abstract interface class ZfaScrollNodeCopyWith {
  ZfaScrollNode call({
    String? contractId,
    String? visibleWhen,
    UiStyle? style,
    List<UiNode>? children,
    double? gap,
    int? flex,
    double? padding,
    String? axis,
  });
}

final class _ZfaScrollNodeCopyWith implements ZfaScrollNodeCopyWith {
  const _ZfaScrollNodeCopyWith(this._value);

  final ZfaScrollNode _value;

  @override
  ZfaScrollNode call({
    Object? contractId,
    Object? visibleWhen = _sentinel,
    Object? style = _sentinel,
    Object? children,
    Object? gap = _sentinel,
    Object? flex = _sentinel,
    Object? padding = _sentinel,
    Object? axis = _sentinel,
  }) {
    _value;
    return ZfaScrollNode.fromTrusted(
      contractId: contractId == null ? _value.contractId : contractId as String,
      visibleWhen: _zorphyCopyWithIdentical(visibleWhen, _sentinel)
          ? _value.visibleWhen
          : visibleWhen as String?,
      style: _zorphyCopyWithIdentical(style, _sentinel)
          ? _value.style
          : style as UiStyle?,
      children: children == null ? _value.children : children as List<UiNode>,
      gap: _zorphyCopyWithIdentical(gap, _sentinel)
          ? _value.gap
          : gap as double?,
      flex: _zorphyCopyWithIdentical(flex, _sentinel)
          ? _value.flex
          : flex as int?,
      padding: _zorphyCopyWithIdentical(padding, _sentinel)
          ? _value.padding
          : padding as double?,
      axis: _zorphyCopyWithIdentical(axis, _sentinel)
          ? _value.axis
          : axis as String?,
    );
  }
}

final class ZfaResponsiveScaffoldNode extends LayoutUiNode
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  ZfaResponsiveScaffoldNode.fromTrusted({
    required this.contractId,
    this.visibleWhen,
    this.style,
    required List<UiNode> children,
    this.gap,
    this.flex,
    this.padding,
    this.appBar,
    this.body,
    this.bottomBar,
    this.drawer,
    this.rail,
  }) : children = List<UiNode>.unmodifiable(children);

  @override
  final String contractId;

  @override
  final String? visibleWhen;

  @override
  final UiStyle? style;

  @override
  final List<UiNode> children;

  @override
  final double? gap;

  @override
  final int? flex;

  @override
  final double? padding;

  final UiNode? appBar;

  final UiNode? body;

  final UiNode? bottomBar;

  final UiNode? drawer;

  final UiNode? rail;

  static const ZfaResponsiveScaffoldNodeLenses lenses =
      ZfaResponsiveScaffoldNodeLenses();

  static const ZorphyValueDescriptor<ZfaResponsiveScaffoldNode> descriptor =
      _ZfaResponsiveScaffoldNodeDescriptor._();

  static const String appBarPointer = '/appBar';

  static const String bodyPointer = '/body';

  static const String bottomBarPointer = '/bottomBar';

  static const String drawerPointer = '/drawer';

  static const String railPointer = '/rail';

  static const String childrenPointer = '/children';

  static const String gapPointer = '/gap';

  static const String flexPointer = '/flex';

  static const String paddingPointer = '/padding';

  static const String contractIdPointer = '/contractId';

  static const String visibleWhenPointer = '/visibleWhen';

  static const String stylePointer = '/style';

  ZfaResponsiveScaffoldNodeCopyWith get copyWith =>
      _ZfaResponsiveScaffoldNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ZfaResponsiveScaffoldNode &&
        this.contractId == other.contractId &&
        this.visibleWhen == other.visibleWhen &&
        this.style == other.style &&
        ZorphyCollections.equals(this.children, other.children) &&
        this.gap == other.gap &&
        this.flex == other.flex &&
        this.padding == other.padding &&
        this.appBar == other.appBar &&
        this.body == other.body &&
        this.bottomBar == other.bottomBar &&
        this.drawer == other.drawer &&
        this.rail == other.rail;
  }

  @override
  int get hashCode => Object.hashAll([
    contractId,
    visibleWhen,
    style,
    ZorphyCollections.hash(children),
    gap,
    flex,
    padding,
    appBar,
    body,
    bottomBar,
    drawer,
    rail,
  ]);

  @override
  String toString() =>
      'ZfaResponsiveScaffoldNode(contractId: ${contractId}, visibleWhen: ${visibleWhen}, style: ${style}, children: ${children}, gap: ${gap}, flex: ${flex}, padding: ${padding}, appBar: ${appBar}, body: ${body}, bottomBar: ${bottomBar}, drawer: ${drawer}, rail: ${rail})';

  static ZorphyBoundaryResult<ZfaResponsiveScaffoldNode> fromWire(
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
      return BoundaryErr<ZfaResponsiveScaffoldNode>(
        targetType: 'ZfaResponsiveScaffoldNode',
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
          'appBar',
          'body',
          'bottomBar',
          'drawer',
          'rail',
          'children',
          'gap',
          'flex',
          'padding',
          'contractId',
          'visibleWhen',
          'style',
          'nodeType',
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
    final Object? raw_appBar = rawMap['appBar'];
    UiNode? _appBar;
    if (raw_appBar != null) {
      final map_appBar = _boundaryObject(raw_appBar, appBarPointer, violations);
      if (map_appBar != null) {
        UiNode.fromWire(
          map_appBar,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _appBar = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, appBarPointer),
          ),
        );
      }
    }
    final Object? raw_body = rawMap['body'];
    UiNode? _body;
    if (raw_body != null) {
      final map_body = _boundaryObject(raw_body, bodyPointer, violations);
      if (map_body != null) {
        UiNode.fromWire(
          map_body,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _body = value;
          },
          (error) =>
              violations.addAll(_boundaryPrefix(error.violations, bodyPointer)),
        );
      }
    }
    final Object? raw_bottomBar = rawMap['bottomBar'];
    UiNode? _bottomBar;
    if (raw_bottomBar != null) {
      final map_bottomBar = _boundaryObject(
        raw_bottomBar,
        bottomBarPointer,
        violations,
      );
      if (map_bottomBar != null) {
        UiNode.fromWire(
          map_bottomBar,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _bottomBar = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, bottomBarPointer),
          ),
        );
      }
    }
    final Object? raw_drawer = rawMap['drawer'];
    UiNode? _drawer;
    if (raw_drawer != null) {
      final map_drawer = _boundaryObject(raw_drawer, drawerPointer, violations);
      if (map_drawer != null) {
        UiNode.fromWire(
          map_drawer,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _drawer = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, drawerPointer),
          ),
        );
      }
    }
    final Object? raw_rail = rawMap['rail'];
    UiNode? _rail;
    if (raw_rail != null) {
      final map_rail = _boundaryObject(raw_rail, railPointer, violations);
      if (map_rail != null) {
        UiNode.fromWire(
          map_rail,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _rail = value;
          },
          (error) =>
              violations.addAll(_boundaryPrefix(error.violations, railPointer)),
        );
      }
    }
    final Object? raw_children = rawMap['children'];
    List<UiNode>? _children;
    final list_children = _boundaryList(
      raw_children,
      childrenPointer,
      violations,
    );
    if (list_children != null) {
      final decoded_children = <UiNode>[];
      for (var i = 0; i < list_children.length; i++) {
        final path_children = childrenPointer + '[$i]';
        final element_children = _boundaryObject(
          list_children[i],
          path_children,
          violations,
        );
        if (element_children != null) {
          UiNode.fromWire(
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
    final Object? raw_gap = rawMap['gap'];
    double? _gap;
    if (raw_gap != null) {
      _gap = _boundaryDouble(raw_gap, gapPointer, violations);
    }
    final Object? raw_flex = rawMap['flex'];
    int? _flex;
    if (raw_flex != null) {
      _flex = _boundaryAs<int>(raw_flex, flexPointer, violations);
    }
    final Object? raw_padding = rawMap['padding'];
    double? _padding;
    if (raw_padding != null) {
      _padding = _boundaryDouble(raw_padding, paddingPointer, violations);
    }
    final Object? raw_contractId = rawMap['contractId'];
    final String? _contractId = _boundaryAs<String>(
      raw_contractId,
      contractIdPointer,
      violations,
    );
    final Object? raw_visibleWhen = rawMap['visibleWhen'];
    String? _visibleWhen;
    if (raw_visibleWhen != null) {
      _visibleWhen = _boundaryAs<String>(
        raw_visibleWhen,
        visibleWhenPointer,
        violations,
      );
    }
    final Object? raw_style = rawMap['style'];
    UiStyle? _style;
    if (raw_style != null) {
      final map_style = _boundaryObject(raw_style, stylePointer, violations);
      if (map_style != null) {
        UiStyle.fromWire(
          map_style,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _style = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, stylePointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ZfaResponsiveScaffoldNode>(
        targetType: 'ZfaResponsiveScaffoldNode',
        violations: violations,
      );
    }
    return BoundaryOk<ZfaResponsiveScaffoldNode>(
      ZfaResponsiveScaffoldNode.fromTrusted(
        appBar: _appBar,
        body: _body,
        bottomBar: _bottomBar,
        drawer: _drawer,
        rail: _rail,
        children: _children!,
        gap: _gap,
        flex: _flex,
        padding: _padding,
        contractId: _contractId!,
        visibleWhen: _visibleWhen,
        style: _style,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ZfaResponsiveScaffoldNode',
      );
    }
    final map = <String, Object?>{'nodeType': 'zfa_responsive_scaffold_node'};
    final _appBar = this.appBar;
    if (_appBar != null) {
      map['appBar'] = _appBar.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _body = this.body;
    if (_body != null) {
      map['body'] = _body.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _bottomBar = this.bottomBar;
    if (_bottomBar != null) {
      map['bottomBar'] = _bottomBar.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    final _drawer = this.drawer;
    if (_drawer != null) {
      map['drawer'] = _drawer.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    final _rail = this.rail;
    if (_rail != null) {
      map['rail'] = _rail.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    map['children'] = this.children
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    final _gap = this.gap;
    if (_gap != null) {
      map['gap'] = _gap;
    }
    final _flex = this.flex;
    if (_flex != null) {
      map['flex'] = _flex;
    }
    final _padding = this.padding;
    if (_padding != null) {
      map['padding'] = _padding;
    }
    map['contractId'] = this.contractId;
    final _visibleWhen = this.visibleWhen;
    if (_visibleWhen != null) {
      map['visibleWhen'] = _visibleWhen;
    }
    final _style = this.style;
    if (_style != null) {
      map['style'] = _style.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    return map;
  }

  static ZorphyBoundaryResult<ZfaResponsiveScaffoldNode> fromJson(
    Map<String, dynamic> json,
  ) {
    return ZfaResponsiveScaffoldNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ZfaResponsiveScaffoldNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ZfaResponsiveScaffoldNode, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      appBarPointer => ZorphyLens<ZfaResponsiveScaffoldNode, Object?>(
        path: appBarPointer,
        get: (root) => root.appBar,
        set: (root, value) => root.copyWith(appBar: value as UiNode?),
      ),
      bodyPointer => ZorphyLens<ZfaResponsiveScaffoldNode, Object?>(
        path: bodyPointer,
        get: (root) => root.body,
        set: (root, value) => root.copyWith(body: value as UiNode?),
      ),
      bottomBarPointer => ZorphyLens<ZfaResponsiveScaffoldNode, Object?>(
        path: bottomBarPointer,
        get: (root) => root.bottomBar,
        set: (root, value) => root.copyWith(bottomBar: value as UiNode?),
      ),
      drawerPointer => ZorphyLens<ZfaResponsiveScaffoldNode, Object?>(
        path: drawerPointer,
        get: (root) => root.drawer,
        set: (root, value) => root.copyWith(drawer: value as UiNode?),
      ),
      railPointer => ZorphyLens<ZfaResponsiveScaffoldNode, Object?>(
        path: railPointer,
        get: (root) => root.rail,
        set: (root, value) => root.copyWith(rail: value as UiNode?),
      ),
      childrenPointer => ZorphyLens<ZfaResponsiveScaffoldNode, Object?>(
        path: childrenPointer,
        get: (root) => root.children,
        set: (root, value) => root.copyWith(children: value as List<UiNode>),
      ),
      gapPointer => ZorphyLens<ZfaResponsiveScaffoldNode, Object?>(
        path: gapPointer,
        get: (root) => root.gap,
        set: (root, value) => root.copyWith(gap: value as double?),
      ),
      flexPointer => ZorphyLens<ZfaResponsiveScaffoldNode, Object?>(
        path: flexPointer,
        get: (root) => root.flex,
        set: (root, value) => root.copyWith(flex: value as int?),
      ),
      paddingPointer => ZorphyLens<ZfaResponsiveScaffoldNode, Object?>(
        path: paddingPointer,
        get: (root) => root.padding,
        set: (root, value) => root.copyWith(padding: value as double?),
      ),
      contractIdPointer => ZorphyLens<ZfaResponsiveScaffoldNode, Object?>(
        path: contractIdPointer,
        get: (root) => root.contractId,
        set: (root, value) => root.copyWith(contractId: value as String),
      ),
      visibleWhenPointer => ZorphyLens<ZfaResponsiveScaffoldNode, Object?>(
        path: visibleWhenPointer,
        get: (root) => root.visibleWhen,
        set: (root, value) => root.copyWith(visibleWhen: value as String?),
      ),
      stylePointer => ZorphyLens<ZfaResponsiveScaffoldNode, Object?>(
        path: stylePointer,
        get: (root) => root.style,
        set: (root, value) => root.copyWith(style: value as UiStyle?),
      ),
      _ => null,
    };
  }
}

abstract interface class ZfaResponsiveScaffoldNodeCopyWith {
  ZfaResponsiveScaffoldNode call({
    String? contractId,
    String? visibleWhen,
    UiStyle? style,
    List<UiNode>? children,
    double? gap,
    int? flex,
    double? padding,
    UiNode? appBar,
    UiNode? body,
    UiNode? bottomBar,
    UiNode? drawer,
    UiNode? rail,
  });
}

final class _ZfaResponsiveScaffoldNodeCopyWith
    implements ZfaResponsiveScaffoldNodeCopyWith {
  const _ZfaResponsiveScaffoldNodeCopyWith(this._value);

  final ZfaResponsiveScaffoldNode _value;

  @override
  ZfaResponsiveScaffoldNode call({
    Object? contractId,
    Object? visibleWhen = _sentinel,
    Object? style = _sentinel,
    Object? children,
    Object? gap = _sentinel,
    Object? flex = _sentinel,
    Object? padding = _sentinel,
    Object? appBar = _sentinel,
    Object? body = _sentinel,
    Object? bottomBar = _sentinel,
    Object? drawer = _sentinel,
    Object? rail = _sentinel,
  }) {
    _value;
    return ZfaResponsiveScaffoldNode.fromTrusted(
      contractId: contractId == null ? _value.contractId : contractId as String,
      visibleWhen: _zorphyCopyWithIdentical(visibleWhen, _sentinel)
          ? _value.visibleWhen
          : visibleWhen as String?,
      style: _zorphyCopyWithIdentical(style, _sentinel)
          ? _value.style
          : style as UiStyle?,
      children: children == null ? _value.children : children as List<UiNode>,
      gap: _zorphyCopyWithIdentical(gap, _sentinel)
          ? _value.gap
          : gap as double?,
      flex: _zorphyCopyWithIdentical(flex, _sentinel)
          ? _value.flex
          : flex as int?,
      padding: _zorphyCopyWithIdentical(padding, _sentinel)
          ? _value.padding
          : padding as double?,
      appBar: _zorphyCopyWithIdentical(appBar, _sentinel)
          ? _value.appBar
          : appBar as UiNode?,
      body: _zorphyCopyWithIdentical(body, _sentinel)
          ? _value.body
          : body as UiNode?,
      bottomBar: _zorphyCopyWithIdentical(bottomBar, _sentinel)
          ? _value.bottomBar
          : bottomBar as UiNode?,
      drawer: _zorphyCopyWithIdentical(drawer, _sentinel)
          ? _value.drawer
          : drawer as UiNode?,
      rail: _zorphyCopyWithIdentical(rail, _sentinel)
          ? _value.rail
          : rail as UiNode?,
    );
  }
}

sealed class DisplayUiNode extends UiNode
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const DisplayUiNode();

  static const ZorphyValueDescriptor<DisplayUiNode> descriptor =
      _DisplayUiNodeDescriptor._();

  static const String bindPointer = '/bind';

  static const String contractIdPointer = '/contractId';

  static const String visibleWhenPointer = '/visibleWhen';

  static const String stylePointer = '/style';

  static const String textPointer = '/text';

  static const String templatePointer = '/template';

  static const String variantPointer = '/variant';

  static const String srcPointer = '/src';

  static const String altPointer = '/alt';

  static const String fitPointer = '/fit';

  static const String widthPointer = '/width';

  static const String heightPointer = '/height';

  static const String sizePointer = '/size';

  static const String pricePointer = '/price';

  static const String compareAtPricePointer = '/compareAtPrice';

  static const String currencyPointer = '/currency';

  static const String compareAtBindPointer = '/compareAtBind';

  static const String iconPointer = '/icon';

  static const String valuePointer = '/value';

  static const String indeterminatePointer = '/indeterminate';

  String? get bind;
  static ZorphyBoundaryResult<DisplayUiNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final Object? tag = raw['nodeType'];
    if (tag is String) {
      switch (tag) {
        case 'zfa_text_node':
          return ZfaTextNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<DisplayUiNode>>(
            (value) => BoundaryOk<DisplayUiNode>(value),
            (error) => BoundaryErr<DisplayUiNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'zfa_badge_node':
          return ZfaBadgeNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<DisplayUiNode>>(
            (value) => BoundaryOk<DisplayUiNode>(value),
            (error) => BoundaryErr<DisplayUiNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'zfa_image_node':
          return ZfaImageNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<DisplayUiNode>>(
            (value) => BoundaryOk<DisplayUiNode>(value),
            (error) => BoundaryErr<DisplayUiNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'zfa_price_tag_node':
          return ZfaPriceTagNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<DisplayUiNode>>(
            (value) => BoundaryOk<DisplayUiNode>(value),
            (error) => BoundaryErr<DisplayUiNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'zfa_icon_node':
          return ZfaIconNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<DisplayUiNode>>(
            (value) => BoundaryOk<DisplayUiNode>(value),
            (error) => BoundaryErr<DisplayUiNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
        case 'zfa_progress_node':
          return ZfaProgressNode.fromWire(
            raw,
            mode: mode,
            depth: depth,
            maxDepth: maxDepth,
          ).fold<ZorphyBoundaryResult<DisplayUiNode>>(
            (value) => BoundaryOk<DisplayUiNode>(value),
            (error) => BoundaryErr<DisplayUiNode>(
              targetType: error.targetType,
              violations: error.violations,
            ),
          );
      }
    }
    return BoundaryErr<DisplayUiNode>(
      targetType: 'DisplayUiNode',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/nodeType',
          expected:
              'String (one of: zfa_text_node, zfa_badge_node, zfa_image_node, zfa_price_tag_node, zfa_icon_node, zfa_progress_node)',
          actual: _boundaryDescribe(tag),
        ),
      ],
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    final value = this;
    if (value is ZfaTextNode)
      return value.toWire(depth: depth, maxDepth: maxDepth);
    if (value is ZfaBadgeNode)
      return value.toWire(depth: depth, maxDepth: maxDepth);
    if (value is ZfaImageNode)
      return value.toWire(depth: depth, maxDepth: maxDepth);
    if (value is ZfaPriceTagNode)
      return value.toWire(depth: depth, maxDepth: maxDepth);
    if (value is ZfaIconNode)
      return value.toWire(depth: depth, maxDepth: maxDepth);
    if (value is ZfaProgressNode)
      return value.toWire(depth: depth, maxDepth: maxDepth);
    return <String, Object?>{'nodeType': '$runtimeType'};
  }

  static ZorphyBoundaryResult<DisplayUiNode> fromJson(
    Map<String, dynamic> json,
  ) {
    return DisplayUiNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [DisplayUiNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<DisplayUiNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      bindPointer => ZorphyLens<DisplayUiNode, Object?>(
        path: bindPointer,
        get: (root) => root.bind,
        set: (root, value) => switch (root) {
          ZfaTextNode _node => _node.copyWith(bind: value as String?),
          ZfaBadgeNode _node => _node.copyWith(bind: value as String?),
          ZfaImageNode _node => _node.copyWith(bind: value as String?),
          ZfaPriceTagNode _node => _node.copyWith(bind: value as String?),
          ZfaIconNode _node => _node.copyWith(bind: value as String?),
          ZfaProgressNode _node => _node.copyWith(bind: value as String?),
        },
      ),
      contractIdPointer => ZorphyLens<DisplayUiNode, Object?>(
        path: contractIdPointer,
        get: (root) => root.contractId,
        set: (root, value) => switch (root) {
          ZfaTextNode _node => _node.copyWith(contractId: value as String),
          ZfaBadgeNode _node => _node.copyWith(contractId: value as String),
          ZfaImageNode _node => _node.copyWith(contractId: value as String),
          ZfaPriceTagNode _node => _node.copyWith(contractId: value as String),
          ZfaIconNode _node => _node.copyWith(contractId: value as String),
          ZfaProgressNode _node => _node.copyWith(contractId: value as String),
        },
      ),
      visibleWhenPointer => ZorphyLens<DisplayUiNode, Object?>(
        path: visibleWhenPointer,
        get: (root) => root.visibleWhen,
        set: (root, value) => switch (root) {
          ZfaTextNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaBadgeNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaImageNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaPriceTagNode _node => _node.copyWith(
            visibleWhen: value as String?,
          ),
          ZfaIconNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaProgressNode _node => _node.copyWith(
            visibleWhen: value as String?,
          ),
        },
      ),
      stylePointer => ZorphyLens<DisplayUiNode, Object?>(
        path: stylePointer,
        get: (root) => root.style,
        set: (root, value) => switch (root) {
          ZfaTextNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaBadgeNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaImageNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaPriceTagNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaIconNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaProgressNode _node => _node.copyWith(style: value as UiStyle?),
        },
      ),
      textPointer => ZorphyLens<DisplayUiNode, Object?>(
        path: textPointer,
        get: (root) => switch (root) {
          ZfaTextNode _node => _node.text,
          ZfaBadgeNode _node => _node.text,
          ZfaIconNode _node => _node.text,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaTextNode _node => _node.copyWith(text: value as String?),
          ZfaBadgeNode _node => _node.copyWith(text: value as String?),
          ZfaIconNode _node => _node.copyWith(text: value as String?),
          _ => root,
        },
      ),
      templatePointer => ZorphyLens<DisplayUiNode, Object?>(
        path: templatePointer,
        get: (root) => switch (root) {
          ZfaTextNode _node => _node.template,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaTextNode _node => _node.copyWith(template: value as String?),
          _ => root,
        },
      ),
      variantPointer => ZorphyLens<DisplayUiNode, Object?>(
        path: variantPointer,
        get: (root) => switch (root) {
          ZfaBadgeNode _node => _node.variant,
          ZfaIconNode _node => _node.variant,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaBadgeNode _node => _node.copyWith(variant: value as String?),
          ZfaIconNode _node => _node.copyWith(variant: value as String?),
          _ => root,
        },
      ),
      srcPointer => ZorphyLens<DisplayUiNode, Object?>(
        path: srcPointer,
        get: (root) => switch (root) {
          ZfaImageNode _node => _node.src,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaImageNode _node => _node.copyWith(src: value as String?),
          _ => root,
        },
      ),
      altPointer => ZorphyLens<DisplayUiNode, Object?>(
        path: altPointer,
        get: (root) => switch (root) {
          ZfaImageNode _node => _node.alt,
          ZfaIconNode _node => _node.alt,
          ZfaProgressNode _node => _node.alt,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaImageNode _node => _node.copyWith(alt: value as String?),
          ZfaIconNode _node => _node.copyWith(alt: value as String?),
          ZfaProgressNode _node => _node.copyWith(alt: value as String?),
          _ => root,
        },
      ),
      fitPointer => ZorphyLens<DisplayUiNode, Object?>(
        path: fitPointer,
        get: (root) => switch (root) {
          ZfaImageNode _node => _node.fit,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaImageNode _node => _node.copyWith(fit: value as String?),
          _ => root,
        },
      ),
      widthPointer => ZorphyLens<DisplayUiNode, Object?>(
        path: widthPointer,
        get: (root) => switch (root) {
          ZfaImageNode _node => _node.width,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaImageNode _node => _node.copyWith(width: value as double?),
          _ => root,
        },
      ),
      heightPointer => ZorphyLens<DisplayUiNode, Object?>(
        path: heightPointer,
        get: (root) => switch (root) {
          ZfaImageNode _node => _node.height,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaImageNode _node => _node.copyWith(height: value as double?),
          _ => root,
        },
      ),
      sizePointer => ZorphyLens<DisplayUiNode, Object?>(
        path: sizePointer,
        get: (root) => switch (root) {
          ZfaImageNode _node => _node.size,
          ZfaIconNode _node => _node.size,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaImageNode _node => _node.copyWith(size: value as double?),
          ZfaIconNode _node => _node.copyWith(size: value as double?),
          _ => root,
        },
      ),
      pricePointer => ZorphyLens<DisplayUiNode, Object?>(
        path: pricePointer,
        get: (root) => switch (root) {
          ZfaPriceTagNode _node => _node.price,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaPriceTagNode _node => _node.copyWith(price: value as double?),
          _ => root,
        },
      ),
      compareAtPricePointer => ZorphyLens<DisplayUiNode, Object?>(
        path: compareAtPricePointer,
        get: (root) => switch (root) {
          ZfaPriceTagNode _node => _node.compareAtPrice,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaPriceTagNode _node => _node.copyWith(
            compareAtPrice: value as double?,
          ),
          _ => root,
        },
      ),
      currencyPointer => ZorphyLens<DisplayUiNode, Object?>(
        path: currencyPointer,
        get: (root) => switch (root) {
          ZfaPriceTagNode _node => _node.currency,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaPriceTagNode _node => _node.copyWith(currency: value as String?),
          _ => root,
        },
      ),
      compareAtBindPointer => ZorphyLens<DisplayUiNode, Object?>(
        path: compareAtBindPointer,
        get: (root) => switch (root) {
          ZfaPriceTagNode _node => _node.compareAtBind,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaPriceTagNode _node => _node.copyWith(
            compareAtBind: value as String?,
          ),
          _ => root,
        },
      ),
      iconPointer => ZorphyLens<DisplayUiNode, Object?>(
        path: iconPointer,
        get: (root) => switch (root) {
          ZfaIconNode _node => _node.icon,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaIconNode _node => _node.copyWith(icon: value as String?),
          _ => root,
        },
      ),
      valuePointer => ZorphyLens<DisplayUiNode, Object?>(
        path: valuePointer,
        get: (root) => switch (root) {
          ZfaProgressNode _node => _node.value,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaProgressNode _node => _node.copyWith(value: value as double?),
          _ => root,
        },
      ),
      indeterminatePointer => ZorphyLens<DisplayUiNode, Object?>(
        path: indeterminatePointer,
        get: (root) => switch (root) {
          ZfaProgressNode _node => _node.indeterminate,
          _ => null,
        },
        set: (root, value) => switch (root) {
          ZfaProgressNode _node => _node.copyWith(
            indeterminate: value as bool?,
          ),
          _ => root,
        },
      ),
      _ => null,
    };
  }
}

final class ZfaTextNode extends DisplayUiNode
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const ZfaTextNode.fromTrusted({
    required this.contractId,
    this.visibleWhen,
    this.style,
    this.bind,
    this.text,
    this.template,
  });

  @override
  final String contractId;

  @override
  final String? visibleWhen;

  @override
  final UiStyle? style;

  @override
  final String? bind;

  final String? text;

  final String? template;

  static const ZfaTextNodeLenses lenses = ZfaTextNodeLenses();

  static const ZorphyValueDescriptor<ZfaTextNode> descriptor =
      _ZfaTextNodeDescriptor._();

  static const String textPointer = '/text';

  static const String templatePointer = '/template';

  static const String bindPointer = '/bind';

  static const String contractIdPointer = '/contractId';

  static const String visibleWhenPointer = '/visibleWhen';

  static const String stylePointer = '/style';

  ZfaTextNodeCopyWith get copyWith => _ZfaTextNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ZfaTextNode &&
        this.contractId == other.contractId &&
        this.visibleWhen == other.visibleWhen &&
        this.style == other.style &&
        this.bind == other.bind &&
        this.text == other.text &&
        this.template == other.template;
  }

  @override
  int get hashCode =>
      Object.hashAll([contractId, visibleWhen, style, bind, text, template]);

  @override
  String toString() =>
      'ZfaTextNode(contractId: ${contractId}, visibleWhen: ${visibleWhen}, style: ${style}, bind: ${bind}, text: ${text}, template: ${template})';

  static ZorphyBoundaryResult<ZfaTextNode> fromWire(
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
      return BoundaryErr<ZfaTextNode>(
        targetType: 'ZfaTextNode',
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
          'text',
          'template',
          'bind',
          'contractId',
          'visibleWhen',
          'style',
          'nodeType',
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
    final Object? raw_text = rawMap['text'];
    String? _text;
    if (raw_text != null) {
      _text = _boundaryAs<String>(raw_text, textPointer, violations);
    }
    final Object? raw_template = rawMap['template'];
    String? _template;
    if (raw_template != null) {
      _template = _boundaryAs<String>(
        raw_template,
        templatePointer,
        violations,
      );
    }
    final Object? raw_bind = rawMap['bind'];
    String? _bind;
    if (raw_bind != null) {
      _bind = _boundaryAs<String>(raw_bind, bindPointer, violations);
    }
    final Object? raw_contractId = rawMap['contractId'];
    final String? _contractId = _boundaryAs<String>(
      raw_contractId,
      contractIdPointer,
      violations,
    );
    final Object? raw_visibleWhen = rawMap['visibleWhen'];
    String? _visibleWhen;
    if (raw_visibleWhen != null) {
      _visibleWhen = _boundaryAs<String>(
        raw_visibleWhen,
        visibleWhenPointer,
        violations,
      );
    }
    final Object? raw_style = rawMap['style'];
    UiStyle? _style;
    if (raw_style != null) {
      final map_style = _boundaryObject(raw_style, stylePointer, violations);
      if (map_style != null) {
        UiStyle.fromWire(
          map_style,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _style = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, stylePointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ZfaTextNode>(
        targetType: 'ZfaTextNode',
        violations: violations,
      );
    }
    return BoundaryOk<ZfaTextNode>(
      ZfaTextNode.fromTrusted(
        text: _text,
        template: _template,
        bind: _bind,
        contractId: _contractId!,
        visibleWhen: _visibleWhen,
        style: _style,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ZfaTextNode',
      );
    }
    final map = <String, Object?>{'nodeType': 'zfa_text_node'};
    final _text = this.text;
    if (_text != null) {
      map['text'] = _text;
    }
    final _template = this.template;
    if (_template != null) {
      map['template'] = _template;
    }
    final _bind = this.bind;
    if (_bind != null) {
      map['bind'] = _bind;
    }
    map['contractId'] = this.contractId;
    final _visibleWhen = this.visibleWhen;
    if (_visibleWhen != null) {
      map['visibleWhen'] = _visibleWhen;
    }
    final _style = this.style;
    if (_style != null) {
      map['style'] = _style.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    return map;
  }

  static ZorphyBoundaryResult<ZfaTextNode> fromJson(Map<String, dynamic> json) {
    return ZfaTextNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ZfaTextNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ZfaTextNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      textPointer => ZorphyLens<ZfaTextNode, Object?>(
        path: textPointer,
        get: (root) => root.text,
        set: (root, value) => root.copyWith(text: value as String?),
      ),
      templatePointer => ZorphyLens<ZfaTextNode, Object?>(
        path: templatePointer,
        get: (root) => root.template,
        set: (root, value) => root.copyWith(template: value as String?),
      ),
      bindPointer => ZorphyLens<ZfaTextNode, Object?>(
        path: bindPointer,
        get: (root) => root.bind,
        set: (root, value) => root.copyWith(bind: value as String?),
      ),
      contractIdPointer => ZorphyLens<ZfaTextNode, Object?>(
        path: contractIdPointer,
        get: (root) => root.contractId,
        set: (root, value) => root.copyWith(contractId: value as String),
      ),
      visibleWhenPointer => ZorphyLens<ZfaTextNode, Object?>(
        path: visibleWhenPointer,
        get: (root) => root.visibleWhen,
        set: (root, value) => root.copyWith(visibleWhen: value as String?),
      ),
      stylePointer => ZorphyLens<ZfaTextNode, Object?>(
        path: stylePointer,
        get: (root) => root.style,
        set: (root, value) => root.copyWith(style: value as UiStyle?),
      ),
      _ => null,
    };
  }
}

abstract interface class ZfaTextNodeCopyWith {
  ZfaTextNode call({
    String? contractId,
    String? visibleWhen,
    UiStyle? style,
    String? bind,
    String? text,
    String? template,
  });
}

final class _ZfaTextNodeCopyWith implements ZfaTextNodeCopyWith {
  const _ZfaTextNodeCopyWith(this._value);

  final ZfaTextNode _value;

  @override
  ZfaTextNode call({
    Object? contractId,
    Object? visibleWhen = _sentinel,
    Object? style = _sentinel,
    Object? bind = _sentinel,
    Object? text = _sentinel,
    Object? template = _sentinel,
  }) {
    _value;
    return ZfaTextNode.fromTrusted(
      contractId: contractId == null ? _value.contractId : contractId as String,
      visibleWhen: _zorphyCopyWithIdentical(visibleWhen, _sentinel)
          ? _value.visibleWhen
          : visibleWhen as String?,
      style: _zorphyCopyWithIdentical(style, _sentinel)
          ? _value.style
          : style as UiStyle?,
      bind: _zorphyCopyWithIdentical(bind, _sentinel)
          ? _value.bind
          : bind as String?,
      text: _zorphyCopyWithIdentical(text, _sentinel)
          ? _value.text
          : text as String?,
      template: _zorphyCopyWithIdentical(template, _sentinel)
          ? _value.template
          : template as String?,
    );
  }
}

final class ZfaBadgeNode extends DisplayUiNode
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const ZfaBadgeNode.fromTrusted({
    required this.contractId,
    this.visibleWhen,
    this.style,
    this.bind,
    this.text,
    this.variant,
  });

  @override
  final String contractId;

  @override
  final String? visibleWhen;

  @override
  final UiStyle? style;

  @override
  final String? bind;

  final String? text;

  final String? variant;

  static const ZfaBadgeNodeLenses lenses = ZfaBadgeNodeLenses();

  static const ZorphyValueDescriptor<ZfaBadgeNode> descriptor =
      _ZfaBadgeNodeDescriptor._();

  static const String textPointer = '/text';

  static const String variantPointer = '/variant';

  static const String bindPointer = '/bind';

  static const String contractIdPointer = '/contractId';

  static const String visibleWhenPointer = '/visibleWhen';

  static const String stylePointer = '/style';

  ZfaBadgeNodeCopyWith get copyWith => _ZfaBadgeNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ZfaBadgeNode &&
        this.contractId == other.contractId &&
        this.visibleWhen == other.visibleWhen &&
        this.style == other.style &&
        this.bind == other.bind &&
        this.text == other.text &&
        this.variant == other.variant;
  }

  @override
  int get hashCode =>
      Object.hashAll([contractId, visibleWhen, style, bind, text, variant]);

  @override
  String toString() =>
      'ZfaBadgeNode(contractId: ${contractId}, visibleWhen: ${visibleWhen}, style: ${style}, bind: ${bind}, text: ${text}, variant: ${variant})';

  static ZorphyBoundaryResult<ZfaBadgeNode> fromWire(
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
      return BoundaryErr<ZfaBadgeNode>(
        targetType: 'ZfaBadgeNode',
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
          'text',
          'variant',
          'bind',
          'contractId',
          'visibleWhen',
          'style',
          'nodeType',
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
    final Object? raw_text = rawMap['text'];
    String? _text;
    if (raw_text != null) {
      _text = _boundaryAs<String>(raw_text, textPointer, violations);
    }
    final Object? raw_variant = rawMap['variant'];
    String? _variant;
    if (raw_variant != null) {
      _variant = _boundaryAs<String>(raw_variant, variantPointer, violations);
    }
    final Object? raw_bind = rawMap['bind'];
    String? _bind;
    if (raw_bind != null) {
      _bind = _boundaryAs<String>(raw_bind, bindPointer, violations);
    }
    final Object? raw_contractId = rawMap['contractId'];
    final String? _contractId = _boundaryAs<String>(
      raw_contractId,
      contractIdPointer,
      violations,
    );
    final Object? raw_visibleWhen = rawMap['visibleWhen'];
    String? _visibleWhen;
    if (raw_visibleWhen != null) {
      _visibleWhen = _boundaryAs<String>(
        raw_visibleWhen,
        visibleWhenPointer,
        violations,
      );
    }
    final Object? raw_style = rawMap['style'];
    UiStyle? _style;
    if (raw_style != null) {
      final map_style = _boundaryObject(raw_style, stylePointer, violations);
      if (map_style != null) {
        UiStyle.fromWire(
          map_style,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _style = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, stylePointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ZfaBadgeNode>(
        targetType: 'ZfaBadgeNode',
        violations: violations,
      );
    }
    return BoundaryOk<ZfaBadgeNode>(
      ZfaBadgeNode.fromTrusted(
        text: _text,
        variant: _variant,
        bind: _bind,
        contractId: _contractId!,
        visibleWhen: _visibleWhen,
        style: _style,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ZfaBadgeNode',
      );
    }
    final map = <String, Object?>{'nodeType': 'zfa_badge_node'};
    final _text = this.text;
    if (_text != null) {
      map['text'] = _text;
    }
    final _variant = this.variant;
    if (_variant != null) {
      map['variant'] = _variant;
    }
    final _bind = this.bind;
    if (_bind != null) {
      map['bind'] = _bind;
    }
    map['contractId'] = this.contractId;
    final _visibleWhen = this.visibleWhen;
    if (_visibleWhen != null) {
      map['visibleWhen'] = _visibleWhen;
    }
    final _style = this.style;
    if (_style != null) {
      map['style'] = _style.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    return map;
  }

  static ZorphyBoundaryResult<ZfaBadgeNode> fromJson(
    Map<String, dynamic> json,
  ) {
    return ZfaBadgeNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ZfaBadgeNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ZfaBadgeNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      textPointer => ZorphyLens<ZfaBadgeNode, Object?>(
        path: textPointer,
        get: (root) => root.text,
        set: (root, value) => root.copyWith(text: value as String?),
      ),
      variantPointer => ZorphyLens<ZfaBadgeNode, Object?>(
        path: variantPointer,
        get: (root) => root.variant,
        set: (root, value) => root.copyWith(variant: value as String?),
      ),
      bindPointer => ZorphyLens<ZfaBadgeNode, Object?>(
        path: bindPointer,
        get: (root) => root.bind,
        set: (root, value) => root.copyWith(bind: value as String?),
      ),
      contractIdPointer => ZorphyLens<ZfaBadgeNode, Object?>(
        path: contractIdPointer,
        get: (root) => root.contractId,
        set: (root, value) => root.copyWith(contractId: value as String),
      ),
      visibleWhenPointer => ZorphyLens<ZfaBadgeNode, Object?>(
        path: visibleWhenPointer,
        get: (root) => root.visibleWhen,
        set: (root, value) => root.copyWith(visibleWhen: value as String?),
      ),
      stylePointer => ZorphyLens<ZfaBadgeNode, Object?>(
        path: stylePointer,
        get: (root) => root.style,
        set: (root, value) => root.copyWith(style: value as UiStyle?),
      ),
      _ => null,
    };
  }
}

abstract interface class ZfaBadgeNodeCopyWith {
  ZfaBadgeNode call({
    String? contractId,
    String? visibleWhen,
    UiStyle? style,
    String? bind,
    String? text,
    String? variant,
  });
}

final class _ZfaBadgeNodeCopyWith implements ZfaBadgeNodeCopyWith {
  const _ZfaBadgeNodeCopyWith(this._value);

  final ZfaBadgeNode _value;

  @override
  ZfaBadgeNode call({
    Object? contractId,
    Object? visibleWhen = _sentinel,
    Object? style = _sentinel,
    Object? bind = _sentinel,
    Object? text = _sentinel,
    Object? variant = _sentinel,
  }) {
    _value;
    return ZfaBadgeNode.fromTrusted(
      contractId: contractId == null ? _value.contractId : contractId as String,
      visibleWhen: _zorphyCopyWithIdentical(visibleWhen, _sentinel)
          ? _value.visibleWhen
          : visibleWhen as String?,
      style: _zorphyCopyWithIdentical(style, _sentinel)
          ? _value.style
          : style as UiStyle?,
      bind: _zorphyCopyWithIdentical(bind, _sentinel)
          ? _value.bind
          : bind as String?,
      text: _zorphyCopyWithIdentical(text, _sentinel)
          ? _value.text
          : text as String?,
      variant: _zorphyCopyWithIdentical(variant, _sentinel)
          ? _value.variant
          : variant as String?,
    );
  }
}

final class ZfaImageNode extends DisplayUiNode
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const ZfaImageNode.fromTrusted({
    required this.contractId,
    this.visibleWhen,
    this.style,
    this.bind,
    this.src,
    this.alt,
    this.fit,
    this.width,
    this.height,
    this.size,
  });

  @override
  final String contractId;

  @override
  final String? visibleWhen;

  @override
  final UiStyle? style;

  @override
  final String? bind;

  final String? src;

  final String? alt;

  final String? fit;

  final double? width;

  final double? height;

  final double? size;

  static const ZfaImageNodeLenses lenses = ZfaImageNodeLenses();

  static const ZorphyValueDescriptor<ZfaImageNode> descriptor =
      _ZfaImageNodeDescriptor._();

  static const String srcPointer = '/src';

  static const String altPointer = '/alt';

  static const String fitPointer = '/fit';

  static const String widthPointer = '/width';

  static const String heightPointer = '/height';

  static const String sizePointer = '/size';

  static const String bindPointer = '/bind';

  static const String contractIdPointer = '/contractId';

  static const String visibleWhenPointer = '/visibleWhen';

  static const String stylePointer = '/style';

  ZfaImageNodeCopyWith get copyWith => _ZfaImageNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ZfaImageNode &&
        this.contractId == other.contractId &&
        this.visibleWhen == other.visibleWhen &&
        this.style == other.style &&
        this.bind == other.bind &&
        this.src == other.src &&
        this.alt == other.alt &&
        this.fit == other.fit &&
        this.width == other.width &&
        this.height == other.height &&
        this.size == other.size;
  }

  @override
  int get hashCode => Object.hashAll([
    contractId,
    visibleWhen,
    style,
    bind,
    src,
    alt,
    fit,
    width,
    height,
    size,
  ]);

  @override
  String toString() =>
      'ZfaImageNode(contractId: ${contractId}, visibleWhen: ${visibleWhen}, style: ${style}, bind: ${bind}, src: ${src}, alt: ${alt}, fit: ${fit}, width: ${width}, height: ${height}, size: ${size})';

  static ZorphyBoundaryResult<ZfaImageNode> fromWire(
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
      return BoundaryErr<ZfaImageNode>(
        targetType: 'ZfaImageNode',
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
          'alt',
          'fit',
          'width',
          'height',
          'size',
          'bind',
          'contractId',
          'visibleWhen',
          'style',
          'nodeType',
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
    String? _src;
    if (raw_src != null) {
      _src = _boundaryAs<String>(raw_src, srcPointer, violations);
    }
    final Object? raw_alt = rawMap['alt'];
    String? _alt;
    if (raw_alt != null) {
      _alt = _boundaryAs<String>(raw_alt, altPointer, violations);
    }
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
    final Object? raw_size = rawMap['size'];
    double? _size;
    if (raw_size != null) {
      _size = _boundaryDouble(raw_size, sizePointer, violations);
    }
    final Object? raw_bind = rawMap['bind'];
    String? _bind;
    if (raw_bind != null) {
      _bind = _boundaryAs<String>(raw_bind, bindPointer, violations);
    }
    final Object? raw_contractId = rawMap['contractId'];
    final String? _contractId = _boundaryAs<String>(
      raw_contractId,
      contractIdPointer,
      violations,
    );
    final Object? raw_visibleWhen = rawMap['visibleWhen'];
    String? _visibleWhen;
    if (raw_visibleWhen != null) {
      _visibleWhen = _boundaryAs<String>(
        raw_visibleWhen,
        visibleWhenPointer,
        violations,
      );
    }
    final Object? raw_style = rawMap['style'];
    UiStyle? _style;
    if (raw_style != null) {
      final map_style = _boundaryObject(raw_style, stylePointer, violations);
      if (map_style != null) {
        UiStyle.fromWire(
          map_style,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _style = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, stylePointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ZfaImageNode>(
        targetType: 'ZfaImageNode',
        violations: violations,
      );
    }
    return BoundaryOk<ZfaImageNode>(
      ZfaImageNode.fromTrusted(
        src: _src,
        alt: _alt,
        fit: _fit,
        width: _width,
        height: _height,
        size: _size,
        bind: _bind,
        contractId: _contractId!,
        visibleWhen: _visibleWhen,
        style: _style,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ZfaImageNode',
      );
    }
    final map = <String, Object?>{'nodeType': 'zfa_image_node'};
    final _src = this.src;
    if (_src != null) {
      map['src'] = _src;
    }
    final _alt = this.alt;
    if (_alt != null) {
      map['alt'] = _alt;
    }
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
    final _size = this.size;
    if (_size != null) {
      map['size'] = _size;
    }
    final _bind = this.bind;
    if (_bind != null) {
      map['bind'] = _bind;
    }
    map['contractId'] = this.contractId;
    final _visibleWhen = this.visibleWhen;
    if (_visibleWhen != null) {
      map['visibleWhen'] = _visibleWhen;
    }
    final _style = this.style;
    if (_style != null) {
      map['style'] = _style.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    return map;
  }

  static ZorphyBoundaryResult<ZfaImageNode> fromJson(
    Map<String, dynamic> json,
  ) {
    return ZfaImageNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ZfaImageNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ZfaImageNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      srcPointer => ZorphyLens<ZfaImageNode, Object?>(
        path: srcPointer,
        get: (root) => root.src,
        set: (root, value) => root.copyWith(src: value as String?),
      ),
      altPointer => ZorphyLens<ZfaImageNode, Object?>(
        path: altPointer,
        get: (root) => root.alt,
        set: (root, value) => root.copyWith(alt: value as String?),
      ),
      fitPointer => ZorphyLens<ZfaImageNode, Object?>(
        path: fitPointer,
        get: (root) => root.fit,
        set: (root, value) => root.copyWith(fit: value as String?),
      ),
      widthPointer => ZorphyLens<ZfaImageNode, Object?>(
        path: widthPointer,
        get: (root) => root.width,
        set: (root, value) => root.copyWith(width: value as double?),
      ),
      heightPointer => ZorphyLens<ZfaImageNode, Object?>(
        path: heightPointer,
        get: (root) => root.height,
        set: (root, value) => root.copyWith(height: value as double?),
      ),
      sizePointer => ZorphyLens<ZfaImageNode, Object?>(
        path: sizePointer,
        get: (root) => root.size,
        set: (root, value) => root.copyWith(size: value as double?),
      ),
      bindPointer => ZorphyLens<ZfaImageNode, Object?>(
        path: bindPointer,
        get: (root) => root.bind,
        set: (root, value) => root.copyWith(bind: value as String?),
      ),
      contractIdPointer => ZorphyLens<ZfaImageNode, Object?>(
        path: contractIdPointer,
        get: (root) => root.contractId,
        set: (root, value) => root.copyWith(contractId: value as String),
      ),
      visibleWhenPointer => ZorphyLens<ZfaImageNode, Object?>(
        path: visibleWhenPointer,
        get: (root) => root.visibleWhen,
        set: (root, value) => root.copyWith(visibleWhen: value as String?),
      ),
      stylePointer => ZorphyLens<ZfaImageNode, Object?>(
        path: stylePointer,
        get: (root) => root.style,
        set: (root, value) => root.copyWith(style: value as UiStyle?),
      ),
      _ => null,
    };
  }
}

abstract interface class ZfaImageNodeCopyWith {
  ZfaImageNode call({
    String? contractId,
    String? visibleWhen,
    UiStyle? style,
    String? bind,
    String? src,
    String? alt,
    String? fit,
    double? width,
    double? height,
    double? size,
  });
}

final class _ZfaImageNodeCopyWith implements ZfaImageNodeCopyWith {
  const _ZfaImageNodeCopyWith(this._value);

  final ZfaImageNode _value;

  @override
  ZfaImageNode call({
    Object? contractId,
    Object? visibleWhen = _sentinel,
    Object? style = _sentinel,
    Object? bind = _sentinel,
    Object? src = _sentinel,
    Object? alt = _sentinel,
    Object? fit = _sentinel,
    Object? width = _sentinel,
    Object? height = _sentinel,
    Object? size = _sentinel,
  }) {
    _value;
    return ZfaImageNode.fromTrusted(
      contractId: contractId == null ? _value.contractId : contractId as String,
      visibleWhen: _zorphyCopyWithIdentical(visibleWhen, _sentinel)
          ? _value.visibleWhen
          : visibleWhen as String?,
      style: _zorphyCopyWithIdentical(style, _sentinel)
          ? _value.style
          : style as UiStyle?,
      bind: _zorphyCopyWithIdentical(bind, _sentinel)
          ? _value.bind
          : bind as String?,
      src: _zorphyCopyWithIdentical(src, _sentinel)
          ? _value.src
          : src as String?,
      alt: _zorphyCopyWithIdentical(alt, _sentinel)
          ? _value.alt
          : alt as String?,
      fit: _zorphyCopyWithIdentical(fit, _sentinel)
          ? _value.fit
          : fit as String?,
      width: _zorphyCopyWithIdentical(width, _sentinel)
          ? _value.width
          : width as double?,
      height: _zorphyCopyWithIdentical(height, _sentinel)
          ? _value.height
          : height as double?,
      size: _zorphyCopyWithIdentical(size, _sentinel)
          ? _value.size
          : size as double?,
    );
  }
}

final class ZfaPriceTagNode extends DisplayUiNode
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const ZfaPriceTagNode.fromTrusted({
    required this.contractId,
    this.visibleWhen,
    this.style,
    this.bind,
    this.price,
    this.compareAtPrice,
    this.currency,
    this.compareAtBind,
  });

  @override
  final String contractId;

  @override
  final String? visibleWhen;

  @override
  final UiStyle? style;

  @override
  final String? bind;

  final double? price;

  final double? compareAtPrice;

  final String? currency;

  final String? compareAtBind;

  static const ZfaPriceTagNodeLenses lenses = ZfaPriceTagNodeLenses();

  static const ZorphyValueDescriptor<ZfaPriceTagNode> descriptor =
      _ZfaPriceTagNodeDescriptor._();

  static const String pricePointer = '/price';

  static const String compareAtPricePointer = '/compareAtPrice';

  static const String currencyPointer = '/currency';

  static const String compareAtBindPointer = '/compareAtBind';

  static const String bindPointer = '/bind';

  static const String contractIdPointer = '/contractId';

  static const String visibleWhenPointer = '/visibleWhen';

  static const String stylePointer = '/style';

  ZfaPriceTagNodeCopyWith get copyWith => _ZfaPriceTagNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ZfaPriceTagNode &&
        this.contractId == other.contractId &&
        this.visibleWhen == other.visibleWhen &&
        this.style == other.style &&
        this.bind == other.bind &&
        this.price == other.price &&
        this.compareAtPrice == other.compareAtPrice &&
        this.currency == other.currency &&
        this.compareAtBind == other.compareAtBind;
  }

  @override
  int get hashCode => Object.hashAll([
    contractId,
    visibleWhen,
    style,
    bind,
    price,
    compareAtPrice,
    currency,
    compareAtBind,
  ]);

  @override
  String toString() =>
      'ZfaPriceTagNode(contractId: ${contractId}, visibleWhen: ${visibleWhen}, style: ${style}, bind: ${bind}, price: ${price}, compareAtPrice: ${compareAtPrice}, currency: ${currency}, compareAtBind: ${compareAtBind})';

  static ZorphyBoundaryResult<ZfaPriceTagNode> fromWire(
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
      return BoundaryErr<ZfaPriceTagNode>(
        targetType: 'ZfaPriceTagNode',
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
          'price',
          'compareAtPrice',
          'currency',
          'compareAtBind',
          'bind',
          'contractId',
          'visibleWhen',
          'style',
          'nodeType',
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
    final Object? raw_price = rawMap['price'];
    double? _price;
    if (raw_price != null) {
      _price = _boundaryDouble(raw_price, pricePointer, violations);
    }
    final Object? raw_compareAtPrice = rawMap['compareAtPrice'];
    double? _compareAtPrice;
    if (raw_compareAtPrice != null) {
      _compareAtPrice = _boundaryDouble(
        raw_compareAtPrice,
        compareAtPricePointer,
        violations,
      );
    }
    final Object? raw_currency = rawMap['currency'];
    String? _currency;
    if (raw_currency != null) {
      _currency = _boundaryAs<String>(
        raw_currency,
        currencyPointer,
        violations,
      );
    }
    final Object? raw_compareAtBind = rawMap['compareAtBind'];
    String? _compareAtBind;
    if (raw_compareAtBind != null) {
      _compareAtBind = _boundaryAs<String>(
        raw_compareAtBind,
        compareAtBindPointer,
        violations,
      );
    }
    final Object? raw_bind = rawMap['bind'];
    String? _bind;
    if (raw_bind != null) {
      _bind = _boundaryAs<String>(raw_bind, bindPointer, violations);
    }
    final Object? raw_contractId = rawMap['contractId'];
    final String? _contractId = _boundaryAs<String>(
      raw_contractId,
      contractIdPointer,
      violations,
    );
    final Object? raw_visibleWhen = rawMap['visibleWhen'];
    String? _visibleWhen;
    if (raw_visibleWhen != null) {
      _visibleWhen = _boundaryAs<String>(
        raw_visibleWhen,
        visibleWhenPointer,
        violations,
      );
    }
    final Object? raw_style = rawMap['style'];
    UiStyle? _style;
    if (raw_style != null) {
      final map_style = _boundaryObject(raw_style, stylePointer, violations);
      if (map_style != null) {
        UiStyle.fromWire(
          map_style,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _style = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, stylePointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ZfaPriceTagNode>(
        targetType: 'ZfaPriceTagNode',
        violations: violations,
      );
    }
    return BoundaryOk<ZfaPriceTagNode>(
      ZfaPriceTagNode.fromTrusted(
        price: _price,
        compareAtPrice: _compareAtPrice,
        currency: _currency,
        compareAtBind: _compareAtBind,
        bind: _bind,
        contractId: _contractId!,
        visibleWhen: _visibleWhen,
        style: _style,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ZfaPriceTagNode',
      );
    }
    final map = <String, Object?>{'nodeType': 'zfa_price_tag_node'};
    final _price = this.price;
    if (_price != null) {
      map['price'] = _price;
    }
    final _compareAtPrice = this.compareAtPrice;
    if (_compareAtPrice != null) {
      map['compareAtPrice'] = _compareAtPrice;
    }
    final _currency = this.currency;
    if (_currency != null) {
      map['currency'] = _currency;
    }
    final _compareAtBind = this.compareAtBind;
    if (_compareAtBind != null) {
      map['compareAtBind'] = _compareAtBind;
    }
    final _bind = this.bind;
    if (_bind != null) {
      map['bind'] = _bind;
    }
    map['contractId'] = this.contractId;
    final _visibleWhen = this.visibleWhen;
    if (_visibleWhen != null) {
      map['visibleWhen'] = _visibleWhen;
    }
    final _style = this.style;
    if (_style != null) {
      map['style'] = _style.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    return map;
  }

  static ZorphyBoundaryResult<ZfaPriceTagNode> fromJson(
    Map<String, dynamic> json,
  ) {
    return ZfaPriceTagNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ZfaPriceTagNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ZfaPriceTagNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      pricePointer => ZorphyLens<ZfaPriceTagNode, Object?>(
        path: pricePointer,
        get: (root) => root.price,
        set: (root, value) => root.copyWith(price: value as double?),
      ),
      compareAtPricePointer => ZorphyLens<ZfaPriceTagNode, Object?>(
        path: compareAtPricePointer,
        get: (root) => root.compareAtPrice,
        set: (root, value) => root.copyWith(compareAtPrice: value as double?),
      ),
      currencyPointer => ZorphyLens<ZfaPriceTagNode, Object?>(
        path: currencyPointer,
        get: (root) => root.currency,
        set: (root, value) => root.copyWith(currency: value as String?),
      ),
      compareAtBindPointer => ZorphyLens<ZfaPriceTagNode, Object?>(
        path: compareAtBindPointer,
        get: (root) => root.compareAtBind,
        set: (root, value) => root.copyWith(compareAtBind: value as String?),
      ),
      bindPointer => ZorphyLens<ZfaPriceTagNode, Object?>(
        path: bindPointer,
        get: (root) => root.bind,
        set: (root, value) => root.copyWith(bind: value as String?),
      ),
      contractIdPointer => ZorphyLens<ZfaPriceTagNode, Object?>(
        path: contractIdPointer,
        get: (root) => root.contractId,
        set: (root, value) => root.copyWith(contractId: value as String),
      ),
      visibleWhenPointer => ZorphyLens<ZfaPriceTagNode, Object?>(
        path: visibleWhenPointer,
        get: (root) => root.visibleWhen,
        set: (root, value) => root.copyWith(visibleWhen: value as String?),
      ),
      stylePointer => ZorphyLens<ZfaPriceTagNode, Object?>(
        path: stylePointer,
        get: (root) => root.style,
        set: (root, value) => root.copyWith(style: value as UiStyle?),
      ),
      _ => null,
    };
  }
}

abstract interface class ZfaPriceTagNodeCopyWith {
  ZfaPriceTagNode call({
    String? contractId,
    String? visibleWhen,
    UiStyle? style,
    String? bind,
    double? price,
    double? compareAtPrice,
    String? currency,
    String? compareAtBind,
  });
}

final class _ZfaPriceTagNodeCopyWith implements ZfaPriceTagNodeCopyWith {
  const _ZfaPriceTagNodeCopyWith(this._value);

  final ZfaPriceTagNode _value;

  @override
  ZfaPriceTagNode call({
    Object? contractId,
    Object? visibleWhen = _sentinel,
    Object? style = _sentinel,
    Object? bind = _sentinel,
    Object? price = _sentinel,
    Object? compareAtPrice = _sentinel,
    Object? currency = _sentinel,
    Object? compareAtBind = _sentinel,
  }) {
    _value;
    return ZfaPriceTagNode.fromTrusted(
      contractId: contractId == null ? _value.contractId : contractId as String,
      visibleWhen: _zorphyCopyWithIdentical(visibleWhen, _sentinel)
          ? _value.visibleWhen
          : visibleWhen as String?,
      style: _zorphyCopyWithIdentical(style, _sentinel)
          ? _value.style
          : style as UiStyle?,
      bind: _zorphyCopyWithIdentical(bind, _sentinel)
          ? _value.bind
          : bind as String?,
      price: _zorphyCopyWithIdentical(price, _sentinel)
          ? _value.price
          : price as double?,
      compareAtPrice: _zorphyCopyWithIdentical(compareAtPrice, _sentinel)
          ? _value.compareAtPrice
          : compareAtPrice as double?,
      currency: _zorphyCopyWithIdentical(currency, _sentinel)
          ? _value.currency
          : currency as String?,
      compareAtBind: _zorphyCopyWithIdentical(compareAtBind, _sentinel)
          ? _value.compareAtBind
          : compareAtBind as String?,
    );
  }
}

final class ZfaIconNode extends DisplayUiNode
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const ZfaIconNode.fromTrusted({
    required this.contractId,
    this.visibleWhen,
    this.style,
    this.bind,
    this.icon,
    this.text,
    this.variant,
    this.size,
    this.alt,
  });

  @override
  final String contractId;

  @override
  final String? visibleWhen;

  @override
  final UiStyle? style;

  @override
  final String? bind;

  final String? icon;

  final String? text;

  final String? variant;

  final double? size;

  final String? alt;

  static const ZfaIconNodeLenses lenses = ZfaIconNodeLenses();

  static const ZorphyValueDescriptor<ZfaIconNode> descriptor =
      _ZfaIconNodeDescriptor._();

  static const String iconPointer = '/icon';

  static const String textPointer = '/text';

  static const String variantPointer = '/variant';

  static const String sizePointer = '/size';

  static const String altPointer = '/alt';

  static const String bindPointer = '/bind';

  static const String contractIdPointer = '/contractId';

  static const String visibleWhenPointer = '/visibleWhen';

  static const String stylePointer = '/style';

  ZfaIconNodeCopyWith get copyWith => _ZfaIconNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ZfaIconNode &&
        this.contractId == other.contractId &&
        this.visibleWhen == other.visibleWhen &&
        this.style == other.style &&
        this.bind == other.bind &&
        this.icon == other.icon &&
        this.text == other.text &&
        this.variant == other.variant &&
        this.size == other.size &&
        this.alt == other.alt;
  }

  @override
  int get hashCode => Object.hashAll([
    contractId,
    visibleWhen,
    style,
    bind,
    icon,
    text,
    variant,
    size,
    alt,
  ]);

  @override
  String toString() =>
      'ZfaIconNode(contractId: ${contractId}, visibleWhen: ${visibleWhen}, style: ${style}, bind: ${bind}, icon: ${icon}, text: ${text}, variant: ${variant}, size: ${size}, alt: ${alt})';

  static ZorphyBoundaryResult<ZfaIconNode> fromWire(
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
      return BoundaryErr<ZfaIconNode>(
        targetType: 'ZfaIconNode',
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
          'icon',
          'text',
          'variant',
          'size',
          'alt',
          'bind',
          'contractId',
          'visibleWhen',
          'style',
          'nodeType',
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
    final Object? raw_icon = rawMap['icon'];
    String? _icon;
    if (raw_icon != null) {
      _icon = _boundaryAs<String>(raw_icon, iconPointer, violations);
    }
    final Object? raw_text = rawMap['text'];
    String? _text;
    if (raw_text != null) {
      _text = _boundaryAs<String>(raw_text, textPointer, violations);
    }
    final Object? raw_variant = rawMap['variant'];
    String? _variant;
    if (raw_variant != null) {
      _variant = _boundaryAs<String>(raw_variant, variantPointer, violations);
    }
    final Object? raw_size = rawMap['size'];
    double? _size;
    if (raw_size != null) {
      _size = _boundaryDouble(raw_size, sizePointer, violations);
    }
    final Object? raw_alt = rawMap['alt'];
    String? _alt;
    if (raw_alt != null) {
      _alt = _boundaryAs<String>(raw_alt, altPointer, violations);
    }
    final Object? raw_bind = rawMap['bind'];
    String? _bind;
    if (raw_bind != null) {
      _bind = _boundaryAs<String>(raw_bind, bindPointer, violations);
    }
    final Object? raw_contractId = rawMap['contractId'];
    final String? _contractId = _boundaryAs<String>(
      raw_contractId,
      contractIdPointer,
      violations,
    );
    final Object? raw_visibleWhen = rawMap['visibleWhen'];
    String? _visibleWhen;
    if (raw_visibleWhen != null) {
      _visibleWhen = _boundaryAs<String>(
        raw_visibleWhen,
        visibleWhenPointer,
        violations,
      );
    }
    final Object? raw_style = rawMap['style'];
    UiStyle? _style;
    if (raw_style != null) {
      final map_style = _boundaryObject(raw_style, stylePointer, violations);
      if (map_style != null) {
        UiStyle.fromWire(
          map_style,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _style = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, stylePointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ZfaIconNode>(
        targetType: 'ZfaIconNode',
        violations: violations,
      );
    }
    return BoundaryOk<ZfaIconNode>(
      ZfaIconNode.fromTrusted(
        icon: _icon,
        text: _text,
        variant: _variant,
        size: _size,
        alt: _alt,
        bind: _bind,
        contractId: _contractId!,
        visibleWhen: _visibleWhen,
        style: _style,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ZfaIconNode',
      );
    }
    final map = <String, Object?>{'nodeType': 'zfa_icon_node'};
    final _icon = this.icon;
    if (_icon != null) {
      map['icon'] = _icon;
    }
    final _text = this.text;
    if (_text != null) {
      map['text'] = _text;
    }
    final _variant = this.variant;
    if (_variant != null) {
      map['variant'] = _variant;
    }
    final _size = this.size;
    if (_size != null) {
      map['size'] = _size;
    }
    final _alt = this.alt;
    if (_alt != null) {
      map['alt'] = _alt;
    }
    final _bind = this.bind;
    if (_bind != null) {
      map['bind'] = _bind;
    }
    map['contractId'] = this.contractId;
    final _visibleWhen = this.visibleWhen;
    if (_visibleWhen != null) {
      map['visibleWhen'] = _visibleWhen;
    }
    final _style = this.style;
    if (_style != null) {
      map['style'] = _style.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    return map;
  }

  static ZorphyBoundaryResult<ZfaIconNode> fromJson(Map<String, dynamic> json) {
    return ZfaIconNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ZfaIconNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ZfaIconNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      iconPointer => ZorphyLens<ZfaIconNode, Object?>(
        path: iconPointer,
        get: (root) => root.icon,
        set: (root, value) => root.copyWith(icon: value as String?),
      ),
      textPointer => ZorphyLens<ZfaIconNode, Object?>(
        path: textPointer,
        get: (root) => root.text,
        set: (root, value) => root.copyWith(text: value as String?),
      ),
      variantPointer => ZorphyLens<ZfaIconNode, Object?>(
        path: variantPointer,
        get: (root) => root.variant,
        set: (root, value) => root.copyWith(variant: value as String?),
      ),
      sizePointer => ZorphyLens<ZfaIconNode, Object?>(
        path: sizePointer,
        get: (root) => root.size,
        set: (root, value) => root.copyWith(size: value as double?),
      ),
      altPointer => ZorphyLens<ZfaIconNode, Object?>(
        path: altPointer,
        get: (root) => root.alt,
        set: (root, value) => root.copyWith(alt: value as String?),
      ),
      bindPointer => ZorphyLens<ZfaIconNode, Object?>(
        path: bindPointer,
        get: (root) => root.bind,
        set: (root, value) => root.copyWith(bind: value as String?),
      ),
      contractIdPointer => ZorphyLens<ZfaIconNode, Object?>(
        path: contractIdPointer,
        get: (root) => root.contractId,
        set: (root, value) => root.copyWith(contractId: value as String),
      ),
      visibleWhenPointer => ZorphyLens<ZfaIconNode, Object?>(
        path: visibleWhenPointer,
        get: (root) => root.visibleWhen,
        set: (root, value) => root.copyWith(visibleWhen: value as String?),
      ),
      stylePointer => ZorphyLens<ZfaIconNode, Object?>(
        path: stylePointer,
        get: (root) => root.style,
        set: (root, value) => root.copyWith(style: value as UiStyle?),
      ),
      _ => null,
    };
  }
}

abstract interface class ZfaIconNodeCopyWith {
  ZfaIconNode call({
    String? contractId,
    String? visibleWhen,
    UiStyle? style,
    String? bind,
    String? icon,
    String? text,
    String? variant,
    double? size,
    String? alt,
  });
}

final class _ZfaIconNodeCopyWith implements ZfaIconNodeCopyWith {
  const _ZfaIconNodeCopyWith(this._value);

  final ZfaIconNode _value;

  @override
  ZfaIconNode call({
    Object? contractId,
    Object? visibleWhen = _sentinel,
    Object? style = _sentinel,
    Object? bind = _sentinel,
    Object? icon = _sentinel,
    Object? text = _sentinel,
    Object? variant = _sentinel,
    Object? size = _sentinel,
    Object? alt = _sentinel,
  }) {
    _value;
    return ZfaIconNode.fromTrusted(
      contractId: contractId == null ? _value.contractId : contractId as String,
      visibleWhen: _zorphyCopyWithIdentical(visibleWhen, _sentinel)
          ? _value.visibleWhen
          : visibleWhen as String?,
      style: _zorphyCopyWithIdentical(style, _sentinel)
          ? _value.style
          : style as UiStyle?,
      bind: _zorphyCopyWithIdentical(bind, _sentinel)
          ? _value.bind
          : bind as String?,
      icon: _zorphyCopyWithIdentical(icon, _sentinel)
          ? _value.icon
          : icon as String?,
      text: _zorphyCopyWithIdentical(text, _sentinel)
          ? _value.text
          : text as String?,
      variant: _zorphyCopyWithIdentical(variant, _sentinel)
          ? _value.variant
          : variant as String?,
      size: _zorphyCopyWithIdentical(size, _sentinel)
          ? _value.size
          : size as double?,
      alt: _zorphyCopyWithIdentical(alt, _sentinel)
          ? _value.alt
          : alt as String?,
    );
  }
}

final class ZfaProgressNode extends DisplayUiNode
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const ZfaProgressNode.fromTrusted({
    required this.contractId,
    this.visibleWhen,
    this.style,
    this.bind,
    this.value,
    this.indeterminate,
    this.alt,
  });

  @override
  final String contractId;

  @override
  final String? visibleWhen;

  @override
  final UiStyle? style;

  @override
  final String? bind;

  final double? value;

  final bool? indeterminate;

  final String? alt;

  static const ZfaProgressNodeLenses lenses = ZfaProgressNodeLenses();

  static const ZorphyValueDescriptor<ZfaProgressNode> descriptor =
      _ZfaProgressNodeDescriptor._();

  static const String valuePointer = '/value';

  static const String indeterminatePointer = '/indeterminate';

  static const String altPointer = '/alt';

  static const String bindPointer = '/bind';

  static const String contractIdPointer = '/contractId';

  static const String visibleWhenPointer = '/visibleWhen';

  static const String stylePointer = '/style';

  ZfaProgressNodeCopyWith get copyWith => _ZfaProgressNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ZfaProgressNode &&
        this.contractId == other.contractId &&
        this.visibleWhen == other.visibleWhen &&
        this.style == other.style &&
        this.bind == other.bind &&
        this.value == other.value &&
        this.indeterminate == other.indeterminate &&
        this.alt == other.alt;
  }

  @override
  int get hashCode => Object.hashAll([
    contractId,
    visibleWhen,
    style,
    bind,
    value,
    indeterminate,
    alt,
  ]);

  @override
  String toString() =>
      'ZfaProgressNode(contractId: ${contractId}, visibleWhen: ${visibleWhen}, style: ${style}, bind: ${bind}, value: ${value}, indeterminate: ${indeterminate}, alt: ${alt})';

  static ZorphyBoundaryResult<ZfaProgressNode> fromWire(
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
      return BoundaryErr<ZfaProgressNode>(
        targetType: 'ZfaProgressNode',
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
          'indeterminate',
          'alt',
          'bind',
          'contractId',
          'visibleWhen',
          'style',
          'nodeType',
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
    double? _value;
    if (raw_value != null) {
      _value = _boundaryDouble(raw_value, valuePointer, violations);
    }
    final Object? raw_indeterminate = rawMap['indeterminate'];
    bool? _indeterminate;
    if (raw_indeterminate != null) {
      _indeterminate = _boundaryAs<bool>(
        raw_indeterminate,
        indeterminatePointer,
        violations,
      );
    }
    final Object? raw_alt = rawMap['alt'];
    String? _alt;
    if (raw_alt != null) {
      _alt = _boundaryAs<String>(raw_alt, altPointer, violations);
    }
    final Object? raw_bind = rawMap['bind'];
    String? _bind;
    if (raw_bind != null) {
      _bind = _boundaryAs<String>(raw_bind, bindPointer, violations);
    }
    final Object? raw_contractId = rawMap['contractId'];
    final String? _contractId = _boundaryAs<String>(
      raw_contractId,
      contractIdPointer,
      violations,
    );
    final Object? raw_visibleWhen = rawMap['visibleWhen'];
    String? _visibleWhen;
    if (raw_visibleWhen != null) {
      _visibleWhen = _boundaryAs<String>(
        raw_visibleWhen,
        visibleWhenPointer,
        violations,
      );
    }
    final Object? raw_style = rawMap['style'];
    UiStyle? _style;
    if (raw_style != null) {
      final map_style = _boundaryObject(raw_style, stylePointer, violations);
      if (map_style != null) {
        UiStyle.fromWire(
          map_style,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _style = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, stylePointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ZfaProgressNode>(
        targetType: 'ZfaProgressNode',
        violations: violations,
      );
    }
    return BoundaryOk<ZfaProgressNode>(
      ZfaProgressNode.fromTrusted(
        value: _value,
        indeterminate: _indeterminate,
        alt: _alt,
        bind: _bind,
        contractId: _contractId!,
        visibleWhen: _visibleWhen,
        style: _style,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ZfaProgressNode',
      );
    }
    final map = <String, Object?>{'nodeType': 'zfa_progress_node'};
    final _value = this.value;
    if (_value != null) {
      map['value'] = _value;
    }
    final _indeterminate = this.indeterminate;
    if (_indeterminate != null) {
      map['indeterminate'] = _indeterminate;
    }
    final _alt = this.alt;
    if (_alt != null) {
      map['alt'] = _alt;
    }
    final _bind = this.bind;
    if (_bind != null) {
      map['bind'] = _bind;
    }
    map['contractId'] = this.contractId;
    final _visibleWhen = this.visibleWhen;
    if (_visibleWhen != null) {
      map['visibleWhen'] = _visibleWhen;
    }
    final _style = this.style;
    if (_style != null) {
      map['style'] = _style.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    return map;
  }

  static ZorphyBoundaryResult<ZfaProgressNode> fromJson(
    Map<String, dynamic> json,
  ) {
    return ZfaProgressNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ZfaProgressNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ZfaProgressNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      valuePointer => ZorphyLens<ZfaProgressNode, Object?>(
        path: valuePointer,
        get: (root) => root.value,
        set: (root, value) => root.copyWith(value: value as double?),
      ),
      indeterminatePointer => ZorphyLens<ZfaProgressNode, Object?>(
        path: indeterminatePointer,
        get: (root) => root.indeterminate,
        set: (root, value) => root.copyWith(indeterminate: value as bool?),
      ),
      altPointer => ZorphyLens<ZfaProgressNode, Object?>(
        path: altPointer,
        get: (root) => root.alt,
        set: (root, value) => root.copyWith(alt: value as String?),
      ),
      bindPointer => ZorphyLens<ZfaProgressNode, Object?>(
        path: bindPointer,
        get: (root) => root.bind,
        set: (root, value) => root.copyWith(bind: value as String?),
      ),
      contractIdPointer => ZorphyLens<ZfaProgressNode, Object?>(
        path: contractIdPointer,
        get: (root) => root.contractId,
        set: (root, value) => root.copyWith(contractId: value as String),
      ),
      visibleWhenPointer => ZorphyLens<ZfaProgressNode, Object?>(
        path: visibleWhenPointer,
        get: (root) => root.visibleWhen,
        set: (root, value) => root.copyWith(visibleWhen: value as String?),
      ),
      stylePointer => ZorphyLens<ZfaProgressNode, Object?>(
        path: stylePointer,
        get: (root) => root.style,
        set: (root, value) => root.copyWith(style: value as UiStyle?),
      ),
      _ => null,
    };
  }
}

abstract interface class ZfaProgressNodeCopyWith {
  ZfaProgressNode call({
    String? contractId,
    String? visibleWhen,
    UiStyle? style,
    String? bind,
    double? value,
    bool? indeterminate,
    String? alt,
  });
}

final class _ZfaProgressNodeCopyWith implements ZfaProgressNodeCopyWith {
  const _ZfaProgressNodeCopyWith(this._value);

  final ZfaProgressNode _value;

  @override
  ZfaProgressNode call({
    Object? contractId,
    Object? visibleWhen = _sentinel,
    Object? style = _sentinel,
    Object? bind = _sentinel,
    Object? value = _sentinel,
    Object? indeterminate = _sentinel,
    Object? alt = _sentinel,
  }) {
    _value;
    return ZfaProgressNode.fromTrusted(
      contractId: contractId == null ? _value.contractId : contractId as String,
      visibleWhen: _zorphyCopyWithIdentical(visibleWhen, _sentinel)
          ? _value.visibleWhen
          : visibleWhen as String?,
      style: _zorphyCopyWithIdentical(style, _sentinel)
          ? _value.style
          : style as UiStyle?,
      bind: _zorphyCopyWithIdentical(bind, _sentinel)
          ? _value.bind
          : bind as String?,
      value: _zorphyCopyWithIdentical(value, _sentinel)
          ? _value.value
          : value as double?,
      indeterminate: _zorphyCopyWithIdentical(indeterminate, _sentinel)
          ? _value.indeterminate
          : indeterminate as bool?,
      alt: _zorphyCopyWithIdentical(alt, _sentinel)
          ? _value.alt
          : alt as String?,
    );
  }
}

final class InteractiveUiNode extends UiNode
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  InteractiveUiNode.fromTrusted({
    required this.contractId,
    this.visibleWhen,
    this.style,
    required this.enabled,
    this.enabledWhen,
    this.interactiveType,
    this.label,
    this.bind,
    this.valueType,
    this.variant,
    this.placeholder,
    this.helperText,
    List<String>? options,
    this.min,
    this.max,
    this.step,
    Map<String, Object?>? onTapIntent,
    Map<String, Object?>? onSubmittedIntent,
  }) : options = options == null ? null : List<String>.unmodifiable(options),
       onTapIntent = onTapIntent == null
           ? null
           : Map<String, Object?>.unmodifiable(onTapIntent),
       onSubmittedIntent = onSubmittedIntent == null
           ? null
           : Map<String, Object?>.unmodifiable(onSubmittedIntent);

  @override
  final String contractId;

  @override
  final String? visibleWhen;

  @override
  final UiStyle? style;

  final bool enabled;

  final String? enabledWhen;

  final String? interactiveType;

  final String? label;

  final String? bind;

  final String? valueType;

  final String? variant;

  final String? placeholder;

  final String? helperText;

  final List<String>? options;

  final double? min;

  final double? max;

  final double? step;

  final Map<String, Object?>? onTapIntent;

  final Map<String, Object?>? onSubmittedIntent;

  static const InteractiveUiNodeLenses lenses = InteractiveUiNodeLenses();

  static const ZorphyValueDescriptor<InteractiveUiNode> descriptor =
      _InteractiveUiNodeDescriptor._();

  static const String enabledPointer = '/enabled';

  static const String enabledWhenPointer = '/enabledWhen';

  static const String interactiveTypePointer = '/interactiveType';

  static const String labelPointer = '/label';

  static const String bindPointer = '/bind';

  static const String valueTypePointer = '/valueType';

  static const String variantPointer = '/variant';

  static const String placeholderPointer = '/placeholder';

  static const String helperTextPointer = '/helperText';

  static const String optionsPointer = '/options';

  static const String minPointer = '/min';

  static const String maxPointer = '/max';

  static const String stepPointer = '/step';

  static const String onTapIntentPointer = '/onTapIntent';

  static const String onSubmittedIntentPointer = '/onSubmittedIntent';

  static const String contractIdPointer = '/contractId';

  static const String visibleWhenPointer = '/visibleWhen';

  static const String stylePointer = '/style';

  InteractiveUiNodeCopyWith get copyWith => _InteractiveUiNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is InteractiveUiNode &&
        this.contractId == other.contractId &&
        this.visibleWhen == other.visibleWhen &&
        this.style == other.style &&
        this.enabled == other.enabled &&
        this.enabledWhen == other.enabledWhen &&
        this.interactiveType == other.interactiveType &&
        this.label == other.label &&
        this.bind == other.bind &&
        this.valueType == other.valueType &&
        this.variant == other.variant &&
        this.placeholder == other.placeholder &&
        this.helperText == other.helperText &&
        ZorphyCollections.equals(this.options, other.options) &&
        this.min == other.min &&
        this.max == other.max &&
        this.step == other.step &&
        ZorphyCollections.equals(this.onTapIntent, other.onTapIntent) &&
        ZorphyCollections.equals(
          this.onSubmittedIntent,
          other.onSubmittedIntent,
        );
  }

  @override
  int get hashCode => Object.hashAll([
    contractId,
    visibleWhen,
    style,
    enabled,
    enabledWhen,
    interactiveType,
    label,
    bind,
    valueType,
    variant,
    placeholder,
    helperText,
    ZorphyCollections.hash(options),
    min,
    max,
    step,
    ZorphyCollections.hash(onTapIntent),
    ZorphyCollections.hash(onSubmittedIntent),
  ]);

  @override
  String toString() =>
      'InteractiveUiNode(contractId: ${contractId}, visibleWhen: ${visibleWhen}, style: ${style}, enabled: ${enabled}, enabledWhen: ${enabledWhen}, interactiveType: ${interactiveType}, label: ${label}, bind: ${bind}, valueType: ${valueType}, variant: ${variant}, placeholder: ${placeholder}, helperText: ${helperText}, options: ${options}, min: ${min}, max: ${max}, step: ${step}, onTapIntent: ${onTapIntent}, onSubmittedIntent: ${onSubmittedIntent})';

  static ZorphyBoundaryResult<InteractiveUiNode> fromWire(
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
      return BoundaryErr<InteractiveUiNode>(
        targetType: 'InteractiveUiNode',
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
          'enabled',
          'enabledWhen',
          'interactiveType',
          'label',
          'bind',
          'valueType',
          'variant',
          'placeholder',
          'helperText',
          'options',
          'min',
          'max',
          'step',
          'onTapIntent',
          'onSubmittedIntent',
          'contractId',
          'visibleWhen',
          'style',
          'nodeType',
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
    final Object? raw_enabled = rawMap['enabled'];
    final bool? _enabled = _boundaryAs<bool>(
      raw_enabled,
      enabledPointer,
      violations,
    );
    final Object? raw_enabledWhen = rawMap['enabledWhen'];
    String? _enabledWhen;
    if (raw_enabledWhen != null) {
      _enabledWhen = _boundaryAs<String>(
        raw_enabledWhen,
        enabledWhenPointer,
        violations,
      );
    }
    final Object? raw_interactiveType = rawMap['interactiveType'];
    String? _interactiveType;
    if (raw_interactiveType != null) {
      _interactiveType = _boundaryAs<String>(
        raw_interactiveType,
        interactiveTypePointer,
        violations,
      );
    }
    final Object? raw_label = rawMap['label'];
    String? _label;
    if (raw_label != null) {
      _label = _boundaryAs<String>(raw_label, labelPointer, violations);
    }
    final Object? raw_bind = rawMap['bind'];
    String? _bind;
    if (raw_bind != null) {
      _bind = _boundaryAs<String>(raw_bind, bindPointer, violations);
    }
    final Object? raw_valueType = rawMap['valueType'];
    String? _valueType;
    if (raw_valueType != null) {
      _valueType = _boundaryAs<String>(
        raw_valueType,
        valueTypePointer,
        violations,
      );
    }
    final Object? raw_variant = rawMap['variant'];
    String? _variant;
    if (raw_variant != null) {
      _variant = _boundaryAs<String>(raw_variant, variantPointer, violations);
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
    final Object? raw_helperText = rawMap['helperText'];
    String? _helperText;
    if (raw_helperText != null) {
      _helperText = _boundaryAs<String>(
        raw_helperText,
        helperTextPointer,
        violations,
      );
    }
    final Object? raw_options = rawMap['options'];
    List<String>? _options;
    if (raw_options != null) {
      final list_options = _boundaryList(
        raw_options,
        optionsPointer,
        violations,
      );
      if (list_options != null) {
        final decoded_options = <String>[];
        for (var i = 0; i < list_options.length; i++) {
          final path_options = optionsPointer + '[$i]';
          final element_options = _boundaryAs<String>(
            list_options[i],
            path_options,
            violations,
          );
          if (element_options != null) {
            decoded_options.add(element_options);
          }
        }
        _options = decoded_options;
      }
    }
    final Object? raw_min = rawMap['min'];
    double? _min;
    if (raw_min != null) {
      _min = _boundaryDouble(raw_min, minPointer, violations);
    }
    final Object? raw_max = rawMap['max'];
    double? _max;
    if (raw_max != null) {
      _max = _boundaryDouble(raw_max, maxPointer, violations);
    }
    final Object? raw_step = rawMap['step'];
    double? _step;
    if (raw_step != null) {
      _step = _boundaryDouble(raw_step, stepPointer, violations);
    }
    final Object? raw_onTapIntent = rawMap['onTapIntent'];
    Map<String, Object?>? _onTapIntent;
    if (raw_onTapIntent != null) {
      final map_onTapIntent = _boundaryObject(
        raw_onTapIntent,
        onTapIntentPointer,
        violations,
      );
      if (map_onTapIntent != null) {
        final decoded_onTapIntent = <String, Object?>{};
        for (final entry in map_onTapIntent.entries) {
          final path_onTapIntent =
              onTapIntentPointer +
              '/' +
              ZorphyPatchWire.pointerToken(entry.key);
          if (map_onTapIntent[entry.key] == null) {
            decoded_onTapIntent[entry.key] = null;
          } else {
            final element_onTapIntent = _boundaryAs<Object?>(
              map_onTapIntent[entry.key],
              path_onTapIntent,
              violations,
            );
            if (element_onTapIntent != null) {
              decoded_onTapIntent[entry.key] = element_onTapIntent;
            }
          }
        }
        _onTapIntent = decoded_onTapIntent;
      }
    }
    final Object? raw_onSubmittedIntent = rawMap['onSubmittedIntent'];
    Map<String, Object?>? _onSubmittedIntent;
    if (raw_onSubmittedIntent != null) {
      final map_onSubmittedIntent = _boundaryObject(
        raw_onSubmittedIntent,
        onSubmittedIntentPointer,
        violations,
      );
      if (map_onSubmittedIntent != null) {
        final decoded_onSubmittedIntent = <String, Object?>{};
        for (final entry in map_onSubmittedIntent.entries) {
          final path_onSubmittedIntent =
              onSubmittedIntentPointer +
              '/' +
              ZorphyPatchWire.pointerToken(entry.key);
          if (map_onSubmittedIntent[entry.key] == null) {
            decoded_onSubmittedIntent[entry.key] = null;
          } else {
            final element_onSubmittedIntent = _boundaryAs<Object?>(
              map_onSubmittedIntent[entry.key],
              path_onSubmittedIntent,
              violations,
            );
            if (element_onSubmittedIntent != null) {
              decoded_onSubmittedIntent[entry.key] = element_onSubmittedIntent;
            }
          }
        }
        _onSubmittedIntent = decoded_onSubmittedIntent;
      }
    }
    final Object? raw_contractId = rawMap['contractId'];
    final String? _contractId = _boundaryAs<String>(
      raw_contractId,
      contractIdPointer,
      violations,
    );
    final Object? raw_visibleWhen = rawMap['visibleWhen'];
    String? _visibleWhen;
    if (raw_visibleWhen != null) {
      _visibleWhen = _boundaryAs<String>(
        raw_visibleWhen,
        visibleWhenPointer,
        violations,
      );
    }
    final Object? raw_style = rawMap['style'];
    UiStyle? _style;
    if (raw_style != null) {
      final map_style = _boundaryObject(raw_style, stylePointer, violations);
      if (map_style != null) {
        UiStyle.fromWire(
          map_style,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _style = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, stylePointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<InteractiveUiNode>(
        targetType: 'InteractiveUiNode',
        violations: violations,
      );
    }
    return BoundaryOk<InteractiveUiNode>(
      InteractiveUiNode.fromTrusted(
        enabled: _enabled!,
        enabledWhen: _enabledWhen,
        interactiveType: _interactiveType,
        label: _label,
        bind: _bind,
        valueType: _valueType,
        variant: _variant,
        placeholder: _placeholder,
        helperText: _helperText,
        options: _options,
        min: _min,
        max: _max,
        step: _step,
        onTapIntent: _onTapIntent,
        onSubmittedIntent: _onSubmittedIntent,
        contractId: _contractId!,
        visibleWhen: _visibleWhen,
        style: _style,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding InteractiveUiNode',
      );
    }
    final map = <String, Object?>{'nodeType': 'interactive_ui_node'};
    map['enabled'] = this.enabled;
    final _enabledWhen = this.enabledWhen;
    if (_enabledWhen != null) {
      map['enabledWhen'] = _enabledWhen;
    }
    final _interactiveType = this.interactiveType;
    if (_interactiveType != null) {
      map['interactiveType'] = _interactiveType;
    }
    final _label = this.label;
    if (_label != null) {
      map['label'] = _label;
    }
    final _bind = this.bind;
    if (_bind != null) {
      map['bind'] = _bind;
    }
    final _valueType = this.valueType;
    if (_valueType != null) {
      map['valueType'] = _valueType;
    }
    final _variant = this.variant;
    if (_variant != null) {
      map['variant'] = _variant;
    }
    final _placeholder = this.placeholder;
    if (_placeholder != null) {
      map['placeholder'] = _placeholder;
    }
    final _helperText = this.helperText;
    if (_helperText != null) {
      map['helperText'] = _helperText;
    }
    final _options = this.options;
    if (_options != null) {
      map['options'] = _options;
    }
    final _min = this.min;
    if (_min != null) {
      map['min'] = _min;
    }
    final _max = this.max;
    if (_max != null) {
      map['max'] = _max;
    }
    final _step = this.step;
    if (_step != null) {
      map['step'] = _step;
    }
    final _onTapIntent = this.onTapIntent;
    if (_onTapIntent != null) {
      map['onTapIntent'] = _onTapIntent;
    }
    final _onSubmittedIntent = this.onSubmittedIntent;
    if (_onSubmittedIntent != null) {
      map['onSubmittedIntent'] = _onSubmittedIntent;
    }
    map['contractId'] = this.contractId;
    final _visibleWhen = this.visibleWhen;
    if (_visibleWhen != null) {
      map['visibleWhen'] = _visibleWhen;
    }
    final _style = this.style;
    if (_style != null) {
      map['style'] = _style.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    return map;
  }

  static ZorphyBoundaryResult<InteractiveUiNode> fromJson(
    Map<String, dynamic> json,
  ) {
    return InteractiveUiNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [InteractiveUiNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<InteractiveUiNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      enabledPointer => ZorphyLens<InteractiveUiNode, Object?>(
        path: enabledPointer,
        get: (root) => root.enabled,
        set: (root, value) => root.copyWith(enabled: value as bool),
      ),
      enabledWhenPointer => ZorphyLens<InteractiveUiNode, Object?>(
        path: enabledWhenPointer,
        get: (root) => root.enabledWhen,
        set: (root, value) => root.copyWith(enabledWhen: value as String?),
      ),
      interactiveTypePointer => ZorphyLens<InteractiveUiNode, Object?>(
        path: interactiveTypePointer,
        get: (root) => root.interactiveType,
        set: (root, value) => root.copyWith(interactiveType: value as String?),
      ),
      labelPointer => ZorphyLens<InteractiveUiNode, Object?>(
        path: labelPointer,
        get: (root) => root.label,
        set: (root, value) => root.copyWith(label: value as String?),
      ),
      bindPointer => ZorphyLens<InteractiveUiNode, Object?>(
        path: bindPointer,
        get: (root) => root.bind,
        set: (root, value) => root.copyWith(bind: value as String?),
      ),
      valueTypePointer => ZorphyLens<InteractiveUiNode, Object?>(
        path: valueTypePointer,
        get: (root) => root.valueType,
        set: (root, value) => root.copyWith(valueType: value as String?),
      ),
      variantPointer => ZorphyLens<InteractiveUiNode, Object?>(
        path: variantPointer,
        get: (root) => root.variant,
        set: (root, value) => root.copyWith(variant: value as String?),
      ),
      placeholderPointer => ZorphyLens<InteractiveUiNode, Object?>(
        path: placeholderPointer,
        get: (root) => root.placeholder,
        set: (root, value) => root.copyWith(placeholder: value as String?),
      ),
      helperTextPointer => ZorphyLens<InteractiveUiNode, Object?>(
        path: helperTextPointer,
        get: (root) => root.helperText,
        set: (root, value) => root.copyWith(helperText: value as String?),
      ),
      optionsPointer => ZorphyLens<InteractiveUiNode, Object?>(
        path: optionsPointer,
        get: (root) => root.options,
        set: (root, value) => root.copyWith(options: value as List<String>?),
      ),
      minPointer => ZorphyLens<InteractiveUiNode, Object?>(
        path: minPointer,
        get: (root) => root.min,
        set: (root, value) => root.copyWith(min: value as double?),
      ),
      maxPointer => ZorphyLens<InteractiveUiNode, Object?>(
        path: maxPointer,
        get: (root) => root.max,
        set: (root, value) => root.copyWith(max: value as double?),
      ),
      stepPointer => ZorphyLens<InteractiveUiNode, Object?>(
        path: stepPointer,
        get: (root) => root.step,
        set: (root, value) => root.copyWith(step: value as double?),
      ),
      onTapIntentPointer => ZorphyLens<InteractiveUiNode, Object?>(
        path: onTapIntentPointer,
        get: (root) => root.onTapIntent,
        set: (root, value) =>
            root.copyWith(onTapIntent: value as Map<String, Object?>?),
      ),
      onSubmittedIntentPointer => ZorphyLens<InteractiveUiNode, Object?>(
        path: onSubmittedIntentPointer,
        get: (root) => root.onSubmittedIntent,
        set: (root, value) =>
            root.copyWith(onSubmittedIntent: value as Map<String, Object?>?),
      ),
      contractIdPointer => ZorphyLens<InteractiveUiNode, Object?>(
        path: contractIdPointer,
        get: (root) => root.contractId,
        set: (root, value) => root.copyWith(contractId: value as String),
      ),
      visibleWhenPointer => ZorphyLens<InteractiveUiNode, Object?>(
        path: visibleWhenPointer,
        get: (root) => root.visibleWhen,
        set: (root, value) => root.copyWith(visibleWhen: value as String?),
      ),
      stylePointer => ZorphyLens<InteractiveUiNode, Object?>(
        path: stylePointer,
        get: (root) => root.style,
        set: (root, value) => root.copyWith(style: value as UiStyle?),
      ),
      _ => null,
    };
  }
}

abstract interface class InteractiveUiNodeCopyWith {
  InteractiveUiNode call({
    String? contractId,
    String? visibleWhen,
    UiStyle? style,
    bool? enabled,
    String? enabledWhen,
    String? interactiveType,
    String? label,
    String? bind,
    String? valueType,
    String? variant,
    String? placeholder,
    String? helperText,
    List<String>? options,
    double? min,
    double? max,
    double? step,
    Map<String, Object?>? onTapIntent,
    Map<String, Object?>? onSubmittedIntent,
  });
}

final class _InteractiveUiNodeCopyWith implements InteractiveUiNodeCopyWith {
  const _InteractiveUiNodeCopyWith(this._value);

  final InteractiveUiNode _value;

  @override
  InteractiveUiNode call({
    Object? contractId,
    Object? visibleWhen = _sentinel,
    Object? style = _sentinel,
    Object? enabled,
    Object? enabledWhen = _sentinel,
    Object? interactiveType = _sentinel,
    Object? label = _sentinel,
    Object? bind = _sentinel,
    Object? valueType = _sentinel,
    Object? variant = _sentinel,
    Object? placeholder = _sentinel,
    Object? helperText = _sentinel,
    Object? options = _sentinel,
    Object? min = _sentinel,
    Object? max = _sentinel,
    Object? step = _sentinel,
    Object? onTapIntent = _sentinel,
    Object? onSubmittedIntent = _sentinel,
  }) {
    _value;
    return InteractiveUiNode.fromTrusted(
      contractId: contractId == null ? _value.contractId : contractId as String,
      visibleWhen: _zorphyCopyWithIdentical(visibleWhen, _sentinel)
          ? _value.visibleWhen
          : visibleWhen as String?,
      style: _zorphyCopyWithIdentical(style, _sentinel)
          ? _value.style
          : style as UiStyle?,
      enabled: enabled == null ? _value.enabled : enabled as bool,
      enabledWhen: _zorphyCopyWithIdentical(enabledWhen, _sentinel)
          ? _value.enabledWhen
          : enabledWhen as String?,
      interactiveType: _zorphyCopyWithIdentical(interactiveType, _sentinel)
          ? _value.interactiveType
          : interactiveType as String?,
      label: _zorphyCopyWithIdentical(label, _sentinel)
          ? _value.label
          : label as String?,
      bind: _zorphyCopyWithIdentical(bind, _sentinel)
          ? _value.bind
          : bind as String?,
      valueType: _zorphyCopyWithIdentical(valueType, _sentinel)
          ? _value.valueType
          : valueType as String?,
      variant: _zorphyCopyWithIdentical(variant, _sentinel)
          ? _value.variant
          : variant as String?,
      placeholder: _zorphyCopyWithIdentical(placeholder, _sentinel)
          ? _value.placeholder
          : placeholder as String?,
      helperText: _zorphyCopyWithIdentical(helperText, _sentinel)
          ? _value.helperText
          : helperText as String?,
      options: _zorphyCopyWithIdentical(options, _sentinel)
          ? _value.options
          : options as List<String>?,
      min: _zorphyCopyWithIdentical(min, _sentinel)
          ? _value.min
          : min as double?,
      max: _zorphyCopyWithIdentical(max, _sentinel)
          ? _value.max
          : max as double?,
      step: _zorphyCopyWithIdentical(step, _sentinel)
          ? _value.step
          : step as double?,
      onTapIntent: _zorphyCopyWithIdentical(onTapIntent, _sentinel)
          ? _value.onTapIntent
          : onTapIntent as Map<String, Object?>?,
      onSubmittedIntent: _zorphyCopyWithIdentical(onSubmittedIntent, _sentinel)
          ? _value.onSubmittedIntent
          : onSubmittedIntent as Map<String, Object?>?,
    );
  }
}

final class CollectionUiNode extends UiNode
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  CollectionUiNode.fromTrusted({
    required this.contractId,
    this.visibleWhen,
    this.style,
    required List<UiNode> items,
    this.collectionType,
    this.bind,
    this.entityType,
    this.itemTemplate,
    List<String>? columns,
    Map<String, Object?>? sortIntent,
    Map<String, Object?>? onRowTapIntent,
  }) : items = List<UiNode>.unmodifiable(items),
       columns = columns == null ? null : List<String>.unmodifiable(columns),
       sortIntent = sortIntent == null
           ? null
           : Map<String, Object?>.unmodifiable(sortIntent),
       onRowTapIntent = onRowTapIntent == null
           ? null
           : Map<String, Object?>.unmodifiable(onRowTapIntent);

  @override
  final String contractId;

  @override
  final String? visibleWhen;

  @override
  final UiStyle? style;

  final List<UiNode> items;

  final String? collectionType;

  final String? bind;

  final String? entityType;

  final UiNode? itemTemplate;

  final List<String>? columns;

  final Map<String, Object?>? sortIntent;

  final Map<String, Object?>? onRowTapIntent;

  static const CollectionUiNodeLenses lenses = CollectionUiNodeLenses();

  static const ZorphyValueDescriptor<CollectionUiNode> descriptor =
      _CollectionUiNodeDescriptor._();

  static const String itemsPointer = '/items';

  static const String collectionTypePointer = '/collectionType';

  static const String bindPointer = '/bind';

  static const String entityTypePointer = '/entityType';

  static const String itemTemplatePointer = '/itemTemplate';

  static const String columnsPointer = '/columns';

  static const String sortIntentPointer = '/sortIntent';

  static const String onRowTapIntentPointer = '/onRowTapIntent';

  static const String contractIdPointer = '/contractId';

  static const String visibleWhenPointer = '/visibleWhen';

  static const String stylePointer = '/style';

  CollectionUiNodeCopyWith get copyWith => _CollectionUiNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CollectionUiNode &&
        this.contractId == other.contractId &&
        this.visibleWhen == other.visibleWhen &&
        this.style == other.style &&
        ZorphyCollections.equals(this.items, other.items) &&
        this.collectionType == other.collectionType &&
        this.bind == other.bind &&
        this.entityType == other.entityType &&
        this.itemTemplate == other.itemTemplate &&
        ZorphyCollections.equals(this.columns, other.columns) &&
        ZorphyCollections.equals(this.sortIntent, other.sortIntent) &&
        ZorphyCollections.equals(this.onRowTapIntent, other.onRowTapIntent);
  }

  @override
  int get hashCode => Object.hashAll([
    contractId,
    visibleWhen,
    style,
    ZorphyCollections.hash(items),
    collectionType,
    bind,
    entityType,
    itemTemplate,
    ZorphyCollections.hash(columns),
    ZorphyCollections.hash(sortIntent),
    ZorphyCollections.hash(onRowTapIntent),
  ]);

  @override
  String toString() =>
      'CollectionUiNode(contractId: ${contractId}, visibleWhen: ${visibleWhen}, style: ${style}, items: ${items}, collectionType: ${collectionType}, bind: ${bind}, entityType: ${entityType}, itemTemplate: ${itemTemplate}, columns: ${columns}, sortIntent: ${sortIntent}, onRowTapIntent: ${onRowTapIntent})';

  static ZorphyBoundaryResult<CollectionUiNode> fromWire(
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
      return BoundaryErr<CollectionUiNode>(
        targetType: 'CollectionUiNode',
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
          'items',
          'collectionType',
          'bind',
          'entityType',
          'itemTemplate',
          'columns',
          'sortIntent',
          'onRowTapIntent',
          'contractId',
          'visibleWhen',
          'style',
          'nodeType',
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
    final Object? raw_items = rawMap['items'];
    List<UiNode>? _items;
    final list_items = _boundaryList(raw_items, itemsPointer, violations);
    if (list_items != null) {
      final decoded_items = <UiNode>[];
      for (var i = 0; i < list_items.length; i++) {
        final path_items = itemsPointer + '[$i]';
        final element_items = _boundaryObject(
          list_items[i],
          path_items,
          violations,
        );
        if (element_items != null) {
          UiNode.fromWire(
            element_items,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_items.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_items),
            ),
          );
        }
      }
      _items = decoded_items;
    }
    final Object? raw_collectionType = rawMap['collectionType'];
    String? _collectionType;
    if (raw_collectionType != null) {
      _collectionType = _boundaryAs<String>(
        raw_collectionType,
        collectionTypePointer,
        violations,
      );
    }
    final Object? raw_bind = rawMap['bind'];
    String? _bind;
    if (raw_bind != null) {
      _bind = _boundaryAs<String>(raw_bind, bindPointer, violations);
    }
    final Object? raw_entityType = rawMap['entityType'];
    String? _entityType;
    if (raw_entityType != null) {
      _entityType = _boundaryAs<String>(
        raw_entityType,
        entityTypePointer,
        violations,
      );
    }
    final Object? raw_itemTemplate = rawMap['itemTemplate'];
    UiNode? _itemTemplate;
    if (raw_itemTemplate != null) {
      final map_itemTemplate = _boundaryObject(
        raw_itemTemplate,
        itemTemplatePointer,
        violations,
      );
      if (map_itemTemplate != null) {
        UiNode.fromWire(
          map_itemTemplate,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _itemTemplate = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, itemTemplatePointer),
          ),
        );
      }
    }
    final Object? raw_columns = rawMap['columns'];
    List<String>? _columns;
    if (raw_columns != null) {
      final list_columns = _boundaryList(
        raw_columns,
        columnsPointer,
        violations,
      );
      if (list_columns != null) {
        final decoded_columns = <String>[];
        for (var i = 0; i < list_columns.length; i++) {
          final path_columns = columnsPointer + '[$i]';
          final element_columns = _boundaryAs<String>(
            list_columns[i],
            path_columns,
            violations,
          );
          if (element_columns != null) {
            decoded_columns.add(element_columns);
          }
        }
        _columns = decoded_columns;
      }
    }
    final Object? raw_sortIntent = rawMap['sortIntent'];
    Map<String, Object?>? _sortIntent;
    if (raw_sortIntent != null) {
      final map_sortIntent = _boundaryObject(
        raw_sortIntent,
        sortIntentPointer,
        violations,
      );
      if (map_sortIntent != null) {
        final decoded_sortIntent = <String, Object?>{};
        for (final entry in map_sortIntent.entries) {
          final path_sortIntent =
              sortIntentPointer + '/' + ZorphyPatchWire.pointerToken(entry.key);
          if (map_sortIntent[entry.key] == null) {
            decoded_sortIntent[entry.key] = null;
          } else {
            final element_sortIntent = _boundaryAs<Object?>(
              map_sortIntent[entry.key],
              path_sortIntent,
              violations,
            );
            if (element_sortIntent != null) {
              decoded_sortIntent[entry.key] = element_sortIntent;
            }
          }
        }
        _sortIntent = decoded_sortIntent;
      }
    }
    final Object? raw_onRowTapIntent = rawMap['onRowTapIntent'];
    Map<String, Object?>? _onRowTapIntent;
    if (raw_onRowTapIntent != null) {
      final map_onRowTapIntent = _boundaryObject(
        raw_onRowTapIntent,
        onRowTapIntentPointer,
        violations,
      );
      if (map_onRowTapIntent != null) {
        final decoded_onRowTapIntent = <String, Object?>{};
        for (final entry in map_onRowTapIntent.entries) {
          final path_onRowTapIntent =
              onRowTapIntentPointer +
              '/' +
              ZorphyPatchWire.pointerToken(entry.key);
          if (map_onRowTapIntent[entry.key] == null) {
            decoded_onRowTapIntent[entry.key] = null;
          } else {
            final element_onRowTapIntent = _boundaryAs<Object?>(
              map_onRowTapIntent[entry.key],
              path_onRowTapIntent,
              violations,
            );
            if (element_onRowTapIntent != null) {
              decoded_onRowTapIntent[entry.key] = element_onRowTapIntent;
            }
          }
        }
        _onRowTapIntent = decoded_onRowTapIntent;
      }
    }
    final Object? raw_contractId = rawMap['contractId'];
    final String? _contractId = _boundaryAs<String>(
      raw_contractId,
      contractIdPointer,
      violations,
    );
    final Object? raw_visibleWhen = rawMap['visibleWhen'];
    String? _visibleWhen;
    if (raw_visibleWhen != null) {
      _visibleWhen = _boundaryAs<String>(
        raw_visibleWhen,
        visibleWhenPointer,
        violations,
      );
    }
    final Object? raw_style = rawMap['style'];
    UiStyle? _style;
    if (raw_style != null) {
      final map_style = _boundaryObject(raw_style, stylePointer, violations);
      if (map_style != null) {
        UiStyle.fromWire(
          map_style,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _style = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, stylePointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<CollectionUiNode>(
        targetType: 'CollectionUiNode',
        violations: violations,
      );
    }
    return BoundaryOk<CollectionUiNode>(
      CollectionUiNode.fromTrusted(
        items: _items!,
        collectionType: _collectionType,
        bind: _bind,
        entityType: _entityType,
        itemTemplate: _itemTemplate,
        columns: _columns,
        sortIntent: _sortIntent,
        onRowTapIntent: _onRowTapIntent,
        contractId: _contractId!,
        visibleWhen: _visibleWhen,
        style: _style,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding CollectionUiNode',
      );
    }
    final map = <String, Object?>{'nodeType': 'collection_ui_node'};
    map['items'] = this.items
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    final _collectionType = this.collectionType;
    if (_collectionType != null) {
      map['collectionType'] = _collectionType;
    }
    final _bind = this.bind;
    if (_bind != null) {
      map['bind'] = _bind;
    }
    final _entityType = this.entityType;
    if (_entityType != null) {
      map['entityType'] = _entityType;
    }
    final _itemTemplate = this.itemTemplate;
    if (_itemTemplate != null) {
      map['itemTemplate'] = _itemTemplate.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    final _columns = this.columns;
    if (_columns != null) {
      map['columns'] = _columns;
    }
    final _sortIntent = this.sortIntent;
    if (_sortIntent != null) {
      map['sortIntent'] = _sortIntent;
    }
    final _onRowTapIntent = this.onRowTapIntent;
    if (_onRowTapIntent != null) {
      map['onRowTapIntent'] = _onRowTapIntent;
    }
    map['contractId'] = this.contractId;
    final _visibleWhen = this.visibleWhen;
    if (_visibleWhen != null) {
      map['visibleWhen'] = _visibleWhen;
    }
    final _style = this.style;
    if (_style != null) {
      map['style'] = _style.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    return map;
  }

  static ZorphyBoundaryResult<CollectionUiNode> fromJson(
    Map<String, dynamic> json,
  ) {
    return CollectionUiNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CollectionUiNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CollectionUiNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      itemsPointer => ZorphyLens<CollectionUiNode, Object?>(
        path: itemsPointer,
        get: (root) => root.items,
        set: (root, value) => root.copyWith(items: value as List<UiNode>),
      ),
      collectionTypePointer => ZorphyLens<CollectionUiNode, Object?>(
        path: collectionTypePointer,
        get: (root) => root.collectionType,
        set: (root, value) => root.copyWith(collectionType: value as String?),
      ),
      bindPointer => ZorphyLens<CollectionUiNode, Object?>(
        path: bindPointer,
        get: (root) => root.bind,
        set: (root, value) => root.copyWith(bind: value as String?),
      ),
      entityTypePointer => ZorphyLens<CollectionUiNode, Object?>(
        path: entityTypePointer,
        get: (root) => root.entityType,
        set: (root, value) => root.copyWith(entityType: value as String?),
      ),
      itemTemplatePointer => ZorphyLens<CollectionUiNode, Object?>(
        path: itemTemplatePointer,
        get: (root) => root.itemTemplate,
        set: (root, value) => root.copyWith(itemTemplate: value as UiNode?),
      ),
      columnsPointer => ZorphyLens<CollectionUiNode, Object?>(
        path: columnsPointer,
        get: (root) => root.columns,
        set: (root, value) => root.copyWith(columns: value as List<String>?),
      ),
      sortIntentPointer => ZorphyLens<CollectionUiNode, Object?>(
        path: sortIntentPointer,
        get: (root) => root.sortIntent,
        set: (root, value) =>
            root.copyWith(sortIntent: value as Map<String, Object?>?),
      ),
      onRowTapIntentPointer => ZorphyLens<CollectionUiNode, Object?>(
        path: onRowTapIntentPointer,
        get: (root) => root.onRowTapIntent,
        set: (root, value) =>
            root.copyWith(onRowTapIntent: value as Map<String, Object?>?),
      ),
      contractIdPointer => ZorphyLens<CollectionUiNode, Object?>(
        path: contractIdPointer,
        get: (root) => root.contractId,
        set: (root, value) => root.copyWith(contractId: value as String),
      ),
      visibleWhenPointer => ZorphyLens<CollectionUiNode, Object?>(
        path: visibleWhenPointer,
        get: (root) => root.visibleWhen,
        set: (root, value) => root.copyWith(visibleWhen: value as String?),
      ),
      stylePointer => ZorphyLens<CollectionUiNode, Object?>(
        path: stylePointer,
        get: (root) => root.style,
        set: (root, value) => root.copyWith(style: value as UiStyle?),
      ),
      _ => null,
    };
  }
}

abstract interface class CollectionUiNodeCopyWith {
  CollectionUiNode call({
    String? contractId,
    String? visibleWhen,
    UiStyle? style,
    List<UiNode>? items,
    String? collectionType,
    String? bind,
    String? entityType,
    UiNode? itemTemplate,
    List<String>? columns,
    Map<String, Object?>? sortIntent,
    Map<String, Object?>? onRowTapIntent,
  });
}

final class _CollectionUiNodeCopyWith implements CollectionUiNodeCopyWith {
  const _CollectionUiNodeCopyWith(this._value);

  final CollectionUiNode _value;

  @override
  CollectionUiNode call({
    Object? contractId,
    Object? visibleWhen = _sentinel,
    Object? style = _sentinel,
    Object? items,
    Object? collectionType = _sentinel,
    Object? bind = _sentinel,
    Object? entityType = _sentinel,
    Object? itemTemplate = _sentinel,
    Object? columns = _sentinel,
    Object? sortIntent = _sentinel,
    Object? onRowTapIntent = _sentinel,
  }) {
    _value;
    return CollectionUiNode.fromTrusted(
      contractId: contractId == null ? _value.contractId : contractId as String,
      visibleWhen: _zorphyCopyWithIdentical(visibleWhen, _sentinel)
          ? _value.visibleWhen
          : visibleWhen as String?,
      style: _zorphyCopyWithIdentical(style, _sentinel)
          ? _value.style
          : style as UiStyle?,
      items: items == null ? _value.items : items as List<UiNode>,
      collectionType: _zorphyCopyWithIdentical(collectionType, _sentinel)
          ? _value.collectionType
          : collectionType as String?,
      bind: _zorphyCopyWithIdentical(bind, _sentinel)
          ? _value.bind
          : bind as String?,
      entityType: _zorphyCopyWithIdentical(entityType, _sentinel)
          ? _value.entityType
          : entityType as String?,
      itemTemplate: _zorphyCopyWithIdentical(itemTemplate, _sentinel)
          ? _value.itemTemplate
          : itemTemplate as UiNode?,
      columns: _zorphyCopyWithIdentical(columns, _sentinel)
          ? _value.columns
          : columns as List<String>?,
      sortIntent: _zorphyCopyWithIdentical(sortIntent, _sentinel)
          ? _value.sortIntent
          : sortIntent as Map<String, Object?>?,
      onRowTapIntent: _zorphyCopyWithIdentical(onRowTapIntent, _sentinel)
          ? _value.onRowTapIntent
          : onRowTapIntent as Map<String, Object?>?,
    );
  }
}

final class SlotUiNode extends UiNode
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  SlotUiNode.fromTrusted({
    required this.contractId,
    this.visibleWhen,
    this.style,
    required this.slotName,
    Map<String, Object?>? slotParams,
  }) : slotParams = slotParams == null
           ? null
           : Map<String, Object?>.unmodifiable(slotParams);

  @override
  final String contractId;

  @override
  final String? visibleWhen;

  @override
  final UiStyle? style;

  final String slotName;

  final Map<String, Object?>? slotParams;

  static const SlotUiNodeLenses lenses = SlotUiNodeLenses();

  static const ZorphyValueDescriptor<SlotUiNode> descriptor =
      _SlotUiNodeDescriptor._();

  static const String slotNamePointer = '/slotName';

  static const String slotParamsPointer = '/slotParams';

  static const String contractIdPointer = '/contractId';

  static const String visibleWhenPointer = '/visibleWhen';

  static const String stylePointer = '/style';

  SlotUiNodeCopyWith get copyWith => _SlotUiNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SlotUiNode &&
        this.contractId == other.contractId &&
        this.visibleWhen == other.visibleWhen &&
        this.style == other.style &&
        this.slotName == other.slotName &&
        ZorphyCollections.equals(this.slotParams, other.slotParams);
  }

  @override
  int get hashCode => Object.hashAll([
    contractId,
    visibleWhen,
    style,
    slotName,
    ZorphyCollections.hash(slotParams),
  ]);

  @override
  String toString() =>
      'SlotUiNode(contractId: ${contractId}, visibleWhen: ${visibleWhen}, style: ${style}, slotName: ${slotName}, slotParams: ${slotParams})';

  static ZorphyBoundaryResult<SlotUiNode> fromWire(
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
      return BoundaryErr<SlotUiNode>(
        targetType: 'SlotUiNode',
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
          'slotName',
          'slotParams',
          'contractId',
          'visibleWhen',
          'style',
          'nodeType',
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
    final Object? raw_slotName = rawMap['slotName'];
    final String? _slotName = _boundaryAs<String>(
      raw_slotName,
      slotNamePointer,
      violations,
    );
    final Object? raw_slotParams = rawMap['slotParams'];
    Map<String, Object?>? _slotParams;
    if (raw_slotParams != null) {
      final map_slotParams = _boundaryObject(
        raw_slotParams,
        slotParamsPointer,
        violations,
      );
      if (map_slotParams != null) {
        final decoded_slotParams = <String, Object?>{};
        for (final entry in map_slotParams.entries) {
          final path_slotParams =
              slotParamsPointer + '/' + ZorphyPatchWire.pointerToken(entry.key);
          if (map_slotParams[entry.key] == null) {
            decoded_slotParams[entry.key] = null;
          } else {
            final element_slotParams = _boundaryAs<Object?>(
              map_slotParams[entry.key],
              path_slotParams,
              violations,
            );
            if (element_slotParams != null) {
              decoded_slotParams[entry.key] = element_slotParams;
            }
          }
        }
        _slotParams = decoded_slotParams;
      }
    }
    final Object? raw_contractId = rawMap['contractId'];
    final String? _contractId = _boundaryAs<String>(
      raw_contractId,
      contractIdPointer,
      violations,
    );
    final Object? raw_visibleWhen = rawMap['visibleWhen'];
    String? _visibleWhen;
    if (raw_visibleWhen != null) {
      _visibleWhen = _boundaryAs<String>(
        raw_visibleWhen,
        visibleWhenPointer,
        violations,
      );
    }
    final Object? raw_style = rawMap['style'];
    UiStyle? _style;
    if (raw_style != null) {
      final map_style = _boundaryObject(raw_style, stylePointer, violations);
      if (map_style != null) {
        UiStyle.fromWire(
          map_style,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _style = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, stylePointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SlotUiNode>(
        targetType: 'SlotUiNode',
        violations: violations,
      );
    }
    return BoundaryOk<SlotUiNode>(
      SlotUiNode.fromTrusted(
        slotName: _slotName!,
        slotParams: _slotParams,
        contractId: _contractId!,
        visibleWhen: _visibleWhen,
        style: _style,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding SlotUiNode',
      );
    }
    final map = <String, Object?>{'nodeType': 'slot_ui_node'};
    map['slotName'] = this.slotName;
    final _slotParams = this.slotParams;
    if (_slotParams != null) {
      map['slotParams'] = _slotParams;
    }
    map['contractId'] = this.contractId;
    final _visibleWhen = this.visibleWhen;
    if (_visibleWhen != null) {
      map['visibleWhen'] = _visibleWhen;
    }
    final _style = this.style;
    if (_style != null) {
      map['style'] = _style.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    return map;
  }

  static ZorphyBoundaryResult<SlotUiNode> fromJson(Map<String, dynamic> json) {
    return SlotUiNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SlotUiNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SlotUiNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      slotNamePointer => ZorphyLens<SlotUiNode, Object?>(
        path: slotNamePointer,
        get: (root) => root.slotName,
        set: (root, value) => root.copyWith(slotName: value as String),
      ),
      slotParamsPointer => ZorphyLens<SlotUiNode, Object?>(
        path: slotParamsPointer,
        get: (root) => root.slotParams,
        set: (root, value) =>
            root.copyWith(slotParams: value as Map<String, Object?>?),
      ),
      contractIdPointer => ZorphyLens<SlotUiNode, Object?>(
        path: contractIdPointer,
        get: (root) => root.contractId,
        set: (root, value) => root.copyWith(contractId: value as String),
      ),
      visibleWhenPointer => ZorphyLens<SlotUiNode, Object?>(
        path: visibleWhenPointer,
        get: (root) => root.visibleWhen,
        set: (root, value) => root.copyWith(visibleWhen: value as String?),
      ),
      stylePointer => ZorphyLens<SlotUiNode, Object?>(
        path: stylePointer,
        get: (root) => root.style,
        set: (root, value) => root.copyWith(style: value as UiStyle?),
      ),
      _ => null,
    };
  }
}

abstract interface class SlotUiNodeCopyWith {
  SlotUiNode call({
    String? contractId,
    String? visibleWhen,
    UiStyle? style,
    String? slotName,
    Map<String, Object?>? slotParams,
  });
}

final class _SlotUiNodeCopyWith implements SlotUiNodeCopyWith {
  const _SlotUiNodeCopyWith(this._value);

  final SlotUiNode _value;

  @override
  SlotUiNode call({
    Object? contractId,
    Object? visibleWhen = _sentinel,
    Object? style = _sentinel,
    Object? slotName,
    Object? slotParams = _sentinel,
  }) {
    _value;
    return SlotUiNode.fromTrusted(
      contractId: contractId == null ? _value.contractId : contractId as String,
      visibleWhen: _zorphyCopyWithIdentical(visibleWhen, _sentinel)
          ? _value.visibleWhen
          : visibleWhen as String?,
      style: _zorphyCopyWithIdentical(style, _sentinel)
          ? _value.style
          : style as UiStyle?,
      slotName: slotName == null ? _value.slotName : slotName as String,
      slotParams: _zorphyCopyWithIdentical(slotParams, _sentinel)
          ? _value.slotParams
          : slotParams as Map<String, Object?>?,
    );
  }
}

final class AsyncBoundaryUiNode extends UiNode
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  AsyncBoundaryUiNode.fromTrusted({
    required this.contractId,
    this.visibleWhen,
    this.style,
    required this.bind,
    this.loadingNode,
    this.errorNode,
    this.contentNode,
    Map<String, Object?>? retryIntent,
  }) : retryIntent = retryIntent == null
           ? null
           : Map<String, Object?>.unmodifiable(retryIntent);

  @override
  final String contractId;

  @override
  final String? visibleWhen;

  @override
  final UiStyle? style;

  final String bind;

  final UiNode? loadingNode;

  final UiNode? errorNode;

  final UiNode? contentNode;

  final Map<String, Object?>? retryIntent;

  static const AsyncBoundaryUiNodeLenses lenses = AsyncBoundaryUiNodeLenses();

  static const ZorphyValueDescriptor<AsyncBoundaryUiNode> descriptor =
      _AsyncBoundaryUiNodeDescriptor._();

  static const String bindPointer = '/bind';

  static const String loadingNodePointer = '/loadingNode';

  static const String errorNodePointer = '/errorNode';

  static const String contentNodePointer = '/contentNode';

  static const String retryIntentPointer = '/retryIntent';

  static const String contractIdPointer = '/contractId';

  static const String visibleWhenPointer = '/visibleWhen';

  static const String stylePointer = '/style';

  AsyncBoundaryUiNodeCopyWith get copyWith =>
      _AsyncBoundaryUiNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AsyncBoundaryUiNode &&
        this.contractId == other.contractId &&
        this.visibleWhen == other.visibleWhen &&
        this.style == other.style &&
        this.bind == other.bind &&
        this.loadingNode == other.loadingNode &&
        this.errorNode == other.errorNode &&
        this.contentNode == other.contentNode &&
        ZorphyCollections.equals(this.retryIntent, other.retryIntent);
  }

  @override
  int get hashCode => Object.hashAll([
    contractId,
    visibleWhen,
    style,
    bind,
    loadingNode,
    errorNode,
    contentNode,
    ZorphyCollections.hash(retryIntent),
  ]);

  @override
  String toString() =>
      'AsyncBoundaryUiNode(contractId: ${contractId}, visibleWhen: ${visibleWhen}, style: ${style}, bind: ${bind}, loadingNode: ${loadingNode}, errorNode: ${errorNode}, contentNode: ${contentNode}, retryIntent: ${retryIntent})';

  static ZorphyBoundaryResult<AsyncBoundaryUiNode> fromWire(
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
      return BoundaryErr<AsyncBoundaryUiNode>(
        targetType: 'AsyncBoundaryUiNode',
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
          'bind',
          'loadingNode',
          'errorNode',
          'contentNode',
          'retryIntent',
          'contractId',
          'visibleWhen',
          'style',
          'nodeType',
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
    final Object? raw_bind = rawMap['bind'];
    final String? _bind = _boundaryAs<String>(
      raw_bind,
      bindPointer,
      violations,
    );
    final Object? raw_loadingNode = rawMap['loadingNode'];
    UiNode? _loadingNode;
    if (raw_loadingNode != null) {
      final map_loadingNode = _boundaryObject(
        raw_loadingNode,
        loadingNodePointer,
        violations,
      );
      if (map_loadingNode != null) {
        UiNode.fromWire(
          map_loadingNode,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _loadingNode = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, loadingNodePointer),
          ),
        );
      }
    }
    final Object? raw_errorNode = rawMap['errorNode'];
    UiNode? _errorNode;
    if (raw_errorNode != null) {
      final map_errorNode = _boundaryObject(
        raw_errorNode,
        errorNodePointer,
        violations,
      );
      if (map_errorNode != null) {
        UiNode.fromWire(
          map_errorNode,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _errorNode = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, errorNodePointer),
          ),
        );
      }
    }
    final Object? raw_contentNode = rawMap['contentNode'];
    UiNode? _contentNode;
    if (raw_contentNode != null) {
      final map_contentNode = _boundaryObject(
        raw_contentNode,
        contentNodePointer,
        violations,
      );
      if (map_contentNode != null) {
        UiNode.fromWire(
          map_contentNode,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _contentNode = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, contentNodePointer),
          ),
        );
      }
    }
    final Object? raw_retryIntent = rawMap['retryIntent'];
    Map<String, Object?>? _retryIntent;
    if (raw_retryIntent != null) {
      final map_retryIntent = _boundaryObject(
        raw_retryIntent,
        retryIntentPointer,
        violations,
      );
      if (map_retryIntent != null) {
        final decoded_retryIntent = <String, Object?>{};
        for (final entry in map_retryIntent.entries) {
          final path_retryIntent =
              retryIntentPointer +
              '/' +
              ZorphyPatchWire.pointerToken(entry.key);
          if (map_retryIntent[entry.key] == null) {
            decoded_retryIntent[entry.key] = null;
          } else {
            final element_retryIntent = _boundaryAs<Object?>(
              map_retryIntent[entry.key],
              path_retryIntent,
              violations,
            );
            if (element_retryIntent != null) {
              decoded_retryIntent[entry.key] = element_retryIntent;
            }
          }
        }
        _retryIntent = decoded_retryIntent;
      }
    }
    final Object? raw_contractId = rawMap['contractId'];
    final String? _contractId = _boundaryAs<String>(
      raw_contractId,
      contractIdPointer,
      violations,
    );
    final Object? raw_visibleWhen = rawMap['visibleWhen'];
    String? _visibleWhen;
    if (raw_visibleWhen != null) {
      _visibleWhen = _boundaryAs<String>(
        raw_visibleWhen,
        visibleWhenPointer,
        violations,
      );
    }
    final Object? raw_style = rawMap['style'];
    UiStyle? _style;
    if (raw_style != null) {
      final map_style = _boundaryObject(raw_style, stylePointer, violations);
      if (map_style != null) {
        UiStyle.fromWire(
          map_style,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _style = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, stylePointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<AsyncBoundaryUiNode>(
        targetType: 'AsyncBoundaryUiNode',
        violations: violations,
      );
    }
    return BoundaryOk<AsyncBoundaryUiNode>(
      AsyncBoundaryUiNode.fromTrusted(
        bind: _bind!,
        loadingNode: _loadingNode,
        errorNode: _errorNode,
        contentNode: _contentNode,
        retryIntent: _retryIntent,
        contractId: _contractId!,
        visibleWhen: _visibleWhen,
        style: _style,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding AsyncBoundaryUiNode',
      );
    }
    final map = <String, Object?>{'nodeType': 'async_boundary_ui_node'};
    map['bind'] = this.bind;
    final _loadingNode = this.loadingNode;
    if (_loadingNode != null) {
      map['loadingNode'] = _loadingNode.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    final _errorNode = this.errorNode;
    if (_errorNode != null) {
      map['errorNode'] = _errorNode.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    final _contentNode = this.contentNode;
    if (_contentNode != null) {
      map['contentNode'] = _contentNode.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    final _retryIntent = this.retryIntent;
    if (_retryIntent != null) {
      map['retryIntent'] = _retryIntent;
    }
    map['contractId'] = this.contractId;
    final _visibleWhen = this.visibleWhen;
    if (_visibleWhen != null) {
      map['visibleWhen'] = _visibleWhen;
    }
    final _style = this.style;
    if (_style != null) {
      map['style'] = _style.toWire(depth: depth + 1, maxDepth: maxDepth);
    }
    return map;
  }

  static ZorphyBoundaryResult<AsyncBoundaryUiNode> fromJson(
    Map<String, dynamic> json,
  ) {
    return AsyncBoundaryUiNode.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [AsyncBoundaryUiNode].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<AsyncBoundaryUiNode, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      bindPointer => ZorphyLens<AsyncBoundaryUiNode, Object?>(
        path: bindPointer,
        get: (root) => root.bind,
        set: (root, value) => root.copyWith(bind: value as String),
      ),
      loadingNodePointer => ZorphyLens<AsyncBoundaryUiNode, Object?>(
        path: loadingNodePointer,
        get: (root) => root.loadingNode,
        set: (root, value) => root.copyWith(loadingNode: value as UiNode?),
      ),
      errorNodePointer => ZorphyLens<AsyncBoundaryUiNode, Object?>(
        path: errorNodePointer,
        get: (root) => root.errorNode,
        set: (root, value) => root.copyWith(errorNode: value as UiNode?),
      ),
      contentNodePointer => ZorphyLens<AsyncBoundaryUiNode, Object?>(
        path: contentNodePointer,
        get: (root) => root.contentNode,
        set: (root, value) => root.copyWith(contentNode: value as UiNode?),
      ),
      retryIntentPointer => ZorphyLens<AsyncBoundaryUiNode, Object?>(
        path: retryIntentPointer,
        get: (root) => root.retryIntent,
        set: (root, value) =>
            root.copyWith(retryIntent: value as Map<String, Object?>?),
      ),
      contractIdPointer => ZorphyLens<AsyncBoundaryUiNode, Object?>(
        path: contractIdPointer,
        get: (root) => root.contractId,
        set: (root, value) => root.copyWith(contractId: value as String),
      ),
      visibleWhenPointer => ZorphyLens<AsyncBoundaryUiNode, Object?>(
        path: visibleWhenPointer,
        get: (root) => root.visibleWhen,
        set: (root, value) => root.copyWith(visibleWhen: value as String?),
      ),
      stylePointer => ZorphyLens<AsyncBoundaryUiNode, Object?>(
        path: stylePointer,
        get: (root) => root.style,
        set: (root, value) => root.copyWith(style: value as UiStyle?),
      ),
      _ => null,
    };
  }
}

abstract interface class AsyncBoundaryUiNodeCopyWith {
  AsyncBoundaryUiNode call({
    String? contractId,
    String? visibleWhen,
    UiStyle? style,
    String? bind,
    UiNode? loadingNode,
    UiNode? errorNode,
    UiNode? contentNode,
    Map<String, Object?>? retryIntent,
  });
}

final class _AsyncBoundaryUiNodeCopyWith
    implements AsyncBoundaryUiNodeCopyWith {
  const _AsyncBoundaryUiNodeCopyWith(this._value);

  final AsyncBoundaryUiNode _value;

  @override
  AsyncBoundaryUiNode call({
    Object? contractId,
    Object? visibleWhen = _sentinel,
    Object? style = _sentinel,
    Object? bind,
    Object? loadingNode = _sentinel,
    Object? errorNode = _sentinel,
    Object? contentNode = _sentinel,
    Object? retryIntent = _sentinel,
  }) {
    _value;
    return AsyncBoundaryUiNode.fromTrusted(
      contractId: contractId == null ? _value.contractId : contractId as String,
      visibleWhen: _zorphyCopyWithIdentical(visibleWhen, _sentinel)
          ? _value.visibleWhen
          : visibleWhen as String?,
      style: _zorphyCopyWithIdentical(style, _sentinel)
          ? _value.style
          : style as UiStyle?,
      bind: bind == null ? _value.bind : bind as String,
      loadingNode: _zorphyCopyWithIdentical(loadingNode, _sentinel)
          ? _value.loadingNode
          : loadingNode as UiNode?,
      errorNode: _zorphyCopyWithIdentical(errorNode, _sentinel)
          ? _value.errorNode
          : errorNode as UiNode?,
      contentNode: _zorphyCopyWithIdentical(contentNode, _sentinel)
          ? _value.contentNode
          : contentNode as UiNode?,
      retryIntent: _zorphyCopyWithIdentical(retryIntent, _sentinel)
          ? _value.retryIntent
          : retryIntent as Map<String, Object?>?,
    );
  }
}

class UiNodeMockData {
  UiNodeMockData._();

  static UiNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'UiNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return switch (seed % 17) {
      0 => ZfaColumnNodeMockData.single(seed: seed, depth: depth),
      1 => ZfaRowNodeMockData.single(seed: seed, depth: depth),
      2 => ZfaStackNodeMockData.single(seed: seed, depth: depth),
      3 => ZfaGridNodeMockData.single(seed: seed, depth: depth),
      4 => ZfaCardNodeMockData.single(seed: seed, depth: depth),
      5 => ZfaScrollNodeMockData.single(seed: seed, depth: depth),
      6 => ZfaResponsiveScaffoldNodeMockData.single(seed: seed, depth: depth),
      7 => ZfaTextNodeMockData.single(seed: seed, depth: depth),
      8 => ZfaBadgeNodeMockData.single(seed: seed, depth: depth),
      9 => ZfaImageNodeMockData.single(seed: seed, depth: depth),
      10 => ZfaPriceTagNodeMockData.single(seed: seed, depth: depth),
      11 => ZfaIconNodeMockData.single(seed: seed, depth: depth),
      12 => ZfaProgressNodeMockData.single(seed: seed, depth: depth),
      13 => InteractiveUiNodeMockData.single(seed: seed, depth: depth),
      14 => CollectionUiNodeMockData.single(seed: seed, depth: depth),
      15 => SlotUiNodeMockData.single(seed: seed, depth: depth),
      16 => AsyncBoundaryUiNodeMockData.single(seed: seed, depth: depth),
      _ => throw StateError('seed outside the rotation'),
    };
  }

  static UiNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<UiNode> list({int count = 10}) {
    return List<UiNode>.generate(count, (index) => single(seed: index));
  }
}

class LayoutUiNodeMockData {
  LayoutUiNodeMockData._();

  static LayoutUiNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'LayoutUiNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return switch (seed % 7) {
      0 => ZfaColumnNodeMockData.single(seed: seed, depth: depth),
      1 => ZfaRowNodeMockData.single(seed: seed, depth: depth),
      2 => ZfaStackNodeMockData.single(seed: seed, depth: depth),
      3 => ZfaGridNodeMockData.single(seed: seed, depth: depth),
      4 => ZfaCardNodeMockData.single(seed: seed, depth: depth),
      5 => ZfaScrollNodeMockData.single(seed: seed, depth: depth),
      6 => ZfaResponsiveScaffoldNodeMockData.single(seed: seed, depth: depth),
      _ => throw StateError('seed outside the rotation'),
    };
  }

  static LayoutUiNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<LayoutUiNode> list({int count = 10}) {
    return List<LayoutUiNode>.generate(count, (index) => single(seed: index));
  }
}

class ZfaColumnNodeMockData {
  ZfaColumnNodeMockData._();

  static ZfaColumnNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ZfaColumnNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ZfaColumnNode.fromTrusted(
      mainAxisAlignment: 'mainaxisalignment-${seed}',
      crossAxisAlignment: 'crossaxisalignment-${seed}',
      children: [?UiNodeMockData.maybeSingle(seed: seed, depth: depth + 1)],
      gap: (seed % 97 + 102).toDouble() + 0.5,
      flex: seed % 97 + 721,
      padding: (seed % 97 + 537).toDouble() + 0.5,
      contractId: 'contractid-${seed}',
      visibleWhen: 'visiblewhen-${seed}',
      style: UiStyleMockData.maybeSingle(seed: seed, depth: depth + 1),
    );
  }

  static ZfaColumnNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ZfaColumnNode> list({int count = 10}) {
    return List<ZfaColumnNode>.generate(count, (index) => single(seed: index));
  }
}

class ZfaRowNodeMockData {
  ZfaRowNodeMockData._();

  static ZfaRowNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ZfaRowNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ZfaRowNode.fromTrusted(
      mainAxisAlignment: 'mainaxisalignment-${seed}',
      crossAxisAlignment: 'crossaxisalignment-${seed}',
      children: [?UiNodeMockData.maybeSingle(seed: seed, depth: depth + 1)],
      gap: (seed % 97 + 102).toDouble() + 0.5,
      flex: seed % 97 + 721,
      padding: (seed % 97 + 537).toDouble() + 0.5,
      contractId: 'contractid-${seed}',
      visibleWhen: 'visiblewhen-${seed}',
      style: UiStyleMockData.maybeSingle(seed: seed, depth: depth + 1),
    );
  }

  static ZfaRowNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ZfaRowNode> list({int count = 10}) {
    return List<ZfaRowNode>.generate(count, (index) => single(seed: index));
  }
}

class ZfaStackNodeMockData {
  ZfaStackNodeMockData._();

  static ZfaStackNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ZfaStackNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ZfaStackNode.fromTrusted(
      alignment: 'alignment-${seed}',
      fit: 'fit-${seed}',
      children: [?UiNodeMockData.maybeSingle(seed: seed, depth: depth + 1)],
      gap: (seed % 97 + 102).toDouble() + 0.5,
      flex: seed % 97 + 721,
      padding: (seed % 97 + 537).toDouble() + 0.5,
      contractId: 'contractid-${seed}',
      visibleWhen: 'visiblewhen-${seed}',
      style: UiStyleMockData.maybeSingle(seed: seed, depth: depth + 1),
    );
  }

  static ZfaStackNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ZfaStackNode> list({int count = 10}) {
    return List<ZfaStackNode>.generate(count, (index) => single(seed: index));
  }
}

class ZfaGridNodeMockData {
  ZfaGridNodeMockData._();

  static ZfaGridNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ZfaGridNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ZfaGridNode.fromTrusted(
      crossAxisCount: seed % 97 + 310,
      mainAxisSpacing: (seed % 97 + 985).toDouble() + 0.5,
      crossAxisSpacing: (seed % 97 + 778).toDouble() + 0.5,
      childAspectRatio: (seed % 97 + 935).toDouble() + 0.5,
      children: [?UiNodeMockData.maybeSingle(seed: seed, depth: depth + 1)],
      gap: (seed % 97 + 102).toDouble() + 0.5,
      flex: seed % 97 + 721,
      padding: (seed % 97 + 537).toDouble() + 0.5,
      contractId: 'contractid-${seed}',
      visibleWhen: 'visiblewhen-${seed}',
      style: UiStyleMockData.maybeSingle(seed: seed, depth: depth + 1),
    );
  }

  static ZfaGridNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ZfaGridNode> list({int count = 10}) {
    return List<ZfaGridNode>.generate(count, (index) => single(seed: index));
  }
}

class ZfaCardNodeMockData {
  ZfaCardNodeMockData._();

  static ZfaCardNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ZfaCardNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ZfaCardNode.fromTrusted(
      elevation: (seed % 97 + 877).toDouble() + 0.5,
      children: [?UiNodeMockData.maybeSingle(seed: seed, depth: depth + 1)],
      gap: (seed % 97 + 102).toDouble() + 0.5,
      flex: seed % 97 + 721,
      padding: (seed % 97 + 537).toDouble() + 0.5,
      contractId: 'contractid-${seed}',
      visibleWhen: 'visiblewhen-${seed}',
      style: UiStyleMockData.maybeSingle(seed: seed, depth: depth + 1),
    );
  }

  static ZfaCardNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ZfaCardNode> list({int count = 10}) {
    return List<ZfaCardNode>.generate(count, (index) => single(seed: index));
  }
}

class ZfaScrollNodeMockData {
  ZfaScrollNodeMockData._();

  static ZfaScrollNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ZfaScrollNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ZfaScrollNode.fromTrusted(
      axis: 'axis-${seed}',
      children: [?UiNodeMockData.maybeSingle(seed: seed, depth: depth + 1)],
      gap: (seed % 97 + 102).toDouble() + 0.5,
      flex: seed % 97 + 721,
      padding: (seed % 97 + 537).toDouble() + 0.5,
      contractId: 'contractid-${seed}',
      visibleWhen: 'visiblewhen-${seed}',
      style: UiStyleMockData.maybeSingle(seed: seed, depth: depth + 1),
    );
  }

  static ZfaScrollNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ZfaScrollNode> list({int count = 10}) {
    return List<ZfaScrollNode>.generate(count, (index) => single(seed: index));
  }
}

class ZfaResponsiveScaffoldNodeMockData {
  ZfaResponsiveScaffoldNodeMockData._();

  static ZfaResponsiveScaffoldNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ZfaResponsiveScaffoldNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ZfaResponsiveScaffoldNode.fromTrusted(
      appBar: UiNodeMockData.maybeSingle(seed: seed, depth: depth + 1),
      body: UiNodeMockData.maybeSingle(seed: seed, depth: depth + 1),
      bottomBar: UiNodeMockData.maybeSingle(seed: seed, depth: depth + 1),
      drawer: UiNodeMockData.maybeSingle(seed: seed, depth: depth + 1),
      rail: UiNodeMockData.maybeSingle(seed: seed, depth: depth + 1),
      children: [?UiNodeMockData.maybeSingle(seed: seed, depth: depth + 1)],
      gap: (seed % 97 + 102).toDouble() + 0.5,
      flex: seed % 97 + 721,
      padding: (seed % 97 + 537).toDouble() + 0.5,
      contractId: 'contractid-${seed}',
      visibleWhen: 'visiblewhen-${seed}',
      style: UiStyleMockData.maybeSingle(seed: seed, depth: depth + 1),
    );
  }

  static ZfaResponsiveScaffoldNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ZfaResponsiveScaffoldNode> list({int count = 10}) {
    return List<ZfaResponsiveScaffoldNode>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class DisplayUiNodeMockData {
  DisplayUiNodeMockData._();

  static DisplayUiNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'DisplayUiNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return switch (seed % 6) {
      0 => ZfaTextNodeMockData.single(seed: seed, depth: depth),
      1 => ZfaBadgeNodeMockData.single(seed: seed, depth: depth),
      2 => ZfaImageNodeMockData.single(seed: seed, depth: depth),
      3 => ZfaPriceTagNodeMockData.single(seed: seed, depth: depth),
      4 => ZfaIconNodeMockData.single(seed: seed, depth: depth),
      5 => ZfaProgressNodeMockData.single(seed: seed, depth: depth),
      _ => throw StateError('seed outside the rotation'),
    };
  }

  static DisplayUiNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<DisplayUiNode> list({int count = 10}) {
    return List<DisplayUiNode>.generate(count, (index) => single(seed: index));
  }
}

class ZfaTextNodeMockData {
  ZfaTextNodeMockData._();

  static ZfaTextNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ZfaTextNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ZfaTextNode.fromTrusted(
      text: 'text-${seed}',
      template: 'template-${seed}',
      bind: 'bind-${seed}',
      contractId: 'contractid-${seed}',
      visibleWhen: 'visiblewhen-${seed}',
      style: UiStyleMockData.maybeSingle(seed: seed, depth: depth + 1),
    );
  }

  static ZfaTextNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ZfaTextNode> list({int count = 10}) {
    return List<ZfaTextNode>.generate(count, (index) => single(seed: index));
  }
}

class ZfaBadgeNodeMockData {
  ZfaBadgeNodeMockData._();

  static ZfaBadgeNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ZfaBadgeNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ZfaBadgeNode.fromTrusted(
      text: 'text-${seed}',
      variant: 'variant-${seed}',
      bind: 'bind-${seed}',
      contractId: 'contractid-${seed}',
      visibleWhen: 'visiblewhen-${seed}',
      style: UiStyleMockData.maybeSingle(seed: seed, depth: depth + 1),
    );
  }

  static ZfaBadgeNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ZfaBadgeNode> list({int count = 10}) {
    return List<ZfaBadgeNode>.generate(count, (index) => single(seed: index));
  }
}

class ZfaImageNodeMockData {
  ZfaImageNodeMockData._();

  static ZfaImageNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ZfaImageNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ZfaImageNode.fromTrusted(
      src: 'src-${seed}',
      alt: 'alt-${seed}',
      fit: 'fit-${seed}',
      width: (seed % 97 + 854).toDouble() + 0.5,
      height: (seed % 97 + 703).toDouble() + 0.5,
      size: (seed % 97 + 753).toDouble() + 0.5,
      bind: 'bind-${seed}',
      contractId: 'contractid-${seed}',
      visibleWhen: 'visiblewhen-${seed}',
      style: UiStyleMockData.maybeSingle(seed: seed, depth: depth + 1),
    );
  }

  static ZfaImageNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ZfaImageNode> list({int count = 10}) {
    return List<ZfaImageNode>.generate(count, (index) => single(seed: index));
  }
}

class ZfaPriceTagNodeMockData {
  ZfaPriceTagNodeMockData._();

  static ZfaPriceTagNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ZfaPriceTagNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ZfaPriceTagNode.fromTrusted(
      price: (seed % 97 + 601).toDouble() + 0.5,
      compareAtPrice: (seed % 97 + 553).toDouble() + 0.5,
      currency: 'currency-${seed}',
      compareAtBind: 'compareatbind-${seed}',
      bind: 'bind-${seed}',
      contractId: 'contractid-${seed}',
      visibleWhen: 'visiblewhen-${seed}',
      style: UiStyleMockData.maybeSingle(seed: seed, depth: depth + 1),
    );
  }

  static ZfaPriceTagNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ZfaPriceTagNode> list({int count = 10}) {
    return List<ZfaPriceTagNode>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ZfaIconNodeMockData {
  ZfaIconNodeMockData._();

  static ZfaIconNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ZfaIconNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ZfaIconNode.fromTrusted(
      icon: 'icon-${seed}',
      text: 'text-${seed}',
      variant: 'variant-${seed}',
      size: (seed % 97 + 753).toDouble() + 0.5,
      alt: 'alt-${seed}',
      bind: 'bind-${seed}',
      contractId: 'contractid-${seed}',
      visibleWhen: 'visiblewhen-${seed}',
      style: UiStyleMockData.maybeSingle(seed: seed, depth: depth + 1),
    );
  }

  static ZfaIconNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ZfaIconNode> list({int count = 10}) {
    return List<ZfaIconNode>.generate(count, (index) => single(seed: index));
  }
}

class ZfaProgressNodeMockData {
  ZfaProgressNodeMockData._();

  static ZfaProgressNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ZfaProgressNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ZfaProgressNode.fromTrusted(
      value: (seed % 97 + 721).toDouble() + 0.5,
      indeterminate: (seed + 275) % 2 == 0,
      alt: 'alt-${seed}',
      bind: 'bind-${seed}',
      contractId: 'contractid-${seed}',
      visibleWhen: 'visiblewhen-${seed}',
      style: UiStyleMockData.maybeSingle(seed: seed, depth: depth + 1),
    );
  }

  static ZfaProgressNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ZfaProgressNode> list({int count = 10}) {
    return List<ZfaProgressNode>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class InteractiveUiNodeMockData {
  InteractiveUiNodeMockData._();

  static InteractiveUiNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'InteractiveUiNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return InteractiveUiNode.fromTrusted(
      enabled: (seed + 465) % 2 == 0,
      enabledWhen: 'enabledwhen-${seed}',
      interactiveType: 'interactivetype-${seed}',
      label: 'label-${seed}',
      bind: 'bind-${seed}',
      valueType: 'valuetype-${seed}',
      variant: 'variant-${seed}',
      placeholder: 'placeholder-${seed}',
      helperText: 'helpertext-${seed}',
      options: ['options-${seed}'],
      min: (seed % 97 + 114).toDouble() + 0.5,
      max: (seed % 97 + 876).toDouble() + 0.5,
      step: (seed % 97 + 684).toDouble() + 0.5,
      onTapIntent: {},
      onSubmittedIntent: {},
      contractId: 'contractid-${seed}',
      visibleWhen: 'visiblewhen-${seed}',
      style: UiStyleMockData.maybeSingle(seed: seed, depth: depth + 1),
    );
  }

  static InteractiveUiNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<InteractiveUiNode> list({int count = 10}) {
    return List<InteractiveUiNode>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class CollectionUiNodeMockData {
  CollectionUiNodeMockData._();

  static CollectionUiNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'CollectionUiNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return CollectionUiNode.fromTrusted(
      items: [?UiNodeMockData.maybeSingle(seed: seed, depth: depth + 1)],
      collectionType: 'collectiontype-${seed}',
      bind: 'bind-${seed}',
      entityType: 'entitytype-${seed}',
      itemTemplate: UiNodeMockData.maybeSingle(seed: seed, depth: depth + 1),
      columns: ['columns-${seed}'],
      sortIntent: {},
      onRowTapIntent: {},
      contractId: 'contractid-${seed}',
      visibleWhen: 'visiblewhen-${seed}',
      style: UiStyleMockData.maybeSingle(seed: seed, depth: depth + 1),
    );
  }

  static CollectionUiNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CollectionUiNode> list({int count = 10}) {
    return List<CollectionUiNode>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SlotUiNodeMockData {
  SlotUiNodeMockData._();

  static SlotUiNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'SlotUiNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return SlotUiNode.fromTrusted(
      slotName: 'slotname-${seed}',
      slotParams: {},
      contractId: 'contractid-${seed}',
      visibleWhen: 'visiblewhen-${seed}',
      style: UiStyleMockData.maybeSingle(seed: seed, depth: depth + 1),
    );
  }

  static SlotUiNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SlotUiNode> list({int count = 10}) {
    return List<SlotUiNode>.generate(count, (index) => single(seed: index));
  }
}

class AsyncBoundaryUiNodeMockData {
  AsyncBoundaryUiNodeMockData._();

  static AsyncBoundaryUiNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'AsyncBoundaryUiNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return AsyncBoundaryUiNode.fromTrusted(
      bind: 'bind-${seed}',
      loadingNode: UiNodeMockData.maybeSingle(seed: seed, depth: depth + 1),
      errorNode: UiNodeMockData.maybeSingle(seed: seed, depth: depth + 1),
      contentNode: UiNodeMockData.maybeSingle(seed: seed, depth: depth + 1),
      retryIntent: {},
      contractId: 'contractid-${seed}',
      visibleWhen: 'visiblewhen-${seed}',
      style: UiStyleMockData.maybeSingle(seed: seed, depth: depth + 1),
    );
  }

  static AsyncBoundaryUiNode? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<AsyncBoundaryUiNode> list({int count = 10}) {
    return List<AsyncBoundaryUiNode>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

String _boundaryDescribe(Object? value) {
  if (value == null) {
    return 'null';
  }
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
  if (value is T) {
    return value;
  }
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
  if (value is Map<String, Object?>) {
    return value;
  }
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
  if (value is List<Object?>) {
    return value;
  }
  if (value is List) {
    return List<Object?>.of(value);
  }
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
  if (value is double) {
    return value;
  }
  if (value is num) {
    return value.toDouble();
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'double',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [ZfaColumnNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ZfaColumnNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ZfaColumnNodeLenses {
  const ZfaColumnNodeLenses();

  ZorphyLens<ZfaColumnNode, String?> get mainAxisAlignment =>
      const ZorphyLens<ZfaColumnNode, String?>(
        path: ZfaColumnNode.mainAxisAlignmentPointer,
        get: _getMainAxisAlignment,
        set: _setMainAxisAlignment,
      );

  static String? _getMainAxisAlignment(ZfaColumnNode root) =>
      root.mainAxisAlignment;

  static ZfaColumnNode _setMainAxisAlignment(
    ZfaColumnNode root,
    String? value,
  ) => root.copyWith(mainAxisAlignment: value);

  ZorphyLens<ZfaColumnNode, String?> get crossAxisAlignment =>
      const ZorphyLens<ZfaColumnNode, String?>(
        path: ZfaColumnNode.crossAxisAlignmentPointer,
        get: _getCrossAxisAlignment,
        set: _setCrossAxisAlignment,
      );

  static String? _getCrossAxisAlignment(ZfaColumnNode root) =>
      root.crossAxisAlignment;

  static ZfaColumnNode _setCrossAxisAlignment(
    ZfaColumnNode root,
    String? value,
  ) => root.copyWith(crossAxisAlignment: value);

  ZorphyLens<ZfaColumnNode, List<UiNode>> get children =>
      const ZorphyLens<ZfaColumnNode, List<UiNode>>(
        path: ZfaColumnNode.childrenPointer,
        get: _getChildren,
        set: _setChildren,
      );

  static List<UiNode> _getChildren(ZfaColumnNode root) => root.children;

  static ZfaColumnNode _setChildren(ZfaColumnNode root, List<UiNode> value) =>
      root.copyWith(children: value);

  ZorphyLens<ZfaColumnNode, double?> get gap =>
      const ZorphyLens<ZfaColumnNode, double?>(
        path: ZfaColumnNode.gapPointer,
        get: _getGap,
        set: _setGap,
      );

  static double? _getGap(ZfaColumnNode root) => root.gap;

  static ZfaColumnNode _setGap(ZfaColumnNode root, double? value) =>
      root.copyWith(gap: value);

  ZorphyLens<ZfaColumnNode, int?> get flex =>
      const ZorphyLens<ZfaColumnNode, int?>(
        path: ZfaColumnNode.flexPointer,
        get: _getFlex,
        set: _setFlex,
      );

  static int? _getFlex(ZfaColumnNode root) => root.flex;

  static ZfaColumnNode _setFlex(ZfaColumnNode root, int? value) =>
      root.copyWith(flex: value);

  ZorphyLens<ZfaColumnNode, double?> get padding =>
      const ZorphyLens<ZfaColumnNode, double?>(
        path: ZfaColumnNode.paddingPointer,
        get: _getPadding,
        set: _setPadding,
      );

  static double? _getPadding(ZfaColumnNode root) => root.padding;

  static ZfaColumnNode _setPadding(ZfaColumnNode root, double? value) =>
      root.copyWith(padding: value);

  ZorphyLens<ZfaColumnNode, String> get contractId =>
      const ZorphyLens<ZfaColumnNode, String>(
        path: ZfaColumnNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static String _getContractId(ZfaColumnNode root) => root.contractId;

  static ZfaColumnNode _setContractId(ZfaColumnNode root, String value) =>
      root.copyWith(contractId: value);

  ZorphyLens<ZfaColumnNode, String?> get visibleWhen =>
      const ZorphyLens<ZfaColumnNode, String?>(
        path: ZfaColumnNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static String? _getVisibleWhen(ZfaColumnNode root) => root.visibleWhen;

  static ZfaColumnNode _setVisibleWhen(ZfaColumnNode root, String? value) =>
      root.copyWith(visibleWhen: value);

  ZorphyLens<ZfaColumnNode, UiStyle?> get style =>
      const ZorphyLens<ZfaColumnNode, UiStyle?>(
        path: ZfaColumnNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static UiStyle? _getStyle(ZfaColumnNode root) => root.style;

  static ZfaColumnNode _setStyle(ZfaColumnNode root, UiStyle? value) =>
      root.copyWith(style: value);
}

/// Typed lenses over [ZfaRowNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ZfaRowNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ZfaRowNodeLenses {
  const ZfaRowNodeLenses();

  ZorphyLens<ZfaRowNode, String?> get mainAxisAlignment =>
      const ZorphyLens<ZfaRowNode, String?>(
        path: ZfaRowNode.mainAxisAlignmentPointer,
        get: _getMainAxisAlignment,
        set: _setMainAxisAlignment,
      );

  static String? _getMainAxisAlignment(ZfaRowNode root) =>
      root.mainAxisAlignment;

  static ZfaRowNode _setMainAxisAlignment(ZfaRowNode root, String? value) =>
      root.copyWith(mainAxisAlignment: value);

  ZorphyLens<ZfaRowNode, String?> get crossAxisAlignment =>
      const ZorphyLens<ZfaRowNode, String?>(
        path: ZfaRowNode.crossAxisAlignmentPointer,
        get: _getCrossAxisAlignment,
        set: _setCrossAxisAlignment,
      );

  static String? _getCrossAxisAlignment(ZfaRowNode root) =>
      root.crossAxisAlignment;

  static ZfaRowNode _setCrossAxisAlignment(ZfaRowNode root, String? value) =>
      root.copyWith(crossAxisAlignment: value);

  ZorphyLens<ZfaRowNode, List<UiNode>> get children =>
      const ZorphyLens<ZfaRowNode, List<UiNode>>(
        path: ZfaRowNode.childrenPointer,
        get: _getChildren,
        set: _setChildren,
      );

  static List<UiNode> _getChildren(ZfaRowNode root) => root.children;

  static ZfaRowNode _setChildren(ZfaRowNode root, List<UiNode> value) =>
      root.copyWith(children: value);

  ZorphyLens<ZfaRowNode, double?> get gap =>
      const ZorphyLens<ZfaRowNode, double?>(
        path: ZfaRowNode.gapPointer,
        get: _getGap,
        set: _setGap,
      );

  static double? _getGap(ZfaRowNode root) => root.gap;

  static ZfaRowNode _setGap(ZfaRowNode root, double? value) =>
      root.copyWith(gap: value);

  ZorphyLens<ZfaRowNode, int?> get flex => const ZorphyLens<ZfaRowNode, int?>(
    path: ZfaRowNode.flexPointer,
    get: _getFlex,
    set: _setFlex,
  );

  static int? _getFlex(ZfaRowNode root) => root.flex;

  static ZfaRowNode _setFlex(ZfaRowNode root, int? value) =>
      root.copyWith(flex: value);

  ZorphyLens<ZfaRowNode, double?> get padding =>
      const ZorphyLens<ZfaRowNode, double?>(
        path: ZfaRowNode.paddingPointer,
        get: _getPadding,
        set: _setPadding,
      );

  static double? _getPadding(ZfaRowNode root) => root.padding;

  static ZfaRowNode _setPadding(ZfaRowNode root, double? value) =>
      root.copyWith(padding: value);

  ZorphyLens<ZfaRowNode, String> get contractId =>
      const ZorphyLens<ZfaRowNode, String>(
        path: ZfaRowNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static String _getContractId(ZfaRowNode root) => root.contractId;

  static ZfaRowNode _setContractId(ZfaRowNode root, String value) =>
      root.copyWith(contractId: value);

  ZorphyLens<ZfaRowNode, String?> get visibleWhen =>
      const ZorphyLens<ZfaRowNode, String?>(
        path: ZfaRowNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static String? _getVisibleWhen(ZfaRowNode root) => root.visibleWhen;

  static ZfaRowNode _setVisibleWhen(ZfaRowNode root, String? value) =>
      root.copyWith(visibleWhen: value);

  ZorphyLens<ZfaRowNode, UiStyle?> get style =>
      const ZorphyLens<ZfaRowNode, UiStyle?>(
        path: ZfaRowNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static UiStyle? _getStyle(ZfaRowNode root) => root.style;

  static ZfaRowNode _setStyle(ZfaRowNode root, UiStyle? value) =>
      root.copyWith(style: value);
}

/// Typed lenses over [ZfaStackNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ZfaStackNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ZfaStackNodeLenses {
  const ZfaStackNodeLenses();

  ZorphyLens<ZfaStackNode, String?> get alignment =>
      const ZorphyLens<ZfaStackNode, String?>(
        path: ZfaStackNode.alignmentPointer,
        get: _getAlignment,
        set: _setAlignment,
      );

  static String? _getAlignment(ZfaStackNode root) => root.alignment;

  static ZfaStackNode _setAlignment(ZfaStackNode root, String? value) =>
      root.copyWith(alignment: value);

  ZorphyLens<ZfaStackNode, String?> get fit =>
      const ZorphyLens<ZfaStackNode, String?>(
        path: ZfaStackNode.fitPointer,
        get: _getFit,
        set: _setFit,
      );

  static String? _getFit(ZfaStackNode root) => root.fit;

  static ZfaStackNode _setFit(ZfaStackNode root, String? value) =>
      root.copyWith(fit: value);

  ZorphyLens<ZfaStackNode, List<UiNode>> get children =>
      const ZorphyLens<ZfaStackNode, List<UiNode>>(
        path: ZfaStackNode.childrenPointer,
        get: _getChildren,
        set: _setChildren,
      );

  static List<UiNode> _getChildren(ZfaStackNode root) => root.children;

  static ZfaStackNode _setChildren(ZfaStackNode root, List<UiNode> value) =>
      root.copyWith(children: value);

  ZorphyLens<ZfaStackNode, double?> get gap =>
      const ZorphyLens<ZfaStackNode, double?>(
        path: ZfaStackNode.gapPointer,
        get: _getGap,
        set: _setGap,
      );

  static double? _getGap(ZfaStackNode root) => root.gap;

  static ZfaStackNode _setGap(ZfaStackNode root, double? value) =>
      root.copyWith(gap: value);

  ZorphyLens<ZfaStackNode, int?> get flex =>
      const ZorphyLens<ZfaStackNode, int?>(
        path: ZfaStackNode.flexPointer,
        get: _getFlex,
        set: _setFlex,
      );

  static int? _getFlex(ZfaStackNode root) => root.flex;

  static ZfaStackNode _setFlex(ZfaStackNode root, int? value) =>
      root.copyWith(flex: value);

  ZorphyLens<ZfaStackNode, double?> get padding =>
      const ZorphyLens<ZfaStackNode, double?>(
        path: ZfaStackNode.paddingPointer,
        get: _getPadding,
        set: _setPadding,
      );

  static double? _getPadding(ZfaStackNode root) => root.padding;

  static ZfaStackNode _setPadding(ZfaStackNode root, double? value) =>
      root.copyWith(padding: value);

  ZorphyLens<ZfaStackNode, String> get contractId =>
      const ZorphyLens<ZfaStackNode, String>(
        path: ZfaStackNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static String _getContractId(ZfaStackNode root) => root.contractId;

  static ZfaStackNode _setContractId(ZfaStackNode root, String value) =>
      root.copyWith(contractId: value);

  ZorphyLens<ZfaStackNode, String?> get visibleWhen =>
      const ZorphyLens<ZfaStackNode, String?>(
        path: ZfaStackNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static String? _getVisibleWhen(ZfaStackNode root) => root.visibleWhen;

  static ZfaStackNode _setVisibleWhen(ZfaStackNode root, String? value) =>
      root.copyWith(visibleWhen: value);

  ZorphyLens<ZfaStackNode, UiStyle?> get style =>
      const ZorphyLens<ZfaStackNode, UiStyle?>(
        path: ZfaStackNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static UiStyle? _getStyle(ZfaStackNode root) => root.style;

  static ZfaStackNode _setStyle(ZfaStackNode root, UiStyle? value) =>
      root.copyWith(style: value);
}

/// Typed lenses over [ZfaGridNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ZfaGridNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ZfaGridNodeLenses {
  const ZfaGridNodeLenses();

  ZorphyLens<ZfaGridNode, int?> get crossAxisCount =>
      const ZorphyLens<ZfaGridNode, int?>(
        path: ZfaGridNode.crossAxisCountPointer,
        get: _getCrossAxisCount,
        set: _setCrossAxisCount,
      );

  static int? _getCrossAxisCount(ZfaGridNode root) => root.crossAxisCount;

  static ZfaGridNode _setCrossAxisCount(ZfaGridNode root, int? value) =>
      root.copyWith(crossAxisCount: value);

  ZorphyLens<ZfaGridNode, double?> get mainAxisSpacing =>
      const ZorphyLens<ZfaGridNode, double?>(
        path: ZfaGridNode.mainAxisSpacingPointer,
        get: _getMainAxisSpacing,
        set: _setMainAxisSpacing,
      );

  static double? _getMainAxisSpacing(ZfaGridNode root) => root.mainAxisSpacing;

  static ZfaGridNode _setMainAxisSpacing(ZfaGridNode root, double? value) =>
      root.copyWith(mainAxisSpacing: value);

  ZorphyLens<ZfaGridNode, double?> get crossAxisSpacing =>
      const ZorphyLens<ZfaGridNode, double?>(
        path: ZfaGridNode.crossAxisSpacingPointer,
        get: _getCrossAxisSpacing,
        set: _setCrossAxisSpacing,
      );

  static double? _getCrossAxisSpacing(ZfaGridNode root) =>
      root.crossAxisSpacing;

  static ZfaGridNode _setCrossAxisSpacing(ZfaGridNode root, double? value) =>
      root.copyWith(crossAxisSpacing: value);

  ZorphyLens<ZfaGridNode, double?> get childAspectRatio =>
      const ZorphyLens<ZfaGridNode, double?>(
        path: ZfaGridNode.childAspectRatioPointer,
        get: _getChildAspectRatio,
        set: _setChildAspectRatio,
      );

  static double? _getChildAspectRatio(ZfaGridNode root) =>
      root.childAspectRatio;

  static ZfaGridNode _setChildAspectRatio(ZfaGridNode root, double? value) =>
      root.copyWith(childAspectRatio: value);

  ZorphyLens<ZfaGridNode, List<UiNode>> get children =>
      const ZorphyLens<ZfaGridNode, List<UiNode>>(
        path: ZfaGridNode.childrenPointer,
        get: _getChildren,
        set: _setChildren,
      );

  static List<UiNode> _getChildren(ZfaGridNode root) => root.children;

  static ZfaGridNode _setChildren(ZfaGridNode root, List<UiNode> value) =>
      root.copyWith(children: value);

  ZorphyLens<ZfaGridNode, double?> get gap =>
      const ZorphyLens<ZfaGridNode, double?>(
        path: ZfaGridNode.gapPointer,
        get: _getGap,
        set: _setGap,
      );

  static double? _getGap(ZfaGridNode root) => root.gap;

  static ZfaGridNode _setGap(ZfaGridNode root, double? value) =>
      root.copyWith(gap: value);

  ZorphyLens<ZfaGridNode, int?> get flex => const ZorphyLens<ZfaGridNode, int?>(
    path: ZfaGridNode.flexPointer,
    get: _getFlex,
    set: _setFlex,
  );

  static int? _getFlex(ZfaGridNode root) => root.flex;

  static ZfaGridNode _setFlex(ZfaGridNode root, int? value) =>
      root.copyWith(flex: value);

  ZorphyLens<ZfaGridNode, double?> get padding =>
      const ZorphyLens<ZfaGridNode, double?>(
        path: ZfaGridNode.paddingPointer,
        get: _getPadding,
        set: _setPadding,
      );

  static double? _getPadding(ZfaGridNode root) => root.padding;

  static ZfaGridNode _setPadding(ZfaGridNode root, double? value) =>
      root.copyWith(padding: value);

  ZorphyLens<ZfaGridNode, String> get contractId =>
      const ZorphyLens<ZfaGridNode, String>(
        path: ZfaGridNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static String _getContractId(ZfaGridNode root) => root.contractId;

  static ZfaGridNode _setContractId(ZfaGridNode root, String value) =>
      root.copyWith(contractId: value);

  ZorphyLens<ZfaGridNode, String?> get visibleWhen =>
      const ZorphyLens<ZfaGridNode, String?>(
        path: ZfaGridNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static String? _getVisibleWhen(ZfaGridNode root) => root.visibleWhen;

  static ZfaGridNode _setVisibleWhen(ZfaGridNode root, String? value) =>
      root.copyWith(visibleWhen: value);

  ZorphyLens<ZfaGridNode, UiStyle?> get style =>
      const ZorphyLens<ZfaGridNode, UiStyle?>(
        path: ZfaGridNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static UiStyle? _getStyle(ZfaGridNode root) => root.style;

  static ZfaGridNode _setStyle(ZfaGridNode root, UiStyle? value) =>
      root.copyWith(style: value);
}

/// Typed lenses over [ZfaCardNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ZfaCardNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ZfaCardNodeLenses {
  const ZfaCardNodeLenses();

  ZorphyLens<ZfaCardNode, double?> get elevation =>
      const ZorphyLens<ZfaCardNode, double?>(
        path: ZfaCardNode.elevationPointer,
        get: _getElevation,
        set: _setElevation,
      );

  static double? _getElevation(ZfaCardNode root) => root.elevation;

  static ZfaCardNode _setElevation(ZfaCardNode root, double? value) =>
      root.copyWith(elevation: value);

  ZorphyLens<ZfaCardNode, List<UiNode>> get children =>
      const ZorphyLens<ZfaCardNode, List<UiNode>>(
        path: ZfaCardNode.childrenPointer,
        get: _getChildren,
        set: _setChildren,
      );

  static List<UiNode> _getChildren(ZfaCardNode root) => root.children;

  static ZfaCardNode _setChildren(ZfaCardNode root, List<UiNode> value) =>
      root.copyWith(children: value);

  ZorphyLens<ZfaCardNode, double?> get gap =>
      const ZorphyLens<ZfaCardNode, double?>(
        path: ZfaCardNode.gapPointer,
        get: _getGap,
        set: _setGap,
      );

  static double? _getGap(ZfaCardNode root) => root.gap;

  static ZfaCardNode _setGap(ZfaCardNode root, double? value) =>
      root.copyWith(gap: value);

  ZorphyLens<ZfaCardNode, int?> get flex => const ZorphyLens<ZfaCardNode, int?>(
    path: ZfaCardNode.flexPointer,
    get: _getFlex,
    set: _setFlex,
  );

  static int? _getFlex(ZfaCardNode root) => root.flex;

  static ZfaCardNode _setFlex(ZfaCardNode root, int? value) =>
      root.copyWith(flex: value);

  ZorphyLens<ZfaCardNode, double?> get padding =>
      const ZorphyLens<ZfaCardNode, double?>(
        path: ZfaCardNode.paddingPointer,
        get: _getPadding,
        set: _setPadding,
      );

  static double? _getPadding(ZfaCardNode root) => root.padding;

  static ZfaCardNode _setPadding(ZfaCardNode root, double? value) =>
      root.copyWith(padding: value);

  ZorphyLens<ZfaCardNode, String> get contractId =>
      const ZorphyLens<ZfaCardNode, String>(
        path: ZfaCardNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static String _getContractId(ZfaCardNode root) => root.contractId;

  static ZfaCardNode _setContractId(ZfaCardNode root, String value) =>
      root.copyWith(contractId: value);

  ZorphyLens<ZfaCardNode, String?> get visibleWhen =>
      const ZorphyLens<ZfaCardNode, String?>(
        path: ZfaCardNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static String? _getVisibleWhen(ZfaCardNode root) => root.visibleWhen;

  static ZfaCardNode _setVisibleWhen(ZfaCardNode root, String? value) =>
      root.copyWith(visibleWhen: value);

  ZorphyLens<ZfaCardNode, UiStyle?> get style =>
      const ZorphyLens<ZfaCardNode, UiStyle?>(
        path: ZfaCardNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static UiStyle? _getStyle(ZfaCardNode root) => root.style;

  static ZfaCardNode _setStyle(ZfaCardNode root, UiStyle? value) =>
      root.copyWith(style: value);
}

/// Typed lenses over [ZfaScrollNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ZfaScrollNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ZfaScrollNodeLenses {
  const ZfaScrollNodeLenses();

  ZorphyLens<ZfaScrollNode, String?> get axis =>
      const ZorphyLens<ZfaScrollNode, String?>(
        path: ZfaScrollNode.axisPointer,
        get: _getAxis,
        set: _setAxis,
      );

  static String? _getAxis(ZfaScrollNode root) => root.axis;

  static ZfaScrollNode _setAxis(ZfaScrollNode root, String? value) =>
      root.copyWith(axis: value);

  ZorphyLens<ZfaScrollNode, List<UiNode>> get children =>
      const ZorphyLens<ZfaScrollNode, List<UiNode>>(
        path: ZfaScrollNode.childrenPointer,
        get: _getChildren,
        set: _setChildren,
      );

  static List<UiNode> _getChildren(ZfaScrollNode root) => root.children;

  static ZfaScrollNode _setChildren(ZfaScrollNode root, List<UiNode> value) =>
      root.copyWith(children: value);

  ZorphyLens<ZfaScrollNode, double?> get gap =>
      const ZorphyLens<ZfaScrollNode, double?>(
        path: ZfaScrollNode.gapPointer,
        get: _getGap,
        set: _setGap,
      );

  static double? _getGap(ZfaScrollNode root) => root.gap;

  static ZfaScrollNode _setGap(ZfaScrollNode root, double? value) =>
      root.copyWith(gap: value);

  ZorphyLens<ZfaScrollNode, int?> get flex =>
      const ZorphyLens<ZfaScrollNode, int?>(
        path: ZfaScrollNode.flexPointer,
        get: _getFlex,
        set: _setFlex,
      );

  static int? _getFlex(ZfaScrollNode root) => root.flex;

  static ZfaScrollNode _setFlex(ZfaScrollNode root, int? value) =>
      root.copyWith(flex: value);

  ZorphyLens<ZfaScrollNode, double?> get padding =>
      const ZorphyLens<ZfaScrollNode, double?>(
        path: ZfaScrollNode.paddingPointer,
        get: _getPadding,
        set: _setPadding,
      );

  static double? _getPadding(ZfaScrollNode root) => root.padding;

  static ZfaScrollNode _setPadding(ZfaScrollNode root, double? value) =>
      root.copyWith(padding: value);

  ZorphyLens<ZfaScrollNode, String> get contractId =>
      const ZorphyLens<ZfaScrollNode, String>(
        path: ZfaScrollNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static String _getContractId(ZfaScrollNode root) => root.contractId;

  static ZfaScrollNode _setContractId(ZfaScrollNode root, String value) =>
      root.copyWith(contractId: value);

  ZorphyLens<ZfaScrollNode, String?> get visibleWhen =>
      const ZorphyLens<ZfaScrollNode, String?>(
        path: ZfaScrollNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static String? _getVisibleWhen(ZfaScrollNode root) => root.visibleWhen;

  static ZfaScrollNode _setVisibleWhen(ZfaScrollNode root, String? value) =>
      root.copyWith(visibleWhen: value);

  ZorphyLens<ZfaScrollNode, UiStyle?> get style =>
      const ZorphyLens<ZfaScrollNode, UiStyle?>(
        path: ZfaScrollNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static UiStyle? _getStyle(ZfaScrollNode root) => root.style;

  static ZfaScrollNode _setStyle(ZfaScrollNode root, UiStyle? value) =>
      root.copyWith(style: value);
}

/// Typed lenses over [ZfaResponsiveScaffoldNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ZfaResponsiveScaffoldNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ZfaResponsiveScaffoldNodeLenses {
  const ZfaResponsiveScaffoldNodeLenses();

  ZorphyLens<ZfaResponsiveScaffoldNode, UiNode?> get appBar =>
      const ZorphyLens<ZfaResponsiveScaffoldNode, UiNode?>(
        path: ZfaResponsiveScaffoldNode.appBarPointer,
        get: _getAppBar,
        set: _setAppBar,
      );

  static UiNode? _getAppBar(ZfaResponsiveScaffoldNode root) => root.appBar;

  static ZfaResponsiveScaffoldNode _setAppBar(
    ZfaResponsiveScaffoldNode root,
    UiNode? value,
  ) => root.copyWith(appBar: value);

  ZorphyLens<ZfaResponsiveScaffoldNode, UiNode?> get body =>
      const ZorphyLens<ZfaResponsiveScaffoldNode, UiNode?>(
        path: ZfaResponsiveScaffoldNode.bodyPointer,
        get: _getBody,
        set: _setBody,
      );

  static UiNode? _getBody(ZfaResponsiveScaffoldNode root) => root.body;

  static ZfaResponsiveScaffoldNode _setBody(
    ZfaResponsiveScaffoldNode root,
    UiNode? value,
  ) => root.copyWith(body: value);

  ZorphyLens<ZfaResponsiveScaffoldNode, UiNode?> get bottomBar =>
      const ZorphyLens<ZfaResponsiveScaffoldNode, UiNode?>(
        path: ZfaResponsiveScaffoldNode.bottomBarPointer,
        get: _getBottomBar,
        set: _setBottomBar,
      );

  static UiNode? _getBottomBar(ZfaResponsiveScaffoldNode root) =>
      root.bottomBar;

  static ZfaResponsiveScaffoldNode _setBottomBar(
    ZfaResponsiveScaffoldNode root,
    UiNode? value,
  ) => root.copyWith(bottomBar: value);

  ZorphyLens<ZfaResponsiveScaffoldNode, UiNode?> get drawer =>
      const ZorphyLens<ZfaResponsiveScaffoldNode, UiNode?>(
        path: ZfaResponsiveScaffoldNode.drawerPointer,
        get: _getDrawer,
        set: _setDrawer,
      );

  static UiNode? _getDrawer(ZfaResponsiveScaffoldNode root) => root.drawer;

  static ZfaResponsiveScaffoldNode _setDrawer(
    ZfaResponsiveScaffoldNode root,
    UiNode? value,
  ) => root.copyWith(drawer: value);

  ZorphyLens<ZfaResponsiveScaffoldNode, UiNode?> get rail =>
      const ZorphyLens<ZfaResponsiveScaffoldNode, UiNode?>(
        path: ZfaResponsiveScaffoldNode.railPointer,
        get: _getRail,
        set: _setRail,
      );

  static UiNode? _getRail(ZfaResponsiveScaffoldNode root) => root.rail;

  static ZfaResponsiveScaffoldNode _setRail(
    ZfaResponsiveScaffoldNode root,
    UiNode? value,
  ) => root.copyWith(rail: value);

  ZorphyLens<ZfaResponsiveScaffoldNode, List<UiNode>> get children =>
      const ZorphyLens<ZfaResponsiveScaffoldNode, List<UiNode>>(
        path: ZfaResponsiveScaffoldNode.childrenPointer,
        get: _getChildren,
        set: _setChildren,
      );

  static List<UiNode> _getChildren(ZfaResponsiveScaffoldNode root) =>
      root.children;

  static ZfaResponsiveScaffoldNode _setChildren(
    ZfaResponsiveScaffoldNode root,
    List<UiNode> value,
  ) => root.copyWith(children: value);

  ZorphyLens<ZfaResponsiveScaffoldNode, double?> get gap =>
      const ZorphyLens<ZfaResponsiveScaffoldNode, double?>(
        path: ZfaResponsiveScaffoldNode.gapPointer,
        get: _getGap,
        set: _setGap,
      );

  static double? _getGap(ZfaResponsiveScaffoldNode root) => root.gap;

  static ZfaResponsiveScaffoldNode _setGap(
    ZfaResponsiveScaffoldNode root,
    double? value,
  ) => root.copyWith(gap: value);

  ZorphyLens<ZfaResponsiveScaffoldNode, int?> get flex =>
      const ZorphyLens<ZfaResponsiveScaffoldNode, int?>(
        path: ZfaResponsiveScaffoldNode.flexPointer,
        get: _getFlex,
        set: _setFlex,
      );

  static int? _getFlex(ZfaResponsiveScaffoldNode root) => root.flex;

  static ZfaResponsiveScaffoldNode _setFlex(
    ZfaResponsiveScaffoldNode root,
    int? value,
  ) => root.copyWith(flex: value);

  ZorphyLens<ZfaResponsiveScaffoldNode, double?> get padding =>
      const ZorphyLens<ZfaResponsiveScaffoldNode, double?>(
        path: ZfaResponsiveScaffoldNode.paddingPointer,
        get: _getPadding,
        set: _setPadding,
      );

  static double? _getPadding(ZfaResponsiveScaffoldNode root) => root.padding;

  static ZfaResponsiveScaffoldNode _setPadding(
    ZfaResponsiveScaffoldNode root,
    double? value,
  ) => root.copyWith(padding: value);

  ZorphyLens<ZfaResponsiveScaffoldNode, String> get contractId =>
      const ZorphyLens<ZfaResponsiveScaffoldNode, String>(
        path: ZfaResponsiveScaffoldNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static String _getContractId(ZfaResponsiveScaffoldNode root) =>
      root.contractId;

  static ZfaResponsiveScaffoldNode _setContractId(
    ZfaResponsiveScaffoldNode root,
    String value,
  ) => root.copyWith(contractId: value);

  ZorphyLens<ZfaResponsiveScaffoldNode, String?> get visibleWhen =>
      const ZorphyLens<ZfaResponsiveScaffoldNode, String?>(
        path: ZfaResponsiveScaffoldNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static String? _getVisibleWhen(ZfaResponsiveScaffoldNode root) =>
      root.visibleWhen;

  static ZfaResponsiveScaffoldNode _setVisibleWhen(
    ZfaResponsiveScaffoldNode root,
    String? value,
  ) => root.copyWith(visibleWhen: value);

  ZorphyLens<ZfaResponsiveScaffoldNode, UiStyle?> get style =>
      const ZorphyLens<ZfaResponsiveScaffoldNode, UiStyle?>(
        path: ZfaResponsiveScaffoldNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static UiStyle? _getStyle(ZfaResponsiveScaffoldNode root) => root.style;

  static ZfaResponsiveScaffoldNode _setStyle(
    ZfaResponsiveScaffoldNode root,
    UiStyle? value,
  ) => root.copyWith(style: value);
}

/// Typed lenses over [ZfaTextNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ZfaTextNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ZfaTextNodeLenses {
  const ZfaTextNodeLenses();

  ZorphyLens<ZfaTextNode, String?> get text =>
      const ZorphyLens<ZfaTextNode, String?>(
        path: ZfaTextNode.textPointer,
        get: _getText,
        set: _setText,
      );

  static String? _getText(ZfaTextNode root) => root.text;

  static ZfaTextNode _setText(ZfaTextNode root, String? value) =>
      root.copyWith(text: value);

  ZorphyLens<ZfaTextNode, String?> get template =>
      const ZorphyLens<ZfaTextNode, String?>(
        path: ZfaTextNode.templatePointer,
        get: _getTemplate,
        set: _setTemplate,
      );

  static String? _getTemplate(ZfaTextNode root) => root.template;

  static ZfaTextNode _setTemplate(ZfaTextNode root, String? value) =>
      root.copyWith(template: value);

  ZorphyLens<ZfaTextNode, String?> get bind =>
      const ZorphyLens<ZfaTextNode, String?>(
        path: ZfaTextNode.bindPointer,
        get: _getBind,
        set: _setBind,
      );

  static String? _getBind(ZfaTextNode root) => root.bind;

  static ZfaTextNode _setBind(ZfaTextNode root, String? value) =>
      root.copyWith(bind: value);

  ZorphyLens<ZfaTextNode, String> get contractId =>
      const ZorphyLens<ZfaTextNode, String>(
        path: ZfaTextNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static String _getContractId(ZfaTextNode root) => root.contractId;

  static ZfaTextNode _setContractId(ZfaTextNode root, String value) =>
      root.copyWith(contractId: value);

  ZorphyLens<ZfaTextNode, String?> get visibleWhen =>
      const ZorphyLens<ZfaTextNode, String?>(
        path: ZfaTextNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static String? _getVisibleWhen(ZfaTextNode root) => root.visibleWhen;

  static ZfaTextNode _setVisibleWhen(ZfaTextNode root, String? value) =>
      root.copyWith(visibleWhen: value);

  ZorphyLens<ZfaTextNode, UiStyle?> get style =>
      const ZorphyLens<ZfaTextNode, UiStyle?>(
        path: ZfaTextNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static UiStyle? _getStyle(ZfaTextNode root) => root.style;

  static ZfaTextNode _setStyle(ZfaTextNode root, UiStyle? value) =>
      root.copyWith(style: value);
}

/// Typed lenses over [ZfaBadgeNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ZfaBadgeNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ZfaBadgeNodeLenses {
  const ZfaBadgeNodeLenses();

  ZorphyLens<ZfaBadgeNode, String?> get text =>
      const ZorphyLens<ZfaBadgeNode, String?>(
        path: ZfaBadgeNode.textPointer,
        get: _getText,
        set: _setText,
      );

  static String? _getText(ZfaBadgeNode root) => root.text;

  static ZfaBadgeNode _setText(ZfaBadgeNode root, String? value) =>
      root.copyWith(text: value);

  ZorphyLens<ZfaBadgeNode, String?> get variant =>
      const ZorphyLens<ZfaBadgeNode, String?>(
        path: ZfaBadgeNode.variantPointer,
        get: _getVariant,
        set: _setVariant,
      );

  static String? _getVariant(ZfaBadgeNode root) => root.variant;

  static ZfaBadgeNode _setVariant(ZfaBadgeNode root, String? value) =>
      root.copyWith(variant: value);

  ZorphyLens<ZfaBadgeNode, String?> get bind =>
      const ZorphyLens<ZfaBadgeNode, String?>(
        path: ZfaBadgeNode.bindPointer,
        get: _getBind,
        set: _setBind,
      );

  static String? _getBind(ZfaBadgeNode root) => root.bind;

  static ZfaBadgeNode _setBind(ZfaBadgeNode root, String? value) =>
      root.copyWith(bind: value);

  ZorphyLens<ZfaBadgeNode, String> get contractId =>
      const ZorphyLens<ZfaBadgeNode, String>(
        path: ZfaBadgeNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static String _getContractId(ZfaBadgeNode root) => root.contractId;

  static ZfaBadgeNode _setContractId(ZfaBadgeNode root, String value) =>
      root.copyWith(contractId: value);

  ZorphyLens<ZfaBadgeNode, String?> get visibleWhen =>
      const ZorphyLens<ZfaBadgeNode, String?>(
        path: ZfaBadgeNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static String? _getVisibleWhen(ZfaBadgeNode root) => root.visibleWhen;

  static ZfaBadgeNode _setVisibleWhen(ZfaBadgeNode root, String? value) =>
      root.copyWith(visibleWhen: value);

  ZorphyLens<ZfaBadgeNode, UiStyle?> get style =>
      const ZorphyLens<ZfaBadgeNode, UiStyle?>(
        path: ZfaBadgeNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static UiStyle? _getStyle(ZfaBadgeNode root) => root.style;

  static ZfaBadgeNode _setStyle(ZfaBadgeNode root, UiStyle? value) =>
      root.copyWith(style: value);
}

/// Typed lenses over [ZfaImageNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ZfaImageNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ZfaImageNodeLenses {
  const ZfaImageNodeLenses();

  ZorphyLens<ZfaImageNode, String?> get src =>
      const ZorphyLens<ZfaImageNode, String?>(
        path: ZfaImageNode.srcPointer,
        get: _getSrc,
        set: _setSrc,
      );

  static String? _getSrc(ZfaImageNode root) => root.src;

  static ZfaImageNode _setSrc(ZfaImageNode root, String? value) =>
      root.copyWith(src: value);

  ZorphyLens<ZfaImageNode, String?> get alt =>
      const ZorphyLens<ZfaImageNode, String?>(
        path: ZfaImageNode.altPointer,
        get: _getAlt,
        set: _setAlt,
      );

  static String? _getAlt(ZfaImageNode root) => root.alt;

  static ZfaImageNode _setAlt(ZfaImageNode root, String? value) =>
      root.copyWith(alt: value);

  ZorphyLens<ZfaImageNode, String?> get fit =>
      const ZorphyLens<ZfaImageNode, String?>(
        path: ZfaImageNode.fitPointer,
        get: _getFit,
        set: _setFit,
      );

  static String? _getFit(ZfaImageNode root) => root.fit;

  static ZfaImageNode _setFit(ZfaImageNode root, String? value) =>
      root.copyWith(fit: value);

  ZorphyLens<ZfaImageNode, double?> get width =>
      const ZorphyLens<ZfaImageNode, double?>(
        path: ZfaImageNode.widthPointer,
        get: _getWidth,
        set: _setWidth,
      );

  static double? _getWidth(ZfaImageNode root) => root.width;

  static ZfaImageNode _setWidth(ZfaImageNode root, double? value) =>
      root.copyWith(width: value);

  ZorphyLens<ZfaImageNode, double?> get height =>
      const ZorphyLens<ZfaImageNode, double?>(
        path: ZfaImageNode.heightPointer,
        get: _getHeight,
        set: _setHeight,
      );

  static double? _getHeight(ZfaImageNode root) => root.height;

  static ZfaImageNode _setHeight(ZfaImageNode root, double? value) =>
      root.copyWith(height: value);

  ZorphyLens<ZfaImageNode, double?> get size =>
      const ZorphyLens<ZfaImageNode, double?>(
        path: ZfaImageNode.sizePointer,
        get: _getSize,
        set: _setSize,
      );

  static double? _getSize(ZfaImageNode root) => root.size;

  static ZfaImageNode _setSize(ZfaImageNode root, double? value) =>
      root.copyWith(size: value);

  ZorphyLens<ZfaImageNode, String?> get bind =>
      const ZorphyLens<ZfaImageNode, String?>(
        path: ZfaImageNode.bindPointer,
        get: _getBind,
        set: _setBind,
      );

  static String? _getBind(ZfaImageNode root) => root.bind;

  static ZfaImageNode _setBind(ZfaImageNode root, String? value) =>
      root.copyWith(bind: value);

  ZorphyLens<ZfaImageNode, String> get contractId =>
      const ZorphyLens<ZfaImageNode, String>(
        path: ZfaImageNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static String _getContractId(ZfaImageNode root) => root.contractId;

  static ZfaImageNode _setContractId(ZfaImageNode root, String value) =>
      root.copyWith(contractId: value);

  ZorphyLens<ZfaImageNode, String?> get visibleWhen =>
      const ZorphyLens<ZfaImageNode, String?>(
        path: ZfaImageNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static String? _getVisibleWhen(ZfaImageNode root) => root.visibleWhen;

  static ZfaImageNode _setVisibleWhen(ZfaImageNode root, String? value) =>
      root.copyWith(visibleWhen: value);

  ZorphyLens<ZfaImageNode, UiStyle?> get style =>
      const ZorphyLens<ZfaImageNode, UiStyle?>(
        path: ZfaImageNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static UiStyle? _getStyle(ZfaImageNode root) => root.style;

  static ZfaImageNode _setStyle(ZfaImageNode root, UiStyle? value) =>
      root.copyWith(style: value);
}

/// Typed lenses over [ZfaPriceTagNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ZfaPriceTagNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ZfaPriceTagNodeLenses {
  const ZfaPriceTagNodeLenses();

  ZorphyLens<ZfaPriceTagNode, double?> get price =>
      const ZorphyLens<ZfaPriceTagNode, double?>(
        path: ZfaPriceTagNode.pricePointer,
        get: _getPrice,
        set: _setPrice,
      );

  static double? _getPrice(ZfaPriceTagNode root) => root.price;

  static ZfaPriceTagNode _setPrice(ZfaPriceTagNode root, double? value) =>
      root.copyWith(price: value);

  ZorphyLens<ZfaPriceTagNode, double?> get compareAtPrice =>
      const ZorphyLens<ZfaPriceTagNode, double?>(
        path: ZfaPriceTagNode.compareAtPricePointer,
        get: _getCompareAtPrice,
        set: _setCompareAtPrice,
      );

  static double? _getCompareAtPrice(ZfaPriceTagNode root) =>
      root.compareAtPrice;

  static ZfaPriceTagNode _setCompareAtPrice(
    ZfaPriceTagNode root,
    double? value,
  ) => root.copyWith(compareAtPrice: value);

  ZorphyLens<ZfaPriceTagNode, String?> get currency =>
      const ZorphyLens<ZfaPriceTagNode, String?>(
        path: ZfaPriceTagNode.currencyPointer,
        get: _getCurrency,
        set: _setCurrency,
      );

  static String? _getCurrency(ZfaPriceTagNode root) => root.currency;

  static ZfaPriceTagNode _setCurrency(ZfaPriceTagNode root, String? value) =>
      root.copyWith(currency: value);

  ZorphyLens<ZfaPriceTagNode, String?> get compareAtBind =>
      const ZorphyLens<ZfaPriceTagNode, String?>(
        path: ZfaPriceTagNode.compareAtBindPointer,
        get: _getCompareAtBind,
        set: _setCompareAtBind,
      );

  static String? _getCompareAtBind(ZfaPriceTagNode root) => root.compareAtBind;

  static ZfaPriceTagNode _setCompareAtBind(
    ZfaPriceTagNode root,
    String? value,
  ) => root.copyWith(compareAtBind: value);

  ZorphyLens<ZfaPriceTagNode, String?> get bind =>
      const ZorphyLens<ZfaPriceTagNode, String?>(
        path: ZfaPriceTagNode.bindPointer,
        get: _getBind,
        set: _setBind,
      );

  static String? _getBind(ZfaPriceTagNode root) => root.bind;

  static ZfaPriceTagNode _setBind(ZfaPriceTagNode root, String? value) =>
      root.copyWith(bind: value);

  ZorphyLens<ZfaPriceTagNode, String> get contractId =>
      const ZorphyLens<ZfaPriceTagNode, String>(
        path: ZfaPriceTagNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static String _getContractId(ZfaPriceTagNode root) => root.contractId;

  static ZfaPriceTagNode _setContractId(ZfaPriceTagNode root, String value) =>
      root.copyWith(contractId: value);

  ZorphyLens<ZfaPriceTagNode, String?> get visibleWhen =>
      const ZorphyLens<ZfaPriceTagNode, String?>(
        path: ZfaPriceTagNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static String? _getVisibleWhen(ZfaPriceTagNode root) => root.visibleWhen;

  static ZfaPriceTagNode _setVisibleWhen(ZfaPriceTagNode root, String? value) =>
      root.copyWith(visibleWhen: value);

  ZorphyLens<ZfaPriceTagNode, UiStyle?> get style =>
      const ZorphyLens<ZfaPriceTagNode, UiStyle?>(
        path: ZfaPriceTagNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static UiStyle? _getStyle(ZfaPriceTagNode root) => root.style;

  static ZfaPriceTagNode _setStyle(ZfaPriceTagNode root, UiStyle? value) =>
      root.copyWith(style: value);
}

/// Typed lenses over [ZfaIconNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ZfaIconNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ZfaIconNodeLenses {
  const ZfaIconNodeLenses();

  ZorphyLens<ZfaIconNode, String?> get icon =>
      const ZorphyLens<ZfaIconNode, String?>(
        path: ZfaIconNode.iconPointer,
        get: _getIcon,
        set: _setIcon,
      );

  static String? _getIcon(ZfaIconNode root) => root.icon;

  static ZfaIconNode _setIcon(ZfaIconNode root, String? value) =>
      root.copyWith(icon: value);

  ZorphyLens<ZfaIconNode, String?> get text =>
      const ZorphyLens<ZfaIconNode, String?>(
        path: ZfaIconNode.textPointer,
        get: _getText,
        set: _setText,
      );

  static String? _getText(ZfaIconNode root) => root.text;

  static ZfaIconNode _setText(ZfaIconNode root, String? value) =>
      root.copyWith(text: value);

  ZorphyLens<ZfaIconNode, String?> get variant =>
      const ZorphyLens<ZfaIconNode, String?>(
        path: ZfaIconNode.variantPointer,
        get: _getVariant,
        set: _setVariant,
      );

  static String? _getVariant(ZfaIconNode root) => root.variant;

  static ZfaIconNode _setVariant(ZfaIconNode root, String? value) =>
      root.copyWith(variant: value);

  ZorphyLens<ZfaIconNode, double?> get size =>
      const ZorphyLens<ZfaIconNode, double?>(
        path: ZfaIconNode.sizePointer,
        get: _getSize,
        set: _setSize,
      );

  static double? _getSize(ZfaIconNode root) => root.size;

  static ZfaIconNode _setSize(ZfaIconNode root, double? value) =>
      root.copyWith(size: value);

  ZorphyLens<ZfaIconNode, String?> get alt =>
      const ZorphyLens<ZfaIconNode, String?>(
        path: ZfaIconNode.altPointer,
        get: _getAlt,
        set: _setAlt,
      );

  static String? _getAlt(ZfaIconNode root) => root.alt;

  static ZfaIconNode _setAlt(ZfaIconNode root, String? value) =>
      root.copyWith(alt: value);

  ZorphyLens<ZfaIconNode, String?> get bind =>
      const ZorphyLens<ZfaIconNode, String?>(
        path: ZfaIconNode.bindPointer,
        get: _getBind,
        set: _setBind,
      );

  static String? _getBind(ZfaIconNode root) => root.bind;

  static ZfaIconNode _setBind(ZfaIconNode root, String? value) =>
      root.copyWith(bind: value);

  ZorphyLens<ZfaIconNode, String> get contractId =>
      const ZorphyLens<ZfaIconNode, String>(
        path: ZfaIconNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static String _getContractId(ZfaIconNode root) => root.contractId;

  static ZfaIconNode _setContractId(ZfaIconNode root, String value) =>
      root.copyWith(contractId: value);

  ZorphyLens<ZfaIconNode, String?> get visibleWhen =>
      const ZorphyLens<ZfaIconNode, String?>(
        path: ZfaIconNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static String? _getVisibleWhen(ZfaIconNode root) => root.visibleWhen;

  static ZfaIconNode _setVisibleWhen(ZfaIconNode root, String? value) =>
      root.copyWith(visibleWhen: value);

  ZorphyLens<ZfaIconNode, UiStyle?> get style =>
      const ZorphyLens<ZfaIconNode, UiStyle?>(
        path: ZfaIconNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static UiStyle? _getStyle(ZfaIconNode root) => root.style;

  static ZfaIconNode _setStyle(ZfaIconNode root, UiStyle? value) =>
      root.copyWith(style: value);
}

/// Typed lenses over [ZfaProgressNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ZfaProgressNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ZfaProgressNodeLenses {
  const ZfaProgressNodeLenses();

  ZorphyLens<ZfaProgressNode, double?> get value =>
      const ZorphyLens<ZfaProgressNode, double?>(
        path: ZfaProgressNode.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static double? _getValue(ZfaProgressNode root) => root.value;

  static ZfaProgressNode _setValue(ZfaProgressNode root, double? value) =>
      root.copyWith(value: value);

  ZorphyLens<ZfaProgressNode, bool?> get indeterminate =>
      const ZorphyLens<ZfaProgressNode, bool?>(
        path: ZfaProgressNode.indeterminatePointer,
        get: _getIndeterminate,
        set: _setIndeterminate,
      );

  static bool? _getIndeterminate(ZfaProgressNode root) => root.indeterminate;

  static ZfaProgressNode _setIndeterminate(ZfaProgressNode root, bool? value) =>
      root.copyWith(indeterminate: value);

  ZorphyLens<ZfaProgressNode, String?> get alt =>
      const ZorphyLens<ZfaProgressNode, String?>(
        path: ZfaProgressNode.altPointer,
        get: _getAlt,
        set: _setAlt,
      );

  static String? _getAlt(ZfaProgressNode root) => root.alt;

  static ZfaProgressNode _setAlt(ZfaProgressNode root, String? value) =>
      root.copyWith(alt: value);

  ZorphyLens<ZfaProgressNode, String?> get bind =>
      const ZorphyLens<ZfaProgressNode, String?>(
        path: ZfaProgressNode.bindPointer,
        get: _getBind,
        set: _setBind,
      );

  static String? _getBind(ZfaProgressNode root) => root.bind;

  static ZfaProgressNode _setBind(ZfaProgressNode root, String? value) =>
      root.copyWith(bind: value);

  ZorphyLens<ZfaProgressNode, String> get contractId =>
      const ZorphyLens<ZfaProgressNode, String>(
        path: ZfaProgressNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static String _getContractId(ZfaProgressNode root) => root.contractId;

  static ZfaProgressNode _setContractId(ZfaProgressNode root, String value) =>
      root.copyWith(contractId: value);

  ZorphyLens<ZfaProgressNode, String?> get visibleWhen =>
      const ZorphyLens<ZfaProgressNode, String?>(
        path: ZfaProgressNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static String? _getVisibleWhen(ZfaProgressNode root) => root.visibleWhen;

  static ZfaProgressNode _setVisibleWhen(ZfaProgressNode root, String? value) =>
      root.copyWith(visibleWhen: value);

  ZorphyLens<ZfaProgressNode, UiStyle?> get style =>
      const ZorphyLens<ZfaProgressNode, UiStyle?>(
        path: ZfaProgressNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static UiStyle? _getStyle(ZfaProgressNode root) => root.style;

  static ZfaProgressNode _setStyle(ZfaProgressNode root, UiStyle? value) =>
      root.copyWith(style: value);
}

/// Typed lenses over [InteractiveUiNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `InteractiveUiNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class InteractiveUiNodeLenses {
  const InteractiveUiNodeLenses();

  ZorphyLens<InteractiveUiNode, bool> get enabled =>
      const ZorphyLens<InteractiveUiNode, bool>(
        path: InteractiveUiNode.enabledPointer,
        get: _getEnabled,
        set: _setEnabled,
      );

  static bool _getEnabled(InteractiveUiNode root) => root.enabled;

  static InteractiveUiNode _setEnabled(InteractiveUiNode root, bool value) =>
      root.copyWith(enabled: value);

  ZorphyLens<InteractiveUiNode, String?> get enabledWhen =>
      const ZorphyLens<InteractiveUiNode, String?>(
        path: InteractiveUiNode.enabledWhenPointer,
        get: _getEnabledWhen,
        set: _setEnabledWhen,
      );

  static String? _getEnabledWhen(InteractiveUiNode root) => root.enabledWhen;

  static InteractiveUiNode _setEnabledWhen(
    InteractiveUiNode root,
    String? value,
  ) => root.copyWith(enabledWhen: value);

  ZorphyLens<InteractiveUiNode, String?> get interactiveType =>
      const ZorphyLens<InteractiveUiNode, String?>(
        path: InteractiveUiNode.interactiveTypePointer,
        get: _getInteractiveType,
        set: _setInteractiveType,
      );

  static String? _getInteractiveType(InteractiveUiNode root) =>
      root.interactiveType;

  static InteractiveUiNode _setInteractiveType(
    InteractiveUiNode root,
    String? value,
  ) => root.copyWith(interactiveType: value);

  ZorphyLens<InteractiveUiNode, String?> get label =>
      const ZorphyLens<InteractiveUiNode, String?>(
        path: InteractiveUiNode.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static String? _getLabel(InteractiveUiNode root) => root.label;

  static InteractiveUiNode _setLabel(InteractiveUiNode root, String? value) =>
      root.copyWith(label: value);

  ZorphyLens<InteractiveUiNode, String?> get bind =>
      const ZorphyLens<InteractiveUiNode, String?>(
        path: InteractiveUiNode.bindPointer,
        get: _getBind,
        set: _setBind,
      );

  static String? _getBind(InteractiveUiNode root) => root.bind;

  static InteractiveUiNode _setBind(InteractiveUiNode root, String? value) =>
      root.copyWith(bind: value);

  ZorphyLens<InteractiveUiNode, String?> get valueType =>
      const ZorphyLens<InteractiveUiNode, String?>(
        path: InteractiveUiNode.valueTypePointer,
        get: _getValueType,
        set: _setValueType,
      );

  static String? _getValueType(InteractiveUiNode root) => root.valueType;

  static InteractiveUiNode _setValueType(
    InteractiveUiNode root,
    String? value,
  ) => root.copyWith(valueType: value);

  ZorphyLens<InteractiveUiNode, String?> get variant =>
      const ZorphyLens<InteractiveUiNode, String?>(
        path: InteractiveUiNode.variantPointer,
        get: _getVariant,
        set: _setVariant,
      );

  static String? _getVariant(InteractiveUiNode root) => root.variant;

  static InteractiveUiNode _setVariant(InteractiveUiNode root, String? value) =>
      root.copyWith(variant: value);

  ZorphyLens<InteractiveUiNode, String?> get placeholder =>
      const ZorphyLens<InteractiveUiNode, String?>(
        path: InteractiveUiNode.placeholderPointer,
        get: _getPlaceholder,
        set: _setPlaceholder,
      );

  static String? _getPlaceholder(InteractiveUiNode root) => root.placeholder;

  static InteractiveUiNode _setPlaceholder(
    InteractiveUiNode root,
    String? value,
  ) => root.copyWith(placeholder: value);

  ZorphyLens<InteractiveUiNode, String?> get helperText =>
      const ZorphyLens<InteractiveUiNode, String?>(
        path: InteractiveUiNode.helperTextPointer,
        get: _getHelperText,
        set: _setHelperText,
      );

  static String? _getHelperText(InteractiveUiNode root) => root.helperText;

  static InteractiveUiNode _setHelperText(
    InteractiveUiNode root,
    String? value,
  ) => root.copyWith(helperText: value);

  ZorphyLens<InteractiveUiNode, List<String>?> get options =>
      const ZorphyLens<InteractiveUiNode, List<String>?>(
        path: InteractiveUiNode.optionsPointer,
        get: _getOptions,
        set: _setOptions,
      );

  static List<String>? _getOptions(InteractiveUiNode root) => root.options;

  static InteractiveUiNode _setOptions(
    InteractiveUiNode root,
    List<String>? value,
  ) => root.copyWith(options: value);

  ZorphyLens<InteractiveUiNode, double?> get min =>
      const ZorphyLens<InteractiveUiNode, double?>(
        path: InteractiveUiNode.minPointer,
        get: _getMin,
        set: _setMin,
      );

  static double? _getMin(InteractiveUiNode root) => root.min;

  static InteractiveUiNode _setMin(InteractiveUiNode root, double? value) =>
      root.copyWith(min: value);

  ZorphyLens<InteractiveUiNode, double?> get max =>
      const ZorphyLens<InteractiveUiNode, double?>(
        path: InteractiveUiNode.maxPointer,
        get: _getMax,
        set: _setMax,
      );

  static double? _getMax(InteractiveUiNode root) => root.max;

  static InteractiveUiNode _setMax(InteractiveUiNode root, double? value) =>
      root.copyWith(max: value);

  ZorphyLens<InteractiveUiNode, double?> get step =>
      const ZorphyLens<InteractiveUiNode, double?>(
        path: InteractiveUiNode.stepPointer,
        get: _getStep,
        set: _setStep,
      );

  static double? _getStep(InteractiveUiNode root) => root.step;

  static InteractiveUiNode _setStep(InteractiveUiNode root, double? value) =>
      root.copyWith(step: value);

  ZorphyLens<InteractiveUiNode, Map<String, Object?>?> get onTapIntent =>
      const ZorphyLens<InteractiveUiNode, Map<String, Object?>?>(
        path: InteractiveUiNode.onTapIntentPointer,
        get: _getOnTapIntent,
        set: _setOnTapIntent,
      );

  static Map<String, Object?>? _getOnTapIntent(InteractiveUiNode root) =>
      root.onTapIntent;

  static InteractiveUiNode _setOnTapIntent(
    InteractiveUiNode root,
    Map<String, Object?>? value,
  ) => root.copyWith(onTapIntent: value);

  ZorphyLens<InteractiveUiNode, Map<String, Object?>?> get onSubmittedIntent =>
      const ZorphyLens<InteractiveUiNode, Map<String, Object?>?>(
        path: InteractiveUiNode.onSubmittedIntentPointer,
        get: _getOnSubmittedIntent,
        set: _setOnSubmittedIntent,
      );

  static Map<String, Object?>? _getOnSubmittedIntent(InteractiveUiNode root) =>
      root.onSubmittedIntent;

  static InteractiveUiNode _setOnSubmittedIntent(
    InteractiveUiNode root,
    Map<String, Object?>? value,
  ) => root.copyWith(onSubmittedIntent: value);

  ZorphyLens<InteractiveUiNode, String> get contractId =>
      const ZorphyLens<InteractiveUiNode, String>(
        path: InteractiveUiNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static String _getContractId(InteractiveUiNode root) => root.contractId;

  static InteractiveUiNode _setContractId(
    InteractiveUiNode root,
    String value,
  ) => root.copyWith(contractId: value);

  ZorphyLens<InteractiveUiNode, String?> get visibleWhen =>
      const ZorphyLens<InteractiveUiNode, String?>(
        path: InteractiveUiNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static String? _getVisibleWhen(InteractiveUiNode root) => root.visibleWhen;

  static InteractiveUiNode _setVisibleWhen(
    InteractiveUiNode root,
    String? value,
  ) => root.copyWith(visibleWhen: value);

  ZorphyLens<InteractiveUiNode, UiStyle?> get style =>
      const ZorphyLens<InteractiveUiNode, UiStyle?>(
        path: InteractiveUiNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static UiStyle? _getStyle(InteractiveUiNode root) => root.style;

  static InteractiveUiNode _setStyle(InteractiveUiNode root, UiStyle? value) =>
      root.copyWith(style: value);
}

/// Typed lenses over [CollectionUiNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CollectionUiNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CollectionUiNodeLenses {
  const CollectionUiNodeLenses();

  ZorphyLens<CollectionUiNode, List<UiNode>> get items =>
      const ZorphyLens<CollectionUiNode, List<UiNode>>(
        path: CollectionUiNode.itemsPointer,
        get: _getItems,
        set: _setItems,
      );

  static List<UiNode> _getItems(CollectionUiNode root) => root.items;

  static CollectionUiNode _setItems(
    CollectionUiNode root,
    List<UiNode> value,
  ) => root.copyWith(items: value);

  ZorphyLens<CollectionUiNode, String?> get collectionType =>
      const ZorphyLens<CollectionUiNode, String?>(
        path: CollectionUiNode.collectionTypePointer,
        get: _getCollectionType,
        set: _setCollectionType,
      );

  static String? _getCollectionType(CollectionUiNode root) =>
      root.collectionType;

  static CollectionUiNode _setCollectionType(
    CollectionUiNode root,
    String? value,
  ) => root.copyWith(collectionType: value);

  ZorphyLens<CollectionUiNode, String?> get bind =>
      const ZorphyLens<CollectionUiNode, String?>(
        path: CollectionUiNode.bindPointer,
        get: _getBind,
        set: _setBind,
      );

  static String? _getBind(CollectionUiNode root) => root.bind;

  static CollectionUiNode _setBind(CollectionUiNode root, String? value) =>
      root.copyWith(bind: value);

  ZorphyLens<CollectionUiNode, String?> get entityType =>
      const ZorphyLens<CollectionUiNode, String?>(
        path: CollectionUiNode.entityTypePointer,
        get: _getEntityType,
        set: _setEntityType,
      );

  static String? _getEntityType(CollectionUiNode root) => root.entityType;

  static CollectionUiNode _setEntityType(
    CollectionUiNode root,
    String? value,
  ) => root.copyWith(entityType: value);

  ZorphyLens<CollectionUiNode, UiNode?> get itemTemplate =>
      const ZorphyLens<CollectionUiNode, UiNode?>(
        path: CollectionUiNode.itemTemplatePointer,
        get: _getItemTemplate,
        set: _setItemTemplate,
      );

  static UiNode? _getItemTemplate(CollectionUiNode root) => root.itemTemplate;

  static CollectionUiNode _setItemTemplate(
    CollectionUiNode root,
    UiNode? value,
  ) => root.copyWith(itemTemplate: value);

  ZorphyLens<CollectionUiNode, List<String>?> get columns =>
      const ZorphyLens<CollectionUiNode, List<String>?>(
        path: CollectionUiNode.columnsPointer,
        get: _getColumns,
        set: _setColumns,
      );

  static List<String>? _getColumns(CollectionUiNode root) => root.columns;

  static CollectionUiNode _setColumns(
    CollectionUiNode root,
    List<String>? value,
  ) => root.copyWith(columns: value);

  ZorphyLens<CollectionUiNode, Map<String, Object?>?> get sortIntent =>
      const ZorphyLens<CollectionUiNode, Map<String, Object?>?>(
        path: CollectionUiNode.sortIntentPointer,
        get: _getSortIntent,
        set: _setSortIntent,
      );

  static Map<String, Object?>? _getSortIntent(CollectionUiNode root) =>
      root.sortIntent;

  static CollectionUiNode _setSortIntent(
    CollectionUiNode root,
    Map<String, Object?>? value,
  ) => root.copyWith(sortIntent: value);

  ZorphyLens<CollectionUiNode, Map<String, Object?>?> get onRowTapIntent =>
      const ZorphyLens<CollectionUiNode, Map<String, Object?>?>(
        path: CollectionUiNode.onRowTapIntentPointer,
        get: _getOnRowTapIntent,
        set: _setOnRowTapIntent,
      );

  static Map<String, Object?>? _getOnRowTapIntent(CollectionUiNode root) =>
      root.onRowTapIntent;

  static CollectionUiNode _setOnRowTapIntent(
    CollectionUiNode root,
    Map<String, Object?>? value,
  ) => root.copyWith(onRowTapIntent: value);

  ZorphyLens<CollectionUiNode, String> get contractId =>
      const ZorphyLens<CollectionUiNode, String>(
        path: CollectionUiNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static String _getContractId(CollectionUiNode root) => root.contractId;

  static CollectionUiNode _setContractId(CollectionUiNode root, String value) =>
      root.copyWith(contractId: value);

  ZorphyLens<CollectionUiNode, String?> get visibleWhen =>
      const ZorphyLens<CollectionUiNode, String?>(
        path: CollectionUiNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static String? _getVisibleWhen(CollectionUiNode root) => root.visibleWhen;

  static CollectionUiNode _setVisibleWhen(
    CollectionUiNode root,
    String? value,
  ) => root.copyWith(visibleWhen: value);

  ZorphyLens<CollectionUiNode, UiStyle?> get style =>
      const ZorphyLens<CollectionUiNode, UiStyle?>(
        path: CollectionUiNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static UiStyle? _getStyle(CollectionUiNode root) => root.style;

  static CollectionUiNode _setStyle(CollectionUiNode root, UiStyle? value) =>
      root.copyWith(style: value);
}

/// Typed lenses over [SlotUiNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SlotUiNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SlotUiNodeLenses {
  const SlotUiNodeLenses();

  ZorphyLens<SlotUiNode, String> get slotName =>
      const ZorphyLens<SlotUiNode, String>(
        path: SlotUiNode.slotNamePointer,
        get: _getSlotName,
        set: _setSlotName,
      );

  static String _getSlotName(SlotUiNode root) => root.slotName;

  static SlotUiNode _setSlotName(SlotUiNode root, String value) =>
      root.copyWith(slotName: value);

  ZorphyLens<SlotUiNode, Map<String, Object?>?> get slotParams =>
      const ZorphyLens<SlotUiNode, Map<String, Object?>?>(
        path: SlotUiNode.slotParamsPointer,
        get: _getSlotParams,
        set: _setSlotParams,
      );

  static Map<String, Object?>? _getSlotParams(SlotUiNode root) =>
      root.slotParams;

  static SlotUiNode _setSlotParams(
    SlotUiNode root,
    Map<String, Object?>? value,
  ) => root.copyWith(slotParams: value);

  ZorphyLens<SlotUiNode, String> get contractId =>
      const ZorphyLens<SlotUiNode, String>(
        path: SlotUiNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static String _getContractId(SlotUiNode root) => root.contractId;

  static SlotUiNode _setContractId(SlotUiNode root, String value) =>
      root.copyWith(contractId: value);

  ZorphyLens<SlotUiNode, String?> get visibleWhen =>
      const ZorphyLens<SlotUiNode, String?>(
        path: SlotUiNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static String? _getVisibleWhen(SlotUiNode root) => root.visibleWhen;

  static SlotUiNode _setVisibleWhen(SlotUiNode root, String? value) =>
      root.copyWith(visibleWhen: value);

  ZorphyLens<SlotUiNode, UiStyle?> get style =>
      const ZorphyLens<SlotUiNode, UiStyle?>(
        path: SlotUiNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static UiStyle? _getStyle(SlotUiNode root) => root.style;

  static SlotUiNode _setStyle(SlotUiNode root, UiStyle? value) =>
      root.copyWith(style: value);
}

/// Typed lenses over [AsyncBoundaryUiNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `AsyncBoundaryUiNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class AsyncBoundaryUiNodeLenses {
  const AsyncBoundaryUiNodeLenses();

  ZorphyLens<AsyncBoundaryUiNode, String> get bind =>
      const ZorphyLens<AsyncBoundaryUiNode, String>(
        path: AsyncBoundaryUiNode.bindPointer,
        get: _getBind,
        set: _setBind,
      );

  static String _getBind(AsyncBoundaryUiNode root) => root.bind;

  static AsyncBoundaryUiNode _setBind(AsyncBoundaryUiNode root, String value) =>
      root.copyWith(bind: value);

  ZorphyLens<AsyncBoundaryUiNode, UiNode?> get loadingNode =>
      const ZorphyLens<AsyncBoundaryUiNode, UiNode?>(
        path: AsyncBoundaryUiNode.loadingNodePointer,
        get: _getLoadingNode,
        set: _setLoadingNode,
      );

  static UiNode? _getLoadingNode(AsyncBoundaryUiNode root) => root.loadingNode;

  static AsyncBoundaryUiNode _setLoadingNode(
    AsyncBoundaryUiNode root,
    UiNode? value,
  ) => root.copyWith(loadingNode: value);

  ZorphyLens<AsyncBoundaryUiNode, UiNode?> get errorNode =>
      const ZorphyLens<AsyncBoundaryUiNode, UiNode?>(
        path: AsyncBoundaryUiNode.errorNodePointer,
        get: _getErrorNode,
        set: _setErrorNode,
      );

  static UiNode? _getErrorNode(AsyncBoundaryUiNode root) => root.errorNode;

  static AsyncBoundaryUiNode _setErrorNode(
    AsyncBoundaryUiNode root,
    UiNode? value,
  ) => root.copyWith(errorNode: value);

  ZorphyLens<AsyncBoundaryUiNode, UiNode?> get contentNode =>
      const ZorphyLens<AsyncBoundaryUiNode, UiNode?>(
        path: AsyncBoundaryUiNode.contentNodePointer,
        get: _getContentNode,
        set: _setContentNode,
      );

  static UiNode? _getContentNode(AsyncBoundaryUiNode root) => root.contentNode;

  static AsyncBoundaryUiNode _setContentNode(
    AsyncBoundaryUiNode root,
    UiNode? value,
  ) => root.copyWith(contentNode: value);

  ZorphyLens<AsyncBoundaryUiNode, Map<String, Object?>?> get retryIntent =>
      const ZorphyLens<AsyncBoundaryUiNode, Map<String, Object?>?>(
        path: AsyncBoundaryUiNode.retryIntentPointer,
        get: _getRetryIntent,
        set: _setRetryIntent,
      );

  static Map<String, Object?>? _getRetryIntent(AsyncBoundaryUiNode root) =>
      root.retryIntent;

  static AsyncBoundaryUiNode _setRetryIntent(
    AsyncBoundaryUiNode root,
    Map<String, Object?>? value,
  ) => root.copyWith(retryIntent: value);

  ZorphyLens<AsyncBoundaryUiNode, String> get contractId =>
      const ZorphyLens<AsyncBoundaryUiNode, String>(
        path: AsyncBoundaryUiNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static String _getContractId(AsyncBoundaryUiNode root) => root.contractId;

  static AsyncBoundaryUiNode _setContractId(
    AsyncBoundaryUiNode root,
    String value,
  ) => root.copyWith(contractId: value);

  ZorphyLens<AsyncBoundaryUiNode, String?> get visibleWhen =>
      const ZorphyLens<AsyncBoundaryUiNode, String?>(
        path: AsyncBoundaryUiNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static String? _getVisibleWhen(AsyncBoundaryUiNode root) => root.visibleWhen;

  static AsyncBoundaryUiNode _setVisibleWhen(
    AsyncBoundaryUiNode root,
    String? value,
  ) => root.copyWith(visibleWhen: value);

  ZorphyLens<AsyncBoundaryUiNode, UiStyle?> get style =>
      const ZorphyLens<AsyncBoundaryUiNode, UiStyle?>(
        path: AsyncBoundaryUiNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static UiStyle? _getStyle(AsyncBoundaryUiNode root) => root.style;

  static AsyncBoundaryUiNode _setStyle(
    AsyncBoundaryUiNode root,
    UiStyle? value,
  ) => root.copyWith(style: value);
}

/// Typed field descriptors over [ZfaColumnNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ZfaColumnNodeFields.all`.
abstract final class ZfaColumnNodeFields {
  static const ZorphyField<ZfaColumnNode, String?> mainAxisAlignment =
      ZorphyField<ZfaColumnNode, String?>(
        name: 'mainAxisAlignment',
        jsonKey: 'mainAxisAlignment',
        pointer: ZfaColumnNode.mainAxisAlignmentPointer,
        get: _getMainAxisAlignment,
        set: _setMainAxisAlignment,
      );

  static const ZorphyField<ZfaColumnNode, String?> crossAxisAlignment =
      ZorphyField<ZfaColumnNode, String?>(
        name: 'crossAxisAlignment',
        jsonKey: 'crossAxisAlignment',
        pointer: ZfaColumnNode.crossAxisAlignmentPointer,
        get: _getCrossAxisAlignment,
        set: _setCrossAxisAlignment,
      );

  static const ZorphyField<ZfaColumnNode, List<UiNode>> children =
      ZorphyField<ZfaColumnNode, List<UiNode>>(
        name: 'children',
        jsonKey: 'children',
        pointer: ZfaColumnNode.childrenPointer,
        get: _getChildren,
        set: _setChildren,
      );

  static const ZorphyField<ZfaColumnNode, double?> gap =
      ZorphyField<ZfaColumnNode, double?>(
        name: 'gap',
        jsonKey: 'gap',
        pointer: ZfaColumnNode.gapPointer,
        get: _getGap,
        set: _setGap,
      );

  static const ZorphyField<ZfaColumnNode, int?> flex =
      ZorphyField<ZfaColumnNode, int?>(
        name: 'flex',
        jsonKey: 'flex',
        pointer: ZfaColumnNode.flexPointer,
        get: _getFlex,
        set: _setFlex,
      );

  static const ZorphyField<ZfaColumnNode, double?> padding =
      ZorphyField<ZfaColumnNode, double?>(
        name: 'padding',
        jsonKey: 'padding',
        pointer: ZfaColumnNode.paddingPointer,
        get: _getPadding,
        set: _setPadding,
      );

  static const ZorphyField<ZfaColumnNode, String> contractId =
      ZorphyField<ZfaColumnNode, String>(
        name: 'contractId',
        jsonKey: 'contractId',
        pointer: ZfaColumnNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static const ZorphyField<ZfaColumnNode, String?> visibleWhen =
      ZorphyField<ZfaColumnNode, String?>(
        name: 'visibleWhen',
        jsonKey: 'visibleWhen',
        pointer: ZfaColumnNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static const ZorphyField<ZfaColumnNode, UiStyle?> style =
      ZorphyField<ZfaColumnNode, UiStyle?>(
        name: 'style',
        jsonKey: 'style',
        pointer: ZfaColumnNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static final List<ZorphyField<ZfaColumnNode, Object?>> all =
      List.unmodifiable([
        mainAxisAlignment.asObject,
        crossAxisAlignment.asObject,
        children.asObject,
        gap.asObject,
        flex.asObject,
        padding.asObject,
        contractId.asObject,
        visibleWhen.asObject,
        style.asObject,
      ]);

  static String? _getMainAxisAlignment(ZfaColumnNode root) =>
      root.mainAxisAlignment;

  static ZfaColumnNode _setMainAxisAlignment(
    ZfaColumnNode root,
    String? value,
  ) => root.copyWith(mainAxisAlignment: value);

  static String? _getCrossAxisAlignment(ZfaColumnNode root) =>
      root.crossAxisAlignment;

  static ZfaColumnNode _setCrossAxisAlignment(
    ZfaColumnNode root,
    String? value,
  ) => root.copyWith(crossAxisAlignment: value);

  static List<UiNode> _getChildren(ZfaColumnNode root) => root.children;

  static ZfaColumnNode _setChildren(ZfaColumnNode root, List<UiNode> value) =>
      root.copyWith(children: value);

  static double? _getGap(ZfaColumnNode root) => root.gap;

  static ZfaColumnNode _setGap(ZfaColumnNode root, double? value) =>
      root.copyWith(gap: value);

  static int? _getFlex(ZfaColumnNode root) => root.flex;

  static ZfaColumnNode _setFlex(ZfaColumnNode root, int? value) =>
      root.copyWith(flex: value);

  static double? _getPadding(ZfaColumnNode root) => root.padding;

  static ZfaColumnNode _setPadding(ZfaColumnNode root, double? value) =>
      root.copyWith(padding: value);

  static String _getContractId(ZfaColumnNode root) => root.contractId;

  static ZfaColumnNode _setContractId(ZfaColumnNode root, String value) =>
      root.copyWith(contractId: value);

  static String? _getVisibleWhen(ZfaColumnNode root) => root.visibleWhen;

  static ZfaColumnNode _setVisibleWhen(ZfaColumnNode root, String? value) =>
      root.copyWith(visibleWhen: value);

  static UiStyle? _getStyle(ZfaColumnNode root) => root.style;

  static ZfaColumnNode _setStyle(ZfaColumnNode root, UiStyle? value) =>
      root.copyWith(style: value);
}

/// Typed field descriptors over [ZfaRowNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ZfaRowNodeFields.all`.
abstract final class ZfaRowNodeFields {
  static const ZorphyField<ZfaRowNode, String?> mainAxisAlignment =
      ZorphyField<ZfaRowNode, String?>(
        name: 'mainAxisAlignment',
        jsonKey: 'mainAxisAlignment',
        pointer: ZfaRowNode.mainAxisAlignmentPointer,
        get: _getMainAxisAlignment,
        set: _setMainAxisAlignment,
      );

  static const ZorphyField<ZfaRowNode, String?> crossAxisAlignment =
      ZorphyField<ZfaRowNode, String?>(
        name: 'crossAxisAlignment',
        jsonKey: 'crossAxisAlignment',
        pointer: ZfaRowNode.crossAxisAlignmentPointer,
        get: _getCrossAxisAlignment,
        set: _setCrossAxisAlignment,
      );

  static const ZorphyField<ZfaRowNode, List<UiNode>> children =
      ZorphyField<ZfaRowNode, List<UiNode>>(
        name: 'children',
        jsonKey: 'children',
        pointer: ZfaRowNode.childrenPointer,
        get: _getChildren,
        set: _setChildren,
      );

  static const ZorphyField<ZfaRowNode, double?> gap =
      ZorphyField<ZfaRowNode, double?>(
        name: 'gap',
        jsonKey: 'gap',
        pointer: ZfaRowNode.gapPointer,
        get: _getGap,
        set: _setGap,
      );

  static const ZorphyField<ZfaRowNode, int?> flex =
      ZorphyField<ZfaRowNode, int?>(
        name: 'flex',
        jsonKey: 'flex',
        pointer: ZfaRowNode.flexPointer,
        get: _getFlex,
        set: _setFlex,
      );

  static const ZorphyField<ZfaRowNode, double?> padding =
      ZorphyField<ZfaRowNode, double?>(
        name: 'padding',
        jsonKey: 'padding',
        pointer: ZfaRowNode.paddingPointer,
        get: _getPadding,
        set: _setPadding,
      );

  static const ZorphyField<ZfaRowNode, String> contractId =
      ZorphyField<ZfaRowNode, String>(
        name: 'contractId',
        jsonKey: 'contractId',
        pointer: ZfaRowNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static const ZorphyField<ZfaRowNode, String?> visibleWhen =
      ZorphyField<ZfaRowNode, String?>(
        name: 'visibleWhen',
        jsonKey: 'visibleWhen',
        pointer: ZfaRowNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static const ZorphyField<ZfaRowNode, UiStyle?> style =
      ZorphyField<ZfaRowNode, UiStyle?>(
        name: 'style',
        jsonKey: 'style',
        pointer: ZfaRowNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static final List<ZorphyField<ZfaRowNode, Object?>> all = List.unmodifiable([
    mainAxisAlignment.asObject,
    crossAxisAlignment.asObject,
    children.asObject,
    gap.asObject,
    flex.asObject,
    padding.asObject,
    contractId.asObject,
    visibleWhen.asObject,
    style.asObject,
  ]);

  static String? _getMainAxisAlignment(ZfaRowNode root) =>
      root.mainAxisAlignment;

  static ZfaRowNode _setMainAxisAlignment(ZfaRowNode root, String? value) =>
      root.copyWith(mainAxisAlignment: value);

  static String? _getCrossAxisAlignment(ZfaRowNode root) =>
      root.crossAxisAlignment;

  static ZfaRowNode _setCrossAxisAlignment(ZfaRowNode root, String? value) =>
      root.copyWith(crossAxisAlignment: value);

  static List<UiNode> _getChildren(ZfaRowNode root) => root.children;

  static ZfaRowNode _setChildren(ZfaRowNode root, List<UiNode> value) =>
      root.copyWith(children: value);

  static double? _getGap(ZfaRowNode root) => root.gap;

  static ZfaRowNode _setGap(ZfaRowNode root, double? value) =>
      root.copyWith(gap: value);

  static int? _getFlex(ZfaRowNode root) => root.flex;

  static ZfaRowNode _setFlex(ZfaRowNode root, int? value) =>
      root.copyWith(flex: value);

  static double? _getPadding(ZfaRowNode root) => root.padding;

  static ZfaRowNode _setPadding(ZfaRowNode root, double? value) =>
      root.copyWith(padding: value);

  static String _getContractId(ZfaRowNode root) => root.contractId;

  static ZfaRowNode _setContractId(ZfaRowNode root, String value) =>
      root.copyWith(contractId: value);

  static String? _getVisibleWhen(ZfaRowNode root) => root.visibleWhen;

  static ZfaRowNode _setVisibleWhen(ZfaRowNode root, String? value) =>
      root.copyWith(visibleWhen: value);

  static UiStyle? _getStyle(ZfaRowNode root) => root.style;

  static ZfaRowNode _setStyle(ZfaRowNode root, UiStyle? value) =>
      root.copyWith(style: value);
}

/// Typed field descriptors over [ZfaStackNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ZfaStackNodeFields.all`.
abstract final class ZfaStackNodeFields {
  static const ZorphyField<ZfaStackNode, String?> alignment =
      ZorphyField<ZfaStackNode, String?>(
        name: 'alignment',
        jsonKey: 'alignment',
        pointer: ZfaStackNode.alignmentPointer,
        get: _getAlignment,
        set: _setAlignment,
      );

  static const ZorphyField<ZfaStackNode, String?> fit =
      ZorphyField<ZfaStackNode, String?>(
        name: 'fit',
        jsonKey: 'fit',
        pointer: ZfaStackNode.fitPointer,
        get: _getFit,
        set: _setFit,
      );

  static const ZorphyField<ZfaStackNode, List<UiNode>> children =
      ZorphyField<ZfaStackNode, List<UiNode>>(
        name: 'children',
        jsonKey: 'children',
        pointer: ZfaStackNode.childrenPointer,
        get: _getChildren,
        set: _setChildren,
      );

  static const ZorphyField<ZfaStackNode, double?> gap =
      ZorphyField<ZfaStackNode, double?>(
        name: 'gap',
        jsonKey: 'gap',
        pointer: ZfaStackNode.gapPointer,
        get: _getGap,
        set: _setGap,
      );

  static const ZorphyField<ZfaStackNode, int?> flex =
      ZorphyField<ZfaStackNode, int?>(
        name: 'flex',
        jsonKey: 'flex',
        pointer: ZfaStackNode.flexPointer,
        get: _getFlex,
        set: _setFlex,
      );

  static const ZorphyField<ZfaStackNode, double?> padding =
      ZorphyField<ZfaStackNode, double?>(
        name: 'padding',
        jsonKey: 'padding',
        pointer: ZfaStackNode.paddingPointer,
        get: _getPadding,
        set: _setPadding,
      );

  static const ZorphyField<ZfaStackNode, String> contractId =
      ZorphyField<ZfaStackNode, String>(
        name: 'contractId',
        jsonKey: 'contractId',
        pointer: ZfaStackNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static const ZorphyField<ZfaStackNode, String?> visibleWhen =
      ZorphyField<ZfaStackNode, String?>(
        name: 'visibleWhen',
        jsonKey: 'visibleWhen',
        pointer: ZfaStackNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static const ZorphyField<ZfaStackNode, UiStyle?> style =
      ZorphyField<ZfaStackNode, UiStyle?>(
        name: 'style',
        jsonKey: 'style',
        pointer: ZfaStackNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static final List<ZorphyField<ZfaStackNode, Object?>> all =
      List.unmodifiable([
        alignment.asObject,
        fit.asObject,
        children.asObject,
        gap.asObject,
        flex.asObject,
        padding.asObject,
        contractId.asObject,
        visibleWhen.asObject,
        style.asObject,
      ]);

  static String? _getAlignment(ZfaStackNode root) => root.alignment;

  static ZfaStackNode _setAlignment(ZfaStackNode root, String? value) =>
      root.copyWith(alignment: value);

  static String? _getFit(ZfaStackNode root) => root.fit;

  static ZfaStackNode _setFit(ZfaStackNode root, String? value) =>
      root.copyWith(fit: value);

  static List<UiNode> _getChildren(ZfaStackNode root) => root.children;

  static ZfaStackNode _setChildren(ZfaStackNode root, List<UiNode> value) =>
      root.copyWith(children: value);

  static double? _getGap(ZfaStackNode root) => root.gap;

  static ZfaStackNode _setGap(ZfaStackNode root, double? value) =>
      root.copyWith(gap: value);

  static int? _getFlex(ZfaStackNode root) => root.flex;

  static ZfaStackNode _setFlex(ZfaStackNode root, int? value) =>
      root.copyWith(flex: value);

  static double? _getPadding(ZfaStackNode root) => root.padding;

  static ZfaStackNode _setPadding(ZfaStackNode root, double? value) =>
      root.copyWith(padding: value);

  static String _getContractId(ZfaStackNode root) => root.contractId;

  static ZfaStackNode _setContractId(ZfaStackNode root, String value) =>
      root.copyWith(contractId: value);

  static String? _getVisibleWhen(ZfaStackNode root) => root.visibleWhen;

  static ZfaStackNode _setVisibleWhen(ZfaStackNode root, String? value) =>
      root.copyWith(visibleWhen: value);

  static UiStyle? _getStyle(ZfaStackNode root) => root.style;

  static ZfaStackNode _setStyle(ZfaStackNode root, UiStyle? value) =>
      root.copyWith(style: value);
}

/// Typed field descriptors over [ZfaGridNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ZfaGridNodeFields.all`.
abstract final class ZfaGridNodeFields {
  static const ZorphyField<ZfaGridNode, int?> crossAxisCount =
      ZorphyField<ZfaGridNode, int?>(
        name: 'crossAxisCount',
        jsonKey: 'crossAxisCount',
        pointer: ZfaGridNode.crossAxisCountPointer,
        get: _getCrossAxisCount,
        set: _setCrossAxisCount,
      );

  static const ZorphyField<ZfaGridNode, double?> mainAxisSpacing =
      ZorphyField<ZfaGridNode, double?>(
        name: 'mainAxisSpacing',
        jsonKey: 'mainAxisSpacing',
        pointer: ZfaGridNode.mainAxisSpacingPointer,
        get: _getMainAxisSpacing,
        set: _setMainAxisSpacing,
      );

  static const ZorphyField<ZfaGridNode, double?> crossAxisSpacing =
      ZorphyField<ZfaGridNode, double?>(
        name: 'crossAxisSpacing',
        jsonKey: 'crossAxisSpacing',
        pointer: ZfaGridNode.crossAxisSpacingPointer,
        get: _getCrossAxisSpacing,
        set: _setCrossAxisSpacing,
      );

  static const ZorphyField<ZfaGridNode, double?> childAspectRatio =
      ZorphyField<ZfaGridNode, double?>(
        name: 'childAspectRatio',
        jsonKey: 'childAspectRatio',
        pointer: ZfaGridNode.childAspectRatioPointer,
        get: _getChildAspectRatio,
        set: _setChildAspectRatio,
      );

  static const ZorphyField<ZfaGridNode, List<UiNode>> children =
      ZorphyField<ZfaGridNode, List<UiNode>>(
        name: 'children',
        jsonKey: 'children',
        pointer: ZfaGridNode.childrenPointer,
        get: _getChildren,
        set: _setChildren,
      );

  static const ZorphyField<ZfaGridNode, double?> gap =
      ZorphyField<ZfaGridNode, double?>(
        name: 'gap',
        jsonKey: 'gap',
        pointer: ZfaGridNode.gapPointer,
        get: _getGap,
        set: _setGap,
      );

  static const ZorphyField<ZfaGridNode, int?> flex =
      ZorphyField<ZfaGridNode, int?>(
        name: 'flex',
        jsonKey: 'flex',
        pointer: ZfaGridNode.flexPointer,
        get: _getFlex,
        set: _setFlex,
      );

  static const ZorphyField<ZfaGridNode, double?> padding =
      ZorphyField<ZfaGridNode, double?>(
        name: 'padding',
        jsonKey: 'padding',
        pointer: ZfaGridNode.paddingPointer,
        get: _getPadding,
        set: _setPadding,
      );

  static const ZorphyField<ZfaGridNode, String> contractId =
      ZorphyField<ZfaGridNode, String>(
        name: 'contractId',
        jsonKey: 'contractId',
        pointer: ZfaGridNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static const ZorphyField<ZfaGridNode, String?> visibleWhen =
      ZorphyField<ZfaGridNode, String?>(
        name: 'visibleWhen',
        jsonKey: 'visibleWhen',
        pointer: ZfaGridNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static const ZorphyField<ZfaGridNode, UiStyle?> style =
      ZorphyField<ZfaGridNode, UiStyle?>(
        name: 'style',
        jsonKey: 'style',
        pointer: ZfaGridNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static final List<ZorphyField<ZfaGridNode, Object?>> all = List.unmodifiable([
    crossAxisCount.asObject,
    mainAxisSpacing.asObject,
    crossAxisSpacing.asObject,
    childAspectRatio.asObject,
    children.asObject,
    gap.asObject,
    flex.asObject,
    padding.asObject,
    contractId.asObject,
    visibleWhen.asObject,
    style.asObject,
  ]);

  static int? _getCrossAxisCount(ZfaGridNode root) => root.crossAxisCount;

  static ZfaGridNode _setCrossAxisCount(ZfaGridNode root, int? value) =>
      root.copyWith(crossAxisCount: value);

  static double? _getMainAxisSpacing(ZfaGridNode root) => root.mainAxisSpacing;

  static ZfaGridNode _setMainAxisSpacing(ZfaGridNode root, double? value) =>
      root.copyWith(mainAxisSpacing: value);

  static double? _getCrossAxisSpacing(ZfaGridNode root) =>
      root.crossAxisSpacing;

  static ZfaGridNode _setCrossAxisSpacing(ZfaGridNode root, double? value) =>
      root.copyWith(crossAxisSpacing: value);

  static double? _getChildAspectRatio(ZfaGridNode root) =>
      root.childAspectRatio;

  static ZfaGridNode _setChildAspectRatio(ZfaGridNode root, double? value) =>
      root.copyWith(childAspectRatio: value);

  static List<UiNode> _getChildren(ZfaGridNode root) => root.children;

  static ZfaGridNode _setChildren(ZfaGridNode root, List<UiNode> value) =>
      root.copyWith(children: value);

  static double? _getGap(ZfaGridNode root) => root.gap;

  static ZfaGridNode _setGap(ZfaGridNode root, double? value) =>
      root.copyWith(gap: value);

  static int? _getFlex(ZfaGridNode root) => root.flex;

  static ZfaGridNode _setFlex(ZfaGridNode root, int? value) =>
      root.copyWith(flex: value);

  static double? _getPadding(ZfaGridNode root) => root.padding;

  static ZfaGridNode _setPadding(ZfaGridNode root, double? value) =>
      root.copyWith(padding: value);

  static String _getContractId(ZfaGridNode root) => root.contractId;

  static ZfaGridNode _setContractId(ZfaGridNode root, String value) =>
      root.copyWith(contractId: value);

  static String? _getVisibleWhen(ZfaGridNode root) => root.visibleWhen;

  static ZfaGridNode _setVisibleWhen(ZfaGridNode root, String? value) =>
      root.copyWith(visibleWhen: value);

  static UiStyle? _getStyle(ZfaGridNode root) => root.style;

  static ZfaGridNode _setStyle(ZfaGridNode root, UiStyle? value) =>
      root.copyWith(style: value);
}

/// Typed field descriptors over [ZfaCardNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ZfaCardNodeFields.all`.
abstract final class ZfaCardNodeFields {
  static const ZorphyField<ZfaCardNode, double?> elevation =
      ZorphyField<ZfaCardNode, double?>(
        name: 'elevation',
        jsonKey: 'elevation',
        pointer: ZfaCardNode.elevationPointer,
        get: _getElevation,
        set: _setElevation,
      );

  static const ZorphyField<ZfaCardNode, List<UiNode>> children =
      ZorphyField<ZfaCardNode, List<UiNode>>(
        name: 'children',
        jsonKey: 'children',
        pointer: ZfaCardNode.childrenPointer,
        get: _getChildren,
        set: _setChildren,
      );

  static const ZorphyField<ZfaCardNode, double?> gap =
      ZorphyField<ZfaCardNode, double?>(
        name: 'gap',
        jsonKey: 'gap',
        pointer: ZfaCardNode.gapPointer,
        get: _getGap,
        set: _setGap,
      );

  static const ZorphyField<ZfaCardNode, int?> flex =
      ZorphyField<ZfaCardNode, int?>(
        name: 'flex',
        jsonKey: 'flex',
        pointer: ZfaCardNode.flexPointer,
        get: _getFlex,
        set: _setFlex,
      );

  static const ZorphyField<ZfaCardNode, double?> padding =
      ZorphyField<ZfaCardNode, double?>(
        name: 'padding',
        jsonKey: 'padding',
        pointer: ZfaCardNode.paddingPointer,
        get: _getPadding,
        set: _setPadding,
      );

  static const ZorphyField<ZfaCardNode, String> contractId =
      ZorphyField<ZfaCardNode, String>(
        name: 'contractId',
        jsonKey: 'contractId',
        pointer: ZfaCardNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static const ZorphyField<ZfaCardNode, String?> visibleWhen =
      ZorphyField<ZfaCardNode, String?>(
        name: 'visibleWhen',
        jsonKey: 'visibleWhen',
        pointer: ZfaCardNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static const ZorphyField<ZfaCardNode, UiStyle?> style =
      ZorphyField<ZfaCardNode, UiStyle?>(
        name: 'style',
        jsonKey: 'style',
        pointer: ZfaCardNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static final List<ZorphyField<ZfaCardNode, Object?>> all = List.unmodifiable([
    elevation.asObject,
    children.asObject,
    gap.asObject,
    flex.asObject,
    padding.asObject,
    contractId.asObject,
    visibleWhen.asObject,
    style.asObject,
  ]);

  static double? _getElevation(ZfaCardNode root) => root.elevation;

  static ZfaCardNode _setElevation(ZfaCardNode root, double? value) =>
      root.copyWith(elevation: value);

  static List<UiNode> _getChildren(ZfaCardNode root) => root.children;

  static ZfaCardNode _setChildren(ZfaCardNode root, List<UiNode> value) =>
      root.copyWith(children: value);

  static double? _getGap(ZfaCardNode root) => root.gap;

  static ZfaCardNode _setGap(ZfaCardNode root, double? value) =>
      root.copyWith(gap: value);

  static int? _getFlex(ZfaCardNode root) => root.flex;

  static ZfaCardNode _setFlex(ZfaCardNode root, int? value) =>
      root.copyWith(flex: value);

  static double? _getPadding(ZfaCardNode root) => root.padding;

  static ZfaCardNode _setPadding(ZfaCardNode root, double? value) =>
      root.copyWith(padding: value);

  static String _getContractId(ZfaCardNode root) => root.contractId;

  static ZfaCardNode _setContractId(ZfaCardNode root, String value) =>
      root.copyWith(contractId: value);

  static String? _getVisibleWhen(ZfaCardNode root) => root.visibleWhen;

  static ZfaCardNode _setVisibleWhen(ZfaCardNode root, String? value) =>
      root.copyWith(visibleWhen: value);

  static UiStyle? _getStyle(ZfaCardNode root) => root.style;

  static ZfaCardNode _setStyle(ZfaCardNode root, UiStyle? value) =>
      root.copyWith(style: value);
}

/// Typed field descriptors over [ZfaScrollNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ZfaScrollNodeFields.all`.
abstract final class ZfaScrollNodeFields {
  static const ZorphyField<ZfaScrollNode, String?> axis =
      ZorphyField<ZfaScrollNode, String?>(
        name: 'axis',
        jsonKey: 'axis',
        pointer: ZfaScrollNode.axisPointer,
        get: _getAxis,
        set: _setAxis,
      );

  static const ZorphyField<ZfaScrollNode, List<UiNode>> children =
      ZorphyField<ZfaScrollNode, List<UiNode>>(
        name: 'children',
        jsonKey: 'children',
        pointer: ZfaScrollNode.childrenPointer,
        get: _getChildren,
        set: _setChildren,
      );

  static const ZorphyField<ZfaScrollNode, double?> gap =
      ZorphyField<ZfaScrollNode, double?>(
        name: 'gap',
        jsonKey: 'gap',
        pointer: ZfaScrollNode.gapPointer,
        get: _getGap,
        set: _setGap,
      );

  static const ZorphyField<ZfaScrollNode, int?> flex =
      ZorphyField<ZfaScrollNode, int?>(
        name: 'flex',
        jsonKey: 'flex',
        pointer: ZfaScrollNode.flexPointer,
        get: _getFlex,
        set: _setFlex,
      );

  static const ZorphyField<ZfaScrollNode, double?> padding =
      ZorphyField<ZfaScrollNode, double?>(
        name: 'padding',
        jsonKey: 'padding',
        pointer: ZfaScrollNode.paddingPointer,
        get: _getPadding,
        set: _setPadding,
      );

  static const ZorphyField<ZfaScrollNode, String> contractId =
      ZorphyField<ZfaScrollNode, String>(
        name: 'contractId',
        jsonKey: 'contractId',
        pointer: ZfaScrollNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static const ZorphyField<ZfaScrollNode, String?> visibleWhen =
      ZorphyField<ZfaScrollNode, String?>(
        name: 'visibleWhen',
        jsonKey: 'visibleWhen',
        pointer: ZfaScrollNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static const ZorphyField<ZfaScrollNode, UiStyle?> style =
      ZorphyField<ZfaScrollNode, UiStyle?>(
        name: 'style',
        jsonKey: 'style',
        pointer: ZfaScrollNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static final List<ZorphyField<ZfaScrollNode, Object?>> all =
      List.unmodifiable([
        axis.asObject,
        children.asObject,
        gap.asObject,
        flex.asObject,
        padding.asObject,
        contractId.asObject,
        visibleWhen.asObject,
        style.asObject,
      ]);

  static String? _getAxis(ZfaScrollNode root) => root.axis;

  static ZfaScrollNode _setAxis(ZfaScrollNode root, String? value) =>
      root.copyWith(axis: value);

  static List<UiNode> _getChildren(ZfaScrollNode root) => root.children;

  static ZfaScrollNode _setChildren(ZfaScrollNode root, List<UiNode> value) =>
      root.copyWith(children: value);

  static double? _getGap(ZfaScrollNode root) => root.gap;

  static ZfaScrollNode _setGap(ZfaScrollNode root, double? value) =>
      root.copyWith(gap: value);

  static int? _getFlex(ZfaScrollNode root) => root.flex;

  static ZfaScrollNode _setFlex(ZfaScrollNode root, int? value) =>
      root.copyWith(flex: value);

  static double? _getPadding(ZfaScrollNode root) => root.padding;

  static ZfaScrollNode _setPadding(ZfaScrollNode root, double? value) =>
      root.copyWith(padding: value);

  static String _getContractId(ZfaScrollNode root) => root.contractId;

  static ZfaScrollNode _setContractId(ZfaScrollNode root, String value) =>
      root.copyWith(contractId: value);

  static String? _getVisibleWhen(ZfaScrollNode root) => root.visibleWhen;

  static ZfaScrollNode _setVisibleWhen(ZfaScrollNode root, String? value) =>
      root.copyWith(visibleWhen: value);

  static UiStyle? _getStyle(ZfaScrollNode root) => root.style;

  static ZfaScrollNode _setStyle(ZfaScrollNode root, UiStyle? value) =>
      root.copyWith(style: value);
}

/// Typed field descriptors over [ZfaResponsiveScaffoldNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ZfaResponsiveScaffoldNodeFields.all`.
abstract final class ZfaResponsiveScaffoldNodeFields {
  static const ZorphyField<ZfaResponsiveScaffoldNode, UiNode?> appBar =
      ZorphyField<ZfaResponsiveScaffoldNode, UiNode?>(
        name: 'appBar',
        jsonKey: 'appBar',
        pointer: ZfaResponsiveScaffoldNode.appBarPointer,
        get: _getAppBar,
        set: _setAppBar,
      );

  static const ZorphyField<ZfaResponsiveScaffoldNode, UiNode?> body =
      ZorphyField<ZfaResponsiveScaffoldNode, UiNode?>(
        name: 'body',
        jsonKey: 'body',
        pointer: ZfaResponsiveScaffoldNode.bodyPointer,
        get: _getBody,
        set: _setBody,
      );

  static const ZorphyField<ZfaResponsiveScaffoldNode, UiNode?> bottomBar =
      ZorphyField<ZfaResponsiveScaffoldNode, UiNode?>(
        name: 'bottomBar',
        jsonKey: 'bottomBar',
        pointer: ZfaResponsiveScaffoldNode.bottomBarPointer,
        get: _getBottomBar,
        set: _setBottomBar,
      );

  static const ZorphyField<ZfaResponsiveScaffoldNode, UiNode?> drawer =
      ZorphyField<ZfaResponsiveScaffoldNode, UiNode?>(
        name: 'drawer',
        jsonKey: 'drawer',
        pointer: ZfaResponsiveScaffoldNode.drawerPointer,
        get: _getDrawer,
        set: _setDrawer,
      );

  static const ZorphyField<ZfaResponsiveScaffoldNode, UiNode?> rail =
      ZorphyField<ZfaResponsiveScaffoldNode, UiNode?>(
        name: 'rail',
        jsonKey: 'rail',
        pointer: ZfaResponsiveScaffoldNode.railPointer,
        get: _getRail,
        set: _setRail,
      );

  static const ZorphyField<ZfaResponsiveScaffoldNode, List<UiNode>> children =
      ZorphyField<ZfaResponsiveScaffoldNode, List<UiNode>>(
        name: 'children',
        jsonKey: 'children',
        pointer: ZfaResponsiveScaffoldNode.childrenPointer,
        get: _getChildren,
        set: _setChildren,
      );

  static const ZorphyField<ZfaResponsiveScaffoldNode, double?> gap =
      ZorphyField<ZfaResponsiveScaffoldNode, double?>(
        name: 'gap',
        jsonKey: 'gap',
        pointer: ZfaResponsiveScaffoldNode.gapPointer,
        get: _getGap,
        set: _setGap,
      );

  static const ZorphyField<ZfaResponsiveScaffoldNode, int?> flex =
      ZorphyField<ZfaResponsiveScaffoldNode, int?>(
        name: 'flex',
        jsonKey: 'flex',
        pointer: ZfaResponsiveScaffoldNode.flexPointer,
        get: _getFlex,
        set: _setFlex,
      );

  static const ZorphyField<ZfaResponsiveScaffoldNode, double?> padding =
      ZorphyField<ZfaResponsiveScaffoldNode, double?>(
        name: 'padding',
        jsonKey: 'padding',
        pointer: ZfaResponsiveScaffoldNode.paddingPointer,
        get: _getPadding,
        set: _setPadding,
      );

  static const ZorphyField<ZfaResponsiveScaffoldNode, String> contractId =
      ZorphyField<ZfaResponsiveScaffoldNode, String>(
        name: 'contractId',
        jsonKey: 'contractId',
        pointer: ZfaResponsiveScaffoldNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static const ZorphyField<ZfaResponsiveScaffoldNode, String?> visibleWhen =
      ZorphyField<ZfaResponsiveScaffoldNode, String?>(
        name: 'visibleWhen',
        jsonKey: 'visibleWhen',
        pointer: ZfaResponsiveScaffoldNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static const ZorphyField<ZfaResponsiveScaffoldNode, UiStyle?> style =
      ZorphyField<ZfaResponsiveScaffoldNode, UiStyle?>(
        name: 'style',
        jsonKey: 'style',
        pointer: ZfaResponsiveScaffoldNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static final List<ZorphyField<ZfaResponsiveScaffoldNode, Object?>> all =
      List.unmodifiable([
        appBar.asObject,
        body.asObject,
        bottomBar.asObject,
        drawer.asObject,
        rail.asObject,
        children.asObject,
        gap.asObject,
        flex.asObject,
        padding.asObject,
        contractId.asObject,
        visibleWhen.asObject,
        style.asObject,
      ]);

  static UiNode? _getAppBar(ZfaResponsiveScaffoldNode root) => root.appBar;

  static ZfaResponsiveScaffoldNode _setAppBar(
    ZfaResponsiveScaffoldNode root,
    UiNode? value,
  ) => root.copyWith(appBar: value);

  static UiNode? _getBody(ZfaResponsiveScaffoldNode root) => root.body;

  static ZfaResponsiveScaffoldNode _setBody(
    ZfaResponsiveScaffoldNode root,
    UiNode? value,
  ) => root.copyWith(body: value);

  static UiNode? _getBottomBar(ZfaResponsiveScaffoldNode root) =>
      root.bottomBar;

  static ZfaResponsiveScaffoldNode _setBottomBar(
    ZfaResponsiveScaffoldNode root,
    UiNode? value,
  ) => root.copyWith(bottomBar: value);

  static UiNode? _getDrawer(ZfaResponsiveScaffoldNode root) => root.drawer;

  static ZfaResponsiveScaffoldNode _setDrawer(
    ZfaResponsiveScaffoldNode root,
    UiNode? value,
  ) => root.copyWith(drawer: value);

  static UiNode? _getRail(ZfaResponsiveScaffoldNode root) => root.rail;

  static ZfaResponsiveScaffoldNode _setRail(
    ZfaResponsiveScaffoldNode root,
    UiNode? value,
  ) => root.copyWith(rail: value);

  static List<UiNode> _getChildren(ZfaResponsiveScaffoldNode root) =>
      root.children;

  static ZfaResponsiveScaffoldNode _setChildren(
    ZfaResponsiveScaffoldNode root,
    List<UiNode> value,
  ) => root.copyWith(children: value);

  static double? _getGap(ZfaResponsiveScaffoldNode root) => root.gap;

  static ZfaResponsiveScaffoldNode _setGap(
    ZfaResponsiveScaffoldNode root,
    double? value,
  ) => root.copyWith(gap: value);

  static int? _getFlex(ZfaResponsiveScaffoldNode root) => root.flex;

  static ZfaResponsiveScaffoldNode _setFlex(
    ZfaResponsiveScaffoldNode root,
    int? value,
  ) => root.copyWith(flex: value);

  static double? _getPadding(ZfaResponsiveScaffoldNode root) => root.padding;

  static ZfaResponsiveScaffoldNode _setPadding(
    ZfaResponsiveScaffoldNode root,
    double? value,
  ) => root.copyWith(padding: value);

  static String _getContractId(ZfaResponsiveScaffoldNode root) =>
      root.contractId;

  static ZfaResponsiveScaffoldNode _setContractId(
    ZfaResponsiveScaffoldNode root,
    String value,
  ) => root.copyWith(contractId: value);

  static String? _getVisibleWhen(ZfaResponsiveScaffoldNode root) =>
      root.visibleWhen;

  static ZfaResponsiveScaffoldNode _setVisibleWhen(
    ZfaResponsiveScaffoldNode root,
    String? value,
  ) => root.copyWith(visibleWhen: value);

  static UiStyle? _getStyle(ZfaResponsiveScaffoldNode root) => root.style;

  static ZfaResponsiveScaffoldNode _setStyle(
    ZfaResponsiveScaffoldNode root,
    UiStyle? value,
  ) => root.copyWith(style: value);
}

/// Typed field descriptors over [ZfaTextNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ZfaTextNodeFields.all`.
abstract final class ZfaTextNodeFields {
  static const ZorphyField<ZfaTextNode, String?> text =
      ZorphyField<ZfaTextNode, String?>(
        name: 'text',
        jsonKey: 'text',
        pointer: ZfaTextNode.textPointer,
        get: _getText,
        set: _setText,
      );

  static const ZorphyField<ZfaTextNode, String?> template =
      ZorphyField<ZfaTextNode, String?>(
        name: 'template',
        jsonKey: 'template',
        pointer: ZfaTextNode.templatePointer,
        get: _getTemplate,
        set: _setTemplate,
      );

  static const ZorphyField<ZfaTextNode, String?> bind =
      ZorphyField<ZfaTextNode, String?>(
        name: 'bind',
        jsonKey: 'bind',
        pointer: ZfaTextNode.bindPointer,
        get: _getBind,
        set: _setBind,
      );

  static const ZorphyField<ZfaTextNode, String> contractId =
      ZorphyField<ZfaTextNode, String>(
        name: 'contractId',
        jsonKey: 'contractId',
        pointer: ZfaTextNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static const ZorphyField<ZfaTextNode, String?> visibleWhen =
      ZorphyField<ZfaTextNode, String?>(
        name: 'visibleWhen',
        jsonKey: 'visibleWhen',
        pointer: ZfaTextNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static const ZorphyField<ZfaTextNode, UiStyle?> style =
      ZorphyField<ZfaTextNode, UiStyle?>(
        name: 'style',
        jsonKey: 'style',
        pointer: ZfaTextNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static final List<ZorphyField<ZfaTextNode, Object?>> all = List.unmodifiable([
    text.asObject,
    template.asObject,
    bind.asObject,
    contractId.asObject,
    visibleWhen.asObject,
    style.asObject,
  ]);

  static String? _getText(ZfaTextNode root) => root.text;

  static ZfaTextNode _setText(ZfaTextNode root, String? value) =>
      root.copyWith(text: value);

  static String? _getTemplate(ZfaTextNode root) => root.template;

  static ZfaTextNode _setTemplate(ZfaTextNode root, String? value) =>
      root.copyWith(template: value);

  static String? _getBind(ZfaTextNode root) => root.bind;

  static ZfaTextNode _setBind(ZfaTextNode root, String? value) =>
      root.copyWith(bind: value);

  static String _getContractId(ZfaTextNode root) => root.contractId;

  static ZfaTextNode _setContractId(ZfaTextNode root, String value) =>
      root.copyWith(contractId: value);

  static String? _getVisibleWhen(ZfaTextNode root) => root.visibleWhen;

  static ZfaTextNode _setVisibleWhen(ZfaTextNode root, String? value) =>
      root.copyWith(visibleWhen: value);

  static UiStyle? _getStyle(ZfaTextNode root) => root.style;

  static ZfaTextNode _setStyle(ZfaTextNode root, UiStyle? value) =>
      root.copyWith(style: value);
}

/// Typed field descriptors over [ZfaBadgeNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ZfaBadgeNodeFields.all`.
abstract final class ZfaBadgeNodeFields {
  static const ZorphyField<ZfaBadgeNode, String?> text =
      ZorphyField<ZfaBadgeNode, String?>(
        name: 'text',
        jsonKey: 'text',
        pointer: ZfaBadgeNode.textPointer,
        get: _getText,
        set: _setText,
      );

  static const ZorphyField<ZfaBadgeNode, String?> variant =
      ZorphyField<ZfaBadgeNode, String?>(
        name: 'variant',
        jsonKey: 'variant',
        pointer: ZfaBadgeNode.variantPointer,
        get: _getVariant,
        set: _setVariant,
      );

  static const ZorphyField<ZfaBadgeNode, String?> bind =
      ZorphyField<ZfaBadgeNode, String?>(
        name: 'bind',
        jsonKey: 'bind',
        pointer: ZfaBadgeNode.bindPointer,
        get: _getBind,
        set: _setBind,
      );

  static const ZorphyField<ZfaBadgeNode, String> contractId =
      ZorphyField<ZfaBadgeNode, String>(
        name: 'contractId',
        jsonKey: 'contractId',
        pointer: ZfaBadgeNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static const ZorphyField<ZfaBadgeNode, String?> visibleWhen =
      ZorphyField<ZfaBadgeNode, String?>(
        name: 'visibleWhen',
        jsonKey: 'visibleWhen',
        pointer: ZfaBadgeNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static const ZorphyField<ZfaBadgeNode, UiStyle?> style =
      ZorphyField<ZfaBadgeNode, UiStyle?>(
        name: 'style',
        jsonKey: 'style',
        pointer: ZfaBadgeNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static final List<ZorphyField<ZfaBadgeNode, Object?>> all =
      List.unmodifiable([
        text.asObject,
        variant.asObject,
        bind.asObject,
        contractId.asObject,
        visibleWhen.asObject,
        style.asObject,
      ]);

  static String? _getText(ZfaBadgeNode root) => root.text;

  static ZfaBadgeNode _setText(ZfaBadgeNode root, String? value) =>
      root.copyWith(text: value);

  static String? _getVariant(ZfaBadgeNode root) => root.variant;

  static ZfaBadgeNode _setVariant(ZfaBadgeNode root, String? value) =>
      root.copyWith(variant: value);

  static String? _getBind(ZfaBadgeNode root) => root.bind;

  static ZfaBadgeNode _setBind(ZfaBadgeNode root, String? value) =>
      root.copyWith(bind: value);

  static String _getContractId(ZfaBadgeNode root) => root.contractId;

  static ZfaBadgeNode _setContractId(ZfaBadgeNode root, String value) =>
      root.copyWith(contractId: value);

  static String? _getVisibleWhen(ZfaBadgeNode root) => root.visibleWhen;

  static ZfaBadgeNode _setVisibleWhen(ZfaBadgeNode root, String? value) =>
      root.copyWith(visibleWhen: value);

  static UiStyle? _getStyle(ZfaBadgeNode root) => root.style;

  static ZfaBadgeNode _setStyle(ZfaBadgeNode root, UiStyle? value) =>
      root.copyWith(style: value);
}

/// Typed field descriptors over [ZfaImageNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ZfaImageNodeFields.all`.
abstract final class ZfaImageNodeFields {
  static const ZorphyField<ZfaImageNode, String?> src =
      ZorphyField<ZfaImageNode, String?>(
        name: 'src',
        jsonKey: 'src',
        pointer: ZfaImageNode.srcPointer,
        get: _getSrc,
        set: _setSrc,
      );

  static const ZorphyField<ZfaImageNode, String?> alt =
      ZorphyField<ZfaImageNode, String?>(
        name: 'alt',
        jsonKey: 'alt',
        pointer: ZfaImageNode.altPointer,
        get: _getAlt,
        set: _setAlt,
      );

  static const ZorphyField<ZfaImageNode, String?> fit =
      ZorphyField<ZfaImageNode, String?>(
        name: 'fit',
        jsonKey: 'fit',
        pointer: ZfaImageNode.fitPointer,
        get: _getFit,
        set: _setFit,
      );

  static const ZorphyField<ZfaImageNode, double?> width =
      ZorphyField<ZfaImageNode, double?>(
        name: 'width',
        jsonKey: 'width',
        pointer: ZfaImageNode.widthPointer,
        get: _getWidth,
        set: _setWidth,
      );

  static const ZorphyField<ZfaImageNode, double?> height =
      ZorphyField<ZfaImageNode, double?>(
        name: 'height',
        jsonKey: 'height',
        pointer: ZfaImageNode.heightPointer,
        get: _getHeight,
        set: _setHeight,
      );

  static const ZorphyField<ZfaImageNode, double?> size =
      ZorphyField<ZfaImageNode, double?>(
        name: 'size',
        jsonKey: 'size',
        pointer: ZfaImageNode.sizePointer,
        get: _getSize,
        set: _setSize,
      );

  static const ZorphyField<ZfaImageNode, String?> bind =
      ZorphyField<ZfaImageNode, String?>(
        name: 'bind',
        jsonKey: 'bind',
        pointer: ZfaImageNode.bindPointer,
        get: _getBind,
        set: _setBind,
      );

  static const ZorphyField<ZfaImageNode, String> contractId =
      ZorphyField<ZfaImageNode, String>(
        name: 'contractId',
        jsonKey: 'contractId',
        pointer: ZfaImageNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static const ZorphyField<ZfaImageNode, String?> visibleWhen =
      ZorphyField<ZfaImageNode, String?>(
        name: 'visibleWhen',
        jsonKey: 'visibleWhen',
        pointer: ZfaImageNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static const ZorphyField<ZfaImageNode, UiStyle?> style =
      ZorphyField<ZfaImageNode, UiStyle?>(
        name: 'style',
        jsonKey: 'style',
        pointer: ZfaImageNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static final List<ZorphyField<ZfaImageNode, Object?>> all =
      List.unmodifiable([
        src.asObject,
        alt.asObject,
        fit.asObject,
        width.asObject,
        height.asObject,
        size.asObject,
        bind.asObject,
        contractId.asObject,
        visibleWhen.asObject,
        style.asObject,
      ]);

  static String? _getSrc(ZfaImageNode root) => root.src;

  static ZfaImageNode _setSrc(ZfaImageNode root, String? value) =>
      root.copyWith(src: value);

  static String? _getAlt(ZfaImageNode root) => root.alt;

  static ZfaImageNode _setAlt(ZfaImageNode root, String? value) =>
      root.copyWith(alt: value);

  static String? _getFit(ZfaImageNode root) => root.fit;

  static ZfaImageNode _setFit(ZfaImageNode root, String? value) =>
      root.copyWith(fit: value);

  static double? _getWidth(ZfaImageNode root) => root.width;

  static ZfaImageNode _setWidth(ZfaImageNode root, double? value) =>
      root.copyWith(width: value);

  static double? _getHeight(ZfaImageNode root) => root.height;

  static ZfaImageNode _setHeight(ZfaImageNode root, double? value) =>
      root.copyWith(height: value);

  static double? _getSize(ZfaImageNode root) => root.size;

  static ZfaImageNode _setSize(ZfaImageNode root, double? value) =>
      root.copyWith(size: value);

  static String? _getBind(ZfaImageNode root) => root.bind;

  static ZfaImageNode _setBind(ZfaImageNode root, String? value) =>
      root.copyWith(bind: value);

  static String _getContractId(ZfaImageNode root) => root.contractId;

  static ZfaImageNode _setContractId(ZfaImageNode root, String value) =>
      root.copyWith(contractId: value);

  static String? _getVisibleWhen(ZfaImageNode root) => root.visibleWhen;

  static ZfaImageNode _setVisibleWhen(ZfaImageNode root, String? value) =>
      root.copyWith(visibleWhen: value);

  static UiStyle? _getStyle(ZfaImageNode root) => root.style;

  static ZfaImageNode _setStyle(ZfaImageNode root, UiStyle? value) =>
      root.copyWith(style: value);
}

/// Typed field descriptors over [ZfaPriceTagNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ZfaPriceTagNodeFields.all`.
abstract final class ZfaPriceTagNodeFields {
  static const ZorphyField<ZfaPriceTagNode, double?> price =
      ZorphyField<ZfaPriceTagNode, double?>(
        name: 'price',
        jsonKey: 'price',
        pointer: ZfaPriceTagNode.pricePointer,
        get: _getPrice,
        set: _setPrice,
      );

  static const ZorphyField<ZfaPriceTagNode, double?> compareAtPrice =
      ZorphyField<ZfaPriceTagNode, double?>(
        name: 'compareAtPrice',
        jsonKey: 'compareAtPrice',
        pointer: ZfaPriceTagNode.compareAtPricePointer,
        get: _getCompareAtPrice,
        set: _setCompareAtPrice,
      );

  static const ZorphyField<ZfaPriceTagNode, String?> currency =
      ZorphyField<ZfaPriceTagNode, String?>(
        name: 'currency',
        jsonKey: 'currency',
        pointer: ZfaPriceTagNode.currencyPointer,
        get: _getCurrency,
        set: _setCurrency,
      );

  static const ZorphyField<ZfaPriceTagNode, String?> compareAtBind =
      ZorphyField<ZfaPriceTagNode, String?>(
        name: 'compareAtBind',
        jsonKey: 'compareAtBind',
        pointer: ZfaPriceTagNode.compareAtBindPointer,
        get: _getCompareAtBind,
        set: _setCompareAtBind,
      );

  static const ZorphyField<ZfaPriceTagNode, String?> bind =
      ZorphyField<ZfaPriceTagNode, String?>(
        name: 'bind',
        jsonKey: 'bind',
        pointer: ZfaPriceTagNode.bindPointer,
        get: _getBind,
        set: _setBind,
      );

  static const ZorphyField<ZfaPriceTagNode, String> contractId =
      ZorphyField<ZfaPriceTagNode, String>(
        name: 'contractId',
        jsonKey: 'contractId',
        pointer: ZfaPriceTagNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static const ZorphyField<ZfaPriceTagNode, String?> visibleWhen =
      ZorphyField<ZfaPriceTagNode, String?>(
        name: 'visibleWhen',
        jsonKey: 'visibleWhen',
        pointer: ZfaPriceTagNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static const ZorphyField<ZfaPriceTagNode, UiStyle?> style =
      ZorphyField<ZfaPriceTagNode, UiStyle?>(
        name: 'style',
        jsonKey: 'style',
        pointer: ZfaPriceTagNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static final List<ZorphyField<ZfaPriceTagNode, Object?>> all =
      List.unmodifiable([
        price.asObject,
        compareAtPrice.asObject,
        currency.asObject,
        compareAtBind.asObject,
        bind.asObject,
        contractId.asObject,
        visibleWhen.asObject,
        style.asObject,
      ]);

  static double? _getPrice(ZfaPriceTagNode root) => root.price;

  static ZfaPriceTagNode _setPrice(ZfaPriceTagNode root, double? value) =>
      root.copyWith(price: value);

  static double? _getCompareAtPrice(ZfaPriceTagNode root) =>
      root.compareAtPrice;

  static ZfaPriceTagNode _setCompareAtPrice(
    ZfaPriceTagNode root,
    double? value,
  ) => root.copyWith(compareAtPrice: value);

  static String? _getCurrency(ZfaPriceTagNode root) => root.currency;

  static ZfaPriceTagNode _setCurrency(ZfaPriceTagNode root, String? value) =>
      root.copyWith(currency: value);

  static String? _getCompareAtBind(ZfaPriceTagNode root) => root.compareAtBind;

  static ZfaPriceTagNode _setCompareAtBind(
    ZfaPriceTagNode root,
    String? value,
  ) => root.copyWith(compareAtBind: value);

  static String? _getBind(ZfaPriceTagNode root) => root.bind;

  static ZfaPriceTagNode _setBind(ZfaPriceTagNode root, String? value) =>
      root.copyWith(bind: value);

  static String _getContractId(ZfaPriceTagNode root) => root.contractId;

  static ZfaPriceTagNode _setContractId(ZfaPriceTagNode root, String value) =>
      root.copyWith(contractId: value);

  static String? _getVisibleWhen(ZfaPriceTagNode root) => root.visibleWhen;

  static ZfaPriceTagNode _setVisibleWhen(ZfaPriceTagNode root, String? value) =>
      root.copyWith(visibleWhen: value);

  static UiStyle? _getStyle(ZfaPriceTagNode root) => root.style;

  static ZfaPriceTagNode _setStyle(ZfaPriceTagNode root, UiStyle? value) =>
      root.copyWith(style: value);
}

/// Typed field descriptors over [ZfaIconNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ZfaIconNodeFields.all`.
abstract final class ZfaIconNodeFields {
  static const ZorphyField<ZfaIconNode, String?> icon =
      ZorphyField<ZfaIconNode, String?>(
        name: 'icon',
        jsonKey: 'icon',
        pointer: ZfaIconNode.iconPointer,
        get: _getIcon,
        set: _setIcon,
      );

  static const ZorphyField<ZfaIconNode, String?> text =
      ZorphyField<ZfaIconNode, String?>(
        name: 'text',
        jsonKey: 'text',
        pointer: ZfaIconNode.textPointer,
        get: _getText,
        set: _setText,
      );

  static const ZorphyField<ZfaIconNode, String?> variant =
      ZorphyField<ZfaIconNode, String?>(
        name: 'variant',
        jsonKey: 'variant',
        pointer: ZfaIconNode.variantPointer,
        get: _getVariant,
        set: _setVariant,
      );

  static const ZorphyField<ZfaIconNode, double?> size =
      ZorphyField<ZfaIconNode, double?>(
        name: 'size',
        jsonKey: 'size',
        pointer: ZfaIconNode.sizePointer,
        get: _getSize,
        set: _setSize,
      );

  static const ZorphyField<ZfaIconNode, String?> alt =
      ZorphyField<ZfaIconNode, String?>(
        name: 'alt',
        jsonKey: 'alt',
        pointer: ZfaIconNode.altPointer,
        get: _getAlt,
        set: _setAlt,
      );

  static const ZorphyField<ZfaIconNode, String?> bind =
      ZorphyField<ZfaIconNode, String?>(
        name: 'bind',
        jsonKey: 'bind',
        pointer: ZfaIconNode.bindPointer,
        get: _getBind,
        set: _setBind,
      );

  static const ZorphyField<ZfaIconNode, String> contractId =
      ZorphyField<ZfaIconNode, String>(
        name: 'contractId',
        jsonKey: 'contractId',
        pointer: ZfaIconNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static const ZorphyField<ZfaIconNode, String?> visibleWhen =
      ZorphyField<ZfaIconNode, String?>(
        name: 'visibleWhen',
        jsonKey: 'visibleWhen',
        pointer: ZfaIconNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static const ZorphyField<ZfaIconNode, UiStyle?> style =
      ZorphyField<ZfaIconNode, UiStyle?>(
        name: 'style',
        jsonKey: 'style',
        pointer: ZfaIconNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static final List<ZorphyField<ZfaIconNode, Object?>> all = List.unmodifiable([
    icon.asObject,
    text.asObject,
    variant.asObject,
    size.asObject,
    alt.asObject,
    bind.asObject,
    contractId.asObject,
    visibleWhen.asObject,
    style.asObject,
  ]);

  static String? _getIcon(ZfaIconNode root) => root.icon;

  static ZfaIconNode _setIcon(ZfaIconNode root, String? value) =>
      root.copyWith(icon: value);

  static String? _getText(ZfaIconNode root) => root.text;

  static ZfaIconNode _setText(ZfaIconNode root, String? value) =>
      root.copyWith(text: value);

  static String? _getVariant(ZfaIconNode root) => root.variant;

  static ZfaIconNode _setVariant(ZfaIconNode root, String? value) =>
      root.copyWith(variant: value);

  static double? _getSize(ZfaIconNode root) => root.size;

  static ZfaIconNode _setSize(ZfaIconNode root, double? value) =>
      root.copyWith(size: value);

  static String? _getAlt(ZfaIconNode root) => root.alt;

  static ZfaIconNode _setAlt(ZfaIconNode root, String? value) =>
      root.copyWith(alt: value);

  static String? _getBind(ZfaIconNode root) => root.bind;

  static ZfaIconNode _setBind(ZfaIconNode root, String? value) =>
      root.copyWith(bind: value);

  static String _getContractId(ZfaIconNode root) => root.contractId;

  static ZfaIconNode _setContractId(ZfaIconNode root, String value) =>
      root.copyWith(contractId: value);

  static String? _getVisibleWhen(ZfaIconNode root) => root.visibleWhen;

  static ZfaIconNode _setVisibleWhen(ZfaIconNode root, String? value) =>
      root.copyWith(visibleWhen: value);

  static UiStyle? _getStyle(ZfaIconNode root) => root.style;

  static ZfaIconNode _setStyle(ZfaIconNode root, UiStyle? value) =>
      root.copyWith(style: value);
}

/// Typed field descriptors over [ZfaProgressNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ZfaProgressNodeFields.all`.
abstract final class ZfaProgressNodeFields {
  static const ZorphyField<ZfaProgressNode, double?> value =
      ZorphyField<ZfaProgressNode, double?>(
        name: 'value',
        jsonKey: 'value',
        pointer: ZfaProgressNode.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static const ZorphyField<ZfaProgressNode, bool?> indeterminate =
      ZorphyField<ZfaProgressNode, bool?>(
        name: 'indeterminate',
        jsonKey: 'indeterminate',
        pointer: ZfaProgressNode.indeterminatePointer,
        get: _getIndeterminate,
        set: _setIndeterminate,
      );

  static const ZorphyField<ZfaProgressNode, String?> alt =
      ZorphyField<ZfaProgressNode, String?>(
        name: 'alt',
        jsonKey: 'alt',
        pointer: ZfaProgressNode.altPointer,
        get: _getAlt,
        set: _setAlt,
      );

  static const ZorphyField<ZfaProgressNode, String?> bind =
      ZorphyField<ZfaProgressNode, String?>(
        name: 'bind',
        jsonKey: 'bind',
        pointer: ZfaProgressNode.bindPointer,
        get: _getBind,
        set: _setBind,
      );

  static const ZorphyField<ZfaProgressNode, String> contractId =
      ZorphyField<ZfaProgressNode, String>(
        name: 'contractId',
        jsonKey: 'contractId',
        pointer: ZfaProgressNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static const ZorphyField<ZfaProgressNode, String?> visibleWhen =
      ZorphyField<ZfaProgressNode, String?>(
        name: 'visibleWhen',
        jsonKey: 'visibleWhen',
        pointer: ZfaProgressNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static const ZorphyField<ZfaProgressNode, UiStyle?> style =
      ZorphyField<ZfaProgressNode, UiStyle?>(
        name: 'style',
        jsonKey: 'style',
        pointer: ZfaProgressNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static final List<ZorphyField<ZfaProgressNode, Object?>> all =
      List.unmodifiable([
        value.asObject,
        indeterminate.asObject,
        alt.asObject,
        bind.asObject,
        contractId.asObject,
        visibleWhen.asObject,
        style.asObject,
      ]);

  static double? _getValue(ZfaProgressNode root) => root.value;

  static ZfaProgressNode _setValue(ZfaProgressNode root, double? value) =>
      root.copyWith(value: value);

  static bool? _getIndeterminate(ZfaProgressNode root) => root.indeterminate;

  static ZfaProgressNode _setIndeterminate(ZfaProgressNode root, bool? value) =>
      root.copyWith(indeterminate: value);

  static String? _getAlt(ZfaProgressNode root) => root.alt;

  static ZfaProgressNode _setAlt(ZfaProgressNode root, String? value) =>
      root.copyWith(alt: value);

  static String? _getBind(ZfaProgressNode root) => root.bind;

  static ZfaProgressNode _setBind(ZfaProgressNode root, String? value) =>
      root.copyWith(bind: value);

  static String _getContractId(ZfaProgressNode root) => root.contractId;

  static ZfaProgressNode _setContractId(ZfaProgressNode root, String value) =>
      root.copyWith(contractId: value);

  static String? _getVisibleWhen(ZfaProgressNode root) => root.visibleWhen;

  static ZfaProgressNode _setVisibleWhen(ZfaProgressNode root, String? value) =>
      root.copyWith(visibleWhen: value);

  static UiStyle? _getStyle(ZfaProgressNode root) => root.style;

  static ZfaProgressNode _setStyle(ZfaProgressNode root, UiStyle? value) =>
      root.copyWith(style: value);
}

/// Typed field descriptors over [InteractiveUiNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `InteractiveUiNodeFields.all`.
abstract final class InteractiveUiNodeFields {
  static const ZorphyField<InteractiveUiNode, bool> enabled =
      ZorphyField<InteractiveUiNode, bool>(
        name: 'enabled',
        jsonKey: 'enabled',
        pointer: InteractiveUiNode.enabledPointer,
        get: _getEnabled,
        set: _setEnabled,
      );

  static const ZorphyField<InteractiveUiNode, String?> enabledWhen =
      ZorphyField<InteractiveUiNode, String?>(
        name: 'enabledWhen',
        jsonKey: 'enabledWhen',
        pointer: InteractiveUiNode.enabledWhenPointer,
        get: _getEnabledWhen,
        set: _setEnabledWhen,
      );

  static const ZorphyField<InteractiveUiNode, String?> interactiveType =
      ZorphyField<InteractiveUiNode, String?>(
        name: 'interactiveType',
        jsonKey: 'interactiveType',
        pointer: InteractiveUiNode.interactiveTypePointer,
        get: _getInteractiveType,
        set: _setInteractiveType,
      );

  static const ZorphyField<InteractiveUiNode, String?> label =
      ZorphyField<InteractiveUiNode, String?>(
        name: 'label',
        jsonKey: 'label',
        pointer: InteractiveUiNode.labelPointer,
        get: _getLabel,
        set: _setLabel,
      );

  static const ZorphyField<InteractiveUiNode, String?> bind =
      ZorphyField<InteractiveUiNode, String?>(
        name: 'bind',
        jsonKey: 'bind',
        pointer: InteractiveUiNode.bindPointer,
        get: _getBind,
        set: _setBind,
      );

  static const ZorphyField<InteractiveUiNode, String?> valueType =
      ZorphyField<InteractiveUiNode, String?>(
        name: 'valueType',
        jsonKey: 'valueType',
        pointer: InteractiveUiNode.valueTypePointer,
        get: _getValueType,
        set: _setValueType,
      );

  static const ZorphyField<InteractiveUiNode, String?> variant =
      ZorphyField<InteractiveUiNode, String?>(
        name: 'variant',
        jsonKey: 'variant',
        pointer: InteractiveUiNode.variantPointer,
        get: _getVariant,
        set: _setVariant,
      );

  static const ZorphyField<InteractiveUiNode, String?> placeholder =
      ZorphyField<InteractiveUiNode, String?>(
        name: 'placeholder',
        jsonKey: 'placeholder',
        pointer: InteractiveUiNode.placeholderPointer,
        get: _getPlaceholder,
        set: _setPlaceholder,
      );

  static const ZorphyField<InteractiveUiNode, String?> helperText =
      ZorphyField<InteractiveUiNode, String?>(
        name: 'helperText',
        jsonKey: 'helperText',
        pointer: InteractiveUiNode.helperTextPointer,
        get: _getHelperText,
        set: _setHelperText,
      );

  static const ZorphyField<InteractiveUiNode, List<String>?> options =
      ZorphyField<InteractiveUiNode, List<String>?>(
        name: 'options',
        jsonKey: 'options',
        pointer: InteractiveUiNode.optionsPointer,
        get: _getOptions,
        set: _setOptions,
      );

  static const ZorphyField<InteractiveUiNode, double?> min =
      ZorphyField<InteractiveUiNode, double?>(
        name: 'min',
        jsonKey: 'min',
        pointer: InteractiveUiNode.minPointer,
        get: _getMin,
        set: _setMin,
      );

  static const ZorphyField<InteractiveUiNode, double?> max =
      ZorphyField<InteractiveUiNode, double?>(
        name: 'max',
        jsonKey: 'max',
        pointer: InteractiveUiNode.maxPointer,
        get: _getMax,
        set: _setMax,
      );

  static const ZorphyField<InteractiveUiNode, double?> step =
      ZorphyField<InteractiveUiNode, double?>(
        name: 'step',
        jsonKey: 'step',
        pointer: InteractiveUiNode.stepPointer,
        get: _getStep,
        set: _setStep,
      );

  static const ZorphyField<InteractiveUiNode, Map<String, Object?>?>
  onTapIntent = ZorphyField<InteractiveUiNode, Map<String, Object?>?>(
    name: 'onTapIntent',
    jsonKey: 'onTapIntent',
    pointer: InteractiveUiNode.onTapIntentPointer,
    get: _getOnTapIntent,
    set: _setOnTapIntent,
  );

  static const ZorphyField<InteractiveUiNode, Map<String, Object?>?>
  onSubmittedIntent = ZorphyField<InteractiveUiNode, Map<String, Object?>?>(
    name: 'onSubmittedIntent',
    jsonKey: 'onSubmittedIntent',
    pointer: InteractiveUiNode.onSubmittedIntentPointer,
    get: _getOnSubmittedIntent,
    set: _setOnSubmittedIntent,
  );

  static const ZorphyField<InteractiveUiNode, String> contractId =
      ZorphyField<InteractiveUiNode, String>(
        name: 'contractId',
        jsonKey: 'contractId',
        pointer: InteractiveUiNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static const ZorphyField<InteractiveUiNode, String?> visibleWhen =
      ZorphyField<InteractiveUiNode, String?>(
        name: 'visibleWhen',
        jsonKey: 'visibleWhen',
        pointer: InteractiveUiNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static const ZorphyField<InteractiveUiNode, UiStyle?> style =
      ZorphyField<InteractiveUiNode, UiStyle?>(
        name: 'style',
        jsonKey: 'style',
        pointer: InteractiveUiNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static final List<ZorphyField<InteractiveUiNode, Object?>> all =
      List.unmodifiable([
        enabled.asObject,
        enabledWhen.asObject,
        interactiveType.asObject,
        label.asObject,
        bind.asObject,
        valueType.asObject,
        variant.asObject,
        placeholder.asObject,
        helperText.asObject,
        options.asObject,
        min.asObject,
        max.asObject,
        step.asObject,
        onTapIntent.asObject,
        onSubmittedIntent.asObject,
        contractId.asObject,
        visibleWhen.asObject,
        style.asObject,
      ]);

  static bool _getEnabled(InteractiveUiNode root) => root.enabled;

  static InteractiveUiNode _setEnabled(InteractiveUiNode root, bool value) =>
      root.copyWith(enabled: value);

  static String? _getEnabledWhen(InteractiveUiNode root) => root.enabledWhen;

  static InteractiveUiNode _setEnabledWhen(
    InteractiveUiNode root,
    String? value,
  ) => root.copyWith(enabledWhen: value);

  static String? _getInteractiveType(InteractiveUiNode root) =>
      root.interactiveType;

  static InteractiveUiNode _setInteractiveType(
    InteractiveUiNode root,
    String? value,
  ) => root.copyWith(interactiveType: value);

  static String? _getLabel(InteractiveUiNode root) => root.label;

  static InteractiveUiNode _setLabel(InteractiveUiNode root, String? value) =>
      root.copyWith(label: value);

  static String? _getBind(InteractiveUiNode root) => root.bind;

  static InteractiveUiNode _setBind(InteractiveUiNode root, String? value) =>
      root.copyWith(bind: value);

  static String? _getValueType(InteractiveUiNode root) => root.valueType;

  static InteractiveUiNode _setValueType(
    InteractiveUiNode root,
    String? value,
  ) => root.copyWith(valueType: value);

  static String? _getVariant(InteractiveUiNode root) => root.variant;

  static InteractiveUiNode _setVariant(InteractiveUiNode root, String? value) =>
      root.copyWith(variant: value);

  static String? _getPlaceholder(InteractiveUiNode root) => root.placeholder;

  static InteractiveUiNode _setPlaceholder(
    InteractiveUiNode root,
    String? value,
  ) => root.copyWith(placeholder: value);

  static String? _getHelperText(InteractiveUiNode root) => root.helperText;

  static InteractiveUiNode _setHelperText(
    InteractiveUiNode root,
    String? value,
  ) => root.copyWith(helperText: value);

  static List<String>? _getOptions(InteractiveUiNode root) => root.options;

  static InteractiveUiNode _setOptions(
    InteractiveUiNode root,
    List<String>? value,
  ) => root.copyWith(options: value);

  static double? _getMin(InteractiveUiNode root) => root.min;

  static InteractiveUiNode _setMin(InteractiveUiNode root, double? value) =>
      root.copyWith(min: value);

  static double? _getMax(InteractiveUiNode root) => root.max;

  static InteractiveUiNode _setMax(InteractiveUiNode root, double? value) =>
      root.copyWith(max: value);

  static double? _getStep(InteractiveUiNode root) => root.step;

  static InteractiveUiNode _setStep(InteractiveUiNode root, double? value) =>
      root.copyWith(step: value);

  static Map<String, Object?>? _getOnTapIntent(InteractiveUiNode root) =>
      root.onTapIntent;

  static InteractiveUiNode _setOnTapIntent(
    InteractiveUiNode root,
    Map<String, Object?>? value,
  ) => root.copyWith(onTapIntent: value);

  static Map<String, Object?>? _getOnSubmittedIntent(InteractiveUiNode root) =>
      root.onSubmittedIntent;

  static InteractiveUiNode _setOnSubmittedIntent(
    InteractiveUiNode root,
    Map<String, Object?>? value,
  ) => root.copyWith(onSubmittedIntent: value);

  static String _getContractId(InteractiveUiNode root) => root.contractId;

  static InteractiveUiNode _setContractId(
    InteractiveUiNode root,
    String value,
  ) => root.copyWith(contractId: value);

  static String? _getVisibleWhen(InteractiveUiNode root) => root.visibleWhen;

  static InteractiveUiNode _setVisibleWhen(
    InteractiveUiNode root,
    String? value,
  ) => root.copyWith(visibleWhen: value);

  static UiStyle? _getStyle(InteractiveUiNode root) => root.style;

  static InteractiveUiNode _setStyle(InteractiveUiNode root, UiStyle? value) =>
      root.copyWith(style: value);
}

/// Typed field descriptors over [CollectionUiNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `CollectionUiNodeFields.all`.
abstract final class CollectionUiNodeFields {
  static const ZorphyField<CollectionUiNode, List<UiNode>> items =
      ZorphyField<CollectionUiNode, List<UiNode>>(
        name: 'items',
        jsonKey: 'items',
        pointer: CollectionUiNode.itemsPointer,
        get: _getItems,
        set: _setItems,
      );

  static const ZorphyField<CollectionUiNode, String?> collectionType =
      ZorphyField<CollectionUiNode, String?>(
        name: 'collectionType',
        jsonKey: 'collectionType',
        pointer: CollectionUiNode.collectionTypePointer,
        get: _getCollectionType,
        set: _setCollectionType,
      );

  static const ZorphyField<CollectionUiNode, String?> bind =
      ZorphyField<CollectionUiNode, String?>(
        name: 'bind',
        jsonKey: 'bind',
        pointer: CollectionUiNode.bindPointer,
        get: _getBind,
        set: _setBind,
      );

  static const ZorphyField<CollectionUiNode, String?> entityType =
      ZorphyField<CollectionUiNode, String?>(
        name: 'entityType',
        jsonKey: 'entityType',
        pointer: CollectionUiNode.entityTypePointer,
        get: _getEntityType,
        set: _setEntityType,
      );

  static const ZorphyField<CollectionUiNode, UiNode?> itemTemplate =
      ZorphyField<CollectionUiNode, UiNode?>(
        name: 'itemTemplate',
        jsonKey: 'itemTemplate',
        pointer: CollectionUiNode.itemTemplatePointer,
        get: _getItemTemplate,
        set: _setItemTemplate,
      );

  static const ZorphyField<CollectionUiNode, List<String>?> columns =
      ZorphyField<CollectionUiNode, List<String>?>(
        name: 'columns',
        jsonKey: 'columns',
        pointer: CollectionUiNode.columnsPointer,
        get: _getColumns,
        set: _setColumns,
      );

  static const ZorphyField<CollectionUiNode, Map<String, Object?>?> sortIntent =
      ZorphyField<CollectionUiNode, Map<String, Object?>?>(
        name: 'sortIntent',
        jsonKey: 'sortIntent',
        pointer: CollectionUiNode.sortIntentPointer,
        get: _getSortIntent,
        set: _setSortIntent,
      );

  static const ZorphyField<CollectionUiNode, Map<String, Object?>?>
  onRowTapIntent = ZorphyField<CollectionUiNode, Map<String, Object?>?>(
    name: 'onRowTapIntent',
    jsonKey: 'onRowTapIntent',
    pointer: CollectionUiNode.onRowTapIntentPointer,
    get: _getOnRowTapIntent,
    set: _setOnRowTapIntent,
  );

  static const ZorphyField<CollectionUiNode, String> contractId =
      ZorphyField<CollectionUiNode, String>(
        name: 'contractId',
        jsonKey: 'contractId',
        pointer: CollectionUiNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static const ZorphyField<CollectionUiNode, String?> visibleWhen =
      ZorphyField<CollectionUiNode, String?>(
        name: 'visibleWhen',
        jsonKey: 'visibleWhen',
        pointer: CollectionUiNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static const ZorphyField<CollectionUiNode, UiStyle?> style =
      ZorphyField<CollectionUiNode, UiStyle?>(
        name: 'style',
        jsonKey: 'style',
        pointer: CollectionUiNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static final List<ZorphyField<CollectionUiNode, Object?>> all =
      List.unmodifiable([
        items.asObject,
        collectionType.asObject,
        bind.asObject,
        entityType.asObject,
        itemTemplate.asObject,
        columns.asObject,
        sortIntent.asObject,
        onRowTapIntent.asObject,
        contractId.asObject,
        visibleWhen.asObject,
        style.asObject,
      ]);

  static List<UiNode> _getItems(CollectionUiNode root) => root.items;

  static CollectionUiNode _setItems(
    CollectionUiNode root,
    List<UiNode> value,
  ) => root.copyWith(items: value);

  static String? _getCollectionType(CollectionUiNode root) =>
      root.collectionType;

  static CollectionUiNode _setCollectionType(
    CollectionUiNode root,
    String? value,
  ) => root.copyWith(collectionType: value);

  static String? _getBind(CollectionUiNode root) => root.bind;

  static CollectionUiNode _setBind(CollectionUiNode root, String? value) =>
      root.copyWith(bind: value);

  static String? _getEntityType(CollectionUiNode root) => root.entityType;

  static CollectionUiNode _setEntityType(
    CollectionUiNode root,
    String? value,
  ) => root.copyWith(entityType: value);

  static UiNode? _getItemTemplate(CollectionUiNode root) => root.itemTemplate;

  static CollectionUiNode _setItemTemplate(
    CollectionUiNode root,
    UiNode? value,
  ) => root.copyWith(itemTemplate: value);

  static List<String>? _getColumns(CollectionUiNode root) => root.columns;

  static CollectionUiNode _setColumns(
    CollectionUiNode root,
    List<String>? value,
  ) => root.copyWith(columns: value);

  static Map<String, Object?>? _getSortIntent(CollectionUiNode root) =>
      root.sortIntent;

  static CollectionUiNode _setSortIntent(
    CollectionUiNode root,
    Map<String, Object?>? value,
  ) => root.copyWith(sortIntent: value);

  static Map<String, Object?>? _getOnRowTapIntent(CollectionUiNode root) =>
      root.onRowTapIntent;

  static CollectionUiNode _setOnRowTapIntent(
    CollectionUiNode root,
    Map<String, Object?>? value,
  ) => root.copyWith(onRowTapIntent: value);

  static String _getContractId(CollectionUiNode root) => root.contractId;

  static CollectionUiNode _setContractId(CollectionUiNode root, String value) =>
      root.copyWith(contractId: value);

  static String? _getVisibleWhen(CollectionUiNode root) => root.visibleWhen;

  static CollectionUiNode _setVisibleWhen(
    CollectionUiNode root,
    String? value,
  ) => root.copyWith(visibleWhen: value);

  static UiStyle? _getStyle(CollectionUiNode root) => root.style;

  static CollectionUiNode _setStyle(CollectionUiNode root, UiStyle? value) =>
      root.copyWith(style: value);
}

/// Typed field descriptors over [SlotUiNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `SlotUiNodeFields.all`.
abstract final class SlotUiNodeFields {
  static const ZorphyField<SlotUiNode, String> slotName =
      ZorphyField<SlotUiNode, String>(
        name: 'slotName',
        jsonKey: 'slotName',
        pointer: SlotUiNode.slotNamePointer,
        get: _getSlotName,
        set: _setSlotName,
      );

  static const ZorphyField<SlotUiNode, Map<String, Object?>?> slotParams =
      ZorphyField<SlotUiNode, Map<String, Object?>?>(
        name: 'slotParams',
        jsonKey: 'slotParams',
        pointer: SlotUiNode.slotParamsPointer,
        get: _getSlotParams,
        set: _setSlotParams,
      );

  static const ZorphyField<SlotUiNode, String> contractId =
      ZorphyField<SlotUiNode, String>(
        name: 'contractId',
        jsonKey: 'contractId',
        pointer: SlotUiNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static const ZorphyField<SlotUiNode, String?> visibleWhen =
      ZorphyField<SlotUiNode, String?>(
        name: 'visibleWhen',
        jsonKey: 'visibleWhen',
        pointer: SlotUiNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static const ZorphyField<SlotUiNode, UiStyle?> style =
      ZorphyField<SlotUiNode, UiStyle?>(
        name: 'style',
        jsonKey: 'style',
        pointer: SlotUiNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static final List<ZorphyField<SlotUiNode, Object?>> all = List.unmodifiable([
    slotName.asObject,
    slotParams.asObject,
    contractId.asObject,
    visibleWhen.asObject,
    style.asObject,
  ]);

  static String _getSlotName(SlotUiNode root) => root.slotName;

  static SlotUiNode _setSlotName(SlotUiNode root, String value) =>
      root.copyWith(slotName: value);

  static Map<String, Object?>? _getSlotParams(SlotUiNode root) =>
      root.slotParams;

  static SlotUiNode _setSlotParams(
    SlotUiNode root,
    Map<String, Object?>? value,
  ) => root.copyWith(slotParams: value);

  static String _getContractId(SlotUiNode root) => root.contractId;

  static SlotUiNode _setContractId(SlotUiNode root, String value) =>
      root.copyWith(contractId: value);

  static String? _getVisibleWhen(SlotUiNode root) => root.visibleWhen;

  static SlotUiNode _setVisibleWhen(SlotUiNode root, String? value) =>
      root.copyWith(visibleWhen: value);

  static UiStyle? _getStyle(SlotUiNode root) => root.style;

  static SlotUiNode _setStyle(SlotUiNode root, UiStyle? value) =>
      root.copyWith(style: value);
}

/// Typed field descriptors over [AsyncBoundaryUiNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `AsyncBoundaryUiNodeFields.all`.
abstract final class AsyncBoundaryUiNodeFields {
  static const ZorphyField<AsyncBoundaryUiNode, String> bind =
      ZorphyField<AsyncBoundaryUiNode, String>(
        name: 'bind',
        jsonKey: 'bind',
        pointer: AsyncBoundaryUiNode.bindPointer,
        get: _getBind,
        set: _setBind,
      );

  static const ZorphyField<AsyncBoundaryUiNode, UiNode?> loadingNode =
      ZorphyField<AsyncBoundaryUiNode, UiNode?>(
        name: 'loadingNode',
        jsonKey: 'loadingNode',
        pointer: AsyncBoundaryUiNode.loadingNodePointer,
        get: _getLoadingNode,
        set: _setLoadingNode,
      );

  static const ZorphyField<AsyncBoundaryUiNode, UiNode?> errorNode =
      ZorphyField<AsyncBoundaryUiNode, UiNode?>(
        name: 'errorNode',
        jsonKey: 'errorNode',
        pointer: AsyncBoundaryUiNode.errorNodePointer,
        get: _getErrorNode,
        set: _setErrorNode,
      );

  static const ZorphyField<AsyncBoundaryUiNode, UiNode?> contentNode =
      ZorphyField<AsyncBoundaryUiNode, UiNode?>(
        name: 'contentNode',
        jsonKey: 'contentNode',
        pointer: AsyncBoundaryUiNode.contentNodePointer,
        get: _getContentNode,
        set: _setContentNode,
      );

  static const ZorphyField<AsyncBoundaryUiNode, Map<String, Object?>?>
  retryIntent = ZorphyField<AsyncBoundaryUiNode, Map<String, Object?>?>(
    name: 'retryIntent',
    jsonKey: 'retryIntent',
    pointer: AsyncBoundaryUiNode.retryIntentPointer,
    get: _getRetryIntent,
    set: _setRetryIntent,
  );

  static const ZorphyField<AsyncBoundaryUiNode, String> contractId =
      ZorphyField<AsyncBoundaryUiNode, String>(
        name: 'contractId',
        jsonKey: 'contractId',
        pointer: AsyncBoundaryUiNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static const ZorphyField<AsyncBoundaryUiNode, String?> visibleWhen =
      ZorphyField<AsyncBoundaryUiNode, String?>(
        name: 'visibleWhen',
        jsonKey: 'visibleWhen',
        pointer: AsyncBoundaryUiNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static const ZorphyField<AsyncBoundaryUiNode, UiStyle?> style =
      ZorphyField<AsyncBoundaryUiNode, UiStyle?>(
        name: 'style',
        jsonKey: 'style',
        pointer: AsyncBoundaryUiNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static final List<ZorphyField<AsyncBoundaryUiNode, Object?>> all =
      List.unmodifiable([
        bind.asObject,
        loadingNode.asObject,
        errorNode.asObject,
        contentNode.asObject,
        retryIntent.asObject,
        contractId.asObject,
        visibleWhen.asObject,
        style.asObject,
      ]);

  static String _getBind(AsyncBoundaryUiNode root) => root.bind;

  static AsyncBoundaryUiNode _setBind(AsyncBoundaryUiNode root, String value) =>
      root.copyWith(bind: value);

  static UiNode? _getLoadingNode(AsyncBoundaryUiNode root) => root.loadingNode;

  static AsyncBoundaryUiNode _setLoadingNode(
    AsyncBoundaryUiNode root,
    UiNode? value,
  ) => root.copyWith(loadingNode: value);

  static UiNode? _getErrorNode(AsyncBoundaryUiNode root) => root.errorNode;

  static AsyncBoundaryUiNode _setErrorNode(
    AsyncBoundaryUiNode root,
    UiNode? value,
  ) => root.copyWith(errorNode: value);

  static UiNode? _getContentNode(AsyncBoundaryUiNode root) => root.contentNode;

  static AsyncBoundaryUiNode _setContentNode(
    AsyncBoundaryUiNode root,
    UiNode? value,
  ) => root.copyWith(contentNode: value);

  static Map<String, Object?>? _getRetryIntent(AsyncBoundaryUiNode root) =>
      root.retryIntent;

  static AsyncBoundaryUiNode _setRetryIntent(
    AsyncBoundaryUiNode root,
    Map<String, Object?>? value,
  ) => root.copyWith(retryIntent: value);

  static String _getContractId(AsyncBoundaryUiNode root) => root.contractId;

  static AsyncBoundaryUiNode _setContractId(
    AsyncBoundaryUiNode root,
    String value,
  ) => root.copyWith(contractId: value);

  static String? _getVisibleWhen(AsyncBoundaryUiNode root) => root.visibleWhen;

  static AsyncBoundaryUiNode _setVisibleWhen(
    AsyncBoundaryUiNode root,
    String? value,
  ) => root.copyWith(visibleWhen: value);

  static UiStyle? _getStyle(AsyncBoundaryUiNode root) => root.style;

  static AsyncBoundaryUiNode _setStyle(
    AsyncBoundaryUiNode root,
    UiStyle? value,
  ) => root.copyWith(style: value);
}

/// The reflection-free value descriptor for [ZfaColumnNode] (arrrrny/zorphy#1167).
final class _ZfaColumnNodeDescriptor
    implements ZorphyValueDescriptor<ZfaColumnNode> {
  const _ZfaColumnNodeDescriptor._();

  String get typeName {
    return 'ZfaColumnNode';
  }

  List<Field<ZfaColumnNode, Object?>> get fields {
    return [
      Field<ZfaColumnNode, Object?>(
        'mainAxisAlignment',
        (entity) => entity.mainAxisAlignment,
        (entity, value) => entity.copyWith(mainAxisAlignment: value as String?),
      ),
      Field<ZfaColumnNode, Object?>(
        'crossAxisAlignment',
        (entity) => entity.crossAxisAlignment,
        (entity, value) =>
            entity.copyWith(crossAxisAlignment: value as String?),
      ),
      Field<ZfaColumnNode, Object?>(
        'children',
        (entity) => entity.children,
        (entity, value) => entity.copyWith(children: value as List<UiNode>),
      ),
      Field<ZfaColumnNode, Object?>(
        'gap',
        (entity) => entity.gap,
        (entity, value) => entity.copyWith(gap: value as double?),
      ),
      Field<ZfaColumnNode, Object?>(
        'flex',
        (entity) => entity.flex,
        (entity, value) => entity.copyWith(flex: value as int?),
      ),
      Field<ZfaColumnNode, Object?>(
        'padding',
        (entity) => entity.padding,
        (entity, value) => entity.copyWith(padding: value as double?),
      ),
      Field<ZfaColumnNode, Object?>(
        'contractId',
        (entity) => entity.contractId,
        (entity, value) => entity.copyWith(contractId: value as String),
      ),
      Field<ZfaColumnNode, Object?>(
        'visibleWhen',
        (entity) => entity.visibleWhen,
        (entity, value) => entity.copyWith(visibleWhen: value as String?),
      ),
      Field<ZfaColumnNode, Object?>(
        'style',
        (entity) => entity.style,
        (entity, value) => entity.copyWith(style: value as UiStyle?),
      ),
    ];
  }

  Map<String, Object?> toWire(ZfaColumnNode entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ZfaColumnNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ZfaColumnNode.fromWire(raw, mode: mode);
  }

  Field<ZfaColumnNode, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}

/// The reflection-free value descriptor for [ZfaRowNode] (arrrrny/zorphy#1167).
final class _ZfaRowNodeDescriptor implements ZorphyValueDescriptor<ZfaRowNode> {
  const _ZfaRowNodeDescriptor._();

  String get typeName {
    return 'ZfaRowNode';
  }

  List<Field<ZfaRowNode, Object?>> get fields {
    return [
      Field<ZfaRowNode, Object?>(
        'mainAxisAlignment',
        (entity) => entity.mainAxisAlignment,
        (entity, value) => entity.copyWith(mainAxisAlignment: value as String?),
      ),
      Field<ZfaRowNode, Object?>(
        'crossAxisAlignment',
        (entity) => entity.crossAxisAlignment,
        (entity, value) =>
            entity.copyWith(crossAxisAlignment: value as String?),
      ),
      Field<ZfaRowNode, Object?>(
        'children',
        (entity) => entity.children,
        (entity, value) => entity.copyWith(children: value as List<UiNode>),
      ),
      Field<ZfaRowNode, Object?>(
        'gap',
        (entity) => entity.gap,
        (entity, value) => entity.copyWith(gap: value as double?),
      ),
      Field<ZfaRowNode, Object?>(
        'flex',
        (entity) => entity.flex,
        (entity, value) => entity.copyWith(flex: value as int?),
      ),
      Field<ZfaRowNode, Object?>(
        'padding',
        (entity) => entity.padding,
        (entity, value) => entity.copyWith(padding: value as double?),
      ),
      Field<ZfaRowNode, Object?>(
        'contractId',
        (entity) => entity.contractId,
        (entity, value) => entity.copyWith(contractId: value as String),
      ),
      Field<ZfaRowNode, Object?>(
        'visibleWhen',
        (entity) => entity.visibleWhen,
        (entity, value) => entity.copyWith(visibleWhen: value as String?),
      ),
      Field<ZfaRowNode, Object?>(
        'style',
        (entity) => entity.style,
        (entity, value) => entity.copyWith(style: value as UiStyle?),
      ),
    ];
  }

  Map<String, Object?> toWire(ZfaRowNode entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ZfaRowNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ZfaRowNode.fromWire(raw, mode: mode);
  }

  Field<ZfaRowNode, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}

/// The reflection-free value descriptor for [ZfaStackNode] (arrrrny/zorphy#1167).
final class _ZfaStackNodeDescriptor
    implements ZorphyValueDescriptor<ZfaStackNode> {
  const _ZfaStackNodeDescriptor._();

  String get typeName {
    return 'ZfaStackNode';
  }

  List<Field<ZfaStackNode, Object?>> get fields {
    return [
      Field<ZfaStackNode, Object?>(
        'alignment',
        (entity) => entity.alignment,
        (entity, value) => entity.copyWith(alignment: value as String?),
      ),
      Field<ZfaStackNode, Object?>(
        'fit',
        (entity) => entity.fit,
        (entity, value) => entity.copyWith(fit: value as String?),
      ),
      Field<ZfaStackNode, Object?>(
        'children',
        (entity) => entity.children,
        (entity, value) => entity.copyWith(children: value as List<UiNode>),
      ),
      Field<ZfaStackNode, Object?>(
        'gap',
        (entity) => entity.gap,
        (entity, value) => entity.copyWith(gap: value as double?),
      ),
      Field<ZfaStackNode, Object?>(
        'flex',
        (entity) => entity.flex,
        (entity, value) => entity.copyWith(flex: value as int?),
      ),
      Field<ZfaStackNode, Object?>(
        'padding',
        (entity) => entity.padding,
        (entity, value) => entity.copyWith(padding: value as double?),
      ),
      Field<ZfaStackNode, Object?>(
        'contractId',
        (entity) => entity.contractId,
        (entity, value) => entity.copyWith(contractId: value as String),
      ),
      Field<ZfaStackNode, Object?>(
        'visibleWhen',
        (entity) => entity.visibleWhen,
        (entity, value) => entity.copyWith(visibleWhen: value as String?),
      ),
      Field<ZfaStackNode, Object?>(
        'style',
        (entity) => entity.style,
        (entity, value) => entity.copyWith(style: value as UiStyle?),
      ),
    ];
  }

  Map<String, Object?> toWire(ZfaStackNode entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ZfaStackNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ZfaStackNode.fromWire(raw, mode: mode);
  }

  Field<ZfaStackNode, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}

/// The reflection-free value descriptor for [ZfaGridNode] (arrrrny/zorphy#1167).
final class _ZfaGridNodeDescriptor
    implements ZorphyValueDescriptor<ZfaGridNode> {
  const _ZfaGridNodeDescriptor._();

  String get typeName {
    return 'ZfaGridNode';
  }

  List<Field<ZfaGridNode, Object?>> get fields {
    return [
      Field<ZfaGridNode, Object?>(
        'crossAxisCount',
        (entity) => entity.crossAxisCount,
        (entity, value) => entity.copyWith(crossAxisCount: value as int?),
      ),
      Field<ZfaGridNode, Object?>(
        'mainAxisSpacing',
        (entity) => entity.mainAxisSpacing,
        (entity, value) => entity.copyWith(mainAxisSpacing: value as double?),
      ),
      Field<ZfaGridNode, Object?>(
        'crossAxisSpacing',
        (entity) => entity.crossAxisSpacing,
        (entity, value) => entity.copyWith(crossAxisSpacing: value as double?),
      ),
      Field<ZfaGridNode, Object?>(
        'childAspectRatio',
        (entity) => entity.childAspectRatio,
        (entity, value) => entity.copyWith(childAspectRatio: value as double?),
      ),
      Field<ZfaGridNode, Object?>(
        'children',
        (entity) => entity.children,
        (entity, value) => entity.copyWith(children: value as List<UiNode>),
      ),
      Field<ZfaGridNode, Object?>(
        'gap',
        (entity) => entity.gap,
        (entity, value) => entity.copyWith(gap: value as double?),
      ),
      Field<ZfaGridNode, Object?>(
        'flex',
        (entity) => entity.flex,
        (entity, value) => entity.copyWith(flex: value as int?),
      ),
      Field<ZfaGridNode, Object?>(
        'padding',
        (entity) => entity.padding,
        (entity, value) => entity.copyWith(padding: value as double?),
      ),
      Field<ZfaGridNode, Object?>(
        'contractId',
        (entity) => entity.contractId,
        (entity, value) => entity.copyWith(contractId: value as String),
      ),
      Field<ZfaGridNode, Object?>(
        'visibleWhen',
        (entity) => entity.visibleWhen,
        (entity, value) => entity.copyWith(visibleWhen: value as String?),
      ),
      Field<ZfaGridNode, Object?>(
        'style',
        (entity) => entity.style,
        (entity, value) => entity.copyWith(style: value as UiStyle?),
      ),
    ];
  }

  Map<String, Object?> toWire(ZfaGridNode entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ZfaGridNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ZfaGridNode.fromWire(raw, mode: mode);
  }

  Field<ZfaGridNode, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}

/// The reflection-free value descriptor for [ZfaCardNode] (arrrrny/zorphy#1167).
final class _ZfaCardNodeDescriptor
    implements ZorphyValueDescriptor<ZfaCardNode> {
  const _ZfaCardNodeDescriptor._();

  String get typeName {
    return 'ZfaCardNode';
  }

  List<Field<ZfaCardNode, Object?>> get fields {
    return [
      Field<ZfaCardNode, Object?>(
        'elevation',
        (entity) => entity.elevation,
        (entity, value) => entity.copyWith(elevation: value as double?),
      ),
      Field<ZfaCardNode, Object?>(
        'children',
        (entity) => entity.children,
        (entity, value) => entity.copyWith(children: value as List<UiNode>),
      ),
      Field<ZfaCardNode, Object?>(
        'gap',
        (entity) => entity.gap,
        (entity, value) => entity.copyWith(gap: value as double?),
      ),
      Field<ZfaCardNode, Object?>(
        'flex',
        (entity) => entity.flex,
        (entity, value) => entity.copyWith(flex: value as int?),
      ),
      Field<ZfaCardNode, Object?>(
        'padding',
        (entity) => entity.padding,
        (entity, value) => entity.copyWith(padding: value as double?),
      ),
      Field<ZfaCardNode, Object?>(
        'contractId',
        (entity) => entity.contractId,
        (entity, value) => entity.copyWith(contractId: value as String),
      ),
      Field<ZfaCardNode, Object?>(
        'visibleWhen',
        (entity) => entity.visibleWhen,
        (entity, value) => entity.copyWith(visibleWhen: value as String?),
      ),
      Field<ZfaCardNode, Object?>(
        'style',
        (entity) => entity.style,
        (entity, value) => entity.copyWith(style: value as UiStyle?),
      ),
    ];
  }

  Map<String, Object?> toWire(ZfaCardNode entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ZfaCardNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ZfaCardNode.fromWire(raw, mode: mode);
  }

  Field<ZfaCardNode, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}

/// The reflection-free value descriptor for [ZfaScrollNode] (arrrrny/zorphy#1167).
final class _ZfaScrollNodeDescriptor
    implements ZorphyValueDescriptor<ZfaScrollNode> {
  const _ZfaScrollNodeDescriptor._();

  String get typeName {
    return 'ZfaScrollNode';
  }

  List<Field<ZfaScrollNode, Object?>> get fields {
    return [
      Field<ZfaScrollNode, Object?>(
        'axis',
        (entity) => entity.axis,
        (entity, value) => entity.copyWith(axis: value as String?),
      ),
      Field<ZfaScrollNode, Object?>(
        'children',
        (entity) => entity.children,
        (entity, value) => entity.copyWith(children: value as List<UiNode>),
      ),
      Field<ZfaScrollNode, Object?>(
        'gap',
        (entity) => entity.gap,
        (entity, value) => entity.copyWith(gap: value as double?),
      ),
      Field<ZfaScrollNode, Object?>(
        'flex',
        (entity) => entity.flex,
        (entity, value) => entity.copyWith(flex: value as int?),
      ),
      Field<ZfaScrollNode, Object?>(
        'padding',
        (entity) => entity.padding,
        (entity, value) => entity.copyWith(padding: value as double?),
      ),
      Field<ZfaScrollNode, Object?>(
        'contractId',
        (entity) => entity.contractId,
        (entity, value) => entity.copyWith(contractId: value as String),
      ),
      Field<ZfaScrollNode, Object?>(
        'visibleWhen',
        (entity) => entity.visibleWhen,
        (entity, value) => entity.copyWith(visibleWhen: value as String?),
      ),
      Field<ZfaScrollNode, Object?>(
        'style',
        (entity) => entity.style,
        (entity, value) => entity.copyWith(style: value as UiStyle?),
      ),
    ];
  }

  Map<String, Object?> toWire(ZfaScrollNode entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ZfaScrollNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ZfaScrollNode.fromWire(raw, mode: mode);
  }

  Field<ZfaScrollNode, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}

/// The reflection-free value descriptor for [ZfaResponsiveScaffoldNode] (arrrrny/zorphy#1167).
final class _ZfaResponsiveScaffoldNodeDescriptor
    implements ZorphyValueDescriptor<ZfaResponsiveScaffoldNode> {
  const _ZfaResponsiveScaffoldNodeDescriptor._();

  String get typeName {
    return 'ZfaResponsiveScaffoldNode';
  }

  List<Field<ZfaResponsiveScaffoldNode, Object?>> get fields {
    return [
      Field<ZfaResponsiveScaffoldNode, Object?>(
        'appBar',
        (entity) => entity.appBar,
        (entity, value) => entity.copyWith(appBar: value as UiNode?),
      ),
      Field<ZfaResponsiveScaffoldNode, Object?>(
        'body',
        (entity) => entity.body,
        (entity, value) => entity.copyWith(body: value as UiNode?),
      ),
      Field<ZfaResponsiveScaffoldNode, Object?>(
        'bottomBar',
        (entity) => entity.bottomBar,
        (entity, value) => entity.copyWith(bottomBar: value as UiNode?),
      ),
      Field<ZfaResponsiveScaffoldNode, Object?>(
        'drawer',
        (entity) => entity.drawer,
        (entity, value) => entity.copyWith(drawer: value as UiNode?),
      ),
      Field<ZfaResponsiveScaffoldNode, Object?>(
        'rail',
        (entity) => entity.rail,
        (entity, value) => entity.copyWith(rail: value as UiNode?),
      ),
      Field<ZfaResponsiveScaffoldNode, Object?>(
        'children',
        (entity) => entity.children,
        (entity, value) => entity.copyWith(children: value as List<UiNode>),
      ),
      Field<ZfaResponsiveScaffoldNode, Object?>(
        'gap',
        (entity) => entity.gap,
        (entity, value) => entity.copyWith(gap: value as double?),
      ),
      Field<ZfaResponsiveScaffoldNode, Object?>(
        'flex',
        (entity) => entity.flex,
        (entity, value) => entity.copyWith(flex: value as int?),
      ),
      Field<ZfaResponsiveScaffoldNode, Object?>(
        'padding',
        (entity) => entity.padding,
        (entity, value) => entity.copyWith(padding: value as double?),
      ),
      Field<ZfaResponsiveScaffoldNode, Object?>(
        'contractId',
        (entity) => entity.contractId,
        (entity, value) => entity.copyWith(contractId: value as String),
      ),
      Field<ZfaResponsiveScaffoldNode, Object?>(
        'visibleWhen',
        (entity) => entity.visibleWhen,
        (entity, value) => entity.copyWith(visibleWhen: value as String?),
      ),
      Field<ZfaResponsiveScaffoldNode, Object?>(
        'style',
        (entity) => entity.style,
        (entity, value) => entity.copyWith(style: value as UiStyle?),
      ),
    ];
  }

  Map<String, Object?> toWire(ZfaResponsiveScaffoldNode entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ZfaResponsiveScaffoldNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ZfaResponsiveScaffoldNode.fromWire(raw, mode: mode);
  }

  Field<ZfaResponsiveScaffoldNode, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}

/// The reflection-free value descriptor for [LayoutUiNode] (arrrrny/zorphy#1167).
final class _LayoutUiNodeDescriptor
    implements ZorphyValueDescriptor<LayoutUiNode> {
  const _LayoutUiNodeDescriptor._();

  String get typeName {
    return 'LayoutUiNode';
  }

  List<Field<LayoutUiNode, Object?>> get fields {
    return [
      Field<LayoutUiNode, Object?>(
        'children',
        (entity) => entity.children,
        (entity, value) => switch (entity) {
          ZfaColumnNode _node => _node.copyWith(
            children: value as List<UiNode>,
          ),
          ZfaRowNode _node => _node.copyWith(children: value as List<UiNode>),
          ZfaStackNode _node => _node.copyWith(children: value as List<UiNode>),
          ZfaGridNode _node => _node.copyWith(children: value as List<UiNode>),
          ZfaCardNode _node => _node.copyWith(children: value as List<UiNode>),
          ZfaScrollNode _node => _node.copyWith(
            children: value as List<UiNode>,
          ),
          ZfaResponsiveScaffoldNode _node => _node.copyWith(
            children: value as List<UiNode>,
          ),
        },
      ),
      Field<LayoutUiNode, Object?>(
        'gap',
        (entity) => entity.gap,
        (entity, value) => switch (entity) {
          ZfaColumnNode _node => _node.copyWith(gap: value as double?),
          ZfaRowNode _node => _node.copyWith(gap: value as double?),
          ZfaStackNode _node => _node.copyWith(gap: value as double?),
          ZfaGridNode _node => _node.copyWith(gap: value as double?),
          ZfaCardNode _node => _node.copyWith(gap: value as double?),
          ZfaScrollNode _node => _node.copyWith(gap: value as double?),
          ZfaResponsiveScaffoldNode _node => _node.copyWith(
            gap: value as double?,
          ),
        },
      ),
      Field<LayoutUiNode, Object?>(
        'flex',
        (entity) => entity.flex,
        (entity, value) => switch (entity) {
          ZfaColumnNode _node => _node.copyWith(flex: value as int?),
          ZfaRowNode _node => _node.copyWith(flex: value as int?),
          ZfaStackNode _node => _node.copyWith(flex: value as int?),
          ZfaGridNode _node => _node.copyWith(flex: value as int?),
          ZfaCardNode _node => _node.copyWith(flex: value as int?),
          ZfaScrollNode _node => _node.copyWith(flex: value as int?),
          ZfaResponsiveScaffoldNode _node => _node.copyWith(
            flex: value as int?,
          ),
        },
      ),
      Field<LayoutUiNode, Object?>(
        'padding',
        (entity) => entity.padding,
        (entity, value) => switch (entity) {
          ZfaColumnNode _node => _node.copyWith(padding: value as double?),
          ZfaRowNode _node => _node.copyWith(padding: value as double?),
          ZfaStackNode _node => _node.copyWith(padding: value as double?),
          ZfaGridNode _node => _node.copyWith(padding: value as double?),
          ZfaCardNode _node => _node.copyWith(padding: value as double?),
          ZfaScrollNode _node => _node.copyWith(padding: value as double?),
          ZfaResponsiveScaffoldNode _node => _node.copyWith(
            padding: value as double?,
          ),
        },
      ),
      Field<LayoutUiNode, Object?>(
        'contractId',
        (entity) => entity.contractId,
        (entity, value) => switch (entity) {
          ZfaColumnNode _node => _node.copyWith(contractId: value as String),
          ZfaRowNode _node => _node.copyWith(contractId: value as String),
          ZfaStackNode _node => _node.copyWith(contractId: value as String),
          ZfaGridNode _node => _node.copyWith(contractId: value as String),
          ZfaCardNode _node => _node.copyWith(contractId: value as String),
          ZfaScrollNode _node => _node.copyWith(contractId: value as String),
          ZfaResponsiveScaffoldNode _node => _node.copyWith(
            contractId: value as String,
          ),
        },
      ),
      Field<LayoutUiNode, Object?>(
        'visibleWhen',
        (entity) => entity.visibleWhen,
        (entity, value) => switch (entity) {
          ZfaColumnNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaRowNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaStackNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaGridNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaCardNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaScrollNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaResponsiveScaffoldNode _node => _node.copyWith(
            visibleWhen: value as String?,
          ),
        },
      ),
      Field<LayoutUiNode, Object?>(
        'style',
        (entity) => entity.style,
        (entity, value) => switch (entity) {
          ZfaColumnNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaRowNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaStackNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaGridNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaCardNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaScrollNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaResponsiveScaffoldNode _node => _node.copyWith(
            style: value as UiStyle?,
          ),
        },
      ),
    ];
  }

  Map<String, Object?> toWire(LayoutUiNode entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<LayoutUiNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return LayoutUiNode.fromWire(raw, mode: mode);
  }

  Field<LayoutUiNode, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}

/// The reflection-free value descriptor for [ZfaTextNode] (arrrrny/zorphy#1167).
final class _ZfaTextNodeDescriptor
    implements ZorphyValueDescriptor<ZfaTextNode> {
  const _ZfaTextNodeDescriptor._();

  String get typeName {
    return 'ZfaTextNode';
  }

  List<Field<ZfaTextNode, Object?>> get fields {
    return [
      Field<ZfaTextNode, Object?>(
        'text',
        (entity) => entity.text,
        (entity, value) => entity.copyWith(text: value as String?),
      ),
      Field<ZfaTextNode, Object?>(
        'template',
        (entity) => entity.template,
        (entity, value) => entity.copyWith(template: value as String?),
      ),
      Field<ZfaTextNode, Object?>(
        'bind',
        (entity) => entity.bind,
        (entity, value) => entity.copyWith(bind: value as String?),
      ),
      Field<ZfaTextNode, Object?>(
        'contractId',
        (entity) => entity.contractId,
        (entity, value) => entity.copyWith(contractId: value as String),
      ),
      Field<ZfaTextNode, Object?>(
        'visibleWhen',
        (entity) => entity.visibleWhen,
        (entity, value) => entity.copyWith(visibleWhen: value as String?),
      ),
      Field<ZfaTextNode, Object?>(
        'style',
        (entity) => entity.style,
        (entity, value) => entity.copyWith(style: value as UiStyle?),
      ),
    ];
  }

  Map<String, Object?> toWire(ZfaTextNode entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ZfaTextNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ZfaTextNode.fromWire(raw, mode: mode);
  }

  Field<ZfaTextNode, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}

/// The reflection-free value descriptor for [ZfaBadgeNode] (arrrrny/zorphy#1167).
final class _ZfaBadgeNodeDescriptor
    implements ZorphyValueDescriptor<ZfaBadgeNode> {
  const _ZfaBadgeNodeDescriptor._();

  String get typeName {
    return 'ZfaBadgeNode';
  }

  List<Field<ZfaBadgeNode, Object?>> get fields {
    return [
      Field<ZfaBadgeNode, Object?>(
        'text',
        (entity) => entity.text,
        (entity, value) => entity.copyWith(text: value as String?),
      ),
      Field<ZfaBadgeNode, Object?>(
        'variant',
        (entity) => entity.variant,
        (entity, value) => entity.copyWith(variant: value as String?),
      ),
      Field<ZfaBadgeNode, Object?>(
        'bind',
        (entity) => entity.bind,
        (entity, value) => entity.copyWith(bind: value as String?),
      ),
      Field<ZfaBadgeNode, Object?>(
        'contractId',
        (entity) => entity.contractId,
        (entity, value) => entity.copyWith(contractId: value as String),
      ),
      Field<ZfaBadgeNode, Object?>(
        'visibleWhen',
        (entity) => entity.visibleWhen,
        (entity, value) => entity.copyWith(visibleWhen: value as String?),
      ),
      Field<ZfaBadgeNode, Object?>(
        'style',
        (entity) => entity.style,
        (entity, value) => entity.copyWith(style: value as UiStyle?),
      ),
    ];
  }

  Map<String, Object?> toWire(ZfaBadgeNode entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ZfaBadgeNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ZfaBadgeNode.fromWire(raw, mode: mode);
  }

  Field<ZfaBadgeNode, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}

/// The reflection-free value descriptor for [ZfaImageNode] (arrrrny/zorphy#1167).
final class _ZfaImageNodeDescriptor
    implements ZorphyValueDescriptor<ZfaImageNode> {
  const _ZfaImageNodeDescriptor._();

  String get typeName {
    return 'ZfaImageNode';
  }

  List<Field<ZfaImageNode, Object?>> get fields {
    return [
      Field<ZfaImageNode, Object?>(
        'src',
        (entity) => entity.src,
        (entity, value) => entity.copyWith(src: value as String?),
      ),
      Field<ZfaImageNode, Object?>(
        'alt',
        (entity) => entity.alt,
        (entity, value) => entity.copyWith(alt: value as String?),
      ),
      Field<ZfaImageNode, Object?>(
        'fit',
        (entity) => entity.fit,
        (entity, value) => entity.copyWith(fit: value as String?),
      ),
      Field<ZfaImageNode, Object?>(
        'width',
        (entity) => entity.width,
        (entity, value) => entity.copyWith(width: value as double?),
      ),
      Field<ZfaImageNode, Object?>(
        'height',
        (entity) => entity.height,
        (entity, value) => entity.copyWith(height: value as double?),
      ),
      Field<ZfaImageNode, Object?>(
        'size',
        (entity) => entity.size,
        (entity, value) => entity.copyWith(size: value as double?),
      ),
      Field<ZfaImageNode, Object?>(
        'bind',
        (entity) => entity.bind,
        (entity, value) => entity.copyWith(bind: value as String?),
      ),
      Field<ZfaImageNode, Object?>(
        'contractId',
        (entity) => entity.contractId,
        (entity, value) => entity.copyWith(contractId: value as String),
      ),
      Field<ZfaImageNode, Object?>(
        'visibleWhen',
        (entity) => entity.visibleWhen,
        (entity, value) => entity.copyWith(visibleWhen: value as String?),
      ),
      Field<ZfaImageNode, Object?>(
        'style',
        (entity) => entity.style,
        (entity, value) => entity.copyWith(style: value as UiStyle?),
      ),
    ];
  }

  Map<String, Object?> toWire(ZfaImageNode entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ZfaImageNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ZfaImageNode.fromWire(raw, mode: mode);
  }

  Field<ZfaImageNode, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}

/// The reflection-free value descriptor for [ZfaPriceTagNode] (arrrrny/zorphy#1167).
final class _ZfaPriceTagNodeDescriptor
    implements ZorphyValueDescriptor<ZfaPriceTagNode> {
  const _ZfaPriceTagNodeDescriptor._();

  String get typeName {
    return 'ZfaPriceTagNode';
  }

  List<Field<ZfaPriceTagNode, Object?>> get fields {
    return [
      Field<ZfaPriceTagNode, Object?>(
        'price',
        (entity) => entity.price,
        (entity, value) => entity.copyWith(price: value as double?),
      ),
      Field<ZfaPriceTagNode, Object?>(
        'compareAtPrice',
        (entity) => entity.compareAtPrice,
        (entity, value) => entity.copyWith(compareAtPrice: value as double?),
      ),
      Field<ZfaPriceTagNode, Object?>(
        'currency',
        (entity) => entity.currency,
        (entity, value) => entity.copyWith(currency: value as String?),
      ),
      Field<ZfaPriceTagNode, Object?>(
        'compareAtBind',
        (entity) => entity.compareAtBind,
        (entity, value) => entity.copyWith(compareAtBind: value as String?),
      ),
      Field<ZfaPriceTagNode, Object?>(
        'bind',
        (entity) => entity.bind,
        (entity, value) => entity.copyWith(bind: value as String?),
      ),
      Field<ZfaPriceTagNode, Object?>(
        'contractId',
        (entity) => entity.contractId,
        (entity, value) => entity.copyWith(contractId: value as String),
      ),
      Field<ZfaPriceTagNode, Object?>(
        'visibleWhen',
        (entity) => entity.visibleWhen,
        (entity, value) => entity.copyWith(visibleWhen: value as String?),
      ),
      Field<ZfaPriceTagNode, Object?>(
        'style',
        (entity) => entity.style,
        (entity, value) => entity.copyWith(style: value as UiStyle?),
      ),
    ];
  }

  Map<String, Object?> toWire(ZfaPriceTagNode entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ZfaPriceTagNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ZfaPriceTagNode.fromWire(raw, mode: mode);
  }

  Field<ZfaPriceTagNode, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}

/// The reflection-free value descriptor for [ZfaIconNode] (arrrrny/zorphy#1167).
final class _ZfaIconNodeDescriptor
    implements ZorphyValueDescriptor<ZfaIconNode> {
  const _ZfaIconNodeDescriptor._();

  String get typeName {
    return 'ZfaIconNode';
  }

  List<Field<ZfaIconNode, Object?>> get fields {
    return [
      Field<ZfaIconNode, Object?>(
        'icon',
        (entity) => entity.icon,
        (entity, value) => entity.copyWith(icon: value as String?),
      ),
      Field<ZfaIconNode, Object?>(
        'text',
        (entity) => entity.text,
        (entity, value) => entity.copyWith(text: value as String?),
      ),
      Field<ZfaIconNode, Object?>(
        'variant',
        (entity) => entity.variant,
        (entity, value) => entity.copyWith(variant: value as String?),
      ),
      Field<ZfaIconNode, Object?>(
        'size',
        (entity) => entity.size,
        (entity, value) => entity.copyWith(size: value as double?),
      ),
      Field<ZfaIconNode, Object?>(
        'alt',
        (entity) => entity.alt,
        (entity, value) => entity.copyWith(alt: value as String?),
      ),
      Field<ZfaIconNode, Object?>(
        'bind',
        (entity) => entity.bind,
        (entity, value) => entity.copyWith(bind: value as String?),
      ),
      Field<ZfaIconNode, Object?>(
        'contractId',
        (entity) => entity.contractId,
        (entity, value) => entity.copyWith(contractId: value as String),
      ),
      Field<ZfaIconNode, Object?>(
        'visibleWhen',
        (entity) => entity.visibleWhen,
        (entity, value) => entity.copyWith(visibleWhen: value as String?),
      ),
      Field<ZfaIconNode, Object?>(
        'style',
        (entity) => entity.style,
        (entity, value) => entity.copyWith(style: value as UiStyle?),
      ),
    ];
  }

  Map<String, Object?> toWire(ZfaIconNode entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ZfaIconNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ZfaIconNode.fromWire(raw, mode: mode);
  }

  Field<ZfaIconNode, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}

/// The reflection-free value descriptor for [ZfaProgressNode] (arrrrny/zorphy#1167).
final class _ZfaProgressNodeDescriptor
    implements ZorphyValueDescriptor<ZfaProgressNode> {
  const _ZfaProgressNodeDescriptor._();

  String get typeName {
    return 'ZfaProgressNode';
  }

  List<Field<ZfaProgressNode, Object?>> get fields {
    return [
      Field<ZfaProgressNode, Object?>(
        'value',
        (entity) => entity.value,
        (entity, value) => entity.copyWith(value: value as double?),
      ),
      Field<ZfaProgressNode, Object?>(
        'indeterminate',
        (entity) => entity.indeterminate,
        (entity, value) => entity.copyWith(indeterminate: value as bool?),
      ),
      Field<ZfaProgressNode, Object?>(
        'alt',
        (entity) => entity.alt,
        (entity, value) => entity.copyWith(alt: value as String?),
      ),
      Field<ZfaProgressNode, Object?>(
        'bind',
        (entity) => entity.bind,
        (entity, value) => entity.copyWith(bind: value as String?),
      ),
      Field<ZfaProgressNode, Object?>(
        'contractId',
        (entity) => entity.contractId,
        (entity, value) => entity.copyWith(contractId: value as String),
      ),
      Field<ZfaProgressNode, Object?>(
        'visibleWhen',
        (entity) => entity.visibleWhen,
        (entity, value) => entity.copyWith(visibleWhen: value as String?),
      ),
      Field<ZfaProgressNode, Object?>(
        'style',
        (entity) => entity.style,
        (entity, value) => entity.copyWith(style: value as UiStyle?),
      ),
    ];
  }

  Map<String, Object?> toWire(ZfaProgressNode entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ZfaProgressNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ZfaProgressNode.fromWire(raw, mode: mode);
  }

  Field<ZfaProgressNode, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}

/// The reflection-free value descriptor for [DisplayUiNode] (arrrrny/zorphy#1167).
final class _DisplayUiNodeDescriptor
    implements ZorphyValueDescriptor<DisplayUiNode> {
  const _DisplayUiNodeDescriptor._();

  String get typeName {
    return 'DisplayUiNode';
  }

  List<Field<DisplayUiNode, Object?>> get fields {
    return [
      Field<DisplayUiNode, Object?>(
        'bind',
        (entity) => entity.bind,
        (entity, value) => switch (entity) {
          ZfaTextNode _node => _node.copyWith(bind: value as String?),
          ZfaBadgeNode _node => _node.copyWith(bind: value as String?),
          ZfaImageNode _node => _node.copyWith(bind: value as String?),
          ZfaPriceTagNode _node => _node.copyWith(bind: value as String?),
          ZfaIconNode _node => _node.copyWith(bind: value as String?),
          ZfaProgressNode _node => _node.copyWith(bind: value as String?),
        },
      ),
      Field<DisplayUiNode, Object?>(
        'contractId',
        (entity) => entity.contractId,
        (entity, value) => switch (entity) {
          ZfaTextNode _node => _node.copyWith(contractId: value as String),
          ZfaBadgeNode _node => _node.copyWith(contractId: value as String),
          ZfaImageNode _node => _node.copyWith(contractId: value as String),
          ZfaPriceTagNode _node => _node.copyWith(contractId: value as String),
          ZfaIconNode _node => _node.copyWith(contractId: value as String),
          ZfaProgressNode _node => _node.copyWith(contractId: value as String),
        },
      ),
      Field<DisplayUiNode, Object?>(
        'visibleWhen',
        (entity) => entity.visibleWhen,
        (entity, value) => switch (entity) {
          ZfaTextNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaBadgeNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaImageNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaPriceTagNode _node => _node.copyWith(
            visibleWhen: value as String?,
          ),
          ZfaIconNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaProgressNode _node => _node.copyWith(
            visibleWhen: value as String?,
          ),
        },
      ),
      Field<DisplayUiNode, Object?>(
        'style',
        (entity) => entity.style,
        (entity, value) => switch (entity) {
          ZfaTextNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaBadgeNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaImageNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaPriceTagNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaIconNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaProgressNode _node => _node.copyWith(style: value as UiStyle?),
        },
      ),
    ];
  }

  Map<String, Object?> toWire(DisplayUiNode entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<DisplayUiNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return DisplayUiNode.fromWire(raw, mode: mode);
  }

  Field<DisplayUiNode, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}

/// The reflection-free value descriptor for [InteractiveUiNode] (arrrrny/zorphy#1167).
final class _InteractiveUiNodeDescriptor
    implements ZorphyValueDescriptor<InteractiveUiNode> {
  const _InteractiveUiNodeDescriptor._();

  String get typeName {
    return 'InteractiveUiNode';
  }

  List<Field<InteractiveUiNode, Object?>> get fields {
    return [
      Field<InteractiveUiNode, Object?>(
        'enabled',
        (entity) => entity.enabled,
        (entity, value) => entity.copyWith(enabled: value as bool),
      ),
      Field<InteractiveUiNode, Object?>(
        'enabledWhen',
        (entity) => entity.enabledWhen,
        (entity, value) => entity.copyWith(enabledWhen: value as String?),
      ),
      Field<InteractiveUiNode, Object?>(
        'interactiveType',
        (entity) => entity.interactiveType,
        (entity, value) => entity.copyWith(interactiveType: value as String?),
      ),
      Field<InteractiveUiNode, Object?>(
        'label',
        (entity) => entity.label,
        (entity, value) => entity.copyWith(label: value as String?),
      ),
      Field<InteractiveUiNode, Object?>(
        'bind',
        (entity) => entity.bind,
        (entity, value) => entity.copyWith(bind: value as String?),
      ),
      Field<InteractiveUiNode, Object?>(
        'valueType',
        (entity) => entity.valueType,
        (entity, value) => entity.copyWith(valueType: value as String?),
      ),
      Field<InteractiveUiNode, Object?>(
        'variant',
        (entity) => entity.variant,
        (entity, value) => entity.copyWith(variant: value as String?),
      ),
      Field<InteractiveUiNode, Object?>(
        'placeholder',
        (entity) => entity.placeholder,
        (entity, value) => entity.copyWith(placeholder: value as String?),
      ),
      Field<InteractiveUiNode, Object?>(
        'helperText',
        (entity) => entity.helperText,
        (entity, value) => entity.copyWith(helperText: value as String?),
      ),
      Field<InteractiveUiNode, Object?>(
        'options',
        (entity) => entity.options,
        (entity, value) => entity.copyWith(options: value as List<String>?),
      ),
      Field<InteractiveUiNode, Object?>(
        'min',
        (entity) => entity.min,
        (entity, value) => entity.copyWith(min: value as double?),
      ),
      Field<InteractiveUiNode, Object?>(
        'max',
        (entity) => entity.max,
        (entity, value) => entity.copyWith(max: value as double?),
      ),
      Field<InteractiveUiNode, Object?>(
        'step',
        (entity) => entity.step,
        (entity, value) => entity.copyWith(step: value as double?),
      ),
      Field<InteractiveUiNode, Object?>(
        'onTapIntent',
        (entity) => entity.onTapIntent,
        (entity, value) =>
            entity.copyWith(onTapIntent: value as Map<String, Object?>?),
      ),
      Field<InteractiveUiNode, Object?>(
        'onSubmittedIntent',
        (entity) => entity.onSubmittedIntent,
        (entity, value) =>
            entity.copyWith(onSubmittedIntent: value as Map<String, Object?>?),
      ),
      Field<InteractiveUiNode, Object?>(
        'contractId',
        (entity) => entity.contractId,
        (entity, value) => entity.copyWith(contractId: value as String),
      ),
      Field<InteractiveUiNode, Object?>(
        'visibleWhen',
        (entity) => entity.visibleWhen,
        (entity, value) => entity.copyWith(visibleWhen: value as String?),
      ),
      Field<InteractiveUiNode, Object?>(
        'style',
        (entity) => entity.style,
        (entity, value) => entity.copyWith(style: value as UiStyle?),
      ),
    ];
  }

  Map<String, Object?> toWire(InteractiveUiNode entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<InteractiveUiNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return InteractiveUiNode.fromWire(raw, mode: mode);
  }

  Field<InteractiveUiNode, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}

/// The reflection-free value descriptor for [CollectionUiNode] (arrrrny/zorphy#1167).
final class _CollectionUiNodeDescriptor
    implements ZorphyValueDescriptor<CollectionUiNode> {
  const _CollectionUiNodeDescriptor._();

  String get typeName {
    return 'CollectionUiNode';
  }

  List<Field<CollectionUiNode, Object?>> get fields {
    return [
      Field<CollectionUiNode, Object?>(
        'items',
        (entity) => entity.items,
        (entity, value) => entity.copyWith(items: value as List<UiNode>),
      ),
      Field<CollectionUiNode, Object?>(
        'collectionType',
        (entity) => entity.collectionType,
        (entity, value) => entity.copyWith(collectionType: value as String?),
      ),
      Field<CollectionUiNode, Object?>(
        'bind',
        (entity) => entity.bind,
        (entity, value) => entity.copyWith(bind: value as String?),
      ),
      Field<CollectionUiNode, Object?>(
        'entityType',
        (entity) => entity.entityType,
        (entity, value) => entity.copyWith(entityType: value as String?),
      ),
      Field<CollectionUiNode, Object?>(
        'itemTemplate',
        (entity) => entity.itemTemplate,
        (entity, value) => entity.copyWith(itemTemplate: value as UiNode?),
      ),
      Field<CollectionUiNode, Object?>(
        'columns',
        (entity) => entity.columns,
        (entity, value) => entity.copyWith(columns: value as List<String>?),
      ),
      Field<CollectionUiNode, Object?>(
        'sortIntent',
        (entity) => entity.sortIntent,
        (entity, value) =>
            entity.copyWith(sortIntent: value as Map<String, Object?>?),
      ),
      Field<CollectionUiNode, Object?>(
        'onRowTapIntent',
        (entity) => entity.onRowTapIntent,
        (entity, value) =>
            entity.copyWith(onRowTapIntent: value as Map<String, Object?>?),
      ),
      Field<CollectionUiNode, Object?>(
        'contractId',
        (entity) => entity.contractId,
        (entity, value) => entity.copyWith(contractId: value as String),
      ),
      Field<CollectionUiNode, Object?>(
        'visibleWhen',
        (entity) => entity.visibleWhen,
        (entity, value) => entity.copyWith(visibleWhen: value as String?),
      ),
      Field<CollectionUiNode, Object?>(
        'style',
        (entity) => entity.style,
        (entity, value) => entity.copyWith(style: value as UiStyle?),
      ),
    ];
  }

  Map<String, Object?> toWire(CollectionUiNode entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<CollectionUiNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return CollectionUiNode.fromWire(raw, mode: mode);
  }

  Field<CollectionUiNode, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}

/// The reflection-free value descriptor for [SlotUiNode] (arrrrny/zorphy#1167).
final class _SlotUiNodeDescriptor implements ZorphyValueDescriptor<SlotUiNode> {
  const _SlotUiNodeDescriptor._();

  String get typeName {
    return 'SlotUiNode';
  }

  List<Field<SlotUiNode, Object?>> get fields {
    return [
      Field<SlotUiNode, Object?>(
        'slotName',
        (entity) => entity.slotName,
        (entity, value) => entity.copyWith(slotName: value as String),
      ),
      Field<SlotUiNode, Object?>(
        'slotParams',
        (entity) => entity.slotParams,
        (entity, value) =>
            entity.copyWith(slotParams: value as Map<String, Object?>?),
      ),
      Field<SlotUiNode, Object?>(
        'contractId',
        (entity) => entity.contractId,
        (entity, value) => entity.copyWith(contractId: value as String),
      ),
      Field<SlotUiNode, Object?>(
        'visibleWhen',
        (entity) => entity.visibleWhen,
        (entity, value) => entity.copyWith(visibleWhen: value as String?),
      ),
      Field<SlotUiNode, Object?>(
        'style',
        (entity) => entity.style,
        (entity, value) => entity.copyWith(style: value as UiStyle?),
      ),
    ];
  }

  Map<String, Object?> toWire(SlotUiNode entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<SlotUiNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return SlotUiNode.fromWire(raw, mode: mode);
  }

  Field<SlotUiNode, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}

/// The reflection-free value descriptor for [AsyncBoundaryUiNode] (arrrrny/zorphy#1167).
final class _AsyncBoundaryUiNodeDescriptor
    implements ZorphyValueDescriptor<AsyncBoundaryUiNode> {
  const _AsyncBoundaryUiNodeDescriptor._();

  String get typeName {
    return 'AsyncBoundaryUiNode';
  }

  List<Field<AsyncBoundaryUiNode, Object?>> get fields {
    return [
      Field<AsyncBoundaryUiNode, Object?>(
        'bind',
        (entity) => entity.bind,
        (entity, value) => entity.copyWith(bind: value as String),
      ),
      Field<AsyncBoundaryUiNode, Object?>(
        'loadingNode',
        (entity) => entity.loadingNode,
        (entity, value) => entity.copyWith(loadingNode: value as UiNode?),
      ),
      Field<AsyncBoundaryUiNode, Object?>(
        'errorNode',
        (entity) => entity.errorNode,
        (entity, value) => entity.copyWith(errorNode: value as UiNode?),
      ),
      Field<AsyncBoundaryUiNode, Object?>(
        'contentNode',
        (entity) => entity.contentNode,
        (entity, value) => entity.copyWith(contentNode: value as UiNode?),
      ),
      Field<AsyncBoundaryUiNode, Object?>(
        'retryIntent',
        (entity) => entity.retryIntent,
        (entity, value) =>
            entity.copyWith(retryIntent: value as Map<String, Object?>?),
      ),
      Field<AsyncBoundaryUiNode, Object?>(
        'contractId',
        (entity) => entity.contractId,
        (entity, value) => entity.copyWith(contractId: value as String),
      ),
      Field<AsyncBoundaryUiNode, Object?>(
        'visibleWhen',
        (entity) => entity.visibleWhen,
        (entity, value) => entity.copyWith(visibleWhen: value as String?),
      ),
      Field<AsyncBoundaryUiNode, Object?>(
        'style',
        (entity) => entity.style,
        (entity, value) => entity.copyWith(style: value as UiStyle?),
      ),
    ];
  }

  Map<String, Object?> toWire(AsyncBoundaryUiNode entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<AsyncBoundaryUiNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return AsyncBoundaryUiNode.fromWire(raw, mode: mode);
  }

  Field<AsyncBoundaryUiNode, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}

/// The reflection-free value descriptor for [UiNode] (arrrrny/zorphy#1167).
final class _UiNodeDescriptor implements ZorphyValueDescriptor<UiNode> {
  const _UiNodeDescriptor._();

  String get typeName {
    return 'UiNode';
  }

  List<Field<UiNode, Object?>> get fields {
    return [
      Field<UiNode, Object?>(
        'contractId',
        (entity) => entity.contractId,
        (entity, value) => switch (entity) {
          ZfaColumnNode _node => _node.copyWith(contractId: value as String),
          ZfaRowNode _node => _node.copyWith(contractId: value as String),
          ZfaStackNode _node => _node.copyWith(contractId: value as String),
          ZfaGridNode _node => _node.copyWith(contractId: value as String),
          ZfaCardNode _node => _node.copyWith(contractId: value as String),
          ZfaScrollNode _node => _node.copyWith(contractId: value as String),
          ZfaResponsiveScaffoldNode _node => _node.copyWith(
            contractId: value as String,
          ),
          ZfaTextNode _node => _node.copyWith(contractId: value as String),
          ZfaBadgeNode _node => _node.copyWith(contractId: value as String),
          ZfaImageNode _node => _node.copyWith(contractId: value as String),
          ZfaPriceTagNode _node => _node.copyWith(contractId: value as String),
          ZfaIconNode _node => _node.copyWith(contractId: value as String),
          ZfaProgressNode _node => _node.copyWith(contractId: value as String),
          InteractiveUiNode _node => _node.copyWith(
            contractId: value as String,
          ),
          CollectionUiNode _node => _node.copyWith(contractId: value as String),
          SlotUiNode _node => _node.copyWith(contractId: value as String),
          AsyncBoundaryUiNode _node => _node.copyWith(
            contractId: value as String,
          ),
        },
      ),
      Field<UiNode, Object?>(
        'visibleWhen',
        (entity) => entity.visibleWhen,
        (entity, value) => switch (entity) {
          ZfaColumnNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaRowNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaStackNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaGridNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaCardNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaScrollNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaResponsiveScaffoldNode _node => _node.copyWith(
            visibleWhen: value as String?,
          ),
          ZfaTextNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaBadgeNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaImageNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaPriceTagNode _node => _node.copyWith(
            visibleWhen: value as String?,
          ),
          ZfaIconNode _node => _node.copyWith(visibleWhen: value as String?),
          ZfaProgressNode _node => _node.copyWith(
            visibleWhen: value as String?,
          ),
          InteractiveUiNode _node => _node.copyWith(
            visibleWhen: value as String?,
          ),
          CollectionUiNode _node => _node.copyWith(
            visibleWhen: value as String?,
          ),
          SlotUiNode _node => _node.copyWith(visibleWhen: value as String?),
          AsyncBoundaryUiNode _node => _node.copyWith(
            visibleWhen: value as String?,
          ),
        },
      ),
      Field<UiNode, Object?>(
        'style',
        (entity) => entity.style,
        (entity, value) => switch (entity) {
          ZfaColumnNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaRowNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaStackNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaGridNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaCardNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaScrollNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaResponsiveScaffoldNode _node => _node.copyWith(
            style: value as UiStyle?,
          ),
          ZfaTextNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaBadgeNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaImageNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaPriceTagNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaIconNode _node => _node.copyWith(style: value as UiStyle?),
          ZfaProgressNode _node => _node.copyWith(style: value as UiStyle?),
          InteractiveUiNode _node => _node.copyWith(style: value as UiStyle?),
          CollectionUiNode _node => _node.copyWith(style: value as UiStyle?),
          SlotUiNode _node => _node.copyWith(style: value as UiStyle?),
          AsyncBoundaryUiNode _node => _node.copyWith(style: value as UiStyle?),
        },
      ),
    ];
  }

  Map<String, Object?> toWire(UiNode entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<UiNode> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return UiNode.fromWire(raw, mode: mode);
  }

  Field<UiNode, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}

extension ZfaColumnNodeMorphing on ZfaColumnNode {
  ZfaRowNode changeToZfaRowNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaRowNode.fromTrusted(
      mainAxisAlignment: mainAxisAlignment ?? this.mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment ?? this.crossAxisAlignment,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaStackNode changeToZfaStackNode({
    String? alignment,
    String? fit,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaStackNode.fromTrusted(
      alignment: alignment,
      fit: fit,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaGridNode changeToZfaGridNode({
    int? crossAxisCount,
    double? mainAxisSpacing,
    double? crossAxisSpacing,
    double? childAspectRatio,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaGridNode.fromTrusted(
      crossAxisCount: crossAxisCount,
      mainAxisSpacing: mainAxisSpacing,
      crossAxisSpacing: crossAxisSpacing,
      childAspectRatio: childAspectRatio,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaCardNode changeToZfaCardNode({
    double? elevation,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaCardNode.fromTrusted(
      elevation: elevation,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaScrollNode changeToZfaScrollNode({
    String? axis,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaScrollNode.fromTrusted(
      axis: axis,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaResponsiveScaffoldNode changeToZfaResponsiveScaffoldNode({
    UiNode? appBar,
    UiNode? body,
    UiNode? bottomBar,
    UiNode? drawer,
    UiNode? rail,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaResponsiveScaffoldNode.fromTrusted(
      appBar: appBar,
      body: body,
      bottomBar: bottomBar,
      drawer: drawer,
      rail: rail,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaTextNode changeToZfaTextNode({
    String? text,
    String? template,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaTextNode.fromTrusted(
      text: text,
      template: template,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaBadgeNode changeToZfaBadgeNode({
    String? text,
    String? variant,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaBadgeNode.fromTrusted(
      text: text,
      variant: variant,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaImageNode changeToZfaImageNode({
    String? src,
    String? alt,
    String? fit,
    double? width,
    double? height,
    double? size,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaImageNode.fromTrusted(
      src: src,
      alt: alt,
      fit: fit,
      width: width,
      height: height,
      size: size,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaPriceTagNode changeToZfaPriceTagNode({
    double? price,
    double? compareAtPrice,
    String? currency,
    String? compareAtBind,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaPriceTagNode.fromTrusted(
      price: price,
      compareAtPrice: compareAtPrice,
      currency: currency,
      compareAtBind: compareAtBind,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaIconNode changeToZfaIconNode({
    String? icon,
    String? text,
    String? variant,
    double? size,
    String? alt,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaIconNode.fromTrusted(
      icon: icon,
      text: text,
      variant: variant,
      size: size,
      alt: alt,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaProgressNode changeToZfaProgressNode({
    double? value,
    bool? indeterminate,
    String? alt,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      alt: alt,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  InteractiveUiNode changeToInteractiveUiNode({
    required bool enabled,
    String? enabledWhen,
    String? interactiveType,
    String? label,
    String? bind,
    String? valueType,
    String? variant,
    String? placeholder,
    String? helperText,
    List<String>? options,
    double? min,
    double? max,
    double? step,
    Map<String, Object?>? onTapIntent,
    Map<String, Object?>? onSubmittedIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return InteractiveUiNode.fromTrusted(
      enabled: enabled,
      enabledWhen: enabledWhen,
      interactiveType: interactiveType,
      label: label,
      bind: bind,
      valueType: valueType,
      variant: variant,
      placeholder: placeholder,
      helperText: helperText,
      options: options,
      min: min,
      max: max,
      step: step,
      onTapIntent: onTapIntent,
      onSubmittedIntent: onSubmittedIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  CollectionUiNode changeToCollectionUiNode({
    required List<UiNode> items,
    String? collectionType,
    String? bind,
    String? entityType,
    UiNode? itemTemplate,
    List<String>? columns,
    Map<String, Object?>? sortIntent,
    Map<String, Object?>? onRowTapIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return CollectionUiNode.fromTrusted(
      items: items,
      collectionType: collectionType,
      bind: bind,
      entityType: entityType,
      itemTemplate: itemTemplate,
      columns: columns,
      sortIntent: sortIntent,
      onRowTapIntent: onRowTapIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  SlotUiNode changeToSlotUiNode({
    required String slotName,
    Map<String, Object?>? slotParams,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return SlotUiNode.fromTrusted(
      slotName: slotName,
      slotParams: slotParams,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  AsyncBoundaryUiNode changeToAsyncBoundaryUiNode({
    required String bind,
    UiNode? loadingNode,
    UiNode? errorNode,
    UiNode? contentNode,
    Map<String, Object?>? retryIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return AsyncBoundaryUiNode.fromTrusted(
      bind: bind,
      loadingNode: loadingNode,
      errorNode: errorNode,
      contentNode: contentNode,
      retryIntent: retryIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }
}

extension ZfaRowNodeMorphing on ZfaRowNode {
  ZfaColumnNode changeToZfaColumnNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaColumnNode.fromTrusted(
      mainAxisAlignment: mainAxisAlignment ?? this.mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment ?? this.crossAxisAlignment,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaStackNode changeToZfaStackNode({
    String? alignment,
    String? fit,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaStackNode.fromTrusted(
      alignment: alignment,
      fit: fit,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaGridNode changeToZfaGridNode({
    int? crossAxisCount,
    double? mainAxisSpacing,
    double? crossAxisSpacing,
    double? childAspectRatio,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaGridNode.fromTrusted(
      crossAxisCount: crossAxisCount,
      mainAxisSpacing: mainAxisSpacing,
      crossAxisSpacing: crossAxisSpacing,
      childAspectRatio: childAspectRatio,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaCardNode changeToZfaCardNode({
    double? elevation,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaCardNode.fromTrusted(
      elevation: elevation,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaScrollNode changeToZfaScrollNode({
    String? axis,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaScrollNode.fromTrusted(
      axis: axis,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaResponsiveScaffoldNode changeToZfaResponsiveScaffoldNode({
    UiNode? appBar,
    UiNode? body,
    UiNode? bottomBar,
    UiNode? drawer,
    UiNode? rail,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaResponsiveScaffoldNode.fromTrusted(
      appBar: appBar,
      body: body,
      bottomBar: bottomBar,
      drawer: drawer,
      rail: rail,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaTextNode changeToZfaTextNode({
    String? text,
    String? template,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaTextNode.fromTrusted(
      text: text,
      template: template,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaBadgeNode changeToZfaBadgeNode({
    String? text,
    String? variant,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaBadgeNode.fromTrusted(
      text: text,
      variant: variant,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaImageNode changeToZfaImageNode({
    String? src,
    String? alt,
    String? fit,
    double? width,
    double? height,
    double? size,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaImageNode.fromTrusted(
      src: src,
      alt: alt,
      fit: fit,
      width: width,
      height: height,
      size: size,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaPriceTagNode changeToZfaPriceTagNode({
    double? price,
    double? compareAtPrice,
    String? currency,
    String? compareAtBind,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaPriceTagNode.fromTrusted(
      price: price,
      compareAtPrice: compareAtPrice,
      currency: currency,
      compareAtBind: compareAtBind,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaIconNode changeToZfaIconNode({
    String? icon,
    String? text,
    String? variant,
    double? size,
    String? alt,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaIconNode.fromTrusted(
      icon: icon,
      text: text,
      variant: variant,
      size: size,
      alt: alt,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaProgressNode changeToZfaProgressNode({
    double? value,
    bool? indeterminate,
    String? alt,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      alt: alt,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  InteractiveUiNode changeToInteractiveUiNode({
    required bool enabled,
    String? enabledWhen,
    String? interactiveType,
    String? label,
    String? bind,
    String? valueType,
    String? variant,
    String? placeholder,
    String? helperText,
    List<String>? options,
    double? min,
    double? max,
    double? step,
    Map<String, Object?>? onTapIntent,
    Map<String, Object?>? onSubmittedIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return InteractiveUiNode.fromTrusted(
      enabled: enabled,
      enabledWhen: enabledWhen,
      interactiveType: interactiveType,
      label: label,
      bind: bind,
      valueType: valueType,
      variant: variant,
      placeholder: placeholder,
      helperText: helperText,
      options: options,
      min: min,
      max: max,
      step: step,
      onTapIntent: onTapIntent,
      onSubmittedIntent: onSubmittedIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  CollectionUiNode changeToCollectionUiNode({
    required List<UiNode> items,
    String? collectionType,
    String? bind,
    String? entityType,
    UiNode? itemTemplate,
    List<String>? columns,
    Map<String, Object?>? sortIntent,
    Map<String, Object?>? onRowTapIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return CollectionUiNode.fromTrusted(
      items: items,
      collectionType: collectionType,
      bind: bind,
      entityType: entityType,
      itemTemplate: itemTemplate,
      columns: columns,
      sortIntent: sortIntent,
      onRowTapIntent: onRowTapIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  SlotUiNode changeToSlotUiNode({
    required String slotName,
    Map<String, Object?>? slotParams,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return SlotUiNode.fromTrusted(
      slotName: slotName,
      slotParams: slotParams,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  AsyncBoundaryUiNode changeToAsyncBoundaryUiNode({
    required String bind,
    UiNode? loadingNode,
    UiNode? errorNode,
    UiNode? contentNode,
    Map<String, Object?>? retryIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return AsyncBoundaryUiNode.fromTrusted(
      bind: bind,
      loadingNode: loadingNode,
      errorNode: errorNode,
      contentNode: contentNode,
      retryIntent: retryIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }
}

extension ZfaStackNodeMorphing on ZfaStackNode {
  ZfaColumnNode changeToZfaColumnNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaColumnNode.fromTrusted(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaRowNode changeToZfaRowNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaRowNode.fromTrusted(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaGridNode changeToZfaGridNode({
    int? crossAxisCount,
    double? mainAxisSpacing,
    double? crossAxisSpacing,
    double? childAspectRatio,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaGridNode.fromTrusted(
      crossAxisCount: crossAxisCount,
      mainAxisSpacing: mainAxisSpacing,
      crossAxisSpacing: crossAxisSpacing,
      childAspectRatio: childAspectRatio,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaCardNode changeToZfaCardNode({
    double? elevation,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaCardNode.fromTrusted(
      elevation: elevation,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaScrollNode changeToZfaScrollNode({
    String? axis,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaScrollNode.fromTrusted(
      axis: axis,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaResponsiveScaffoldNode changeToZfaResponsiveScaffoldNode({
    UiNode? appBar,
    UiNode? body,
    UiNode? bottomBar,
    UiNode? drawer,
    UiNode? rail,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaResponsiveScaffoldNode.fromTrusted(
      appBar: appBar,
      body: body,
      bottomBar: bottomBar,
      drawer: drawer,
      rail: rail,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaTextNode changeToZfaTextNode({
    String? text,
    String? template,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaTextNode.fromTrusted(
      text: text,
      template: template,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaBadgeNode changeToZfaBadgeNode({
    String? text,
    String? variant,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaBadgeNode.fromTrusted(
      text: text,
      variant: variant,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaImageNode changeToZfaImageNode({
    String? src,
    String? alt,
    String? fit,
    double? width,
    double? height,
    double? size,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaImageNode.fromTrusted(
      src: src,
      alt: alt,
      fit: fit ?? this.fit,
      width: width,
      height: height,
      size: size,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaPriceTagNode changeToZfaPriceTagNode({
    double? price,
    double? compareAtPrice,
    String? currency,
    String? compareAtBind,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaPriceTagNode.fromTrusted(
      price: price,
      compareAtPrice: compareAtPrice,
      currency: currency,
      compareAtBind: compareAtBind,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaIconNode changeToZfaIconNode({
    String? icon,
    String? text,
    String? variant,
    double? size,
    String? alt,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaIconNode.fromTrusted(
      icon: icon,
      text: text,
      variant: variant,
      size: size,
      alt: alt,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaProgressNode changeToZfaProgressNode({
    double? value,
    bool? indeterminate,
    String? alt,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      alt: alt,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  InteractiveUiNode changeToInteractiveUiNode({
    required bool enabled,
    String? enabledWhen,
    String? interactiveType,
    String? label,
    String? bind,
    String? valueType,
    String? variant,
    String? placeholder,
    String? helperText,
    List<String>? options,
    double? min,
    double? max,
    double? step,
    Map<String, Object?>? onTapIntent,
    Map<String, Object?>? onSubmittedIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return InteractiveUiNode.fromTrusted(
      enabled: enabled,
      enabledWhen: enabledWhen,
      interactiveType: interactiveType,
      label: label,
      bind: bind,
      valueType: valueType,
      variant: variant,
      placeholder: placeholder,
      helperText: helperText,
      options: options,
      min: min,
      max: max,
      step: step,
      onTapIntent: onTapIntent,
      onSubmittedIntent: onSubmittedIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  CollectionUiNode changeToCollectionUiNode({
    required List<UiNode> items,
    String? collectionType,
    String? bind,
    String? entityType,
    UiNode? itemTemplate,
    List<String>? columns,
    Map<String, Object?>? sortIntent,
    Map<String, Object?>? onRowTapIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return CollectionUiNode.fromTrusted(
      items: items,
      collectionType: collectionType,
      bind: bind,
      entityType: entityType,
      itemTemplate: itemTemplate,
      columns: columns,
      sortIntent: sortIntent,
      onRowTapIntent: onRowTapIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  SlotUiNode changeToSlotUiNode({
    required String slotName,
    Map<String, Object?>? slotParams,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return SlotUiNode.fromTrusted(
      slotName: slotName,
      slotParams: slotParams,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  AsyncBoundaryUiNode changeToAsyncBoundaryUiNode({
    required String bind,
    UiNode? loadingNode,
    UiNode? errorNode,
    UiNode? contentNode,
    Map<String, Object?>? retryIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return AsyncBoundaryUiNode.fromTrusted(
      bind: bind,
      loadingNode: loadingNode,
      errorNode: errorNode,
      contentNode: contentNode,
      retryIntent: retryIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }
}

extension ZfaGridNodeMorphing on ZfaGridNode {
  ZfaColumnNode changeToZfaColumnNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaColumnNode.fromTrusted(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaRowNode changeToZfaRowNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaRowNode.fromTrusted(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaStackNode changeToZfaStackNode({
    String? alignment,
    String? fit,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaStackNode.fromTrusted(
      alignment: alignment,
      fit: fit,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaCardNode changeToZfaCardNode({
    double? elevation,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaCardNode.fromTrusted(
      elevation: elevation,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaScrollNode changeToZfaScrollNode({
    String? axis,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaScrollNode.fromTrusted(
      axis: axis,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaResponsiveScaffoldNode changeToZfaResponsiveScaffoldNode({
    UiNode? appBar,
    UiNode? body,
    UiNode? bottomBar,
    UiNode? drawer,
    UiNode? rail,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaResponsiveScaffoldNode.fromTrusted(
      appBar: appBar,
      body: body,
      bottomBar: bottomBar,
      drawer: drawer,
      rail: rail,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaTextNode changeToZfaTextNode({
    String? text,
    String? template,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaTextNode.fromTrusted(
      text: text,
      template: template,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaBadgeNode changeToZfaBadgeNode({
    String? text,
    String? variant,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaBadgeNode.fromTrusted(
      text: text,
      variant: variant,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaImageNode changeToZfaImageNode({
    String? src,
    String? alt,
    String? fit,
    double? width,
    double? height,
    double? size,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaImageNode.fromTrusted(
      src: src,
      alt: alt,
      fit: fit,
      width: width,
      height: height,
      size: size,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaPriceTagNode changeToZfaPriceTagNode({
    double? price,
    double? compareAtPrice,
    String? currency,
    String? compareAtBind,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaPriceTagNode.fromTrusted(
      price: price,
      compareAtPrice: compareAtPrice,
      currency: currency,
      compareAtBind: compareAtBind,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaIconNode changeToZfaIconNode({
    String? icon,
    String? text,
    String? variant,
    double? size,
    String? alt,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaIconNode.fromTrusted(
      icon: icon,
      text: text,
      variant: variant,
      size: size,
      alt: alt,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaProgressNode changeToZfaProgressNode({
    double? value,
    bool? indeterminate,
    String? alt,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      alt: alt,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  InteractiveUiNode changeToInteractiveUiNode({
    required bool enabled,
    String? enabledWhen,
    String? interactiveType,
    String? label,
    String? bind,
    String? valueType,
    String? variant,
    String? placeholder,
    String? helperText,
    List<String>? options,
    double? min,
    double? max,
    double? step,
    Map<String, Object?>? onTapIntent,
    Map<String, Object?>? onSubmittedIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return InteractiveUiNode.fromTrusted(
      enabled: enabled,
      enabledWhen: enabledWhen,
      interactiveType: interactiveType,
      label: label,
      bind: bind,
      valueType: valueType,
      variant: variant,
      placeholder: placeholder,
      helperText: helperText,
      options: options,
      min: min,
      max: max,
      step: step,
      onTapIntent: onTapIntent,
      onSubmittedIntent: onSubmittedIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  CollectionUiNode changeToCollectionUiNode({
    required List<UiNode> items,
    String? collectionType,
    String? bind,
    String? entityType,
    UiNode? itemTemplate,
    List<String>? columns,
    Map<String, Object?>? sortIntent,
    Map<String, Object?>? onRowTapIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return CollectionUiNode.fromTrusted(
      items: items,
      collectionType: collectionType,
      bind: bind,
      entityType: entityType,
      itemTemplate: itemTemplate,
      columns: columns,
      sortIntent: sortIntent,
      onRowTapIntent: onRowTapIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  SlotUiNode changeToSlotUiNode({
    required String slotName,
    Map<String, Object?>? slotParams,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return SlotUiNode.fromTrusted(
      slotName: slotName,
      slotParams: slotParams,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  AsyncBoundaryUiNode changeToAsyncBoundaryUiNode({
    required String bind,
    UiNode? loadingNode,
    UiNode? errorNode,
    UiNode? contentNode,
    Map<String, Object?>? retryIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return AsyncBoundaryUiNode.fromTrusted(
      bind: bind,
      loadingNode: loadingNode,
      errorNode: errorNode,
      contentNode: contentNode,
      retryIntent: retryIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }
}

extension ZfaCardNodeMorphing on ZfaCardNode {
  ZfaColumnNode changeToZfaColumnNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaColumnNode.fromTrusted(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaRowNode changeToZfaRowNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaRowNode.fromTrusted(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaStackNode changeToZfaStackNode({
    String? alignment,
    String? fit,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaStackNode.fromTrusted(
      alignment: alignment,
      fit: fit,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaGridNode changeToZfaGridNode({
    int? crossAxisCount,
    double? mainAxisSpacing,
    double? crossAxisSpacing,
    double? childAspectRatio,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaGridNode.fromTrusted(
      crossAxisCount: crossAxisCount,
      mainAxisSpacing: mainAxisSpacing,
      crossAxisSpacing: crossAxisSpacing,
      childAspectRatio: childAspectRatio,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaScrollNode changeToZfaScrollNode({
    String? axis,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaScrollNode.fromTrusted(
      axis: axis,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaResponsiveScaffoldNode changeToZfaResponsiveScaffoldNode({
    UiNode? appBar,
    UiNode? body,
    UiNode? bottomBar,
    UiNode? drawer,
    UiNode? rail,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaResponsiveScaffoldNode.fromTrusted(
      appBar: appBar,
      body: body,
      bottomBar: bottomBar,
      drawer: drawer,
      rail: rail,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaTextNode changeToZfaTextNode({
    String? text,
    String? template,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaTextNode.fromTrusted(
      text: text,
      template: template,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaBadgeNode changeToZfaBadgeNode({
    String? text,
    String? variant,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaBadgeNode.fromTrusted(
      text: text,
      variant: variant,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaImageNode changeToZfaImageNode({
    String? src,
    String? alt,
    String? fit,
    double? width,
    double? height,
    double? size,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaImageNode.fromTrusted(
      src: src,
      alt: alt,
      fit: fit,
      width: width,
      height: height,
      size: size,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaPriceTagNode changeToZfaPriceTagNode({
    double? price,
    double? compareAtPrice,
    String? currency,
    String? compareAtBind,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaPriceTagNode.fromTrusted(
      price: price,
      compareAtPrice: compareAtPrice,
      currency: currency,
      compareAtBind: compareAtBind,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaIconNode changeToZfaIconNode({
    String? icon,
    String? text,
    String? variant,
    double? size,
    String? alt,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaIconNode.fromTrusted(
      icon: icon,
      text: text,
      variant: variant,
      size: size,
      alt: alt,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaProgressNode changeToZfaProgressNode({
    double? value,
    bool? indeterminate,
    String? alt,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      alt: alt,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  InteractiveUiNode changeToInteractiveUiNode({
    required bool enabled,
    String? enabledWhen,
    String? interactiveType,
    String? label,
    String? bind,
    String? valueType,
    String? variant,
    String? placeholder,
    String? helperText,
    List<String>? options,
    double? min,
    double? max,
    double? step,
    Map<String, Object?>? onTapIntent,
    Map<String, Object?>? onSubmittedIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return InteractiveUiNode.fromTrusted(
      enabled: enabled,
      enabledWhen: enabledWhen,
      interactiveType: interactiveType,
      label: label,
      bind: bind,
      valueType: valueType,
      variant: variant,
      placeholder: placeholder,
      helperText: helperText,
      options: options,
      min: min,
      max: max,
      step: step,
      onTapIntent: onTapIntent,
      onSubmittedIntent: onSubmittedIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  CollectionUiNode changeToCollectionUiNode({
    required List<UiNode> items,
    String? collectionType,
    String? bind,
    String? entityType,
    UiNode? itemTemplate,
    List<String>? columns,
    Map<String, Object?>? sortIntent,
    Map<String, Object?>? onRowTapIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return CollectionUiNode.fromTrusted(
      items: items,
      collectionType: collectionType,
      bind: bind,
      entityType: entityType,
      itemTemplate: itemTemplate,
      columns: columns,
      sortIntent: sortIntent,
      onRowTapIntent: onRowTapIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  SlotUiNode changeToSlotUiNode({
    required String slotName,
    Map<String, Object?>? slotParams,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return SlotUiNode.fromTrusted(
      slotName: slotName,
      slotParams: slotParams,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  AsyncBoundaryUiNode changeToAsyncBoundaryUiNode({
    required String bind,
    UiNode? loadingNode,
    UiNode? errorNode,
    UiNode? contentNode,
    Map<String, Object?>? retryIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return AsyncBoundaryUiNode.fromTrusted(
      bind: bind,
      loadingNode: loadingNode,
      errorNode: errorNode,
      contentNode: contentNode,
      retryIntent: retryIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }
}

extension ZfaScrollNodeMorphing on ZfaScrollNode {
  ZfaColumnNode changeToZfaColumnNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaColumnNode.fromTrusted(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaRowNode changeToZfaRowNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaRowNode.fromTrusted(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaStackNode changeToZfaStackNode({
    String? alignment,
    String? fit,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaStackNode.fromTrusted(
      alignment: alignment,
      fit: fit,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaGridNode changeToZfaGridNode({
    int? crossAxisCount,
    double? mainAxisSpacing,
    double? crossAxisSpacing,
    double? childAspectRatio,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaGridNode.fromTrusted(
      crossAxisCount: crossAxisCount,
      mainAxisSpacing: mainAxisSpacing,
      crossAxisSpacing: crossAxisSpacing,
      childAspectRatio: childAspectRatio,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaCardNode changeToZfaCardNode({
    double? elevation,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaCardNode.fromTrusted(
      elevation: elevation,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaResponsiveScaffoldNode changeToZfaResponsiveScaffoldNode({
    UiNode? appBar,
    UiNode? body,
    UiNode? bottomBar,
    UiNode? drawer,
    UiNode? rail,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaResponsiveScaffoldNode.fromTrusted(
      appBar: appBar,
      body: body,
      bottomBar: bottomBar,
      drawer: drawer,
      rail: rail,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaTextNode changeToZfaTextNode({
    String? text,
    String? template,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaTextNode.fromTrusted(
      text: text,
      template: template,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaBadgeNode changeToZfaBadgeNode({
    String? text,
    String? variant,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaBadgeNode.fromTrusted(
      text: text,
      variant: variant,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaImageNode changeToZfaImageNode({
    String? src,
    String? alt,
    String? fit,
    double? width,
    double? height,
    double? size,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaImageNode.fromTrusted(
      src: src,
      alt: alt,
      fit: fit,
      width: width,
      height: height,
      size: size,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaPriceTagNode changeToZfaPriceTagNode({
    double? price,
    double? compareAtPrice,
    String? currency,
    String? compareAtBind,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaPriceTagNode.fromTrusted(
      price: price,
      compareAtPrice: compareAtPrice,
      currency: currency,
      compareAtBind: compareAtBind,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaIconNode changeToZfaIconNode({
    String? icon,
    String? text,
    String? variant,
    double? size,
    String? alt,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaIconNode.fromTrusted(
      icon: icon,
      text: text,
      variant: variant,
      size: size,
      alt: alt,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaProgressNode changeToZfaProgressNode({
    double? value,
    bool? indeterminate,
    String? alt,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      alt: alt,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  InteractiveUiNode changeToInteractiveUiNode({
    required bool enabled,
    String? enabledWhen,
    String? interactiveType,
    String? label,
    String? bind,
    String? valueType,
    String? variant,
    String? placeholder,
    String? helperText,
    List<String>? options,
    double? min,
    double? max,
    double? step,
    Map<String, Object?>? onTapIntent,
    Map<String, Object?>? onSubmittedIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return InteractiveUiNode.fromTrusted(
      enabled: enabled,
      enabledWhen: enabledWhen,
      interactiveType: interactiveType,
      label: label,
      bind: bind,
      valueType: valueType,
      variant: variant,
      placeholder: placeholder,
      helperText: helperText,
      options: options,
      min: min,
      max: max,
      step: step,
      onTapIntent: onTapIntent,
      onSubmittedIntent: onSubmittedIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  CollectionUiNode changeToCollectionUiNode({
    required List<UiNode> items,
    String? collectionType,
    String? bind,
    String? entityType,
    UiNode? itemTemplate,
    List<String>? columns,
    Map<String, Object?>? sortIntent,
    Map<String, Object?>? onRowTapIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return CollectionUiNode.fromTrusted(
      items: items,
      collectionType: collectionType,
      bind: bind,
      entityType: entityType,
      itemTemplate: itemTemplate,
      columns: columns,
      sortIntent: sortIntent,
      onRowTapIntent: onRowTapIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  SlotUiNode changeToSlotUiNode({
    required String slotName,
    Map<String, Object?>? slotParams,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return SlotUiNode.fromTrusted(
      slotName: slotName,
      slotParams: slotParams,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  AsyncBoundaryUiNode changeToAsyncBoundaryUiNode({
    required String bind,
    UiNode? loadingNode,
    UiNode? errorNode,
    UiNode? contentNode,
    Map<String, Object?>? retryIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return AsyncBoundaryUiNode.fromTrusted(
      bind: bind,
      loadingNode: loadingNode,
      errorNode: errorNode,
      contentNode: contentNode,
      retryIntent: retryIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }
}

extension ZfaResponsiveScaffoldNodeMorphing on ZfaResponsiveScaffoldNode {
  ZfaColumnNode changeToZfaColumnNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaColumnNode.fromTrusted(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaRowNode changeToZfaRowNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaRowNode.fromTrusted(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaStackNode changeToZfaStackNode({
    String? alignment,
    String? fit,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaStackNode.fromTrusted(
      alignment: alignment,
      fit: fit,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaGridNode changeToZfaGridNode({
    int? crossAxisCount,
    double? mainAxisSpacing,
    double? crossAxisSpacing,
    double? childAspectRatio,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaGridNode.fromTrusted(
      crossAxisCount: crossAxisCount,
      mainAxisSpacing: mainAxisSpacing,
      crossAxisSpacing: crossAxisSpacing,
      childAspectRatio: childAspectRatio,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaCardNode changeToZfaCardNode({
    double? elevation,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaCardNode.fromTrusted(
      elevation: elevation,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaScrollNode changeToZfaScrollNode({
    String? axis,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaScrollNode.fromTrusted(
      axis: axis,
      children: children,
      gap: gap ?? this.gap,
      flex: flex ?? this.flex,
      padding: padding ?? this.padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaTextNode changeToZfaTextNode({
    String? text,
    String? template,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaTextNode.fromTrusted(
      text: text,
      template: template,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaBadgeNode changeToZfaBadgeNode({
    String? text,
    String? variant,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaBadgeNode.fromTrusted(
      text: text,
      variant: variant,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaImageNode changeToZfaImageNode({
    String? src,
    String? alt,
    String? fit,
    double? width,
    double? height,
    double? size,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaImageNode.fromTrusted(
      src: src,
      alt: alt,
      fit: fit,
      width: width,
      height: height,
      size: size,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaPriceTagNode changeToZfaPriceTagNode({
    double? price,
    double? compareAtPrice,
    String? currency,
    String? compareAtBind,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaPriceTagNode.fromTrusted(
      price: price,
      compareAtPrice: compareAtPrice,
      currency: currency,
      compareAtBind: compareAtBind,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaIconNode changeToZfaIconNode({
    String? icon,
    String? text,
    String? variant,
    double? size,
    String? alt,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaIconNode.fromTrusted(
      icon: icon,
      text: text,
      variant: variant,
      size: size,
      alt: alt,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaProgressNode changeToZfaProgressNode({
    double? value,
    bool? indeterminate,
    String? alt,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      alt: alt,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  InteractiveUiNode changeToInteractiveUiNode({
    required bool enabled,
    String? enabledWhen,
    String? interactiveType,
    String? label,
    String? bind,
    String? valueType,
    String? variant,
    String? placeholder,
    String? helperText,
    List<String>? options,
    double? min,
    double? max,
    double? step,
    Map<String, Object?>? onTapIntent,
    Map<String, Object?>? onSubmittedIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return InteractiveUiNode.fromTrusted(
      enabled: enabled,
      enabledWhen: enabledWhen,
      interactiveType: interactiveType,
      label: label,
      bind: bind,
      valueType: valueType,
      variant: variant,
      placeholder: placeholder,
      helperText: helperText,
      options: options,
      min: min,
      max: max,
      step: step,
      onTapIntent: onTapIntent,
      onSubmittedIntent: onSubmittedIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  CollectionUiNode changeToCollectionUiNode({
    required List<UiNode> items,
    String? collectionType,
    String? bind,
    String? entityType,
    UiNode? itemTemplate,
    List<String>? columns,
    Map<String, Object?>? sortIntent,
    Map<String, Object?>? onRowTapIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return CollectionUiNode.fromTrusted(
      items: items,
      collectionType: collectionType,
      bind: bind,
      entityType: entityType,
      itemTemplate: itemTemplate,
      columns: columns,
      sortIntent: sortIntent,
      onRowTapIntent: onRowTapIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  SlotUiNode changeToSlotUiNode({
    required String slotName,
    Map<String, Object?>? slotParams,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return SlotUiNode.fromTrusted(
      slotName: slotName,
      slotParams: slotParams,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  AsyncBoundaryUiNode changeToAsyncBoundaryUiNode({
    required String bind,
    UiNode? loadingNode,
    UiNode? errorNode,
    UiNode? contentNode,
    Map<String, Object?>? retryIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return AsyncBoundaryUiNode.fromTrusted(
      bind: bind,
      loadingNode: loadingNode,
      errorNode: errorNode,
      contentNode: contentNode,
      retryIntent: retryIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }
}

extension ZfaTextNodeMorphing on ZfaTextNode {
  ZfaColumnNode changeToZfaColumnNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaColumnNode.fromTrusted(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaRowNode changeToZfaRowNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaRowNode.fromTrusted(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaStackNode changeToZfaStackNode({
    String? alignment,
    String? fit,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaStackNode.fromTrusted(
      alignment: alignment,
      fit: fit,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaGridNode changeToZfaGridNode({
    int? crossAxisCount,
    double? mainAxisSpacing,
    double? crossAxisSpacing,
    double? childAspectRatio,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaGridNode.fromTrusted(
      crossAxisCount: crossAxisCount,
      mainAxisSpacing: mainAxisSpacing,
      crossAxisSpacing: crossAxisSpacing,
      childAspectRatio: childAspectRatio,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaCardNode changeToZfaCardNode({
    double? elevation,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaCardNode.fromTrusted(
      elevation: elevation,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaScrollNode changeToZfaScrollNode({
    String? axis,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaScrollNode.fromTrusted(
      axis: axis,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaResponsiveScaffoldNode changeToZfaResponsiveScaffoldNode({
    UiNode? appBar,
    UiNode? body,
    UiNode? bottomBar,
    UiNode? drawer,
    UiNode? rail,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaResponsiveScaffoldNode.fromTrusted(
      appBar: appBar,
      body: body,
      bottomBar: bottomBar,
      drawer: drawer,
      rail: rail,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaBadgeNode changeToZfaBadgeNode({
    String? text,
    String? variant,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaBadgeNode.fromTrusted(
      text: text ?? this.text,
      variant: variant,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaImageNode changeToZfaImageNode({
    String? src,
    String? alt,
    String? fit,
    double? width,
    double? height,
    double? size,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaImageNode.fromTrusted(
      src: src,
      alt: alt,
      fit: fit,
      width: width,
      height: height,
      size: size,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaPriceTagNode changeToZfaPriceTagNode({
    double? price,
    double? compareAtPrice,
    String? currency,
    String? compareAtBind,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaPriceTagNode.fromTrusted(
      price: price,
      compareAtPrice: compareAtPrice,
      currency: currency,
      compareAtBind: compareAtBind,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaIconNode changeToZfaIconNode({
    String? icon,
    String? text,
    String? variant,
    double? size,
    String? alt,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaIconNode.fromTrusted(
      icon: icon,
      text: text ?? this.text,
      variant: variant,
      size: size,
      alt: alt,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaProgressNode changeToZfaProgressNode({
    double? value,
    bool? indeterminate,
    String? alt,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      alt: alt,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  InteractiveUiNode changeToInteractiveUiNode({
    required bool enabled,
    String? enabledWhen,
    String? interactiveType,
    String? label,
    String? bind,
    String? valueType,
    String? variant,
    String? placeholder,
    String? helperText,
    List<String>? options,
    double? min,
    double? max,
    double? step,
    Map<String, Object?>? onTapIntent,
    Map<String, Object?>? onSubmittedIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return InteractiveUiNode.fromTrusted(
      enabled: enabled,
      enabledWhen: enabledWhen,
      interactiveType: interactiveType,
      label: label,
      bind: bind ?? this.bind,
      valueType: valueType,
      variant: variant,
      placeholder: placeholder,
      helperText: helperText,
      options: options,
      min: min,
      max: max,
      step: step,
      onTapIntent: onTapIntent,
      onSubmittedIntent: onSubmittedIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  CollectionUiNode changeToCollectionUiNode({
    required List<UiNode> items,
    String? collectionType,
    String? bind,
    String? entityType,
    UiNode? itemTemplate,
    List<String>? columns,
    Map<String, Object?>? sortIntent,
    Map<String, Object?>? onRowTapIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return CollectionUiNode.fromTrusted(
      items: items,
      collectionType: collectionType,
      bind: bind ?? this.bind,
      entityType: entityType,
      itemTemplate: itemTemplate,
      columns: columns,
      sortIntent: sortIntent,
      onRowTapIntent: onRowTapIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  SlotUiNode changeToSlotUiNode({
    required String slotName,
    Map<String, Object?>? slotParams,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return SlotUiNode.fromTrusted(
      slotName: slotName,
      slotParams: slotParams,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  AsyncBoundaryUiNode changeToAsyncBoundaryUiNode({
    required String bind,
    UiNode? loadingNode,
    UiNode? errorNode,
    UiNode? contentNode,
    Map<String, Object?>? retryIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return AsyncBoundaryUiNode.fromTrusted(
      bind: bind,
      loadingNode: loadingNode,
      errorNode: errorNode,
      contentNode: contentNode,
      retryIntent: retryIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }
}

extension ZfaBadgeNodeMorphing on ZfaBadgeNode {
  ZfaColumnNode changeToZfaColumnNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaColumnNode.fromTrusted(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaRowNode changeToZfaRowNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaRowNode.fromTrusted(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaStackNode changeToZfaStackNode({
    String? alignment,
    String? fit,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaStackNode.fromTrusted(
      alignment: alignment,
      fit: fit,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaGridNode changeToZfaGridNode({
    int? crossAxisCount,
    double? mainAxisSpacing,
    double? crossAxisSpacing,
    double? childAspectRatio,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaGridNode.fromTrusted(
      crossAxisCount: crossAxisCount,
      mainAxisSpacing: mainAxisSpacing,
      crossAxisSpacing: crossAxisSpacing,
      childAspectRatio: childAspectRatio,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaCardNode changeToZfaCardNode({
    double? elevation,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaCardNode.fromTrusted(
      elevation: elevation,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaScrollNode changeToZfaScrollNode({
    String? axis,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaScrollNode.fromTrusted(
      axis: axis,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaResponsiveScaffoldNode changeToZfaResponsiveScaffoldNode({
    UiNode? appBar,
    UiNode? body,
    UiNode? bottomBar,
    UiNode? drawer,
    UiNode? rail,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaResponsiveScaffoldNode.fromTrusted(
      appBar: appBar,
      body: body,
      bottomBar: bottomBar,
      drawer: drawer,
      rail: rail,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaTextNode changeToZfaTextNode({
    String? text,
    String? template,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaTextNode.fromTrusted(
      text: text ?? this.text,
      template: template,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaImageNode changeToZfaImageNode({
    String? src,
    String? alt,
    String? fit,
    double? width,
    double? height,
    double? size,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaImageNode.fromTrusted(
      src: src,
      alt: alt,
      fit: fit,
      width: width,
      height: height,
      size: size,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaPriceTagNode changeToZfaPriceTagNode({
    double? price,
    double? compareAtPrice,
    String? currency,
    String? compareAtBind,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaPriceTagNode.fromTrusted(
      price: price,
      compareAtPrice: compareAtPrice,
      currency: currency,
      compareAtBind: compareAtBind,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaIconNode changeToZfaIconNode({
    String? icon,
    String? text,
    String? variant,
    double? size,
    String? alt,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaIconNode.fromTrusted(
      icon: icon,
      text: text ?? this.text,
      variant: variant ?? this.variant,
      size: size,
      alt: alt,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaProgressNode changeToZfaProgressNode({
    double? value,
    bool? indeterminate,
    String? alt,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      alt: alt,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  InteractiveUiNode changeToInteractiveUiNode({
    required bool enabled,
    String? enabledWhen,
    String? interactiveType,
    String? label,
    String? bind,
    String? valueType,
    String? variant,
    String? placeholder,
    String? helperText,
    List<String>? options,
    double? min,
    double? max,
    double? step,
    Map<String, Object?>? onTapIntent,
    Map<String, Object?>? onSubmittedIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return InteractiveUiNode.fromTrusted(
      enabled: enabled,
      enabledWhen: enabledWhen,
      interactiveType: interactiveType,
      label: label,
      bind: bind ?? this.bind,
      valueType: valueType,
      variant: variant ?? this.variant,
      placeholder: placeholder,
      helperText: helperText,
      options: options,
      min: min,
      max: max,
      step: step,
      onTapIntent: onTapIntent,
      onSubmittedIntent: onSubmittedIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  CollectionUiNode changeToCollectionUiNode({
    required List<UiNode> items,
    String? collectionType,
    String? bind,
    String? entityType,
    UiNode? itemTemplate,
    List<String>? columns,
    Map<String, Object?>? sortIntent,
    Map<String, Object?>? onRowTapIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return CollectionUiNode.fromTrusted(
      items: items,
      collectionType: collectionType,
      bind: bind ?? this.bind,
      entityType: entityType,
      itemTemplate: itemTemplate,
      columns: columns,
      sortIntent: sortIntent,
      onRowTapIntent: onRowTapIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  SlotUiNode changeToSlotUiNode({
    required String slotName,
    Map<String, Object?>? slotParams,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return SlotUiNode.fromTrusted(
      slotName: slotName,
      slotParams: slotParams,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  AsyncBoundaryUiNode changeToAsyncBoundaryUiNode({
    required String bind,
    UiNode? loadingNode,
    UiNode? errorNode,
    UiNode? contentNode,
    Map<String, Object?>? retryIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return AsyncBoundaryUiNode.fromTrusted(
      bind: bind,
      loadingNode: loadingNode,
      errorNode: errorNode,
      contentNode: contentNode,
      retryIntent: retryIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }
}

extension ZfaImageNodeMorphing on ZfaImageNode {
  ZfaColumnNode changeToZfaColumnNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaColumnNode.fromTrusted(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaRowNode changeToZfaRowNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaRowNode.fromTrusted(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaStackNode changeToZfaStackNode({
    String? alignment,
    String? fit,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaStackNode.fromTrusted(
      alignment: alignment,
      fit: fit ?? this.fit,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaGridNode changeToZfaGridNode({
    int? crossAxisCount,
    double? mainAxisSpacing,
    double? crossAxisSpacing,
    double? childAspectRatio,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaGridNode.fromTrusted(
      crossAxisCount: crossAxisCount,
      mainAxisSpacing: mainAxisSpacing,
      crossAxisSpacing: crossAxisSpacing,
      childAspectRatio: childAspectRatio,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaCardNode changeToZfaCardNode({
    double? elevation,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaCardNode.fromTrusted(
      elevation: elevation,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaScrollNode changeToZfaScrollNode({
    String? axis,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaScrollNode.fromTrusted(
      axis: axis,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaResponsiveScaffoldNode changeToZfaResponsiveScaffoldNode({
    UiNode? appBar,
    UiNode? body,
    UiNode? bottomBar,
    UiNode? drawer,
    UiNode? rail,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaResponsiveScaffoldNode.fromTrusted(
      appBar: appBar,
      body: body,
      bottomBar: bottomBar,
      drawer: drawer,
      rail: rail,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaTextNode changeToZfaTextNode({
    String? text,
    String? template,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaTextNode.fromTrusted(
      text: text,
      template: template,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaBadgeNode changeToZfaBadgeNode({
    String? text,
    String? variant,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaBadgeNode.fromTrusted(
      text: text,
      variant: variant,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaPriceTagNode changeToZfaPriceTagNode({
    double? price,
    double? compareAtPrice,
    String? currency,
    String? compareAtBind,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaPriceTagNode.fromTrusted(
      price: price,
      compareAtPrice: compareAtPrice,
      currency: currency,
      compareAtBind: compareAtBind,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaIconNode changeToZfaIconNode({
    String? icon,
    String? text,
    String? variant,
    double? size,
    String? alt,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaIconNode.fromTrusted(
      icon: icon,
      text: text,
      variant: variant,
      size: size ?? this.size,
      alt: alt ?? this.alt,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaProgressNode changeToZfaProgressNode({
    double? value,
    bool? indeterminate,
    String? alt,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      alt: alt ?? this.alt,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  InteractiveUiNode changeToInteractiveUiNode({
    required bool enabled,
    String? enabledWhen,
    String? interactiveType,
    String? label,
    String? bind,
    String? valueType,
    String? variant,
    String? placeholder,
    String? helperText,
    List<String>? options,
    double? min,
    double? max,
    double? step,
    Map<String, Object?>? onTapIntent,
    Map<String, Object?>? onSubmittedIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return InteractiveUiNode.fromTrusted(
      enabled: enabled,
      enabledWhen: enabledWhen,
      interactiveType: interactiveType,
      label: label,
      bind: bind ?? this.bind,
      valueType: valueType,
      variant: variant,
      placeholder: placeholder,
      helperText: helperText,
      options: options,
      min: min,
      max: max,
      step: step,
      onTapIntent: onTapIntent,
      onSubmittedIntent: onSubmittedIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  CollectionUiNode changeToCollectionUiNode({
    required List<UiNode> items,
    String? collectionType,
    String? bind,
    String? entityType,
    UiNode? itemTemplate,
    List<String>? columns,
    Map<String, Object?>? sortIntent,
    Map<String, Object?>? onRowTapIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return CollectionUiNode.fromTrusted(
      items: items,
      collectionType: collectionType,
      bind: bind ?? this.bind,
      entityType: entityType,
      itemTemplate: itemTemplate,
      columns: columns,
      sortIntent: sortIntent,
      onRowTapIntent: onRowTapIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  SlotUiNode changeToSlotUiNode({
    required String slotName,
    Map<String, Object?>? slotParams,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return SlotUiNode.fromTrusted(
      slotName: slotName,
      slotParams: slotParams,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  AsyncBoundaryUiNode changeToAsyncBoundaryUiNode({
    required String bind,
    UiNode? loadingNode,
    UiNode? errorNode,
    UiNode? contentNode,
    Map<String, Object?>? retryIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return AsyncBoundaryUiNode.fromTrusted(
      bind: bind,
      loadingNode: loadingNode,
      errorNode: errorNode,
      contentNode: contentNode,
      retryIntent: retryIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }
}

extension ZfaPriceTagNodeMorphing on ZfaPriceTagNode {
  ZfaColumnNode changeToZfaColumnNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaColumnNode.fromTrusted(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaRowNode changeToZfaRowNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaRowNode.fromTrusted(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaStackNode changeToZfaStackNode({
    String? alignment,
    String? fit,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaStackNode.fromTrusted(
      alignment: alignment,
      fit: fit,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaGridNode changeToZfaGridNode({
    int? crossAxisCount,
    double? mainAxisSpacing,
    double? crossAxisSpacing,
    double? childAspectRatio,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaGridNode.fromTrusted(
      crossAxisCount: crossAxisCount,
      mainAxisSpacing: mainAxisSpacing,
      crossAxisSpacing: crossAxisSpacing,
      childAspectRatio: childAspectRatio,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaCardNode changeToZfaCardNode({
    double? elevation,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaCardNode.fromTrusted(
      elevation: elevation,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaScrollNode changeToZfaScrollNode({
    String? axis,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaScrollNode.fromTrusted(
      axis: axis,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaResponsiveScaffoldNode changeToZfaResponsiveScaffoldNode({
    UiNode? appBar,
    UiNode? body,
    UiNode? bottomBar,
    UiNode? drawer,
    UiNode? rail,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaResponsiveScaffoldNode.fromTrusted(
      appBar: appBar,
      body: body,
      bottomBar: bottomBar,
      drawer: drawer,
      rail: rail,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaTextNode changeToZfaTextNode({
    String? text,
    String? template,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaTextNode.fromTrusted(
      text: text,
      template: template,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaBadgeNode changeToZfaBadgeNode({
    String? text,
    String? variant,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaBadgeNode.fromTrusted(
      text: text,
      variant: variant,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaImageNode changeToZfaImageNode({
    String? src,
    String? alt,
    String? fit,
    double? width,
    double? height,
    double? size,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaImageNode.fromTrusted(
      src: src,
      alt: alt,
      fit: fit,
      width: width,
      height: height,
      size: size,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaIconNode changeToZfaIconNode({
    String? icon,
    String? text,
    String? variant,
    double? size,
    String? alt,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaIconNode.fromTrusted(
      icon: icon,
      text: text,
      variant: variant,
      size: size,
      alt: alt,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaProgressNode changeToZfaProgressNode({
    double? value,
    bool? indeterminate,
    String? alt,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      alt: alt,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  InteractiveUiNode changeToInteractiveUiNode({
    required bool enabled,
    String? enabledWhen,
    String? interactiveType,
    String? label,
    String? bind,
    String? valueType,
    String? variant,
    String? placeholder,
    String? helperText,
    List<String>? options,
    double? min,
    double? max,
    double? step,
    Map<String, Object?>? onTapIntent,
    Map<String, Object?>? onSubmittedIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return InteractiveUiNode.fromTrusted(
      enabled: enabled,
      enabledWhen: enabledWhen,
      interactiveType: interactiveType,
      label: label,
      bind: bind ?? this.bind,
      valueType: valueType,
      variant: variant,
      placeholder: placeholder,
      helperText: helperText,
      options: options,
      min: min,
      max: max,
      step: step,
      onTapIntent: onTapIntent,
      onSubmittedIntent: onSubmittedIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  CollectionUiNode changeToCollectionUiNode({
    required List<UiNode> items,
    String? collectionType,
    String? bind,
    String? entityType,
    UiNode? itemTemplate,
    List<String>? columns,
    Map<String, Object?>? sortIntent,
    Map<String, Object?>? onRowTapIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return CollectionUiNode.fromTrusted(
      items: items,
      collectionType: collectionType,
      bind: bind ?? this.bind,
      entityType: entityType,
      itemTemplate: itemTemplate,
      columns: columns,
      sortIntent: sortIntent,
      onRowTapIntent: onRowTapIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  SlotUiNode changeToSlotUiNode({
    required String slotName,
    Map<String, Object?>? slotParams,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return SlotUiNode.fromTrusted(
      slotName: slotName,
      slotParams: slotParams,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  AsyncBoundaryUiNode changeToAsyncBoundaryUiNode({
    required String bind,
    UiNode? loadingNode,
    UiNode? errorNode,
    UiNode? contentNode,
    Map<String, Object?>? retryIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return AsyncBoundaryUiNode.fromTrusted(
      bind: bind,
      loadingNode: loadingNode,
      errorNode: errorNode,
      contentNode: contentNode,
      retryIntent: retryIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }
}

extension ZfaIconNodeMorphing on ZfaIconNode {
  ZfaColumnNode changeToZfaColumnNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaColumnNode.fromTrusted(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaRowNode changeToZfaRowNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaRowNode.fromTrusted(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaStackNode changeToZfaStackNode({
    String? alignment,
    String? fit,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaStackNode.fromTrusted(
      alignment: alignment,
      fit: fit,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaGridNode changeToZfaGridNode({
    int? crossAxisCount,
    double? mainAxisSpacing,
    double? crossAxisSpacing,
    double? childAspectRatio,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaGridNode.fromTrusted(
      crossAxisCount: crossAxisCount,
      mainAxisSpacing: mainAxisSpacing,
      crossAxisSpacing: crossAxisSpacing,
      childAspectRatio: childAspectRatio,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaCardNode changeToZfaCardNode({
    double? elevation,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaCardNode.fromTrusted(
      elevation: elevation,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaScrollNode changeToZfaScrollNode({
    String? axis,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaScrollNode.fromTrusted(
      axis: axis,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaResponsiveScaffoldNode changeToZfaResponsiveScaffoldNode({
    UiNode? appBar,
    UiNode? body,
    UiNode? bottomBar,
    UiNode? drawer,
    UiNode? rail,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaResponsiveScaffoldNode.fromTrusted(
      appBar: appBar,
      body: body,
      bottomBar: bottomBar,
      drawer: drawer,
      rail: rail,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaTextNode changeToZfaTextNode({
    String? text,
    String? template,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaTextNode.fromTrusted(
      text: text ?? this.text,
      template: template,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaBadgeNode changeToZfaBadgeNode({
    String? text,
    String? variant,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaBadgeNode.fromTrusted(
      text: text ?? this.text,
      variant: variant ?? this.variant,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaImageNode changeToZfaImageNode({
    String? src,
    String? alt,
    String? fit,
    double? width,
    double? height,
    double? size,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaImageNode.fromTrusted(
      src: src,
      alt: alt ?? this.alt,
      fit: fit,
      width: width,
      height: height,
      size: size ?? this.size,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaPriceTagNode changeToZfaPriceTagNode({
    double? price,
    double? compareAtPrice,
    String? currency,
    String? compareAtBind,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaPriceTagNode.fromTrusted(
      price: price,
      compareAtPrice: compareAtPrice,
      currency: currency,
      compareAtBind: compareAtBind,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaProgressNode changeToZfaProgressNode({
    double? value,
    bool? indeterminate,
    String? alt,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      alt: alt ?? this.alt,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  InteractiveUiNode changeToInteractiveUiNode({
    required bool enabled,
    String? enabledWhen,
    String? interactiveType,
    String? label,
    String? bind,
    String? valueType,
    String? variant,
    String? placeholder,
    String? helperText,
    List<String>? options,
    double? min,
    double? max,
    double? step,
    Map<String, Object?>? onTapIntent,
    Map<String, Object?>? onSubmittedIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return InteractiveUiNode.fromTrusted(
      enabled: enabled,
      enabledWhen: enabledWhen,
      interactiveType: interactiveType,
      label: label,
      bind: bind ?? this.bind,
      valueType: valueType,
      variant: variant ?? this.variant,
      placeholder: placeholder,
      helperText: helperText,
      options: options,
      min: min,
      max: max,
      step: step,
      onTapIntent: onTapIntent,
      onSubmittedIntent: onSubmittedIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  CollectionUiNode changeToCollectionUiNode({
    required List<UiNode> items,
    String? collectionType,
    String? bind,
    String? entityType,
    UiNode? itemTemplate,
    List<String>? columns,
    Map<String, Object?>? sortIntent,
    Map<String, Object?>? onRowTapIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return CollectionUiNode.fromTrusted(
      items: items,
      collectionType: collectionType,
      bind: bind ?? this.bind,
      entityType: entityType,
      itemTemplate: itemTemplate,
      columns: columns,
      sortIntent: sortIntent,
      onRowTapIntent: onRowTapIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  SlotUiNode changeToSlotUiNode({
    required String slotName,
    Map<String, Object?>? slotParams,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return SlotUiNode.fromTrusted(
      slotName: slotName,
      slotParams: slotParams,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  AsyncBoundaryUiNode changeToAsyncBoundaryUiNode({
    required String bind,
    UiNode? loadingNode,
    UiNode? errorNode,
    UiNode? contentNode,
    Map<String, Object?>? retryIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return AsyncBoundaryUiNode.fromTrusted(
      bind: bind,
      loadingNode: loadingNode,
      errorNode: errorNode,
      contentNode: contentNode,
      retryIntent: retryIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }
}

extension ZfaProgressNodeMorphing on ZfaProgressNode {
  ZfaColumnNode changeToZfaColumnNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaColumnNode.fromTrusted(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaRowNode changeToZfaRowNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaRowNode.fromTrusted(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaStackNode changeToZfaStackNode({
    String? alignment,
    String? fit,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaStackNode.fromTrusted(
      alignment: alignment,
      fit: fit,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaGridNode changeToZfaGridNode({
    int? crossAxisCount,
    double? mainAxisSpacing,
    double? crossAxisSpacing,
    double? childAspectRatio,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaGridNode.fromTrusted(
      crossAxisCount: crossAxisCount,
      mainAxisSpacing: mainAxisSpacing,
      crossAxisSpacing: crossAxisSpacing,
      childAspectRatio: childAspectRatio,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaCardNode changeToZfaCardNode({
    double? elevation,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaCardNode.fromTrusted(
      elevation: elevation,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaScrollNode changeToZfaScrollNode({
    String? axis,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaScrollNode.fromTrusted(
      axis: axis,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaResponsiveScaffoldNode changeToZfaResponsiveScaffoldNode({
    UiNode? appBar,
    UiNode? body,
    UiNode? bottomBar,
    UiNode? drawer,
    UiNode? rail,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaResponsiveScaffoldNode.fromTrusted(
      appBar: appBar,
      body: body,
      bottomBar: bottomBar,
      drawer: drawer,
      rail: rail,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaTextNode changeToZfaTextNode({
    String? text,
    String? template,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaTextNode.fromTrusted(
      text: text,
      template: template,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaBadgeNode changeToZfaBadgeNode({
    String? text,
    String? variant,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaBadgeNode.fromTrusted(
      text: text,
      variant: variant,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaImageNode changeToZfaImageNode({
    String? src,
    String? alt,
    String? fit,
    double? width,
    double? height,
    double? size,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaImageNode.fromTrusted(
      src: src,
      alt: alt ?? this.alt,
      fit: fit,
      width: width,
      height: height,
      size: size,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaPriceTagNode changeToZfaPriceTagNode({
    double? price,
    double? compareAtPrice,
    String? currency,
    String? compareAtBind,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaPriceTagNode.fromTrusted(
      price: price,
      compareAtPrice: compareAtPrice,
      currency: currency,
      compareAtBind: compareAtBind,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaIconNode changeToZfaIconNode({
    String? icon,
    String? text,
    String? variant,
    double? size,
    String? alt,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaIconNode.fromTrusted(
      icon: icon,
      text: text,
      variant: variant,
      size: size,
      alt: alt ?? this.alt,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  InteractiveUiNode changeToInteractiveUiNode({
    required bool enabled,
    String? enabledWhen,
    String? interactiveType,
    String? label,
    String? bind,
    String? valueType,
    String? variant,
    String? placeholder,
    String? helperText,
    List<String>? options,
    double? min,
    double? max,
    double? step,
    Map<String, Object?>? onTapIntent,
    Map<String, Object?>? onSubmittedIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return InteractiveUiNode.fromTrusted(
      enabled: enabled,
      enabledWhen: enabledWhen,
      interactiveType: interactiveType,
      label: label,
      bind: bind ?? this.bind,
      valueType: valueType,
      variant: variant,
      placeholder: placeholder,
      helperText: helperText,
      options: options,
      min: min,
      max: max,
      step: step,
      onTapIntent: onTapIntent,
      onSubmittedIntent: onSubmittedIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  CollectionUiNode changeToCollectionUiNode({
    required List<UiNode> items,
    String? collectionType,
    String? bind,
    String? entityType,
    UiNode? itemTemplate,
    List<String>? columns,
    Map<String, Object?>? sortIntent,
    Map<String, Object?>? onRowTapIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return CollectionUiNode.fromTrusted(
      items: items,
      collectionType: collectionType,
      bind: bind ?? this.bind,
      entityType: entityType,
      itemTemplate: itemTemplate,
      columns: columns,
      sortIntent: sortIntent,
      onRowTapIntent: onRowTapIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  SlotUiNode changeToSlotUiNode({
    required String slotName,
    Map<String, Object?>? slotParams,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return SlotUiNode.fromTrusted(
      slotName: slotName,
      slotParams: slotParams,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  AsyncBoundaryUiNode changeToAsyncBoundaryUiNode({
    required String bind,
    UiNode? loadingNode,
    UiNode? errorNode,
    UiNode? contentNode,
    Map<String, Object?>? retryIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return AsyncBoundaryUiNode.fromTrusted(
      bind: bind,
      loadingNode: loadingNode,
      errorNode: errorNode,
      contentNode: contentNode,
      retryIntent: retryIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }
}

extension InteractiveUiNodeMorphing on InteractiveUiNode {
  ZfaColumnNode changeToZfaColumnNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaColumnNode.fromTrusted(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaRowNode changeToZfaRowNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaRowNode.fromTrusted(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaStackNode changeToZfaStackNode({
    String? alignment,
    String? fit,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaStackNode.fromTrusted(
      alignment: alignment,
      fit: fit,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaGridNode changeToZfaGridNode({
    int? crossAxisCount,
    double? mainAxisSpacing,
    double? crossAxisSpacing,
    double? childAspectRatio,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaGridNode.fromTrusted(
      crossAxisCount: crossAxisCount,
      mainAxisSpacing: mainAxisSpacing,
      crossAxisSpacing: crossAxisSpacing,
      childAspectRatio: childAspectRatio,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaCardNode changeToZfaCardNode({
    double? elevation,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaCardNode.fromTrusted(
      elevation: elevation,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaScrollNode changeToZfaScrollNode({
    String? axis,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaScrollNode.fromTrusted(
      axis: axis,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaResponsiveScaffoldNode changeToZfaResponsiveScaffoldNode({
    UiNode? appBar,
    UiNode? body,
    UiNode? bottomBar,
    UiNode? drawer,
    UiNode? rail,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaResponsiveScaffoldNode.fromTrusted(
      appBar: appBar,
      body: body,
      bottomBar: bottomBar,
      drawer: drawer,
      rail: rail,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaTextNode changeToZfaTextNode({
    String? text,
    String? template,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaTextNode.fromTrusted(
      text: text,
      template: template,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaBadgeNode changeToZfaBadgeNode({
    String? text,
    String? variant,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaBadgeNode.fromTrusted(
      text: text,
      variant: variant ?? this.variant,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaImageNode changeToZfaImageNode({
    String? src,
    String? alt,
    String? fit,
    double? width,
    double? height,
    double? size,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaImageNode.fromTrusted(
      src: src,
      alt: alt,
      fit: fit,
      width: width,
      height: height,
      size: size,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaPriceTagNode changeToZfaPriceTagNode({
    double? price,
    double? compareAtPrice,
    String? currency,
    String? compareAtBind,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaPriceTagNode.fromTrusted(
      price: price,
      compareAtPrice: compareAtPrice,
      currency: currency,
      compareAtBind: compareAtBind,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaIconNode changeToZfaIconNode({
    String? icon,
    String? text,
    String? variant,
    double? size,
    String? alt,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaIconNode.fromTrusted(
      icon: icon,
      text: text,
      variant: variant ?? this.variant,
      size: size,
      alt: alt,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaProgressNode changeToZfaProgressNode({
    double? value,
    bool? indeterminate,
    String? alt,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      alt: alt,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  CollectionUiNode changeToCollectionUiNode({
    required List<UiNode> items,
    String? collectionType,
    String? bind,
    String? entityType,
    UiNode? itemTemplate,
    List<String>? columns,
    Map<String, Object?>? sortIntent,
    Map<String, Object?>? onRowTapIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return CollectionUiNode.fromTrusted(
      items: items,
      collectionType: collectionType,
      bind: bind ?? this.bind,
      entityType: entityType,
      itemTemplate: itemTemplate,
      columns: columns,
      sortIntent: sortIntent,
      onRowTapIntent: onRowTapIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  SlotUiNode changeToSlotUiNode({
    required String slotName,
    Map<String, Object?>? slotParams,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return SlotUiNode.fromTrusted(
      slotName: slotName,
      slotParams: slotParams,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  AsyncBoundaryUiNode changeToAsyncBoundaryUiNode({
    required String bind,
    UiNode? loadingNode,
    UiNode? errorNode,
    UiNode? contentNode,
    Map<String, Object?>? retryIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return AsyncBoundaryUiNode.fromTrusted(
      bind: bind,
      loadingNode: loadingNode,
      errorNode: errorNode,
      contentNode: contentNode,
      retryIntent: retryIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }
}

extension CollectionUiNodeMorphing on CollectionUiNode {
  ZfaColumnNode changeToZfaColumnNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaColumnNode.fromTrusted(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaRowNode changeToZfaRowNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaRowNode.fromTrusted(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaStackNode changeToZfaStackNode({
    String? alignment,
    String? fit,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaStackNode.fromTrusted(
      alignment: alignment,
      fit: fit,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaGridNode changeToZfaGridNode({
    int? crossAxisCount,
    double? mainAxisSpacing,
    double? crossAxisSpacing,
    double? childAspectRatio,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaGridNode.fromTrusted(
      crossAxisCount: crossAxisCount,
      mainAxisSpacing: mainAxisSpacing,
      crossAxisSpacing: crossAxisSpacing,
      childAspectRatio: childAspectRatio,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaCardNode changeToZfaCardNode({
    double? elevation,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaCardNode.fromTrusted(
      elevation: elevation,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaScrollNode changeToZfaScrollNode({
    String? axis,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaScrollNode.fromTrusted(
      axis: axis,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaResponsiveScaffoldNode changeToZfaResponsiveScaffoldNode({
    UiNode? appBar,
    UiNode? body,
    UiNode? bottomBar,
    UiNode? drawer,
    UiNode? rail,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaResponsiveScaffoldNode.fromTrusted(
      appBar: appBar,
      body: body,
      bottomBar: bottomBar,
      drawer: drawer,
      rail: rail,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaTextNode changeToZfaTextNode({
    String? text,
    String? template,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaTextNode.fromTrusted(
      text: text,
      template: template,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaBadgeNode changeToZfaBadgeNode({
    String? text,
    String? variant,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaBadgeNode.fromTrusted(
      text: text,
      variant: variant,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaImageNode changeToZfaImageNode({
    String? src,
    String? alt,
    String? fit,
    double? width,
    double? height,
    double? size,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaImageNode.fromTrusted(
      src: src,
      alt: alt,
      fit: fit,
      width: width,
      height: height,
      size: size,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaPriceTagNode changeToZfaPriceTagNode({
    double? price,
    double? compareAtPrice,
    String? currency,
    String? compareAtBind,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaPriceTagNode.fromTrusted(
      price: price,
      compareAtPrice: compareAtPrice,
      currency: currency,
      compareAtBind: compareAtBind,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaIconNode changeToZfaIconNode({
    String? icon,
    String? text,
    String? variant,
    double? size,
    String? alt,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaIconNode.fromTrusted(
      icon: icon,
      text: text,
      variant: variant,
      size: size,
      alt: alt,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaProgressNode changeToZfaProgressNode({
    double? value,
    bool? indeterminate,
    String? alt,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      alt: alt,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  InteractiveUiNode changeToInteractiveUiNode({
    required bool enabled,
    String? enabledWhen,
    String? interactiveType,
    String? label,
    String? bind,
    String? valueType,
    String? variant,
    String? placeholder,
    String? helperText,
    List<String>? options,
    double? min,
    double? max,
    double? step,
    Map<String, Object?>? onTapIntent,
    Map<String, Object?>? onSubmittedIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return InteractiveUiNode.fromTrusted(
      enabled: enabled,
      enabledWhen: enabledWhen,
      interactiveType: interactiveType,
      label: label,
      bind: bind ?? this.bind,
      valueType: valueType,
      variant: variant,
      placeholder: placeholder,
      helperText: helperText,
      options: options,
      min: min,
      max: max,
      step: step,
      onTapIntent: onTapIntent,
      onSubmittedIntent: onSubmittedIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  SlotUiNode changeToSlotUiNode({
    required String slotName,
    Map<String, Object?>? slotParams,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return SlotUiNode.fromTrusted(
      slotName: slotName,
      slotParams: slotParams,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  AsyncBoundaryUiNode changeToAsyncBoundaryUiNode({
    required String bind,
    UiNode? loadingNode,
    UiNode? errorNode,
    UiNode? contentNode,
    Map<String, Object?>? retryIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return AsyncBoundaryUiNode.fromTrusted(
      bind: bind,
      loadingNode: loadingNode,
      errorNode: errorNode,
      contentNode: contentNode,
      retryIntent: retryIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }
}

extension SlotUiNodeMorphing on SlotUiNode {
  ZfaColumnNode changeToZfaColumnNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaColumnNode.fromTrusted(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaRowNode changeToZfaRowNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaRowNode.fromTrusted(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaStackNode changeToZfaStackNode({
    String? alignment,
    String? fit,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaStackNode.fromTrusted(
      alignment: alignment,
      fit: fit,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaGridNode changeToZfaGridNode({
    int? crossAxisCount,
    double? mainAxisSpacing,
    double? crossAxisSpacing,
    double? childAspectRatio,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaGridNode.fromTrusted(
      crossAxisCount: crossAxisCount,
      mainAxisSpacing: mainAxisSpacing,
      crossAxisSpacing: crossAxisSpacing,
      childAspectRatio: childAspectRatio,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaCardNode changeToZfaCardNode({
    double? elevation,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaCardNode.fromTrusted(
      elevation: elevation,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaScrollNode changeToZfaScrollNode({
    String? axis,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaScrollNode.fromTrusted(
      axis: axis,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaResponsiveScaffoldNode changeToZfaResponsiveScaffoldNode({
    UiNode? appBar,
    UiNode? body,
    UiNode? bottomBar,
    UiNode? drawer,
    UiNode? rail,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaResponsiveScaffoldNode.fromTrusted(
      appBar: appBar,
      body: body,
      bottomBar: bottomBar,
      drawer: drawer,
      rail: rail,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaTextNode changeToZfaTextNode({
    String? text,
    String? template,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaTextNode.fromTrusted(
      text: text,
      template: template,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaBadgeNode changeToZfaBadgeNode({
    String? text,
    String? variant,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaBadgeNode.fromTrusted(
      text: text,
      variant: variant,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaImageNode changeToZfaImageNode({
    String? src,
    String? alt,
    String? fit,
    double? width,
    double? height,
    double? size,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaImageNode.fromTrusted(
      src: src,
      alt: alt,
      fit: fit,
      width: width,
      height: height,
      size: size,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaPriceTagNode changeToZfaPriceTagNode({
    double? price,
    double? compareAtPrice,
    String? currency,
    String? compareAtBind,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaPriceTagNode.fromTrusted(
      price: price,
      compareAtPrice: compareAtPrice,
      currency: currency,
      compareAtBind: compareAtBind,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaIconNode changeToZfaIconNode({
    String? icon,
    String? text,
    String? variant,
    double? size,
    String? alt,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaIconNode.fromTrusted(
      icon: icon,
      text: text,
      variant: variant,
      size: size,
      alt: alt,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaProgressNode changeToZfaProgressNode({
    double? value,
    bool? indeterminate,
    String? alt,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      alt: alt,
      bind: bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  InteractiveUiNode changeToInteractiveUiNode({
    required bool enabled,
    String? enabledWhen,
    String? interactiveType,
    String? label,
    String? bind,
    String? valueType,
    String? variant,
    String? placeholder,
    String? helperText,
    List<String>? options,
    double? min,
    double? max,
    double? step,
    Map<String, Object?>? onTapIntent,
    Map<String, Object?>? onSubmittedIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return InteractiveUiNode.fromTrusted(
      enabled: enabled,
      enabledWhen: enabledWhen,
      interactiveType: interactiveType,
      label: label,
      bind: bind,
      valueType: valueType,
      variant: variant,
      placeholder: placeholder,
      helperText: helperText,
      options: options,
      min: min,
      max: max,
      step: step,
      onTapIntent: onTapIntent,
      onSubmittedIntent: onSubmittedIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  CollectionUiNode changeToCollectionUiNode({
    required List<UiNode> items,
    String? collectionType,
    String? bind,
    String? entityType,
    UiNode? itemTemplate,
    List<String>? columns,
    Map<String, Object?>? sortIntent,
    Map<String, Object?>? onRowTapIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return CollectionUiNode.fromTrusted(
      items: items,
      collectionType: collectionType,
      bind: bind,
      entityType: entityType,
      itemTemplate: itemTemplate,
      columns: columns,
      sortIntent: sortIntent,
      onRowTapIntent: onRowTapIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  AsyncBoundaryUiNode changeToAsyncBoundaryUiNode({
    required String bind,
    UiNode? loadingNode,
    UiNode? errorNode,
    UiNode? contentNode,
    Map<String, Object?>? retryIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return AsyncBoundaryUiNode.fromTrusted(
      bind: bind,
      loadingNode: loadingNode,
      errorNode: errorNode,
      contentNode: contentNode,
      retryIntent: retryIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }
}

extension AsyncBoundaryUiNodeMorphing on AsyncBoundaryUiNode {
  ZfaColumnNode changeToZfaColumnNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaColumnNode.fromTrusted(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaRowNode changeToZfaRowNode({
    String? mainAxisAlignment,
    String? crossAxisAlignment,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaRowNode.fromTrusted(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaStackNode changeToZfaStackNode({
    String? alignment,
    String? fit,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaStackNode.fromTrusted(
      alignment: alignment,
      fit: fit,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaGridNode changeToZfaGridNode({
    int? crossAxisCount,
    double? mainAxisSpacing,
    double? crossAxisSpacing,
    double? childAspectRatio,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaGridNode.fromTrusted(
      crossAxisCount: crossAxisCount,
      mainAxisSpacing: mainAxisSpacing,
      crossAxisSpacing: crossAxisSpacing,
      childAspectRatio: childAspectRatio,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaCardNode changeToZfaCardNode({
    double? elevation,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaCardNode.fromTrusted(
      elevation: elevation,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaScrollNode changeToZfaScrollNode({
    String? axis,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaScrollNode.fromTrusted(
      axis: axis,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaResponsiveScaffoldNode changeToZfaResponsiveScaffoldNode({
    UiNode? appBar,
    UiNode? body,
    UiNode? bottomBar,
    UiNode? drawer,
    UiNode? rail,
    required List<UiNode> children,
    double? gap,
    int? flex,
    double? padding,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaResponsiveScaffoldNode.fromTrusted(
      appBar: appBar,
      body: body,
      bottomBar: bottomBar,
      drawer: drawer,
      rail: rail,
      children: children,
      gap: gap,
      flex: flex,
      padding: padding,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaTextNode changeToZfaTextNode({
    String? text,
    String? template,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaTextNode.fromTrusted(
      text: text,
      template: template,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaBadgeNode changeToZfaBadgeNode({
    String? text,
    String? variant,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaBadgeNode.fromTrusted(
      text: text,
      variant: variant,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaImageNode changeToZfaImageNode({
    String? src,
    String? alt,
    String? fit,
    double? width,
    double? height,
    double? size,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaImageNode.fromTrusted(
      src: src,
      alt: alt,
      fit: fit,
      width: width,
      height: height,
      size: size,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaPriceTagNode changeToZfaPriceTagNode({
    double? price,
    double? compareAtPrice,
    String? currency,
    String? compareAtBind,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaPriceTagNode.fromTrusted(
      price: price,
      compareAtPrice: compareAtPrice,
      currency: currency,
      compareAtBind: compareAtBind,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaIconNode changeToZfaIconNode({
    String? icon,
    String? text,
    String? variant,
    double? size,
    String? alt,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaIconNode.fromTrusted(
      icon: icon,
      text: text,
      variant: variant,
      size: size,
      alt: alt,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  ZfaProgressNode changeToZfaProgressNode({
    double? value,
    bool? indeterminate,
    String? alt,
    String? bind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return ZfaProgressNode.fromTrusted(
      value: value,
      indeterminate: indeterminate,
      alt: alt,
      bind: bind ?? this.bind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  InteractiveUiNode changeToInteractiveUiNode({
    required bool enabled,
    String? enabledWhen,
    String? interactiveType,
    String? label,
    String? bind,
    String? valueType,
    String? variant,
    String? placeholder,
    String? helperText,
    List<String>? options,
    double? min,
    double? max,
    double? step,
    Map<String, Object?>? onTapIntent,
    Map<String, Object?>? onSubmittedIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return InteractiveUiNode.fromTrusted(
      enabled: enabled,
      enabledWhen: enabledWhen,
      interactiveType: interactiveType,
      label: label,
      bind: bind ?? this.bind,
      valueType: valueType,
      variant: variant,
      placeholder: placeholder,
      helperText: helperText,
      options: options,
      min: min,
      max: max,
      step: step,
      onTapIntent: onTapIntent,
      onSubmittedIntent: onSubmittedIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  CollectionUiNode changeToCollectionUiNode({
    required List<UiNode> items,
    String? collectionType,
    String? bind,
    String? entityType,
    UiNode? itemTemplate,
    List<String>? columns,
    Map<String, Object?>? sortIntent,
    Map<String, Object?>? onRowTapIntent,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return CollectionUiNode.fromTrusted(
      items: items,
      collectionType: collectionType,
      bind: bind ?? this.bind,
      entityType: entityType,
      itemTemplate: itemTemplate,
      columns: columns,
      sortIntent: sortIntent,
      onRowTapIntent: onRowTapIntent,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  SlotUiNode changeToSlotUiNode({
    required String slotName,
    Map<String, Object?>? slotParams,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return SlotUiNode.fromTrusted(
      slotName: slotName,
      slotParams: slotParams,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }
}
