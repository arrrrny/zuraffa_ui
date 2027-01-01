// ZUI-011: the v8 interactive renderers.
//
// Every assertion runs on the rendered surface or on the host state the
// renderer writes: a form field edits `UiState.editDraft` through its
// registered ZorphyLens, a button submits a decoded intent, and an in-flight
// intent digest both disables the button and shows its spinner.
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/binding/zfa_two_way_binding.dart';
import 'package:zuraffa_ui/src/binding/zfa_ui_state_binder.dart';
import 'package:zuraffa_ui/src/components/button.dart';
import 'package:zuraffa_ui/src/components/input.dart';
import 'package:zuraffa_ui/src/components/progress.dart';
import 'package:zuraffa_ui/src/components/select.dart';
import 'package:zuraffa_ui/src/components/slider.dart';
import 'package:zuraffa_ui/src/components/switch.dart';
import 'package:zuraffa_ui/src/dispatch/ui_action_dispatcher.dart';
import 'package:zuraffa_ui/src/dispatch/ui_action_template.dart';
import 'package:zuraffa_ui/src/theme/data.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';
import 'package:zuraffa_ui/src/widgets/ui_screen_renderer.dart';

@immutable
final class _Draft {
  const _Draft({
    this.price = 0,
    this.quantity = 1,
    this.active = false,
    this.category = 'food',
    this.rating = 0,
  });

  final double price;
  final int quantity;
  final bool active;
  final String category;
  final double rating;

  _Draft copyWith({
    double? price,
    int? quantity,
    bool? active,
    String? category,
    double? rating,
  }) => _Draft(
    price: price ?? this.price,
    quantity: quantity ?? this.quantity,
    active: active ?? this.active,
    category: category ?? this.category,
    rating: rating ?? this.rating,
  );

  @override
  bool operator ==(Object other) =>
      other is _Draft &&
      other.price == price &&
      other.quantity == quantity &&
      other.active == active &&
      other.category == category &&
      other.rating == rating;

  @override
  int get hashCode => Object.hash(price, quantity, active, category, rating);
}

@immutable
final class _UiState {
  const _UiState({this.editDraft = const _Draft(), this.other = 0});

  final _Draft editDraft;
  final int other;

  _UiState copyWith({_Draft? editDraft, int? other}) => _UiState(
    editDraft: editDraft ?? this.editDraft,
    other: other ?? this.other,
  );

  @override
  bool operator ==(Object other_) =>
      other_ is _UiState &&
      other_.editDraft == editDraft &&
      other_.other == other;

  @override
  int get hashCode => Object.hash(editDraft, other);
}

ZorphyLens<_UiState, double> _lensDouble(
  String segment,
  double Function(_Draft draft) get,
  _Draft Function(_Draft draft, double value) set,
) => ZorphyLens<_UiState, double>(
  path: '/editDraft/$segment',
  get: (state) => get(state.editDraft),
  set: (state, value) => state.copyWith(editDraft: set(state.editDraft, value)),
);

final _priceLens = _lensDouble(
  'price',
  (draft) => draft.price,
  (draft, value) => draft.copyWith(price: value),
);
final _quantityLens = ZorphyLens<_UiState, int>(
  path: '/editDraft/quantity',
  get: (state) => state.editDraft.quantity,
  set: (state, value) =>
      state.copyWith(editDraft: state.editDraft.copyWith(quantity: value)),
);
final _activeLens = ZorphyLens<_UiState, bool>(
  path: '/editDraft/active',
  get: (state) => state.editDraft.active,
  set: (state, value) =>
      state.copyWith(editDraft: state.editDraft.copyWith(active: value)),
);
final _categoryLens = ZorphyLens<_UiState, String>(
  path: '/editDraft/category',
  get: (state) => state.editDraft.category,
  set: (state, value) =>
      state.copyWith(editDraft: state.editDraft.copyWith(category: value)),
);
final _ratingLens = _lensDouble(
  'rating',
  (draft) => draft.rating,
  (draft, value) => draft.copyWith(rating: value),
);

final class _TestIntent implements ZorphyIntentBase {
  const _TestIntent(this.id);

