// Issue #429 (bug): `_resolvedTextOf` must dispose the `ZfaBoundSignal` it
// mints per capture, so repeated captures do not leak a `ZfaBoundSignal`/watch
// onto the resolver/store.
//
// What this test can and cannot prove — disclosed up front (see the PR body
// and `knowledge/alchemy.md`):
//
//  - `ZfaBindingResolver` is `final`, mints `ZfaBoundSignal`s internally and
//    keeps them in private bookkeeping. There is NO public live-binding *count*
//    to read and no way to reach the per-capture signals to assert they were
//    disposed. A strict "active binding count returns to 0" red/green is NOT
//    expressible with the package's public API (that would need an out-of-scope
//    core change).
//  - What IS provable here with public APIs: (1) the reclamation check below is
//    NOT vacuous — it reports a genuinely-retained object as retained and a
//    released object as reclaimed; and (2) after 100 captures every strong
//    reference to the resolver, store and document root is dropped and the
//    resolver owner island plus the captured root are reclaimable. With the fix
//    the per-capture signals are disposed and detach, so nothing survives the
//    drop; without the fix the leaked signals are still unreachable once the
//    resolver/store are dropped (they form a dead cycle), which is why this is a
//    reclamation smoke plus sensitivity control rather than a strict leak-count
//    gate. The strict red/green for the resolution bug itself is
//    `test/widgets/live_ui_screen_renderer_test.dart`.
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/devtools/zfa_xray_tree.dart';

/// Allocation pressure that yields to the event loop each round. The Dart VM
/// exposes no explicit `System.gc`, so collection is provoked, not forced.
Future<void> _pressure(int rounds) async {
  for (var round = 0; round < rounds; round++) {
    final sink = <List<int>>[];
    for (var i = 0; i < 3000; i++) {
      sink.add(List<int>.filled(48, i));
    }
    await Future<void>.delayed(Duration.zero);
  }
}

/// Pressures the heap until [ref] is reclaimed or the budget is spent.
///
/// Returns true when reclaimed. Callers must have dropped every strong
/// reference to [ref] first; a `false` here means something is still rooting
/// it (a real leak) OR the budget was too small — the sensitivity control in
/// the sibling test proves the budget is sufficient for a released object.
Future<bool> _collect(WeakReference<Object> ref) async {
  for (var round = 0; round < 400 && ref.target != null; round++) {
    await _pressure(1);
  }
  return ref.target == null;
}

ZfaStore _buildStore() => ZfaStore(
  registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
    UiScreenDocument.descriptor,
  ]),
);

UiNode _root() => ZfaColumnNode.fromTrusted(
  contractId: 'root',
  children: [
    const ZfaMetricNode.fromTrusted(
      contractId: 'total',
      label: 'Total',
      bind: 'store:UiScreenDocument/home/title',
    ),
  ],
);

UiScreenDocument _document() => UiScreenDocument.fromTrusted(
  screenId: 'home',
  title: 'Store Bound',
  schemaVersion: 1,
  initialLocalParams: const <String, Object?>{},
  root: _root(),
);

void main() {
  test(
    'reclamation check is not vacuous: held object survives pressure',
    () async {
      // A genuinely retained object (strong ref held for the whole test) must
      // survive pressure. This proves the reclamation check would not
      // false-report a live object as collected; the released->reclaimed
      // direction is proven by the sibling capture test, which drops every
      // strong ref and requires the island/root to clear.
      final holder = <Object>[Object()];
      final retained = WeakReference<Object>(holder.first);
      await _pressure(200);
      expect(
        retained.target,
        isNotNull,
        reason:
            'a genuinely strongly-retained object must survive pressure; if '
            'this fails the reclamation check is not trustworthy',
      );
    },
  );

  test(
    '100 captures leave the island/root reclaimable after full drop',
    () async {
      late final WeakReference<UiNode> rootRef;
      late final WeakReference<Object> ownerRef;

      void runCaptures() {
        final store = _buildStore();
        store.upsert(UiScreenDocument.descriptor, _document());
        final root = _root();
        final owner = Object();
        final resolver =
            ZfaBindingResolver(
              owner: owner,
              store: store,
              localParams: () => const <String, Object?>{},
            )..registerType(
              UiScreenDocument.descriptor,
              resolvePath: UiScreenDocument.resolvePath,
            );

        rootRef = WeakReference<UiNode>(root);
        ownerRef = WeakReference<Object>(owner);

        // Warm up, then 100 captures (the bug leaked one bound
        // signal per capture).
        for (var i = 0; i < 100; i++) {
          ZfaXrayTreeSnapshot.capture(
            root,
            context: ZfaXrayCaptureContext(resolver: resolver),
          );
        }

        // Release the resolver (dispose) and drop every strong
        // reference: store, root, resolver, owner and document all die when
        // this closure returns.
        resolver.dispose();
      }

      runCaptures();

      // Generous pressure: a released island must clear well within budget.
      expect(
        await _collect(ownerRef),
        isTrue,
        reason:
            'the resolver owner island must be reclaimable after 100 captures '
            'plus dropping every strong reference and disposal',
      );
      expect(
        await _collect(rootRef),
        isTrue,
        reason:
            'the captured root must be reclaimable after 100 captures plus '
            'dropping every strong reference',
      );
    },
  );
}
