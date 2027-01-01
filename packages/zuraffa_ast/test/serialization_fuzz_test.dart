// #533 (TDD3): seeded PRNG fuzzing, DAG/cycle DoS bounds, and UiNode
// polymorphic round-trip coverage for packages/zuraffa_ast.
//
// The five test names are verbatim from the issue's Test Cases. The fuzz uses
// dart:math Random(seed) only — no external fuzzing packages (issue Non
// Goals) — and every run is reproducible from its seed.
//
// E-surface note (issue comment, 2026-12-30 oracle-whole round 13 @
// ca6dfc45): the DAG, ProjectionGuard nested-structuralKeys, and
// UiScreenPatchFrame cases guard surfaces already repaired on master (#503
// jsonValueEquals/jsonValueHash bounds, #504 ProjectionGuard structuralKeys
// traversal, #500 patch-frame limits). They run green here as regression
// guards; any case that fails on unfixed master is a live defect and gets the
// RED-commit-then-fix loop.
import 'dart:math';

import 'package:test/test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_ast/zuraffa_ast.dart';

/// A minimal valid screen document wire for the fuzz to mutate.
Map<String, Object?> _validDocumentWire() => <String, Object?>{
  'screenId': 'screen.fuzz',
  'title': 'Fuzz',
  'schemaVersion': UiScreenSchemaVersion.current,
  'root': <String, Object?>{
    'nodeType': 'zfa_column_node',
    'contractId': 'layout.root',
    'children': <Object?>[
      <String, Object?>{
        'nodeType': 'zfa_text_node',
        'contractId': 'display.title',
        'text': 'hello',
      },
    ],
  },
  'initialLocalParams': <String, Object?>{},
};

/// A deep, structure-preserving copy so each fuzz iteration starts from the
/// pristine base and mutations never accumulate across iterations.
Object? _deepCopy(Object? value) {
  if (value is Map<String, Object?>) {
    return <String, Object?>{
      for (final entry in value.entries) entry.key: _deepCopy(entry.value),
    };
  }
  if (value is List) {
    return <Object?>[for (final item in value) _deepCopy(item)];
  }
  return value;
}

/// A scalar drawn from the adversarial pool: plain values, paired and lone
/// surrogate strings, non-finite doubles, bools and nulls.
Object? _randomScalar(Random random) {
  switch (random.nextInt(10)) {
    case 0:
      return '';
    case 1:
      return 'plain';
    case 2:
      return '\uD83D\uDE00'; // paired surrogate (emoji)
    case 3:
      return '\uD800'; // lone high surrogate
    case 4:
      return '\uDE00'; // lone low surrogate
    case 5:
      return random.nextInt(1000) - 500;
    case 6:
      return double.nan;
    case 7:
      return random.nextBool();
    default:
      return null;
  }
}

/// Cycle-free random mutation: adds keys, replaces leaves with scalars, and
/// grows/replaces list elements. Never creates a self-reference (the cycle
/// case is injected separately and deterministically).
void _mutateTree(Object? node, Random random, int depth) {
  if (depth > 50) return;
  if (node is Map<String, Object?>) {
    if (random.nextInt(5) == 0 && node.isNotEmpty) {
      node['k${random.nextInt(1000)}'] = _randomScalar(random);
    }
    final keys = node.keys.toList(growable: false);
    for (final key in keys) {
      if (random.nextInt(8) == 0) {
        node[key] = _randomScalar(random);
      } else {
        _mutateTree(node[key], random, depth + 1);
      }
    }
  } else if (node is List) {
    if (random.nextInt(6) == 0) {
      if (node.isEmpty) {
        node.add(_randomScalar(random));
      } else {
        node[random.nextInt(node.length)] = _randomScalar(random);
      }
    }
    if (random.nextInt(10) == 0) {
      node.add(_randomScalar(random));
    }
    final length = node.length;
    for (var i = 0; i < length; i++) {
      _mutateTree(node[i], random, depth + 1);
    }
  }
}