  final String id;

  String intentDigest() => 'test_intent:$id';
}

final class _TestIntentController
    extends ZfaController<Object, ZorphyIntentBase, Object> {
  _TestIntentController() : _state = ZfaSignal<Object>(Object(), 0);

  final ZfaSignal<Object> _state;
  final List<ZorphyIntentBase> dispatched = <ZorphyIntentBase>[];
  final List<String?> sourceContractIds = <String?>[];
  Completer<void>? gate;

  @override
  ZfaSignal<Object> get state => _state;

  void _bump() => _state.value = (_state.value as int) + 1;

  @override
  Future<Result<Object?, AppFailure>> dispatch(
    ZorphyIntentBase intent,
    ZfaContext ctx,
  ) async {
    dispatched.add(intent);
    sourceContractIds.add(ctx.metadata['sourceContractId'] as String?);
    _bump();
    try {
      final current = gate;
      if (current != null) await current.future;
    } finally {
      _bump();
    }
    return const Result<Object?, AppFailure>.ok(null);
  }

  @override
  void dispose() {}
}

final class _TestController
    extends ZfaController<Object, ZorphyIntentBase, Object> {
  _TestController() : _state = ZfaSignal<Object>(Object(), Object());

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

/// A controller whose dispatch always fails with an [AppFailure] — drives the
/// `UiActionFailed` path of the renderers.
final class _FailingIntentController
    extends ZfaController<Object, ZorphyIntentBase, Object> {
  _FailingIntentController() : _state = ZfaSignal<Object>(Object(), 0);

  final ZfaSignal<Object> _state;

  @override
  ZfaSignal<Object> get state => _state;

  @override
  Future<Result<Object?, AppFailure>> dispatch(
    ZorphyIntentBase intent,
    ZfaContext ctx,
  ) async => Result<Object?, AppFailure>.err(
    AppFailure.network(message: 'controller failed'),
  );

  @override
  void dispose() {}
}

/// A controller whose dispatch throws — drives the renderers' catch path.
final class _ThrowingIntentController
    extends ZfaController<Object, ZorphyIntentBase, Object> {
  _ThrowingIntentController() : _state = ZfaSignal<Object>(Object(), 0);

  final ZfaSignal<Object> _state;

  @override
  ZfaSignal<Object> get state => _state;

  @override
  Future<Result<Object?, AppFailure>> dispatch(
    ZorphyIntentBase intent,
    ZfaContext ctx,
  ) async => throw StateError('controller exploded');

  @override
  void dispose() {}
}

ZfaIntentDecoder _testDecoder = (payload) {
  final id = payload['id'];
  if (id is! String) {
    return BoundaryErr<ZorphyIntentBase>(
      targetType: 'ZorphyIntentBase',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/id',
          expected: 'String',
          actual: id == null ? 'null' : '${id.runtimeType}',
        ),
      ],
    );
  }
  return BoundaryOk<ZorphyIntentBase>(_TestIntent(id));
};

InteractiveUiNode _node({
  String? interactiveType,
  String? label,
  String? bind,
  String? valueType,
  String? variant,
  String? placeholder,
  String? helperText,
  List<String>? options,
  double? min,
  double? max,
  double? step,
  Map<String, Object?>? onTapIntent,
  Map<String, Object?>? onSubmittedIntent,
  bool enabled = true,
  String? enabledWhen,
}) => InteractiveUiNode.fromTrusted(
  contractId: 'interactive.${interactiveType ?? 'none'}',
  enabled: enabled,
  enabledWhen: enabledWhen,
  interactiveType: interactiveType,
  label: label,
  bind: bind,
  valueType: valueType,
  variant: variant,
  placeholder: placeholder,
  helperText: helperText,
  options: options,
  min: min,
  max: max,
  step: step,
  onTapIntent: onTapIntent,
  onSubmittedIntent: onSubmittedIntent,
);

String _fieldText(WidgetTester tester) =>
    tester.widget<EditableText>(find.byType(EditableText)).controller.text;

