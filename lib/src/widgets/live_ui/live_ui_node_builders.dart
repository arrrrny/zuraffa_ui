// Part of `live_ui/live_ui_screen_renderer.dart`.
//
// The live tree-root composition/dispatch entry (issue #432, module 2:
// `live_ui_node_builders.dart`) AND the live frame/stream protocol controller.
//
// The blueprint itemizes the renderer shell, node dispatch, binding resolver
// and the X-Ray action bridge; it has no separate frame-protocol module, so
// the frame/stream controller — which carries patches onto the store and
// reports every rejection — is co-located here with the root-dispatch helper.
// Both are private helpers of the renderer State and share its library scope
// (this file is a part, so it uses the library's imports and no imports of
// its own).

part of 'live_ui_screen_renderer.dart';

/// Composes the live tree root for a frame.
///
/// The renderer builds a [UiRenderContext] (see the State's `_renderContext`),
/// renders the document root through it — the AST-to-`Zfa*` widget dispatch —
/// and mounts the result in the [ZfaThemeScope] the live surface installs, so
/// a host that mounts no scope of its own still resolves styles.
final class _LiveUiNodeBuilders {
  /// Mounts [root], already rendered by [renderContext], in the live theme
  /// scope.
  static Widget mountRoot(
    BuildContext context,
    UiRenderContext renderContext,
    UiNode root,
  ) {
    return ZfaThemeScope.inherit(
      context,
      renderContext.mount(renderContext.render(root)),
    );
  }
}

/// Owns the live frame/stream protocol: the key-scoped document subscription,
/// the patch stream, revision/generation bookkeeping and the apply/resync
/// pipeline.
///
/// It is the "bridge" that carries incoming [UiScreenLivePatchFrame]s (or bare
/// patches) onto the store and reports every rejection through the State's
/// [LiveUiScreenRenderer.onIssue]. It is disposed by the State.
class _LiveUiFrameController {
  _LiveUiFrameController({required _LiveUiScreenRendererState state})
    : _state = state;

  final _LiveUiScreenRendererState _state;

  ZfaDocument<UiScreenDocument>? _document;

  /// The live document subscription, or `null` before [attachStore].
  ZfaDocument<UiScreenDocument>? get document => _document;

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

  /// The highest revision seen on the stream while a resync was in flight.
  ///
  /// Frames that arrive during an in-flight resync and would start another one
  /// are dropped by [requestResync]; remembering the highest of them lets the
  /// completion queue a follow-up resync so the controller does not silently
  /// stall behind the sender (issue #507).
  int? _maxSeenRevision;

  /// Whether the store effect has already run once.
  bool _started = false;

  /// Bumped whenever the store or link is re-attached.
  int _generation = 0;

  void attach() {
    attachStore();
    attachLink();
  }

  void attachStore() {
    _document = _state.widget.store.document<UiScreenDocument>(
      UiScreenDocument.descriptor,
      _state.widget.screenId,
    );
    // The watch is key-scoped: reading it inside the effect subscribes to this
    // screen's revision only, so a patch to another screen never rebuilds it.
    _watch = _document!.signal;
    _started = false;
    _effect = ZfaEffect(_state, () {
      _watch?.value;
      if (!_state.mounted) return;
      if (_started) _state._rebuild();
      _started = true;
    });
  }

  void detachStore() {
    _effect?.dispose();
    _effect = null;
    _watch?.dispose();
    _watch = null;
  }

  void attachLink() {
    unawaited(_patchSubscription?.cancel());
    _patchSubscription = null;
    resetStreamState();
    final link = _state.widget.link;
    if (link == null) return;
    try {
      _patchSubscription = link.patches.listen(
        onFrame,
        onError: (Object error, StackTrace stackTrace) => report(
          UiScreenLiveIssueKind.corruptFrame,
          'corrupt frame: $error',
        ),
      );
      // `Stream.listen` throws a StateError (an Error, not an Exception) when
      // the single-listen stream is already subscribed; there is no capability
      // check to ask first, so catching it is the documented way to report it.
      // ignore: avoid_catching_errors
    } on StateError catch (error) {
      report(
        UiScreenLiveIssueKind.linkInUse,
        'link patch stream is already listened to (single-listen): $error',
      );
    }
  }

  /// Drops the revision/stream state of the attachment being replaced.
  ///
  /// Without this, a screen switch or a reconnect whose sender restarts at
  /// revision 1 would classify every frame as a duplicate forever.
  void resetStreamState() {
    _revision = null;
    _resyncInFlight = null;
    // Drop the max-seen revision too: an abandoned in-flight resync's
    // completion would otherwise queue a stale follow-up on the fresh
    // attachment and rewind _revision to the previous session (PR #550
    // review finding).
    _maxSeenRevision = null;
    _generation++;
  }

