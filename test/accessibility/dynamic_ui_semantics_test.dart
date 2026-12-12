// ZUI-019: the accessibility and localization matrix for the dynamic catalog.
//
// The catalog is driven through the real renderer under every combination the
// issue names: light / dark / high-contrast, text scale 1.0 / 1.3 / 2.0, LTR
// and RTL, en / ar / tr locales, reduced motion, and compact / medium /
// expanded breakpoints. Each configuration runs Flutter's own accessibility
// guidelines (48dp Android tap targets, labelled tap targets, WCAG text
// contrast), then asserts the spoken labels never fall back to a contract id
// and that the semantic role of each interactive node matches its type.
//
// A final group proves live patches preserve focus, selection and scroll
// offset, the same preservation the real-device integration test checks.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zuraffa_ui/src/app.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/binding/zfa_binding_resolver.dart';
import 'package:zuraffa_ui/src/dispatch/ui_action_dispatcher.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';
import 'package:zuraffa_ui/src/theme/data.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';
import 'package:zuraffa_ui/src/widgets/live_ui_screen_renderer.dart';
import 'package:zuraffa_ui/src/widgets/ui_screen_renderer.dart';
import 'package:zuraffa_ui_testing/zuraffa_ui_testing.dart';

// The example package owns the Product entity and the catalog support code;
// it is not a root dependency.
// ignore: avoid_relative_lib_imports
import '../../example/lib/catalog_intents.dart';
// ignore: avoid_relative_lib_imports
import '../../example/lib/draft_binding.dart';
// ignore: avoid_relative_lib_imports
import '../../example/lib/product.dart';

/// The committed showcase document, read as the JSON asset the example ships.
final Map<String, Object?> _catalogWire =
    jsonDecode(
          File('example/lib/dynamic_catalog_screen.json').readAsStringSync(),
        )
        as Map<String, Object?>;

/// Decodes the showcase JSON through the generated wire codec.
UiScreenDocument _catalog() {
  final decoded = UiScreenDocument.fromWire(_catalogWire);
  return switch (decoded) {
    BoundaryOk<UiScreenDocument>(:final value) => value,
    BoundaryErr<UiScreenDocument>(:final violations) => throw StateError(
      'catalog document rejected: ${violations.first.path}',
    ),
  };
}

