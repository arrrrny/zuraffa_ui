part of '../zfa_contract_inspector_overlay.dart';

// Private implementation of the contract inspector, extracted from the
// library root by #313 so no hand-written file exceeds the 600-LOC
// ceiling. Holds the payload text/redaction helpers the inspection
// reads through, the overlay's state machine, and the pre-order tree
// walk. None of it is public API: the root declares the public surface
// and this part keeps the implementation cohesive.

/// Key fragments that mark a payload field as a secret.
///
/// Matching is on the normalized key (lowercase, alphanumerics only), so
/// `api_key`, `apiKey` and `API-KEY` all match. Over-redaction is deliberate:
/// a hidden value costs a developer one opt-in flag, a leaked one costs a
/// credential.
const List<String> _sensitiveFragments = <String>[
  'password',
  'passwd',
  'secret',
  'token',
  'apikey',
  'authorization',
  'credential',
  'cookie',
  'session',
  'privatekey',
  'bearer',
];

/// Whether [key] names a secret payload field.
bool _isSensitiveKey(String key) {
  final normalized = key.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');
  return _sensitiveFragments.any(normalized.contains);
}

/// The runtime type name of [value], `Null` included.
String _typeName(Object? value) =>
    value == null ? 'Null' : value.runtimeType.toString();

