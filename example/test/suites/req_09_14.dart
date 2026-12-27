import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zuraffa_ui/dynamic_ui.dart';
import 'package:zuraffa_ui/zfa.dart'
    show
        ShadApp,
        ShadThemeData,
        UiScreenLivePatchFrame,
        ZfaBindingResolver,
        ZfaDomainState,
        ZfaStringCoercion,
        ZfaUiStateBinder;
import 'package:zuraffa_ui_testing/zuraffa_ui_testing.dart';

final class _FakeIntent implements ZorphyIntentBase {
  const _FakeIntent(this.kind, this.payload);

  final String kind;
  final Map<String, Object?> payload;

  String intentDigest() => '$kind:${payload['id'] ?? ''}';
}

final class _FakeController
    extends ZfaController<Object, ZorphyIntentBase, Object> {
  _FakeController({this.failure, this.gate})
    : _state = ZfaSignal<Object>(Object(), Object());

  final AppFailure? failure;
  final Completer<void>? gate;
  final ZfaSignal<Object> _state;
  final List<_FakeIntent> dispatched = <_FakeIntent>[];

  @override
  ZfaSignal<Object> get state => _state;

  @override
  Future<Result<Object?, AppFailure>> dispatch(
    ZorphyIntentBase intent,
    ZfaContext ctx,
  ) async {
    if (intent is _FakeIntent) {
      dispatched.add(intent);
    }
    if (gate != null) {
      await gate!.future;
    }
    if (failure != null) {
      return Result<Object?, AppFailure>.err(failure!);
    }
    return const Result<Object?, AppFailure>.ok(null);
  }

  @override
  void dispose() {}
}

final class _FakeNavigation implements ZfaNavigationPort {
  _FakeNavigation({this.gate});

  final Completer<void>? gate;
  final List<String> calls = <String>[];

  @override
  ZfaRouteState get currentState => ZfaRouteState.fromTrusted(
    location: '/',
    path: '/',
    matchedLocation: '/',
  );

  @override
  List<ZfaRouteState> get windowStates => <ZfaRouteState>[currentState];

  @override
  Stream<ZfaRouteState> get stateStream => const Stream<ZfaRouteState>.empty();

  Future<Result<void, AppFailure>> _answer(String call) async {
    calls.add(call);
    if (gate != null) {
      await gate!.future;
    }
    return const Result<void, AppFailure>.ok(null);
  }

  @override
  Future<Result<void, AppFailure>> goNamed(
    String name, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required ZfaContext context,
  }) => _answer('go:$name');

  @override
  Future<Result<void, AppFailure>> goNamedScoped(
    String name, {
    String windowId = 'main',
    String? tabId,
    String? profileId,
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required ZfaContext context,
  }) => _answer('goScoped:$name');

  @override
  Future<Result<void, AppFailure>> openDeepLink(
    Uri uri, {
    required ZfaContext context,
  }) => _answer('deepLink:$uri');

  @override
  Future<Result<void, AppFailure>> pushNamed(
    String name, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required ZfaContext context,
  }) => _answer('push:$name');

  @override
  Future<Result<void, AppFailure>> replaceNamed(
    String name, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required ZfaContext context,
  }) => _answer('replace:$name');

  @override
  Future<Result<void, AppFailure>> pop(ZfaContext context) => _answer('pop');

  @override
  Future<void> dispose() async {}
}

final class _FakeXrayHook implements ZfaXrayActionHook {
  String? Function()? treeProvider;
  String? Function()? diffProvider;
  ZfaXrayActionHandler? actionHandler;

  @override
  void setTreeProvider(String? Function()? provider) => treeProvider = provider;

  @override
  void setDiffProvider(String? Function()? provider) => diffProvider = provider;

  @override
  void setActionHandler(ZfaXrayActionHandler? handler) =>
      actionHandler = handler;
}

