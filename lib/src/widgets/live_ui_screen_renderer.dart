// ZUI-014: live incremental SDUI / AI UI morphing.
//
// A screen lives in the reactive store as one `UiScreenDocument`; patches
// arriving over a `ZfaLink` are validated (protocol version, revision gaps,
// duplicates, contract-id uniqueness) and applied through the store, and the
// widget tree reconciles only the changed branches because every node is keyed
// by its stable contract id.
import 'dart:async';

import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter/widgets.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';

import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_live_patch_frame.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/binding/zfa_ui_state_binder.dart';
import 'package:zuraffa_ui/src/boundary/ui_screen_boundary_parser.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_actions.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_element.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_seam.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_tree.dart';
import 'package:zuraffa_ui/src/dispatch/ui_action_dispatcher.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';
import 'package:zuraffa_ui/src/registry/zfa_theme_scope.dart';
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

/// Renders one stored [UiScreenDocument] live, morphing in place as patches
/// arrive.
///
/// The document is read through the store's key-scoped [ZfaDocument], so a
/// patch to another screen never rebuilds this one. A [link] delivers
/// [UiScreenLivePatchFrame]s (or bare [UiScreenDocumentPatch]es); each frame is
/// validated before it is applied:
///
/// * an incompatible [UiScreenLivePatchFrame.protocolVersion] is rejected;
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

  /// The render context of the current frame, cached across builds.
  ///
  /// It owns the cached `visibleWhen` expressions and their bound signals, so
  /// minting a fresh context per build would accumulate reactive nodes on
  /// every patched frame; the replaced one is disposed post-frame and the
  /// current one in [dispose].
  UiRenderContext? _context;

  /// The binding resolver the xray capture resolves through, cached per State.
  ///
  /// `_captureXrayTree` mints a fresh one per capture otherwise, and every
  /// bound node the resolver binds mints a `ZfaSignal` + `ZfaEffect` retained
  /// in this State's owner island for the widget's lifetime — the island would
  /// grow by ~(bound nodes × 2) per xray capture. Caching it bounds the growth
  /// to one set per bound node per widget, matching `UiRenderContext`'s cached
  /// resolver; it is disposed in [dispose] and dropped when the store or
  /// screen changes (see [didUpdateWidget]).
  ZfaBindingResolver? _xrayResolver;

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

  /// Whether the store effect has already run once.
  ///
  /// [ZfaEffect] runs its callback synchronously when it is created, which is
  /// inside [initState] or [didUpdateWidget]: a `setState` there would mark
  /// this element while it is being built. The first run only subscribes; runs
  /// after it rebuild the screen. Same guard as `ZfaSignalBuilder`.
  bool _started = false;

  /// Bumped whenever the store or link is re-attached.
  ///
  /// An in-flight resync captures it and drops its snapshot when it no longer
  /// matches, so a late answer for the previous screen/link can never be
  /// written into the new one.
  int _generation = 0;

  /// The X-Ray probe this renderer installs while mounted, in debug/profile
  /// builds only. Release builds const-fold the branch away.
  ZfaXrayProbe? _xrayProbe;

  String _xrayLocale = 'und';
  TextDirection? _xrayTextDirection;

  @override
  void initState() {
    super.initState();
    _registry = widget.registry ?? ZfaWidgetRegistry.defaultRegistry();
    _attachStore();
    _attachLink();
    if (!kReleaseMode) {
      _xrayProbe = ZfaXrayProbe(
        surface: ZfaXraySurface.renderer,
        capture: _captureXrayTree,
        actions: ZfaXrayElementActionHandler(() => context as Element),
        isVisible: _isNodeVisible,
      );
      ZfaXraySeam.install(_xrayProbe!);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!kReleaseMode) {
      _xrayLocale =
          Localizations.maybeLocaleOf(context)?.toLanguageTag() ?? 'und';
      _xrayTextDirection = Directionality.maybeOf(context);
    }
  }

  @override
  void didUpdateWidget(covariant LiveUiScreenRenderer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.store != widget.store ||
        oldWidget.screenId != widget.screenId) {
      _detachStore();
      // The resolver captures the store, so drop it with the old one.
      _xrayResolver?.dispose();
      _xrayResolver = null;
      _resetStreamState();
      _attachStore();
    }
    if (oldWidget.link != widget.link) {
      unawaited(_patchSubscription?.cancel());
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
    final probe = _xrayProbe;
    if (probe != null) {
      ZfaXraySeam.uninstall(probe);
      _xrayProbe = null;
    }
    _context?.dispose();
    _xrayResolver?.dispose();
    _xrayResolver = null;
    _detachStore();
    unawaited(_patchSubscription?.cancel());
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
    _started = false;
    _effect = ZfaEffect(this, () {
      _watch?.value;
      if (!mounted) return;
      if (_started) setState(() {});
      _started = true;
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
    final frame = incoming is UiScreenLivePatchFrame ? incoming : null;
    if (frame != null) {
      if (frame.protocolVersion !=
          UiScreenLivePatchFrame.currentProtocolVersion) {
        _report(
          UiScreenLiveIssueKind.incompatibleProtocol,
          'protocol ${frame.protocolVersion} is not '
          '${UiScreenLivePatchFrame.currentProtocolVersion}',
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

  void _requestResync(UiScreenLivePatchFrame frame) {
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

  Future<void> _resync(UiScreenLivePatchFrame frame) async {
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
    final UiScreenDocument? snapshot;
    try {
      snapshot = await resync();
    } on Object catch (error) {
      // The resync callback is host code: a throw from it must be reported as
      // a gap, never escape as an unhandled async error.
      if (mounted && generation == _generation) {
        _report(
          UiScreenLiveIssueKind.revisionGap,
          'resync failed at revision ${frame.revision}: $error',
        );
      }
      return;
    }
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
    final UiScreenDocument next;
    try {
      next = patch.apply(current);
    } on Object catch (error) {
      // A malformed or incompatible delta must be a reported rejection: the
      // current screen stays on screen instead of the throw breaking the
      // stream listener.
      _report(
        UiScreenLiveIssueKind.invalidDocument,
        'patch could not be applied: $error',
      );
      return;
    }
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

  /// Whether [node] renders, as this renderer's last frame evaluated it.
  ///
  /// The probe contributes this to the seam so a `visibleWhen` node is
  /// reported exactly as the frame evaluated it; before the first build the
  /// static fallback (a node without an expression is visible) answers.
  bool _isNodeVisible(UiNode node) {
    final context = _context;
    if (context != null) return context.isNodeVisible(node);
    return node.visibleWhen == null || node.visibleWhen!.isEmpty;
  }

  /// Captures the mounted element tree for the X-Ray seam.
  ///
  /// The element walk replaces the static AST walk: it sees every rendered
  /// row with its resolved values, native slot subtrees and overlay entries,
  /// and reads `visibleWhen` through the live render context when one exists.
  /// Bound nodes report their displayed text (`resolvedText`) from the rendered
  /// `Text` descendants, so #1242 keeps holding through the element capture.
  ZfaXrayTreeSnapshot _captureXrayTree() {
    if (!mounted) return ZfaXrayTreeSnapshot.empty();
    final document = _document.value;
    if (document == null) return ZfaXrayTreeSnapshot.empty();
    // Issue #1242/#429: resolve bound nodes (e.g. a metric bound to
    // `local:/score/total`) to their displayed text, mirroring the render
    // context's binding resolver, so the xray tree/query shows the resolved
<<<<<<< HEAD
    // value instead of the empty static text. The resolver is cached per
    // State (see [_xrayResolver]) so the reactive nodes it mints do not
    // accumulate per capture; a host resolver wins, and a snapshot captured
    // with no resolver at all stays static, exactly as before.
    final resolver =
        widget.resolver ??
        (_xrayResolver ??= ZfaBindingResolver(
          owner: this,
          store: widget.store,
          localParams: () =>
              _document.value?.initialLocalParams ?? const <String, Object?>{},
        ));
    return ZfaXrayElementCapture.capture(
      context as Element,
=======
    // value instead of the empty static text. The resolver is cached per State
    // (see [_xrayResolver]) so the reactive nodes it mints do not accumulate
    // per capture. Unlike before, the document-scoped fallback resolver is
    // kept alive even when a host resolver is supplied, so `local:` bindings —
    // which the host may not own (e.g. it has no `initialLocalParams`) — still
    // resolve during capture. Non-local schemes go to the host resolver when
    // one is supplied, else to the fallback; a snapshot with no store stays
    // static, exactly as before.
    _xrayResolver ??= ZfaBindingResolver(
      owner: this,
      store: widget.store,
      localParams: () =>
          _document.value?.initialLocalParams ?? const <String, Object?>{},
    );
    return ZfaXrayTreeSnapshot.capture(
      document.root,
>>>>>>> origin/master
      context: ZfaXrayCaptureContext(
        locale: _xrayLocale,
        textDirection: _xrayTextDirection,
        isVisible: _isNodeVisible,
        resolver: widget.resolver,
        resolverFor: _xrayCaptureResolverFor,
      ),
    );
  }

  /// Resolves [reference] for an X-Ray capture (issue #429): a `local:`
  /// binding goes to the document-scoped fallback ([_xrayResolver]) and every
  /// other scheme to the host resolver when one is supplied, else to the
  /// fallback.
  ///
  /// Note: `UiRenderContext.bindingResolverFor` returns the host resolver for
  /// *all* schemes when a host exists, so it cannot serve as this dispatch —
  /// using it would keep the `local:` resolution broken (issue #429).
  ZfaBindingResolver? _xrayCaptureResolverFor(String reference) {
    final host = widget.resolver;
    if (host == null) return _xrayResolver;
    return reference.startsWith('local:') ? _xrayResolver : host;
  }

  UiRenderContext _renderContext(
    BuildContext buildContext,
    UiScreenDocument document,
  ) {
    // The app shell scopes the one runtime container and navigation port
    // through ZfaScope; an explicit navigation argument still wins, while the
    // runtime always comes from the scope.
    final runtime = ZfaScope.maybeOf<ZfaContainer>(buildContext);
    final navigation =
        widget.navigation ?? ZfaScope.maybeOf<ZfaNavigationPort>(buildContext);
    final cached = _context;
    if (cached != null &&
        cached.controller == widget.controller &&
        cached.store == widget.store &&
        cached.registry == _registry &&
        cached.resolver == widget.resolver &&
        cached.uiState == widget.uiState &&
        cached.actions == widget.actions &&
        cached.navigation == navigation &&
        cached.runtime == runtime &&
        cached.document == document) {
      return cached;
    }
    final previous = _context;
    final next = UiRenderContext(
      controller: widget.controller,
      store: widget.store,
      registry: _registry,
      resolver: widget.resolver,
      uiState: widget.uiState,
      actions: widget.actions,
      navigation: navigation,
      runtime: runtime,
      document: document,
    );
    _context = next;
    if (previous != null) {
      // The old context's cached bindings are still held by the widgets of
      // the frame being replaced; release them once that frame is torn down.
      WidgetsBinding.instance.addPostFrameCallback((_) => previous.dispose());
    }
    return next;
  }

  @override
  Widget build(BuildContext context) {
    final document = _document.value;
    if (document == null) return const SizedBox.shrink();
    widget.actions?.beginFrame();
    final renderContext = _renderContext(context, document);
    // The live surface is the agent-morphed one: a host that mounts no
    // ZfaThemeScope (a preview host, a bare test) still gets styles resolved.
    // The ambient ShadTheme is read below this renderer's own element, so a
    // theme change rebuilds the scope here instead of marking the renderer
    // dirty (didUpdateWidget must never schedule a build of itself).
    return Builder(
      builder: (context) => ZfaThemeScope.inherit(
        context,
        renderContext.mount(renderContext.render(document.root)),
      ),
    );
  }
}
