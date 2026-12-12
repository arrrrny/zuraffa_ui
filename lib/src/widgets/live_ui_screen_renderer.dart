// ZUI-014: live incremental SDUI / AI UI morphing.
//
// A screen lives in the reactive store as one `UiScreenDocument`; patches
// arriving over a `ZfaLink` are validated (protocol version, revision gaps,
// duplicates, contract-id uniqueness) and applied through the store, and the
// widget tree reconciles only the changed branches because every node is keyed
// by its stable contract id.
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';

import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/binding/zfa_ui_state_binder.dart';
import 'package:zuraffa_ui/src/boundary/ui_screen_boundary_parser.dart';
import 'package:zuraffa_ui/src/dispatch/ui_action_dispatcher.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';
import 'package:zuraffa_ui/src/registry/zfa_widget_registry.dart';

/// Why a live-UI frame was not applied.
///
/// Every rejected frame leaves the currently rendered screen untouched; the
/// kind only explains the rejection to a host that wants to log or surface it.
enum UiScreenLiveIssueKind {
  /// A frame carried no current document to patch.
  missingDocument,

  /// The frame's protocol version is not the one this runtime speaks.
  incompatibleProtocol,

  /// The frame's revision was already applied.
  duplicatePatch,

  /// The frame skipped revisions the receiver never saw.
  revisionGap,

  /// The transport delivered a frame that could not be decoded.
  corruptFrame,

  /// The patched document failed the boundary (duplicate contract id, …).
  invalidDocument,

  /// The link's patch stream is already listened to (it is single-listen).
  linkInUse,
}

/// One rejected live-UI frame, as reported to [LiveUiScreenRenderer.onIssue].
@immutable
final class UiScreenLiveIssue {
  /// Creates an issue of [kind] with a human-readable [message].
  const UiScreenLiveIssue({required this.kind, required this.message});

  /// The rejection class.
  final UiScreenLiveIssueKind kind;

  /// A one-line explanation, including the offending path when known.
  final String message;

  @override
  String toString() => 'UiScreenLiveIssue(${kind.name}): $message';
}

