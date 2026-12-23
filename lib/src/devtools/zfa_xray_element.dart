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

/// The inherited state of one position in the walk.
@immutable
final class _Scope {
  const _Scope({this.row, this.layer = 'root'});

  final ZfaRowScopeData? row;
  final String layer;

  _Scope withRow(ZfaRowScopeData value) => _Scope(row: value, layer: layer);

  _Scope withLayer(String value) => _Scope(row: row, layer: value);
}

/// Walks elements once, building one snapshot per marker (and per overlay
/// entry).
final class _ElementWalker {
  _ElementWalker(this.context);

  final ZfaXrayCaptureContext context;

  /// Pre-order counter naming captured semantic leaves.
  int _leafIndex = 0;

  /// The element behind each captured node id, recorded by the same walk.
  final Map<String, Element> _elementsById = <String, Element>{};

  /// The element whose captured node matches [contractId] or
  /// [semanticsLabel]: an exact id first, then a row-scoped id, then a label.
  Element? elementFor(
    Element element, {
    String? contractId,
    String? semanticsLabel,
  }) {
    ZfaXrayNodeSnapshot? rowScoped;
    ZfaXrayNodeSnapshot? byLabel;
    for (final node in _flatten(childrenOf(element, const _Scope()))) {
      if (contractId != null) {
        if (node.contractId == contractId) {
          return _elementsById[node.contractId];
        }
        if (rowScoped == null && node.contractId.startsWith('$contractId[')) {
          rowScoped = node;
        }
      }
      if (semanticsLabel != null &&
          byLabel == null &&
          node.semanticsLabel == semanticsLabel) {
        byLabel = node;
      }
    }
    final match = rowScoped ?? byLabel;
    return match == null ? null : _elementsById[match.contractId];
  }

  static Iterable<ZfaXrayNodeSnapshot> _flatten(
    Iterable<ZfaXrayNodeSnapshot> nodes,
  ) sync* {
    for (final node in nodes) {
      yield node;
      yield* _flatten(node.children);
    }
  }

  /// The marker nodes found at or under [element], in pre-order.
  List<ZfaXrayNodeSnapshot> childrenOf(Element element, _Scope scope) {
    final found = <ZfaXrayNodeSnapshot>[];
    _visit(element, scope, found);
    return found;
  }

  void _visit(
    Element element,
    _Scope inherited,
    List<ZfaXrayNodeSnapshot> out,
  ) {
    if (!element.debugIsActive) return;
    var current = inherited;
    final widget = element.widget;
    if (widget is ZfaRowScopeData) {
      current = current.withRow(widget);
    }
    if (widget is ZfaContractMarker) {
      out.add(_markerSnapshot(element, widget, current));
      return;
    }
    if (widget is Overlay) {
      // Overlay's only child is Flutter's private theatre widget, so the
      // entries are collected from its descendants rather than its direct
      // children. `_OverlayEntryWidget` is private, hence the runtime-type
      // name; the entry's own content is a public OverlayEntry subtree.
      final entries = <Element>[];
      void collect(Element candidate) {
        if (candidate.widget.runtimeType.toString() == '_OverlayEntryWidget') {
          entries.add(candidate);
          return;
        }
        candidate.visitChildren(collect);
      }

      element.visitChildren(collect);
      for (var index = 0; index < entries.length; index++) {
        final entry = entries[index];
        final overlayLayer = current.layer == 'overlay' || index > 0;
        if (overlayLayer) {
          out.add(_overlaySnapshot(entry, index, current));
        } else {
          _visit(entry, current, out);
        }
      }
      return;
    }
    if (widget is OverlayPortal) {
      // A portal paints its overlay child above the page; the trigger and the
      // overlay share the portal element, so the whole portal subtree is
      // reported in the overlay layer.
      final portalScope = current.withLayer('overlay');
      element.visitChildren((child) => _visit(child, portalScope, out));
      return;
    }
    if (current.layer == 'overlay' && _isSemanticLeaf(element)) {
      out.add(_leafSnapshot(element, current));
      return;
    }
    element.visitChildren((child) => _visit(child, current, out));
  }

  /// The marker nodes strictly under [element].
  List<ZfaXrayNodeSnapshot> _descendantsOf(Element element, _Scope scope) {
    final found = <ZfaXrayNodeSnapshot>[];
    element.visitChildren((child) => _visit(child, scope, found));
    return found;
  }

