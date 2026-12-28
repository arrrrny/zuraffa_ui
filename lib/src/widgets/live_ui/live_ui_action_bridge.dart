// Part of `live_ui/live_ui_screen_renderer.dart`.
//
// The X-Ray capture/action-handler wiring for the live surface (issue #432,
// module 4: `live_ui_action_bridge.dart`).
//
// Installs the debug/profile [ZfaXrayProbe] while mounted, captures the mounted
// element tree — resolving bound nodes to their displayed text through the
// document-scoped binding resolver (issue #429) — and answers action-handler
// taps. Released in [dispose] / on store change. The frame/stream protocol
// lives alongside in `live_ui_node_builders.dart`; this file owns only the
// element-capture and action-handler surface.

part of 'live_ui_screen_renderer.dart';

/// The X-Ray capture and action-handler bridge for the live surface.
class _LiveUiXrayBridge {
  _LiveUiXrayBridge({required _LiveUiScreenRendererState state})
    : _state = state;

  final _LiveUiScreenRendererState _state;

  ZfaXrayProbe? _probe;
  String _xrayLocale = 'und';
  TextDirection? _xrayTextDirection;

  void installProbe() {
    _probe = ZfaXrayProbe(
      surface: ZfaXraySurface.renderer,
      capture: _captureXrayTree,
      actions: ZfaXrayElementActionHandler(() => _state.context as Element),
      isVisible: _isNodeVisible,
    );
    ZfaXraySeam.install(_probe!);
  }

  void uninstallProbe() {
    final probe = _probe;
    if (probe != null) {
      ZfaXraySeam.uninstall(probe);
      _probe = null;
    }
  }

  void updateLocales() {
    if (!kReleaseMode) {
      _xrayLocale =
          Localizations.maybeLocaleOf(_state.context)?.toLanguageTag() ?? 'und';
      _xrayTextDirection = Directionality.maybeOf(_state.context);
    }
  }

  /// Whether [node] renders, as this renderer's last frame evaluated it.
  ///
  /// The probe contributes this to the seam so a `visibleWhen` node is
  /// reported exactly as the frame evaluated it; before the first build the
  /// static fallback (a node without an expression is visible) answers.
  bool _isNodeVisible(UiNode node) {
    final context = _state._context;
    if (context != null) return context.isNodeVisible(node);
    return node.visibleWhen == null || node.visibleWhen!.isEmpty;
  }

  /// Captures the mounted element tree for the X-Ray seam.
  ///
  /// The element walk replaces the static AST walk: it sees every rendered
  /// row with its resolved values, native slot subtrees and overlay entries,
  /// and reads `visibleWhen` through the live render context when one exists.
  /// Bound nodes report their displayed text (`resolvedText`) from the rendered
  /// `Text` descendants, so #1242 keeps holding through the element capture.
  ZfaXrayTreeSnapshot _captureXrayTree() {
    if (!_state.mounted) return ZfaXrayTreeSnapshot.empty();
    final document = _state._frame.document?.value;
    if (document == null) return ZfaXrayTreeSnapshot.empty();
    // Issue #1242/#429: resolve bound nodes (e.g. a metric bound to
    // `local:/score/total`) to their displayed text, mirroring the render
    // context's binding resolver, so the xray tree/query shows the resolved
    // value instead of the empty static text. The resolver is cached per
    // widget (see [_LiveUiBindingResolver]) so the reactive nodes it mints do
    // not accumulate per capture. Unlike before, the document-scoped fallback
    // resolver is kept alive even when a host resolver is supplied, so
    // `local:` bindings — which the host may not own (e.g. it has no
    // `initialLocalParams`) — still resolve during capture. Non-local schemes
    // go to the host resolver when one is supplied, else to the fallback; a
    // snapshot with no store stays static, exactly as before.
    _state._resolver.ensure();
    return ZfaXrayElementCapture.capture(
      _state.context as Element,
      context: ZfaXrayCaptureContext(
        locale: _xrayLocale,
        textDirection: _xrayTextDirection,
        isVisible: _isNodeVisible,
        resolver: _state.widget.resolver,
        resolverFor: _state._resolver.xrayCaptureResolverFor,
      ),
    );
  }
}
