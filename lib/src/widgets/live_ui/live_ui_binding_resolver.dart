// Part of `live_ui/live_ui_screen_renderer.dart`.
//
// The document-scoped binding resolver used by the X-Ray capture (module 3:
// `live_ui_binding_resolver.dart`).
//
// A host [ZfaBindingResolver] owns `local:` bindings only when it carries its
// own `localParams` ([ZfaBindingResolver.hasLocalParams]); otherwise the
// capture dispatches `local:` to the document-scoped fallback ([_resolver])
// and every other scheme to the host resolver when one is supplied, else to
// the fallback. The cached resolver is disposed deterministically with the
// State / when the store changes.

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
  /// host resolver when it owns `local:` (it has `localParams`), else to the
  /// document-scoped fallback ([_resolver]); every other scheme goes to the
  /// host resolver when one is supplied, else to the fallback. The `local:`
  /// classification delegates to the shared `ZfaBindingResolver
  /// .isLocalBindingReference` (the same `ZfaBindingUri.parse` as
  /// `UiRenderContext.bindingResolverFor`), so whitespace or a malformed
  /// `local:` URI is classified consistently on both paths.
  ZfaBindingResolver? xrayCaptureResolverFor(String reference) {
    final host = _state.widget.resolver;
    if (host == null) return _resolver;
    if (ZfaBindingResolver.isLocalBindingReference(reference)) {
      return host.hasLocalParams ? host : _resolver;
    }
    return host;
  }

  /// Disposes the cached resolver and drops it, so a store change rebinds it.
  void dispose() {
    _resolver?.dispose();
    _resolver = null;
  }
}
