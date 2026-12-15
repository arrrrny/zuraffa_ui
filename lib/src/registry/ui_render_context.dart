import 'dart:collection';

import 'package:flutter/widgets.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';

import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/binding/zfa_ui_state_binder.dart';
import 'package:zuraffa_ui/src/dispatch/ui_action_dispatcher.dart';
import 'package:zuraffa_ui/src/registry/zfa_widget_registry.dart';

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
  });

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
  ZfaBindingResolver get bindingResolver =>
      resolver ??
      (_fallbackResolver ??= ZfaBindingResolver(
        owner: this,
        store: store,
      ));

  ZfaBindingResolver? _fallbackResolver;

  /// Renders [node] through [registry], marking it with its contract id.
  Widget render(UiNode node) => registry.build(this, node);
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
  });

  /// The stable component-contract identity of the marked node.
  final String contractId;

  /// The rendered node.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      explicitChildNodes: true,
      identifier: contractId,
      child: child,
    );
  }
}
