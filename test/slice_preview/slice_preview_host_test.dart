// ZUI-021: the real Flutter slice host.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/registry/zfa_widget_registry.dart';
import 'package:zuraffa_ui/src/slice_preview/slice_preview_host.dart';
import 'package:zuraffa_ui/src/slice_preview/slice_preview_resolver.dart';
import 'package:zuraffa_ui/src/slice_preview/slice_preview_scenario.dart';
import 'package:zuraffa_ui/src/slice_preview/slice_preview_spec.dart';

import 'slice_preview_fixture.dart';

final class _TestController
    extends ZfaController<Object, ZorphyIntentBase, Object> {
  _TestController() : _state = ZfaSignal<Object>(Object(), Object());

  final ZfaSignal<Object> _state;

  @override
  ZfaSignal<Object> get state => _state;

  @override
  Future<Result<Object?, AppFailure>> dispatch(
    ZorphyIntentBase intent,
    ZfaContext ctx,
  ) async => throw UnimplementedError();

  @override
  void dispose() {}
}

Future<void> _pumpHost(
  WidgetTester tester, {
  String route = '/checkout/confirmation',
  SliceScenario scenario = SliceScenario.ready,
  SlicePreviewSpec? spec,
  SlicePreviewAssets? assets,
}) async {
  final resolution = const SlicePreviewResolver().resolve(
    spec ?? twoRouteSpec(),
    assets ?? fixtureAssets(),
  );
  final owner = Object();
  final domainState = ZfaDomainState();
  SlicePreviewScenarioState.of(scenario).registerDomain(domainState, owner);
  final store = ZfaStore(registry: ZfaTypeRegistry());
  final registry = ZfaWidgetRegistry.defaultRegistry()
    ..registerSlot('map.view', (context, node) => const SizedBox());

  await tester.pumpWidget(
    SlicePreviewHost(
      resolution: resolution,
      route: route,
      controller: _TestController(),
      store: store,
      registry: registry,
      bindingResolver: ZfaBindingResolver(
        owner: owner,
        store: store,
        domainState: domainState,
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('renders the declared route through the real renderer', (
    tester,
  ) async {
    await _pumpHost(tester);

    expect(find.text('Checkout'), findsOneWidget);
    expect(find.text('ready'), findsOneWidget);
    expect(find.text('Submit'), findsOneWidget);
  });

  testWidgets('a route the slice did not declare renders a diagnostic card', (
    tester,
  ) async {
    await _pumpHost(tester, route: '/not/declared');

    expect(find.textContaining('not declared'), findsOneWidget);
    expect(find.text('Checkout'), findsNothing);
  });

  testWidgets('a declared route with a missing document names the real cause', (
    tester,
  ) async {
    await _pumpHost(tester, assets: const SlicePreviewAssets());

    expect(find.textContaining('missingDocument'), findsOneWidget);
    expect(find.textContaining('not declared'), findsNothing);
    expect(find.text('Checkout'), findsNothing);
  });

  testWidgets('a route with error diagnostics renders the card, not the '
      'document', (tester) async {
    await _pumpHost(
      tester,
      spec: twoRouteSpec(allowedSlots: const <String>{}),
    );

    expect(find.textContaining('unregisteredSlot'), findsOneWidget);
    expect(find.text('Checkout'), findsNothing);
  });

  for (final (scenario, expected) in <(SliceScenario, String)>[
    (SliceScenario.idle, 'loading'),
    (SliceScenario.loading, 'loading'),
    (SliceScenario.ready, 'ready'),
    (SliceScenario.refreshing, 'ready'),
    (SliceScenario.failed, 'failed'),
    (SliceScenario.stale, 'failed'),
    (SliceScenario.empty, 'ready'),
    (SliceScenario.slow, 'loading'),
  ]) {
    testWidgets('scenario ${scenario.name} renders "$expected"', (
      tester,
    ) async {
      await _pumpHost(tester, scenario: scenario);

      expect(find.text(expected), findsOneWidget);
    });
  }
}
