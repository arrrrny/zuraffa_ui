// ZUI-021: deterministic scenario states.
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/slice_preview/slice_preview_scenario.dart';

void main() {
  test('every scenario seeds a distinct hash-bound state', () {
    final hashes = <String>{};
    for (final scenario in SliceScenario.values) {
      final state = SlicePreviewScenarioState.of(scenario);
      expect(state.scenario, scenario);
      expect(hashes.add(state.hash), isTrue, reason: '${scenario.name} reused');
    }
  });

  test('the async states correspond to the named scenario', () {
    expect(
      SlicePreviewScenarioState.of(SliceScenario.idle).items,
      isA<AsyncSliceIdle<List<String>>>(),
    );
    expect(
      SlicePreviewScenarioState.of(SliceScenario.loading).items,
      isA<AsyncSliceLoading<List<String>>>(),
    );
    final ready =
        SlicePreviewScenarioState.of(SliceScenario.ready).items
            as AsyncSliceReady<List<String>>;
    expect(ready.isRefreshing, isFalse);
    expect(ready.data, <String>['alpha', 'beta']);
    final refreshing =
        SlicePreviewScenarioState.of(SliceScenario.refreshing).items
            as AsyncSliceReady<List<String>>;
    expect(refreshing.isRefreshing, isTrue);
    expect(
      SlicePreviewScenarioState.of(SliceScenario.empty).items,
      isA<AsyncSliceReady<List<String>>>(),
    );
    expect(
      SlicePreviewScenarioState.of(SliceScenario.failed).items,
      isA<AsyncSliceFailed<List<String>>>(),
    );
    final stale =
        SlicePreviewScenarioState.of(SliceScenario.stale).items
            as AsyncSliceFailed<List<String>>;
    expect(stale.staleData, <String>['alpha']);
    expect(
      SlicePreviewScenarioState.of(SliceScenario.slow).settle,
      const Duration(seconds: 2),
    );
    expect(
      SlicePreviewScenarioState.of(
        SliceScenario.corruptBoundary,
      ).corruptDocument,
      isTrue,
    );
  });

  test('a scenario registers its slice on an isolated domain state', () {
    final owner = Object();
    final domainState = ZfaDomainState();

    SlicePreviewScenarioState.of(
      SliceScenario.stale,
    ).registerDomain(domainState, owner);

    expect(domainState.pointers, <String>['/items']);
    expect(
      domainState.select('/items')!.value,
      isA<AsyncSliceFailed<List<String>>>(),
    );
  });
}
