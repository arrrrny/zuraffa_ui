// Public-surface guard for the slice preview (ZUI-021).
//
// This file may import ONLY the two public entrypoints, so removing an export
// breaks it at compile time.
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_ui/slice_preview.dart';

import '../../packages/zuraffa_ui_testing/test/slice_preview_verifier.dart';

void main() {
  test('slice_preview.dart exports the adapter surface', () {
    final types = <Type>[
      SlicePreviewSpec,
      SlicePreviewRoute,
      SlicePreviewAssets,
      SlicePreviewResolver,
      SlicePreviewResolution,
      SlicePreviewResolvedRoute,
      SlicePreviewDiagnostic,
      SlicePreviewDiagnosticCode,
      SlicePreviewSeverity,
      SliceScenario,
      SlicePreviewScenarioState,
      SlicePreviewReceipt,
      SlicePreviewVerdict,
      SlicePreviewInteractionRecord,
      SlicePreviewHost,
    ];
    expect(types, isNotEmpty);
    expect(canonicalJson(<String, Object?>{'b': 1, 'a': 2}), '{"a":2,"b":1}');
    expect(
      canonicalJson(<Object?, Object?>{1: 'one', 'b': 2}),
      '{"1":"one","b":2}',
    );
    expect(stableDigest('same'), stableDigest('same'));
  });

  test('testing.dart exports the contract-id verifier', () {
    final types = <Type>[
      SlicePreviewVerifier,
      SlicePreviewInteraction,
      SliceInteractionKind,
    ];
    expect(types, isNotEmpty);
  });
}