/// A [UiScreenDocumentPatch] plus the live-protocol metadata a receiver needs
/// to order it.
///
/// It is itself a [ZorphyPatch], so it travels over an ordinary
/// `ZfaLink<UiScreenDocument>`: the transport sees a patch, and the live
/// renderer sees the revision and protocol version the sender stamped on it.
/// A bare [UiScreenDocumentPatch] still applies; it simply carries no
/// ordering metadata, so only a revision-tagged frame can be checked for
/// gaps and duplicates.
final class UiScreenPatchFrame implements ZorphyPatch<UiScreenDocument> {
  /// Creates a frame carrying [patch] at sender [revision].
  const UiScreenPatchFrame({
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

  /// Decodes a wire frame into a [UiScreenPatchFrame] (or the bare patch when
  /// the frame carries no metadata).
  ///
  /// It is a [ZfaPatchDecoder]: a malformed payload throws, and the transport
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
        'corrupt UiScreenPatchFrame: revision and protocolVersion must be ints',
      );
    }
    return UiScreenPatchFrame(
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
    if (next is UiScreenPatchFrame) {
      return UiScreenPatchFrame(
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

/// Renders one stored [UiScreenDocument] live, morphing in place as patches
/// arrive.
///
/// The document is read through the store's key-scoped [ZfaDocument], so a
/// patch to another screen never rebuilds this one. A [link] delivers
/// [UiScreenPatchFrame]s (or bare [UiScreenDocumentPatch]es); each frame is
/// validated before it is applied:
///
/// * an incompatible [UiScreenPatchFrame.protocolVersion] is rejected;
/// * a revision already applied is a duplicate and is ignored;
/// * a revision ahead of the expected one is a gap: [resync] is asked for a
///   snapshot instead of applying a delta over unknown state;
/// * the patched document is re-run through [UiScreenBoundaryParser], so a
///   patch that would create a duplicate contract id (or an unsupported
///   schema version) is rejected and the current screen stays on screen;
/// * a corrupt frame surfaces as an error on the link stream and is reported,
///   never thrown into the widget tree.
///
/// Every node is keyed by its contract id (through [ZfaContractMarker]), so
/// Flutter matches the unchanged branches element-for-element: an active
/// text field keeps its focus and text, and a scroll view keeps its offset,
/// even when a banner is inserted above them.
class LiveUiScreenRenderer extends StatefulWidget {
  /// Creates a live renderer for [screenId] in [store].
  const LiveUiScreenRenderer({
    super.key,
    required this.screenId,
    required this.controller,
    required this.store,
    this.link,
    this.resync,
    this.registry,
    this.resolver,
    this.uiState,
    this.actions,
    this.navigation,
    this.onIssue,
  });

  /// The principal key of the [UiScreenDocument] to render.
  final String screenId;

  /// The presentation controller handed to every node builder.
  final ZfaController<Object, ZorphyIntentBase, Object> controller;

  /// The reactive entity store holding the document.
  final ZfaStore store;

  /// The patch transport, when the screen is streamed.
  ///
  /// The renderer owns the link's patch stream exclusively: [ZfaLink.patches]
  /// is single-listen, so two renderers must not share one link, and a second
  /// listen (or a re-listen after cancel) is reported as
  /// [UiScreenLiveIssueKind.linkInUse] instead of throwing into the widget
  /// tree.
  final ZfaLink<UiScreenDocument>? link;

  /// Fetches a fresh snapshot when a revision gap is detected.
  ///
  /// The returned document is treated as the sender's latest state, so the
  /// gapped frame that triggered the resync is consumed by it. At most one
  /// resync is in flight at a time, and a snapshot is applied only when it is
  /// for this renderer's [screenId] and passes [UiScreenBoundaryParser].
  /// When it is absent (or returns `null`) the gap is reported and the
  /// current screen is kept.
  final Future<UiScreenDocument?> Function()? resync;

  /// The registry resolving nodes to widgets.
  final ZfaWidgetRegistry? registry;

  /// The reactive binding resolver bound nodes read through.
  final ZfaBindingResolver? resolver;

  /// The two-way `ui:` lenses form nodes read and write.
  final ZfaUiStateBinder? uiState;

  /// The declarative intent dispatcher interactive nodes submit through.
  final UiActionDispatcher? actions;

  /// The host's navigation capability, when the screen is rendered under a
  /// router; a preview or an isolated test leaves it null.
  final ZfaNavigationPort? navigation;

  /// Reports every rejected frame; a rejection never changes the screen.
  final ValueChanged<UiScreenLiveIssue>? onIssue;

  @override
  State<LiveUiScreenRenderer> createState() => _LiveUiScreenRendererState();
}

class _LiveUiScreenRendererState extends State<LiveUiScreenRenderer> {
  late ZfaDocument<UiScreenDocument> _document;
  late ZfaWidgetRegistry _registry;
  ZfaWatch<UiScreenDocument?>? _watch;
  ZfaEffect? _effect;
  StreamSubscription<ZorphyPatch<UiScreenDocument>>? _patchSubscription;

  /// The last revision applied, or `null` when nothing has been applied yet on
  /// this attachment.
  ///
  /// It is nullable on purpose: `0` cannot tell "no frame yet" from "revision 0
  /// applied", so a sender numbering from 0 had its first frame dropped as a
  /// duplicate and a mid-stream mount always saw a gap.
  int? _revision;

  /// The resync currently in flight, if any.
  ///
  /// Only one runs at a time: two overlapping completions could move
  /// [_revision] backwards and install an older snapshot over a newer one.
  Future<void>? _resyncInFlight;

  /// Bumped whenever the store or link is re-attached.
  ///
  /// An in-flight resync captures it and drops its snapshot when it no longer
  /// matches, so a late answer for the previous screen/link can never be
  /// written into the new one.
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _registry = widget.registry ?? ZfaWidgetRegistry.defaultRegistry();
    _attachStore();
    _attachLink();
  }

  @override
  void didUpdateWidget(covariant LiveUiScreenRenderer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.store != widget.store ||
        oldWidget.screenId != widget.screenId) {
      _detachStore();
      _resetStreamState();
      _attachStore();
    }
    if (oldWidget.link != widget.link) {
      _patchSubscription?.cancel();
      _resetStreamState();
      _attachLink();
    }
    if (oldWidget.registry != widget.registry) {
      _registry = widget.registry ?? ZfaWidgetRegistry.defaultRegistry();
    }
  }

  /// Drops the revision/stream state of the attachment being replaced.
  ///
  /// Without this, a screen switch or a reconnect whose sender restarts at
  /// revision 1 would classify every frame as a duplicate forever.
  void _resetStreamState() {
    _revision = null;
    _resyncInFlight = null;
    _generation++;
  }

  @override
  void dispose() {
    _detachStore();
    _patchSubscription?.cancel();
    super.dispose();
  }

  void _attachStore() {
    _document = widget.store.document<UiScreenDocument>(
      UiScreenDocument.descriptor,
      widget.screenId,
    );
    // The watch is key-scoped: reading it inside the effect subscribes to this
    // screen's revision only, so a patch to another screen never rebuilds it.
    _watch = _document.signal;
    _effect = ZfaEffect(this, () {
      _watch?.value;
      if (mounted) setState(() {});
    });
  }

  void _detachStore() {
    _effect?.dispose();
    _effect = null;
    _watch?.dispose();
    _watch = null;
  }

  void _attachLink() {
    final link = widget.link;
    if (link == null) return;
    try {
      _patchSubscription = link.patches.listen(
        _onPatch,
        onError: (Object error, StackTrace stackTrace) => _report(
          UiScreenLiveIssueKind.corruptFrame,
          'corrupt frame: $error',
        ),
      );
      // `Stream.listen` throws a StateError (an Error, not an Exception) when
      // the single-listen stream is already subscribed; there is no capability
      // check to ask first, so catching it is the documented way to report it.
      // ignore: avoid_catching_errors
    } on StateError catch (error) {
      _report(
        UiScreenLiveIssueKind.linkInUse,
        'link patch stream is already listened to (single-listen): $error',
      );
    }
  }

  void _onPatch(ZorphyPatch<UiScreenDocument> incoming) {
    final current = _document.value;
    if (current == null) {
      _report(
        UiScreenLiveIssueKind.missingDocument,
        'no UiScreenDocument "${widget.screenId}" in the store',
      );
      return;
    }
    final frame = incoming is UiScreenPatchFrame ? incoming : null;
    if (frame != null) {
      if (frame.protocolVersion != UiScreenPatchFrame.currentProtocolVersion) {
        _report(
          UiScreenLiveIssueKind.incompatibleProtocol,
          'protocol ${frame.protocolVersion} is not '
          '${UiScreenPatchFrame.currentProtocolVersion}',
        );
        return;
      }
      final last = _revision;
      if (last != null) {
        if (frame.revision <= last) {
          _report(
            UiScreenLiveIssueKind.duplicatePatch,
            'revision ${frame.revision} already applied (last $last)',
          );
          return;
        }
        if (frame.revision > last + 1) {
          _requestResync(frame);
          return;
        }
      } else if (frame.revision > 1) {
        // Nothing applied yet: a sender's first frames are 0 or 1, so a
        // higher number means this mount joined mid-stream. Ask for a
        // snapshot instead of applying a delta over unknown state; 0 and 1
        // are adopted as-is so a sender numbering from 0 is not dropped.
        _requestResync(frame);
        return;
      }
    }
    if (incoming.isEmpty) {
      // The sender consumed this revision even though the delta changed
      // nothing; record it, or the next frame is misread as a gap.
      if (frame != null) _revision = frame.revision;
      return;
    }
    _apply(incoming, revision: frame?.revision);
  }

  void _requestResync(UiScreenPatchFrame frame) {
    if (_resyncInFlight != null) return;
    final future = _resync(frame);
    _resyncInFlight = future;
    unawaited(
      future.whenComplete(() {
        // A re-attach may have replaced it while this one was pending; only
        // clear the slot when it is still ours.
        if (identical(_resyncInFlight, future)) _resyncInFlight = null;
      }),
    );
  }

  Future<void> _resync(UiScreenPatchFrame frame) async {
    final resync = widget.resync;
    if (resync == null) {
      _report(
        UiScreenLiveIssueKind.revisionGap,
        'revision gap: expected ${(_revision ?? -1) + 1}, '
        'got ${frame.revision}',
      );
      return;
    }
    final generation = _generation;
    final snapshot = await resync();
    if (!mounted || generation != _generation) return;
    if (snapshot == null) {
      _report(
        UiScreenLiveIssueKind.revisionGap,
        'revision gap at ${frame.revision}: resync returned no snapshot',
      );
      return;
    }
    if (snapshot.screenId != widget.screenId) {
      _report(
        UiScreenLiveIssueKind.invalidDocument,
        'resync returned screen "${snapshot.screenId}", not '
        '"${widget.screenId}"',
      );
      return;
    }
    const parser = UiScreenBoundaryParser();
    final violations = parser.validate(snapshot);
    if (violations.isNotEmpty) {
      final first = violations.first;
      _report(
        UiScreenLiveIssueKind.invalidDocument,
        'resynced document rejected: ${first.path} expected '
        '${first.expected}, got ${first.actual}',
      );
      return;
    }
    widget.store.upsert(UiScreenDocument.descriptor, snapshot);
    final last = _revision;
    // Never decrease: a delta may have advanced the revision while the
    // snapshot was in flight.
    if (last == null || frame.revision > last) _revision = frame.revision;
  }

  void _apply(ZorphyPatch<UiScreenDocument> patch, {int? revision}) {
    final current = _document.value;
    if (current == null) return;
    final next = patch.apply(current);
    // A live delta never re-identifies the row: the store addresses it by the
    // principal key it was read with, so a patch that moves it is rejected.
    if (next.screenId != widget.screenId) {
      _report(
        UiScreenLiveIssueKind.invalidDocument,
        'patch changes the principal key '
        '"${widget.screenId}" -> "${next.screenId}"',
      );
      return;
    }
    const parser = UiScreenBoundaryParser();
    // Validate the typed tree directly: the document is already constructed,
    // so re-encoding it to wire JSON and decoding it again would only repeat
    // the structural invariants at O(document) cost per frame.
    final violations = parser.validate(next);
    if (violations.isNotEmpty) {
      final first = violations.first;
      _report(
        UiScreenLiveIssueKind.invalidDocument,
        'patched document rejected: ${first.path} expected '
        '${first.expected}, got ${first.actual}',
      );
      return;
    }
    widget.store.patch<UiScreenDocument>(
      UiScreenDocument.descriptor,
      widget.screenId,
      patch,
    );
    if (revision != null) _revision = revision;
  }

  void _report(UiScreenLiveIssueKind kind, String message) {
    widget.onIssue?.call(UiScreenLiveIssue(kind: kind, message: message));
  }

  @override
  Widget build(BuildContext context) {
    final document = _document.value;
    if (document == null) return const SizedBox.shrink();
    widget.actions?.beginFrame();
    return UiRenderContext(
      controller: widget.controller,
      store: widget.store,
      registry: _registry,
      resolver: widget.resolver,
      uiState: widget.uiState,
      actions: widget.actions,
      navigation: widget.navigation,
      document: document,
    ).render(document.root);
  }
}
