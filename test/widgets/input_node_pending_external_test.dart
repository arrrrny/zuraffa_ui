// ZUI-011 / issue #491: `ZfaInputNode` surfaces a pending external conflict
// (a remote patch held back while the field holds uncommitted text) and lets
// the user accept it: tapping the action calls `acceptExternal()` and moves
// the field to the remote value.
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

Future<void> _pumpInput(WidgetTester tester, ZfaUiStateBinder binder) async {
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
}

void main() {
  testWidgets(
    'input_node: surfaces a pending remote conflict and accepts it',
    (tester) async {
      final state = ZfaSignal<_UiState>(
        Object(),
        const _UiState(editDraft: _Draft(price: 0)),
      );
      final binder = ZfaUiStateBinder()
        ..register(
          pointer: 'ui:/editDraft/price',
          state: state,
          lens: ZorphyLens<_UiState, double>(
            path: '/editDraft/price',
            get: (s) => s.editDraft.price,
            set: (s, v) => s.copyWith(
              editDraft: s.editDraft.copyWith(price: v),
            ),
          ),
          coercion: const ZfaDoubleCoercion(),
        );
      await _pumpInput(tester, binder);

      final field = find.byType(EditableText);
      expect(tester.widget<EditableText>(field).controller.text, '0.0');

      // The user types something that does not coerce: the field holds
      // uncommitted text and nothing was written to the state.
      await tester.enterText(field, '2x');
      await tester.pump();
      expect(tester.widget<EditableText>(field).controller.text, '2x');
      expect(state.value.editDraft.price, 0.0);

      // A remote patch lands while the field holds that uncommitted text:
      // the controller defers it, so the affordance must appear.
      state.value = const _UiState(editDraft: _Draft(price: 3));
      await tester.pumpAndSettle();

      expect(find.text('Remote update waiting'), findsOneWidget);
      expect(find.text('Use remote value'), findsOneWidget);

      // Accepting applies the remote value to the field and clears the
      // affordance.
      await tester.tap(find.text('Use remote value'));
      await tester.pumpAndSettle();
      expect(tester.widget<EditableText>(field).controller.text, '3.0');
      expect(find.text('Remote update waiting'), findsNothing);
      expect(find.text('Use remote value'), findsNothing);
    },
  );
}
