/// Live Element-tree capture for X-Ray (issue 266).
///
/// The AST capture in `zfa_xray_tree.dart` walks the static [UiNode] tree: it
/// knows every template but none of the rendered values, collapsed rows or
/// overlay entries. This library walks the mounted [Element] tree instead:
///
/// * every [ZfaContractMarker] becomes a node, with its row-qualified id;
/// * overlay entries (dialog, sheet, dropdown, pushed route) become nodes in
///   the `overlay` layer, with real bounds;
/// * native widgets inside a slot marker are folded into that marker's
///   resolved text / value / interactive actions;
/// * each node carries its on-screen bounds, whether it is hit-testable and
///   scrollable, and the actions its subtree supports.
///
/// Everything here is a debug surface: a release-mode capture answers the
/// disabled payload without walking a single element.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_tree.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';

part 'zfa_xray_element/walker.dart';

/// Captures the live Element tree as an X-Ray snapshot.
///
/// The capture starts at `root` but climbs to its nearest [Overlay] ancestor
/// first when there is one: a dialog or sheet is a sibling overlay entry of
/// the surface that opened it, so a capture anchored only at that surface
/// could never see it.
final class ZfaXrayElementCapture {
  const ZfaXrayElementCapture._();

  /// The element a capture anchored at [root] actually starts from.
  ///
  /// A surface mounted under a Navigator climbs to that [Overlay], so its
  /// capture (and the actions addressed against it) sees the dialog or sheet
  /// the surface itself can never be an ancestor of.
  static Element effectiveRoot(Element root) =>
      _overlayAncestorOf(root) ?? root;

  /// The accessibility label the capture reports for [element], or `null`.
  ///
  /// A driver addresses UI by it, so it is the same value the captured node
  /// carries as `semanticsLabel`.
  static String? labelOf(Element element) =>
      _ElementWalker._semanticsLabelOf(element);

  /// Resolves an addressable node id (or semantics label) back to its
  /// element.
  ///
  /// The walk is the same one [capture] runs, so every id a `query` reports
  /// is addressable here, `overlay.entry@N` / `overlay.leaf@N` included. A
  /// row-scoped id is accepted by its template id too, and a semantics label
  /// matches the label the captured node carries.
  static Element? elementFor(
    Element root, {
    String? contractId,
    String? semanticsLabel,
  }) {
    final hasId = contractId != null && contractId.isNotEmpty;
    final hasLabel = semanticsLabel != null && semanticsLabel.isNotEmpty;
    if (!hasId && !hasLabel) return null;
    return _ElementWalker(const ZfaXrayCaptureContext()).elementFor(
      effectiveRoot(root),
      contractId: hasId ? contractId : null,
      semanticsLabel: hasLabel ? semanticsLabel : null,
    );
  }

  /// Captures [root] (and its overlay siblings) under [context].
  static ZfaXrayTreeSnapshot capture(
    Element root, {
    ZfaXrayCaptureContext context = const ZfaXrayCaptureContext(),
  }) {
    final mode = context.mode;
    if (!mode.isEnabled) return ZfaXrayTreeSnapshot.empty(mode: mode);
    final walker = _ElementWalker(context);
    final captured = walker.childrenOf(effectiveRoot(root), const _Scope());
    final rootNode = switch (captured) {
      [final only] => only,
      _ => ZfaXrayNodeSnapshot(
        contractId: 'xray.root',
        nodeType: 'ZfaXrayRoot',
        visible: true,
        enabled: true,
        locale: context.locale,
        textDirection: _directionName(context.textDirection),
        children: captured,
      ),
    };
    return ZfaXrayTreeSnapshot.fromRoot(rootNode, mode: mode);
  }
}

/// The nearest [Overlay] element above [element], or `null`.
Element? _overlayAncestorOf(Element element) {
  Element? found;
  element.visitAncestorElements((ancestor) {
    if (ancestor.widget is Overlay) {
      found = ancestor;
      return false;
    }
    return true;
  });
  return found;
}