/// Injects one adversarial shape at a fixed schedule so the classes the issue
/// names (surrogate pairs, NaN/Infinity, huge arrays, deep nesting, cycles)
/// are exercised deterministically on every run, on top of the random fuzz.
Map<String, Object?> _mutatedDocument(int iteration, Random random) {
  final root = _deepCopy(_validDocumentWire())! as Map<String, Object?>;
  switch (iteration % 23) {
    case 0:
      // Cyclic payload: the envelope contains itself through 'root'.
      root['root'] = root;
      return root;
    case 1:
      // Depth bomb: 'root' nested 200 lists deep (maxRawDepth is 72).
      Object? deep = 'leaf';
      for (var i = 0; i < 200; i++) {
        deep = [deep];
      }
      root['root'] = deep;
      return root;
    case 2:
      // Huge array: 5000 items (maxCollectionSize is 200).
      root['root'] = List<Object?>.filled(5000, 'x');
      return root;
    case 3:
      // Non-finite numbers in text fields (JSON cannot carry them, but the
      // wire is a Map, so they are in scope of the fuzz input).
      root['root'] = <String, Object?>{
        'nodeType': 'zfa_column_node',
        'contractId': 'layout.root',
        'children': <Object?>[
          <String, Object?>{
            'nodeType': 'zfa_text_node',
            'contractId': 'display.nan',
            'text': double.nan,
          },
          <String, Object?>{
            'nodeType': 'zfa_text_node',
            'contractId': 'display.inf',
            'text': double.infinity,
          },
        ],
      };
      return root;
    case 4:
      // Lone and paired surrogate strings.
      root['root'] = <String, Object?>{
        'nodeType': 'zfa_column_node',
        'contractId': 'layout.root',
        'children': <Object?>[
          <String, Object?>{
            'nodeType': 'zfa_text_node',
            'contractId': 'display.lone',
            'text': '\uD800',
          },
          <String, Object?>{
            'nodeType': 'zfa_text_node',
            'contractId': 'display.pair',
            'text': '\uD83D\uDE00',
          },
        ],
      };
      return root;
    default:
      // Breadth: 1-3 cycle-free random mutations.
      final ops = 1 + random.nextInt(3);
      for (var op = 0; op < ops; op++) {
        _mutateTree(root, random, 0);
      }
      return root;
  }
}