void main() {
  late Object owner;
  late ZfaSignal<_UiState> state;
  late ZfaUiStateBinder binder;
  late ZfaStore store;

  setUp(() {
    owner = Object();
    state = ZfaSignal<_UiState>(owner, const _UiState());
    binder = ZfaUiStateBinder()
      ..register(
        pointer: 'ui:/editDraft/price',
        state: state,
        lens: _priceLens,
        coercion: const ZfaDoubleCoercion(),
      )
      ..register(
        pointer: 'ui:/editDraft/quantity',
        state: state,
        lens: _quantityLens,
        coercion: const ZfaIntCoercion(),
      )
      ..register(
        pointer: 'ui:/editDraft/active',
        state: state,
        lens: _activeLens,
        coercion: const ZfaBoolCoercion(),
      )
      ..register(
        pointer: 'ui:/editDraft/category',
        state: state,
        lens: _categoryLens,
        coercion: const ZfaStringCoercion(),
      )
      ..register(
        pointer: 'ui:/editDraft/rating',
        state: state,
        lens: _ratingLens,
        coercion: const ZfaDoubleCoercion(),
      );
    store = ZfaStore(
      registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
        UiScreenDocument.descriptor,
      ]),
    );
  });

  Future<void> pump(
    WidgetTester tester,
    UiNode root, {
    ZfaUiStateBinder? uiState,
    UiActionDispatcher? actions,
    Size? surface,
    double textScale = 1,
  }) async {
    if (surface != null) {
      tester.view.physicalSize = surface;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }
    await tester.pumpWidget(
      ShadTheme(
        data: ShadThemeData(),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
            child: Overlay(
              initialEntries: <OverlayEntry>[
                OverlayEntry(
                  builder: (context) => UiScreenRenderer.fromDocument(
                    UiScreenDocument.fromTrusted(
                      screenId: 'home',
                      title: 'Home',
                      schemaVersion: 1,
                      root: root,
                      initialLocalParams: const <String, Object?>{},
                    ),
                    controller: _TestController(),
                    store: store,
                    uiState: uiState,
                    actions: actions,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  group('input renderer', () {
    testWidgets('edits UiState.editDraft through its ZorphyLens', (
      tester,
    ) async {
      await pump(
        tester,
        _node(
          interactiveType: 'input',
          label: 'Price',
          bind: 'ui:/editDraft/price',
          valueType: 'double',
        ),
        uiState: binder,
      );
      await tester.enterText(find.byType(ShadInput), '49.90');
      await tester.pump();
      expect(state.value.editDraft.price, 49.9);
      expect(
        state.value.editDraft.quantity,
        1,
        reason: 'the sibling field is preserved by the lens',
      );
      expect(find.text('49.90'), findsOneWidget);
    });

    testWidgets('shows the validation message of a rejected write', (
      tester,
    ) async {
      await pump(
        tester,
        _node(
          interactiveType: 'input',
          label: 'Price',
          bind: 'ui:/editDraft/price',
          valueType: 'double',
        ),
        uiState: binder,
      );
      await tester.enterText(find.byType(ShadInput), 'abc');
      await tester.pump();
      expect(find.text('Enter a number, e.g. 49.90'), findsOneWidget);
      expect(state.value.editDraft.price, 0);
    });

    testWidgets('follows an external patch of the bound slice', (
      tester,
    ) async {
      await pump(
        tester,
        _node(
          interactiveType: 'input',
          label: 'Price',
          bind: 'ui:/editDraft/price',
          valueType: 'double',
        ),
        uiState: binder,
      );
      state.value = state.value.copyWith(
        editDraft: state.value.editDraft.copyWith(price: 12.5),
      );
      await tester.pump();
      expect(_fieldText(tester), '12.5');
    });

    testWidgets('an external patch keeps the caret offset', (tester) async {
      await pump(
        tester,
        _node(
          interactiveType: 'input',
          label: 'Price',
          bind: 'ui:/editDraft/price',
          valueType: 'double',
        ),
        uiState: binder,
      );
      await tester.enterText(find.byType(ShadInput), '12.5');
      await tester.pump();
      final controller = tester
          .widget<EditableText>(find.byType(EditableText))
          .controller;
      controller.selection = const TextSelection.collapsed(offset: 2);
      state.value = state.value.copyWith(
        editDraft: state.value.editDraft.copyWith(price: 99),
      );
      await tester.pump();
      expect(controller.text, '99.0');
      expect(controller.selection.baseOffset, 2);
    });

    testWidgets('localizes a form violation instead of showing its detail', (
      tester,
    ) async {
      final logs = <String>[];
      final previousDebugPrint = debugPrint;
      debugPrint = (message, {wrapWidth}) {
        if (message != null) logs.add(message);
      };
      addTearDown(() => debugPrint = previousDebugPrint);

      final dispatcher = UiActionDispatcher(
        codecs: ZfaIntentCodecRegistry(
          decoders: <String, ZfaIntentDecoder>{
            'test_intent': _testDecoder,
          },
        ),
        controller: _TestIntentController(),
      );
      await pump(
        tester,
        _node(
          interactiveType: 'input',
          label: 'Price',
          bind: 'ui:/editDraft/price',
          valueType: 'double',
          onSubmittedIntent: <String, Object?>{
            'kind': 'test_intent',
            'id': 42,
          },
        ),
        uiState: binder,
        actions: dispatcher,
      );
      await tester.enterText(find.byType(ShadInput), '7.5');
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(find.text('Please enter a valid value.'), findsOneWidget);
      expect(find.textContaining('/id: expected String'), findsNothing);
      expect(
        logs.join('\n'),
        contains('/id: expected String, got int'),
        reason: 'the technical detail stays available to debug/X-Ray logs',
      );
    });

    testWidgets('clears a form violation when the unbound field is edited', (
      tester,
    ) async {
      final dispatcher = UiActionDispatcher(
        codecs: ZfaIntentCodecRegistry(
          decoders: <String, ZfaIntentDecoder>{
            'test_intent': _testDecoder,
          },
        ),
        controller: _TestIntentController(),
      );
      await pump(
        tester,
        _node(
          interactiveType: 'input',
          label: 'Price',
          onSubmittedIntent: <String, Object?>{
            'kind': 'test_intent',
            'id': 42,
          },
        ),
        actions: dispatcher,
      );
      await tester.enterText(find.byType(ShadInput), '7.5');
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(find.text('Please enter a valid value.'), findsOneWidget);

      await tester.enterText(find.byType(ShadInput), '8');
      await tester.pump();
      expect(find.text('Please enter a valid value.'), findsNothing);
    });

    testWidgets('submits the current value as an intent', (tester) async {
      final controller = _TestIntentController();
      final dispatcher = UiActionDispatcher(
        codecs: ZfaIntentCodecRegistry(
          decoders: <String, ZfaIntentDecoder>{
            'test_intent': _testDecoder,
          },
        ),
        controller: controller,
      );
      await pump(
        tester,
        _node(
          interactiveType: 'input',
          label: 'Price',
          bind: 'ui:/editDraft/price',
          valueType: 'double',
          onSubmittedIntent: <String, Object?>{
            'kind': 'test_intent',
            'id': 'submit',
          },
        ),
        uiState: binder,
        actions: dispatcher,
      );
      await tester.enterText(find.byType(ShadInput), '7.5');
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(controller.dispatched, hasLength(1));
      expect(
        intentDigestOf(controller.dispatched.single),
        'test_intent:submit',
      );
      expect(controller.sourceContractIds.single, 'interactive.input');
    });

    testWidgets('surfaces a controller failure after submit', (tester) async {
      final controller = _FailingIntentController();
      final dispatcher = UiActionDispatcher(
        codecs: ZfaIntentCodecRegistry(
          decoders: <String, ZfaIntentDecoder>{
            'test_intent': _testDecoder,
          },
        ),
        controller: controller,
      );
      await pump(
        tester,
        _node(
          interactiveType: 'input',
          label: 'Price',
          bind: 'ui:/editDraft/price',
          valueType: 'double',
          onSubmittedIntent: <String, Object?>{
            'kind': 'test_intent',
            'id': 'submit',
          },
        ),
        uiState: binder,
        actions: dispatcher,
      );
      await tester.enterText(find.byType(ShadInput), '7.5');
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('controller failed'), findsOneWidget);
    });

    testWidgets('surfaces a thrown controller error after submit', (
      tester,
    ) async {
      final controller = _ThrowingIntentController();
      final dispatcher = UiActionDispatcher(
        codecs: ZfaIntentCodecRegistry(
          decoders: <String, ZfaIntentDecoder>{
            'test_intent': _testDecoder,
          },
        ),
        controller: controller,
      );
      await pump(
        tester,
        _node(
          interactiveType: 'input',
          label: 'Price',
          bind: 'ui:/editDraft/price',
          valueType: 'double',
          onSubmittedIntent: <String, Object?>{
            'kind': 'test_intent',
            'id': 'submit',
          },
        ),
        uiState: binder,
        actions: dispatcher,
      );
      await tester.enterText(find.byType(ShadInput), '7.5');
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.textContaining('controller exploded'), findsOneWidget);
    });
  });

  group('button renderer', () {
    testWidgets('a long label shrinks at 320pt with 1.3x text', (tester) async {
      final semantics = tester.ensureSemantics();
      const label = 'Produkt in den Warenkorb legen und zur Kasse gehen';
      await pump(
        tester,
        _node(interactiveType: 'button', label: label),
        surface: const Size(320, 640),
        textScale: 1.3,
      );
      final error = tester.takeException();
      expect(error, isNull, reason: 'button row overflowed: $error');
      expect(find.text(label), findsOneWidget);
      expect(find.bySemanticsLabel(label), findsNWidgets(2));
      semantics.dispose();
    });

    testWidgets('dispatches onTapIntent', (tester) async {
      final controller = _TestIntentController();
      final dispatcher = UiActionDispatcher(
        codecs: ZfaIntentCodecRegistry(
          decoders: <String, ZfaIntentDecoder>{
            'test_intent': _testDecoder,
          },
        ),
        controller: controller,
      );
      await pump(
        tester,
        _node(
          interactiveType: 'button',
          label: 'Save',
          variant: 'secondary',
          onTapIntent: <String, Object?>{
            'kind': 'test_intent',
            'id': 'save',
          },
        ),
        uiState: binder,
        actions: dispatcher,
      );
      expect(find.text('Save'), findsOneWidget);
      await tester.tap(find.byType(ShadButton));
      await tester.pump();
      expect(controller.dispatched, hasLength(1));
      expect(intentDigestOf(controller.dispatched.single), 'test_intent:save');
      expect(controller.sourceContractIds.single, 'interactive.button');
    });

    testWidgets('disables and spins while its intent digest is in flight', (
      tester,
    ) async {
      final controller = _TestIntentController()..gate = Completer<void>();
      final dispatcher = UiActionDispatcher(
        codecs: ZfaIntentCodecRegistry(
          decoders: <String, ZfaIntentDecoder>{
            'test_intent': _testDecoder,
          },
        ),
        controller: controller,
      );
      await pump(
        tester,
        _node(
          interactiveType: 'button',
          label: 'Save',
          onTapIntent: <String, Object?>{
            'kind': 'test_intent',
            'id': 'save',
          },
        ),
        uiState: binder,
        actions: dispatcher,
      );
      await tester.tap(find.byType(ShadButton));
      await tester.pump();
      expect(find.byType(ShadProgress), findsOneWidget);
      expect(
        tester.widget<ShadButton>(find.byType(ShadButton)).enabled,
        isFalse,
      );
      await tester.tap(find.byType(ShadButton), warnIfMissed: false);
      await tester.pump();
      expect(controller.dispatched, hasLength(1), reason: 'no duplicate');
      controller.gate!.complete();
      await tester.pump();
      expect(find.byType(ShadProgress), findsNothing);
      expect(
        tester.widget<ShadButton>(find.byType(ShadButton)).enabled,
        isTrue,
      );
    });

    testWidgets('is disabled for a digest already in flight elsewhere', (
      tester,
    ) async {
      final controller = _TestIntentController()..gate = Completer<void>();
      final dispatcher = UiActionDispatcher(
        codecs: ZfaIntentCodecRegistry(
          decoders: <String, ZfaIntentDecoder>{
            'test_intent': _testDecoder,
          },
        ),
        controller: controller,
      );
      // Another node already dispatched the same intent digest.
      final inFlight = dispatcher.dispatch(
        const <String, Object?>{'kind': 'test_intent', 'id': 'save'},
        context: const UiActionContext(),
        sourceContractId: 'other.node',
      );
      await pump(
        tester,
        _node(
          interactiveType: 'button',
          label: 'Save',
          onTapIntent: <String, Object?>{
            'kind': 'test_intent',
            'id': 'save',
          },
        ),
        uiState: binder,
        actions: dispatcher,
      );
      expect(
        tester.widget<ShadButton>(find.byType(ShadButton)).enabled,
        isFalse,
      );
      expect(find.byType(ShadProgress), findsOneWidget);
      controller.gate!.complete();
      await inFlight;
      expect(dispatcher.inFlightIntentDigests, isEmpty);
    });

    testWidgets('flags an intent referencing an unavailable namespace', (
      tester,
    ) async {
      await pump(
        tester,
        _node(
          interactiveType: 'button',
          label: 'Save',
          onTapIntent: <String, Object?>{
            'kind': 'test_intent',
            'id': r'${store:/cart}',
          },
        ),
        uiState: binder,
        actions: UiActionDispatcher(
          codecs: ZfaIntentCodecRegistry(
            decoders: <String, ZfaIntentDecoder>{
              'test_intent': _testDecoder,
            },
          ),
          controller: _TestIntentController(),
        ),
      );
      expect(
        tester.widget<ShadButton>(find.byType(ShadButton)).enabled,
        isFalse,
      );
      expect(find.text('⚠ '), findsOneWidget);
    });

    testWidgets('follows its enabledWhen expression', (tester) async {
      await pump(
        tester,
        _node(
          interactiveType: 'button',
          label: 'Save',
          enabledWhen: 'ui:/editDraft/active == true',
          onTapIntent: <String, Object?>{'kind': 'test_intent', 'id': 'save'},
        ),
        uiState: binder,
        actions: UiActionDispatcher(
          codecs: ZfaIntentCodecRegistry(
            decoders: <String, ZfaIntentDecoder>{
              'test_intent': _testDecoder,
            },
          ),
          controller: _TestIntentController(),
        ),
      );
      expect(
        tester.widget<ShadButton>(find.byType(ShadButton)).enabled,
        isFalse,
      );
      state.value = state.value.copyWith(
        editDraft: state.value.editDraft.copyWith(active: true),
      );
      await tester.pump();
      expect(
        tester.widget<ShadButton>(find.byType(ShadButton)).enabled,
        isTrue,
      );
    });
  });

  group('action failure surfacing', () {
    testWidgets('a button surfaces a controller failure after the tap', (
      tester,
    ) async {
      final controller = _FailingIntentController();
      final dispatcher = UiActionDispatcher(
        codecs: ZfaIntentCodecRegistry(
          decoders: <String, ZfaIntentDecoder>{
            'test_intent': _testDecoder,
          },
        ),
        controller: controller,
      );
      await pump(
        tester,
        _node(
          interactiveType: 'button',
          label: 'Save',
          onTapIntent: <String, Object?>{'kind': 'test_intent', 'id': 'save'},
        ),
        uiState: binder,
        actions: dispatcher,
      );
      await tester.tap(find.byType(ShadButton));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('controller failed'), findsOneWidget);
    });

    testWidgets('a button surfaces a navigation failure when no port is '
        'present', (tester) async {
      final dispatcher = UiActionDispatcher(
        codecs: ZfaIntentCodecRegistry(),
        controller: _TestIntentController(),
      );
      await pump(
        tester,
        _node(
          interactiveType: 'button',
          label: 'Go',
          onTapIntent: <String, Object?>{
            'kind': 'navigate',
            'mode': 'go',
            'name': 'details',
          },
        ),
        actions: dispatcher,
      );
      await tester.tap(find.byType(ShadButton));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.textContaining('ZfaNavigationPort'), findsOneWidget);
    });

    testWidgets('a button surfaces a thrown controller error', (tester) async {
      final controller = _ThrowingIntentController();
      final dispatcher = UiActionDispatcher(
        codecs: ZfaIntentCodecRegistry(
          decoders: <String, ZfaIntentDecoder>{
            'test_intent': _testDecoder,
          },
        ),
        controller: controller,
      );
      await pump(
        tester,
        _node(
          interactiveType: 'button',
          label: 'Save',
          onTapIntent: <String, Object?>{'kind': 'test_intent', 'id': 'save'},
        ),
        uiState: binder,
        actions: dispatcher,
      );
      await tester.tap(find.byType(ShadButton));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.textContaining('controller exploded'), findsOneWidget);
    });
  });

  group('toggle, select and slider renderers', () {
    testWidgets('toggle writes a bool through its lens', (tester) async {
      await pump(
        tester,
        _node(
          interactiveType: 'toggle',
          label: 'Active',
          bind: 'ui:/editDraft/active',
          valueType: 'bool',
        ),
        uiState: binder,
      );
      tester.widget<ShadSwitch>(find.byType(ShadSwitch)).onChanged?.call(true);
      await tester.pump();
      expect(state.value.editDraft.active, isTrue);
      expect(tester.widget<ShadSwitch>(find.byType(ShadSwitch)).value, isTrue);
    });

    testWidgets('select writes the chosen option', (tester) async {
      await pump(
        tester,
        _node(
          interactiveType: 'select',
          label: 'Category',
          bind: 'ui:/editDraft/category',
          valueType: 'string',
          options: <String>['food', 'drink'],
        ),
        uiState: binder,
      );
      final select = tester.widget<ShadSelect<String>>(
        find.byType(ShadSelect<String>),
      );
      select.onChanged?.call('drink');
      await tester.pump();
      expect(state.value.editDraft.category, 'drink');
    });

    testWidgets('slider writes the dragged value', (tester) async {
      await pump(
        tester,
        _node(
          interactiveType: 'slider',
          label: 'Rating',
          bind: 'ui:/editDraft/rating',
          valueType: 'double',
          min: 0,
          max: 10,
          step: 1,
        ),
        uiState: binder,
      );
      final slider = tester.widget<ShadSlider>(find.byType(ShadSlider));
      slider.onChanged?.call(7);
      await tester.pump();
      expect(state.value.editDraft.rating, 7);
    });
  });

  group('interactive wire contract', () {
    test('round-trips every interactive prop', () {
      final node = _node(
        interactiveType: 'input',
        label: 'Price',
        bind: 'ui:/editDraft/price',
        valueType: 'double',
        placeholder: '0.00',
        helperText: 'in USD',
        options: <String>['a', 'b'],
        min: 0,
        max: 10,
        step: 0.5,
        onTapIntent: <String, Object?>{'kind': 'test_intent', 'id': 'save'},
        onSubmittedIntent: <String, Object?>{'kind': 'test_intent', 'id': 'go'},
        enabledWhen: 'ui:/editDraft/active',
      );
      final wire = node.toWire();
      final decoded = InteractiveUiNode.fromWire(wire);
      expect(decoded, isA<BoundaryOk<InteractiveUiNode>>());
      final value = (decoded as BoundaryOk<InteractiveUiNode>).value;
      expect(value.interactiveType, 'input');
      expect(value.label, 'Price');
      expect(value.bind, 'ui:/editDraft/price');
      expect(value.valueType, 'double');
      expect(value.placeholder, '0.00');
      expect(value.helperText, 'in USD');
      expect(value.options, <String>['a', 'b']);
      expect(value.min, 0);
      expect(value.max, 10);
      expect(value.step, 0.5);
      expect(value.onTapIntent, <String, Object?>{
        'kind': 'test_intent',
        'id': 'save',
      });
      expect(value.onSubmittedIntent, <String, Object?>{
        'kind': 'test_intent',
        'id': 'go',
      });
    });
  });
}
