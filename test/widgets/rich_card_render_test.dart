// #268: a realistic Score Card renders from pure JSON.
//
// The document below is the acceptance fixture: a header with an avatar and a
// badge, a hero metric with a star rating, flex-aligned progress rows, a
// collapsible accordion breakdown and a clickable card action. It goes through
// the wire boundary and the default registry with no SlotUiNode escape hatch,
// and every assertion runs on the rendered surface.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_flutter/zuraffa_flutter.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/ast/ui_style.dart';
import 'package:zuraffa_ui/src/ast/ui_theme_tokens.dart';
import 'package:zuraffa_ui/src/boundary/ui_screen_boundary_parser.dart';
import 'package:zuraffa_ui/src/components/card.dart';
import 'package:zuraffa_ui/src/dispatch/ui_action_dispatcher.dart';
import 'package:zuraffa_ui/src/dispatch/ui_action_template.dart';
import 'package:zuraffa_ui/src/registry/ui_render_context.dart';
import 'package:zuraffa_ui/src/registry/zfa_theme_scope.dart';
import 'package:zuraffa_ui/src/registry/zfa_widget_registry.dart';
import 'package:zuraffa_ui/src/theme/color_scheme/slate.dart';
import 'package:zuraffa_ui/src/theme/data.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';
import 'package:zuraffa_ui/src/widgets/ui_screen_renderer.dart';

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

  @override
  ZfaSignal<Object> get state => _state;

  @override
  Future<Result<Object?, AppFailure>> dispatch(
    ZorphyIntentBase intent,
    ZfaContext ctx,
  ) async {
    dispatched.add(intent);
    sourceContractIds.add(ctx.metadata['sourceContractId'] as String?);
    _state.value = (_state.value as int) + 1;
    return const Result<Object?, AppFailure>.ok(null);
  }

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

/// The acceptance fixture: a Score Card as pure wire JSON.
Map<String, Object?> scoreCardWire() => <String, Object?>{
  'screenId': 'score-card',
  'title': 'Score card',
  'schemaVersion': 8,
  'initialLocalParams': <String, Object?>{},
  'root': <String, Object?>{
    'nodeType': 'zfa_card_node',
    'contractId': 'score.card',
    'padding': 16,
    'gap': 12,
    'elevation': 2,
    'onTapIntent': <String, Object?>{'kind': 'test_intent', 'id': 'open'},
    'children': <Object?>[
      <String, Object?>{
        'nodeType': 'zfa_row_node',
        'contractId': 'score.header',
        'mainAxisAlignment': 'spaceBetween',
        'crossAxisAlignment': 'center',
        'children': <Object?>[
          <String, Object?>{
            'nodeType': 'zfa_avatar_node',
            'contractId': 'score.avatar',
            'fallback': 'ZA',
            'size': 40,
          },
          <String, Object?>{
            'nodeType': 'zfa_column_node',
            'contractId': 'score.identity',
            'children': <Object?>[
              <String, Object?>{
                'nodeType': 'zfa_text_node',
                'contractId': 'score.name',
                'text': 'Acme Corp',
              },
              <String, Object?>{
                'nodeType': 'zfa_badge_node',
                'contractId': 'score.badge',
                'text': 'Premium',
                'variant': 'secondary',
              },
            ],
          },
          <String, Object?>{
            'nodeType': 'zfa_spacer_node',
            'contractId': 'score.spacer',
          },
          <String, Object?>{
            'nodeType': 'zfa_icon_node',
            'contractId': 'score.chevron',
            'icon': 'chevron-right',
          },
        ],
      },
      <String, Object?>{
        'nodeType': 'zfa_divider_node',
        'contractId': 'score.divider',
      },
      <String, Object?>{
        'nodeType': 'zfa_row_node',
        'contractId': 'score.hero',
        'gap': 8,
        'children': <Object?>[
          <String, Object?>{
            'nodeType': 'zfa_metric_node',
            'contractId': 'score.metric',
            'label': 'Health score',
            'value': '86',
            'delta': '+4',
            'trend': 'up',
            'style': <String, Object?>{'flex': 2},
          },
          <String, Object?>{
            'nodeType': 'zfa_rating_node',
            'contractId': 'score.rating',
            'score': 4.5,
            'maxScore': 5,
            'count': 128,
            'style': <String, Object?>{'flex': 1},
          },
        ],
      },
      <String, Object?>{
        'nodeType': 'zfa_column_node',
        'contractId': 'score.progress',
        'gap': 6,
        'children': <Object?>[
          for (final (label, value) in <(String, double)>[
            ('Uptime', 0.92),
            ('Latency', 0.74),
            ('Errors', 0.12),
          ])
            <String, Object?>{
              'nodeType': 'zfa_row_node',
              'contractId': 'score.progress.${label.toLowerCase()}',
              'gap': 8,
              'children': <Object?>[
                <String, Object?>{
                  'nodeType': 'zfa_text_node',
                  'contractId': 'score.progress.${label.toLowerCase()}.label',
                  'text': label,
                  'style': <String, Object?>{'flex': 1},
                },
                <String, Object?>{
                  'nodeType': 'zfa_progress_node',
                  'contractId': 'score.progress.${label.toLowerCase()}.bar',
                  'value': value,
                  'style': <String, Object?>{'flex': 3},
                },
              ],
            },
        ],
      },
      <String, Object?>{
        'nodeType': 'zfa_tabs_node',
        'contractId': 'score.tabs',
        'labels': <String>['Breakdown', 'History'],
        'children': <Object?>[
          <String, Object?>{
            'nodeType': 'zfa_accordion_node',
            'contractId': 'score.breakdown',
            'labels': <String>['Performance', 'Reliability'],
            'allowMultiple': true,
            'initialOpen': <int>[0],
            'children': <Object?>[
              <String, Object?>{
                'nodeType': 'zfa_wrap_node',
                'contractId': 'score.chips',
                'spacing': 8,
                'runSpacing': 8,
                'children': <Object?>[
                  <String, Object?>{
                    'nodeType': 'zfa_badge_node',
                    'contractId': 'score.chip.api',
                    'text': 'API 99.9%',
                  },
                  <String, Object?>{
                    'nodeType': 'zfa_badge_node',
                    'contractId': 'score.chip.latency',
                    'text': 'Latency 120ms',
                  },
                ],
              },
              <String, Object?>{
                'nodeType': 'zfa_alert_node',
                'contractId': 'score.alert',
                'title': 'Degraded',
                'text': 'One region is slow',
                'variant': 'destructive',
                'icon': 'circle-alert',
              },
            ],
          },
          <String, Object?>{
            'nodeType': 'zfa_text_node',
            'contractId': 'score.history',
            'text': 'No history yet',
          },
        ],
      },
    ],
  },
};

