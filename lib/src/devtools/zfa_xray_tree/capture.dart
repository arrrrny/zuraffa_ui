part of '../zfa_xray_tree.dart';

/// One captured render of a [UiNode] tree.
@immutable
final class ZfaXrayTreeSnapshot {
  ZfaXrayTreeSnapshot._({
    required this.mode,
    required this.root,
    required Map<String, ZfaXrayNodeSnapshot> byContractId,
    required Map<String, _NodePosition> positions,
  }) : _byContractId = Map.unmodifiable(byContractId),
       _positions = Map.unmodifiable(positions);

  /// Captures [root] under [context].
  ///
  /// A release-mode context answers the disabled payload: no node is walked,
  /// so nothing is retained.
  factory ZfaXrayTreeSnapshot.capture(
    UiNode root, {
    ZfaXrayCaptureContext context = const ZfaXrayCaptureContext(),
  }) {
    final mode = context.mode;
    if (!mode.isEnabled) return ZfaXrayTreeSnapshot._disabled(mode);
    final captured = _captureNode(root, context);
    final index = <String, ZfaXrayNodeSnapshot>{};
    final positions = <String, _NodePosition>{};
    _index(captured, index, positions);
    return ZfaXrayTreeSnapshot._(
      mode: mode,
      root: captured,
      byContractId: index,
      positions: positions,
    );
  }

  /// An enabled snapshot with no root (a renderer showing a boundary error).
  factory ZfaXrayTreeSnapshot.empty({ZfaXrayBuildMode? mode}) =>
      ZfaXrayTreeSnapshot._(
        mode: mode ?? ZfaXrayBuildMode.current,
        root: null,
        byContractId: const <String, ZfaXrayNodeSnapshot>{},
        positions: const <String, _NodePosition>{},
      );

  /// A snapshot over an already-captured [root] subtree.
  ///
  /// This is the entry point of non-AST captures (the live element tree): the
  /// caller builds the node subtree and gets the same indexing, diffing and
  /// deterministic JSON the AST capture produces. A release-mode [mode]
  /// answers the disabled payload and retains nothing.
  factory ZfaXrayTreeSnapshot.fromRoot(
    ZfaXrayNodeSnapshot root, {
    ZfaXrayBuildMode? mode,
  }) {
    final resolved = mode ?? ZfaXrayBuildMode.current;
    if (!resolved.isEnabled) return ZfaXrayTreeSnapshot._disabled(resolved);
    final index = <String, ZfaXrayNodeSnapshot>{};
    final positions = <String, _NodePosition>{};
    _index(root, index, positions);
    return ZfaXrayTreeSnapshot._(
      mode: resolved,
      root: root,
      byContractId: index,
      positions: positions,
    );
  }

  factory ZfaXrayTreeSnapshot._disabled(ZfaXrayBuildMode mode) =>
      ZfaXrayTreeSnapshot._(
        mode: mode,
        root: null,
        byContractId: const <String, ZfaXrayNodeSnapshot>{},
        positions: const <String, _NodePosition>{},
      );

  /// The mode this snapshot was captured under.
  final ZfaXrayBuildMode mode;

  /// The captured root, or `null` when the capture was disabled or empty.
  final ZfaXrayNodeSnapshot? root;

  final Map<String, ZfaXrayNodeSnapshot> _byContractId;

  /// Every captured node's parent and sibling index, keyed like
  /// [_byContractId].
  final Map<String, _NodePosition> _positions;

  /// Whether the X-Ray surface was enabled for this capture.
  bool get isEnabled => mode.isEnabled;

  /// Whether this capture holds no node at all.
  bool get isEmpty => root == null;

  /// Every captured node keyed by contractId, in pre-order.
  ///
  /// The first occurrence of a contractId keeps its plain id; a duplicate is
  /// keyed `<contractId>#2`, `#3`, … so a repeated id is never silently lost.
  Map<String, ZfaXrayNodeSnapshot> get byContractId => _byContractId;

  /// Every captured node in pre-order.
  Iterable<ZfaXrayNodeSnapshot> get nodes => _walk(root);

  /// The deterministic JSON payload: `{"enabled": bool, "root": node?}`.
  Map<String, Object?> debugJson() => <String, Object?>{
    'enabled': isEnabled,
    'root': root?.debugJson(),
  };

  /// Deprecated alias for [debugJson], the dev.51 name of this serializer.
  ///
  /// Kept as a forwarding alias so a consumer written against 8.0.0-dev.51
  /// keeps compiling (issue #262); it will be removed in a later major.
  @Deprecated('Use debugJson() instead')
  Map<String, Object?> toJson() => debugJson();

  static Iterable<ZfaXrayNodeSnapshot> _walk(ZfaXrayNodeSnapshot? node) sync* {
    if (node == null) return;
    yield node;
    for (final child in node.children) {
      yield* _walk(child);
    }
  }

  static void _index(
    ZfaXrayNodeSnapshot node,
    Map<String, ZfaXrayNodeSnapshot> index,
    Map<String, _NodePosition> positions, {
    String? parentKey,
    int indexInParent = 0,
  }) {
    var key = node.contractId;
    var occurrence = 2;
    while (index.containsKey(key)) {
      key = '${node.contractId}#$occurrence';
      occurrence++;
    }
    index[key] = node;
    positions[key] = _NodePosition(parentKey, indexInParent);
    var childIndex = 0;
    for (final child in node.children) {
      _index(
        child,
        index,
        positions,
        parentKey: key,
        indexInParent: childIndex++,
      );
    }
  }

