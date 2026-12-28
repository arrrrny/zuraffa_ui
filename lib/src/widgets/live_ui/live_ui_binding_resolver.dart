// Part of `live_ui/live_ui_screen_renderer.dart`.
//
// The document-scoped binding resolver used by the X-Ray capture (issue #429,
// module 3: `live_ui_binding_resolver.dart`).
//
// A host [ZfaBindingResolver] may not own `local:` bindings (e.g. it has no
// `initialLocalParams`), so the capture keeps a document-scoped fallback alive
// and dispatches: `local:` goes to the fallback, every other scheme to the host
// resolver when one is supplied, else to the fallback. The cached resolver is
// disposed deterministically with the State / when the store changes.

part of 'live_ui_screen_renderer.dart';

/// Caches the document-scoped binding resolver the X-Ray capture resolves
/// through, and owns its deterministic disposal.
class _LiveUiBindingResolver {
  _LiveUiBindingResolver({required _LiveUiScreenRendererState state})
    : _state = state;

  final _LiveUiScreenRendererState _state;

  ZfaBindingResolver? _resolver;

  /// Ensures the document-scoped resolver exists, creating it on first use.
  ///
  /// It is cached per widget so the reactive nodes it mints do not accumulate
  /// per capture; the host resolver is passed separately at capture time.
  void ensure() {
    _resolver ??= ZfaBindingResolver(
      owner: _state,
      store: _state.widget.store,
      localParams: () =>
          _state._frame.document?.value?.initialLocalParams ??
          const <String, Object?>{},
    );
  }

  /// Resolves [reference] for an X-Ray capture: a `local:` binding goes to the
  /// document-scoped fallback ([_resolver]) and every other scheme to the host
  /// resolver when one is supplied, else to the fallback.
  ///
  /// Note: `UiRenderContext.bindingResolverFor` returns the host resolver for
  /// *all* schemes when a host exists, so it cannot serve as this dispatch —
  /// using it would keep the `local:` resolution broken (issue #429).
  ZfaBindingResolver? xrayCaptureResolverFor(String reference) {
    final host = _state.widget.resolver;
    if (host == null) return _resolver;
    return reference.startsWith('local:') ? _resolver : host;
  }

  /// Disposes the cached resolver and drops it, so a store change rebinds it.
  void dispose() {
    _resolver?.dispose();
    _resolver = null;
  }
}
