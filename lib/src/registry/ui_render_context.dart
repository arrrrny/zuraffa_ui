import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';

import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/binding/ui_expression_evaluator.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_uri.dart';
import 'package:zuraffa_ui/src/binding/zfa_ui_state_binder.dart';
import 'package:zuraffa_ui/src/dispatch/ui_action_dispatcher.dart';
import 'package:zuraffa_ui/src/registry/zfa_widget_registry.dart';
import 'package:zuraffa_ui/src/utils/json_pointer.dart';

/// The render-time context shared by every [UiNode] builder.
///
/// It carries the host wiring a builder may read while building one node:
/// the presentation [controller] (the state/transition seam), the reactive
/// entity [store], the [registry] resolving nested nodes, and the
/// [document] the tree came from, when it came from one. Builders never
/// reach outside this context for host state, so a tree renders the same
/// way in the app, in a test harness and in a slice preview.
final class UiRenderContext {
  /// Creates a context over the given host wiring.
  UiRenderContext({
    required this.controller,
    required this.store,
    required this.registry,
    this.resolver,
    this.uiState,
    this.actions,
    this.navigation,
    this.document,
    this.runtime,
    this.imageUrlPolicy,
    this.allowHttpImages = false,
  });

  /// Creates a context over the store of a bootstrapped [ZfaContainer].
  ///
  /// The runtime container is the one source of the store: a host that booted
  /// through `ZuraffaBootstrap.run` (for example under a `ZuraffaAppRunner`)
  /// passes its container here instead of minting a second store, so the UI
  /// stack and the runtime share one normalized entity store. The container's
  /// registry must already know the app's entity types ([ZfaContainer
  /// .requireStore] refuses a pre-bootstrap container).
  factory UiRenderContext.fromContainer(
    ZfaContainer container, {
    required ZfaController<Object, ZorphyIntentBase, Object> controller,
    required ZfaWidgetRegistry registry,
    ZfaBindingResolver? resolver,
    ZfaUiStateBinder? uiState,
    UiActionDispatcher? actions,
    ZfaNavigationPort? navigation,
    UiScreenDocument? document,
    ImageUrlPolicy? imageUrlPolicy,
    bool allowHttpImages = false,
  }) => UiRenderContext(
    controller: controller,
    store: container.requireStore(),
    registry: registry,
    resolver: resolver,
    uiState: uiState,
    actions: actions,
    navigation: navigation,
    document: document,
    imageUrlPolicy: imageUrlPolicy,
    allowHttpImages: allowHttpImages,
  );

  /// The [UiRenderContext] mounted by the nearest renderer or host scope.
  ///
  /// A renderer mounts the context it renders with through [mount], so a
  /// widget below the rendered tree (an interactive callback, a slot) reads
  /// the same wiring the builders received instead of reaching for ambient
  /// state. Throws a [FlutterError] when there is no scope above [context].
  static UiRenderContext of(BuildContext context) =>
      ZfaScope.of<UiRenderContext>(context);

  /// The [UiRenderContext] mounted by the nearest scope, if any.
  static UiRenderContext? maybeOf(BuildContext context) =>
      ZfaScope.maybeOf<UiRenderContext>(context);

  /// Mounts this context for [child]'s subtree through a `ZfaScope`.
  Widget mount(Widget child) =>
      ZfaScope<UiRenderContext>(value: this, child: child);

  /// The presentation controller the screen dispatches through.
  ///
  /// The concrete feature controller is a subtype of this view (Dart
  /// generics are covariant), so a host passes its own controller without
  /// erasing it at the call site.
  final ZfaController<Object, ZorphyIntentBase, Object> controller;

  /// The reactive normalized entity store the screen reads from.
  final ZfaStore store;

  /// The registry that resolves every node to its widget builder.
  final ZfaWidgetRegistry registry;

  /// The reactive binding resolver a bound node reads through, when the host
  /// supplied one.
  ///
  /// A builder that finds it absent renders its static value instead: a
  /// binding is an optimization of a leaf, never a requirement for rendering
  /// the tree.
  final ZfaBindingResolver? resolver;

  /// The two-way `ui:<jsonPointer>` lenses a form node reads and writes,
  /// when the host supplied them.
  ///
  /// A builder that finds it absent (or the pointer unregistered) renders the
  /// node read-only from its static props instead of failing.
  final ZfaUiStateBinder? uiState;