  ZfaXrayNodeSnapshot _markerSnapshot(
    Element element,
    ZfaContractMarker marker,
    _Scope scope,
  ) {
    final row = scope.row;
    final node = marker.node;
    final box = _renderBoxOf(element);
    final bounds = _boundsOf(box);
    final slot = node is SlotUiNode ? node : null;
    final resolvedText = _textsOf(element);
    final contractId = marker.resolvedContractId(row);
    _elementsById.putIfAbsent(contractId, () => element);
    return ZfaXrayNodeSnapshot(
      contractId: contractId,
      nodeType:
          node?.runtimeType.toString() ?? marker.child.runtimeType.toString(),
      semanticsLabel:
          _semanticsLabelOf(element) ?? resolvedText ?? node?.contractId,
      text: _textOf(node),
      value: _valueOf(node),
      resolvedText: resolvedText,
      resolvedValue: _valueOfElement(element),
      visible:
          _isOnstage(element) &&
          (node == null ||
              context.isVisible == null ||
              context.isNodeVisible(node)),
      visibleWhen: node?.visibleWhen,
      enabled: _isEnabled(element),
      hitTestable: box != null && _hitTestable(element, box),
      scrollable: _isScrollable(element),
      layer: scope.layer,
      interactiveActions: _actionsOf(element),
      slotName: slot?.slotName,
      slotParams: slot?.slotParams,
      templateContractId: marker.templateContractId ?? row?.templateContractId,
      rowKey: marker.rowKey ?? row?.rowKey,
      bounds: bounds,
      locale: context.locale,
      textDirection: _directionName(context.textDirection),
      children: _descendantsOf(element, scope),
    );
  }

  ZfaXrayNodeSnapshot _overlaySnapshot(Element entry, int index, _Scope scope) {
    final box = _renderBoxOf(entry);
    final contractId = 'overlay.entry@$index';
    _elementsById.putIfAbsent(contractId, () => entry);
    return ZfaXrayNodeSnapshot(
      contractId: contractId,
      nodeType: 'OverlayEntry',
      semanticsLabel: _semanticsLabelOf(entry),
      resolvedText: _textsOf(entry),
      visible: _isOnstage(entry),
      enabled: true,
      hitTestable: box != null && _hitTestable(entry, box),
      scrollable: _isScrollable(entry),
      layer: 'overlay',
      interactiveActions: _actionsOf(entry),
      bounds: _boundsOf(box),
      locale: context.locale,
      textDirection: _directionName(context.textDirection),
      children: _descendantsOf(entry, scope.withLayer('overlay')),
    );
  }

  /// One readable leaf in the overlay layer: a text or a labelled semantics
  /// node with no contract marker of its own.
  ///
  /// Overlay content is usually plain widgets (menu options, dialog copy),
  /// not `UiNode`s, so without these leaves a captured overlay would only
  /// carry its entry frame. The id is positional and stable for one tree.
  ZfaXrayNodeSnapshot _leafSnapshot(Element element, _Scope scope) {
    final box = _renderBoxOf(element);
    final text = _textsOf(element);
    final contractId = 'overlay.leaf@${_leafIndex++}';
    _elementsById.putIfAbsent(contractId, () => element);
    return ZfaXrayNodeSnapshot(
      contractId: contractId,
      nodeType: element.widget.runtimeType.toString(),
      semanticsLabel: _semanticsLabelOf(element) ?? text,
      resolvedText: text,
      resolvedValue: _valueOfElement(element),
      visible: _isOnstage(element),
      enabled: _isEnabled(element),
      hitTestable: box != null && _hitTestable(element, box),
      layer: scope.layer,
      interactiveActions: _actionsOf(element),
      bounds: _boundsOf(box),
      locale: context.locale,
      textDirection: _directionName(context.textDirection),
    );
  }

  /// Whether [element] is a readable leaf: text, or a labelled semantics node
  /// that wraps no text of its own.
  static bool _isSemanticLeaf(Element element) {
    final widget = element.widget;
    if (widget is Text) return true;
    if (widget is! Semantics) return false;
    final label = widget.properties.label;
    if (label == null || label.isEmpty) return false;
    var hasText = false;
    void visit(Element current) {
      if (hasText) return;
      if (current.widget is Text) {
        hasText = true;
        return;
      }
      current.visitChildren(visit);
    }

    element.visitChildren(visit);
    return !hasText;
  }

  // ---------------------------------------------------------------------
  // Element facts
  // ---------------------------------------------------------------------

  static RenderBox? _renderBoxOf(Element element) {
    final renderObject = element.renderObject;
    if (renderObject is RenderBox && renderObject.hasSize) return renderObject;
    RenderBox? found;
    element.visitChildren((child) {
      if (found != null) return;
      if (!child.debugIsActive) return;
      found = _renderBoxOf(child);
    });
    return found;
  }

  static ZfaXrayBounds? _boundsOf(RenderBox? box) {
    if (box == null || !box.hasSize || !box.attached) return null;
    final origin = box.localToGlobal(Offset.zero);
    return ZfaXrayBounds(
      x: origin.dx,
      y: origin.dy,
      width: box.size.width,
      height: box.size.height,
    );
  }

  static bool _hitTestable(Element element, RenderBox box) {
    final center = box.localToGlobal(box.size.center(Offset.zero));
    final result = BoxHitTestResult();
    WidgetsBinding.instance.hitTestInView(
      result,
      center,
      View.of(element).viewId,
    );
    return result.path.any((entry) => identical(entry.target, box));
  }