void main() {
  final theme = ShadThemeData(
    brightness: Brightness.light,
    colorScheme: const ShadSlateColorScheme.light(),
  );

  Future<void> pumpWire(
    WidgetTester tester,
    Map<String, Object?> wire, {
    UiActionDispatcher? actions,
  }) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ShadTheme(
        data: theme,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(size: Size(420, 900)),
            child: ZfaThemeScope(
              tokens: ZfaThemeTokens.fromThemeData(theme),
              child: SingleChildScrollView(
                child: UiScreenRenderer.fromWire(
                  wire,
                  controller: _TestController(),
                  store: ZfaStore(registry: ZfaTypeRegistry()),
                  actions: actions,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Every node of [node]'s subtree, layout children and templates included.
  Iterable<UiNode> walk(UiNode node) sync* {
    yield node;
    if (node is LayoutUiNode) {
      for (final child in node.children) {
        yield* walk(child);
      }
    }
    if (node is CollectionUiNode) {
      for (final item in node.items) {
        yield* walk(item);
      }
    }
    if (node is AsyncBoundaryUiNode) {
      for (final template in <UiNode?>[
        node.loadingNode,
        node.errorNode,
        node.contentNode,
      ]) {
        if (template != null) yield* walk(template);
      }
    }
  }

  group('Score Card', () {
    test('the fixture uses no slot escape hatch', () {
      final parsed = const UiScreenBoundaryParser().parse(scoreCardWire());

      expect(parsed.isOk, isTrue, reason: '${scoreCardWire()}');
      final nodes = walk(parsed.valueOrNull!.root).toList();
      expect(nodes.whereType<SlotUiNode>(), isEmpty);
      expect(
        nodes.map((node) => node.contractId).toSet(),
        hasLength(nodes.length),
      );
      // Every variant this issue added shows up in the one fixture.
      expect(nodes.whereType<ZfaAvatarNode>(), isNotEmpty);
      expect(nodes.whereType<ZfaMetricNode>(), isNotEmpty);
      expect(nodes.whereType<ZfaRatingNode>(), isNotEmpty);
      expect(nodes.whereType<ZfaProgressNode>(), isNotEmpty);
      expect(nodes.whereType<ZfaAccordionNode>(), isNotEmpty);
      expect(nodes.whereType<ZfaTabsNode>(), isNotEmpty);
      expect(nodes.whereType<ZfaWrapNode>(), isNotEmpty);
      expect(nodes.whereType<ZfaDividerNode>(), isNotEmpty);
      expect(nodes.whereType<ZfaSpacerNode>(), isNotEmpty);
      expect(nodes.whereType<ZfaAlertNode>(), isNotEmpty);
    });

    testWidgets('renders cleanly through UiScreenRenderer.fromWire', (
      tester,
    ) async {
      await pumpWire(tester, scoreCardWire());

      expect(tester.takeException(), isNull);
      expect(find.byType(ZfaUnknownNode), findsNothing);
      expect(find.text('Acme Corp'), findsOneWidget);
      expect(find.text('Premium'), findsOneWidget);
      expect(find.text('85'), findsNothing);
      expect(find.text('86'), findsOneWidget);
      expect(find.text('+4'), findsOneWidget);
      expect(find.text('Uptime'), findsOneWidget);
      expect(find.text('Breakdown'), findsOneWidget);
      expect(find.text('Performance'), findsOneWidget);
    });

    testWidgets('a flex style sizes a leaf inside its row', (tester) async {
      await pumpWire(tester, scoreCardWire());

      final flexes = tester
          .widgetList<Flexible>(find.byType(Flexible))
          .where((flexible) => flexible.child is ZfaContractMarker)
          .map((flexible) => flexible.flex)
          .toList();
      // The three progress rows are label flex 1 + bar flex 3, the hero row
      // is metric flex 2 + rating flex 1.
      expect(flexes, <int>[2, 1, 1, 3, 1, 3, 1, 3]);
    });

    testWidgets('the card action dispatches its intent on tap', (
      tester,
    ) async {
      final controller = _TestIntentController();
      final dispatcher = UiActionDispatcher(
        codecs: ZfaIntentCodecRegistry(
          decoders: <String, ZfaIntentDecoder>{'test_intent': _testDecoder},
        ),
        controller: controller,
      );

      await pumpWire(tester, scoreCardWire(), actions: dispatcher);
      await tester.tap(find.byType(ShadCard));
      await tester.pumpAndSettle();

      expect(controller.dispatched, hasLength(1));
      expect((controller.dispatched.single as _TestIntent).id, 'open');
      expect(controller.sourceContractIds.single, 'score.card');
    });
  });

  group('divider bounds', () {
    Map<String, Object?> document(UiNode root) => UiScreenDocument.fromTrusted(
      screenId: 'rules',
      title: 'Rules',
      schemaVersion: 8,
      root: root,
      initialLocalParams: const <String, Object?>{},
    ).toWire();

    testWidgets('a rule on an unbounded axis degrades instead of throwing', (
      tester,
    ) async {
      // A horizontal rule inside a row is unbounded in width, a vertical rule
      // inside a column is unbounded in height: the engine separator is
      // infinite on that axis, so the renderer must not hand it one.
      await pumpWire(
        tester,
        document(
          ZfaRowNode.fromTrusted(
            contractId: 'row.rules',
            children: const <UiNode>[
              ZfaDividerNode.fromTrusted(contractId: 'rule.horizontal'),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);

      await pumpWire(
        tester,
        document(
          ZfaColumnNode.fromTrusted(
            contractId: 'column.rules',
            children: const <UiNode>[
              ZfaDividerNode.fromTrusted(
                contractId: 'rule.vertical',
                orientation: 'vertical',
              ),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('UiStyle layout enforcement', () {
    testWidgets('width, maxWidth, margin and alignment decorate the node', (
      tester,
    ) async {
      final wire = UiScreenDocument.fromTrusted(
        screenId: 'styled',
        title: 'Styled',
        schemaVersion: 8,
        root: const ZfaTextNode.fromTrusted(
          contractId: 'styled.text',
          text: 'sized',
          style: UiStyle.fromTrusted(
            width: 120,
            height: 40,
            maxWidth: 200,
            margin: 8,
            alignment: 'centerRight',
          ),
        ),
        initialLocalParams: const <String, Object?>{},
      ).toWire();

      await pumpWire(tester, wire);

      expect(tester.takeException(), isNull);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is SizedBox && widget.width == 120 && widget.height == 40,
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is ConstrainedBox && widget.constraints.maxWidth == 200,
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Align &&
              widget.alignment == AlignmentDirectional.centerEnd,
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Padding &&
              widget.padding == const EdgeInsetsDirectional.all(8),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a token margin resolves through the theme', (tester) async {
      final wire = UiScreenDocument.fromTrusted(
        screenId: 'styled',
        title: 'Styled',
        schemaVersion: 8,
        root: const ZfaTextNode.fromTrusted(
          contractId: 'styled.text',
          text: 'spaced',
          style: UiStyle.fromTrusted(margin: 'space.md'),
        ),
        initialLocalParams: const <String, Object?>{},
      ).toWire();

      await pumpWire(tester, wire);

      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Padding &&
              widget.padding == const EdgeInsetsDirectional.all(16),
        ),
        findsOneWidget,
      );
    });
  });
}
