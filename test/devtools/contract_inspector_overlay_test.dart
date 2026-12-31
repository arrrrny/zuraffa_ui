// ZUI-015: the debug contract inspector overlay.
//
// Every assertion runs on the rendered surface: badges for every node in the
// tree, a details panel that exposes metadata (type, path, revision, digest)
// instead of payloads, opt-in payload exposure that still redacts secrets, and
// a release-shaped path that renders nothing but the child.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/binding/zfa_two_way_binding.dart';
import 'package:zuraffa_ui/src/binding/zfa_ui_state_binder.dart';
import 'package:zuraffa_ui/src/devtools/zfa_contract_inspector_overlay.dart';

final class _Draft {
  const _Draft({this.title = '', this.token = ''});

  final String title;
  final String token;

  _Draft copyWith({String? title, String? token}) => _Draft(
    title: title ?? this.title,
    token: token ?? this.token,
  );
}

final _titleLens = ZorphyLens<_Draft, String>(
  path: '/title',
  get: (draft) => draft.title,
  set: (draft, value) => draft.copyWith(title: value),
);

UiNode _tree() => ZfaColumnNode.fromTrusted(
  contractId: 'screen-root',
  children: [
    const ZfaTextNode.fromTrusted(
      contractId: 'title-text',
      bind: 'ui:/title',
      text: 'fallback',
    ),
    InteractiveUiNode.fromTrusted(
      contractId: 'checkout-button',
      enabled: true,
      interactiveType: 'button',
      label: 'Checkout',
      bind: 'ui:/title',
      onTapIntent: const <String, Object?>{
        'kind': 'checkout',
        'total': 42.5,
        'token': 'tok_live_123',
      },
    ),
  ],
);

Widget _overlay({
  bool enabled = true,
  bool includePayloads = false,
  ZfaUiStateBinder? uiState,
  UiNode? root,
}) => ZfaContractInspectorOverlay(
  root: root ?? _tree(),
  enabled: enabled,
  includePayloads: includePayloads,
  uiState: uiState,
  child: const Text('rendered-child'),
);

Future<void> _pump(WidgetTester tester, Widget widget) => tester.pumpWidget(
  Directionality(
    textDirection: TextDirection.ltr,
    child: SizedBox(width: 400, height: 600, child: widget),
  ),
);

Finder _badge(String contractId) =>
    find.byKey(ValueKey<String>('zfa-inspector-badge-$contractId'));

