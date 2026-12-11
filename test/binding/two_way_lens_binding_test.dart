import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_ui/src/binding/zfa_two_way_binding.dart';

// The v8 `UiState` slice is a generated Zorphy type; this immutable pair
// stands in for it so the binding engine is exercised without codegen.
final class _Draft {
  const _Draft({this.price = 0, this.quantity = 0});

  final double price;
  final int quantity;

  _Draft copyWith({double? price, int? quantity}) => _Draft(
    price: price ?? this.price,
    quantity: quantity ?? this.quantity,
  );
}

final class _UiState {
  const _UiState({this.editDraft = const _Draft(), this.searchQuery = ''});

  final _Draft editDraft;
  final String searchQuery;

  _UiState copyWith({_Draft? editDraft, String? searchQuery}) => _UiState(
    editDraft: editDraft ?? this.editDraft,
    searchQuery: searchQuery ?? this.searchQuery,
  );
}

final _priceLens = ZorphyLens<_UiState, double>(
  path: '/editDraft/price',
  get: (state) => state.editDraft.price,
  set: (state, price) =>
      state.copyWith(editDraft: state.editDraft.copyWith(price: price)),
);

final _queryLens = ZorphyLens<_UiState, String>(
  path: '/searchQuery',
  get: (state) => state.searchQuery,
  set: (state, query) => state.copyWith(searchQuery: query),
);

V? _accepted<V>(ZfaCoercionResult<V> result) => switch (result) {
  ZfaCoerced<V>(:final value) => value,
  ZfaCoercionFailure<V>() => null,
};

String? _failure<V>(ZfaCoercionResult<V> result) => switch (result) {
  ZfaCoerced<V>() => null,
  ZfaCoercionFailure<V>(:final message) => message,
};

