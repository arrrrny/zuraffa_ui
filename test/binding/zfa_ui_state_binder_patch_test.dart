// ZUI-011 / issue #491: `ZfaUiStateBinder.register` gains an optional
// `patch` seam. With it, a write installs its new root through the host's
// patch (the `ZfaController.patchUiState` path) instead of assigning
// `state.value` directly; without it, the old direct assignment is kept
// byte-for-byte (backwards compatibility).
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/binding/zfa_two_way_binding.dart';
import 'package:zuraffa_ui/src/binding/zfa_ui_state_binder.dart';

final class _State {
  const _State({this.price = 0});
  final double price;
  _State copyWith({double? price}) => _State(price: price ?? this.price);
}

final _priceLens = ZorphyLens<_State, double>(
  path: '/price',
  get: (state) => state.price,
  set: (state, price) => state.copyWith(price: price),
);

void main() {
  late ZfaSignal<_State> state;
  late ZfaUiStateBinder binder;

  setUp(() {
    state = ZfaSignal<_State>(Object(), const _State());
    binder = ZfaUiStateBinder();
  });

  test(
    'register with patch routes the write through patch, not state.value',
    () {
      final patched = <_State>[];
      binder.register(
        pointer: 'ui:/price',
        state: state,
        lens: _priceLens,
        coercion: const ZfaDoubleCoercion(),
        patch: patched.add,
      );

      final result = binder.binding('ui:/price')!.writeText('5');

      expect(result, isA<ZfaUiWriteAccepted>());
      expect(patched, hasLength(1));
      expect(patched.single.price, 5.0);
      // The binder never assigns the root itself: a recorder-only patch leaves
      // the host signal untouched, proving the write went through the seam.
      expect(state.value.price, 0.0);
    },
  );

  test(
    'a two-way controller created for a patched binding writes through it',
    () {
      final patched = <_State>[];
      binder.register(
        pointer: 'ui:/price',
        state: state,
        lens: _priceLens,
        coercion: const ZfaDoubleCoercion(),
        patch: patched.add,
      );

      final controller = binder.binding('ui:/price')!.createTextController();
      controller.text = '9';
      // The controller's local edit writes through the same binding, so the
      // patch seam sees it too.
      expect(patched, hasLength(1));
      expect(patched.single.price, 9.0);
      controller.dispose();
    },
  );

  test('register without patch keeps assigning state.value directly', () {
    binder.register(
      pointer: 'ui:/price',
      state: state,
      lens: _priceLens,
      coercion: const ZfaDoubleCoercion(),
    );

    final result = binder.binding('ui:/price')!.writeText('7');

    expect(result, isA<ZfaUiWriteAccepted>());
    expect(state.value.price, 7.0);
  });
}