  static bool _isOnstage(Element element) {
    var onstage = element.debugIsActive;
    if (!onstage) return false;
    element.visitAncestorElements((ancestor) {
      final widget = ancestor.widget;
      if (widget is Offstage && widget.offstage) {
        onstage = false;
        return false;
      }
      return true;
    });
    return onstage;
  }

  static bool _isEnabled(Element element) {
    var enabled = true;
    void visit(Element current) {
      final widget = current.widget;
      if (widget is AbsorbPointer && widget.absorbing) enabled = false;
      if (widget is IgnorePointer && widget.ignoring) enabled = false;
      if (!enabled) return;
      current.visitChildren(visit);
    }

    visit(element);
    return enabled;
  }

  static bool _isScrollable(Element element) {
    if (element.findAncestorWidgetOfExactType<Scrollable>() != null) {
      return true;
    }
    var scrollable = false;
    void visit(Element current) {
      if (scrollable) return;
      if (current.widget is Scrollable) {
        scrollable = true;
        return;
      }
      current.visitChildren(visit);
    }

    visit(element);
    return scrollable;
  }

  /// The displayed text of [element]'s subtree, in paint order.
  ///
  /// A `Text` and the `RichText` it builds would both answer, so identical
  /// neighbours are collapsed; two genuinely repeated values (two rows both
  /// reading `1`) stay because they are not adjacent.
  static String? _textsOf(Element element) {
    final parts = <String>[];
    void add(String? text) {
      if (text == null || text.isEmpty) return;
      if (parts.isNotEmpty && parts.last == text) return;
      parts.add(text);
    }

    void visit(Element current) {
      final widget = current.widget;
      if (widget is EditableText) {
        add(widget.controller.text);
      } else if (widget is Text) {
        add(widget.data ?? widget.textSpan?.toPlainText());
      } else if (widget is RichText) {
        add(widget.text.toPlainText());
      }
      current.visitChildren(visit);
    }

    visit(element);
    return parts.isEmpty ? null : parts.join(' ');
  }

  static Object? _valueOfElement(Element element) {
    Object? value;
    void visit(Element current) {
      if (value != null) return;
      final widget = current.widget;
      if (widget is EditableText) {
        value = widget.controller.text;
      } else if (widget is Semantics) {
        final candidate = widget.properties.value;
        if (candidate != null && candidate.isNotEmpty) value = candidate;
      }
      if (value != null) return;
      current.visitChildren(visit);
    }

    visit(element);
    return value;
  }

  static String? _semanticsLabelOf(Element element) {
    String? label;
    void visit(Element current) {
      if (label != null) return;
      final widget = current.widget;
      if (widget is Semantics) {
        final candidate = widget.properties.label;
        if (candidate != null && candidate.isNotEmpty) {
          label = candidate;
          return;
        }
      }
      current.visitChildren(visit);
    }

    visit(element);
    return label;
  }

  /// The actions [element]'s subtree supports, in a fixed order.
  static List<String> _actionsOf(Element element) {
    final actions = <String>{};
    void visit(Element current) {
      final widget = current.widget;
      if (widget is EditableText) {
        actions.add('enterText');
        if (widget.onSubmitted != null) actions.add('submit');
      } else if (widget is GestureDetector) {
        if (widget.onTap != null) actions.add('tap');
        if (widget.onLongPress != null) actions.add('longPress');
        if (widget.onHorizontalDragUpdate != null ||
            widget.onVerticalDragUpdate != null) {
          actions.add('slide');
        }
      } else if (widget is Scrollable) {
        actions.add('scroll');
        actions.add('scrollIntoView');
      } else if (widget is Semantics) {
        final properties = widget.properties;
        if (properties.onTap != null) actions.add('tap');
        if (properties.onLongPress != null) actions.add('longPress');
        if (properties.onIncrease != null || properties.onDecrease != null) {
          actions.add('slide');
        }
        if (properties.toggled != null) actions.add('toggle');
        if (properties.textField == true) actions.add('enterText');
        if (properties.onScrollLeft != null ||
            properties.onScrollRight != null ||
            properties.onScrollUp != null ||
            properties.onScrollDown != null) {
          actions.add('scroll');
        }
      }
      current.visitChildren(visit);
    }

    visit(element);
    const order = <String>[
      'tap',
      'longPress',
      'enterText',
      'submit',
      'toggle',
      'select',
      'slide',
      'scroll',
      'scrollIntoView',
    ];
    return <String>[
      for (final action in order)
        if (actions.contains(action)) action,
    ];
  }
}

String _directionName(TextDirection? direction) => switch (direction) {
  TextDirection.ltr => 'ltr',
  TextDirection.rtl => 'rtl',
  null => 'unknown',
};

String? _textOf(UiNode? node) => switch (node) {
  ZfaTextNode() => node.text,
  ZfaBadgeNode() => node.text,
  ZfaIconNode() => node.text,
  _ => null,
};

Object? _valueOf(UiNode? node) => switch (node) {
  ZfaTextNode() => node.template,
  InteractiveUiNode() => node.bind,
  ZfaPriceTagNode() => node.price,
  ZfaProgressNode() => node.value,
  _ => null,
};
