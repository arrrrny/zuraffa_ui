// Internal ownership helpers shared by the Shad* component states so FocusNode
// and controller ownership are standardized in one place instead of being
// hand-rolled (and divergent) per widget. See issue #526; the transition rule
// mirrors the pattern in lib/src/components/button/shad_button_state.dart.
import 'package:flutter/widgets.dart';

/// Owns a [FocusNode] that may be supplied from outside (external) or created
/// by the owning state (internal).
///
/// The state exposes [externalFocusNode] (the widget-provided node, or null
/// when the state owns one) and may observe focus changes through
/// [onFocusNodeChanged]. The mixin standardizes `initState`, `didUpdateWidget`
/// (via [syncFocusNodeOwner]) and `dispose` so that:
///  - an external node is never disposed by the state;
///  - an internal node is disposed when it stops being used (handover to an
///    external node);
///  - the focus listener follows the effective node on every identity change,
///    so an external->external swap moves it instead of leaking it;
///  - the state never crashes on an external->null handover.
///
/// A component that only needs ownership bookkeeping (and does not rebuild on
/// focus) sets [observesFocusChanges] to false; the ownership reconciliation
/// still runs on every transition.
mixin ShadFocusNodeOwnerMixin<W extends StatefulWidget> on State<W> {
  FocusNode? _ownedFocusNode;

  /// The widget-provided focus node, or null when this state owns one.
  FocusNode? get externalFocusNode;

  /// Whether to observe focus changes through [onFocusNodeChanged].
  bool get observesFocusChanges => true;

  /// Creates a fresh internal node. Override for flags such as
  /// `canRequestFocus`.
  FocusNode createOwnedFocusNode() => FocusNode();

  /// Applied to the internal node when it is created (never to an external
  /// node), e.g. to keep `canRequestFocus` in sync with `readOnly`.
  void configureOwnedFocusNode(FocusNode node) {}

  /// Called when the effective node's focus changes (when
  /// [observesFocusChanges]).
  void onFocusNodeChanged() {}

  /// The effective focus node: the widget-provided one, else the owned one.
  FocusNode get focusNode => externalFocusNode ?? _ownedFocusNode!;

  /// The currently-owned internal node, if any (null when external).
  FocusNode? get ownedFocusNode => _ownedFocusNode;

  void _onFocusChange() => onFocusNodeChanged();

  @override
  void initState() {
    super.initState();
    if (externalFocusNode == null) {
      _ownedFocusNode = createOwnedFocusNode();
      configureOwnedFocusNode(_ownedFocusNode!);
    }
    if (observesFocusChanges) focusNode.addListener(_onFocusChange);
  }

  /// Re-derives ownership after the widget updated.
  ///
  /// [previousExternal] is the previous widget's external focus node (null when
  /// the previous widget had none, i.e. the state owned the node). Detaches
  /// from the old effective node, disposes the old internal node when it was
  /// owned *and the widget handed off to an external node*, creates a new
  /// internal node when the new one is external-less *after such a handover*,
  /// and attaches to the new effective node — so the listener always follows
  /// the effective node and nothing leaks or double-disposes. An
  /// internal→internal rebuild (both null) reuses the live node: a rebuild is
  /// not a handover, and disposing it here would drop focus on every parent
  /// rebuild (#597).
  void syncFocusNodeOwner(FocusNode? previousExternal) {
    final oldNode = previousExternal ?? _ownedFocusNode;
    if (oldNode == externalFocusNode) return; // identity unchanged
    if (previousExternal == null &&
        externalFocusNode == null &&
        _ownedFocusNode != null) {
      return; // still internal and the same node — nothing to reconcile
    }
    if (observesFocusChanges) oldNode?.removeListener(_onFocusChange);
    if (previousExternal == null && _ownedFocusNode != null) {
      _ownedFocusNode!.dispose();
      _ownedFocusNode = null;
    }
    if (externalFocusNode == null && _ownedFocusNode == null) {
      _ownedFocusNode = createOwnedFocusNode();
      configureOwnedFocusNode(_ownedFocusNode!);
    }
    if (observesFocusChanges) focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    if (observesFocusChanges) {
      (externalFocusNode ?? _ownedFocusNode)?.removeListener(_onFocusChange);
    }
    _ownedFocusNode?.dispose();
    _ownedFocusNode = null;
    super.dispose();
  }
}

/// A resource (controller, etc.) the owning state may borrow from outside or
/// create and own locally.
///
/// Borrowed resources are never disposed here; owned ones are released by
/// [disposeIfOwned]. The live owned instance is reused across rebuilds so a
/// controller keeps its state (this preserves the fixed #517 "never dispose an
/// external controller" semantics and slider value/state across rebuilds).
class OwnedResource<T> {
  OwnedResource({required this.disposer});

  final void Function(T) disposer;

  T? _resource;
  bool _owns = false;

  T? get resource => _resource;
  bool get ownsResource => _owns;

  /// Binds [external] when non-null (borrowed — never disposed here) or
  /// creates and owns a fresh [create] result. Reuses the current owned
  /// instance when still internal and owned, so state survives rebuilds.
  T adopt(T? external, T Function() create) {
    if (external != null) {
      if (_owns) {
        final owned = _resource;
        if (owned != null) disposer(owned);
        _owns = false;
      }
      _resource = external;
    } else if (_owns && _resource != null) {
      // Still internal and owned: reuse the live instance (preserves state).
    } else {
      _resource = create();
      _owns = true;
    }
    final resource = _resource;
    if (resource == null) {
      throw StateError('OwnedResource.adopt: unbound resource');
    }
    return resource;
  }

  /// Releases the resource only when this owner created it; a borrowed
  /// external resource is left to its owner.
  void disposeIfOwned() {
    if (_owns) {
      final resource = _resource;
      if (resource != null) disposer(resource);
    }
    _resource = null;
    _owns = false;
  }
}
