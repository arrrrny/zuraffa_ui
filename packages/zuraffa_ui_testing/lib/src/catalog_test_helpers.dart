// Shared catalog test helpers (ZUI-019).
//
// The visual driver, the accessibility matrix and the consumer-contract suite
// all walk the same showcase document, patch it, and drive it through the same
// live-renderer doubles. Keeping one copy here stops those copies from drifting
// apart as the renderer grows new node kinds.

import 'dart:async';
import 'dart:convert';

import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';

import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';

/// Every node of [node]'s subtree, slots and templates included.
Iterable<UiNode> walkUiNodes(UiNode node) sync* {
  yield node;
  if (node is LayoutUiNode) {
    for (final child in node.children) {
      yield* walkUiNodes(child);
    }
    if (node is ZfaResponsiveScaffoldNode) {
      for (final slot in <UiNode?>[
        node.appBar,
        node.body,
        node.bottomBar,
        node.drawer,
        node.rail,
      ]) {
        if (slot != null && !node.children.contains(slot)) {
          yield* walkUiNodes(slot);
        }
      }
    }
  } else if (node is AsyncBoundaryUiNode) {
    for (final template in <UiNode?>[
      node.loadingNode,
      node.errorNode,
      node.contentNode,
    ]) {
      if (template != null) yield* walkUiNodes(template);
    }
  } else if (node is CollectionUiNode) {
    for (final item in node.items) {
      yield* walkUiNodes(item);
    }
    final template = node.itemTemplate;
    if (template != null) yield* walkUiNodes(template);
  }
}

/// The same document as [catalog] with the text node [contractId] replaced.
///
/// Fails closed: an empty [contractId], or one that does not name a node in
/// [catalog], throws a [StateError] instead of silently returning the document
/// unchanged, so a typo'd or absent contract id can never pass as a no-op.
UiScreenDocument catalogWithText(
  UiScreenDocument catalog,
  String contractId,
  String text,
) {
  if (contractId.isEmpty) {
    throw StateError('catalogWithText: contractId must not be empty');
  }
  final wire = jsonDecode(jsonEncode(catalog.toWire())) as Map<String, Object?>;
  var matched = false;
  void walk(Object? node) {
    if (node is Map<String, Object?>) {
      if (node['contractId'] == contractId) {
        node['text'] = text;
        matched = true;
      }
      node.values.forEach(walk);
    } else if (node is List<Object?>) {
      node.forEach(walk);
    }
  }

  walk(wire);
  if (!matched) {
    throw StateError(
      'catalogWithText: contractId "$contractId" not found in catalog',
    );
  }
  final decoded = UiScreenDocument.fromWire(wire);
  return switch (decoded) {
    BoundaryOk<UiScreenDocument>(:final value) => value,
    BoundaryErr<UiScreenDocument>(:final violations) => throw StateError(
      'patched catalog rejected: ${violations.first.path}',
    ),
  };
}

/// A live-patch link a test pushes frames through.
final class TestPatchLink implements ZfaLink<UiScreenDocument> {
  final StreamController<ZorphyPatch<UiScreenDocument>> _controller =
      StreamController<ZorphyPatch<UiScreenDocument>>();

  @override
  Stream<ZorphyPatch<UiScreenDocument>> get patches => _controller.stream;

  @override
  Future<void> send(ZorphyPatch<UiScreenDocument> patch) async =>
      _controller.add(patch);

  @override
  Future<void> close() async {
    unawaited(_controller.close());
  }
}

/// The smallest real controller: the live renderer never dispatches.
final class NoopZfaController
    extends ZfaController<Object, ZorphyIntentBase, Object> {
  NoopZfaController() : _state = ZfaSignal<Object>(Object(), Object());

  final ZfaSignal<Object> _state;
  bool _disposed = false;

  @override
  ZfaSignal<Object> get state => _state;

  @override
  Future<Result<Object?, AppFailure>> dispatch(
    ZorphyIntentBase intent,
    ZfaContext ctx,
  ) async => throw UnimplementedError();

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _state.dispose();
  }
}
