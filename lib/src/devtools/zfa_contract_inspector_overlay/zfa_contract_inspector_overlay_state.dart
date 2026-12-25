part of '../zfa_contract_inspector_overlay.dart';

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