  static ZfaXrayNodeSnapshot _captureNode(
    UiNode node,
    ZfaXrayCaptureContext context,
  ) {
    final slot = node is SlotUiNode ? node : null;
    final resolvedText = _resolvedTextOf(node, context);
    return ZfaXrayNodeSnapshot(
      contractId: node.contractId,
      nodeType: node.runtimeType.toString(),
      semanticsLabel: _semanticsLabelOf(node),
      text: _textOf(node),
      value: _valueOf(node),
      resolvedText: resolvedText,
      visible: context.isNodeVisible(node),
      visibleWhen: node.visibleWhen,
      enabled: node is! InteractiveUiNode || node.enabled,
      slotName: slot?.slotName,
      slotParams: _canonicalMap(slot?.slotParams),
      locale: context.locale,
      textDirection: _directionName(context.textDirection),
      children: <ZfaXrayNodeSnapshot>[
        for (final child in _childrenOf(node)) _captureNode(child, context),
      ],
    );
  }
}

String _directionName(TextDirection? direction) => switch (direction) {
  TextDirection.ltr => 'ltr',
  TextDirection.rtl => 'rtl',
  null => 'unknown',
};

String? _semanticsLabelOf(UiNode node) => switch (node) {
  ZfaTextNode() => node.text ?? node.template,
  ZfaBadgeNode() => node.text,
  ZfaImageNode() => node.alt,
  ZfaIconNode() => node.alt,
  ZfaProgressNode() => node.alt,
  InteractiveUiNode() => node.label,
  _ => null,
};

String? _textOf(UiNode node) => switch (node) {
  ZfaTextNode() => node.text,
  ZfaBadgeNode() => node.text,
  ZfaIconNode() => node.text,
  _ => null,
};

Object? _valueOf(UiNode node) => switch (node) {
  ZfaTextNode() => node.template,
  InteractiveUiNode() => node.bind,
  ZfaPriceTagNode() => node.price,
  ZfaProgressNode() => node.value,
  _ => null,
};

/// The node's primary binding URI, when it has one (issue #1242).
///
/// Display and interactive nodes carry a reactive `bind` for their primary
/// value; a node without one yields `null`, so unbound nodes are untouched.
String? _bindOf(UiNode node) => switch (node) {
  DisplayUiNode() => node.bind,
  InteractiveUiNode() => node.bind,
  _ => null,
};

/// The text a bound node resolves to under [context], or `null` when the
/// node is unbound, no resolver applies, or the binding is broken.
///
/// The per-binding resolver is `context.resolverFor?.call(bind)` when supplied,
/// else `context.resolver` (issue #429: the renderer routes `local:` to the
/// document-scoped fallback and other schemes to a host resolver through
/// [ZfaXrayCaptureContext.resolverFor]). The bound signal is disposed in a
/// `finally` so repeated captures never leak a `ZfaBoundSignal`/watch onto the
/// store/resolver.
///
/// A broken binding yields `null` so the capture falls back to the static
/// `text`/`value` rather than surfacing a diagnostic as if it were text.
String? _resolvedTextOf(UiNode node, ZfaXrayCaptureContext context) {
  final bind = _bindOf(node);
  if (bind == null) return null;
  final resolver = context.resolverFor?.call(bind) ?? context.resolver;
  if (resolver == null) return null;
  final bound = resolver.bind(bind);
  try {
    if (bound.diagnostic != null) return null;
    final value = bound.value;
    if (value == null) return null;
    return value is String ? value : '$value';
  } finally {
    bound.dispose();
  }
}

Iterable<UiNode> _childrenOf(UiNode node) sync* {
  switch (node) {
    case final LayoutUiNode layout:
      yield* layout.children;
      if (layout is ZfaResponsiveScaffoldNode) {
        for (final slot in <UiNode?>[
          layout.appBar,
          layout.body,
          layout.bottomBar,
          layout.drawer,
          layout.rail,
        ]) {
          if (slot != null) yield slot;
        }
      }
    case final CollectionUiNode collection:
      yield* collection.items;
      final template = collection.itemTemplate;
      if (template != null) yield template;
    case final AsyncBoundaryUiNode asyncBoundary:
      for (final slot in <UiNode?>[
        asyncBoundary.loadingNode,
        asyncBoundary.errorNode,
        asyncBoundary.contentNode,
      ]) {
        if (slot != null) yield slot;
      }
    case DisplayUiNode() || InteractiveUiNode() || SlotUiNode():
      break;
  }
}

Map<String, Object?>? _canonicalMap(Map<String, Object?>? value) {
  if (value == null) return null;
  final entries = value.entries.toList()
    ..sort((a, b) => a.key.compareTo(b.key));
  return Map<String, Object?>.unmodifiable(<String, Object?>{
    for (final entry in entries) entry.key: _canonicalValue(entry.value),
  });
}

Object? _canonicalValue(Object? value) {
  if (value is Map) {
    final entries = value.entries.toList()
      ..sort((a, b) => '${a.key}'.compareTo('${b.key}'));
    return <String, Object?>{
      for (final entry in entries) '${entry.key}': _canonicalValue(entry.value),
    };
  }
  if (value is List) {
    return <Object?>[for (final item in value) _canonicalValue(item)];
  }
  if (value == null || value is num || value is bool || value is String) {
    return value;
  }
  // Slot params are wire JSON. A non-JSON value has no deterministic
  // serialization (a default toString() can carry identity), and stringifying
  // it also collapses distinct objects that print the same; record an
  // explicit marker so the payload stays deterministic by construction.
  return '<unsupported:${value.runtimeType}>';
}
