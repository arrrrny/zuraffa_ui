// dart format width=80
part of 'ui_node.dart';

// ignore_for_file: UNNECESSARY_CAST
// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

sealed class UiNode implements ZorphyValueBase {
  const UiNode();

  static const String contractIdPointer = '/contractId';

  static const String visibleWhenPointer = '/visibleWhen';

  static const String stylePointer = '/style';

  static const String childrenPointer = '/children';

  static const String textPointer = '/text';

  static const String displayTypePointer = '/displayType';

  static const String bindPointer = '/bind';

  static const String templatePointer = '/template';

  static const String variantPointer = '/variant';

  static const String srcPointer = '/src';

  static const String altPointer = '/alt';

  static const String fitPointer = '/fit';

  static const String widthPointer = '/width';

  static const String heightPointer = '/height';

  static const String iconPointer = '/icon';

  static const String sizePointer = '/size';

  static const String valuePointer = '/value';

  static const String indeterminatePointer = '/indeterminate';

  static const String pricePointer = '/price';

  static const String compareAtPricePointer = '/compareAtPrice';

  static const String currencyPointer = '/currency';

  static const String compareAtBindPointer = '/compareAtBind';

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

  static const String slotNamePointer = '/slotName';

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
        case 'layout_ui_node':
          return LayoutUiNode.fromWire(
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
        case 'display_ui_node':
          return DisplayUiNode.fromWire(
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
      }
    }
    return BoundaryErr<UiNode>(
      targetType: 'UiNode',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/nodeType',
          expected:
              'String (one of: layout_ui_node, display_ui_node, interactive_ui_node, collection_ui_node, slot_ui_node)',
          actual: _boundaryDescribe(tag),
        ),
      ],
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    final value = this;
    if (value is LayoutUiNode)
      return value.toWire(depth: depth, maxDepth: maxDepth);
    if (value is DisplayUiNode)
      return value.toWire(depth: depth, maxDepth: maxDepth);
    if (value is InteractiveUiNode)
      return value.toWire(depth: depth, maxDepth: maxDepth);
    if (value is CollectionUiNode)
      return value.toWire(depth: depth, maxDepth: maxDepth);
    if (value is SlotUiNode)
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
          LayoutUiNode _node => _node.copyWith(contractId: value as String),
          DisplayUiNode _node => _node.copyWith(contractId: value as String),
          InteractiveUiNode _node => _node.copyWith(
            contractId: value as String,
          ),
          CollectionUiNode _node => _node.copyWith(contractId: value as String),
          SlotUiNode _node => _node.copyWith(contractId: value as String),
        },
      ),
      visibleWhenPointer => ZorphyLens<UiNode, Object?>(
        path: visibleWhenPointer,
        get: (root) => root.visibleWhen,
        set: (root, value) => switch (root) {
          LayoutUiNode _node => _node.copyWith(visibleWhen: value as String?),
          DisplayUiNode _node => _node.copyWith(visibleWhen: value as String?),
          InteractiveUiNode _node => _node.copyWith(
            visibleWhen: value as String?,
          ),
          CollectionUiNode _node => _node.copyWith(
            visibleWhen: value as String?,
          ),
          SlotUiNode _node => _node.copyWith(visibleWhen: value as String?),
        },
      ),
      stylePointer => ZorphyLens<UiNode, Object?>(
        path: stylePointer,
        get: (root) => root.style,
        set: (root, value) => switch (root) {
          LayoutUiNode _node => _node.copyWith(style: value as UiStyle?),
          DisplayUiNode _node => _node.copyWith(style: value as UiStyle?),
          InteractiveUiNode _node => _node.copyWith(style: value as UiStyle?),
          CollectionUiNode _node => _node.copyWith(style: value as UiStyle?),
          SlotUiNode _node => _node.copyWith(style: value as UiStyle?),
        },
      ),
      childrenPointer => ZorphyLens<UiNode, Object?>(
        path: childrenPointer,
        get: (root) => switch (root) {
          LayoutUiNode _node => _node.children,
          _ => null,
        },
        set: (root, value) => switch (root) {
          LayoutUiNode _node => _node.copyWith(children: value as List<UiNode>),
          _ => root,
        },
      ),
      textPointer => ZorphyLens<UiNode, Object?>(
        path: textPointer,
        get: (root) => switch (root) {
          DisplayUiNode _node => _node.text,
          _ => null,
        },
        set: (root, value) => switch (root) {
          DisplayUiNode _node => _node.copyWith(text: value as String?),
          _ => root,
        },
      ),
      displayTypePointer => ZorphyLens<UiNode, Object?>(
        path: displayTypePointer,
        get: (root) => switch (root) {
          DisplayUiNode _node => _node.displayType,
          _ => null,
        },
        set: (root, value) => switch (root) {
          DisplayUiNode _node => _node.copyWith(displayType: value as String?),
          _ => root,
        },
      ),
      bindPointer => ZorphyLens<UiNode, Object?>(
        path: bindPointer,
        get: (root) => switch (root) {
          DisplayUiNode _node => _node.bind,
          InteractiveUiNode _node => _node.bind,
          _ => null,
        },
        set: (root, value) => switch (root) {
          DisplayUiNode _node => _node.copyWith(bind: value as String?),
          InteractiveUiNode _node => _node.copyWith(bind: value as String?),
          _ => root,
        },
      ),
      templatePointer => ZorphyLens<UiNode, Object?>(
        path: templatePointer,
        get: (root) => switch (root) {
          DisplayUiNode _node => _node.template,
          _ => null,
        },
        set: (root, value) => switch (root) {
          DisplayUiNode _node => _node.copyWith(template: value as String?),
          _ => root,
        },
      ),
      variantPointer => ZorphyLens<UiNode, Object?>(
        path: variantPointer,
        get: (root) => switch (root) {
          DisplayUiNode _node => _node.variant,
          InteractiveUiNode _node => _node.variant,
          _ => null,
        },
        set: (root, value) => switch (root) {
          DisplayUiNode _node => _node.copyWith(variant: value as String?),
          InteractiveUiNode _node => _node.copyWith(variant: value as String?),
          _ => root,
        },
      ),
      srcPointer => ZorphyLens<UiNode, Object?>(
        path: srcPointer,
        get: (root) => switch (root) {
          DisplayUiNode _node => _node.src,
          _ => null,
        },
        set: (root, value) => switch (root) {
          DisplayUiNode _node => _node.copyWith(src: value as String?),
          _ => root,
        },
      ),
      altPointer => ZorphyLens<UiNode, Object?>(
        path: altPointer,
        get: (root) => switch (root) {
          DisplayUiNode _node => _node.alt,
          _ => null,
        },
        set: (root, value) => switch (root) {
          DisplayUiNode _node => _node.copyWith(alt: value as String?),
          _ => root,
        },
      ),
      fitPointer => ZorphyLens<UiNode, Object?>(
        path: fitPointer,
        get: (root) => switch (root) {
          DisplayUiNode _node => _node.fit,
          _ => null,
        },
        set: (root, value) => switch (root) {
          DisplayUiNode _node => _node.copyWith(fit: value as String?),
          _ => root,
        },
      ),
      widthPointer => ZorphyLens<UiNode, Object?>(
        path: widthPointer,
        get: (root) => switch (root) {
          DisplayUiNode _node => _node.width,
          _ => null,
        },
        set: (root, value) => switch (root) {
          DisplayUiNode _node => _node.copyWith(width: value as double?),
          _ => root,
        },
      ),
      heightPointer => ZorphyLens<UiNode, Object?>(
        path: heightPointer,
        get: (root) => switch (root) {
          DisplayUiNode _node => _node.height,
          _ => null,
        },
        set: (root, value) => switch (root) {
          DisplayUiNode _node => _node.copyWith(height: value as double?),
          _ => root,
        },
      ),
      iconPointer => ZorphyLens<UiNode, Object?>(
        path: iconPointer,
        get: (root) => switch (root) {
          DisplayUiNode _node => _node.icon,
          _ => null,
        },
        set: (root, value) => switch (root) {
          DisplayUiNode _node => _node.copyWith(icon: value as String?),
          _ => root,
        },
      ),
      sizePointer => ZorphyLens<UiNode, Object?>(
        path: sizePointer,
        get: (root) => switch (root) {
          DisplayUiNode _node => _node.size,
          _ => null,
        },
        set: (root, value) => switch (root) {
          DisplayUiNode _node => _node.copyWith(size: value as double?),
          _ => root,
        },
      ),
      valuePointer => ZorphyLens<UiNode, Object?>(
        path: valuePointer,
        get: (root) => switch (root) {
          DisplayUiNode _node => _node.value,
          _ => null,
        },
        set: (root, value) => switch (root) {
          DisplayUiNode _node => _node.copyWith(value: value as double?),
          _ => root,
        },
      ),
      indeterminatePointer => ZorphyLens<UiNode, Object?>(
        path: indeterminatePointer,
        get: (root) => switch (root) {
          DisplayUiNode _node => _node.indeterminate,
          _ => null,
        },
        set: (root, value) => switch (root) {
          DisplayUiNode _node => _node.copyWith(indeterminate: value as bool?),
          _ => root,
        },
      ),
      pricePointer => ZorphyLens<UiNode, Object?>(
        path: pricePointer,
        get: (root) => switch (root) {
          DisplayUiNode _node => _node.price,
          _ => null,
        },
        set: (root, value) => switch (root) {
          DisplayUiNode _node => _node.copyWith(price: value as double?),
          _ => root,
        },
      ),
      compareAtPricePointer => ZorphyLens<UiNode, Object?>(
        path: compareAtPricePointer,
        get: (root) => switch (root) {
          DisplayUiNode _node => _node.compareAtPrice,
          _ => null,
        },
        set: (root, value) => switch (root) {
          DisplayUiNode _node => _node.copyWith(
            compareAtPrice: value as double?,
          ),
          _ => root,
        },
      ),
      currencyPointer => ZorphyLens<UiNode, Object?>(
        path: currencyPointer,
        get: (root) => switch (root) {
          DisplayUiNode _node => _node.currency,
          _ => null,
        },
        set: (root, value) => switch (root) {
          DisplayUiNode _node => _node.copyWith(currency: value as String?),
          _ => root,
        },
      ),
      compareAtBindPointer => ZorphyLens<UiNode, Object?>(
        path: compareAtBindPointer,
        get: (root) => switch (root) {
          DisplayUiNode _node => _node.compareAtBind,
          _ => null,
        },
        set: (root, value) => switch (root) {
          DisplayUiNode _node => _node.copyWith(
            compareAtBind: value as String?,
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
      _ => null,
    };
  }
}