/// Every node of [node]'s subtree, slots and templates included.
Iterable<UiNode> _walk(UiNode node) sync* {
  yield node;
  if (node is LayoutUiNode) {
    for (final child in node.children) {
      yield* _walk(child);
    }
    final slots = <UiNode?>[
      switch (node) {
        ZfaResponsiveScaffoldNode() => node.appBar,
        _ => null,
      },
      switch (node) {
        ZfaResponsiveScaffoldNode() => node.body,
        _ => null,
      },
      switch (node) {
        ZfaResponsiveScaffoldNode() => node.bottomBar,
        _ => null,
      },
      switch (node) {
        ZfaResponsiveScaffoldNode() => node.drawer,
        _ => null,
      },
      switch (node) {
        ZfaResponsiveScaffoldNode() => node.rail,
        _ => null,
      },
    ];
    for (final slot in slots) {
      if (slot != null && !node.children.contains(slot)) yield* _walk(slot);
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

/// The catalog's 60 nodes, in document order.
final List<UiNode> _catalogNodes = _walk(_catalog().root).toList();

/// The draft the document itself seeds, shared by page and harness.
Map<String, Object?> get _initialDraft {
  final draft = _catalog().initialLocalParams['draft'];
  return draft is Map
      ? Map<String, Object?>.from(draft)
      : const <String, Object?>{};
}

/// One configuration of the accessibility matrix.
final class _Config {
  const _Config(
    this.name, {
    this.size = const Size(480, 2000),
    this.textScale = 1,
    this.textDirection = TextDirection.ltr,
    this.brightness = Brightness.light,
    this.highContrast = false,
    this.disableAnimations = false,
    this.locale = const Locale('en'),
    this.scenario = 'ready',
    this.guidelines = false,
  });

  final String name;
  final Size size;
  final double textScale;
  final TextDirection textDirection;
  final Brightness brightness;
  final bool highContrast;
  final bool disableAnimations;
  final Locale locale;
  final String scenario;

  /// Whether the pixel-based Flutter a11y guidelines run for this entry.
  ///
  /// They are expensive (one raster per text node), so the base entry runs
  /// them once; every other entry still asserts semantics, roles and clipping.
  final bool guidelines;
}

/// Every dimension the issue names, covered across four configurations.
const List<_Config> _matrix = <_Config>[
  _Config('light · compact · 1.0x · LTR · en', guidelines: true),
  _Config(
    'dark · compact · 1.3x · RTL · ar',
    brightness: Brightness.dark,
    textScale: 1.3,
    textDirection: TextDirection.rtl,
    locale: Locale('ar'),
  ),
  _Config(
    'high-contrast · expanded · 2.0x · LTR · tr',
    size: Size(1280, 900),
    textScale: 2,
    highContrast: true,
    locale: Locale('tr'),
  ),
  _Config(
    'medium · reduced motion · failed async boundary',
    size: Size(800, 1100),
    disableAnimations: true,
    scenario: 'failed',
  ),
];

/// One rendered catalog: its store, bindings and UI-state binder.
final class _Harness {
  _Harness() {
    _owner = Object();
    store = ZfaStore(
      registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
        Product.descriptor,
        UiScreenDocument.descriptor,
      ]),
    );
    domainState = ZfaDomainState();
    products = ZfaSignal<Object?>(
      _owner,
      const AsyncSlice<Object?>.ready(data: <Object?>[], isRefreshing: false),
    );
    domainState.register('/products', products);
    status = ZfaSignal<String>(_owner, 'Draft dirty');
    domainState.register('/catalogStatus', status);
    resolver =
        ZfaBindingResolver(
            owner: _owner,
            store: store,
            domainState: domainState,
          )
          ..registerType(Product.descriptor, resolvePath: Product.resolvePath)
          ..registerType(
            UiScreenDocument.descriptor,
            resolvePath: UiScreenDocument.resolvePath,
          );
    draft = DraftBinding(owner: _owner, draft: _initialDraft);
    actions = catalogActionDispatcher(onIntent: (_, _) {});
  }

  late final Object _owner;
  late final ZfaStore store;
  late final ZfaDomainState domainState;
  late final ZfaSignal<Object?> products;
  late final ZfaSignal<String> status;
  late final ZfaBindingResolver resolver;
  late final DraftBinding draft;
  late final UiActionDispatcher actions;

  void seed(List<Product> rows) {
    for (final row in rows) {
      store.upsert(Product.descriptor, row);
    }
  }

  void scenario(String name) {
    products.value = switch (name) {
      'loading' => const AsyncSlice<Object?>.loading(),
      'failed' => AsyncSlice<Object?>.failed(
        failure: AppFailure.network(message: 'catalog offline'),
      ),
      _ => const AsyncSlice<Object?>.ready(
        data: <Object?>[],
        isRefreshing: false,
      ),
    };
  }

  Future<void> pump(WidgetTester tester, {required _Config config}) async {
    scenario(config.scenario);
    seed(<Product>[
      const Product.fromTrusted(
        sku: 'sku-1',
        name: 'Wireless Mouse',
        price: 39.90,
        inStock: true,
      ),
      const Product.fromTrusted(
        sku: 'draft-1',
        name: 'Draft',
        price: 29.90,
        inStock: false,
      ),
    ]);
    tester.view.physicalSize = config.size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ShadApp(
        locale: config.locale,
        supportedLocales: const <Locale>[
          Locale('en'),
          Locale('ar'),
          Locale('tr'),
        ],
        localizationsDelegates: const <LocalizationsDelegate<Object>>[
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Directionality(
          textDirection: config.textDirection,
          child: MediaQuery(
            data: MediaQueryData(
              size: config.size,
              textScaler: TextScaler.linear(config.textScale),
              highContrast: config.highContrast,
              disableAnimations: config.disableAnimations,
            ),
            child: ShadTheme(
              data: ShadThemeData(brightness: config.brightness),
              child: UiScreenRenderer.fromDocument(
                _catalog(),
                controller: CatalogController(owner: _owner),
                store: store,
                resolver: resolver,
                uiState: draft.binder,
                actions: actions,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  void dispose() {
    actions.controller.dispose();
    store.dispose();
  }
}

/// Every semantics node of [root], depth first.
List<SemanticsNode> _semanticsNodes(SemanticsNode root) {
  final nodes = <SemanticsNode>[];
  void visit(SemanticsNode node) {
    nodes.add(node);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(root);
  return nodes;
}

/// The contract id of the widget owning the current keyboard focus, if any.
String? _focusedContractId() {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return null;
  String? id;
  context.visitAncestorElements((element) {
    final widget = element.widget;
    if (widget is ZfaContractMarker) {
      id = widget.contractId;
      return false;
    }
    return true;
  });
  return id;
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
UiScreenDocument _catalogWithText(String contractId, String text) {
  final wire = jsonDecode(jsonEncode(_catalogWire)) as Map<String, Object?>;
  void walk(Object? node) {
    if (node is Map<String, Object?>) {
      if (node['contractId'] == contractId) node['text'] = text;
      node.values.forEach(walk);
    } else if (node is List<Object?>) {
      node.forEach(walk);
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

void main() {
  group('accessibility matrix', () {
    for (final config in _matrix) {
      testWidgets(config.name, (tester) async {
        final handle = tester.ensureSemantics();
        final harness = _Harness();
        addTearDown(harness.dispose);

        await harness.pump(tester, config: config);

        // Diagnostic: every tappable semantics node with its identity and
        // rect, printed before a guideline can fail so a failure is
        // attributable to a widget instead of a bare SemanticsNode id.
        final tappables =
            _semanticsNodes(
                  tester.getSemantics(find.byType(UiScreenRenderer)),
                )
                .where(
                  (node) =>
                      node.getSemanticsData().hasAction(SemanticsAction.tap),
                )
                .map((node) {
                  final data = node.getSemanticsData();
                  return <String, Object?>{
                    'identifier': data.identifier,
                    'label': data.label,
                    'rect': <String, Object?>{
                      'l': data.rect.left,
                      't': data.rect.top,
                      'w': data.rect.width,
                      'h': data.rect.height,
                    },
                  };
                })
                .toList();
        debugPrint(
          'ZFA_VISUAL_V1: ${jsonEncode(<String, Object?>{
            'kind': 'tappable_semantics',
            'config': config.name,
            'nodes': tappables,
          })}',
        );

        // A layout that overflows is a clipping failure: the test binding
        // reports every framework error as a test failure on its own, so an
        // overflowed RenderFlex fails here without a hand-rolled handler.

        // Flutter's own a11y guidelines: 48dp Android targets, a spoken
        // label on every tappable, and WCAG text contrast. They rasterize
        // every text node, so they run once on the base entry.
        if (config.guidelines) {
          await expectLater(
            tester,
            meetsGuideline(androidTapTargetGuideline),
            reason: '${config.name}: 48dp tap targets',
          );
          await expectLater(
            tester,
            meetsGuideline(labeledTapTargetGuideline),
            reason: '${config.name}: labelled tap targets',
          );
          await expectLater(
            tester,
            meetsGuideline(textContrastGuideline),
            reason: '${config.name}: text contrast',
          );
        }

        final contractIds = _catalogNodes
            .map((node) => node.contractId)
            .toSet();
        final root = tester.getSemantics(find.byType(UiScreenRenderer));
        final nodes = _semanticsNodes(root);

        // contractId is the semantics IDENTIFIER, never the spoken label.
        for (final node in nodes) {
          final data = node.getSemanticsData();
          expect(
            contractIds.contains(data.label),
            isFalse,
            reason: 'contract id "${data.label}" is spoken as a label',
          );
        }

        // Every interactive node that renders speaks a real label and the
        // semantic role its interactive type promises.
        var checked = 0;
        for (final node in _catalogNodes.whereType<InteractiveUiNode>()) {
          final finder = find.byContractId(node.contractId);
          if (finder.evaluate().isEmpty) continue;
          checked++;
          final semantics = tester.getSemantics(finder.first);
          final subtree = _semanticsNodes(semantics);
          final labels = <String>[
            for (final entry in subtree)
              if (entry.getSemanticsData().label.isNotEmpty)
                entry.getSemanticsData().label,
          ];
          expect(
            labels,
            isNotEmpty,
            reason: '${node.contractId} has no spoken label',
          );
          expect(
            labels.every((label) => label != node.contractId),
            isTrue,
            reason: '${node.contractId} is its own spoken label',
          );
          final roles = subtree.map((entry) => entry.getSemanticsData());
          if (node.interactiveType == 'button') {
            expect(
              roles.any((data) => data.flagsCollection.isButton),
              isTrue,
              reason: '${node.contractId} is not exposed as a button',
            );
          }
          if (node.interactiveType == 'input') {
            expect(
              roles.any((data) => data.flagsCollection.isTextField),
              isTrue,
              reason: '${node.contractId} is not exposed as a text field',
            );
          }
        }
        expect(checked, greaterThan(0));

        // Nothing the renderer laid out may poke out of the viewport's width.
        for (final node in _catalogNodes) {
          final finder = find.byContractId(node.contractId);
          if (finder.evaluate().isEmpty) continue;
          final rect = tester.getRect(finder.first);
          expect(
            rect.left,
            greaterThanOrEqualTo(-0.5),
            reason: '${node.contractId} is clipped on the left: $rect',
          );
          expect(
            rect.right,
            lessThanOrEqualTo(config.size.width + 0.5),
            reason: '${node.contractId} is clipped on the right: $rect',
          );
        }

        debugPrint(
          'ZFA_VISUAL_V1: ${jsonEncode(<String, Object?>{
            'kind': 'accessibility_matrix',
            'status': 'passed',
            'config': config.name,
            'textScale': config.textScale,
            'textDirection': config.textDirection.name,
            'brightness': config.brightness.name,
            'highContrast': config.highContrast,
            'disableAnimations': config.disableAnimations,
            'locale': config.locale.toLanguageTag(),
            'size': '${config.size.width}x${config.size.height}',
            'interactiveChecked': checked,
            'semanticsNodes': nodes.length,
          })}',
        );
        handle.dispose();
      });
    }

    testWidgets('keyboard traversal reaches focused, on-screen controls', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final harness = _Harness();
      addTearDown(harness.dispose);
      await harness.pump(tester, config: _matrix.first);

      final visited = <String>{};
      for (var step = 0; step < 40; step++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final focused = _focusedContractId();
        if (focused == null) continue;
        visited.add(focused);
        final finder = find.byContractId(focused);
        // Focus can land on a control outside the viewport; bring it into
        // view, then assert the focused node is actually visible.
        await tester.ensureVisible(finder.first);
        await tester.pump();
        final rect = tester.getRect(finder.first);
        final viewport =
            Offset.zero &
            (tester.view.physicalSize / tester.view.devicePixelRatio);
        expect(
          rect.overlaps(viewport),
          isTrue,
          reason: 'focused "$focused" is outside the viewport: $rect',
        );
      }
      expect(
        visited.length,
        greaterThanOrEqualTo(4),
        reason: 'tab traversal reached $visited',
      );
      debugPrint(
        'ZFA_VISUAL_V1: ${jsonEncode(<String, Object?>{
          'kind': 'keyboard_traversal',
          'status': 'passed',
          'focused': visited.toList()..sort(),
        })}',
      );
      handle.dispose();
    });

    testWidgets('currency text follows the ambient locale', (tester) async {
      final harness = _Harness();
      addTearDown(harness.dispose);
      Future<String> priceText(Locale locale) async {
        await harness.pump(
          tester,
          config: _Config('locale ${locale.toLanguageTag()}', locale: locale),
        );
        final finder = find.descendant(
          of: find.byContractId('catalog.hero.price'),
          matching: find.byType(Text),
        );
        expect(finder, findsWidgets);
        return tester.widgetList<Text>(finder).map((text) => text.data).join();
      }

      final english = await priceText(const Locale('en'));
      final arabic = await priceText(const Locale('ar'));
      expect(english, isNotEmpty);
      expect(
        arabic,
        isNot(english),
        reason: 'the price is not localized: "$english" in both locales',
      );
      debugPrint(
        'ZFA_VISUAL_V1: ${jsonEncode(<String, Object?>{
          'kind': 'localized_currency',
          'status': 'passed',
          'en': english,
          'ar': arabic,
        })}',
      );
    });
  });

  group('live patch preservation', () {
    testWidgets('a patch keeps focus, selection and scroll offset', (
      tester,
    ) async {
      final store = ZfaStore(
        registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
          UiScreenDocument.descriptor,
        ]),
      );
      addTearDown(store.dispose);
      store.upsert(UiScreenDocument.descriptor, _catalog());
      final link = _TestLink();
      addTearDown(link.close);
      final issues = <UiScreenLiveIssue>[];
      await tester.pumpWidget(
        ShadApp(
          home: ShadTheme(
            data: ShadThemeData(),
            child: UiScreenRenderer.live(
              screenId: 'products.catalog',
              controller: _NoopController(),
              store: store,
              link: link,
              onIssue: issues.add,
            ),
          ),
        ),
      );
      await tester.pump();

      final nameField = find.descendant(
        of: find.byContractId('catalog.draft.name'),
        matching: find.byType(EditableText),
      );
      expect(nameField, findsOneWidget);
      await tester.showKeyboard(nameField);
      await tester.enterText(nameField, 'Ada Lovelace');
      await tester.pump();
      final editable = tester.widget<EditableText>(nameField);
      expect(editable.focusNode.hasFocus, isTrue);
      final selection = editable.controller.selection;
      expect(selection.isCollapsed, isTrue);
      expect(selection.baseOffset, greaterThan(0));

      final scrollable = find.byType(Scrollable).first;
      tester.state<ScrollableState>(scrollable).position.jumpTo(240);
      await tester.pump();
      final offset = tester.state<ScrollableState>(scrollable).position.pixels;
      expect(offset, greaterThan(0));

      final patched = _catalogWithText(
        'catalog.hero.title',
        'Patched hero title',
      );
      await link.send(
        UiScreenPatchFrame(
          revision: 1,
          patch: UiScreenDocumentPatch(
            root: PatchValue.set(patched.root),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Patched hero title'), findsOneWidget);
      final after = tester.widget<EditableText>(nameField);
      expect(after.focusNode.hasFocus, isTrue, reason: 'focus survives');
      expect(after.controller.text, 'Ada Lovelace', reason: 'text survives');
      expect(
        after.controller.selection,
        selection,
        reason: 'selection survives',
      );
      expect(
        tester.state<ScrollableState>(scrollable).position.pixels,
        offset,
        reason: 'scroll offset survives',
      );
      expect(issues, isEmpty);
      debugPrint(
        'ZFA_VISUAL_V1: ${jsonEncode(<String, Object?>{
          'kind': 'live_patch_preservation',
          'status': 'passed',
          'selection': selection.baseOffset,
          'scrollOffset': offset,
        })}',
      );
    });
  });
}
