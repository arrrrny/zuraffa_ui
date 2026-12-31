// #480: UiScreenLivePatchFrame.decode must reject a negative revision and a
// protocolVersion outside 1..currentProtocolVersion, matching the validation
// UiScreenPatchFrame.fromWire already applies to its own frame.
//
// These tests fail on the unfixed tree (the decode constructs the frame with
// negative/out-of-range metadata and never throws) and pass after the fix.
//
// #507: a wire frame with rawRevision < 0 must be rejected; regression test
// (bug mode, §2b) — RED on the unfixed tree, GREEN after the fix.
import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart'; // PatchValue
import 'package:zuraffa_ast/zuraffa_ast.dart';

/// A valid live frame carrying a genuine patch (a root replacement), built
/// through the same public API the package example uses; only the ordering
/// metadata is tampered with, through the real `toWire`/`decode` boundary.
UiScreenLivePatchFrame makeFrame({
  required int revision,
  required int protocolVersion,
}) => UiScreenLivePatchFrame(
  revision: revision,
  protocolVersion: protocolVersion,
  patch: UiScreenDocumentPatch(
    root: const PatchValue.set(
      ZfaTextNode.fromTrusted(contractId: 'live.node', text: 'x'),
    ),
  ),
);

void main() {
  group('UiScreenLivePatchFrame.decode metadata validation (#480/#507)', () {
    test('decode rejects negative revision', () {
      final live = makeFrame(
        revision: -1,
        protocolVersion: UiScreenLivePatchFrame.currentProtocolVersion,
      );
      expect(
        () => UiScreenLivePatchFrame.decode(live.toWire()),
        throwsA(isA<FormatException>()),
      );
    });

    test('decode rejects protocolVersion 0', () {
      final live = makeFrame(revision: 1, protocolVersion: 0);
      expect(
        () => UiScreenLivePatchFrame.decode(live.toWire()),
        throwsA(isA<FormatException>()),
      );
    });

    test('decode rejects negative protocolVersion', () {
      final live = makeFrame(revision: 1, protocolVersion: -1);
      expect(
        () => UiScreenLivePatchFrame.decode(live.toWire()),
        throwsA(isA<FormatException>()),
      );
    });

    test('decode rejects protocolVersion above the current version', () {
      final live = makeFrame(
        revision: 1,
        protocolVersion: UiScreenLivePatchFrame.currentProtocolVersion + 1,
      );
      expect(
        () => UiScreenLivePatchFrame.decode(live.toWire()),
        throwsA(isA<FormatException>()),
      );
    });

    test(
      'negative control: revision 0 with the current protocol decodes cleanly',
      () {
        final live = makeFrame(
          revision: 0,
          protocolVersion: UiScreenLivePatchFrame.currentProtocolVersion,
        );
        final decoded = UiScreenLivePatchFrame.decode(live.toWire());
        expect(decoded, isA<UiScreenLivePatchFrame>());
        final frame = decoded as UiScreenLivePatchFrame;
        expect(frame.revision, 0);
        expect(
          frame.protocolVersion,
          UiScreenLivePatchFrame.currentProtocolVersion,
        );
      },
    );

    test('decode rejects a negative revision injected into the wire', () {
      final wire = UiScreenLivePatchFrame(
        revision: 7,
        patch: UiScreenDocumentPatch(),
      ).toWire();
      expect(
        () => UiScreenLivePatchFrame.decode(<String, Object?>{
          ...wire,
          'revision': -5,
        }),
        throwsA(isA<FormatException>()),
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
  });
}
