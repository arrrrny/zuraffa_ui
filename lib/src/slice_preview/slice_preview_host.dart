// The real Flutter host a slice preview runs in (ZUI-021).
//
// It mounts the v8 [UiScreenRenderer] for exactly one resolved route, under
// the ambient widgets a Flutter widget test needs, with the store, bindings,
// intent dispatcher and registry the caller supplied. It never reads a global
// container and it installs nothing the slice did not declare: an unknown
// route renders a structured diagnostic card instead of a blank screen.

import 'package:flutter/widgets.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';

import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/binding/zfa_ui_state_binder.dart';
import 'package:zuraffa_ui/src/dispatch/ui_action_dispatcher.dart';
import 'package:zuraffa_ui/src/registry/zfa_widget_registry.dart';
import 'package:zuraffa_ui/src/slice_preview/slice_preview_diagnostic.dart';
import 'package:zuraffa_ui/src/slice_preview/slice_preview_resolver.dart';
import 'package:zuraffa_ui/src/theme/data.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';
import 'package:zuraffa_ui/src/widgets/ui_screen_renderer.dart';

/// The Flutter host for one resolved slice-preview route.
class SlicePreviewHost extends StatelessWidget {
  /// Creates a host.
  const SlicePreviewHost({
    required this.resolution,
    required this.route,
    required this.controller,
    required this.store,
    this.registry,
    this.bindingResolver,
    this.uiState,
    this.actions,
    this.navigation,
    this.theme,
    this.textDirection = TextDirection.ltr,
    super.key,
  });

  /// The resolved routes and diagnostics.
  final SlicePreviewResolution resolution;

  /// The route to render; it must be one the slice declared.
  final String route;

  /// The presentation controller handed to every node builder.
  final ZfaController<Object, ZorphyIntentBase, Object> controller;

  /// The isolated reactive store for this preview.
  final ZfaStore store;

  /// The widget registry, defaulting to the built-in registry.
  final ZfaWidgetRegistry? registry;

  /// The reactive binding resolver.
  final ZfaBindingResolver? bindingResolver;

  /// The two-way UI state binder.
  final ZfaUiStateBinder? uiState;

  /// The typed intent dispatcher.
  final UiActionDispatcher? actions;

  /// The host's navigation capability.
  ///
  /// Optional (Oracle Guardrail 4): a slice preview renders without a router,
  /// and a navigation action fired in a preview then reports a
  /// [BoundaryViolationFailure] through the dispatcher instead of crashing.
  final ZfaNavigationPort? navigation;

  /// The theme, defaulting to the built-in theme data.
  final ShadThemeData? theme;

  /// The text direction.
  final TextDirection textDirection;

  /// The diagnostics that block [route], if any.
  List<SlicePreviewDiagnostic> get routeDiagnostics =>
      resolution.diagnosticsFor(route);

  @override
  Widget build(BuildContext context) {
    final resolved = resolution.route(route);
    final diagnostics = routeDiagnostics;
    final Widget child;
    if (resolved == null ||
        diagnostics.any((diagnostic) => diagnostic.isError)) {
      child = _SlicePreviewDiagnosticCard(
        route: route,
        diagnostics: diagnostics,
      );
    } else {
      child = UiScreenRenderer.fromDocument(
        resolved.document,
        controller: controller,
        store: store,
        registry: registry,
        resolver: bindingResolver,
        uiState: uiState,
        actions: actions,
        navigation: navigation,
      );
    }
    return Directionality(
      textDirection: textDirection,
      child: MediaQuery(
        data: const MediaQueryData(),
        child: ShadTheme(
          data: theme ?? ShadThemeData(),
          child: Overlay(
            initialEntries: <OverlayEntry>[
              OverlayEntry(builder: (context) => child),
            ],
          ),
        ),
      ),
    );
  }
}

/// A redacted, structured card for a route that could not be installed.
class _SlicePreviewDiagnosticCard extends StatelessWidget {
  const _SlicePreviewDiagnosticCard({
    required this.route,
    required this.diagnostics,
  });

  final String route;
  final List<SlicePreviewDiagnostic> diagnostics;

  @override
  Widget build(BuildContext context) {
    final lines = diagnostics.isEmpty
        ? <String>['route "$route" is not declared by this slice']
        : <String>[
            for (final diagnostic in diagnostics)
              '${diagnostic.code.name} at ${diagnostic.path}',
          ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (final line in lines) Text(line),
      ],
    );
  }
}