final class LayoutUiNode extends UiNode implements ZorphyValueBase {
  LayoutUiNode.fromTrusted({
    required this.contractId,
    this.visibleWhen,
    this.style,
    required List<UiNode> children,
  }) : children = List<UiNode>.of(children);

  @override
  final String contractId;

  @override
  final String? visibleWhen;

  @override
  final UiStyle? style;

  final List<UiNode> children;

  static const LayoutUiNodeLenses lenses = LayoutUiNodeLenses();

  static const String childrenPointer = '/children';

  static const String contractIdPointer = '/contractId';

  static const String visibleWhenPointer = '/visibleWhen';

  static const String stylePointer = '/style';

  LayoutUiNodeCopyWith get copyWith => _LayoutUiNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LayoutUiNode &&
        this.contractId == other.contractId &&
        this.visibleWhen == other.visibleWhen &&
        this.style == other.style &&
        ZorphyCollections.equals(this.children, other.children);
  }

  @override
  int get hashCode => Object.hashAll([
    contractId,
    visibleWhen,
    style,
    ZorphyCollections.hash(children),
  ]);

  @override
  String toString() =>
      'LayoutUiNode(contractId: ${contractId}, visibleWhen: ${visibleWhen}, style: ${style}, children: ${children})';

  static ZorphyBoundaryResult<LayoutUiNode> fromWire(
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
      return BoundaryErr<LayoutUiNode>(
        targetType: 'LayoutUiNode',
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
      return BoundaryErr<LayoutUiNode>(
        targetType: 'LayoutUiNode',
        violations: violations,
      );
    }
    return BoundaryOk<LayoutUiNode>(
      LayoutUiNode.fromTrusted(
        children: _children!,
        contractId: _contractId!,
        visibleWhen: _visibleWhen,
        style: _style,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding LayoutUiNode',
      );
    }
    final map = <String, Object?>{'nodeType': 'layout_ui_node'};
    map['children'] = this.children
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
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
        set: (root, value) => root.copyWith(children: value as List<UiNode>),
      ),
      contractIdPointer => ZorphyLens<LayoutUiNode, Object?>(
        path: contractIdPointer,
        get: (root) => root.contractId,
        set: (root, value) => root.copyWith(contractId: value as String),
      ),
      visibleWhenPointer => ZorphyLens<LayoutUiNode, Object?>(
        path: visibleWhenPointer,
        get: (root) => root.visibleWhen,
        set: (root, value) => root.copyWith(visibleWhen: value as String?),
      ),
      stylePointer => ZorphyLens<LayoutUiNode, Object?>(
        path: stylePointer,
        get: (root) => root.style,
        set: (root, value) => root.copyWith(style: value as UiStyle?),
      ),
      _ => null,
    };
  }
}

abstract interface class LayoutUiNodeCopyWith {
  LayoutUiNode call({
    String? contractId,
    String? visibleWhen,
    UiStyle? style,
    List<UiNode>? children,
  });
}

final class _LayoutUiNodeCopyWith implements LayoutUiNodeCopyWith {
  const _LayoutUiNodeCopyWith(this._value);

  final LayoutUiNode _value;

  @override
  LayoutUiNode call({
    Object? contractId,
    Object? visibleWhen = _sentinel,
    Object? style = _sentinel,
    Object? children,
  }) {
    _value;
    return LayoutUiNode.fromTrusted(
      contractId: contractId == null ? _value.contractId : contractId as String,
      visibleWhen: _zorphyCopyWithIdentical(visibleWhen, _sentinel)
          ? _value.visibleWhen
          : visibleWhen as String?,
      style: _zorphyCopyWithIdentical(style, _sentinel)
          ? _value.style
          : style as UiStyle?,
      children: children == null ? _value.children : children as List<UiNode>,
    );
  }
}

