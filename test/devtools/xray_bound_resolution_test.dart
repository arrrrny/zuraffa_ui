// Issue #1242: the xray tree/query must resolve a bound metric node's text
// (e.g. `local:/score/total` -> "82 / 100") when a resolver is supplied, so
// `ui.query` / `ZfaE2eDriver.readText` does not return the empty static text.
//
// The renderer passes its binding resolver into the capture; a capture without
// one stays static (the pre-fix behaviour). Both halves are asserted here so
// the resolution is neither dropped nor unconditional.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_tree.dart';

ZfaXrayTreeSnapshot _capture(UiNode root, {ZfaBindingResolver? resolver}) =>
    ZfaXrayTreeSnapshot.capture(
      root,
      context: ZfaXrayCaptureContext(locale: 'en', resolver: resolver),
    );

ZfaBindingResolver _resolverWith(
  Map<String, Object?> localParams,
) => ZfaBindingResolver(
  owner: #xrayBoundTest,
  localParams: () => localParams,
);

void main() {
  test('a bound metric resolves its text when a resolver is supplied', () {
    final root = ZfaColumnNode.fromTrusted(
      contractId: 'root',
      children: [
        ZfaMetricNode.fromTrusted(
          contractId: 'total',
          label: 'Total score',
          bind: 'local:/score/total',
        ),
      ],
    );

    // Without a resolver the capture stays static: the bound metric carries
    // no static text, so resolvedText is null (the pre-fix behaviour that
    // made `ui.query` return "").
    expect(_capture(root).byContractId['total']!.resolvedText, isNull);

    // With the renderer's resolver (wired to the document's local params), the
    // metric resolves to the value the widget backend renders.
    final snapshot = _capture(
      root,
      resolver: _resolverWith(<String, Object?>{
        'score': <String, Object?>{'total': '82 / 100'},
      }),
    );
    expect(snapshot.byContractId['total']!.resolvedText, '82 / 100');
  });

  test('an unbound node keeps its static text and no resolvedText', () {
    final root = ZfaColumnNode.fromTrusted(
      contractId: 'root',
      children: [
        ZfaTextNode.fromTrusted(contractId: 'title', text: 'Hello'),
      ],
    );
    final snapshot = _capture(
      root,
      resolver: _resolverWith(const <String, Object?>{}),
    );
    final node = snapshot.byContractId['title']!;
    expect(node.text, 'Hello');
    expect(node.resolvedText, isNull);
  });
}