  /// The declarative intent dispatcher interactive nodes submit through,
  /// when the host supplied one.
  ///
  /// It carries the intent codec registry and the controller surface, so a
  /// button neither decodes wire payloads itself nor reaches for a controller.
  final UiActionDispatcher? actions;

  /// The host's navigation capability, when the tree is rendered under a
  /// router (Oracle Guardrail 4).
  ///
  /// It is optional on purpose: a slice preview and an isolated widget test
  /// render without one. A navigation action that fires while it is null
  /// fails deterministically through the dispatcher outcome (a
  /// [BoundaryViolationFailure]) instead of throwing or being dropped, and a
  /// tree that never navigates renders identically either way.
  final ZfaNavigationPort? navigation;

  /// The document being rendered, when the entry point received one.
  ///
  /// A renderer built straight from a node tree has no document; builders
  /// that need the screen's local parameters must handle its absence.
  final UiScreenDocument? document;

  /// The zuraffa runtime container this context renders against, when the
  /// host mounted one through [ZfaScope].
  ///
  /// ZuraffaApp scopes the container a ZuraffaAppRunner bootstrapped, so a
  /// node builder resolves the same registry and store the app runtime owns
  /// instead of a parallel runtime (arrrrny/zuraffa_ui#186).
  final ZfaContainer? runtime;

  /// The host's policy for fetching remote images, when it supplied one.
  ///
  /// When null (the default) an image URL is fetchable only when it is an
  /// absolute `https:` URI with a non-empty host, or an `http:` URI with a
  /// non-empty host when [allowHttpImages] is set. A host-supplied policy
  /// decides per URL and replaces the default entirely (see the image display
  /// builder in the display renderers).
  final ImageUrlPolicy? imageUrlPolicy;

  /// Whether the default image policy also accepts plain `http:` URLs.
  ///
  /// Off by default (`https:` only) so an untrusted document cannot drive a
  /// cleartext fetch; a host that serves images over HTTP opts in here or
  /// supplies [imageUrlPolicy] for a finer rule.
  final bool allowHttpImages;

  /// The document's initial local parameters, empty when there is none.
  ///
  /// An unmodifiable view: a builder may read a parameter, but mutating it
  /// in place would silently corrupt the document's `==`/`hashCode` while a
  /// Set or Map already holds it.
  ///
  /// The view is cached: a fresh [UnmodifiableMapView] per read would be a new
  /// object every time, defeating every identity-keyed frame cache downstream
  /// (`identical(params, previous)` was always false).
  Map<String, Object?> get localParams =>
      _cachedLocalParams ??= UnmodifiableMapView(
        document?.initialLocalParams ?? const <String, Object?>{},
      );

  Map<String, Object?>? _cachedLocalParams;

  /// The resolver a builder reads bindings through.
  ///
  /// The host's [resolver] when it supplied one; otherwise a resolver scoped to
  /// this context, so a document-less harness still resolves `store:` bindings
  /// instead of minting an empty resolver per read. It is cached for the
  /// context's lifetime, so the documents and preview signals it owns are
  /// reused across builds.
  ZfaBindingResolver get bindingResolver => resolver ?? _documentResolver;

  /// The document-scoped resolver: a [ZfaBindingResolver] over this context's
  /// store and the document's own inline JSON, created on first use. A host
  /// resolver that does not own `local:` falls back to it.
  ZfaBindingResolver get _documentResolver =>
      _fallbackResolver ??= ZfaBindingResolver(
        owner: this,
        store: store,
        // The document's own inline JSON is what a `local:` binding
        // addresses; reading it through this context keeps a patched
        // document's new parameters visible to every binding that resolves
        // through the fallback.
        localParams: () => localParams,
      );

  ZfaBindingResolver? _fallbackResolver;

  /// The resolver [reference] reads through in a display leaf, a template
  /// span or an `enabledWhen` expression.
  ///
  /// The host's [resolver] owns every scheme when it supplied one — except
  /// `local:`, which the host owns only when it carries its own `localParams`
  /// ([ZfaBindingResolver.hasLocalParams]). Otherwise `local:` falls back to
  /// the document-scoped resolver ([_documentResolver]), which addresses the
  /// document's own inline JSON. Without a host resolver, `local:` resolves
  /// through that same document-scoped resolver and every other scheme stays
  /// unresolved, preserving the contract that a binding without a host
  /// resolver renders its static fallback.
  ZfaBindingResolver? bindingResolverFor(String reference) {
    final host = resolver;
    if (ZfaBindingUri.parse(reference) is ZfaLocalBindingUri) {
      return host != null && host.hasLocalParams ? host : _documentResolver;
    }
    return host;
  }