  void onFrame(ZorphyPatch<UiScreenDocument> incoming) {
    final document = _document;
    if (document == null || document.value == null) {
      report(
        UiScreenLiveIssueKind.missingDocument,
        'no UiScreenDocument "${_state.widget.screenId}" in the store',
      );
      return;
    }
    final frame = incoming is UiScreenLivePatchFrame ? incoming : null;
    if (frame != null) {
      if (frame.protocolVersion !=
          UiScreenLivePatchFrame.currentProtocolVersion) {
        report(
          UiScreenLiveIssueKind.incompatibleProtocol,
          'protocol ${frame.protocolVersion} is not '
          '${UiScreenLivePatchFrame.currentProtocolVersion}',
        );
        return;
      }
      // A negative revision is corrupt, not a gap: reject it before the
      // `frame.revision > 1` first-frame guard (which a negative value would
      // otherwise fall through and apply, poisoning _revision). (issue #507)
      if (frame.revision < 0) {
        report(
          UiScreenLiveIssueKind.corruptFrame,
          'negative revision ${frame.revision}',
        );
        return;
      }
      final last = _revision;
      if (last != null) {
        if (frame.revision <= last) {
          report(
            UiScreenLiveIssueKind.duplicatePatch,
            'revision ${frame.revision} already applied (last $last)',
          );
          return;
        }
        if (frame.revision > last + 1) {
          requestResync(frame);
          return;
        }
      } else if (frame.revision > 1) {
        // Nothing applied yet: a sender's first frames are 0 or 1, so a
        // higher number means this mount joined mid-stream. Ask for a
        // snapshot instead of applying a delta over unknown state; 0 and 1
        // are adopted as-is so a sender numbering from 0 is not dropped.
        requestResync(frame);
        return;
      }
    }
    if (incoming.isEmpty) {
      // The sender consumed this revision even though the delta changed
      // nothing; record it, or the next frame is misread as a gap.
      if (frame != null) _revision = frame.revision;
      return;
    }
    apply(incoming, revision: frame?.revision);
  }

  void requestResync(UiScreenLivePatchFrame frame) {
    if (_resyncInFlight != null) {
      // A resync is already running: remember how far the sender got so the
      // completion can queue a follow-up instead of dropping the frame
      // (issue #507).
      if (frame.revision > (_maxSeenRevision ?? -1)) {
        _maxSeenRevision = frame.revision;
      }
      return;
    }
    _startResync(frame.revision);
  }

  void _startResync(int revision) {
    final future = doResync(revision);
    _resyncInFlight = future;
    unawaited(
      future.whenComplete(() {
        // A re-attach may have replaced it while this one was pending; only
        // clear the slot when it is still ours.
        if (identical(_resyncInFlight, future)) _resyncInFlight = null;
        final maxSeen = _maxSeenRevision;
        _maxSeenRevision = null;
        final current = _revision;
        // Frames that arrived during the resync may be newer than the snapshot
        // that just landed: catch up with a follow-up instead of stalling
        // behind the sender (issue #507).
        if (maxSeen != null && (current == null || maxSeen > current)) {
          _startResync(maxSeen);
        }
      }),
    );
  }

  Future<void> doResync(int revision) async {
    final resync = _state.widget.resync;
    if (resync == null) {
      report(
        UiScreenLiveIssueKind.revisionGap,
        'revision gap: expected ${(_revision ?? -1) + 1}, '
        'got $revision',
      );
      return;
    }
    final generation = _generation;
    final UiScreenDocument? snapshot;
    try {
      snapshot = await resync();
    } on Object catch (error) {
      // The resync callback is host code: a throw from it must be reported as
      // a gap, never escape as an unhandled async error.
      if (_state.mounted && generation == _generation) {
        report(
          UiScreenLiveIssueKind.revisionGap,
          'resync failed at revision $revision: $error',
        );
      }
      return;
    }
    if (!_state.mounted || generation != _generation) return;
    if (snapshot == null) {
      report(
        UiScreenLiveIssueKind.revisionGap,
        'revision gap at $revision: resync returned no snapshot',
      );
      return;
    }
    if (snapshot.screenId != _state.widget.screenId) {
      report(
        UiScreenLiveIssueKind.invalidDocument,
        'resync returned screen "${snapshot.screenId}", not '
        '"${_state.widget.screenId}"',
      );
      return;
    }
    const parser = UiScreenBoundaryParser();
    final violations = parser.validate(snapshot);
    if (violations.isNotEmpty) {
      final first = violations.first;
      report(
        UiScreenLiveIssueKind.invalidDocument,
        'resynced document rejected: ${first.path} expected '
        '${first.expected}, got ${first.actual}',
      );
      return;
    }
    _state.widget.store.upsert(UiScreenDocument.descriptor, snapshot);
    final last = _revision;
    // Never decrease: a delta may have advanced the revision while the
    // snapshot was in flight.
    if (last == null || revision > last) _revision = revision;
  }

  void apply(ZorphyPatch<UiScreenDocument> patch, {int? revision}) {
    final document = _document;
    if (document == null || document.value == null) return;
    final UiScreenDocument next;
    try {
      next = patch.apply(document.value!);
    } on Object catch (error) {
      // A malformed or incompatible delta must be a reported rejection: the
      // current screen stays on screen instead of the throw breaking the
      // stream listener.
      report(
        UiScreenLiveIssueKind.invalidDocument,
        'patch could not be applied: $error',
      );
      return;
    }
    // A live delta never re-identifies the row: the store addresses it by the
    // principal key it was read with, so a patch that moves it is rejected.
    if (next.screenId != _state.widget.screenId) {
      report(
        UiScreenLiveIssueKind.invalidDocument,
        'patch changes the principal key '
        '"${_state.widget.screenId}" -> "${next.screenId}"',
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
      report(
        UiScreenLiveIssueKind.invalidDocument,
        'patched document rejected: ${first.path} expected '
        '${first.expected}, got ${first.actual}',
      );
      return;
    }
    // Commit the already-computed, validated document exactly once: applying
    // [patch] here again would double-apply it per frame (#515 — the old code
    // ran patch.apply once for validation and again inside store.patch).
    // upsert stores the document with no re-apply, the same path doResync
    // uses; the principal key was checked equal above.
    _state.widget.store.upsert(UiScreenDocument.descriptor, next);
    if (revision != null) _revision = revision;
  }

  void report(UiScreenLiveIssueKind kind, String message) {
    _state.widget.onIssue?.call(
      UiScreenLiveIssue(kind: kind, message: message),
    );
  }

  void dispose() {
    detachStore();
    unawaited(_patchSubscription?.cancel());
    _patchSubscription = null;
  }
}