/// A stable, non-cryptographic digest of [value]'s canonical text.
///
/// FNV-1a is all the inspector needs: two values that render the same metadata
/// line should digest the same, and the digest must never be reversible into
/// the payload it summarizes.
String _digestOf(Object? value) {
  var hash = 0x811c9dc5;
  for (final unit in _canonicalText(value).codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return 'fnv1a32:${hash.toRadixString(16).padLeft(8, '0')}';
}

/// [value] as JSON when it is encodable, else a type-qualified `toString`.
String _canonicalText(Object? value) {
  try {
    return jsonEncode(value);
    // jsonEncode reports any non-encodable value (cycles included) as a
    // JsonUnsupportedObjectError, an Error subclass by design; the fallback
    // is the whole point of this helper, not an error being swallowed.
    // A non-encodable object must degrade to a debug string instead of
    // crashing the inspector; JsonUnsupportedObjectError is an Error.
  } catch (error) {
    if (error is! JsonUnsupportedObjectError) rethrow;
    return '${value.runtimeType}:$value';
  }
}

/// [value] with every secret-named field redacted.
///
/// Without [expose] every leaf is replaced by its type name; with it, leaves
/// survive unchanged except under a secret key.
///
/// [ancestors] holds the containers on the current path, so a cyclic payload
/// is cut at the first back-edge instead of overflowing the stack. Only
/// ancestors are tracked (not every visited container): a shared, acyclic
/// sub-payload still renders in full at each of its positions.
Object? _redacted(
  Object? value, {
  required bool expose,
  Set<Object>? ancestors,
}) {
  if (value is Map) {
    final seen = ancestors ?? Set<Object>.identity();
    if (!seen.add(value)) return '[cyclic]';
    try {
      final out = <String, Object?>{};
      for (final entry in value.entries) {
        final key = '${entry.key}';
        out[key] = _isSensitiveKey(key)
            ? '[redacted]'
            : _redacted(entry.value, expose: expose, ancestors: seen);
      }
      return out;
    } finally {
      seen.remove(value);
    }
  }
  if (value is List) {
    final seen = ancestors ?? Set<Object>.identity();
    if (!seen.add(value)) return '[cyclic]';
    try {
      return <Object?>[
        for (final item in value)
          _redacted(item, expose: expose, ancestors: seen),
      ];
    } finally {
      seen.remove(value);
    }
  }
  return expose ? value : _typeName(value);
}

final class _ZfaContractInspectorOverlayState
    extends State<ZfaContractInspectorOverlay> {
  bool _inspect = true;
  ZfaContractInspection? _selected;

  /// The X-Ray probe this overlay installs while mounted, in debug/profile
  /// builds only. Release builds const-fold the branch away.
  ZfaXrayProbe? _xrayProbe;

  String _xrayLocale = 'und';
  TextDirection? _xrayTextDirection;

  @override
  void initState() {
    super.initState();
    if (!kReleaseMode) {
      _xrayProbe = ZfaXrayProbe(
        surface: ZfaXraySurface.overlay,
        capture: _captureXrayTree,
        actions: ZfaXrayElementActionHandler(() => context as Element),
      );
      ZfaXraySeam.install(_xrayProbe!);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!kReleaseMode) {
      _xrayLocale =
          Localizations.maybeLocaleOf(context)?.toLanguageTag() ?? 'und';
      _xrayTextDirection = Directionality.maybeOf(context);
    }
  }

  /// Captures the mounted element tree for the X-Ray seam.
  ///
  /// The overlay has no render context of its own, so a node with a
  /// `visibleWhen` expression is evaluated by the seam's best available
  /// evaluator (the live render context of the renderer mounted around the
  /// same tree); without one the expression is recorded with the static
  /// fallback visibility.
  ZfaXrayTreeSnapshot _captureXrayTree() {
    if (!mounted) return ZfaXrayTreeSnapshot.empty();
    return ZfaXrayElementCapture.capture(
      context as Element,
      context: ZfaXrayCaptureContext(
        locale: _xrayLocale,
        textDirection: _xrayTextDirection,
        isVisible: ZfaXraySeam.visibilityEvaluator,
      ),
    );
  }

  @override
  void dispose() {
    final probe = _xrayProbe;
    if (probe != null) {
      ZfaXraySeam.uninstall(probe);
      _xrayProbe = null;
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var result = widget.child;
    assert(() {
      if (!kDebugMode || !widget.enabled) return true;
      result = _debugBuild();
      return true;
    }());
    return result;
  }

  Widget _debugBuild() {
    final nodes = _walk(widget.root).toList(growable: false);
    final selected = _selected;
    return Stack(
      children: <Widget>[
        widget.child,
        Positioned(
          top: 0,
          left: 0,
          bottom: 0,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _toggleButton(),
                if (_inspect)
                  for (final node in nodes) _badge(node),
              ],
            ),
          ),
        ),
        if (_inspect && selected != null)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _detailsPanel(selected),
          ),
      ],
    );
  }

  Widget _toggleButton() => GestureDetector(
    key: ZfaContractInspectorOverlay.toggleKey,
    onTap: () => setState(() => _inspect = !_inspect),
    child: _chip(
      _inspect ? 'INSPECT OFF' : 'INSPECT ON',
      background: const Color(0xFF1E88E5),
    ),
  );

  Widget _badge(UiNode node) => GestureDetector(
    key: ValueKey<String>('zfa-inspector-badge-${node.contractId}'),
    onTap: () => setState(() {
      _selected = ZfaContractInspection.inspect(
        node,
        uiState: widget.uiState,
        resolver: widget.resolver,
        includePayloads: widget.includePayloads,
      );
    }),
    child: _chip(node.contractId, background: const Color(0xCCFFFFFF)),
  );

  Widget _chip(String label, {required Color background}) => Container(
    margin: const EdgeInsets.only(bottom: 2),
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    color: background,
    child: Text(
      label,
      style: const TextStyle(
        color: Color(0xFF000000),
        fontSize: 11,
        decoration: TextDecoration.none,
      ),
    ),
  );

  Widget _detailsPanel(ZfaContractInspection inspection) => Container(
    key: ZfaContractInspectorOverlay.detailsKey,
    color: const Color(0xF0000000),
    padding: const EdgeInsets.all(8),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (final line in inspection.describe())
          Text(
            line,
            style: const TextStyle(
              color: Color(0xFFFFFFFF),
              fontSize: 11,
              decoration: TextDecoration.none,
            ),
          ),
      ],
    ),
  );
}

/// Every node of [root] in pre-order.
///
/// The walk switches over the sealed branches and reads typed getters: no
/// reflection and no runtime property map ever touches a node.
Iterable<UiNode> _walk(UiNode root) sync* {
  yield root;
  switch (root) {
    case final LayoutUiNode layout:
      for (final child in layout.children) {
        yield* _walk(child);
      }
      if (layout is ZfaResponsiveScaffoldNode) {
        for (final slot in <UiNode?>[
          layout.appBar,
          layout.body,
          layout.bottomBar,
          layout.drawer,
          layout.rail,
        ]) {
          if (slot != null) yield* _walk(slot);
        }
      }
    case final CollectionUiNode collection:
      for (final item in collection.items) {
        yield* _walk(item);
      }
      final template = collection.itemTemplate;
      if (template != null) yield* _walk(template);
    case final AsyncBoundaryUiNode asyncBoundary:
      for (final slot in <UiNode?>[
        asyncBoundary.loadingNode,
        asyncBoundary.errorNode,
        asyncBoundary.contentNode,
      ]) {
        if (slot != null) yield* _walk(slot);
      }
    case DisplayUiNode() || InteractiveUiNode() || SlotUiNode():
      break;
  }
}
