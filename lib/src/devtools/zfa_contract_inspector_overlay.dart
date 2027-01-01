library;

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_uri.dart';
import 'package:zuraffa_ui/src/binding/zfa_ui_state_binder.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_actions.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_element.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_seam.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_tree.dart';
part 'zfa_contract_inspector_overlay/zfa_inspector_binding.dart';

/// `contractId` badges and a tap-to-inspect metadata panel.
///
/// The overlay is a no-op outside debug builds: its subtree is built inside an
/// `assert`, so a release build renders [child] alone and the compiler can
/// tree-shake every inspection class and payload snapshot. [enabled] turns the
/// overlay off in a debug build as well (widget tests, golden runs).
///
/// ```dart
/// ZfaContractInspectorOverlay(
///   root: document.root,
///   uiState: uiStateBinder,
///   child: UiScreenRenderer.fromDocument(document, …),
/// )
/// ```
class ZfaContractInspectorOverlay extends StatefulWidget {
  /// Creates an inspector overlay around [child] for the tree under [root].
  const ZfaContractInspectorOverlay({
    super.key,
    required this.child,
    required this.root,
    this.enabled = true,
    this.uiState,
    this.resolver,
    this.includePayloads = false,
  });

  /// The key of the inspect-mode toggle.
  static const Key toggleKey = ValueKey<String>('zfa-inspector-toggle');

  /// The key of the details panel.
  static const Key detailsKey = ValueKey<String>('zfa-inspector-details');

  /// Whether this build carries the overlay at all.
  static bool get isEnabledInThisBuild => kDebugMode;

  /// The rendered content the overlay annotates.
  final Widget child;

  /// The node tree [child] was rendered from.
  final UiNode root;

  /// Whether the overlay may appear in this debug build.
  final bool enabled;

  /// The two-way `ui:` lenses bound nodes read through, when the host has one.
  final ZfaUiStateBinder? uiState;

  /// The reactive binding resolver bound nodes read through, when the host
  /// has one.
  final ZfaBindingResolver? resolver;

  /// Whether non-secret payload values are exposed in the details panel.
  final bool includePayloads;

  @override
  State<ZfaContractInspectorOverlay> createState() =>
      _ZfaContractInspectorOverlayState();
}

final class _ZfaContractInspectorOverlayState
    extends State<ZfaContractInspectorOverlay> {
  bool _inspect = true;
  ZfaContractInspection? _selected;

  /// The X-Ray probe this overlay installs while mounted, in debug/profile
  /// builds only. Release builds const-fold the branch away.
  ZfaXrayProbe? _xrayProbe;

  String _xrayLocale = 'und';
  TextDirection? _xrayTextDirection;

  @override
  void initState() {
    super.initState();
    if (!kReleaseMode) {
      _xrayProbe = ZfaXrayProbe(
        surface: ZfaXraySurface.overlay,
        capture: _captureXrayTree,
        actions: ZfaXrayElementActionHandler(() => context as Element),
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

  /// Captures the mounted element tree for the X-Ray seam.
  ///
  /// The overlay has no render context of its own, so a node with a
  /// `visibleWhen` expression is evaluated by the seam's best available
  /// evaluator (the live render context of the renderer mounted around the
  /// same tree); without one the expression is recorded with the static
  /// fallback visibility.
  ZfaXrayTreeSnapshot _captureXrayTree() {
    if (!mounted) return ZfaXrayTreeSnapshot.empty();
    return ZfaXrayElementCapture.capture(
      context as Element,
      context: ZfaXrayCaptureContext(
        locale: _xrayLocale,
        textDirection: _xrayTextDirection,
        isVisible: ZfaXraySeam.visibilityEvaluator,
      ),
    );
  }

  @override
  void dispose() {
    final probe = _xrayProbe;
    if (probe != null) {
      ZfaXraySeam.uninstall(probe);
      _xrayProbe = null;
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var result = widget.child;
    assert(() {
      if (!kDebugMode || !widget.enabled) return true;
      result = _debugBuild();
      return true;
    }());
    return result;
  }

  Widget _debugBuild() {
    final nodes = _walk(widget.root).toList(growable: false);
    final selected = _selected;
    return Stack(
      children: <Widget>[
        widget.child,
        Positioned(
          top: 0,
          left: 0,
          bottom: 0,
          child: SafeArea(
            right: false,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _toggleButton(),
                  if (_inspect)
                    for (final node in nodes) _badge(node),
                ],
              ),
            ),
          ),
        ),
        if (_inspect && selected != null)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: _detailsPanel(selected),
            ),
          ),
      ],
    );
  }

  Widget _toggleButton() => GestureDetector(
    key: ZfaContractInspectorOverlay.toggleKey,
    onTap: () => setState(() => _inspect = !_inspect),
    child: _chip(
      _inspect ? 'INSPECT OFF' : 'INSPECT ON',
      background: const Color(0xFF1E88E5),
    ),
  );

  Widget _badge(UiNode node) => GestureDetector(
    key: ValueKey<String>('zfa-inspector-badge-${node.contractId}'),
    onTap: () => setState(() {
      _selected = ZfaContractInspection.inspect(
        node,
        uiState: widget.uiState,
        resolver: widget.resolver,
        includePayloads: widget.includePayloads,
      );
    }),
    child: _chip(node.contractId, background: const Color(0xCCFFFFFF)),
  );

  Widget _chip(String label, {required Color background}) => Container(
    margin: const EdgeInsets.only(bottom: 2),
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    color: background,
    child: Text(
      label,
      style: const TextStyle(
        color: Color(0xFF000000),
        fontSize: 11,
        decoration: TextDecoration.none,
      ),
    ),
  );

  Widget _detailsPanel(ZfaContractInspection inspection) => Container(
    key: ZfaContractInspectorOverlay.detailsKey,
    color: const Color(0xF0000000),
    padding: const EdgeInsets.all(8),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (final line in inspection.describe())
          Text(
            line,
            style: const TextStyle(
              color: Color(0xFFFFFFFF),
              fontSize: 11,
              decoration: TextDecoration.none,
            ),
          ),
      ],
    ),
  );
}

/// Every node of [root] in pre-order.
///
/// The walk switches over the sealed branches and reads typed getters: no
/// reflection and no runtime property map ever touches a node.
Iterable<UiNode> _walk(UiNode root) sync* {
  yield root;
  switch (root) {
    case final LayoutUiNode layout:
      for (final child in layout.children) {
        yield* _walk(child);
      }
      if (layout is ZfaResponsiveScaffoldNode) {
        for (final slot in <UiNode?>[
          layout.appBar,
          layout.body,
          layout.bottomBar,
          layout.drawer,
          layout.rail,
        ]) {
          if (slot != null) yield* _walk(slot);
        }
      }
    case final CollectionUiNode collection:
      for (final item in collection.items) {
        yield* _walk(item);
      }
      final template = collection.itemTemplate;
      if (template != null) yield* _walk(template);
    case final AsyncBoundaryUiNode asyncBoundary:
      for (final slot in <UiNode?>[
        asyncBoundary.loadingNode,
        asyncBoundary.errorNode,
        asyncBoundary.contentNode,
      ]) {
        if (slot != null) yield* _walk(slot);
      }
    case DisplayUiNode() || InteractiveUiNode() || SlotUiNode():
      break;
  }
}
