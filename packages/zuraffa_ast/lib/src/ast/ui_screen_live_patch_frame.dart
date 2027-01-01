// A live-protocol frame over a Zorphy document patch (#167).
//
// The frame is AST/wire-level, not a renderer concern: it wraps a
// `UiScreenDocumentPatch` with the revision and protocol version a receiver
// needs to order it, and it is itself a ZorphyPatch so it travels over an
// ordinary patch stream. The live renderer consumes it; a consumer that only
// builds or validates documents can use it without pulling in the widget
// layer.
import 'package:zorphy_annotation/zorphy_annotation.dart';

import 'package:zuraffa_ast/src/ast/ui_screen_document.dart';

/// A [UiScreenDocumentPatch] plus the live-protocol metadata a receiver needs
/// to order it.
///
/// It is itself a [ZorphyPatch], so it travels over an ordinary
/// `ZfaLink<UiScreenDocument>`: the transport sees a patch, and the live
/// renderer sees the revision and protocol version the sender stamped on it.
/// A bare [UiScreenDocumentPatch] still applies; it simply carries no
/// ordering metadata, so only a revision-tagged frame can be checked for
/// gaps and duplicates.
final class UiScreenLivePatchFrame implements ZorphyPatch<UiScreenDocument> {
  /// Creates a frame carrying [patch] at sender [revision].
  const UiScreenLivePatchFrame({
    required this.revision,
    required this.patch,
    this.protocolVersion = currentProtocolVersion,
  });

  /// The live-protocol version this runtime speaks.
  static const int currentProtocolVersion = 1;

  /// The wire key carrying [protocolVersion].
  static const String protocolVersionKey = 'protocolVersion';

  /// The wire key carrying [revision].
  static const String revisionKey = 'revision';

  /// The sender's monotonic revision for [patch].
  final int revision;

  /// The live-protocol version the sender spoke.
  final int protocolVersion;

  /// The document delta.
  final UiScreenDocumentPatch patch;

  /// Decodes a wire frame into a [UiScreenLivePatchFrame] (or the bare
  /// patch when the frame carries no metadata).
  ///
  /// It is a `ZfaPatchDecoder`: a malformed payload throws, and the transport
  /// turns that into a typed error on the patch stream rather than a raw cast.
  static ZorphyPatch<UiScreenDocument> decode(Map<String, Object?> wire) {
    final decoded = UiScreenDocumentPatch.fromWire(wire);
    final patch = switch (decoded) {
      BoundaryOk<UiScreenDocumentPatch>(:final value) => value,
      BoundaryErr<UiScreenDocumentPatch>(:final violations) =>
        throw FormatException(
          'corrupt UiScreenDocument patch: '
          '${violations.first.path} expected ${violations.first.expected}, '
          'got ${violations.first.actual}',
        ),
    };
    final rawRevision = wire[revisionKey];
    final rawProtocol = wire[protocolVersionKey];
    if (rawRevision == null && rawProtocol == null) return patch;
    if (rawRevision is! int || rawProtocol is! int) {
      throw const FormatException(
        'corrupt UiScreenLivePatchFrame: revision and protocolVersion must '
        'be ints',
      );
    }
    // #480: reject a negative revision and a protocolVersion outside the
    // 1..currentProtocolVersion range this frame validates against, matching
    // UiScreenPatchFrame.fromWire's own guards, so the ordering metadata a
    // receiver relies on can never be corrupt.
    if (rawRevision < 0) {
      throw FormatException(
        'corrupt UiScreenLivePatchFrame: revision must not be negative '
        '(got $rawRevision)',
      );
    }
    if (rawProtocol < 1 ||
        rawProtocol > UiScreenLivePatchFrame.currentProtocolVersion) {
      throw FormatException(
        'corrupt UiScreenLivePatchFrame: unsupported protocolVersion '
        '$rawProtocol '
        '(expected 1..${UiScreenLivePatchFrame.currentProtocolVersion})',
      );
    }
    return UiScreenLivePatchFrame(
      revision: rawRevision,
      protocolVersion: rawProtocol,
      patch: patch,
    );
  }

  @override
  bool get isEmpty => patch.isEmpty;

  @override
  bool get isNotEmpty => !isEmpty;

  @override
  UiScreenDocument apply(UiScreenDocument target) => patch.apply(target);

  @override
  ZorphyPatch<UiScreenDocument> compose(
    covariant ZorphyPatch<UiScreenDocument> next,
  ) {
    // The generated `UiScreenDocumentPatch.compose` throws for anything that
    // is not a `UiScreenDocumentPatch`, and a frame is not one. Unwrap a frame
    // and merge its ordering metadata, so frame-over-frame composition yields
    // a frame (the later one's revision/protocol win) instead of crashing.
    if (next is UiScreenLivePatchFrame) {
      return UiScreenLivePatchFrame(
        revision: next.revision,
        protocolVersion: next.protocolVersion,
        patch: patch.compose(next.patch),
      );
    }
    return patch.compose(next);
  }

  @override
  ZorphyPatch<UiScreenDocument> invert(UiScreenDocument before) =>
      patch.invert(before);

  @override
  Map<String, Object?> toWire() => <String, Object?>{
    protocolVersionKey: protocolVersion,
    revisionKey: revision,
    ZorphyPatchWire.opsKey: patch.toWire(),
  };

  /// The frame's ordering metadata addresses no document field, so the
  /// changed paths are exactly the wrapped patch's.
  @override
  Set<String> get changedPaths => patch.changedPaths;
}