  /// Hard cap on cached `visibleWhen` expressions.
  ///
  /// Once the cache would exceed it, the least-recently-used entry is evicted
  /// and disposed (releasing its `UiExpression` and `ZfaBoundSignal` bindings),
  /// so live patches that introduce and drop nodes can't grow the cache without
  /// bound (arrrrny/zuraffa_ui#506).
  static const int maxVisibilityEntries = 256;

  /// Compiled `visibleWhen` expressions, one per `(node, source)`, most-recent
  /// last.
  ///
  /// `isNodeVisible` runs for every node on every rebuild. Caching the
  /// expression keeps its bindings alive with it, so the graph grows once per
  /// distinct `(node, source)` instead of once per frame. The cache is a
  /// bounded LRU: on a hit the entry is promoted to most-recent, and when a new
  /// entry would exceed [maxVisibilityEntries] the least-recently-used entry is
  /// evicted and disposed. The cache dies with this context (see [dispose]).
  final LinkedHashMap<(UiNode, String), _CachedVisibility> _visibility =
      LinkedHashMap<(UiNode, String), _CachedVisibility>();

  /// Whether [node] should render, evaluating its `visibleWhen` expression.
  ///
  /// A node with no expression is visible. `ui:` references resolve through
  /// the host's [uiState] lenses (falling back to the document's local
  /// parameters), every other reference through [bindingResolver]; a
  /// malformed or unsatisfiable expression fails closed (hidden), matching the
  /// expression evaluator's contract.
  bool isNodeVisible(UiNode node) {
    final source = node.visibleWhen;
    if (source == null || source.isEmpty) {
      return true;
    }
    final key = (node, source);
    final cached = _visibility[key];
    if (cached != null) {
      // Promote to most-recent so eviction drops the least-recently-used.
      _visibility.remove(key);
      _visibility[key] = cached;
      return cached.expression.value.value;
    }
    final bindings = <ZfaBoundSignal>[];
    final expression = UiExpressionEvaluator(
      owner: this,
      resolve: (reference) {
        if (reference.startsWith('ui:')) {
          final pointer = reference.substring(3);
          final uiState = this.uiState;
          if (uiState != null) return uiState.read(pointer);
          return readJsonPointer(localParams, pointer);
        }
        final bound = bindingResolver.bind(reference);
        bindings.add(bound);
        return bound.value;
      },
    ).compile(source);
    _visibility[key] = _CachedVisibility(expression, bindings);
    _evictOverflow();
    return expression.value.value;
  }

  /// Evicts and disposes least-recently-used entries past
  /// [maxVisibilityEntries] so the cache cannot grow without bound
  /// (arrrrny/zuraffa_ui#506).
  void _evictOverflow() {
    while (_visibility.length > maxVisibilityEntries) {
      final lruKey = _visibility.keys.first;
      final lru = _visibility.remove(lruKey);
      lru?.dispose();
    }
  }

  /// The compiled `visibleWhen` expressions currently cached.
  ///
  /// Exposed for the dispose regression test: a disposed context must have
  /// torn down every computed it minted, so reading one throws.
  @visibleForTesting
  List<UiExpression> get cachedVisibilityExpressions =>
      List<UiExpression>.unmodifiable(
        _visibility.values.map((cached) => cached.expression),
      );

  /// Releases the nodes this context minted into the reactive graph.
  ///
  /// Drops the cached visibility bindings and computeds, and the fallback
  /// resolver it owns. A host-supplied [resolver] is left alone: its owner
  /// disposes it.
  void dispose() {
    for (final cached in _visibility.values) {
      cached.dispose();
    }
    _visibility.clear();
    _fallbackResolver?.dispose();
    _fallbackResolver = null;
  }

  /// Renders [node] through [registry], marking it with its contract id.
  Widget render(UiNode node) => registry.build(this, node);
}

/// Decides whether a string may be fetched as a remote image.
///
/// Return true to fetch and render the image, false to render the
/// unavailable placeholder instead. The default policy (when
/// UiRenderContext.imageUrlPolicy is null) accepts absolute `https:` URLs
/// with a non-empty host, plus `http:` URLs when the host allows them.
typedef ImageUrlPolicy = bool Function(String src);

