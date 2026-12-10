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

  static const String enabledPointer = '/enabled';

  static const String enabledWhenPointer = '/enabledWhen';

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
          expected: 'String (one of: layout_ui_node, display_ui_node, interactive_ui_node, collection_ui_node, slot_ui_node)',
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
  });

  @override
  final String contractId;

  @override
  final String? visibleWhen;

  @override
  final UiStyle? style;

  final String? text;

  static const DisplayUiNodeLenses lenses = DisplayUiNodeLenses();

  static const String textPointer = '/text';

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
        this.text == other.text;
  }

  @override
  int get hashCode => Object.hashAll([contractId, visibleWhen, style, text]);

  @override
  String toString() =>
      'DisplayUiNode(contractId: ${contractId}, visibleWhen: ${visibleWhen}, style: ${style}, text: ${text})';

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
    );
  }
}

final class InteractiveUiNode extends UiNode implements ZorphyValueBase {
  const InteractiveUiNode.fromTrusted({
    required this.contractId,
    this.visibleWhen,
    this.style,
    required this.enabled,
    this.enabledWhen,
  });

  @override
  final String contractId;

  @override
  final String? visibleWhen;

  @override
  final UiStyle? style;

  final bool enabled;

  final String? enabledWhen;

  static const InteractiveUiNodeLenses lenses = InteractiveUiNodeLenses();

  static const String enabledPointer = '/enabled';

  static const String enabledWhenPointer = '/enabledWhen';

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
        this.enabledWhen == other.enabledWhen;
  }

  @override
  int get hashCode =>
      Object.hashAll([contractId, visibleWhen, style, enabled, enabledWhen]);

  @override
  String toString() =>
      'InteractiveUiNode(contractId: ${contractId}, visibleWhen: ${visibleWhen}, style: ${style}, enabled: ${enabled}, enabledWhen: ${enabledWhen})';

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
        contractId.asObject,
        visibleWhen.asObject,
        style.asObject,
      ]);

  static String? _getText(DisplayUiNode root) => root.text;

  static DisplayUiNode _setText(DisplayUiNode root, String? value) =>
      root.copyWith(text: value);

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
    String? visibleWhen,
    UiStyle? style,
  }) {
    return DisplayUiNode.fromTrusted(
      text: text,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  InteractiveUiNode changeToInteractiveUiNode({
    required bool enabled,
    String? enabledWhen,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return InteractiveUiNode.fromTrusted(
      enabled: enabled,
      enabledWhen: enabledWhen,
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
    String? visibleWhen,
    UiStyle? style,
  }) {
    return InteractiveUiNode.fromTrusted(
      enabled: enabled,
      enabledWhen: enabledWhen,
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
    String? visibleWhen,
    UiStyle? style,
  }) {
    return DisplayUiNode.fromTrusted(
      text: text,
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
    String? visibleWhen,
    UiStyle? style,
  }) {
    return DisplayUiNode.fromTrusted(
      text: text,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  InteractiveUiNode changeToInteractiveUiNode({
    required bool enabled,
    String? enabledWhen,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return InteractiveUiNode.fromTrusted(
      enabled: enabled,
      enabledWhen: enabledWhen,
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
    String? visibleWhen,
    UiStyle? style,
  }) {
    return DisplayUiNode.fromTrusted(
      text: text,
      contractId: contractId,
      visibleWhen: visibleWhen ?? this.visibleWhen,
      style: style ?? this.style,
    );
  }

  InteractiveUiNode changeToInteractiveUiNode({
    required bool enabled,
    String? enabledWhen,
    String? visibleWhen,
    UiStyle? style,
  }) {
    return InteractiveUiNode.fromTrusted(
      enabled: enabled,
      enabledWhen: enabledWhen,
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