final class DisplayUiNode extends UiNode implements ZorphyValueBase {
  const DisplayUiNode.fromTrusted({
    required this.contractId,
    this.visibleWhen,
    this.style,
    this.text,
    this.displayType,
    this.bind,
    this.template,
    this.variant,
    this.src,
    this.alt,
    this.fit,
    this.width,
    this.height,
    this.icon,
    this.size,
    this.value,
    this.indeterminate,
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

  final String? text;

  final String? displayType;

  final String? bind;

  final String? template;

  final String? variant;

  final String? src;

  final String? alt;

  final String? fit;

  final double? width;

  final double? height;

  final String? icon;

  final double? size;

  final double? value;

  final bool? indeterminate;

  final double? price;

  final double? compareAtPrice;

  final String? currency;

  final String? compareAtBind;

  static const DisplayUiNodeLenses lenses = DisplayUiNodeLenses();

  static const String textPointer = '/text';

  static const String displayTypePointer = '/displayType';

  static const String bindPointer = '/bind';

  static const String templatePointer = '/template';

  static const String variantPointer = '/variant';

  static const String srcPointer = '/src';

  static const String altPointer = '/alt';

  static const String fitPointer = '/fit';

  static const String widthPointer = '/width';

  static const String heightPointer = '/height';

  static const String iconPointer = '/icon';

  static const String sizePointer = '/size';

  static const String valuePointer = '/value';

  static const String indeterminatePointer = '/indeterminate';

  static const String pricePointer = '/price';

  static const String compareAtPricePointer = '/compareAtPrice';

  static const String currencyPointer = '/currency';

  static const String compareAtBindPointer = '/compareAtBind';

  static const String contractIdPointer = '/contractId';

  static const String visibleWhenPointer = '/visibleWhen';

  static const String stylePointer = '/style';

  DisplayUiNodeCopyWith get copyWith => _DisplayUiNodeCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DisplayUiNode &&
        this.contractId == other.contractId &&
        this.visibleWhen == other.visibleWhen &&
        this.style == other.style &&
        this.text == other.text &&
        this.displayType == other.displayType &&
        this.bind == other.bind &&
        this.template == other.template &&
        this.variant == other.variant &&
        this.src == other.src &&
        this.alt == other.alt &&
        this.fit == other.fit &&
        this.width == other.width &&
        this.height == other.height &&
        this.icon == other.icon &&
        this.size == other.size &&
        this.value == other.value &&
        this.indeterminate == other.indeterminate &&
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
    text,
    displayType,
    bind,
    template,
    variant,
    src,
    alt,
    fit,
    width,
    height,
    icon,
    size,
    value,
    indeterminate,
    price,
    compareAtPrice,
    currency,
    compareAtBind,
  ]);

  @override
  String toString() =>
      'DisplayUiNode(contractId: ${contractId}, visibleWhen: ${visibleWhen}, style: ${style}, text: ${text}, displayType: ${displayType}, bind: ${bind}, template: ${template}, variant: ${variant}, src: ${src}, alt: ${alt}, fit: ${fit}, width: ${width}, height: ${height}, icon: ${icon}, size: ${size}, value: ${value}, indeterminate: ${indeterminate}, price: ${price}, compareAtPrice: ${compareAtPrice}, currency: ${currency}, compareAtBind: ${compareAtBind})';

