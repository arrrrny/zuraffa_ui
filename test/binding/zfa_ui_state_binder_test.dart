// ZUI-011: the `ui:<jsonPointer>` binder's erased surface.
//
// The snapshot is the map an intent template addresses with `${ui:…}`, so its
// pointer handling must match the template's: RFC 6901 unescaping, a
// deterministic answer for prefix/leaf collisions, and no write-through into
// the bound state map.
import 'package:flutter_test/flutter_test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_ui/src/binding/zfa_two_way_binding.dart';
import 'package:zuraffa_ui/src/binding/zfa_ui_state_binder.dart';

final class _State {
  const _State({
    this.price = 0,
    this.label = '',
    this.draft = const <String, Object?>{},
  });

  final double price;
  final String label;
  final Map<String, Object?> draft;

  _State copyWith({
    double? price,
    String? label,
    Map<String, Object?>? draft,
  }) => _State(
    price: price ?? this.price,
    label: label ?? this.label,
    draft: draft ?? this.draft,
  );
}

final _priceLens = ZorphyLens<_State, double>(
  path: '/price',
  get: (state) => state.price,
  set: (state, price) => state.copyWith(price: price),
);

final _labelLens = ZorphyLens<_State, String>(
  path: '/label',
  get: (state) => state.label,
  set: (state, label) => state.copyWith(label: label),
);

final _draftLens = ZorphyLens<_State, Map<String, Object?>>(
  path: '/draft',
  get: (state) => state.draft,
  set: (state, draft) => state.copyWith(draft: draft),
);

final class _MapCoercion implements ZfaInputCoercion<Map<String, Object?>> {
  const _MapCoercion();

  @override
  String get wireName => 'map';

  @override
  ZfaCoercionResult<Map<String, Object?>> parse(String text) =>
      const ZfaCoercionFailure('a map is not typed as text');

  @override
  String format(Map<String, Object?> value) => '$value';
}

void main() {
  late ZfaSignal<_State> state;
  late ZfaUiStateBinder binder;

  setUp(() {
    state = ZfaSignal<_State>(Object(), const _State());
    binder = ZfaUiStateBinder();
  });

  test('unescapes RFC 6901 pointer tokens like the template resolver', () {
    binder.register(
      pointer: 'ui:/a~1b/~0key',
      state: state,
      lens: _priceLens,
      coercion: const ZfaDoubleCoercion(),
    );

    expect(binder.snapshot(), <String, Object?>{
      'a/b': <String, Object?>{'~key': 0.0},
    });
  });

  test('a deeper pointer wins over a prefix pointer that is a scalar', () {
    binder
      ..register(
        pointer: 'ui:/label',
        state: state,
        lens: _labelLens,
        coercion: const ZfaStringCoercion(),
      )
      ..register(
        pointer: 'ui:/label/size',
        state: state,
        lens: _priceLens,
        coercion: const ZfaDoubleCoercion(),
      );

    expect(binder.snapshot(), <String, Object?>{
      'label': <String, Object?>{'size': 0.0},
    });
  });

  test('a prefix pointer registered later never drops the deeper map', () {
    binder
      ..register(
        pointer: 'ui:/label/size',
        state: state,
        lens: _priceLens,
        coercion: const ZfaDoubleCoercion(),
      )
      ..register(
        pointer: 'ui:/label',
        state: state,
        lens: _labelLens,
        coercion: const ZfaStringCoercion(),
      );

    expect(binder.snapshot(), <String, Object?>{
      'label': <String, Object?>{'size': 0.0},
    });
  });

  test('descending into a bound map copies it instead of mutating it', () {
    final original = <String, Object?>{'existing': 1};
    state.value = _State(draft: original);
    binder
      ..register(
        pointer: 'ui:/draft',
        state: state,
        lens: _draftLens,
        coercion: const _MapCoercion(),
      )
      ..register(
        pointer: 'ui:/draft/price',
        state: state,
        lens: _priceLens,
        coercion: const ZfaDoubleCoercion(),
      );

    final snapshot = binder.snapshot();

    expect(snapshot['draft'], <String, Object?>{
      'existing': 1,
      'price': 0.0,
    });
    expect(original, <String, Object?>{'existing': 1});
  });

  test('returns the same snapshot until a bound value changes', () {
    binder.register(
      pointer: 'ui:/price',
      state: state,
      lens: _priceLens,
      coercion: const ZfaDoubleCoercion(),
    );

    final first = binder.snapshot();
    expect(identical(binder.snapshot(), first), isTrue);

    state.value = state.value.copyWith(price: 12.5);
    final second = binder.snapshot();

    expect(identical(second, first), isFalse);
    expect(second['price'], 12.5);
  });
}
