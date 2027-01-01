// ZUI-014: live incremental SDUI / AI UI morphing.
//
// A screen lives in the reactive store as one `UiScreenDocument`; patches
// arriving over a `ZfaLink` are validated (protocol version, revision gaps,
// duplicates, contract-id uniqueness) and applied through the store, and the
// widget tree reconciles only the changed branches because every node is keyed
// by its stable contract id.
//
// Decomposition (issue #432): the widget shell, constructor, render-context
// caching and tree-root composition live here; the live frame/stream protocol
// and the X-Ray capture/action wiring live in the sibling modules, and the
// node dispatch lives in `live_ui_node_builders.dart`. The public surface is
// unchanged; the top-level `live_ui_screen_renderer.dart` re-exports this
// library so zero callers break.
import 'dart:async';

import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter/widgets.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';

import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_live_patch_frame.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/binding/zfa_set_state_guard.dart';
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

part 'live_ui_action_bridge.dart';
part 'live_ui_binding_resolver.dart';
part 'live_ui_node_builders.dart';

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
    this.imageUrlPolicy,
    this.allowHttpImages = false,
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

  /// The host's image URL policy, when it supplied one; see
  /// [UiRenderContext.imageUrlPolicy]. Null uses the default (`https:` only,
  /// plus [allowHttpImages] `http`).
  final ImageUrlPolicy? imageUrlPolicy;

  /// Whether the default image policy also accepts plain `http:` URLs.
  final bool allowHttpImages;

  /// Reports every rejected frame; a rejection never changes the screen.
  final ValueChanged<UiScreenLiveIssue>? onIssue;

  @override
  State<LiveUiScreenRenderer> createState() => _LiveUiScreenRendererState();
}

class _LiveUiScreenRendererState extends State<LiveUiScreenRenderer> {
  /// The render context of the current frame, cached across builds.
  ///
  /// It owns the cached `visibleWhen` expressions and their bound signals, so
  /// minting a fresh context per build would accumulate reactive nodes on
  /// every patched frame; the replaced one is disposed post-frame and the
  /// current one in [dispose].
  UiRenderContext? _context;

  late ZfaWidgetRegistry _registry;

  late _LiveUiFrameController _frame;
  late _LiveUiBindingResolver _resolver;
  late _LiveUiXrayBridge _xray;

  @override
  void initState() {
    super.initState();
    _registry = widget.registry ?? ZfaWidgetRegistry.defaultRegistry();
    _frame = _LiveUiFrameController(state: this);
    _resolver = _LiveUiBindingResolver(state: this);
    _xray = _LiveUiXrayBridge(state: this);
    _frame.attach();
    if (!kReleaseMode) {
      _xray.installProbe();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _xray.updateLocales();
  }

  @override
  void didUpdateWidget(covariant LiveUiScreenRenderer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.store != widget.store ||
        oldWidget.screenId != widget.screenId) {
      // The resolver captures the store, so drop it with the old one.
      _resolver.dispose();
      _resolver = _LiveUiBindingResolver(state: this);
      _frame.detachStore();
      _frame.resetStreamState();
      _frame.attachStore();
    }
    if (oldWidget.link != widget.link) {
      _frame.attachLink();
    }
    if (oldWidget.registry != widget.registry) {
      _registry = widget.registry ?? ZfaWidgetRegistry.defaultRegistry();
    }
  }

  @override
  void dispose() {
    _xray.uninstallProbe();
    _resolver.dispose();
    _frame.dispose();
    _context?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final document = _frame.document?.value;
    if (document == null) return const SizedBox.shrink();
    widget.actions?.beginFrame();
    final renderContext = _renderContext(context, document);
    // The live surface is the agent-morphed one: a host that mounts no
    // ZfaThemeScope (a preview host, a bare test) still gets styles resolved.
    // The ambient ShadTheme is read below this renderer's own element (in a
    // child Builder), so a theme change rebuilds the scope here instead of
    // marking the renderer dirty (didUpdateWidget must never schedule a build
    // of itself).
    return Builder(
      builder: (context) =>
          _LiveUiNodeBuilders.mountRoot(context, renderContext, document.root),
    );
  }

  /// Schedules a rebuild of the live surface from the frame controller's store
  /// effect. Kept on the State so the controller (a separate class) can trigger
  /// it without reaching the protected `setState` directly.
  void _rebuild() {
    zfaSafeSetState(this, () => setState(() {}));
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
        cached.document == document &&
        cached.imageUrlPolicy == widget.imageUrlPolicy &&
        cached.allowHttpImages == widget.allowHttpImages) {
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
      imageUrlPolicy: widget.imageUrlPolicy,
      allowHttpImages: widget.allowHttpImages,
    );
    _context = next;
    if (previous != null) {
      // The old context's cached bindings are still held by the widgets of
      // the frame being replaced; release them once that frame is torn down.
      WidgetsBinding.instance.addPostFrameCallback((_) => previous.dispose());
    }
    return next;
  }
}
