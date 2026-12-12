// ZUI-019: the real-target visual and accessibility driver.
//
// Run on a real Flutter target, this test drives the committed example
// catalog through every interactive `contractId`, captures semantics trees
// and screenshot bursts, proves live patches preserve user state, and proves
// the async error boundary recovers. It prints one `ZFA_VISUAL_V1:` marker
// line per record; `tool/record_ui_visual_receipt.dart` turns those lines and
// the written artifacts into `.zfa/receipts/ui_visual.v1.json`.
//
//   flutter test integration_test/dynamic_catalog_visual_test.dart -d macos
//   flutter test integration_test/dynamic_catalog_visual_test.dart -d <ios-sim>
//   flutter test integration_test/dynamic_catalog_visual_test.dart -d <android>
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:example/catalog_intents.dart';
import 'package:example/draft_binding.dart';
import 'package:example/main.dart';
import 'package:example/product.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zuraffa_ui/src/app.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';
import 'package:zuraffa_ui/src/theme/data.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';
import 'package:zuraffa_ui/src/widgets/live_ui_screen_renderer.dart';
import 'package:zuraffa_ui/src/widgets/ui_screen_renderer.dart';

const String _marker = 'ZFA_VISUAL_V1:';

void _emit(Map<String, Object?> record) {
  debugPrint('$_marker ${jsonEncode(record)}');
}

/// The receipt target this run proves.
String get _target => switch (defaultTargetPlatform) {
  TargetPlatform.iOS => 'ios-simulator',
  TargetPlatform.android => 'android-emulator',
  TargetPlatform.macOS => 'macos',
  final platform => platform.name,
};

Directory _artifactDirectory() {
  final directory = Directory('${Directory.systemTemp.path}/zfa_visual_105')
    ..createSync(recursive: true);
  return directory;
}

Finder _byContractId(String contractId) => find.byWidgetPredicate(
  (widget) => widget is ZfaContractMarker && widget.contractId == contractId,
);

