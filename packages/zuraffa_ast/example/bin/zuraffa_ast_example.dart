import 'dart:io';

import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_ast/zuraffa_ast.dart';

void _check(bool condition, String message) {
  if (!condition) {
    throw StateError('Assertion failed: $message');
  }
}

void main() {
  try {
    _runReq18();
    _runReq19();
    print('ALL CHECKS PASSED');
  } on Object catch (err, stack) {
    stderr
      ..writeln('EXAMPLE FAILED: $err')
      ..writeln(stack);
    exitCode = 1;
  }
}

void _runReq18() {
  // 1. Construct every UiNode variant inside one UiScreenDocument.
  const bpStyles = UiBreakpointStyles.fromTrusted(
    compact: UiStyle.fromTrusted(spacing: 'space.sm'),
    medium: UiStyle.fromTrusted(spacing: 'space.md'),
    expanded: UiStyle.fromTrusted(spacing: 'space.lg'),
  );
  const baseStyle = UiStyle.fromTrusted(
    background: 'surface.primary',
    foreground: 'text.primary',
    border: 'border.default',
    radius: 8,
    typography: 'text.body',
    spacing: 'space.md',
    breakpoints: bpStyles,
    flex: 1,
    width: 320,
    height: 120,
    maxWidth: 640,
    margin: 'space.sm',
    alignment: 'center',
  );

  // Null-clearing copyWith on UiStyle & UiBreakpointStyles.
  _check(baseStyle.copyWith().typography != null, 'UiStyle keeps typography');
  _check(
    // WORKAROUND(zorphy-copywith-null-lint): https://github.com/arrrrny/zorphy/issues/1387 — .workarounds/zorphy-copywith-null-lint/workaround.md
    // *CopyWith interface implies null default while impl uses _sentinel.
    // ignore: avoid_redundant_argument_values
    baseStyle.copyWith(typography: null).typography == null,
    'UiStyle null clear',
  );
  _check(
    // WORKAROUND(zorphy-copywith-null-lint): https://github.com/arrrrny/zorphy/issues/1387 — .workarounds/zorphy-copywith-null-lint/workaround.md
    // *CopyWith interface implies null default while impl uses _sentinel.
    // ignore: avoid_redundant_argument_values
    bpStyles.copyWith(compact: null).compact == null,
    'UiBreakpointStyles null clear',
  );

  final doc = UiScreenDocument.fromTrusted(
    screenId: 'ast.showcase',
    title: 'AST Showcase',
    schemaVersion: UiScreenSchemaVersion.current,
    initialLocalParams: const <String, Object?>{'currency': 'USD'},
    root: ZfaResponsiveScaffoldNode.fromTrusted(
      contractId: 'ast.scaffold',
      appBar: ZfaRowNode.fromTrusted(
        contractId: 'ast.row',
        children: const [
          ZfaTextNode.fromTrusted(
            contractId: 'ast.text',
            text: 'Hello AST',
            style: baseStyle,
          ),
          ZfaBadgeNode.fromTrusted(
            contractId: 'ast.badge',
            text: 'v8',
            variant: 'secondary',
          ),
        ],
      ),
      body: ZfaScrollNode.fromTrusted(
        contractId: 'ast.scroll',
        children: [
          ZfaColumnNode.fromTrusted(
            contractId: 'ast.column',
            gap: 8,
            children: [
              ZfaStackNode.fromTrusted(
                contractId: 'ast.stack',
                children: const [
                  ZfaImageNode.fromTrusted(
                    contractId: 'ast.image',
                    src: 'https://example.com/item.png',
                    alt: 'Sample',
                  ),
                ],
              ),
              ZfaGridNode.fromTrusted(
                contractId: 'ast.grid',
                crossAxisCount: 2,
                children: const [
                  ZfaPriceTagNode.fromTrusted(
                    contractId: 'ast.price',
                    price: 19.99,
                    compareAtPrice: 29.99,
                    currency: 'USD',
                  ),
                  ZfaIconNode.fromTrusted(
                    contractId: 'ast.icon',
                    icon: 'star',
                  ),
                ],
              ),
              ZfaCardNode.fromTrusted(
                contractId: 'ast.card',
                children: const [
                  ZfaProgressNode.fromTrusted(
                    contractId: 'ast.progress',
                    value: 0.5,
                  ),
                  ZfaDividerNode.fromTrusted(contractId: 'ast.divider'),
                  ZfaSpacerNode.fromTrusted(contractId: 'ast.spacer', size: 8),
                  ZfaAvatarNode.fromTrusted(
                    contractId: 'ast.avatar',
                    fallback: 'ZA',
                  ),
                  ZfaAlertNode.fromTrusted(
                    contractId: 'ast.alert',
                    title: 'Note',
                    text: 'Pure Dart',
                  ),
                  ZfaMetricNode.fromTrusted(
                    contractId: 'ast.metric',
                    label: 'Nodes',
                    value: '22',
                    delta: '+1',
                    trend: 'up',
                  ),
                  ZfaRatingNode.fromTrusted(
                    contractId: 'ast.rating',
                    score: 4.5,
                    maxScore: 5,
                    count: 12,
                  ),
                ],
              ),
              ZfaWrapNode.fromTrusted(
                contractId: 'ast.wrap',
                children: [
                  InteractiveUiNode.fromTrusted(
                    contractId: 'ast.interactive',
                    enabled: true,
                    interactiveType: 'button',
                    label: 'Run',
                  ),
                  CollectionUiNode.fromTrusted(
                    contractId: 'ast.collection',
                    collectionType: 'listView',
                    items: const [
                      ZfaTextNode.fromTrusted(
                        contractId: 'ast.item',
                        text: 'Row',
                      ),
                    ],
                  ),
                  SlotUiNode.fromTrusted(
                    contractId: 'ast.slot',
                    slotName: 'host.slot',
                    slotParams: const <String, Object?>{'id': 1},
                  ),
                  AsyncBoundaryUiNode.fromTrusted(
                    contractId: 'ast.async',
                    bind: 'domain:/items',
                    loadingNode: const ZfaTextNode.fromTrusted(
                      contractId: 'ast.loading',
                      text: 'Loading',
                    ),
                    errorNode: const ZfaTextNode.fromTrusted(
                      contractId: 'ast.error',
                      text: 'Error',
                    ),
                    contentNode: const ZfaTextNode.fromTrusted(
                      contractId: 'ast.content',
                      text: 'Ready',
                    ),
                  ),
                ],
              ),
              ZfaTabsNode.fromTrusted(
                contractId: 'ast.tabs',
                labels: const ['One'],
                children: const [
                  ZfaTextNode.fromTrusted(
                    contractId: 'ast.tab1',
                    text: 'Tab body',
                  ),
                ],
              ),
              ZfaAccordionNode.fromTrusted(
                contractId: 'ast.accordion',
                labels: const ['Details'],
                children: const [
                  ZfaTextNode.fromTrusted(
                    contractId: 'ast.acc1',
                    text: 'Acc body',
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      children: const [],
    ),
  );

  // 2. Round-trip every node and the whole document through toWire / fromWire.
  final docWire = doc.toWire();
  final docDecoded = UiScreenDocument.fromWire(docWire);
  _check(
    docDecoded is BoundaryOk<UiScreenDocument>,
    'UiScreenDocument.fromWire',
  );
  _check(
    (docDecoded as BoundaryOk<UiScreenDocument>).value == doc,
    'doc equality',
  );

  // Verify null-clearing copyWith on representative AST node.
  const textNode = ZfaTextNode.fromTrusted(
    contractId: 't.1',
    text: 'hi',
    visibleWhen: 'true',
  );
  _check(
    // WORKAROUND(zorphy-copywith-null-lint): https://github.com/arrrrny/zorphy/issues/1387 — .workarounds/zorphy-copywith-null-lint/workaround.md
    // *CopyWith interface implies null default while impl uses _sentinel.
    // ignore: avoid_redundant_argument_values
    textNode.copyWith(visibleWhen: null).visibleWhen == null,
    'text null clear',
  );

  // Verify sealed branch types and generated *Morphing extensions.
  final col = ZfaColumnNode.fromTrusted(
    contractId: 'm.col',
    children: const [],
  );
  final LayoutUiNode asRow = col.changeToZfaRowNode();
  _check(asRow is ZfaRowNode, 'ZfaColumnNodeMorphing.changeToZfaRowNode');
  final DisplayUiNode badge = const ZfaTextNode.fromTrusted(
    contractId: 'm.txt',
    text: 'Badge',
  ).changeToZfaBadgeNode();
  _check(badge is ZfaBadgeNode, 'ZfaTextNodeMorphing.changeToZfaBadgeNode');

  // 3. ContractId, IntentTemplate, LocalizationKey/Catalog.
  final cid = ContractId.of(
    namespace: 'zikzak',
    screen: 'catalog',
    role: 'card',
    identity: const ['sku.1'],
  );
  _check(cid.value.contains('sku%2E1'), 'ContractId encodes dots');
  final parsedCid = ContractId.parse('zikzak.shell.nav');
  _check(parsedCid.isKebabCase, 'ContractId.isKebabCase');
  _check(parsedCid.contains(parsedCid.child('rail')), 'ContractId.contains');

  final intent = IntentTemplate('select_item', const {
    'sku': 'sku-1',
    'qty': 2,
  });
  final intentViolations = <WireViolation>[];
  final decodedIntent = IntentTemplate.fromWire(
    intent.toWire(),
    '/intent',
    intentViolations,
  );
  _check(
    intentViolations.isEmpty && decodedIntent == intent,
    'IntentTemplate round-trip',
  );

  const catalog = LocalizationCatalog({'greeting': 'Hello {name}'});
  const key = LocalizationKey('greeting');
  _check(catalog.contains(key), 'LocalizationCatalog.contains');
  _check(
    catalog.resolve(key, const {'name': 'Zuraffa'}) == 'Hello Zuraffa',
    'LocalizationCatalog.resolve',
  );

  // 4. ProjectionGuard sanitizes and audits untrusted content.
  const guard = ProjectionGuard(allowedAttributeKeys: {'color'});
  final cleanAttrs = guard.attributes({
    'color': '<b>Blue</b>',
    'secret': 'drop-me',
  });
  _check(
    cleanAttrs['color'] == 'Blue' && !cleanAttrs.containsKey('secret'),
    'ProjectionGuard.attributes',
  );
  var caughtViolation = false;
  try {
    guard.text('<script>alert(1)</script>', field: 'title');
  } on ProjectionViolation {
    caughtViolation = true;
  }
  _check(caughtViolation, 'ProjectionGuard blocks script markup');
  guard.audit(docWire);

  // 5. UiScreenPatchFrame apply + typed errors (missing target, non-settable field).
  final patchFrame = UiScreenPatchFrame.fromWire(const <String, Object?>{
    'protocolVersion': 1,
    'revision': 1,
    'ops': <Object?>[
      <String, Object?>{
        'op': 'set',
        'contractId': 'ast.text',
        'field': 'text',
        'value': 'Patched AST',
      },
    ],
  }).getOrThrow();
  final patchedDoc = patchFrame.apply(doc);
  final scaffold = patchedDoc.root as ZfaResponsiveScaffoldNode;
  final appBar = scaffold.appBar! as ZfaRowNode;
  _check(
    (appBar.children.first as ZfaTextNode).text == 'Patched AST',
    'patch applied',
  );

  var caughtMissing = false;
  try {
    UiScreenPatchFrame(
      revision: 2,
      ops: const [UiPatchOp.set(contractId: 'nope', field: 'text', value: 'x')],
    ).apply(doc);
  } on UiPatchTargetMissing {
    caughtMissing = true;
  }
  _check(caughtMissing, 'UiPatchTargetMissing thrown');

  var caughtNotSettable = false;
  try {
    UiScreenPatchFrame(
      revision: 3,
      ops: const [
        UiPatchOp.set(contractId: 'ast.text', field: 'notAField', value: 'x'),
      ],
    ).apply(doc);
  } on UiPatchFieldNotSettable {
    caughtNotSettable = true;
  }
  _check(caughtNotSettable, 'UiPatchFieldNotSettable thrown');

  // 6. UiScreenLivePatchFrame wraps UiScreenDocumentPatch.
  final liveFrame = UiScreenLivePatchFrame(
    revision: 1,
    patch: UiScreenDocumentPatch(title: const PatchValue.set('Live Title')),
  );
  _check(
    liveFrame.apply(doc).title == 'Live Title',
    'UiScreenLivePatchFrame.apply',
  );
  final decodedLive = UiScreenLivePatchFrame.decode(liveFrame.toWire());
  _check(
    decodedLive is UiScreenLivePatchFrame,
    'UiScreenLivePatchFrame.decode',
  );

  // 7. WireResult, isJsonSafe, jsonValueEquals, jsonValueHash.
  const WireResult<int> wireOk = WireOk<int>(42);
  final WireResult<int> wireErr = WireErr<int>(const [
    WireViolation(path: '/x', expected: 'int', actual: 'String'),
  ]);
  _check(wireOk.getOrThrow() == 42, 'WireOk.getOrThrow');
  _check(!wireErr.isOk && wireErr.valueOrNull == null, 'WireErr');
  _check(
    !isJsonSafe(double.nan) && !isJsonSafe(double.infinity),
    'isJsonSafe rejects non-finite',
  );
  _check(
    isJsonSafe(const {
      'a': [1, true, null, 'ok'],
    }),
    'isJsonSafe accepts JSON',
  );
  _check(
    jsonValueEquals(const {'a': 1, 'b': 2}, const {'b': 2, 'a': 1}),
    'jsonValueEquals',
  );
  _check(
    jsonValueHash(const {'a': 1, 'b': 2}) ==
        jsonValueHash(const {'b': 2, 'a': 1}),
    'jsonValueHash',
  );

  print(
    '[PASS] REQ-18: zuraffa_ast Document, Nodes, Patches, Morphing & Companions',
  );
}

void _runReq19() {
  // 1. Exhaustive match over all 6 ZfaBindingUri concrete variants.
  final samples = <String>[
    'store:Product/sku-1/price',
    'store-query:Product?where=%7B%7D&sort=%7B%22field%22%3A%22price%22%7D',
    'ui:/draft/name',
    'domain:/items',
    'local:/currency',
    'invalid-uri',
  ];
  final seen = <String>{};
  for (final raw in samples) {
    final uri = ZfaBindingUri.parse(raw);
    final label = switch (uri) {
      ZfaStoreBindingUri() => 'store',
      ZfaStoreQueryBindingUri() => 'store-query',
      ZfaUiBindingUri() => 'ui',
      ZfaDomainBindingUri() => 'domain',
      ZfaLocalBindingUri() => 'local',
      ZfaInvalidBindingUri() => 'invalid',
    };
    seen.add(label);
  }
  _check(seen.length == 6, 'all 6 ZfaBindingUri variants matched');

  // 2. JSON pointer helpers (note: encodeJsonPointer percent-encodes URI segments
  // while preserving RFC 6901 ~0/~1 escapes; see zfa_binding_uri.dart).
  _check(normalizeJsonPointer('a/b') == '/a/b', 'normalizeJsonPointer');
  _check(
    encodeJsonPointer('/a%2Fb/root~1title') == '/a%252Fb/root~1title',
    'encodeJsonPointer',
  );
  _check(isValidJsonPointer('/a~0b/c~1d'), 'isValidJsonPointer valid');
  _check(!isValidJsonPointer('/bad~2escape'), 'isValidJsonPointer invalid');

  // 3. UiScreenBoundaryParser caps: schemaVersion > 8, depth > 32, nodes > 500, unknown nodeType.
  const parser = UiScreenBoundaryParser();
  _check(
    parser.maxDepth == 32 &&
        parser.maxNodes == 500 &&
        parser.maxCollectionSize == 200,
    'default caps',
  );
  _check(
    parser.parse(const {
          'screenId': 'bad.ver',
          'title': 'Bad',
          'schemaVersion': 99,
          'initialLocalParams': <String, Object?>{},
          'root': {'nodeType': 'zfa_text_node', 'contractId': 'a'},
        })
        is BoundaryErr<UiScreenDocument>,
    'rejects schemaVersion > 8',
  );

  // Build depth > 32 tree.
  var deepNode = const <String, Object?>{
    'nodeType': 'zfa_text_node',
    'contractId': 'leaf',
  };
  for (var i = 0; i < 40; i++) {
    deepNode = {
      'nodeType': 'zfa_column_node',
      'contractId': 'd$i',
      'children': [deepNode],
    };
  }
  _check(
    parser.parse({
          'screenId': 'deep',
          'title': 'Deep',
          'schemaVersion': UiScreenSchemaVersion.current,
          'initialLocalParams': <String, Object?>{},
          'root': deepNode,
        })
        is BoundaryErr<UiScreenDocument>,
    'rejects depth > 32',
  );

  // Build nodes > 500 tree (3 groups of 180 children = 544 nodes; respects maxCollectionSize=200).
  final groups = List<Map<String, Object?>>.generate(
    3,
    (g) => {
      'nodeType': 'zfa_column_node',
      'contractId': 'g$g',
      'children': List<Map<String, Object?>>.generate(
        180,
        (i) => {
          'nodeType': 'zfa_text_node',
          'contractId': 'n_${g}_$i',
          'text': 'x',
        },
      ),
    },
  );
  _check(
    parser.parse({
          'screenId': 'wide',
          'title': 'Wide',
          'schemaVersion': UiScreenSchemaVersion.current,
          'initialLocalParams': <String, Object?>{},
          'root': {
            'nodeType': 'zfa_column_node',
            'contractId': 'root',
            'children': groups,
          },
        })
        is BoundaryErr<UiScreenDocument>,
    'rejects nodes > 500',
  );

  // Rejects unknown nodeType outside strict mode.
  _check(
    parser.parse(const {
          'screenId': 'unk',
          'title': 'Unk',
          'schemaVersion': 8,
          'initialLocalParams': <String, Object?>{},
          'root': {'nodeType': 'mystery_node', 'contractId': 'm'},
        })
        is BoundaryErr<UiScreenDocument>,
    'rejects unknown nodeType',
  );

  // 4. UiActionTemplate interpolation & unresolved violation.
  const actionCtx = UiActionContext(
    item: {'id': 7, 'sku': 'SKU-7'},
    ui: {'reason': 'damaged'},
    store: {'qty': 3},
    param: {'market': 'TR'},
    sort: {'field': 'price', 'direction': 'asc'},
  );
  final okTpl = const UiActionTemplate({
    'kind': 'delete',
    'id': r'${item.id}',
    'reason': r'${ui:/reason}',
    'qty': r'${store:/qty}',
    'market': r'${param.market}',
    'dir': r'${sort.direction}',
  }).resolve(actionCtx);
  _check(okTpl is UiActionTemplateOk, 'UiActionTemplateOk');
  final okPayload = (okTpl as UiActionTemplateOk).payload;
  _check(
    okPayload['id'] == 7 && okPayload['reason'] == 'damaged',
    'typed interpolation',
  );

  final badTpl = const UiActionTemplate({
    'kind': 'delete',
    'missing': r'${item.nope}',
  }).resolve(actionCtx);
  _check(badTpl is UiActionTemplateViolations, 'UiActionTemplateViolations');

  // 5. Schema constants and JSON schema map.
  _check(UiScreenSchemaVersion.current == 8, 'UiScreenSchemaVersion.current');
  _check(uiDesignTokenNames.contains('surface.primary'), 'uiDesignTokenNames');
  _check(uiSupportedIcons.contains('star'), 'uiSupportedIcons');
  final schema = uiScreenJsonSchema();
  _check(schema.containsKey(r'$defs'), r'uiScreenJsonSchema has $defs');

  print(
    '[PASS] REQ-19: zuraffa_ast Binding URIs, Boundary Parser, Action Template & Schema',
  );
}
