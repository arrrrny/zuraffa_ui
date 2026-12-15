// Deterministic scenario states for a slice preview.
//
// A scenario is a real `AsyncSlice` seeded into the preview's isolated domain
// state, never a screenshot or a hand-picked widget: the visible state is
// whatever the rendered document makes of the slice. Each state also carries
// the settle bound a slow scenario needs and a hash input so two receipts can
// prove they ran the same scenario.

// The generated `AsyncSlice` factories are not const constructors, so the
// outer state cannot be const even when its fields are.
// ignore_for_file: prefer_const_constructors

import 'package:flutter/foundation.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';

import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/slice_preview/stable_digest.dart';

/// The deterministic states a slice preview can render.
enum SliceScenario {
  /// Nothing has been requested yet.
  idle,

  /// A load is in flight.
  loading,

  /// Data is present.
  ready,

  /// Data is present while a background refresh runs.
  refreshing,

  /// The load failed with no previous data.
  failed,

  /// The load failed but the last good data is still shown.
  stale,

  /// The load succeeded with an empty collection.
  empty,

  /// A load that takes longer than the preview's settle bound.
  slow,

  /// The document itself is corrupt, so the boundary must reject it.
  corruptBoundary,
}

/// The concrete state one [SliceScenario] seeds.
@immutable
final class SlicePreviewScenarioState {
  /// Creates a scenario state.
  const SlicePreviewScenarioState({
    required this.scenario,
    required this.items,
    this.settle = Duration.zero,
    this.corruptDocument = false,
  });

  /// The state for [scenario].
  factory SlicePreviewScenarioState.of(SliceScenario scenario) =>
      switch (scenario) {
        SliceScenario.idle => SlicePreviewScenarioState(
          scenario: scenario,
          items: AsyncSlice<List<String>>.idle(),
        ),
        SliceScenario.loading => SlicePreviewScenarioState(
          scenario: scenario,
          items: AsyncSlice<List<String>>.loading(),
        ),
        SliceScenario.ready => SlicePreviewScenarioState(
          scenario: scenario,
          items: AsyncSlice<List<String>>.ready(
            data: const <String>['alpha', 'beta'],
            // AsyncSlice.ready requires isRefreshing; the redirect target
            // defaults it, so avoid_redundant_argument_values misfires here.
            // ignore: avoid_redundant_argument_values
            isRefreshing: false,
          ),
        ),
        SliceScenario.refreshing => SlicePreviewScenarioState(
          scenario: scenario,
          items: AsyncSlice<List<String>>.ready(
            data: const <String>['alpha', 'beta'],
            isRefreshing: true,
          ),
        ),
        SliceScenario.failed => SlicePreviewScenarioState(
          scenario: scenario,
          items: AsyncSlice<List<String>>.failed(
            failure: AppFailure.unexpected(message: 'preview failure'),
          ),
        ),
        SliceScenario.stale => SlicePreviewScenarioState(
          scenario: scenario,
          items: AsyncSlice<List<String>>.failed(
            failure: AppFailure.unexpected(message: 'preview failure'),
            staleData: const <String>['alpha'],
          ),
        ),
        SliceScenario.empty => SlicePreviewScenarioState(
          scenario: scenario,
          items: AsyncSlice<List<String>>.ready(
            data: const <String>[],
            // AsyncSlice.ready requires isRefreshing; the redirect target
            // defaults it, so avoid_redundant_argument_values misfires here.
            // ignore: avoid_redundant_argument_values
            isRefreshing: false,
          ),
        ),
        SliceScenario.slow => SlicePreviewScenarioState(
          scenario: scenario,
          items: AsyncSlice<List<String>>.loading(),
          settle: const Duration(seconds: 2),
        ),
        SliceScenario.corruptBoundary => SlicePreviewScenarioState(
          scenario: scenario,
          items: AsyncSlice<List<String>>.ready(
            data: const <String>['alpha'],
            // AsyncSlice.ready requires isRefreshing; the redirect target
            // defaults it, so avoid_redundant_argument_values misfires here.
            // ignore: avoid_redundant_argument_values
            isRefreshing: false,
          ),
          corruptDocument: true,
        ),
      };

  /// The scenario this state was built for.
  final SliceScenario scenario;

  /// The async slice registered under the preview's domain pointer.
  final AsyncSlice<List<String>> items;

  /// How long a consumer should wait before judging the state settled.
  final Duration settle;

  /// Whether the fixture document for this scenario is intentionally
  /// malformed.
  final bool corruptDocument;

  /// The domain pointer the slice is registered under.
  static const String domainPointer = '/items';

  /// Registers this scenario's slice under [SlicePreviewScenarioState
  /// .domainPointer] on [domainState], scoped to [owner].
  void registerDomain(ZfaDomainState domainState, Object owner) {
    domainState.register(
      domainPointer,
      ZfaSignal<Object?>(owner, items),
    );
  }

  /// The stable hash input for this scenario.
  Map<String, Object?> toJson() => <String, Object?>{
    'scenario': scenario.name,
    'settleMs': settle.inMilliseconds,
    'corruptDocument': corruptDocument,
  };

  /// The digest of [toJson], used to bind a receipt to its scenario.
  String get hash => stableDigest(canonicalJson(toJson()));
}