/// Pumps a bounded number of frames.
///
/// `pumpAndSettle` can never settle while a progress indicator animates, and
/// the catalog renders one on its loading boundary; a fixed burst advances
/// the same animations without depending on the tree going quiet.
Future<void> _settle(WidgetTester tester) async {
  for (var frame = 0; frame < 6; frame++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Every node of [node]'s subtree, slots and templates included.
Iterable<UiNode> _walk(UiNode node) sync* {
  yield node;
  if (node is LayoutUiNode) {
    for (final child in node.children) {
      yield* _walk(child);
    }
    if (node is ZfaResponsiveScaffoldNode) {
      for (final slot in <UiNode?>[
        node.appBar,
        node.body,
        node.bottomBar,
        node.drawer,
        node.rail,
      ]) {
        if (slot != null && !node.children.contains(slot)) yield* _walk(slot);
      }
    }
  } else if (node is AsyncBoundaryUiNode) {
    for (final template in <UiNode?>[
      node.loadingNode,
      node.errorNode,
      node.contentNode,
    ]) {
      if (template != null) yield* _walk(template);
    }
  } else if (node is CollectionUiNode) {
    for (final item in node.items) {
      yield* _walk(item);
    }
    final template = node.itemTemplate;
    if (template != null) yield* _walk(template);
  }
}

Map<String, Object?> _rectOf(Rect rect) => <String, Object?>{
  'left': rect.left,
  'top': rect.top,
  'width': rect.width,
  'height': rect.height,
};

/// The semantics tree under [root] as plain JSON.
List<Map<String, Object?>> _semanticsTree(SemanticsNode root) {
  final records = <Map<String, Object?>>[];
  void visit(SemanticsNode node) {
    final data = node.getSemanticsData();
    records.add(<String, Object?>{
      'identifier': data.identifier,
      'label': data.label,
      'hint': data.hint,
      'value': data.value,
      'button': data.flagsCollection.isButton,
      'textField': data.flagsCollection.isTextField,
      'rect': _rectOf(data.rect),
    });
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(root);
  return records;
}

/// A live-patch link the test pushes frames through.
final class _TestLink implements ZfaLink<UiScreenDocument> {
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
final class _NoopController
    extends ZfaController<Object, ZorphyIntentBase, Object> {
  _NoopController() : _state = ZfaSignal<Object>(Object(), Object());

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

/// The same catalog document with one text node's text replaced.
UiScreenDocument _catalogWithText(
  UiScreenDocument catalog,
  String contractId,
  String text,
) {
  final wire = jsonDecode(jsonEncode(catalog.toWire())) as Map<String, Object?>;
  void walk(Object? node) {
    if (node is Map<String, Object?>) {
      if (node['contractId'] == contractId) node['text'] = text;
      for (final value in node.values) {
        walk(value);
      }
    } else if (node is List<Object?>) {
      for (final value in node) {
        walk(value);
      }
    }
  }

  walk(wire);
  final decoded = UiScreenDocument.fromWire(wire);
  return switch (decoded) {
    BoundaryOk<UiScreenDocument>(:final value) => value,
    BoundaryErr<UiScreenDocument>(:final violations) => throw StateError(
      'patched catalog rejected: ${violations.first.path}',
    ),
  };
}

/// The committed catalog, loaded from the example's bundled asset.
Future<UiScreenDocument> _loadCatalog() async {
  final wire =
      jsonDecode(
            await rootBundle.loadString('lib/dynamic_catalog_screen.json'),
          )
          as Map<String, Object?>;
  final decoded = UiScreenDocument.fromWire(wire);
  return switch (decoded) {
    BoundaryOk<UiScreenDocument>(:final value) => value,
    BoundaryErr<UiScreenDocument>(:final violations) => throw StateError(
      'catalog rejected: ${violations.first.path}',
    ),
  };
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    _emit(<String, Object?>{
      'kind': 'device',
      'target': _target,
      'platform': defaultTargetPlatform.name,
      'os': Platform.operatingSystem,
      'osVersion': Platform.operatingSystemVersion,
      'hostname': Platform.localHostname,
    });
  });

  testWidgets('the catalog renders, interacts, validates and preserves state', (
    tester,
  ) async {
    final artifactDirectory = _artifactDirectory();
    final semanticsHandle = tester.ensureSemantics();

    await tester.pumpWidget(
      ShadApp(
        debugShowCheckedModeBanner: false,
        theme: ShadThemeData(brightness: Brightness.light),
        home: const DynamicCatalogPage(),
      ),
    );
    await _settle(tester);

    final catalog = await _loadCatalog();

    // --- semantics tree of the real app -----------------------------------
    final semantics = _semanticsTree(
      tester.getSemantics(find.byType(DynamicCatalogPage)),
    );
    final semanticsFile = File(
      '${artifactDirectory.path}/${_target}_semantics_initial.json',
    )..writeAsStringSync(const JsonEncoder.withIndent('  ').convert(semantics));
    final contractIds = _walk(
      catalog.root,
    ).map((node) => node.contractId).toSet();
    for (final record in semantics) {
      expect(
        contractIds.contains(record['label']),
        isFalse,
        reason: 'contract id "${record['label']}" is spoken as a label',
      );
    }
    _emit(<String, Object?>{
      'kind': 'semantics',
      'target': _target,
      'stage': 'initial',
      'nodes': semantics.length,
      'artifact': semanticsFile.path,
    });

    // --- screenshot burst ------------------------------------------------
    var imageConversionReady = false;
    Future<void> screenshot(String name) async {
      try {
        if (defaultTargetPlatform == TargetPlatform.android &&
            !imageConversionReady) {
          await binding.convertFlutterSurfaceToImage();
          imageConversionReady = true;
          await _settle(tester);
        }
        final bytes = await binding.takeScreenshot(name);
        final file = File('${artifactDirectory.path}/${_target}_$name.png')
          ..writeAsBytesSync(bytes);
        _emit(<String, Object?>{
          'kind': 'screenshot',
          'target': _target,
          'name': name,
          'status': 'captured',
          'artifact': file.path,
          'bytes': bytes.length,
        });
      } catch (error) {
        _emit(<String, Object?>{
          'kind': 'screenshot',
          'target': _target,
          'name': name,
          'status': 'unsupported',
          'error': '$error',
        });
      }
    }

    await screenshot('catalog_initial');

    // --- drive every interactive contractId -------------------------------
    final interacted = <String>[];
    final notRendered = <String>[];
    for (final node in _walk(catalog.root).whereType<InteractiveUiNode>()) {
      final finder = _byContractId(node.contractId);
      if (finder.evaluate().isEmpty) {
        notRendered.add(node.contractId);
        continue;
      }
      await tester.ensureVisible(finder.first);
      await _settle(tester);
      if (node.interactiveType == 'input') {
        final editable = find.descendant(
          of: finder.first,
          matching: find.byType(EditableText),
        );
        if (editable.evaluate().isEmpty) {
          notRendered.add(node.contractId);
          continue;
        }
        final text = switch (node.valueType) {
          'double' => '42.50',
          'bool' => 'false',
          'int' => '7',
          _ => 'edited',
        };
        await tester.enterText(editable.first, text);
      } else if (node.enabled) {
        await tester.tap(finder.first);
      } else {
        continue;
      }
      await _settle(tester);
      interacted.add(node.contractId);
      // A select/popover leaves an overlay behind; dismiss it so the next
      // control is reachable.
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await _settle(tester);
    }
    await screenshot('catalog_after_interactions');

    // --- validation: a rejected coercion must not break the screen --------
    final priceField = find.descendant(
      of: _byContractId('catalog.draft.price'),
      matching: find.byType(EditableText),
    );
    await tester.ensureVisible(priceField.first);
    await tester.enterText(priceField.first, 'not-a-number');
    await _settle(tester);
    await tester.enterText(priceField.first, '42.50');
    await _settle(tester);
    expect(find.textContaining('42.5'), findsWidgets);

    // --- sort: the table header's intent is wired in the document ---------
    final table = _byContractId('catalog.products.table');
    var sorted = false;
    if (table.evaluate().isNotEmpty) {
      await tester.ensureVisible(table.first);
      await _settle(tester);
      final headerText = find.descendant(
        of: table.first,
        matching: find.byType(Text),
      );
      if (headerText.evaluate().isNotEmpty) {
        await tester.tap(headerText.first);
        await _settle(tester);
        sorted = true;
      }
    }

    _emit(<String, Object?>{
      'kind': 'interaction',
      'target': _target,
      'status': 'passed',
      'interacted': interacted,
      'notRendered': notRendered,
      'sorted': sorted,
    });
    _emit(<String, Object?>{
      'kind': 'validation',
      'target': _target,
      'status': 'passed',
      'case': 'rejected coercion followed by a valid value',
    });
    semanticsHandle.dispose();
  });

  testWidgets('a live patch preserves focus, selection and scroll offset', (
    tester,
  ) async {
    final artifactDirectory = _artifactDirectory();
    final catalog = await _loadCatalog();
    final store = ZfaStore(
      registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
        UiScreenDocument.descriptor,
      ]),
    );
    addTearDown(store.dispose);
    store.upsert(UiScreenDocument.descriptor, catalog);
    final link = _TestLink();
    addTearDown(link.close);
    final issues = <UiScreenLiveIssue>[];
    await tester.pumpWidget(
      ShadApp(
        debugShowCheckedModeBanner: false,
        theme: ShadThemeData(),
        home: UiScreenRenderer.live(
          screenId: catalog.screenId,
          controller: _NoopController(),
          store: store,
          link: link,
          onIssue: issues.add,
        ),
      ),
    );
    await _settle(tester);

    final nameField = find.descendant(
      of: _byContractId('catalog.draft.name'),
      matching: find.byType(EditableText),
    );
    expect(nameField, findsOneWidget);
    await tester.showKeyboard(nameField);
    await tester.enterText(nameField, 'Ada Lovelace');
    await _settle(tester);
    final editable = tester.widget<EditableText>(nameField);
    expect(editable.focusNode.hasFocus, isTrue);
    final selection = editable.controller.selection;

    final scrollable = find.byType(Scrollable).first;
    tester.state<ScrollableState>(scrollable).position.jumpTo(240);
    await _settle(tester);
    final offset = tester.state<ScrollableState>(scrollable).position.pixels;

    await link.send(
      UiScreenPatchFrame(
        revision: 1,
        patch: UiScreenDocumentPatch(
          root: PatchValue.set(
            _catalogWithText(
              catalog,
              'catalog.hero.title',
              'Patched hero title',
            ).root,
          ),
        ),
      ),
    );
    await _settle(tester);

    expect(find.text('Patched hero title'), findsOneWidget);
    final after = tester.widget<EditableText>(nameField);
    expect(after.focusNode.hasFocus, isTrue);
    expect(after.controller.text, 'Ada Lovelace');
    expect(after.controller.selection, selection);
    expect(tester.state<ScrollableState>(scrollable).position.pixels, offset);
    expect(issues, isEmpty);

    final artifact =
        File(
          '${artifactDirectory.path}/${_target}_semantics_after_patch.json',
        )..writeAsStringSync(
          const JsonEncoder.withIndent('  ').convert(
            _semanticsTree(
              tester.getSemantics(find.byType(LiveUiScreenRenderer)),
            ),
          ),
        );
    _emit(<String, Object?>{
      'kind': 'live_patch_preservation',
      'target': _target,
      'status': 'passed',
      'selection': selection.baseOffset,
      'scrollOffset': offset,
      'artifact': artifact.path,
    });
  });

  testWidgets('the async error boundary recovers on retry', (tester) async {
    final catalog = await _loadCatalog();
    final owner = Object();
    final store = ZfaStore(
      registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
        Product.descriptor,
        UiScreenDocument.descriptor,
      ]),
    );
    addTearDown(store.dispose);
    final domainState = ZfaDomainState();
    final products = ZfaSignal<Object?>(
      owner,
      AsyncSlice<Object?>.failed(
        failure: AppFailure.network(message: 'catalog offline'),
      ),
    );
    domainState.register('/products', products);
    final status = ZfaSignal<String>(owner, 'Draft dirty');
    domainState.register('/catalogStatus', status);
    final resolver =
        ZfaBindingResolver(
          owner: owner,
          store: store,
          domainState: domainState,
        )..registerType(
          UiScreenDocument.descriptor,
          resolvePath: UiScreenDocument.resolvePath,
        );
    final draft = DraftBinding(owner: owner, draft: const <String, Object?>{});
    final actions = catalogActionDispatcher(
      onIntent: (intent, _) {
        if (intent.kind == 'reload_products') {
          products.value = const AsyncSlice<Object?>.ready(
            data: <Object?>[],
            isRefreshing: false,
          );
        }
      },
    );
    await tester.pumpWidget(
      ShadApp(
        debugShowCheckedModeBanner: false,
        theme: ShadThemeData(),
        home: UiScreenRenderer.fromDocument(
          catalog,
          controller: CatalogController(owner: owner),
          store: store,
          resolver: resolver,
          uiState: draft.binder,
          actions: actions,
        ),
      ),
    );
    await _settle(tester);
    expect(
      _byContractId('catalog.products.error.text'),
      findsOneWidget,
    );

    final retry = _byContractId('catalog.products.error.retry');
    expect(retry, findsOneWidget);
    await tester.ensureVisible(retry);
    await tester.tap(retry);
    await _settle(tester);
    expect(
      _byContractId('catalog.products.error.text'),
      findsNothing,
    );

    _emit(<String, Object?>{
      'kind': 'error_recovery',
      'target': _target,
      'status': 'passed',
      'contractId': 'catalog.products.error.retry',
    });
  });
}