/// One cached `visibleWhen` expression and the signals it minted.
final class _CachedVisibility {
  _CachedVisibility(this.expression, this.bindings);

  final UiExpression expression;
  final List<ZfaBoundSignal> bindings;
  bool _disposed = false;

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    for (final bound in bindings) {
      bound.dispose();
    }
    bindings.clear();
    // The expression is minted here (UiExpressionEvaluator.compile) and owned
    // by the context, so this entry disposes it. Both disposals are idempotent,
    // so a caller that already disposed one of them is not double-disposed.
    expression.dispose();
  }
}

/// The collection row a subtree renders inside, exposed to nested markers.
///
/// A collection renderer scopes every row in this inherited widget, so a
/// template marker that repeats once per row still reports a unique identity:
/// its contract id is qualified as `<contractId>[<rowPrefix>]`. Nested
/// collections compose their prefixes (`outer/inner`), so two rows of an
/// inner list are distinguishable even when both outer rows render one.
///
/// [rowKey] is the nearest row's principal key and [templateContractId] the
/// unqualified id of the collection that owns the row, which is what an X-Ray
/// consumer reads to map a captured element back to its template.
class ZfaRowScopeData extends InheritedWidget {
  /// Scopes [child] to one collection row.
  const ZfaRowScopeData({
    super.key,
    required this.rowPrefix,
    required this.rowKey,
    required this.templateContractId,
    required super.child,
  });

  /// The composed row address: the row identities from the outermost
  /// collection down to the nearest one, joined with `/`.
  final String rowPrefix;

  /// The nearest row's principal key.
  final String rowKey;

  /// The unqualified contract id of the collection owning the nearest row,
  /// or `null` when no collection owns it.
  final String? templateContractId;

  /// The nearest row scope, or `null` outside a collection row.
  static ZfaRowScopeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ZfaRowScopeData>();

  @override
  bool updateShouldNotify(ZfaRowScopeData oldWidget) =>
      rowPrefix != oldWidget.rowPrefix ||
      rowKey != oldWidget.rowKey ||
      templateContractId != oldWidget.templateContractId;
}

/// Marks the subtree of one rendered [UiNode] with its stable contract id.
///
/// The marker is the test-facing identity of a node: widget tests and the
/// inspector find a node by [contractId] instead of by the concrete widget a
/// builder happened to choose, so a builder can change its Flutter widget
/// without breaking every assertion. The same id is exposed as the semantics
/// `identifier`, which makes the node discoverable in the accessibility tree
/// as well.
///
/// The registry wraps every node it renders in a marker, including the
/// fallbacks for unknown node types and unknown slots.
class ZfaContractMarker extends StatelessWidget {
  /// Creates a marker around [child] for [contractId].
  const ZfaContractMarker({
    super.key,
    required this.contractId,
    required this.child,
    this.node,
    this.templateContractId,
    this.rowKey,
  });

  /// The stable component-contract identity of the marked node.
  ///
  /// Inside a [ZfaRowScopeData] this is the *template* id; the identity the
  /// marker reports is row-qualified by [resolvedContractId].
  final String contractId;

  /// The AST node this marker wraps, when the registry created it.
  ///
  /// The X-Ray element capture reads it to keep the node's static metadata
  /// (node type, `visibleWhen`, slot identity) alongside the live element
  /// values. A marker created outside the registry carries no node.
  final UiNode? node;

  /// The unqualified template id of the owning collection, for a row marker
  /// or a marker inside a row.
  final String? templateContractId;

  /// The nearest row's principal key, for a row marker or a marker in a row.
  final String? rowKey;

  /// The rendered node.
  final Widget child;

  /// The identity this marker reports under [row].
  ///
  /// A row marker ([rowKey] set) already carries its qualified id and is
  /// answered as-is; a marker inside a row is qualified with the row prefix.
  /// Release builds have no X-Ray surface, so the row lookup and the
  /// qualification are const-folded away there.
  String resolvedContractId(ZfaRowScopeData? row) {
    if (kReleaseMode || rowKey != null || row == null) return contractId;
    return '$contractId[${row.rowPrefix}]';
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      explicitChildNodes: true,
      identifier: resolvedContractId(
        kReleaseMode ? null : ZfaRowScopeData.maybeOf(context),
      ),
      child: child,
    );
  }
}