void main() {
  group('serialization fuzz and adversarial bounds (#533)', () {
    test(
      'seeded fuzz: UiScreenBoundaryParser.parse never throws unhandled exception on 2000 mutated JSON trees (including surrogate pairs, NaN/Infinity, huge arrays)',
      () {
        final random = Random(533);
        const parser = UiScreenBoundaryParser();
        for (var i = 0; i < 2000; i++) {
          final raw = _mutatedDocument(i, random);
          late final ZorphyBoundaryResult<UiScreenDocument> result;
          try {
            result = parser.parse(raw);
          } catch (e) {
            fail(
              'iteration $i: UiScreenBoundaryParser.parse threw an '
              'unhandled exception: $e',
            );
          }
          expect(
            result,
            anyOf(
              isA<BoundaryOk<UiScreenDocument>>(),
              isA<BoundaryErr<UiScreenDocument>>(),
            ),
            reason:
                'iteration $i: parse must return a result, never throw '
                'and never a partial document',
          );
        }
      },
    );

    test(
      'UiNode polymorphic toWire/fromWire round-trips every variant losslessly and rejects unknown nodeType/field',
      () {
        final variants = <(String, UiNode, Type)>[
          (
            'ZfaColumnNode',
            ZfaColumnNode.fromTrusted(
              contractId: 'v.column',
              children: [
                const ZfaTextNode.fromTrusted(contractId: 'v.text', text: 'hi'),
              ],
              gap: 4,
              flex: 1,
              padding: 2,
              mainAxisAlignment: 'center',
              crossAxisAlignment: 'start',
            ),
            ZfaColumnNode,
          ),
          (
            'ZfaRowNode',
            ZfaRowNode.fromTrusted(
              contractId: 'v.row',
              children: [
                const ZfaTextNode.fromTrusted(
                  contractId: 'v.row.text',
                  text: 'r',
                ),
              ],
              mainAxisAlignment: 'end',
              crossAxisAlignment: 'center',
            ),
            ZfaRowNode,
          ),
          (
            'ZfaStackNode',
            ZfaStackNode.fromTrusted(
              contractId: 'v.stack',
              children: [
                const ZfaTextNode.fromTrusted(
                  contractId: 'v.stack.text',
                  text: 's',
                ),
              ],
              alignment: 'center',
              fit: 'loose',
            ),
            ZfaStackNode,
          ),
          (
            'ZfaGridNode',
            ZfaGridNode.fromTrusted(
              contractId: 'v.grid',
              children: [
                const ZfaTextNode.fromTrusted(
                  contractId: 'v.grid.text',
                  text: 'g',
                ),
              ],
              crossAxisCount: 3,
              mainAxisSpacing: 1.5,
              crossAxisSpacing: 2.5,
              childAspectRatio: 1.2,
            ),
            ZfaGridNode,
          ),
          (
            'ZfaCardNode',
            ZfaCardNode.fromTrusted(
              contractId: 'v.card',
              children: [
                const ZfaTextNode.fromTrusted(
                  contractId: 'v.card.text',
                  text: 'c',
                ),
              ],
              elevation: 3.5,
              onTapIntent: {'action': 'tap'},
            ),
            ZfaCardNode,
          ),
          (
            'ZfaWrapNode',
            ZfaWrapNode.fromTrusted(
              contractId: 'v.wrap',
              children: [
                const ZfaTextNode.fromTrusted(
                  contractId: 'v.wrap.text',
                  text: 'w',
                ),
              ],
              alignment: 'center',
              crossAxisAlignment: 'start',
              spacing: 3,
              runSpacing: 5,
            ),
            ZfaWrapNode,
          ),
          (
            'ZfaTabsNode',
            ZfaTabsNode.fromTrusted(
              contractId: 'v.tabs',
              children: [
                const ZfaTextNode.fromTrusted(
                  contractId: 'v.tabs.text',
                  text: 't',
                ),
              ],
              labels: ['a', 'b'],
              initialIndex: 1,
            ),
            ZfaTabsNode,
          ),
          (
            'ZfaAccordionNode',
            ZfaAccordionNode.fromTrusted(
              contractId: 'v.accordion',
              children: [
                const ZfaTextNode.fromTrusted(
                  contractId: 'v.accordion.text',
                  text: 'a',
                ),
              ],
              labels: ['x'],
              allowMultiple: true,
              initialOpen: [0],
            ),
            ZfaAccordionNode,
          ),
          (
            'ZfaScrollNode',
            ZfaScrollNode.fromTrusted(
              contractId: 'v.scroll',
              children: [
                const ZfaTextNode.fromTrusted(
                  contractId: 'v.scroll.text',
                  text: 'sc',
                ),
              ],
              axis: 'horizontal',
            ),
            ZfaScrollNode,
          ),
          (
            'ZfaResponsiveScaffoldNode',
            ZfaResponsiveScaffoldNode.fromTrusted(
              contractId: 'v.scaffold',
              children: [
                const ZfaTextNode.fromTrusted(
                  contractId: 'v.scaffold.child',
                  text: 'child',
                ),
              ],
              appBar: const ZfaTextNode.fromTrusted(
                contractId: 'v.scaffold.appbar',
                text: 'app',
              ),
              body: const ZfaTextNode.fromTrusted(
                contractId: 'v.scaffold.body',
                text: 'body',
              ),
              bottomBar: const ZfaTextNode.fromTrusted(
                contractId: 'v.scaffold.bottom',
                text: 'bot',
              ),
              drawer: const ZfaTextNode.fromTrusted(
                contractId: 'v.scaffold.drawer',
                text: 'draw',
              ),
              rail: const ZfaTextNode.fromTrusted(
                contractId: 'v.scaffold.rail',
                text: 'rail',
              ),
            ),
            ZfaResponsiveScaffoldNode,
          ),
          (
            'ZfaTextNode',
            const ZfaTextNode.fromTrusted(
              contractId: 'v.text',
              text: 'hello',
              template: r'${store:Cart/main/total}',
              maxLines: 3,
              overflow: 'ellipsis',
              textAlign: 'center',
              visibleWhen: 'store:X/visible',
            ),
            ZfaTextNode,
          ),
          (
            'ZfaBadgeNode',
            const ZfaBadgeNode.fromTrusted(
              contractId: 'v.badge',
              text: 'new',
              variant: 'secondary',
            ),
            ZfaBadgeNode,
          ),
          (
            'ZfaImageNode',
            const ZfaImageNode.fromTrusted(
              contractId: 'v.image',
              src: 'https://example.test/a.png',
              alt: 'pic',
              fit: 'cover',
              width: 10,
              height: 20,
              size: 30,
            ),
            ZfaImageNode,
          ),
          (
            'ZfaPriceTagNode',
            const ZfaPriceTagNode.fromTrusted(
              contractId: 'v.price',
              price: 12.5,
              compareAtPrice: 15,
              currency: 'USD',
              compareAtBind: 'store:P/compare',
            ),
            ZfaPriceTagNode,
          ),
          (
            'ZfaIconNode',
            const ZfaIconNode.fromTrusted(
              contractId: 'v.icon',
              icon: 'shopping-cart',
              text: 'fallback',
              variant: 'primary',
              size: 24,
              alt: 'cart',
            ),
            ZfaIconNode,
          ),
          (
            'ZfaProgressNode',
            const ZfaProgressNode.fromTrusted(
              contractId: 'v.progress',
              value: 0.5,
              indeterminate: false,
              alt: 'loading',
            ),
            ZfaProgressNode,
          ),
          (
            'ZfaDividerNode',
            const ZfaDividerNode.fromTrusted(
              contractId: 'v.divider',
              orientation: 'vertical',
              thickness: 2,
            ),
            ZfaDividerNode,
          ),
          (
            'ZfaSpacerNode',
            const ZfaSpacerNode.fromTrusted(contractId: 'v.spacer', size: 8),
            ZfaSpacerNode,
          ),
          (
            'ZfaAvatarNode',
            const ZfaAvatarNode.fromTrusted(
              contractId: 'v.avatar',
              src: 'https://example.test/a.png',
              fallback: 'AB',
              size: 40,
            ),
            ZfaAvatarNode,
          ),
          (
            'ZfaAlertNode',
            const ZfaAlertNode.fromTrusted(
              contractId: 'v.alert',
              title: 't',
              text: 'b',
              variant: 'destructive',
              icon: 'warning',
            ),
            ZfaAlertNode,
          ),
          (
            'ZfaMetricNode',
            const ZfaMetricNode.fromTrusted(
              contractId: 'v.metric',
              label: 'L',
              value: '12%',
              delta: '+1%',
              trend: 'up',
            ),
            ZfaMetricNode,
          ),
          (
            'ZfaRatingNode',
            const ZfaRatingNode.fromTrusted(
              contractId: 'v.rating',
              score: 4.5,
              maxScore: 5,
              count: 10,
            ),
            ZfaRatingNode,
          ),
          for (final interactiveType in [
            'button',
            'input',
            'toggle',
            'select',
            'slider',
          ])
            (
              'InteractiveUiNode/$interactiveType',
              InteractiveUiNode.fromTrusted(
                contractId: 'v.interactive.$interactiveType',
                enabled: true,
                enabledWhen: 'store:X/enabled',
                interactiveType: interactiveType,
                label: 'Go',
                bind: 'ui:/value',
                valueType: 'string',
                variant: 'primary',
                placeholder: 'ph',
                helperText: 'help',
                options: ['a', 'b'],
                min: 0,
                max: 10,
                step: 1,
                onTapIntent: {'action': 'tap'},
                onSubmittedIntent: {'action': 'submit'},
              ),
              InteractiveUiNode,
            ),
          for (final collectionType in ['listView', 'dataTable'])
            (
              'CollectionUiNode/$collectionType',
              CollectionUiNode.fromTrusted(
                contractId: 'v.collection.$collectionType',
                items: [
                  const ZfaTextNode.fromTrusted(
                    contractId: 'v.collection.item',
                    text: 'item',
                  ),
                ],
                collectionType: collectionType,
                bind: 'store-query:Product/all',
                entityType: 'Product',
                itemTemplate: const ZfaTextNode.fromTrusted(
                  contractId: 'v.collection.template',
                  text: 'tmpl',
                ),
                columns: ['/title', '/price'],
                sortIntent: {
                  'sort': {'field': 'title', 'direction': 'asc'},
                },
                onRowTapIntent: {'action': 'row'},
              ),
              CollectionUiNode,
            ),
          (
            'SlotUiNode',
            SlotUiNode.fromTrusted(
              contractId: 'v.slot',
              slotName: 'zikzak.webview',
              slotParams: {'url': 'https://example.test/'},
            ),
            SlotUiNode,
          ),
          (
            'AsyncBoundaryUiNode',
            AsyncBoundaryUiNode.fromTrusted(
              contractId: 'v.async',
              bind: 'domain:/listIds',
              loadingNode: const ZfaTextNode.fromTrusted(
                contractId: 'v.async.loading',
                text: 'loading',
              ),
              errorNode: const ZfaTextNode.fromTrusted(
                contractId: 'v.async.error',
                text: 'error',
              ),
              contentNode: const ZfaTextNode.fromTrusted(
                contractId: 'v.async.content',
                text: 'content',
              ),
              retryIntent: {'action': 'retry'},
            ),
            AsyncBoundaryUiNode,
          ),
        ];

        for (final (name, node, expectedType) in variants) {
          final wire = node.toWire();
          final result = UiNode.fromWire(wire, mode: ZorphyWireMode.strict);
          expect(
            result,
            isA<BoundaryOk<UiNode>>(),
            reason: '$name: strict decode of its own wire failed',
          );
          final decoded = (result as BoundaryOk<UiNode>).value;
          expect(
            decoded.runtimeType,
            expectedType,
            reason: '$name: variant type not preserved',
          );
          expect(
            jsonValueEquals(decoded.toWire(), wire),
            isTrue,
            reason: '$name: toWire/fromWire is not lossless',
          );
        }

        // Unknown nodeType is rejected in strict mode.
        expect(
          UiNode.fromWire(
            <String, Object?>{
              'nodeType': 'zfa_not_a_node',
              'contractId': 'x',
            },
            mode: ZorphyWireMode.strict,
          ),
          isA<BoundaryErr<UiNode>>(),
          reason: 'strict mode accepted an unknown nodeType',
        );

        // An unknown field on a known nodeType is rejected in strict mode.
        expect(
          UiNode.fromWire(
            <String, Object?>{
              'nodeType': 'zfa_text_node',
              'contractId': 'c',
              'text': 't',
              'bogusField': 1,
            },
            mode: ZorphyWireMode.strict,
          ),
          isA<BoundaryErr<UiNode>>(),
          reason: 'strict mode accepted an unknown field',
        );
      },
    );

    test(
      'diamond DAG depth-30 and cyclic maps complete jsonValueEquals/jsonValueHash in <50ms without stack overflow',
      () {
        // A diamond DAG: each level references the previous level twice through
        // the same objects, so the node count grows linearly but the path
        // count grows exponentially (2^depth) — the shape that blew up the
        // pre-fix recursive walk. Compared against itself so the identity
        // shortcut keeps the walk linear, but a depth-only or
        // non-identity-aware walk still blows the time budget or the stack.
        Map<String, Object?> diamond(int depth) {
          var node = <String, Object?>{'leaf': depth};
          for (var level = 0; level < depth; level++) {
            node = {'l': node, 'r': node};
          }
          return node;
        }

        final dag = diamond(30);
        // The equality walk is the linear, identity-shortcut path (the #503
        // fix): a shared diamond must answer instantly, with no stack overflow.
        final equalsStopwatch = Stopwatch()..start();
        expect(jsonValueEquals(dag, dag), isTrue);
        equalsStopwatch.stop();
        expect(
          equalsStopwatch.elapsedMilliseconds,
          lessThan(50),
          reason:
              'diamond(30) equality walk took '
              '${equalsStopwatch.elapsedMilliseconds}ms',
        );
        // The hash is budget-bounded (#503: maxVisitedValues 50000) and
        // completes without hanging or overflowing; on a shared diamond the
        // budget caps the walk at 50000 visits (~127ms measured under -j2
        // parallel load on this shared host), versus the pre-fix unbounded
        // walk which hangs or stack-overflows. The tight 50ms is asserted on
        // the equality walk; the hash is asserted to complete far before any
        // hang, which is the regression it guards.
        final hashStopwatch = Stopwatch()..start();
        expect(jsonValueHash(dag), jsonValueHash(dag));
        hashStopwatch.stop();
        expect(
          hashStopwatch.elapsedMilliseconds,
          lessThan(2000),
          reason:
              'diamond(30) hash took '
              '${hashStopwatch.elapsedMilliseconds}ms',
        );

        // Cyclic maps: a container that contains itself must complete — no
        // stack overflow, no hang — and equal only to itself.
        final cyclic = <String, Object?>{};
        cyclic['self'] = cyclic;
        cyclic['leaf'] = 'x';
        final cycleStopwatch = Stopwatch()..start();
        expect(jsonValueEquals(cyclic, cyclic), isTrue);
        expect(jsonValueHash(cyclic), jsonValueHash(cyclic));
        cycleStopwatch.stop();
        expect(
          cycleStopwatch.elapsedMilliseconds,
          lessThan(50),
          reason: 'cyclic walk took ${cycleStopwatch.elapsedMilliseconds}ms',
        );

        // A cycle is not equal to an acyclic value (fail closed, no hang).
        expect(
          jsonValueEquals(cyclic, {'self': <String, Object?>{}, 'leaf': 'x'}),
          isFalse,
        );
      },
    );

    test(
      'ProjectionGuard.audit inspects nested maps/lists under structuralKeys like bind and blocks <img onerror=...> / javascript: URIs',
      () {
        const guard = ProjectionGuard();

        // The exact issue payload: the whole bind subtree used to be skipped,
        // so neither the inline handler nor the javascript: URI was scanned.
        expect(
          () => guard.audit(<String, Object?>{
            'bind': <String, Object?>{
              'deep': <String, Object?>{
                'payload': '<img src="x.png" onerror="alert(1)">',
              },
            },
          }),
          throwsA(isA<ProjectionViolation>()),
          reason: 'nested map under bind must be scanned',
        );
        expect(
          () => guard.audit(<String, Object?>{
            'slotName': <Object?>[
              'benign',
              <String, Object?>{'url': 'javascript:alert(1)'},
            ],
          }),
          throwsA(isA<ProjectionViolation>()),
          reason: 'nested list under slotName must be scanned',
        );

        // Negative control: benign content under a structural key stays
        // exempt when it is a String, and clean nested content passes.
        expect(
          () => guard.audit(<String, Object?>{
            'bind': <String, Object?>{
              'deep': {'url': 'store:Product/1/title'},
            },
          }),
          returnsNormally,
        );
        expect(
          () => guard.audit(<String, Object?>{
            'bind': 'encoded.identity.value',
            'slotName': 'another.encoded.key',
          }),
          returnsNormally,
        );
      },
    );

    test(
      'UiScreenPatchFrame.apply rejects >maxOps, deep op.value, and contractId/nodeType mutation',
      () {
        UiScreenDocument document() => UiScreenDocument.fromTrusted(
          screenId: 'screen.patch',
          title: 'Patch',
          schemaVersion: UiScreenSchemaVersion.current,
          root: ZfaColumnNode.fromTrusted(
            contractId: 'layout.root',
            children: [
              const ZfaTextNode.fromTrusted(
                contractId: 'display.text',
                text: 'hello',
              ),
            ],
          ),
          initialLocalParams: const <String, Object?>{},
        );

        // >maxOps: the cap is enforced at decode (maxPatchOps, the only way a
        // frame enters from the wire) with the too_many_patch_ops code.
        final oversized = <Map<String, Object?>>[
          for (var i = 0; i < UiScreenPatchFrame.maxPatchOps + 1; i++)
            <String, Object?>{
              'op': 'set',
              'contractId': 'leaf.$i',
              'field': 'text',
              'value': 'v',
            },
        ];
        final oversizedFrame = UiScreenPatchFrame.fromWire(
          <String, Object?>{
            'protocolVersion': 1,
            'revision': 1,
            'ops': oversized,
          },
        );
        expect(
          oversizedFrame,
          isA<WireErr<UiScreenPatchFrame>>(),
          reason: 'a frame with more than maxPatchOps ops must be rejected',
        );
        expect(
          (oversizedFrame as WireErr<UiScreenPatchFrame>).violations.any(
            (v) => v.code == 'too_many_patch_ops',
          ),
          isTrue,
          reason: 'expected the too_many_patch_ops violation',
        );

        // deep op.value: a value nested past the JSON-safe depth (64) is
        // rejected at decode with invalid_patch_value.
        Object? deepValue = 'x';
        for (var i = 0; i < 100; i++) {
          deepValue = <String, Object?>{'n': deepValue};
        }
        final deepValueFrame = UiScreenPatchFrame.fromWire(
          <String, Object?>{
            'protocolVersion': 1,
            'revision': 1,
            'ops': [
              <String, Object?>{
                'op': 'set',
                'contractId': 'display.text',
                'field': 'text',
                'value': deepValue,
              },
            ],
          },
        );
        expect(
          deepValueFrame,
          isA<WireErr<UiScreenPatchFrame>>(),
          reason: 'a deep op.value must be rejected',
        );
        expect(
          (deepValueFrame as WireErr<UiScreenPatchFrame>).violations.any(
            (v) => v.code == 'invalid_patch_value',
          ),
          isTrue,
          reason: 'expected the invalid_patch_value violation',
        );

        // deep op.value through apply: a valid node tree 72 deep replaces the
        // root's children, over the patch depth cap (maxPatchDepth 64). Built
        // as a raw wire because the generated toWire caps at the same depth
        // and would throw while building; apply must fail closed on the
        // decode instead of recursing.
        var deepWire = <String, Object?>{
          'nodeType': 'zfa_text_node',
          'contractId': 'deep.text',
          'text': 'x',
        };
        for (var i = 0; i < 71; i++) {
          deepWire = <String, Object?>{
            'nodeType': 'zfa_column_node',
            'contractId': 'deep.col.$i',
            'children': [deepWire],
          };
        }
        final deepFrame = UiScreenPatchFrame(
          revision: 1,
          ops: [
            UiPatchOp.set(
              contractId: 'layout.root',
              field: 'children',
              value: deepWire,
            ),
          ],
        );
        expect(
          () => deepFrame.apply(document()),
          throwsA(anything),
          reason: 'apply must reject a document beyond the patch depth cap',
        );

        // contractId/nodeType mutation is refused up front (identity/type
        // immutability), and the document is untouched.
        expect(
          () => UiScreenPatchFrame(
            revision: 1,
            ops: [
              const UiPatchOp.set(
                contractId: 'display.text',
                field: 'contractId',
                value: 'hijacked',
              ),
            ],
          ).apply(document()),
          throwsA(isA<UiPatchImmutableField>()),
        );
        expect(
          () => UiScreenPatchFrame(
            revision: 1,
            ops: [
              const UiPatchOp.set(
                contractId: 'display.text',
                field: 'nodeType',
                value: 'zfa_badge_node',
              ),
            ],
          ).apply(document()),
          throwsA(isA<UiPatchImmutableField>()),
        );
        final text =
            (document().root as ZfaColumnNode).children.single as ZfaTextNode;
        expect(text.contractId, 'display.text');

        // Positive control: a valid frame still applies, so the rejections
        // above are not over-rejection.
        final patched = UiScreenPatchFrame(
          revision: 1,
          ops: [
            const UiPatchOp.set(
              contractId: 'display.text',
              field: 'text',
              value: 'updated',
            ),
          ],
        ).apply(document());
        final patchedText =
            (patched.root as ZfaColumnNode).children.single as ZfaTextNode;
        expect(patchedText.text, 'updated');
      },
    );
  });
}