  static ZorphyBoundaryResult<DisplayUiNode> fromWire(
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
      return BoundaryErr<DisplayUiNode>(
        targetType: 'DisplayUiNode',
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
          'displayType',
          'bind',
          'template',
          'variant',
          'src',
          'alt',
          'fit',
          'width',
          'height',
          'icon',
          'size',
          'value',
          'indeterminate',
          'price',
          'compareAtPrice',
          'currency',
          'compareAtBind',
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
    final Object? raw_displayType = rawMap['displayType'];
    String? _displayType;
    if (raw_displayType != null) {
      _displayType = _boundaryAs<String>(
        raw_displayType,
        displayTypePointer,
        violations,
      );
    }
    final Object? raw_bind = rawMap['bind'];
    String? _bind;
    if (raw_bind != null) {
      _bind = _boundaryAs<String>(raw_bind, bindPointer, violations);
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
    final Object? raw_variant = rawMap['variant'];
    String? _variant;
    if (raw_variant != null) {
      _variant = _boundaryAs<String>(raw_variant, variantPointer, violations);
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
    final Object? raw_icon = rawMap['icon'];
    String? _icon;
    if (raw_icon != null) {
      _icon = _boundaryAs<String>(raw_icon, iconPointer, violations);
    }
    final Object? raw_size = rawMap['size'];
    double? _size;
    if (raw_size != null) {
      _size = _boundaryDouble(raw_size, sizePointer, violations);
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
      return BoundaryErr<DisplayUiNode>(
        targetType: 'DisplayUiNode',
        violations: violations,
      );
    }
    return BoundaryOk<DisplayUiNode>(
      DisplayUiNode.fromTrusted(
        text: _text,
        displayType: _displayType,
        bind: _bind,
        template: _template,
        variant: _variant,
        src: _src,
        alt: _alt,
        fit: _fit,
        width: _width,
        height: _height,
        icon: _icon,
        size: _size,
        value: _value,
        indeterminate: _indeterminate,
        price: _price,
        compareAtPrice: _compareAtPrice,
        currency: _currency,
        compareAtBind: _compareAtBind,
        contractId: _contractId!,
        visibleWhen: _visibleWhen,
        style: _style,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding DisplayUiNode',
      );
    }
    final map = <String, Object?>{'nodeType': 'display_ui_node'};
    final _text = this.text;
    if (_text != null) {
      map['text'] = _text;
    }
    final _displayType = this.displayType;
    if (_displayType != null) {
      map['displayType'] = _displayType;
    }
    final _bind = this.bind;
    if (_bind != null) {
      map['bind'] = _bind;
    }
    final _template = this.template;
    if (_template != null) {
      map['template'] = _template;
    }
    final _variant = this.variant;
    if (_variant != null) {
      map['variant'] = _variant;
    }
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
    final _icon = this.icon;
    if (_icon != null) {
      map['icon'] = _icon;
    }
    final _size = this.size;
    if (_size != null) {
      map['size'] = _size;
    }
    final _value = this.value;
    if (_value != null) {
      map['value'] = _value;
    }
    final _indeterminate = this.indeterminate;
    if (_indeterminate != null) {
      map['indeterminate'] = _indeterminate;
    }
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
      textPointer => ZorphyLens<DisplayUiNode, Object?>(
        path: textPointer,
        get: (root) => root.text,
        set: (root, value) => root.copyWith(text: value as String?),
      ),
      displayTypePointer => ZorphyLens<DisplayUiNode, Object?>(
        path: displayTypePointer,
        get: (root) => root.displayType,
        set: (root, value) => root.copyWith(displayType: value as String?),
      ),
      bindPointer => ZorphyLens<DisplayUiNode, Object?>(
        path: bindPointer,
        get: (root) => root.bind,
        set: (root, value) => root.copyWith(bind: value as String?),
      ),
      templatePointer => ZorphyLens<DisplayUiNode, Object?>(
        path: templatePointer,
        get: (root) => root.template,
        set: (root, value) => root.copyWith(template: value as String?),
      ),
      variantPointer => ZorphyLens<DisplayUiNode, Object?>(
        path: variantPointer,
        get: (root) => root.variant,
        set: (root, value) => root.copyWith(variant: value as String?),
      ),
      srcPointer => ZorphyLens<DisplayUiNode, Object?>(
        path: srcPointer,
        get: (root) => root.src,
        set: (root, value) => root.copyWith(src: value as String?),
      ),
      altPointer => ZorphyLens<DisplayUiNode, Object?>(
        path: altPointer,
        get: (root) => root.alt,
        set: (root, value) => root.copyWith(alt: value as String?),
      ),
      fitPointer => ZorphyLens<DisplayUiNode, Object?>(
        path: fitPointer,
        get: (root) => root.fit,
        set: (root, value) => root.copyWith(fit: value as String?),
      ),
      widthPointer => ZorphyLens<DisplayUiNode, Object?>(
        path: widthPointer,
        get: (root) => root.width,
        set: (root, value) => root.copyWith(width: value as double?),
      ),
      heightPointer => ZorphyLens<DisplayUiNode, Object?>(
        path: heightPointer,
        get: (root) => root.height,
        set: (root, value) => root.copyWith(height: value as double?),
      ),
      iconPointer => ZorphyLens<DisplayUiNode, Object?>(
        path: iconPointer,
        get: (root) => root.icon,
        set: (root, value) => root.copyWith(icon: value as String?),
      ),
      sizePointer => ZorphyLens<DisplayUiNode, Object?>(
        path: sizePointer,
        get: (root) => root.size,
        set: (root, value) => root.copyWith(size: value as double?),
      ),
      valuePointer => ZorphyLens<DisplayUiNode, Object?>(
        path: valuePointer,
        get: (root) => root.value,
        set: (root, value) => root.copyWith(value: value as double?),
      ),
      indeterminatePointer => ZorphyLens<DisplayUiNode, Object?>(
        path: indeterminatePointer,
        get: (root) => root.indeterminate,
        set: (root, value) => root.copyWith(indeterminate: value as bool?),
      ),
      pricePointer => ZorphyLens<DisplayUiNode, Object?>(
        path: pricePointer,
        get: (root) => root.price,
        set: (root, value) => root.copyWith(price: value as double?),
      ),
      compareAtPricePointer => ZorphyLens<DisplayUiNode, Object?>(
        path: compareAtPricePointer,
        get: (root) => root.compareAtPrice,
        set: (root, value) => root.copyWith(compareAtPrice: value as double?),
      ),
      currencyPointer => ZorphyLens<DisplayUiNode, Object?>(
        path: currencyPointer,
        get: (root) => root.currency,
        set: (root, value) => root.copyWith(currency: value as String?),
      ),
      compareAtBindPointer => ZorphyLens<DisplayUiNode, Object?>(
        path: compareAtBindPointer,
        get: (root) => root.compareAtBind,
        set: (root, value) => root.copyWith(compareAtBind: value as String?),
      ),
      contractIdPointer => ZorphyLens<DisplayUiNode, Object?>(
        path: contractIdPointer,
        get: (root) => root.contractId,
        set: (root, value) => root.copyWith(contractId: value as String),
      ),
      visibleWhenPointer => ZorphyLens<DisplayUiNode, Object?>(
        path: visibleWhenPointer,
        get: (root) => root.visibleWhen,
        set: (root, value) => root.copyWith(visibleWhen: value as String?),
      ),
      stylePointer => ZorphyLens<DisplayUiNode, Object?>(
        path: stylePointer,
        get: (root) => root.style,
        set: (root, value) => root.copyWith(style: value as UiStyle?),
      ),
      _ => null,
    };
  }
}

abstract interface class DisplayUiNodeCopyWith {
  DisplayUiNode call({
    String? contractId,
    String? visibleWhen,
    UiStyle? style,
    String? text,
    String? displayType,
    String? bind,
    String? template,
    String? variant,
    String? src,
    String? alt,
    String? fit,
    double? width,
    double? height,
    String? icon,
    double? size,
    double? value,
    bool? indeterminate,
    double? price,
    double? compareAtPrice,
    String? currency,
    String? compareAtBind,
  });
}

final class _DisplayUiNodeCopyWith implements DisplayUiNodeCopyWith {
  const _DisplayUiNodeCopyWith(this._value);

  final DisplayUiNode _value;

  @override
  DisplayUiNode call({
    Object? contractId,
    Object? visibleWhen = _sentinel,
    Object? style = _sentinel,
    Object? text = _sentinel,
    Object? displayType = _sentinel,
    Object? bind = _sentinel,
    Object? template = _sentinel,
    Object? variant = _sentinel,
    Object? src = _sentinel,
    Object? alt = _sentinel,
    Object? fit = _sentinel,
    Object? width = _sentinel,
    Object? height = _sentinel,
    Object? icon = _sentinel,
    Object? size = _sentinel,
    Object? value = _sentinel,
    Object? indeterminate = _sentinel,
    Object? price = _sentinel,
    Object? compareAtPrice = _sentinel,
    Object? currency = _sentinel,
    Object? compareAtBind = _sentinel,
  }) {
    _value;
    return DisplayUiNode.fromTrusted(
      contractId: contractId == null ? _value.contractId : contractId as String,
      visibleWhen: _zorphyCopyWithIdentical(visibleWhen, _sentinel)
          ? _value.visibleWhen
          : visibleWhen as String?,
      style: _zorphyCopyWithIdentical(style, _sentinel)
          ? _value.style
          : style as UiStyle?,
      text: _zorphyCopyWithIdentical(text, _sentinel)
          ? _value.text
          : text as String?,
      displayType: _zorphyCopyWithIdentical(displayType, _sentinel)
          ? _value.displayType
          : displayType as String?,
      bind: _zorphyCopyWithIdentical(bind, _sentinel)
          ? _value.bind
          : bind as String?,
      template: _zorphyCopyWithIdentical(template, _sentinel)
          ? _value.template
          : template as String?,
      variant: _zorphyCopyWithIdentical(variant, _sentinel)
          ? _value.variant
          : variant as String?,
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
      icon: _zorphyCopyWithIdentical(icon, _sentinel)
          ? _value.icon
          : icon as String?,
      size: _zorphyCopyWithIdentical(size, _sentinel)
          ? _value.size
          : size as double?,
      value: _zorphyCopyWithIdentical(value, _sentinel)
          ? _value.value
          : value as double?,
      indeterminate: _zorphyCopyWithIdentical(indeterminate, _sentinel)
          ? _value.indeterminate
          : indeterminate as bool?,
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

final class InteractiveUiNode extends UiNode implements ZorphyValueBase {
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
  }) : options = options == null ? null : List<String>.of(options),
       onTapIntent = onTapIntent == null
           ? null
           : Map<String, Object?>.of(onTapIntent),
       onSubmittedIntent = onSubmittedIntent == null
           ? null
           : Map<String, Object?>.of(onSubmittedIntent);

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

final class CollectionUiNode extends UiNode implements ZorphyValueBase {
  CollectionUiNode.fromTrusted({
    required this.contractId,
    this.visibleWhen,
    this.style,
    required List<UiNode> items,
  }) : items = List<UiNode>.of(items);

  @override
  final String contractId;

  @override
  final String? visibleWhen;

  @override
  final UiStyle? style;

  final List<UiNode> items;

  static const CollectionUiNodeLenses lenses = CollectionUiNodeLenses();

  static const String itemsPointer = '/items';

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
        ZorphyCollections.equals(this.items, other.items);
  }

  @override
  int get hashCode => Object.hashAll([
    contractId,
    visibleWhen,
    style,
    ZorphyCollections.hash(items),
  ]);

  @override
  String toString() =>
      'CollectionUiNode(contractId: ${contractId}, visibleWhen: ${visibleWhen}, style: ${style}, items: ${items})';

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
    );
  }
}

final class SlotUiNode extends UiNode implements ZorphyValueBase {
  const SlotUiNode.fromTrusted({
    required this.contractId,
    this.visibleWhen,
    this.style,
    required this.slotName,
  });

  @override
  final String contractId;

  @override
  final String? visibleWhen;

  @override
  final UiStyle? style;

  final String slotName;

  static const SlotUiNodeLenses lenses = SlotUiNodeLenses();

  static const String slotNamePointer = '/slotName';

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
        this.slotName == other.slotName;
  }

  @override
  int get hashCode =>
      Object.hashAll([contractId, visibleWhen, style, slotName]);