void main() {
  group('ZfaUiPointer', () {
    test('parses a ui: binding into a normalized JSON Pointer', () {
      final pointer = ZfaUiPointer.parse('ui:/editDraft/price');

      expect(pointer.raw, 'ui:/editDraft/price');
      expect(pointer.pointer, '/editDraft/price');
      expect(pointer.segments, <String>['editDraft', 'price']);
    });

    test('normalizes a pointer without a leading slash', () {
      expect(
        ZfaUiPointer.parse('ui:editDraft/price').pointer,
        '/editDraft/price',
      );
    });

    test('an empty pointer addresses the state root', () {
      final pointer = ZfaUiPointer.parse('ui:');

      expect(pointer.pointer, '');
      expect(pointer.segments, isEmpty);
    });

    test('decodes the RFC 6901 escapes ~1 and ~0', () {
      expect(
        ZfaUiPointer.parse('ui:/a~1b/~0key').segments,
        <String>['a/b', '~key'],
      );
    });

    test('rejects another binding scheme', () {
      expect(ZfaUiPointer.tryParse('store:Product/1/price'), isNull);
      expect(() => ZfaUiPointer.parse('domain:/x'), throwsFormatException);
    });

    test('rejects a malformed escape sequence', () {
      expect(ZfaUiPointer.tryParse('ui:/a~2b'), isNull);
    });
  });

  group('ZfaInputCoercion', () {
    test('double parses decimal text and formats back to text', () {
      const coercion = ZfaDoubleCoercion();

      expect(_accepted(coercion.parse('49.90')), 49.9);
      expect(_accepted(coercion.parse(coercion.format(49.9))), 49.9);
    });

    test('double rejects non-numeric and non-finite text', () {
      const coercion = ZfaDoubleCoercion();

      expect(_failure(coercion.parse('abc')), isNotNull);
      expect(_failure(coercion.parse('')), isNotNull);
      expect(_failure(coercion.parse('NaN')), isNotNull);
      expect(_failure(coercion.parse('Infinity')), isNotNull);
    });

    test('int parses integer text only', () {
      const coercion = ZfaIntCoercion();

      expect(_accepted(coercion.parse('42')), 42);
      expect(_failure(coercion.parse('4.2')), isNotNull);
    });

    test('bool accepts the documented spellings', () {
      const coercion = ZfaBoolCoercion();

      expect(_accepted(coercion.parse('true')), isTrue);
      expect(_accepted(coercion.parse('TRUE')), isTrue);
      expect(_accepted(coercion.parse('1')), isTrue);
      expect(_accepted(coercion.parse('false')), isFalse);
      expect(_accepted(coercion.parse('0')), isFalse);
      expect(_failure(coercion.parse('yes')), isNotNull);
    });

    test('DateTime parses ISO-8601 text and formats it back', () {
      const coercion = ZfaDateTimeCoercion();
      final moment = DateTime.utc(2026, 12, 10, 20, 30);

      expect(_accepted(coercion.parse(coercion.format(moment))), moment);
      expect(_failure(coercion.parse('not a date')), isNotNull);
    });

    test('String is the identity coercion', () {
      const coercion = ZfaStringCoercion();

      expect(_accepted(coercion.parse('hello')), 'hello');
      expect(coercion.format('hello'), 'hello');
    });

    test('fromWireName resolves the node valueType names', () {
      expect(
        ZfaInputCoercion.fromWireName<double>('double'),
        isA<ZfaDoubleCoercion>(),
      );
      expect(ZfaInputCoercion.fromWireName<int>('int'), isA<ZfaIntCoercion>());
      expect(
        ZfaInputCoercion.fromWireName<bool>('bool'),
        isA<ZfaBoolCoercion>(),
      );
      expect(
        ZfaInputCoercion.fromWireName<DateTime>('dateTime'),
        isA<ZfaDateTimeCoercion>(),
      );
      expect(
        ZfaInputCoercion.fromWireName<String>('string'),
        isA<ZfaStringCoercion>(),
      );
      expect(ZfaInputCoercion.fromWireName<double>('int'), isNull);
      expect(ZfaInputCoercion.fromWireName<double>('nope'), isNull);
    });
  });

  group('ZfaTwoWayBinding', () {
    late Object owner;
    late ZfaSignal<_UiState> state;
    late ZfaTwoWayBinding<_UiState, double> binding;

    setUp(() {
      owner = Object();
      state = ZfaSignal<_UiState>(owner, const _UiState());
      binding = ZfaTwoWayBinding<_UiState, double>(
        pointer: ZfaUiPointer.parse('ui:/editDraft/price'),
        lens: _priceLens,
        state: state,
        coercion: const ZfaDoubleCoercion(),
        patch: (next) => state.value = next,
      );
    });

    test('reads the focused slice of the UI state', () {
      expect(binding.value, 0);
      expect(binding.text, '0.0');
      expect(binding.revision, 0);
    });

    test('writes immutably through the lens and the patch', () {
      final before = state.value;

      final result = binding.writeText('49.90');

      expect(result, isA<ZfaWriteAccepted<_UiState, double>>());
      expect(binding.value, 49.9);
      expect(state.value.editDraft.price, 49.9);
      expect(identical(state.value, before), isFalse);
      expect(before.editDraft.price, 0, reason: 'the old root is untouched');
      expect(state.value.searchQuery, before.searchQuery);
      expect(state.value.editDraft.quantity, before.editDraft.quantity);
      expect(binding.revision, 1);
    });

    test('rejects unparseable text without touching the state', () {
      final before = state.value;

      final result = binding.writeText('abc');

      expect(result, isA<ZfaWriteRejected<_UiState, double>>());
      expect(state.value, same(before));
      expect(binding.revision, 0);
    });

    test('an optimistic preview computed updates live while typing', () {
      final preview = ZfaComputed<double>(
        owner,
        () => state.value.editDraft.price,
      );
      expect(preview.value, 0);

      binding.writeText('1');
      expect(preview.value, 1);

      binding.writeText('19.5');
      expect(preview.value, 19.5);
    });

    test('writing the value already held is a no-op patch', () {
      var patches = 0;
      final counted = ZfaTwoWayBinding<_UiState, double>(
        pointer: ZfaUiPointer.parse('ui:/editDraft/price'),
        lens: _priceLens,
        state: state,
        coercion: const ZfaDoubleCoercion(),
        patch: (next) {
          patches++;
          state.value = next;
        },
      );

      final result = counted.write(0);

      expect(result, isA<ZfaWriteAccepted<_UiState, double>>());
      expect((result as ZfaWriteAccepted<_UiState, double>).changed, isFalse);
      expect(patches, 0);
    });

    test('a direct binding patches its own signal', () {
      final direct = ZfaTwoWayBinding<_UiState, String>.direct(
        pointer: ZfaUiPointer.parse('ui:/searchQuery'),
        lens: _queryLens,
        state: state,
        coercion: const ZfaStringCoercion(),
      );

      direct.writeText('shoes');

      expect(state.value.searchQuery, 'shoes');
    });
  });

  group('ZfaTwoWayTextEditingController', () {
    late Object owner;
    late ZfaSignal<_UiState> state;
    late ZfaTwoWayBinding<_UiState, double> binding;
    late ZfaTwoWayTextEditingController<_UiState, double> controller;

    setUp(() {
      owner = Object();
      state = ZfaSignal<_UiState>(owner, const _UiState());
      binding = ZfaTwoWayBinding<_UiState, double>(
        pointer: ZfaUiPointer.parse('ui:/editDraft/price'),
        lens: _priceLens,
        state: state,
        coercion: const ZfaDoubleCoercion(),
        patch: (next) => state.value = next,
      );
      controller = ZfaTwoWayTextEditingController<_UiState, double>(
        binding: binding,
      );
    });

    tearDown(() => controller.dispose());

    test('typing writes through the binding', () {
      controller.value = const TextEditingValue(
        text: '49.90',
        selection: TextSelection.collapsed(offset: 5),
      );

      expect(state.value.editDraft.price, 49.9);
      expect(controller.validationError, isNull);
    });

    test('invalid text stays in the field and reports the error', () {
      controller.value = const TextEditingValue(
        text: '12.x',
        selection: TextSelection.collapsed(offset: 4),
      );

      expect(controller.text, '12.x');
      expect(controller.validationError, isNotNull);
      expect(state.value.editDraft.price, 0);
    });

    test('an external value change keeps the caret offset', () {
      controller.value = const TextEditingValue(
        text: '10.0',
        selection: TextSelection.collapsed(offset: 2),
      );
      state.value = state.value.copyWith(
        editDraft: const _Draft(price: 20),
      );

      final outcome = controller.applyExternal(revision: 1);

      expect(outcome, ZfaExternalUpdate.applied);
      expect(controller.text, '20.0');
      expect(controller.selection.baseOffset, 2);
    });

    test('a caret at the end follows the end of the new text', () {
      controller.value = const TextEditingValue(
        text: '10.0',
        selection: TextSelection.collapsed(offset: 4),
      );
      state.value = state.value.copyWith(
        editDraft: const _Draft(price: 100),
      );

      controller.applyExternal(revision: 1);

      expect(controller.text, '100.0');
      expect(controller.selection.baseOffset, 5);
    });

    test('an unrelated patch does not overwrite in-progress text', () {
      controller.value = const TextEditingValue(
        text: '12.x',
        selection: TextSelection.collapsed(offset: 4),
      );
      state.value = state.value.copyWith(searchQuery: 'shoes');

      final outcome = controller.applyExternal(revision: 1);

      expect(outcome, ZfaExternalUpdate.unrelated);
      expect(controller.text, '12.x');
      expect(controller.selection.baseOffset, 4);
    });

    test('a stale base revision is ignored', () {
      state.value = state.value.copyWith(editDraft: const _Draft(price: 5));
      controller.applyExternal(revision: 5);
      state.value = state.value.copyWith(editDraft: const _Draft(price: 6));

      final outcome = controller.applyExternal(revision: 4);

      expect(outcome, ZfaExternalUpdate.stale);
      expect(controller.text, '5.0');
    });

    test(
      'a same-field external edit while dirty is deferred, then accepted',
      () {
        controller.value = const TextEditingValue(
          text: '12.x',
          selection: TextSelection.collapsed(offset: 4),
        );
        state.value = state.value.copyWith(editDraft: const _Draft(price: 99));

        final outcome = controller.applyExternal(revision: 1);

        expect(outcome, ZfaExternalUpdate.deferred);
        expect(controller.text, '12.x');
        expect(controller.hasPendingExternal, isTrue);

        controller.acceptExternal();

        expect(controller.text, '99.0');
        expect(controller.hasPendingExternal, isFalse);
      },
    );

    test('an IME composition is preserved while a patch arrives', () {
      controller.value = const TextEditingValue(
        text: '49',
        selection: TextSelection.collapsed(offset: 2),
        composing: TextRange(start: 0, end: 2),
      );
      state.value = state.value.copyWith(editDraft: const _Draft(price: 7));

      final outcome = controller.applyExternal(revision: 1);

      expect(outcome, ZfaExternalUpdate.deferred);
      expect(controller.text, '49');
      expect(controller.value.composing, const TextRange(start: 0, end: 2));
    });

    test('acceptExternal drops the IME composition of the discarded text', () {
      controller.value = const TextEditingValue(
        text: '49',
        selection: TextSelection.collapsed(offset: 2),
        composing: TextRange(start: 0, end: 2),
      );
      state.value = state.value.copyWith(editDraft: const _Draft(price: 7));
      controller.applyExternal(revision: 1);

      controller.acceptExternal();

      expect(controller.text, '7.0');
      expect(controller.value.composing, TextRange.empty);
    });

    test('reverting to the last accepted text clears the validation error', () {
      controller.value = const TextEditingValue(
        text: '12.x',
        selection: TextSelection.collapsed(offset: 4),
      );
      expect(controller.validationError, isNotNull);

      controller.value = const TextEditingValue(
        text: '0.0',
        selection: TextSelection.collapsed(offset: 3),
      );

      expect(controller.validationError, isNull);
    });

    test('reverting the bound slice drops a held-back external value', () {
      controller.value = const TextEditingValue(
        text: '12.x',
        selection: TextSelection.collapsed(offset: 4),
      );
      state.value = state.value.copyWith(editDraft: const _Draft(price: 99));
      expect(controller.applyExternal(revision: 1), ZfaExternalUpdate.deferred);
      expect(controller.pendingExternal, 99);

      state.value = state.value.copyWith(editDraft: const _Draft(price: 0));
      final outcome = controller.applyExternal(revision: 2);

      expect(outcome, ZfaExternalUpdate.unrelated);
      expect(controller.hasPendingExternal, isFalse);
      controller.acceptExternal();
      expect(controller.text, '12.x');
    });

    test('remoteWins applies the external value immediately', () {
      final remote = ZfaTwoWayTextEditingController<_UiState, double>(
        binding: binding,
        conflictPolicy: ZfaConflictPolicy.remoteWins,
      );
      addTearDown(remote.dispose);
      remote.value = const TextEditingValue(
        text: '12.x',
        selection: TextSelection.collapsed(offset: 4),
      );
      state.value = state.value.copyWith(editDraft: const _Draft(price: 99));

      final outcome = remote.applyExternal(revision: 1);

      expect(outcome, ZfaExternalUpdate.applied);
      expect(remote.text, '99.0');
    });
  });
}
