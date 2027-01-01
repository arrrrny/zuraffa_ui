import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter/widgets.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';

import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/binding/zfa_ui_state_binder.dart';
import 'package:zuraffa_ui/src/boundary/ui_boundary_error_card.dart';
import 'package:zuraffa_ui/src/boundary/ui_screen_boundary_parser.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_actions.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_element.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_seam.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_tree.dart';
import 'package:zuraffa_ui/src/dispatch/ui_action_dispatcher.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';
import 'package:zuraffa_ui/src/registry/zfa_theme_scope.dart';
import 'package:zuraffa_ui/src/registry/zfa_widget_registry.dart';
import 'package:zuraffa_ui/src/widgets/live_ui_screen_renderer.dart';

/// The root entry widget of the v8 dynamic UI renderer.
///
/// It accepts a screen either already decoded ([UiScreenRenderer.fromDocument])
/// or as raw wire JSON ([UiScreenRenderer.fromWire]). The wire path runs the
/// [UiScreenBoundaryParser] first: valid JSON renders the tree, and every
/// boundary failure renders a [UiBoundaryErrorCard] instead of throwing, so
/// untrusted input can never crash the host.
///
/// Every rendered node goes through the [ZfaWidgetRegistry], which wraps it in
/// a [ZfaContractMarker] carrying its `contractId`; native widgets are
/// reachable only through the registry's slot allowlist.
///
/// The renderer emits plain Flutter widgets and installs no ambient widgets of
/// its own: mount it under a [Directionality] (a `MaterialApp`, `WidgetsApp`,
/// `ShadApp` or `ZuraffaApp` provides one), a `ShadTheme` (a `ShadApp` or
/// `ZuraffaApp` provides one; a plain `MaterialApp` does not) and, for text
/// scaling, a [MediaQuery]. Without a [Directionality] the default text
/// builder throws `No Directionality widget found`; without a `ShadTheme`
/// every Shad-based node (a card, a button, an input) throws
/// `ShadTheme.of() called with a context that does not contain a ShadTheme`.
///
/// ```dart
/// UiScreenRenderer.fromWire(
///   rawJson,
///   controller: controller,
///   store: store,
///   registry: ZfaWidgetRegistry.defaultRegistry()
///     ..registerSlot('webview.main', (context, node) => InAppWebView(...)),
/// );
/// ```
class UiScreenRenderer extends StatefulWidget {
  UiScreenRenderer._({
    super.key,
    this.document,
    this.boundaryError,
    required this.controller,
    required this.store,
    ZfaWidgetRegistry? registry,
    this.resolver,
    this.uiState,
    this.actions,
    this.navigation,
    this.imageUrlPolicy,
    this.allowHttpImages = false,
  }) : assert(
         (document == null) != (boundaryError == null),
         'exactly one of document or boundaryError must be provided',
       ),
       registry = registry ?? ZfaWidgetRegistry.defaultRegistry();

  /// Renders an already-decoded [document].
  ///
  /// This entry point trusts its input: [document] must already be
  /// structurally bounded (the depth, node-count and cycle guards live in
  /// [UiScreenBoundaryParser]). Prefer [UiScreenRenderer.fromWire] for
  /// untrusted wire JSON; a host that decodes with [UiScreenDocument.fromWire]
  /// directly owns that guard itself, because rendering recurses over the
  /// tree unguarded.
  factory UiScreenRenderer.fromDocument(
    UiScreenDocument document, {
    required ZfaController controller,
    required ZfaStore store,
    ZfaWidgetRegistry? registry,
    ZfaBindingResolver? resolver,
    ZfaUiStateBinder? uiState,
    UiActionDispatcher? actions,
    ZfaNavigationPort? navigation,
    ImageUrlPolicy? imageUrlPolicy,
    bool allowHttpImages = false,
    Key? key,
  }) {
    return UiScreenRenderer._(
      key: key,
      document: document,
      controller: controller,
      store: store,
      registry: registry,
      resolver: resolver,
      uiState: uiState,
      actions: actions,
      navigation: navigation,
      imageUrlPolicy: imageUrlPolicy,
      allowHttpImages: allowHttpImages,
    );
  }

  /// Decodes [rawJson] at the boundary and renders it, or renders the
  /// boundary error card when the payload is invalid.
  ///
  /// This constructor never throws for malformed input: [parser] reports
  /// every violation as a [BoundaryErr], which becomes a
  /// [UiBoundaryErrorCard].
  factory UiScreenRenderer.fromWire(
    Map<String, Object?> rawJson, {
    required ZfaController controller,
    required ZfaStore store,
    ZfaWidgetRegistry? registry,
    ZfaBindingResolver? resolver,
    ZfaUiStateBinder? uiState,
    UiActionDispatcher? actions,
    ZfaNavigationPort? navigation,
    ImageUrlPolicy? imageUrlPolicy,
    bool allowHttpImages = false,
    UiScreenBoundaryParser parser = const UiScreenBoundaryParser(),
    Key? key,
  }) {
    return switch (parser.parse(rawJson)) {
      BoundaryOk<UiScreenDocument>(:final value) =>
        UiScreenRenderer.fromDocument(
          value,
          controller: controller,
          store: store,
          registry: registry,
          resolver: resolver,
          uiState: uiState,
          actions: actions,
          navigation: navigation,
          imageUrlPolicy: imageUrlPolicy,
          allowHttpImages: allowHttpImages,
          key: key,
        ),
      final BoundaryErr<UiScreenDocument> error => UiScreenRenderer._(
        key: key,
        boundaryError: error,
        controller: controller,
        store: store,
        registry: registry,
        resolver: resolver,
        uiState: uiState,
        actions: actions,
        navigation: navigation,
        imageUrlPolicy: imageUrlPolicy,
        allowHttpImages: allowHttpImages,
      ),
    };
  }

