// ZFA: ZfaMetricDisplay's Semantics label must include the live bound value.
//
// Regression: build() wrapped the column in Semantics OUTSIDE _bound, labeling
// from node.value, so a bound metric (value == null, bound via `bind`) dropped
// the rendered value from the accessibility / X-Ray label. The Semantics
// wrapper is now built inside _bound from the resolved value.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/widgets/display/display_node_builders.dart';

/// The label of the `Semantics` node that [ZfaMetricDisplay] builds, with the
/// separator newlines the node attaches to its child text removed, so the
/// assertion starts with the exact joined label the build produces.
String _label(WidgetTester tester) => tester
    .getSemantics(
      find
          .descendant(
            of: find.byType(ZfaMetricDisplay),
            matching: find.byType(Semantics),
          )
          .first,
    )
    .label
    .replaceAll('\n', '');

Widget _harness({
  required ZfaMetricNode node,
  required ZfaBindingResolver resolver,
}) {
  return MaterialApp(
    home: Scaffold(
      body: ZfaMetricDisplay(
        node: node,
        resolverFor: (reference) => resolver,
      ),
    ),
  );
}

void main() {
  late Object owner;
  late ZfaSignal<Map<String, Object?>> params;
  late ZfaBindingResolver resolver;

  setUp(() {
    owner = Object();
    params = ZfaSignal<Map<String, Object?>>(
      owner,
      <String, Object?>{
        'score': <String, Object?>{'total': '82 / 100'},
      },
    );
    resolver = ZfaBindingResolver(
      owner: owner,
      localParams: () => params.value,
    );
  });

  testWidgets('bound metric label includes the live bound value', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _harness(
        node: const ZfaMetricNode.fromTrusted(
          contractId: 'metric.bound',
          bind: 'local:/score/total',
          label: 'Total score',
        ),
        resolver: resolver,
      ),
    );

    expect(_label(tester), startsWith('Total score, 82 / 100'));
    handle.dispose();
  });

  testWidgets('bound metric label updates reactively', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _harness(
        node: const ZfaMetricNode.fromTrusted(
          contractId: 'metric.reactive',
          bind: 'local:/score/total',
          label: 'Total score',
        ),
        resolver: resolver,
      ),
    );
    expect(_label(tester), startsWith('Total score, 82 / 100'));

    params.value = <String, Object?>{
      'score': <String, Object?>{'total': '90 / 100'},
    };
    await tester.pump();

    expect(_label(tester), startsWith('Total score, 90 / 100'));
    handle.dispose();
  });

  testWidgets('unbound metric keeps label, value and delta formatting', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _harness(
        node: const ZfaMetricNode.fromTrusted(
          contractId: 'metric.unbound',
          label: 'Total score',
          value: '50',
          delta: '+5',
        ),
        resolver: resolver,
      ),
    );

    expect(_label(tester), startsWith('Total score, 50, +5'));
    handle.dispose();
  });

  testWidgets(
    'bound metric resolving to null falls back to the display value',
    (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _harness(
          node: const ZfaMetricNode.fromTrusted(
            contractId: 'metric.null',
            bind: 'local:/score/total',
            label: 'Total score',
            value: '—',
          ),
          resolver: resolver,
        ),
      );

      params.value = <String, Object?>{
        'score': <String, Object?>{'total': null},
      };
      await tester.pump();

      expect(_label(tester), startsWith('Total score, —'));
      handle.dispose();
    },
  );
}