void registerReq09To14({void Function()? onPassed}) {
  testWidgets('REQ-09: Theme tokens, style resolution & boundary error card', (
    tester,
  ) async {
    final standard = ZfaThemeTokens.fromThemeData(ShadThemeData());
    final highContrast = ZfaThemeTokens.fromThemeData(
      ShadThemeData(),
      contrast: ZfaContrast.high,
    );
    expect(standard.contrast, ZfaContrast.standard);
    expect(highContrast.contrast, ZfaContrast.high);
    expect(
      highContrast.color('text.muted'),
      highContrast.color('text.primary'),
    );
    expect(
      highContrast.color('surface.muted'),
      highContrast.color('surface.primary'),
    );

    const spacing = UiSpacing.fromTrusted(
      xs: 4,
      sm: 8,
      md: 16,
      lg: 24,
      xl: 32,
      xxl: 48,
    );
    expect(spacing.step('md'), 16);
    expect(spacing.step('space.xl'), 32);
    expect(spacing.step('unknown'), isNull);

    // Companion copyWith / equality / wire round-trip.
    const colorToken = UiColorToken.fromTrusted(
      name: 'accent.deal',
      alpha: 128,
    );
    expect(colorToken.copyWith(alpha: null).alpha, isNull);
    final decodedColor = UiColorToken.fromWire(colorToken.toWire());
    expect(decodedColor, isA<BoundaryOk<UiColorToken>>());
    expect((decodedColor as BoundaryOk<UiColorToken>).value, colorToken);

    const typeToken = UiTypographyToken.fromTrusted(name: 'text.headline');
    final decodedType = UiTypographyToken.fromWire(typeToken.toWire());
    expect((decodedType as BoundaryOk<UiTypographyToken>).value, typeToken);

    final decodedSpacing = UiSpacing.fromWire(spacing.toWire());
    expect((decodedSpacing as BoundaryOk<UiSpacing>).value, spacing);

    // Breakpoint style resolution.
    const bpStyles = UiBreakpointStyles.fromTrusted(
      compact: UiStyle.fromTrusted(spacing: 'space.sm'),
      medium: UiStyle.fromTrusted(spacing: 'space.md'),
      expanded: UiStyle.fromTrusted(spacing: 'space.lg'),
    );
    expect(bpStyles.forBreakpoint(ZfaBreakpoint.medium)?.spacing, 'space.md');
    const style = UiStyle.fromTrusted(
      background: 'surface.primary',
      foreground: 'text.primary',
      typography: 'text.body',
      spacing: 'space.md',
      breakpoints: bpStyles,
    );
    final resolved = style.resolve(
      standard,
      breakpoint: ZfaBreakpoint.expanded,
    );
    expect(resolved, isA<ZfaResolvedStyle>());
    expect(resolved.padding, const EdgeInsetsDirectional.all(24));

    // Secret redaction & UiBoundaryErrorCard overflow probe.
    final redacted = redactBoundaryActual(
      'Authorization: Bearer secret_token_1234567890 password=hunter2',
    );
    expect(redacted, isNot(contains('hunter2')));
    expect(redacted, isNot(contains('secret_token_1234567890')));

    await tester.pumpWidget(
      ShadApp(
        theme: ShadThemeData(),
        home: SizedBox(
          width: 320,
          child: UiBoundaryErrorCard(
            showDetails: true,
            violations: [
              FieldViolation(
                path: '/root/children[0]/deeply/nested/${'segment/' * 12}field',
                expected: 'String',
                actual: 'token=super_secret_value_1234567890',
                code: 'invalid_type',
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('super_secret_value'), findsNothing);
    expect(tester.takeException(), isNull);
    print(
      '[PASS] REQ-09: Theme Tokens, Style Resolution & Boundary Error Card',
    );
    onPassed?.call();
  });

  testWidgets('REQ-10: Widget registry, theme scope & action dispatch', (
    tester,
  ) async {
    final store = ZfaStore(registry: ZfaTypeRegistry());
    addTearDown(store.dispose);
    final registry = ZfaWidgetRegistry.defaultRegistry();
    registry.registerSlot(
      'demo.banner',
      (ctx, node) => Text('slot:${node.stringParam('label') ?? ''}'),
    );
    expect(registry.registeredSlotNames, contains('demo.banner'));

    final doc = UiScreenDocument.fromTrusted(
      screenId: 'req10',
      title: 'REQ-10',
      schemaVersion: 8,
      initialLocalParams: const <String, Object?>{},
      root: ZfaColumnNode.fromTrusted(
        contractId: 'req10.root',
        children: [
          SlotUiNode.fromTrusted(
            contractId: 'req10.slot.ok',
            slotName: 'demo.banner',
            slotParams: const <String, Object?>{'label': 'HelloSlot'},
          ),
          SlotUiNode.fromTrusted(
            contractId: 'req10.slot.missing',
            slotName: 'demo.absent',
          ),
        ],
      ),
    );

    final emptyRegistry = ZfaWidgetRegistry();
    await tester.pumpWidget(
      ShadApp(
        theme: ShadThemeData(),
        home: Column(
          children: [
            UiScreenRenderer.fromDocument(
              doc,
              controller: NoopZfaController(),
              store: store,
              registry: registry,
            ),
            ZfaThemeScope(
              tokens: ZfaThemeTokens.defaultTokens,
              child: Builder(
                builder: (ctx) {
                  expect(ZfaThemeScope.of(ctx), ZfaThemeTokens.defaultTokens);
                  final renderCtx = UiRenderContext(
                    controller: NoopZfaController(),
                    store: store,
                    registry: emptyRegistry,
                  );
                  return renderCtx.render(
                    const ZfaTextNode.fromTrusted(
                      contractId: 'req10.unknown',
                      text: 'fallback',
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('slot:HelloSlot'), findsOneWidget);
    expect(find.byType(ZfaUnknownSlot), findsOneWidget);
    expect(find.byType(ZfaUnknownNode), findsOneWidget);
    expect(find.byType(ZfaContractMarker), findsWidgets);

    const slotDiag = ZfaSlotDiagnostic(
      slotName: 'demo.absent',
      contractId: 'req10.slot.missing',
      availableSlots: ['demo.banner'],
    );
    expect(slotDiag.debugJson()['kind'], 'unknown-slot');

    // Verify all 7 UiActionOutcome concrete subclasses via exhaustive switch.
    final codecs = ZfaIntentCodecRegistry(
      decoders: <String, ZfaIntentDecoder>{
        'ping': (payload) => BoundaryOk<ZorphyIntentBase>(
          _FakeIntent('ping', payload),
        ),
      },
    );
    final okController = _FakeController();
    final okDispatcher = UiActionDispatcher(
      codecs: codecs,
      controller: okController,
    );
    const ctx = UiActionContext();

    String classify(UiActionOutcome outcome) => switch (outcome) {
      UiActionDispatched() => 'dispatched',
      UiActionFailed() => 'failed',
      UiActionBlockedInFlight() => 'blocked',
      UiActionRejected() => 'rejected',
      UiActionNavigated() => 'navigated',
      UiActionNavigationFailed() => 'navFailed',
      UiActionNavigationBlockedInFlight() => 'navBlocked',
    };

    expect(
      classify(
        await okDispatcher.dispatch(
          const {'kind': 'ping', 'id': '1'},
          context: ctx,
          sourceContractId: 'btn',
        ),
      ),
      'dispatched',
    );
    expect(
      intentDigestOf(const _FakeIntent('ping', {'id': '1'})),
      intentDigestOf(const _FakeIntent('ping', {'id': '1'})),
    );

    final failDispatcher = UiActionDispatcher(
      codecs: codecs,
      controller: _FakeController(
        failure: AppFailure.unexpected(message: 'boom'),
      ),
    );
    expect(
      classify(
        await failDispatcher.dispatch(
          const {'kind': 'ping', 'id': '2'},
          context: ctx,
          sourceContractId: 'btn',
        ),
      ),
      'failed',
    );

    final gate = Completer<void>();
    final slowDispatcher = UiActionDispatcher(
      codecs: codecs,
      controller: _FakeController(gate: gate),
    );
    final first = slowDispatcher.dispatch(
      const {'kind': 'ping', 'id': 'dup'},
      context: ctx,
      sourceContractId: 'btn',
    );
    final second = await slowDispatcher.dispatch(
      const {'kind': 'ping', 'id': 'dup'},
      context: ctx,
      sourceContractId: 'btn',
    );
    expect(classify(second), 'blocked');
    gate.complete();
    expect(classify(await first), 'dispatched');

    // Rejected unknown kind and malformed navigation payload.
    expect(
      classify(
        await okDispatcher.dispatch(
          const {'kind': 'unknown'},
          context: ctx,
          sourceContractId: 'btn',
        ),
      ),
      'rejected',
    );
    expect(
      classify(
        await okDispatcher.dispatch(
          const {'kind': uiNavigationIntentKind, 'mode': 'bogus'},
          context: ctx,
          sourceContractId: 'nav',
        ),
      ),
      'rejected',
    );

    // Navigation succeeded, failed, and blocked in flight.
    final navOk = _FakeNavigation();
    expect(
      classify(
        await okDispatcher.dispatch(
          const {
            'kind': uiNavigationIntentKind,
            'mode': 'push',
            'name': 'home',
          },
          context: ctx,
          sourceContractId: 'nav',
          navigation: navOk,
        ),
      ),
      'navigated',
    );
    expect(
      classify(
        await okDispatcher.dispatch(
          const {
            'kind': uiNavigationIntentKind,
            'mode': 'go',
            'name': 'missing',
          },
          context: ctx,
          sourceContractId: 'nav',
        ),
      ),
      'navFailed',
    );
    final navGate = Completer<void>();
    final slowNav = _FakeNavigation(gate: navGate);
    final navFirst = okDispatcher.dispatch(
      const {'kind': uiNavigationIntentKind, 'mode': 'push', 'name': 'dup'},
      context: ctx,
      sourceContractId: 'nav',
      navigation: slowNav,
    );
    final navSecond = await okDispatcher.dispatch(
      const {'kind': uiNavigationIntentKind, 'mode': 'push', 'name': 'dup'},
      context: ctx,
      sourceContractId: 'nav',
      navigation: slowNav,
    );
    expect(classify(navSecond), 'navBlocked');
    navGate.complete();
    expect(classify(await navFirst), 'navigated');

    // Row scope helper check.
    const rowScopeData = ZfaRowScopeData(
      rowPrefix: 'row-1',
      rowKey: 'row-1',
      templateContractId: 'tpl',
      child: SizedBox.shrink(),
    );
    expect(rowScopeData.rowPrefix, 'row-1');
    print('[PASS] REQ-10: Widget Registry, Theme Scope & Action Dispatch');
    onPassed?.call();
  });

  testWidgets('REQ-11: Display, interactive & layout node builders', (
    tester,
  ) async {
    expect(
      formatZfaMoney(
        const ZfaMoney(amountMinor: 1990, currencyCode: 'USD'),
        locale: const Locale('en', 'US'),
      ),
      r'$19.90',
    );
    expect(
      formatZfaMoney(
        const ZfaMoney(amountMinor: 1200, currencyCode: 'JPY'),
        locale: const Locale('en', 'US'),
      ),
      contains('1,200'),
    );
    expect(zfaNavigationRailWidth, 96);

    final store = ZfaStore(registry: ZfaTypeRegistry());
    addTearDown(store.dispose);
    final registry = ZfaWidgetRegistry();
    registerDisplayNodeBuilders(registry);
    registerInteractiveNodeBuilders(registry);
    registry.register<LayoutUiNode>(buildLayoutNode);

    final owner = Object();
    final uiStateSignal = ZfaSignal<Map<String, Object?>>(owner, {
      'name': 'Ada',
      'enabled': true,
      'val': 0.5,
    });
    final uiState = ZfaUiStateBinder();
    uiState.register<Map<String, Object?>, String>(
      pointer: 'ui:/name',
      state: uiStateSignal,
      lens: ZorphyLens<Map<String, Object?>, String>(
        path: '/name',
        get: (s) => s['name'] as String,
        set: (s, v) => {...s, 'name': v},
      ),
      coercion: const ZfaStringCoercion(),
    );

    final doc = UiScreenDocument.fromTrusted(
      screenId: 'req11',
      title: 'REQ-11',
      schemaVersion: 8,
      initialLocalParams: const <String, Object?>{'greeting': 'Hello'},
      root: ZfaResponsiveScaffoldNode.fromTrusted(
        contractId: 'req11.scaffold',
        appBar: const ZfaTextNode.fromTrusted(
          contractId: 'req11.appbar',
          text: 'AppBar Title',
        ),
        rail: const ZfaTextNode.fromTrusted(
          contractId: 'req11.rail',
          text: 'Rail Nav',
        ),
        bottomBar: const ZfaTextNode.fromTrusted(
          contractId: 'req11.bottom',
          text: 'Bottom Nav',
        ),
        children: const [],
        body: ZfaScrollNode.fromTrusted(
          contractId: 'req11.scroll',
          children: [
            ZfaColumnNode.fromTrusted(
              contractId: 'req11.col',
              gap: 4,
              children: [
                ZfaRowNode.fromTrusted(
                  contractId: 'req11.row',
                  children: [
                    ZfaTextNode.fromTrusted(
                      contractId: 'req11.text',
                      template: r'Greeting: ${local:/greeting}',
                    ),
                    ZfaBadgeNode.fromTrusted(
                      contractId: 'req11.badge',
                      text: 'New',
                      variant: 'secondary',
                    ),
                    ZfaTextNode.fromTrusted(
                      contractId: 'req11.hidden',
                      text: 'SHOULD_HIDE',
                      visibleWhen: 'false',
                    ),
                  ],
                ),
                ZfaStackNode.fromTrusted(
                  contractId: 'req11.stack',
                  children: [
                    ZfaImageNode.fromTrusted(
                      contractId: 'req11.image',
                      src: 'https://offline.invalid/missing.png',
                      alt: 'Offline image',
                      width: 24,
                      height: 24,
                    ),
                  ],
                ),
                ZfaGridNode.fromTrusted(
                  contractId: 'req11.grid',
                  crossAxisCount: 2,
                  children: [
                    ZfaPriceTagNode.fromTrusted(
                      contractId: 'req11.price',
                      price: 29.9,
                      compareAtPrice: 49.9,
                      currency: 'USD',
                    ),
                    ZfaIconNode.fromTrusted(
                      contractId: 'req11.icon',
                      icon: 'star',
                    ),
                  ],
                ),
                ZfaCardNode.fromTrusted(
                  contractId: 'req11.card',
                  children: [
                    ZfaProgressNode.fromTrusted(
                      contractId: 'req11.progress',
                      value: 0.6,
                    ),
                    ZfaDividerNode.fromTrusted(contractId: 'req11.divider'),
                    ZfaSpacerNode.fromTrusted(
                      contractId: 'req11.spacer',
                      size: 4,
                    ),
                    ZfaAvatarNode.fromTrusted(
                      contractId: 'req11.avatar',
                      fallback: 'ZU',
                    ),
                    ZfaAlertNode.fromTrusted(
                      contractId: 'req11.alert',
                      title: 'Heads up',
                      text: 'Demo alert',
                    ),
                    ZfaMetricNode.fromTrusted(
                      contractId: 'req11.metric',
                      label: 'Conversion',
                      value: '12.4%',
                      delta: '+2.1%',
                      trend: 'up',
                    ),
                    ZfaRatingNode.fromTrusted(
                      contractId: 'req11.rating',
                      score: 99,
                      maxScore: 5,
                      count: 10,
                    ),
                  ],
                ),
                ZfaWrapNode.fromTrusted(
                  contractId: 'req11.wrap',
                  children: [
                    InteractiveUiNode.fromTrusted(
                      contractId: 'req11.btn',
                      enabled: true,
                      interactiveType: 'button',
                      label: 'Click Me',
                    ),
                    InteractiveUiNode.fromTrusted(
                      contractId: 'req11.input',
                      enabled: true,
                      interactiveType: 'input',
                      bind: 'ui:/name',
                      label: 'Name',
                    ),
                    InteractiveUiNode.fromTrusted(
                      contractId: 'req11.toggle',
                      enabled: true,
                      interactiveType: 'toggle',
                      label: 'Active',
                    ),
                    InteractiveUiNode.fromTrusted(
                      contractId: 'req11.select',
                      enabled: true,
                      interactiveType: 'select',
                      options: ['A', 'B'],
                    ),
                    InteractiveUiNode.fromTrusted(
                      contractId: 'req11.slider',
                      enabled: true,
                      interactiveType: 'slider',
                      min: 0,
                      max: 10,
                    ),
                    InteractiveUiNode.fromTrusted(
                      contractId: 'req11.placeholder',
                      enabled: false,
                      interactiveType: 'unknown',
                      label: 'Placeholder',
                    ),
                  ],
                ),
                ZfaTabsNode.fromTrusted(
                  contractId: 'req11.tabs',
                  labels: ['Tab A', 'Tab B'],
                  children: [
                    ZfaTextNode.fromTrusted(
                      contractId: 'req11.t1',
                      text: 'Panel A',
                    ),
                    ZfaTextNode.fromTrusted(
                      contractId: 'req11.t2',
                      text: 'Panel B',
                    ),
                  ],
                ),
                ZfaAccordionNode.fromTrusted(
                  contractId: 'req11.accordion',
                  labels: ['Acc 1'],
                  children: [
                    ZfaTextNode.fromTrusted(
                      contractId: 'req11.a1',
                      text: 'Acc Body',
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );

    // Wide viewport renders rail instead of bottom bar.
    tester.view.physicalSize = const Size(1024, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ShadApp(
        theme: ShadThemeData(),
        home: UiScreenRenderer.fromDocument(
          doc,
          controller: NoopZfaController(),
          store: store,
          registry: registry,
          uiState: uiState,
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Rail Nav'), findsOneWidget);
    expect(find.text('Bottom Nav'), findsNothing);
    expect(find.text('SHOULD_HIDE'), findsNothing);
    expect(find.text('Greeting: Hello'), findsOneWidget);
    expect(find.byType(ZfaTextDisplay), findsWidgets);
    expect(find.byType(ZfaBadgeDisplay), findsOneWidget);
    expect(find.byType(ZfaImageDisplay), findsOneWidget);
    expect(find.byType(ZfaPriceTagDisplay), findsOneWidget);
    expect(find.byType(ZfaIconDisplay), findsOneWidget);
    expect(find.byType(ZfaProgressDisplay), findsOneWidget);
    expect(find.byType(ZfaDividerDisplay), findsOneWidget);
    expect(find.byType(ZfaSpacerDisplay), findsOneWidget);
    expect(find.byType(ZfaAvatarDisplay), findsOneWidget);
    expect(find.byType(ZfaAlertDisplay), findsOneWidget);
    expect(find.byType(ZfaMetricDisplay), findsOneWidget);
    expect(find.byType(ZfaRatingDisplay), findsOneWidget);
    expect(find.byType(ZfaTemplateText), findsOneWidget);
    expect(find.byType(ZfaButtonNode), findsOneWidget);
    expect(find.byType(ZfaInputNode), findsOneWidget);
    expect(find.byType(ZfaToggleNode), findsOneWidget);
    expect(find.byType(ZfaSelectNode), findsOneWidget);
    expect(find.byType(ZfaSliderNode), findsOneWidget);
    expect(find.byType(ZfaPlaceholderNode), findsOneWidget);

    // The wide viewport must render clean: any pending exception here (from
    // the responsive scaffold or the offline req11.image load) fails the test
    // instead of being swallowed later by the compact-pump assertion.
    expect(tester.takeException(), isNull);

    // Compact viewport switches to bottom bar.
    tester.view.physicalSize = const Size(400, 900);
    await tester.pump();
    expect(find.text('Bottom Nav'), findsOneWidget);
    expect(find.text('Rail Nav'), findsNothing);
    // Same strictness after the compact viewport: no blanket takeException,
    // so a genuine error anywhere in the render fails the test.
    expect(tester.takeException(), isNull);

    // Direct helper verification: isNodeVisible, visibleChildren, layoutChildren.
    final renderCtx = UiRenderContext(
      controller: NoopZfaController(),
      store: store,
      registry: registry,
      document: doc,
    );
    expect(
      isNodeVisible(
        renderCtx,
        const ZfaTextNode.fromTrusted(
          contractId: 'vis.hidden',
          text: 'no',
          visibleWhen: 'false',
        ),
      ),
      isFalse,
    );
    expect(
      visibleChildren(renderCtx, const [
        ZfaTextNode.fromTrusted(contractId: 'v1', text: 'yes'),
        ZfaTextNode.fromTrusted(
          contractId: 'v2',
          text: 'no',
          visibleWhen: 'false',
        ),
      ]),
      hasLength(1),
    );
    expect(
      layoutChildren(
        renderCtx,
        ZfaColumnNode.fromTrusted(
          contractId: 'lc',
          gap: 8,
          children: const [
            ZfaTextNode.fromTrusted(contractId: 'c1', text: '1'),
            ZfaTextNode.fromTrusted(contractId: 'c2', text: '2'),
          ],
        ),
        axis: Axis.vertical,
      ),
      hasLength(3),
    );
    renderCtx.dispose();
    print('[PASS] REQ-11: Display, Interactive & Layout Node Builders');
    onPassed?.call();
  });

  testWidgets('REQ-12: Async boundary, slot, collections & live renderer', (
    tester,
  ) async {
    final store = ZfaStore(
      registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
        UiScreenDocument.descriptor,
      ]),
    );
    addTearDown(store.dispose);
    final owner = Object();
    final slice = ZfaSignal<Object?>(
      owner,
      const AsyncSlice<List<String>>.loading(),
    );
    final domainState = ZfaDomainState()..register('/async', slice);
    final resolver = ZfaBindingResolver(
      owner: owner,
      store: store,
      domainState: domainState,
      localParams: () => const <String, Object?>{
        'rows': <Object?>[
          <String, Object?>{'id': '1', 'name': 'Alpha'},
          <String, Object?>{'id': '2', 'name': 'Beta'},
        ],
      },
    );

    final registry = ZfaWidgetRegistry();
    registerDisplayNodeBuilders(registry);
    registerCollectionNodeBuilders(registry);
    registerAsyncBoundaryNodeBuilders(registry);
    registerSlotNodeBuilders(registry);
    registry.register<LayoutUiNode>(buildLayoutNode);
    registry.registerSlot(
      'custom.card',
      (ctx, node) => Text('count:${node.intParam('count')}'),
    );

    final doc = UiScreenDocument.fromTrusted(
      screenId: 'live.demo',
      title: 'Live Demo',
      schemaVersion: 8,
      initialLocalParams: const <String, Object?>{
        'rows': <Object?>[
          <String, Object?>{'id': '1', 'name': 'Alpha'},
          <String, Object?>{'id': '2', 'name': 'Beta'},
        ],
      },
      root: ZfaColumnNode.fromTrusted(
        contractId: 'live.root',
        children: [
          const ZfaTextNode.fromTrusted(
            contractId: 'live.header',
            text: 'Initial',
          ),
          AsyncBoundaryUiNode.fromTrusted(
            contractId: 'live.async',
            bind: 'domain:/async',
            loadingNode: const ZfaTextNode.fromTrusted(
              contractId: 'live.loading',
              text: 'Loading...',
            ),
            errorNode: const ZfaTextNode.fromTrusted(
              contractId: 'live.error',
              text: 'Failed!',
            ),
            contentNode: const ZfaTextNode.fromTrusted(
              contractId: 'live.content',
              text: 'Ready!',
            ),
          ),
          SlotUiNode.fromTrusted(
            contractId: 'live.slot',
            slotName: 'custom.card',
            slotParams: const <String, Object?>{'count': 7},
          ),
          CollectionUiNode.fromTrusted(
            contractId: 'live.list',
            collectionType: 'listView',
            bind: 'local:/rows',
            items: const [],
            itemTemplate: const ZfaTextNode.fromTrusted(
              contractId: 'live.list.row',
              template: r'${item.name}',
            ),
          ),
          CollectionUiNode.fromTrusted(
            contractId: 'live.table',
            collectionType: 'dataTable',
            bind: 'local:/rows',
            columns: const ['/name'],
            items: const [],
          ),
          CollectionUiNode.fromTrusted(
            contractId: 'live.empty.table',
            collectionType: 'dataTable',
            columns: const ['/name'],
            items: const [],
          ),
        ],
      ),
    );
    store.upsert(UiScreenDocument.descriptor, doc);

    // Invalid wire payload renders UiBoundaryErrorCard instead of throwing.
    await tester.pumpWidget(
      ShadApp(
        theme: ShadThemeData(),
        home: UiScreenRenderer.fromWire(
          const {'schemaVersion': 999, 'root': {}},
          controller: NoopZfaController(),
          store: store,
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(UiBoundaryErrorCard), findsOneWidget);

    // Live renderer with TestPatchLink & out-of-order revision probe.
    final issues = <UiScreenLiveIssue>[];
    final link = TestPatchLink();
    addTearDown(link.close);
    await tester.pumpWidget(
      ShadApp(
        theme: ShadThemeData(),
        home: SingleChildScrollView(
          child: UiScreenRenderer.live(
            screenId: 'live.demo',
            controller: NoopZfaController(),
            store: store,
            link: link,
            registry: registry,
            resolver: resolver,
            onIssue: issues.add,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Initial'), findsOneWidget);
    expect(find.text('Loading...'), findsOneWidget);
    expect(find.text('count:7'), findsOneWidget);
    expect(find.byType(ZfaAsyncBoundaryNode), findsOneWidget);
    expect(find.byType(ZfaSlotNode), findsOneWidget);
    expect(find.byType(ZfaCollectionRows), findsWidgets);
    expect(find.byType(ZfaRowScope), findsWidgets);
    expect(find.byType(ZfaListViewNode), findsOneWidget);
    expect(find.byType(ZfaDataTableNode), findsNWidgets(2));
    expect(find.text('Alpha'), findsWidgets);

    // Switch async slice to ready and failed.
    slice.value = const AsyncSliceReady<List<String>>(data: ['ok']);
    await tester.pumpAndSettle();
    expect(find.text('Ready!'), findsOneWidget);
    slice.value = AsyncSlice<List<String>>.failed(
      failure: AppFailure.unexpected(message: 'err'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Failed!'), findsOneWidget);

    // Apply live patch frame (revision 1) updating header in place.
    final updated = catalogWithText(doc, 'live.header', 'Patched');
    final delta = UiScreenDocumentPatch(root: PatchValue.set(updated.root));
    await link.send(UiScreenLivePatchFrame(revision: 1, patch: delta));
    await tester.pumpAndSettle();
    expect(find.text('Patched'), findsOneWidget);

    // Out-of-order / duplicate revision emits UiScreenLiveIssue.
    await link.send(UiScreenLivePatchFrame(revision: 1, patch: delta));
    await tester.pumpAndSettle();
    expect(
      issues.any((i) => i.kind == UiScreenLiveIssueKind.duplicatePatch),
      isTrue,
    );

    // Incompatible protocol emits UiScreenLiveIssue.
    await link.send(
      UiScreenLivePatchFrame(revision: 2, protocolVersion: 99, patch: delta),
    );
    await tester.pumpAndSettle();
    expect(
      issues.any((i) => i.kind == UiScreenLiveIssueKind.incompatibleProtocol),
      isTrue,
    );

    // Direct helper probes.
    final collNode = CollectionUiNode.fromTrusted(
      contractId: 'c',
      bind: 'store-query:Product',
      items: const [],
    );
    expect(collectionEntityType(collNode), 'Product');
    const row = ZfaCollectionRow(key: '1', identity: '1');
    const rowData = ZfaRowData(key: '1', item: {'id': '1'});
    expect(row.key, rowData.key);
    final renderCtx = UiRenderContext(
      controller: NoopZfaController(),
      store: store,
      registry: registry,
    );
    expect(plainCollectionItems(renderCtx, collNode), isA<Widget>());
    renderCtx.dispose();
    resolver.dispose();
    print('[PASS] REQ-12: Async Boundary, Slot, Collections & Live Renderer');
    onPassed?.call();
  });

  testWidgets('REQ-13: X-Ray devtools seam & diff engine', (tester) async {
    ZfaXraySeam.reset();
    final hook = _FakeXrayHook();
    ZfaXraySeam.attach(hook);
    addTearDown(ZfaXraySeam.reset);

    final beforeTree = ZfaColumnNode.fromTrusted(
      contractId: 'x.root',
      children: const [
        ZfaTextNode.fromTrusted(contractId: 'x.a', text: 'A'),
        ZfaTextNode.fromTrusted(contractId: 'x.b', text: 'B'),
      ],
    );
    final afterTree = ZfaColumnNode.fromTrusted(
      contractId: 'x.root',
      children: const [
        ZfaTextNode.fromTrusted(contractId: 'x.b', text: 'B-updated'),
        ZfaTextNode.fromTrusted(contractId: 'x.a', text: 'A'),
        ZfaTextNode.fromTrusted(contractId: 'x.c', text: 'C'),
      ],
    );

    final snap1 = ZfaXrayTreeSnapshot.capture(
      beforeTree,
      context: const ZfaXrayCaptureContext(
        locale: 'en',
        textDirection: TextDirection.ltr,
        mode: ZfaXrayBuildMode.debug,
      ),
    );
    final snap2 = ZfaXrayTreeSnapshot.capture(
      afterTree,
      context: const ZfaXrayCaptureContext(
        locale: 'en',
        textDirection: TextDirection.ltr,
        mode: ZfaXrayBuildMode.debug,
      ),
    );

    // Identical snapshots produce empty diff.
    final emptyDiff = ZfaXrayDiff.between(snap1, snap1);
    expect(emptyDiff.isEmpty, isTrue);

    // Diff detects added, changed, and moved nodes.
    final diff = ZfaXrayDiff.between(snap1, snap2);
    expect(diff.added, contains('x.c'));
    expect(diff.changed.keys, contains('x.b'));
    expect(diff.changed['x.b'], isA<ZfaXrayNodeChange>());
    expect(diff.moved, isNotEmpty);
    expect(diff.moved.first, isA<ZfaXrayNodeMove>());

    // Release-mode probe is refused by ZfaXraySeam.
    final releaseProbe = ZfaXrayProbe(
      surface: ZfaXraySurface.renderer,
      capture: () => snap1,
      mode: ZfaXrayBuildMode.release,
    );
    expect(ZfaXraySeam.install(releaseProbe), isFalse);

    // Release-mode snapshot is empty/disabled.
    final disabledSnap = ZfaXrayTreeSnapshot.capture(
      beforeTree,
      context: const ZfaXrayCaptureContext(mode: ZfaXrayBuildMode.release),
    );
    expect(disabledSnap.isEnabled, isFalse);
    expect(disabledSnap.isEmpty, isTrue);

    // Bounds & live element capture + action handler.
    const bounds = ZfaXrayBounds(x: 10, y: 20, width: 100, height: 40);
    expect(bounds.center, const Offset(60, 40));

    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: ZfaContractMarker(
          contractId: 'xray.btn',
          child: Text('TapMe'),
        ),
      ),
    );
    final rootEl = tester.element(find.byType(ZfaContractMarker));
    final liveSnap = ZfaXrayElementCapture.capture(rootEl);
    expect(liveSnap.byContractId, contains('xray.btn'));
    expect(liveSnap.byContractId['xray.btn'], isA<ZfaXrayNodeSnapshot>());

    final handler = ZfaXrayElementActionHandler(() => rootEl);
    final probe = ZfaXrayProbe(
      surface: ZfaXraySurface.overlay,
      capture: () => liveSnap,
      actions: handler,
      mode: ZfaXrayBuildMode.debug,
    );
    expect(ZfaXraySeam.install(probe), isTrue);
    expect(hook.actionHandler, same(handler));
    final query = handler.query(const {'contractId': 'xray.btn'});
    expect(query['count'], 1);
    ZfaXraySeam.uninstall(probe);
    print('[PASS] REQ-13: X-Ray DevTools Seam & Diff Engine');
    onPassed?.call();
  });

  test('REQ-14: v7->v8 migration codemod API', () {
    const codemod = UiV8Codemod();
    const v7 = '''
    {
      "schemaVersion": 1,
      "root": {
        "widgetType": "column",
        "id": "signin.root",
        "children": [
          {"widgetType": "text", "text": "Hello", "id": "signin.title"},
          {"widgetType": "unknownLegacyWidget", "foo": "bar"}
        ]
      }
    }
    ''';

    final res1 = codemod.migrate(v7, document: 'sample.json', screenId: 's1');
    expect(res1, isA<UiMigrationResult>());
    expect(res1.isOk, isTrue);
    expect(res1.changed, isTrue);
    expect(res1.screen!.schemaVersion, UiScreenSchemaVersion.current);
    expect(res1.hasManualWork, isTrue);
    expect(
      res1.diagnostics.any(
        (d) => d.kind == UiMigrationDiagnosticKind.unsupportedNode,
      ),
      isTrue,
    );

    // Migrated output passes UiScreenBoundaryParser.
    final parsed = const UiScreenBoundaryParser().parse(res1.migratedWire()!);
    expect(parsed, isA<BoundaryOk<UiScreenDocument>>());

    // Idempotence: second migration is a no-op.
    final res2 = codemod.migrate(res1.migratedWire()!, document: 'sample.json');
    expect(res2.isOk, isTrue);
    expect(res2.changed, isFalse);
    expect(res2.screen!.screenId, res1.screen!.screenId);

    // Invalid JSON returns structured failure without throwing.
    final badJson = codemod.migrate('{not valid json', document: 'bad.json');
    expect(badJson.isOk, isFalse);
    expect(badJson.error, isNotNull);

    // UiMigrationDiagnostic companion round-trip.
    final diag = res1.diagnostics.first;
    final diagDecoded = UiMigrationDiagnostic.fromWire(diag.toWire());
    expect((diagDecoded as BoundaryOk<UiMigrationDiagnostic>).value, diag);
    expect(diag.copyWith(reason: 'updated').reason, 'updated');
    print('[PASS] REQ-14: v7->v8 Migration Codemod API');
    onPassed?.call();
  });
}