  @override
  String toString() =>
      'SlotUiNode(contractId: ${contractId}, visibleWhen: ${visibleWhen}, style: ${style}, slotName: ${slotName})';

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
    return switch (seed % 5) {
      0 => LayoutUiNodeMockData.single(seed: seed, depth: depth),
      1 => DisplayUiNodeMockData.single(seed: seed, depth: depth),
      2 => InteractiveUiNodeMockData.single(seed: seed, depth: depth),
      3 => CollectionUiNodeMockData.single(seed: seed, depth: depth),
      4 => SlotUiNodeMockData.single(seed: seed, depth: depth),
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
    return LayoutUiNode.fromTrusted(
      children: [?UiNodeMockData.maybeSingle(seed: seed, depth: depth + 1)],
      contractId: 'contractid-${seed}',
      visibleWhen: 'visiblewhen-${seed}',
      style: UiStyleMockData.maybeSingle(seed: seed, depth: depth + 1),
    );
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

class DisplayUiNodeMockData {
  DisplayUiNodeMockData._();

  static DisplayUiNode single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'DisplayUiNodeMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return DisplayUiNode.fromTrusted(
      text: 'text-${seed}',
      displayType: 'displaytype-${seed}',
      bind: 'bind-${seed}',
      template: 'template-${seed}',
      variant: 'variant-${seed}',
      src: 'src-${seed}',
      alt: 'alt-${seed}',
      fit: 'fit-${seed}',
      width: (seed % 97 + 854).toDouble() + 0.5,
      height: (seed % 97 + 703).toDouble() + 0.5,
      icon: 'icon-${seed}',
      size: (seed % 97 + 753).toDouble() + 0.5,
      value: (seed % 97 + 721).toDouble() + 0.5,
      indeterminate: (seed + 275) % 2 == 0,
      price: (seed % 97 + 601).toDouble() + 0.5,
      compareAtPrice: (seed % 97 + 553).toDouble() + 0.5,
      currency: 'currency-${seed}',
      compareAtBind: 'compareatbind-${seed}',
      contractId: 'contractid-${seed}',
      visibleWhen: 'visiblewhen-${seed}',
      style: UiStyleMockData.maybeSingle(seed: seed, depth: depth + 1),
    );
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

/// Typed lenses over [LayoutUiNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `LayoutUiNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class LayoutUiNodeLenses {
  const LayoutUiNodeLenses();

  ZorphyLens<LayoutUiNode, List<UiNode>> get children =>
      const ZorphyLens<LayoutUiNode, List<UiNode>>(
        path: LayoutUiNode.childrenPointer,
        get: _getChildren,
        set: _setChildren,
      );

  static List<UiNode> _getChildren(LayoutUiNode root) => root.children;

  static LayoutUiNode _setChildren(LayoutUiNode root, List<UiNode> value) =>
      root.copyWith(children: value);

  ZorphyLens<LayoutUiNode, String> get contractId =>
      const ZorphyLens<LayoutUiNode, String>(
        path: LayoutUiNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static String _getContractId(LayoutUiNode root) => root.contractId;

  static LayoutUiNode _setContractId(LayoutUiNode root, String value) =>
      root.copyWith(contractId: value);

  ZorphyLens<LayoutUiNode, String?> get visibleWhen =>
      const ZorphyLens<LayoutUiNode, String?>(
        path: LayoutUiNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static String? _getVisibleWhen(LayoutUiNode root) => root.visibleWhen;

  static LayoutUiNode _setVisibleWhen(LayoutUiNode root, String? value) =>
      root.copyWith(visibleWhen: value);

  ZorphyLens<LayoutUiNode, UiStyle?> get style =>
      const ZorphyLens<LayoutUiNode, UiStyle?>(
        path: LayoutUiNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static UiStyle? _getStyle(LayoutUiNode root) => root.style;

  static LayoutUiNode _setStyle(LayoutUiNode root, UiStyle? value) =>
      root.copyWith(style: value);
}

/// Typed lenses over [DisplayUiNode] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `DisplayUiNode.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class DisplayUiNodeLenses {
  const DisplayUiNodeLenses();

  ZorphyLens<DisplayUiNode, String?> get text =>
      const ZorphyLens<DisplayUiNode, String?>(
        path: DisplayUiNode.textPointer,
        get: _getText,
        set: _setText,
      );

  static String? _getText(DisplayUiNode root) => root.text;

  static DisplayUiNode _setText(DisplayUiNode root, String? value) =>
      root.copyWith(text: value);

  ZorphyLens<DisplayUiNode, String?> get displayType =>
      const ZorphyLens<DisplayUiNode, String?>(
        path: DisplayUiNode.displayTypePointer,
        get: _getDisplayType,
        set: _setDisplayType,
      );

  static String? _getDisplayType(DisplayUiNode root) => root.displayType;

  static DisplayUiNode _setDisplayType(DisplayUiNode root, String? value) =>
      root.copyWith(displayType: value);

  ZorphyLens<DisplayUiNode, String?> get bind =>
      const ZorphyLens<DisplayUiNode, String?>(
        path: DisplayUiNode.bindPointer,
        get: _getBind,
        set: _setBind,
      );

  static String? _getBind(DisplayUiNode root) => root.bind;

  static DisplayUiNode _setBind(DisplayUiNode root, String? value) =>
      root.copyWith(bind: value);

  ZorphyLens<DisplayUiNode, String?> get template =>
      const ZorphyLens<DisplayUiNode, String?>(
        path: DisplayUiNode.templatePointer,
        get: _getTemplate,
        set: _setTemplate,
      );

  static String? _getTemplate(DisplayUiNode root) => root.template;

  static DisplayUiNode _setTemplate(DisplayUiNode root, String? value) =>
      root.copyWith(template: value);

  ZorphyLens<DisplayUiNode, String?> get variant =>
      const ZorphyLens<DisplayUiNode, String?>(
        path: DisplayUiNode.variantPointer,
        get: _getVariant,
        set: _setVariant,
      );

  static String? _getVariant(DisplayUiNode root) => root.variant;

  static DisplayUiNode _setVariant(DisplayUiNode root, String? value) =>
      root.copyWith(variant: value);

  ZorphyLens<DisplayUiNode, String?> get src =>
      const ZorphyLens<DisplayUiNode, String?>(
        path: DisplayUiNode.srcPointer,
        get: _getSrc,
        set: _setSrc,
      );

  static String? _getSrc(DisplayUiNode root) => root.src;

  static DisplayUiNode _setSrc(DisplayUiNode root, String? value) =>
      root.copyWith(src: value);

  ZorphyLens<DisplayUiNode, String?> get alt =>
      const ZorphyLens<DisplayUiNode, String?>(
        path: DisplayUiNode.altPointer,
        get: _getAlt,
        set: _setAlt,
      );

  static String? _getAlt(DisplayUiNode root) => root.alt;

  static DisplayUiNode _setAlt(DisplayUiNode root, String? value) =>
      root.copyWith(alt: value);

  ZorphyLens<DisplayUiNode, String?> get fit =>
      const ZorphyLens<DisplayUiNode, String?>(
        path: DisplayUiNode.fitPointer,
        get: _getFit,
        set: _setFit,
      );

  static String? _getFit(DisplayUiNode root) => root.fit;

  static DisplayUiNode _setFit(DisplayUiNode root, String? value) =>
      root.copyWith(fit: value);

  ZorphyLens<DisplayUiNode, double?> get width =>
      const ZorphyLens<DisplayUiNode, double?>(
        path: DisplayUiNode.widthPointer,
        get: _getWidth,
        set: _setWidth,
      );

  static double? _getWidth(DisplayUiNode root) => root.width;

  static DisplayUiNode _setWidth(DisplayUiNode root, double? value) =>
      root.copyWith(width: value);

  ZorphyLens<DisplayUiNode, double?> get height =>
      const ZorphyLens<DisplayUiNode, double?>(
        path: DisplayUiNode.heightPointer,
        get: _getHeight,
        set: _setHeight,
      );

  static double? _getHeight(DisplayUiNode root) => root.height;

  static DisplayUiNode _setHeight(DisplayUiNode root, double? value) =>
      root.copyWith(height: value);

  ZorphyLens<DisplayUiNode, String?> get icon =>
      const ZorphyLens<DisplayUiNode, String?>(
        path: DisplayUiNode.iconPointer,
        get: _getIcon,
        set: _setIcon,
      );

  static String? _getIcon(DisplayUiNode root) => root.icon;

  static DisplayUiNode _setIcon(DisplayUiNode root, String? value) =>
      root.copyWith(icon: value);

  ZorphyLens<DisplayUiNode, double?> get size =>
      const ZorphyLens<DisplayUiNode, double?>(
        path: DisplayUiNode.sizePointer,
        get: _getSize,
        set: _setSize,
      );

  static double? _getSize(DisplayUiNode root) => root.size;

  static DisplayUiNode _setSize(DisplayUiNode root, double? value) =>
      root.copyWith(size: value);

  ZorphyLens<DisplayUiNode, double?> get value =>
      const ZorphyLens<DisplayUiNode, double?>(
        path: DisplayUiNode.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static double? _getValue(DisplayUiNode root) => root.value;

  static DisplayUiNode _setValue(DisplayUiNode root, double? value) =>
      root.copyWith(value: value);

  ZorphyLens<DisplayUiNode, bool?> get indeterminate =>
      const ZorphyLens<DisplayUiNode, bool?>(
        path: DisplayUiNode.indeterminatePointer,
        get: _getIndeterminate,
        set: _setIndeterminate,
      );

  static bool? _getIndeterminate(DisplayUiNode root) => root.indeterminate;

  static DisplayUiNode _setIndeterminate(DisplayUiNode root, bool? value) =>
      root.copyWith(indeterminate: value);

  ZorphyLens<DisplayUiNode, double?> get price =>
      const ZorphyLens<DisplayUiNode, double?>(
        path: DisplayUiNode.pricePointer,
        get: _getPrice,
        set: _setPrice,
      );

  static double? _getPrice(DisplayUiNode root) => root.price;

  static DisplayUiNode _setPrice(DisplayUiNode root, double? value) =>
      root.copyWith(price: value);

  ZorphyLens<DisplayUiNode, double?> get compareAtPrice =>
      const ZorphyLens<DisplayUiNode, double?>(
        path: DisplayUiNode.compareAtPricePointer,
        get: _getCompareAtPrice,
        set: _setCompareAtPrice,
      );

  static double? _getCompareAtPrice(DisplayUiNode root) => root.compareAtPrice;

  static DisplayUiNode _setCompareAtPrice(DisplayUiNode root, double? value) =>
      root.copyWith(compareAtPrice: value);

  ZorphyLens<DisplayUiNode, String?> get currency =>
      const ZorphyLens<DisplayUiNode, String?>(
        path: DisplayUiNode.currencyPointer,
        get: _getCurrency,
        set: _setCurrency,
      );

  static String? _getCurrency(DisplayUiNode root) => root.currency;

  static DisplayUiNode _setCurrency(DisplayUiNode root, String? value) =>
      root.copyWith(currency: value);

  ZorphyLens<DisplayUiNode, String?> get compareAtBind =>
      const ZorphyLens<DisplayUiNode, String?>(
        path: DisplayUiNode.compareAtBindPointer,
        get: _getCompareAtBind,
        set: _setCompareAtBind,
      );

  static String? _getCompareAtBind(DisplayUiNode root) => root.compareAtBind;

  static DisplayUiNode _setCompareAtBind(DisplayUiNode root, String? value) =>
      root.copyWith(compareAtBind: value);

  ZorphyLens<DisplayUiNode, String> get contractId =>
      const ZorphyLens<DisplayUiNode, String>(
        path: DisplayUiNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static String _getContractId(DisplayUiNode root) => root.contractId;

  static DisplayUiNode _setContractId(DisplayUiNode root, String value) =>
      root.copyWith(contractId: value);

  ZorphyLens<DisplayUiNode, String?> get visibleWhen =>
      const ZorphyLens<DisplayUiNode, String?>(
        path: DisplayUiNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static String? _getVisibleWhen(DisplayUiNode root) => root.visibleWhen;

  static DisplayUiNode _setVisibleWhen(DisplayUiNode root, String? value) =>
      root.copyWith(visibleWhen: value);

  ZorphyLens<DisplayUiNode, UiStyle?> get style =>
      const ZorphyLens<DisplayUiNode, UiStyle?>(
        path: DisplayUiNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static UiStyle? _getStyle(DisplayUiNode root) => root.style;

  static DisplayUiNode _setStyle(DisplayUiNode root, UiStyle? value) =>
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

/// Typed field descriptors over [LayoutUiNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `LayoutUiNodeFields.all`.
abstract final class LayoutUiNodeFields {
  static const ZorphyField<LayoutUiNode, List<UiNode>> children =
      ZorphyField<LayoutUiNode, List<UiNode>>(
        name: 'children',
        jsonKey: 'children',
        pointer: LayoutUiNode.childrenPointer,
        get: _getChildren,
        set: _setChildren,
      );

  static const ZorphyField<LayoutUiNode, String> contractId =
      ZorphyField<LayoutUiNode, String>(
        name: 'contractId',
        jsonKey: 'contractId',
        pointer: LayoutUiNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static const ZorphyField<LayoutUiNode, String?> visibleWhen =
      ZorphyField<LayoutUiNode, String?>(
        name: 'visibleWhen',
        jsonKey: 'visibleWhen',
        pointer: LayoutUiNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static const ZorphyField<LayoutUiNode, UiStyle?> style =
      ZorphyField<LayoutUiNode, UiStyle?>(
        name: 'style',
        jsonKey: 'style',
        pointer: LayoutUiNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static final List<ZorphyField<LayoutUiNode, Object?>> all = List.unmodifiable(
    [
      children.asObject,
      contractId.asObject,
      visibleWhen.asObject,
      style.asObject,
    ],
  );

  static List<UiNode> _getChildren(LayoutUiNode root) => root.children;

  static LayoutUiNode _setChildren(LayoutUiNode root, List<UiNode> value) =>
      root.copyWith(children: value);

  static String _getContractId(LayoutUiNode root) => root.contractId;

  static LayoutUiNode _setContractId(LayoutUiNode root, String value) =>
      root.copyWith(contractId: value);

  static String? _getVisibleWhen(LayoutUiNode root) => root.visibleWhen;

  static LayoutUiNode _setVisibleWhen(LayoutUiNode root, String? value) =>
      root.copyWith(visibleWhen: value);

  static UiStyle? _getStyle(LayoutUiNode root) => root.style;

  static LayoutUiNode _setStyle(LayoutUiNode root, UiStyle? value) =>
      root.copyWith(style: value);
}

/// Typed field descriptors over [DisplayUiNode] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `DisplayUiNodeFields.all`.
abstract final class DisplayUiNodeFields {
  static const ZorphyField<DisplayUiNode, String?> text =
      ZorphyField<DisplayUiNode, String?>(
        name: 'text',
        jsonKey: 'text',
        pointer: DisplayUiNode.textPointer,
        get: _getText,
        set: _setText,
      );

  static const ZorphyField<DisplayUiNode, String?> displayType =
      ZorphyField<DisplayUiNode, String?>(
        name: 'displayType',
        jsonKey: 'displayType',
        pointer: DisplayUiNode.displayTypePointer,
        get: _getDisplayType,
        set: _setDisplayType,
      );

  static const ZorphyField<DisplayUiNode, String?> bind =
      ZorphyField<DisplayUiNode, String?>(
        name: 'bind',
        jsonKey: 'bind',
        pointer: DisplayUiNode.bindPointer,
        get: _getBind,
        set: _setBind,
      );

  static const ZorphyField<DisplayUiNode, String?> template =
      ZorphyField<DisplayUiNode, String?>(
        name: 'template',
        jsonKey: 'template',
        pointer: DisplayUiNode.templatePointer,
        get: _getTemplate,
        set: _setTemplate,
      );

  static const ZorphyField<DisplayUiNode, String?> variant =
      ZorphyField<DisplayUiNode, String?>(
        name: 'variant',
        jsonKey: 'variant',
        pointer: DisplayUiNode.variantPointer,
        get: _getVariant,
        set: _setVariant,
      );

  static const ZorphyField<DisplayUiNode, String?> src =
      ZorphyField<DisplayUiNode, String?>(
        name: 'src',
        jsonKey: 'src',
        pointer: DisplayUiNode.srcPointer,
        get: _getSrc,
        set: _setSrc,
      );

  static const ZorphyField<DisplayUiNode, String?> alt =
      ZorphyField<DisplayUiNode, String?>(
        name: 'alt',
        jsonKey: 'alt',
        pointer: DisplayUiNode.altPointer,
        get: _getAlt,
        set: _setAlt,
      );

  static const ZorphyField<DisplayUiNode, String?> fit =
      ZorphyField<DisplayUiNode, String?>(
        name: 'fit',
        jsonKey: 'fit',
        pointer: DisplayUiNode.fitPointer,
        get: _getFit,
        set: _setFit,
      );

  static const ZorphyField<DisplayUiNode, double?> width =
      ZorphyField<DisplayUiNode, double?>(
        name: 'width',
        jsonKey: 'width',
        pointer: DisplayUiNode.widthPointer,
        get: _getWidth,
        set: _setWidth,
      );

  static const ZorphyField<DisplayUiNode, double?> height =
      ZorphyField<DisplayUiNode, double?>(
        name: 'height',
        jsonKey: 'height',
        pointer: DisplayUiNode.heightPointer,
        get: _getHeight,
        set: _setHeight,
      );

  static const ZorphyField<DisplayUiNode, String?> icon =
      ZorphyField<DisplayUiNode, String?>(
        name: 'icon',
        jsonKey: 'icon',
        pointer: DisplayUiNode.iconPointer,
        get: _getIcon,
        set: _setIcon,
      );

  static const ZorphyField<DisplayUiNode, double?> size =
      ZorphyField<DisplayUiNode, double?>(
        name: 'size',
        jsonKey: 'size',
        pointer: DisplayUiNode.sizePointer,
        get: _getSize,
        set: _setSize,
      );

  static const ZorphyField<DisplayUiNode, double?> value =
      ZorphyField<DisplayUiNode, double?>(
        name: 'value',
        jsonKey: 'value',
        pointer: DisplayUiNode.valuePointer,
        get: _getValue,
        set: _setValue,
      );

  static const ZorphyField<DisplayUiNode, bool?> indeterminate =
      ZorphyField<DisplayUiNode, bool?>(
        name: 'indeterminate',
        jsonKey: 'indeterminate',
        pointer: DisplayUiNode.indeterminatePointer,
        get: _getIndeterminate,
        set: _setIndeterminate,
      );

  static const ZorphyField<DisplayUiNode, double?> price =
      ZorphyField<DisplayUiNode, double?>(
        name: 'price',
        jsonKey: 'price',
        pointer: DisplayUiNode.pricePointer,
        get: _getPrice,
        set: _setPrice,
      );

  static const ZorphyField<DisplayUiNode, double?> compareAtPrice =
      ZorphyField<DisplayUiNode, double?>(
        name: 'compareAtPrice',
        jsonKey: 'compareAtPrice',
        pointer: DisplayUiNode.compareAtPricePointer,
        get: _getCompareAtPrice,
        set: _setCompareAtPrice,
      );

  static const ZorphyField<DisplayUiNode, String?> currency =
      ZorphyField<DisplayUiNode, String?>(
        name: 'currency',
        jsonKey: 'currency',
        pointer: DisplayUiNode.currencyPointer,
        get: _getCurrency,
        set: _setCurrency,
      );

  static const ZorphyField<DisplayUiNode, String?> compareAtBind =
      ZorphyField<DisplayUiNode, String?>(
        name: 'compareAtBind',
        jsonKey: 'compareAtBind',
        pointer: DisplayUiNode.compareAtBindPointer,
        get: _getCompareAtBind,
        set: _setCompareAtBind,
      );

  static const ZorphyField<DisplayUiNode, String> contractId =
      ZorphyField<DisplayUiNode, String>(
        name: 'contractId',
        jsonKey: 'contractId',
        pointer: DisplayUiNode.contractIdPointer,
        get: _getContractId,
        set: _setContractId,
      );

  static const ZorphyField<DisplayUiNode, String?> visibleWhen =
      ZorphyField<DisplayUiNode, String?>(
        name: 'visibleWhen',
        jsonKey: 'visibleWhen',
        pointer: DisplayUiNode.visibleWhenPointer,
        get: _getVisibleWhen,
        set: _setVisibleWhen,
      );

  static const ZorphyField<DisplayUiNode, UiStyle?> style =
      ZorphyField<DisplayUiNode, UiStyle?>(
        name: 'style',
        jsonKey: 'style',
        pointer: DisplayUiNode.stylePointer,
        get: _getStyle,
        set: _setStyle,
      );

  static final List<ZorphyField<DisplayUiNode, Object?>> all =
      List.unmodifiable([
        text.asObject,
        displayType.asObject,
        bind.asObject,
        template.asObject,
        variant.asObject,
        src.asObject,
        alt.asObject,
        fit.asObject,
        width.asObject,
        height.asObject,
        icon.asObject,
        size.asObject,
        value.asObject,
        indeterminate.asObject,
        price.asObject,
        compareAtPrice.asObject,
        currency.asObject,
        compareAtBind.asObject,
        contractId.asObject,
        visibleWhen.asObject,
        style.asObject,
      ]);

  static String? _getText(DisplayUiNode root) => root.text;

  static DisplayUiNode _setText(DisplayUiNode root, String? value) =>
      root.copyWith(text: value);

  static String? _getDisplayType(DisplayUiNode root) => root.displayType;

  static DisplayUiNode _setDisplayType(DisplayUiNode root, String? value) =>
      root.copyWith(displayType: value);

  static String? _getBind(DisplayUiNode root) => root.bind;

  static DisplayUiNode _setBind(DisplayUiNode root, String? value) =>
      root.copyWith(bind: value);

  static String? _getTemplate(DisplayUiNode root) => root.template;

  static DisplayUiNode _setTemplate(DisplayUiNode root, String? value) =>
      root.copyWith(template: value);

  static String? _getVariant(DisplayUiNode root) => root.variant;

  static DisplayUiNode _setVariant(DisplayUiNode root, String? value) =>
      root.copyWith(variant: value);

  static String? _getSrc(DisplayUiNode root) => root.src;

  static DisplayUiNode _setSrc(DisplayUiNode root, String? value) =>
      root.copyWith(src: value);

  static String? _getAlt(DisplayUiNode root) => root.alt;

  static DisplayUiNode _setAlt(DisplayUiNode root, String? value) =>
      root.copyWith(alt: value);

  static String? _getFit(DisplayUiNode root) => root.fit;

  static DisplayUiNode _setFit(DisplayUiNode root, String? value) =>
      root.copyWith(fit: value);

  static double? _getWidth(DisplayUiNode root) => root.width;

  static DisplayUiNode _setWidth(DisplayUiNode root, double? value) =>
      root.copyWith(width: value);

  static double? _getHeight(DisplayUiNode root) => root.height;

  static DisplayUiNode _setHeight(DisplayUiNode root, double? value) =>
      root.copyWith(height: value);

  static String? _getIcon(DisplayUiNode root) => root.icon;

  static DisplayUiNode _setIcon(DisplayUiNode root, String? value) =>
      root.copyWith(icon: value);

  static double? _getSize(DisplayUiNode root) => root.size;

  static DisplayUiNode _setSize(DisplayUiNode root, double? value) =>
      root.copyWith(size: value);

  static double? _getValue(DisplayUiNode root) => root.value;

  static DisplayUiNode _setValue(DisplayUiNode root, double? value) =>
      root.copyWith(value: value);

  static bool? _getIndeterminate(DisplayUiNode root) => root.indeterminate;

  static DisplayUiNode _setIndeterminate(DisplayUiNode root, bool? value) =>
      root.copyWith(indeterminate: value);

  static double? _getPrice(DisplayUiNode root) => root.price;

  static DisplayUiNode _setPrice(DisplayUiNode root, double? value) =>
      root.copyWith(price: value);

  static double? _getCompareAtPrice(DisplayUiNode root) => root.compareAtPrice;

  static DisplayUiNode _setCompareAtPrice(DisplayUiNode root, double? value) =>
      root.copyWith(compareAtPrice: value);

  static String? _getCurrency(DisplayUiNode root) => root.currency;

  static DisplayUiNode _setCurrency(DisplayUiNode root, String? value) =>
      root.copyWith(currency: value);

  static String? _getCompareAtBind(DisplayUiNode root) => root.compareAtBind;

  static DisplayUiNode _setCompareAtBind(DisplayUiNode root, String? value) =>
      root.copyWith(compareAtBind: value);

  static String _getContractId(DisplayUiNode root) => root.contractId;

  static DisplayUiNode _setContractId(DisplayUiNode root, String value) =>
      root.copyWith(contractId: value);

  static String? _getVisibleWhen(DisplayUiNode root) => root.visibleWhen;

  static DisplayUiNode _setVisibleWhen(DisplayUiNode root, String? value) =>
      root.copyWith(visibleWhen: value);

  static UiStyle? _getStyle(DisplayUiNode root) => root.style;

  static DisplayUiNode _setStyle(DisplayUiNode root, UiStyle? value) =>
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
        contractId.asObject,
        visibleWhen.asObject,
        style.asObject,
      ]);

  static List<UiNode> _getItems(CollectionUiNode root) => root.items;

  static CollectionUiNode _setItems(
    CollectionUiNode root,
    List<UiNode> value,
  ) => root.copyWith(items: value);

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
    contractId.asObject,
    visibleWhen.asObject,
    style.asObject,
  ]);

  static String _getSlotName(SlotUiNode root) => root.slotName;

  static SlotUiNode _setSlotName(SlotUiNode root, String value) =>
      root.copyWith(slotName: value);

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

extension LayoutUiNodeMorphing on LayoutUiNode {
  DisplayUiNode changeToDisplayUiNode({
    String? text,
    String? displayType,
    String? bind,
    String? template,
    String? variant,
    String? src,
    String? alt,
    String? fit,
    double? width,
    double? height,
    String? icon,
    double? size,
    double? value,
    bool? indeterminate,
    double? price,
    double? compareAtPrice,
    String? currency,
    String? compareAtBind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return DisplayUiNode.fromTrusted(
      text: text,
      displayType: displayType,
      bind: bind,
      template: template,
      variant: variant,
      src: src,
      alt: alt,
      fit: fit,
      width: width,
      height: height,
      icon: icon,
      size: size,
      value: value,
      indeterminate: indeterminate,
      price: price,
      compareAtPrice: compareAtPrice,
      currency: currency,
      compareAtBind: compareAtBind,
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
    String? visibleWhen,
    UiStyle? style,
  }) {
    return CollectionUiNode.fromTrusted(
      items: items,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  SlotUiNode changeToSlotUiNode({
    required String slotName,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return SlotUiNode.fromTrusted(
      slotName: slotName,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }
}

extension DisplayUiNodeMorphing on DisplayUiNode {
  LayoutUiNode changeToLayoutUiNode({
    required List<UiNode> children,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return LayoutUiNode.fromTrusted(
      children: children,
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
    String? visibleWhen,
    UiStyle? style,
  }) {
    return CollectionUiNode.fromTrusted(
      items: items,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  SlotUiNode changeToSlotUiNode({
    required String slotName,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return SlotUiNode.fromTrusted(
      slotName: slotName,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }
}

extension InteractiveUiNodeMorphing on InteractiveUiNode {
  LayoutUiNode changeToLayoutUiNode({
    required List<UiNode> children,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return LayoutUiNode.fromTrusted(
      children: children,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  DisplayUiNode changeToDisplayUiNode({
    String? text,
    String? displayType,
    String? bind,
    String? template,
    String? variant,
    String? src,
    String? alt,
    String? fit,
    double? width,
    double? height,
    String? icon,
    double? size,
    double? value,
    bool? indeterminate,
    double? price,
    double? compareAtPrice,
    String? currency,
    String? compareAtBind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return DisplayUiNode.fromTrusted(
      text: text,
      displayType: displayType,
      bind: bind ?? this.bind,
      template: template,
      variant: variant ?? this.variant,
      src: src,
      alt: alt,
      fit: fit,
      width: width,
      height: height,
      icon: icon,
      size: size,
      value: value,
      indeterminate: indeterminate,
      price: price,
      compareAtPrice: compareAtPrice,
      currency: currency,
      compareAtBind: compareAtBind,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  CollectionUiNode changeToCollectionUiNode({
    required List<UiNode> items,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return CollectionUiNode.fromTrusted(
      items: items,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  SlotUiNode changeToSlotUiNode({
    required String slotName,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return SlotUiNode.fromTrusted(
      slotName: slotName,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }
}

extension CollectionUiNodeMorphing on CollectionUiNode {
  LayoutUiNode changeToLayoutUiNode({
    required List<UiNode> children,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return LayoutUiNode.fromTrusted(
      children: children,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  DisplayUiNode changeToDisplayUiNode({
    String? text,
    String? displayType,
    String? bind,
    String? template,
    String? variant,
    String? src,
    String? alt,
    String? fit,
    double? width,
    double? height,
    String? icon,
    double? size,
    double? value,
    bool? indeterminate,
    double? price,
    double? compareAtPrice,
    String? currency,
    String? compareAtBind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return DisplayUiNode.fromTrusted(
      text: text,
      displayType: displayType,
      bind: bind,
      template: template,
      variant: variant,
      src: src,
      alt: alt,
      fit: fit,
      width: width,
      height: height,
      icon: icon,
      size: size,
      value: value,
      indeterminate: indeterminate,
      price: price,
      compareAtPrice: compareAtPrice,
      currency: currency,
      compareAtBind: compareAtBind,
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

  SlotUiNode changeToSlotUiNode({
    required String slotName,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return SlotUiNode.fromTrusted(
      slotName: slotName,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }
}

extension SlotUiNodeMorphing on SlotUiNode {
  LayoutUiNode changeToLayoutUiNode({
    required List<UiNode> children,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return LayoutUiNode.fromTrusted(
      children: children,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  DisplayUiNode changeToDisplayUiNode({
    String? text,
    String? displayType,
    String? bind,
    String? template,
    String? variant,
    String? src,
    String? alt,
    String? fit,
    double? width,
    double? height,
    String? icon,
    double? size,
    double? value,
    bool? indeterminate,
    double? price,
    double? compareAtPrice,
    String? currency,
    String? compareAtBind,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return DisplayUiNode.fromTrusted(
      text: text,
      displayType: displayType,
      bind: bind,
      template: template,
      variant: variant,
      src: src,
      alt: alt,
      fit: fit,
      width: width,
      height: height,
      icon: icon,
      size: size,
      value: value,
      indeterminate: indeterminate,
      price: price,
      compareAtPrice: compareAtPrice,
      currency: currency,
      compareAtBind: compareAtBind,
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
    String? visibleWhen,
    UiStyle? style,
  }) {
    return CollectionUiNode.fromTrusted(
      items: items,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }
}