void main() {
  late ZfaSignal<_Draft> state;
  late ZfaUiStateBinder binder;

  setUp(() {
    state = ZfaSignal<_Draft>(Object(), const _Draft(title: 'super-secret'));
    binder = ZfaUiStateBinder()
      ..register(
        pointer: 'ui:/title',
        state: state,
        lens: _titleLens,
        coercion: const ZfaStringCoercion(),
      );
  });

  testWidgets('renders one badge per node in the tree', (tester) async {
    await _pump(tester, _overlay(uiState: binder));

    expect(find.text('rendered-child'), findsOneWidget);
    expect(_badge('screen-root'), findsOneWidget);
    expect(_badge('title-text'), findsOneWidget);
    expect(_badge('checkout-button'), findsOneWidget);
  });

  testWidgets('disabled overlay renders only the child', (tester) async {
    await _pump(tester, _overlay(enabled: false, uiState: binder));

    expect(find.text('rendered-child'), findsOneWidget);
    expect(_badge('screen-root'), findsNothing);
    expect(_badge('checkout-button'), findsNothing);
    expect(find.byKey(ZfaContractInspectorOverlay.toggleKey), findsNothing);
  });

  testWidgets('the toggle hides and restores the badges', (tester) async {
    await _pump(tester, _overlay(uiState: binder));

    await tester.tap(find.byKey(ZfaContractInspectorOverlay.toggleKey));
    await tester.pump();

    expect(_badge('screen-root'), findsNothing);
    expect(find.text('rendered-child'), findsOneWidget);

    await tester.tap(find.byKey(ZfaContractInspectorOverlay.toggleKey));
    await tester.pump();

    expect(_badge('screen-root'), findsOneWidget);
  });

  testWidgets('tapping a badge shows path, type, revision and digest', (
    tester,
  ) async {
    await _pump(tester, _overlay(uiState: binder));

    await tester.tap(_badge('checkout-button'));
    await tester.pump();

    expect(find.textContaining('contractId: checkout-button'), findsOne);
    expect(find.textContaining('node: InteractiveUiNode'), findsOne);
    expect(find.textContaining('binding: ui:/title'), findsOne);
    expect(find.textContaining('path: /title'), findsOne);
    expect(find.textContaining('type: String'), findsOne);
    expect(find.textContaining('revision: 0'), findsOne);
    expect(find.textContaining('digest: fnv1a32:'), findsAtLeastNWidgets(1));
    expect(find.textContaining('intent: checkout'), findsOne);
    expect(find.textContaining('intent digest: fnv1a32:'), findsOne);
  });

  testWidgets('payloads stay hidden by default', (tester) async {
    await _pump(tester, _overlay(uiState: binder));

    await tester.tap(_badge('checkout-button'));
    await tester.pump();

    expect(find.textContaining('super-secret'), findsNothing);
    expect(find.textContaining('tok_live_123'), findsNothing);
    expect(find.textContaining('value:'), findsNothing);
    expect(find.textContaining('intent template:'), findsNothing);
  });

  testWidgets('opt-in payload exposure still redacts secret keys', (
    tester,
  ) async {
    await _pump(
      tester,
      _overlay(uiState: binder, includePayloads: true),
    );

    await tester.tap(_badge('checkout-button'));
    await tester.pump();

    expect(find.textContaining('value: super-secret'), findsOne);
    expect(find.textContaining('intent template:'), findsOne);
    expect(find.textContaining('total: 42.5'), findsOne);
    expect(find.textContaining('tok_live_123'), findsNothing);
    expect(find.textContaining('token: [redacted]'), findsOne);
  });

  testWidgets('an unregistered binding reports a note, not a crash', (
    tester,
  ) async {
    final root = ZfaColumnNode.fromTrusted(
      contractId: 'store-root',
      children: const [
        ZfaTextNode.fromTrusted(
          contractId: 'price-text',
          bind: 'store:Product/sku-1/price',
          text: '0',
        ),
      ],
    );
    await _pump(tester, _overlay(root: root));

    await tester.tap(_badge('price-text'));
    await tester.pump();

    expect(
      find.textContaining('binding: store:Product/sku-1/price'),
      findsOne,
    );
    expect(find.textContaining('path: Product/sku-1/price'), findsOne);
    expect(find.textContaining('note:'), findsOne);
  });

  testWidgets('overlay controls clear MediaQuery padding insets; child untouched', (
    tester,
  ) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          padding: EdgeInsets.only(top: 44, bottom: 34, left: 16, right: 16),
        ),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            width: 400,
            height: 600,
            child: _overlay(uiState: binder),
          ),
        ),
      ),
    );

    // The toggle rail is wrapped in SafeArea(right: false): it clears the
    // top/bottom/left insets without shifting horizontally on the right.
    final toggleTopLeft = tester.getTopLeft(
      find.byKey(ZfaContractInspectorOverlay.toggleKey),
    );
    expect(toggleTopLeft.dy, greaterThanOrEqualTo(44));
    expect(toggleTopLeft.dx, greaterThanOrEqualTo(16));

    // The details panel is wrapped in SafeArea(top: false): after selecting a
    // node its bottom edge clears the bottom inset.
    await tester.tap(_badge('checkout-button'));
    await tester.pump();
    final detailsBottom = tester
      .getRect(find.byKey(ZfaContractInspectorOverlay.detailsKey))
      .bottom;
    expect(detailsBottom, lessThanOrEqualTo(600 - 34));

    // widget.child sits outside SafeArea: its layout is untouched by the
    // insets.
    final childTopLeft = tester.getTopLeft(find.text('rendered-child'));
    expect(childTopLeft.dx, 0);
    expect(childTopLeft.dy, 0);
  });

  test('the inspector is a debug-only surface', () {
    expect(ZfaContractInspectorOverlay.isEnabledInThisBuild, kDebugMode);
  });

  test('the overlay source is reflection-free and assert-gated', () {
    // The implementation spans the library root and its part (#313 split the
    // assert-gated build into the part), so read both and assert the property
    // over the whole overlay source. The assertions are unchanged; the scope
    // The assert-gated build lives in the library root (consolidated there by
    // f9b2386d), so read the root and the library's part and assert the
    // property over the whole overlay source. The assertions are unchanged;
    // the scope covers the part too (more coverage, not less).
    final root = File(
      'lib/src/devtools/zfa_contract_inspector_overlay.dart',
    ).readAsStringSync();
    final part = File(
      'lib/src/devtools/zfa_contract_inspector_overlay/'
      'zfa_inspector_binding.dart',
    ).readAsStringSync();
    final source = '$root\n$part';

    expect(source.contains('dart:mirrors'), isFalse);
    expect(RegExp(r'\bdynamic\b').hasMatch(source), isFalse);
    expect(source.contains('kDebugMode'), isTrue);
    // The overlay subtree is built inside an assert, which release builds
    // strip together with every payload snapshot it would create.
    expect(source.contains('assert(() {'), isTrue);
  });

  group('resolver-backed bindings', () {
    late UiScreenDocument document;
    late ZfaBindingResolver resolver;

    setUp(() {
      final owner = Object();
      document = UiScreenDocumentMockData.single();
      final store = ZfaStore(
        registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
          UiScreenDocument.descriptor,
        ]),
      )..upsert(UiScreenDocument.descriptor, document);
      final domainState = ZfaDomainState()
        ..register(
          '/listIds',
          ZfaSignal<Object?>(owner, <String>['a', 'b']),
        );
      resolver =
          ZfaBindingResolver(
            owner: owner,
            store: store,
            domainState: domainState,
          )..registerType(
            UiScreenDocument.descriptor,
            resolvePath: UiScreenDocument.resolvePath,
          );
    });

    ZfaContractInspection inspect(String bind) => ZfaContractInspection.inspect(
      ZfaTextNode.fromTrusted(
        contractId: 'bound',
        bind: bind,
        text: 'x',
      ),
      resolver: resolver,
    );

    test('a store binding pins path, valueType and digest', () {
      final binding = inspect(
        'store:UiScreenDocument/${document.screenId}/title',
      ).binding!;

      expect(
        binding.path,
        'UiScreenDocument/${document.screenId}/title',
      );
      expect(binding.valueType, 'String');
      expect(binding.digest, startsWith('fnv1a32:'));
      expect(binding.note, isNull);
    });

    test('a domain binding reads the registered slice', () {
      final binding = inspect('domain:/listIds').binding!;

      expect(binding.path, '/listIds');
      expect(binding.valueType, 'List<String>');
      expect(binding.digest, startsWith('fnv1a32:'));
      expect(binding.note, isNull);
    });

    test('a broken store pointer surfaces the diagnostic note', () {
      final binding = inspect(
        'store:UiScreenDocument/${document.screenId}/nope',
      ).binding!;

      expect(binding.valueType, 'ZfaBindingDiagnostic');
      expect(
        binding.note,
        '"/nope" addresses no field of the bound entity',
      );
    });

    test('an unregistered domain slice surfaces the diagnostic note', () {
      final binding = inspect('domain:/missing').binding!;

      expect(binding.valueType, 'ZfaBindingDiagnostic');
      expect(
        binding.note,
        'no domain slice registered under "/missing"',
      );
    });

    test('a store-query path carries the filter text', () {
      final where = Uri.encodeQueryComponent(
        jsonEncode(<String, Object?>{
          'field': '/title',
          'op': 'eq',
          'value': 'x',
        }),
      );
      final binding = inspect(
        'store-query:UiScreenDocument?where=$where',
      ).binding!;

      expect(
        binding.path,
        'UiScreenDocument?where={"field":"/title","op":"eq","value":"x"}',
      );
      expect(binding.note, isNull);
    });
  });
}
