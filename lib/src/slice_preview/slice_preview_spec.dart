// The public slice-preview adapter input (ZUI-021).
//
// A `SlicePreviewSpec` is the UI-side half of a composed v8 feature slice: the
// routes the slice declares, the serialized documents behind them, and the
// scenario the preview should render. It is deliberately plain data with no
// global lookup: the host that `zfa slice run` builds supplies the store,
// controller, registry and dispatcher, so a preview never reads GetIt and
// never reaches into Zuraffa private files.
//
// Routes reference documents by path and the assets map holds their bytes,
// mirroring a manifest: resolution runs before launch, so a missing file is a
// structured diagnostic, never a blank screen.

import 'package:flutter/foundation.dart';

import 'package:zuraffa_ui/src/slice_preview/slice_preview_scenario.dart';

/// One declared route and the document/schema references behind it.
@immutable
final class SlicePreviewRoute {
  /// Creates a route.
  const SlicePreviewRoute({
    required this.path,
    required this.documentPath,
    this.schemaPath,
  });

  /// The route path, e.g. `/checkout/confirmation`.
  final String path;

  /// The asset path of the versioned `UiScreenDocument` wire JSON.
  final String documentPath;

  /// The asset path of the document schema, when the slice declares one.
  final String? schemaPath;
}

/// The serialized assets a spec's routes reference.
@immutable
final class SlicePreviewAssets {
  /// Creates an assets bundle.
  const SlicePreviewAssets({
    this.documents = const <String, Map<String, Object?>>{},
    this.schemas = const <String, Map<String, Object?>>{},
  });

  /// Document wire JSON by asset path.
  final Map<String, Map<String, Object?>> documents;

  /// Schema JSON by asset path.
  final Map<String, Map<String, Object?>> schemas;
}

/// Everything a slice preview needs to resolve and render.
@immutable
final class SlicePreviewSpec {
  /// Creates a spec.
  const SlicePreviewSpec({
    required this.sliceId,
    required this.initialRoute,
    required this.routes,
    this.scenario = SliceScenario.ready,
    this.allowedSlots = const <String>{},
    this.sourceIdentity,
    this.candidateId,
  });

  /// The composed slice's id, e.g. `checkout`.
  final String sliceId;

  /// The route `zfa slice run` opens first.
  final String initialRoute;

  /// The routes the slice declares, in declaration order.
  final List<SlicePreviewRoute> routes;

  /// The scenario the preview renders.
  final SliceScenario scenario;

  /// The native slots this slice's manifest explicitly allowlists.
  ///
  /// A slot document that names anything outside this set is diagnosed as an
  /// unregistered slot; JSON can never select a widget on its own.
  final Set<String> allowedSlots;

  /// The source commit or candidate identity the evidence is bound to.
  final String? sourceIdentity;

  /// The agent candidate id the evidence is bound to.
  final String? candidateId;

  /// The declared route for [path], or `null`.
  SlicePreviewRoute? routeFor(String path) {
    for (final route in routes) {
      if (route.path == path) return route;
    }
    return null;
  }
}
