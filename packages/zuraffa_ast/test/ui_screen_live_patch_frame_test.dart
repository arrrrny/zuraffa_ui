// Issue #507 — UiScreenLivePatchFrame.decode fails to reject a negative
// revision, so a wire frame with rawRevision < 0 is accepted and applied.
//
// Regression test (bug mode, §2b): RED on the unfixed tree (decode accepts the
// negative revision), GREEN after the fix (decode throws FormatException).
import 'package:test/test.dart';
import 'package:zuraffa_ast/zuraffa_ast.dart';

void main() {
  test('decode rejects a negative revision', () {
    // An empty patch keeps the fixture minimal; the defect under test is the
    // revision validation in decode, not the patch payload.
    final wire = UiScreenLivePatchFrame(
      revision: 7,
      patch: UiScreenDocumentPatch(),
    ).toWire();
    expect(
      () => UiScreenLivePatchFrame.decode(<String, Object?>{
        ...wire,
        'revision': -5,
      }),
      throwsFormatException,
      reason: 'a negative wire revision must be rejected as corrupt',
    );
  });

  test('decode round-trips a positive revision (control)', () {
    final frame = UiScreenLivePatchFrame(
      revision: 7,
      patch: UiScreenDocumentPatch(),
    );
    final decoded = UiScreenLivePatchFrame.decode(frame.toWire());
    expect(decoded, isA<UiScreenLivePatchFrame>());
    expect((decoded as UiScreenLivePatchFrame).revision, 7);
    expect(decoded.patch.toWire(), frame.patch.toWire());
  });
}
