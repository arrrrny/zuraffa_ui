// ZUI-011 / issue #514: a two-way keystroke must not re-apply the local edit.
//
// In two-way mode the bound effect must not run `applyExternal` for the edit
// the user just made. The controller reconciles an accepted local write before
// it signals the binding, so the effect can skip when the controller already
// shows the bound value; without that, every keystroke pays a redundant
// `applyExternal` (which returns "unrelated" but still forces a rebuild) and
// reads the bound value a third time. This test counts binding reads per
// keystroke: the unfixed code reads 3×/keystroke, the fixed code 2×/keystroke.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/binding/zfa_two_way_binding.dart';
import 'package:zuraffa_ui/src/binding/zfa_ui_state_binder.dart';
import 'package:zuraffa_ui/src/theme/data.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';
import 'package:zuraffa_ui/src/widgets/ui_screen_renderer.dart';

@immutable
final class _Draft {
  const _Draft({this.price = 0});
  final double price;
  _Draft copyWith({double? price}) => _Draft(price: price ?? this.price);
  @override
  bool operator ==(Object o) => o is _Draft && o.price == price;
  @override
  int get hashCode => price.hashCode;
}

@immutable
final class _UiState {
  const _UiState({this.editDraft = const _Draft()});
  final _Draft editDraft;
  _UiState copyWith({_Draft? editDraft}) =>
      _UiState(editDraft: editDraft ?? this.editDraft);
  @override
  bool operator ==(Object o) => o is _UiState && o.editDraft == editDraft;
  @override
  int get hashCode => editDraft.hashCode;
}

/// Counts reads of the bound slice (each `binding.value` read).
class _ReadCounter {
  int count = 0;
  double get(_UiState s) {
    count++;
    return s.editDraft.price;
  }

  _UiState set(_UiState s, double v) =>
      s.copyWith(editDraft: s.editDraft.copyWith(price: v));
}

final class _FakeController
    extends ZfaController<Object, ZorphyIntentBase, Object> {
  _FakeController() : _state = ZfaSignal<Object>(Object(), Object());
  final ZfaSignal<Object> _state;
  @override
  ZfaSignal<Object> get state => _state;
  @override
  Future<Result<Object?, AppFailure>> dispatch(
    ZorphyIntentBase intent,
    ZfaContext ctx,
  ) async => throw UnimplementedError();
  @override
  void dispose() {}
}

void main() {
  testWidgets(
    'input_node: two-way keystroke does not re-apply the local edit',
    (
      tester,
    ) async {
      final state = ZfaSignal<_UiState>(Object(), const _UiState());
      final reads = _ReadCounter();
      final binder = ZfaUiStateBinder()
        ..register(
          pointer: 'ui:/editDraft/price',
          state: state,
          lens: ZorphyLens<_UiState, double>(
            path: '/editDraft/price',
            get: reads.get,
            set: reads.set,
          ),
          coercion: const ZfaDoubleCoercion(),
        );
      final store = ZfaStore(
        registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
          UiScreenDocument.descriptor,
        ]),
      );
      final node = InteractiveUiNode.fromTrusted(
        contractId: 'interactive.input',
        interactiveType: 'input',
        label: 'Price',
        bind: 'ui:/editDraft/price',
        valueType: 'double',
        enabled: true,
      );
      await tester.pumpWidget(
        ShadTheme(
          data: ShadThemeData(),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Overlay(
              initialEntries: <OverlayEntry>[
                OverlayEntry(
                  builder: (context) => UiScreenRenderer.fromDocument(
                    UiScreenDocument.fromTrusted(
                      screenId: 'home',
                      title: 'Home',
                      schemaVersion: 1,
                      root: node,
                      initialLocalParams: const <String, Object?>{},
                    ),
                    controller: _FakeController(),
                    store: store,
                    uiState: binder,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      final base = reads.count;
      // One keystroke: append '1' to the two-way field.
      await tester.enterText(find.byType(EditableText), '1');
      await tester.pump();
      final afterOne = reads.count;

      // Behavioral sanity: the local edit still reaches the state and the text.
      expect(state.value.editDraft.price, 1.0);
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        '1',
      );

      // One keystroke reads the bound value for the effect and the local-write
      // bookkeeping — but not a third time from a redundant external apply.
      expect(
        afterOne - base,
        2,
        reason:
            'one two-way keystroke must not run a redundant applyExternal '
            '(issue #514); got ${afterOne - base} binding reads',
      );
    },
  );
}