  /// Renders the document stored under [screenId] live, applying streamed
  /// patches from [link] as they arrive.
  ///
  /// The returned widget subscribes to the store's key-scoped document, so a
  /// patch to another screen never rebuilds it, and to [link]'s patch stream,
  /// where each frame is validated before it is applied (see
  /// [LiveUiScreenRenderer] for the protocol rules). Nodes are keyed by their
  /// contract id, so unchanged branches keep their element state: an active
  /// text field keeps focus and text, and a scroll view keeps its offset.
  static Widget live({
    required String screenId,
    required ZfaController<Object, ZorphyIntentBase, Object> controller,
    required ZfaStore store,
    ZfaLink<UiScreenDocument>? link,
    Future<UiScreenDocument?> Function()? resync,
    ZfaWidgetRegistry? registry,
    ZfaBindingResolver? resolver,
    ZfaUiStateBinder? uiState,
    UiActionDispatcher? actions,
    ZfaNavigationPort? navigation,
    ImageUrlPolicy? imageUrlPolicy,
    bool allowHttpImages = false,
    ValueChanged<UiScreenLiveIssue>? onIssue,
    Key? key,
  }) {
    return LiveUiScreenRenderer(
      key: key,
      screenId: screenId,
      controller: controller,
      store: store,
      link: link,
      resync: resync,
      registry: registry,
      resolver: resolver,
      uiState: uiState,
      actions: actions,
      navigation: navigation,
      imageUrlPolicy: imageUrlPolicy,
      allowHttpImages: allowHttpImages,
      onIssue: onIssue,
    );
  }

  /// The decoded document, or `null` when the boundary rejected the payload.
  final UiScreenDocument? document;

  /// The boundary failure to render, when the wire payload was rejected.
  final BoundaryErr<UiScreenDocument>? boundaryError;

  /// The presentation controller handed to every node builder.
  final ZfaController<Object, ZorphyIntentBase, Object> controller;

  /// The reactive entity store handed to every node builder.
  final ZfaStore store;

  /// The registry resolving nodes to widgets.
  final ZfaWidgetRegistry registry;

  /// The reactive binding resolver bound nodes read through, when supplied.
  final ZfaBindingResolver? resolver;

  /// The two-way `ui:` lenses form nodes read and write, when supplied.
  final ZfaUiStateBinder? uiState;

  /// The declarative intent dispatcher interactive nodes submit through,
  /// when supplied.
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

  @override
  State<UiScreenRenderer> createState() => _UiScreenRendererState();
}

class _UiScreenRendererState extends State<UiScreenRenderer> {
  /// The render context of the last build, reused while the wiring is
  /// unchanged.
  ///
  /// A fresh [UiRenderContext] per build used to defeat every identity-keyed
  /// cache downstream (the `visibleWhen` resolver, the frame cache): the same
  /// document rendered twice shared nothing. The context owns those caches, so
  /// it must outlive one build.
  UiRenderContext? _context;

  /// The X-Ray probe this renderer installs while mounted, in debug/profile
  /// builds only. Release builds const-fold the branch away.
  ZfaXrayProbe? _xrayProbe;

  String _xrayLocale = 'und';
  TextDirection? _xrayTextDirection;

  @override
  void initState() {
    super.initState();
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

  /// Whether [node] renders, as this renderer's last frame evaluated it.
  ///
  /// The probe contributes this to the seam, so a higher-priority surface
  /// without a render context (the inspector overlay) still reports
  /// `visibleWhen` nodes truthfully. Before the first build the static
  /// fallback (a node without an expression is visible) answers.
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
  ZfaXrayTreeSnapshot _captureXrayTree() {
    if (!mounted) return ZfaXrayTreeSnapshot.empty();
    return ZfaXrayElementCapture.capture(
      context as Element,
      context: ZfaXrayCaptureContext(
        locale: _xrayLocale,
        textDirection: _xrayTextDirection,
        isVisible: _isNodeVisible,
      ),
    );
  }

  UiRenderContext _renderContext(
    BuildContext buildContext,
    UiScreenDocument document,
  ) {
    // The app shell scopes the one runtime container and navigation port
    // through ZfaScope; an explicit renderer argument still wins.
    final runtime = ZfaScope.maybeOf<ZfaContainer>(buildContext);
    final navigation =
        widget.navigation ?? ZfaScope.maybeOf<ZfaNavigationPort>(buildContext);
    final cached = _context;
    if (cached != null &&
        cached.controller == widget.controller &&
        cached.store == widget.store &&
        cached.registry == widget.registry &&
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
      registry: widget.registry,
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

  @override
  void dispose() {
    final probe = _xrayProbe;
    if (probe != null) {
      ZfaXraySeam.uninstall(probe);
      _xrayProbe = null;
    }
    _context?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final error = widget.boundaryError;
    if (error != null) {
      return UiBoundaryErrorCard.fromBoundaryError(error);
    }
    final document = widget.document!;
    widget.actions?.beginFrame();
    final renderContext = _renderContext(context, document);
    return ZfaThemeScope.inherit(
      context,
      renderContext.mount(renderContext.render(document.root)),
    );
  }
}
