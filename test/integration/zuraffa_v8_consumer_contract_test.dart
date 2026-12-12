// ZUI-019: the Zuraffa v8 consumer receipt.
//
// This suite is the downstream proof the issue asks for: zuraffa_ui consumes
// the PUBLISHED v8 runtime (zuraffa_core 8.x) and Zorphy v3 codecs with no
// path overrides, and the four consumer surfaces it names behave:
//
//  * polymorphic `UiNode.resolvePath` across every runtime node variant;
//  * `contractId`-tagged intent dispatch from a rendered control;
//  * `ZfaStore` signals and Zorphy patches over a live entity;
//  * malformed UI JSON rejection with the exact violation paths.
//
// Every check prints one `ZFA_VISUAL_V1:` marker line so
// `tool/record_ui_visual_receipt.dart` can turn the run into
// `.zfa/receipts/ui_visual.v1.json` instead of trusting prose.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zuraffa_ui/src/ast/ui_node.dart';
import 'package:zuraffa_ui/src/ast/ui_screen_document.dart';
import 'package:zuraffa_ui/src/boundary/ui_screen_boundary_parser.dart';
import 'package:zuraffa_ui/src/dispatch/ui_action_dispatcher.dart';
import 'package:zuraffa_ui/src/migration/ui_schema_version.dart';
import 'package:zuraffa_ui_testing/zuraffa_ui_testing.dart';

/// The marker prefix shared by every evidence line of the visual receipt.
const String visualMarker = 'ZFA_VISUAL_V1:';

/// Prints one evidence record for the receipt tool.
void emitVisual(Map<String, Object?> record) {
  debugPrint('$visualMarker ${jsonEncode(record)}');
}

/// The committed showcase document, read as the JSON asset the example ships.
Map<String, Object?> get _catalogWire =>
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

/// A valid minimal document; [root] replaces the default text leaf.
Map<String, Object?> _wireDocument({
  Map<String, Object?>? root,
  int schemaVersion = UiScreenSchemaVersion.current,
}) => <String, Object?>{
  'screenId': 'consumer.contract',
  'title': 'Consumer contract',
  'schemaVersion': schemaVersion,
  'root':
      root ??
      <String, Object?>{
        'nodeType': 'zfa_text_node',
        'contractId': 'contract.text',
        'text': 'hello v8',
      },
  'initialLocalParams': <String, Object?>{},
};

/// The violation list of a rejected document.
List<FieldViolation> _violations(Map<String, Object?> wire) {
  final parsed = const UiScreenBoundaryParser().parse(wire);
  return switch (parsed) {
    BoundaryErr<UiScreenDocument>(:final violations) => violations,
    BoundaryOk<UiScreenDocument>() => fail('document unexpectedly accepted'),
  };
}

/// One concrete intent the dispatcher decodes; `ZorphyIntentBase` is a marker.
final class _PingIntent implements ZorphyIntentBase {
  const _PingIntent(this.kind);

  final String kind;
}

/// Decodes `{'kind': <non-empty String>}` into a [_PingIntent].
ZorphyBoundaryResult<ZorphyIntentBase> _pingDecoder(
  Map<String, Object?> payload,
) {
  final kind = payload['kind'];
  if (kind is! String || kind.isEmpty) {
    return BoundaryErr<ZorphyIntentBase>(
      targetType: 'PingIntent',
      violations: <FieldViolation>[
        FieldViolation(
          path: '/kind',
          expected: 'non-empty String',
          actual: '$kind',
        ),
      ],
    );
  }
  return BoundaryOk<ZorphyIntentBase>(_PingIntent(kind));
}

/// Records every dispatched intent and the contract id that sourced it.
final class _RecordingController
    extends ZfaController<Object, ZorphyIntentBase, Object> {
  _RecordingController(this.records)
    : _state = ZfaSignal<Object>(Object(), Object());

  final List<(String, String)> records;
  final ZfaSignal<Object> _state;

  @override
  ZfaSignal<Object> get state => _state;

  @override
  Future<Result<Object?, AppFailure>> dispatch(
    ZorphyIntentBase intent,
    ZfaContext ctx,
  ) async {
    records.add((
      (intent as _PingIntent).kind,
      '${ctx.metadata['sourceContractId'] ?? ''}',
    ));
    return const Result<Object?, AppFailure>.ok(null);
  }

  @override
  void dispose() {}
}

/// The minimal document the dispatch test renders.
UiScreenDocument _dispatchDocument() => UiScreenDocument.fromTrusted(
  screenId: 'consumer.contract',
  title: 'Consumer contract',
  schemaVersion: 1,
  root: ZfaColumnNode.fromTrusted(
    contractId: 'contract.column',
    children: <UiNode>[
      InteractiveUiNode.fromTrusted(
        contractId: 'interactive.ping',
        enabled: true,
        interactiveType: 'button',
        label: 'Ping',
        onTapIntent: const <String, Object?>{'kind': 'ping'},
      ),
    ],
  ),
  initialLocalParams: const <String, Object?>{},
);

/// Reads a package's own pubspec version through its package_config root.
String? _packageVersion(Map<String, Object?> package) {
  final root = package['rootUri'];
  if (root is! String) return null;
  // A package_config rootUri has no trailing slash, and `resolve` would then
  // replace the versioned directory name instead of descending into it.
  final base = root.endsWith('/') ? root : '$root/';
  final pubspec = Uri.parse(base).resolve('pubspec.yaml');
  final file = File.fromUri(pubspec);
  if (!file.existsSync()) return null;
  final yaml = loadYaml(file.readAsStringSync());
  return yaml is YamlMap ? yaml['version'] as String? : null;
}

void main() {
  group('published Zuraffa v8 and Zorphy v3 artifacts', () {
    late Map<String, Object?> packageConfig;
    late YamlMap pubspec;
    late YamlMap lock;

    setUpAll(() {
      packageConfig =
          jsonDecode(File('.dart_tool/package_config.json').readAsStringSync())
              as Map<String, Object?>;
      pubspec = loadYaml(File('pubspec.yaml').readAsStringSync()) as YamlMap;
      lock = loadYaml(File('pubspec.lock').readAsStringSync()) as YamlMap;
    });

    Map<String, Object?> packageOf(String name) =>
        (packageConfig['packages']! as List<Object?>)
            .cast<Map<String, Object?>>()
            .firstWhere((package) => package['name'] == name);

    test('the v8 runtime and Zorphy v3 resolve from pub.dev, not a path', () {
      final resolved = <String, String>{};
      for (final name in <String>[
        'zuraffa_core',
        'zorphy_annotation',
        'zorphy',
      ]) {
        final package = packageOf(name);
        var root = package['rootUri']! as String;
        if (!root.endsWith('/')) root = '$root/';
        expect(
          root,
          contains('/hosted/pub.dev/'),
          reason: '$name must resolve from the hosted pub cache, got $root',
        );
        final version = _packageVersion(package);
        expect(version, isNotNull, reason: '$name has no readable version');
        resolved[name] = version!;
      }
      expect(resolved['zuraffa_core'], startsWith('8.'));
      expect(resolved['zorphy_annotation'], startsWith('3.'));
      expect(resolved['zorphy'], startsWith('3.'));

      final overrides = pubspec['dependency_overrides'];
      if (overrides is YamlMap) {
        for (final name in <String>[
          'zuraffa_core',
          'zuraffa',
          'zorphy_annotation',
          'zorphy',
        ]) {
          expect(
            overrides.containsKey(name),
            isFalse,
            reason: '$name must not be overridden to a local checkout',
          );
        }
      }
      final hosted = (lock['packages']! as YamlMap)['zuraffa_core']! as YamlMap;
      final description = hosted['description']! as YamlMap;
      expect(hosted['source'], 'hosted');
      expect(hosted['version'], resolved['zuraffa_core']);
      expect(description['sha256'], isA<String>());

      emitVisual(<String, Object?>{
        'kind': 'consumer_artifacts',
        'status': 'passed',
        'packages': resolved,
        'zuraffa_core_sha256': description['sha256'],
      });
    });
  });

  group('polymorphic UiNode.resolvePath', () {
    test('every catalog variant resolves and writes /contractId', () {
      final lens = UiNode.resolvePath('/contractId');
      expect(lens, isNotNull);
      final variants = <String>{};
      for (final node in _catalogNodes) {
        variants.add(node.runtimeType.toString());
        expect(lens!.get(node), node.contractId);
        final renamed = lens.set(node, '${node.contractId}#copy');
        expect(renamed.runtimeType, node.runtimeType);
        expect(renamed.contractId, '${node.contractId}#copy');
        expect(renamed.toWire()['nodeType'], node.toWire()['nodeType']);
      }
      expect(variants.length, greaterThanOrEqualTo(10));
      emitVisual(<String, Object?>{
        'kind': 'resolve_path',
        'status': 'passed',
        'nodes': _catalogNodes.length,
        'variants': variants.length,
      });
    });

    test('a branch lens keeps the concrete variant of its sealed family', () {
      final layout = UiNode.resolvePath('/children');
      expect(layout, isNotNull);
      final scroll = _catalogNodes.whereType<ZfaScrollNode>().first;
      final written = layout!.set(scroll, scroll.children);
      expect(written.runtimeType, ZfaScrollNode);
      expect((written as ZfaScrollNode).children, scroll.children);
    });
  });

  group('contractId-tagged intent dispatch', () {
    testWidgets('a rendered control tags its intent with its contractId', (
      tester,
    ) async {
      final records = <(String, String)>[];
      final controller = _RecordingController(records);
      final store = ZfaStore(
        registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
          UiScreenDocument.descriptor,
        ]),
      );
      addTearDown(store.dispose);
      final actions = UiActionDispatcher(
        codecs: ZfaIntentCodecRegistry(
          decoders: <String, ZfaIntentDecoder>{'ping': _pingDecoder},
        ),
        controller: controller,
      );

      await tester.pumpUiScreen(
        _dispatchDocument(),
        controller: controller,
        store: store,
        actions: actions,
      );
      await tester.tapContract('interactive.ping');

      expect(records, <(String, String)>[('ping', 'interactive.ping')]);
      emitVisual(<String, Object?>{
        'kind': 'intent_dispatch',
        'status': 'passed',
        'dispatched': <String>['ping@interactive.ping'],
      });
    });
  });

  group('ZfaStore signals and Zorphy patches', () {
    test('a document patch notifies the scoped watch', () async {
      final store = ZfaStore(
        registry: ZfaTypeRegistry(<ZorphyEntityDescriptor>[
          UiScreenDocument.descriptor,
        ]),
      );
      addTearDown(store.dispose);
      final document = _dispatchDocument();
      store.upsert(UiScreenDocument.descriptor, document);
      final afterUpsert = store.revision;
      expect(afterUpsert, greaterThan(0));

      String? titleOf() => store
          .read<UiScreenDocument>(
            UiScreenDocument.descriptor,
            document.screenId,
          )
          ?.title;
      final watch = store.watchValue<String?>(titleOf, titleOf);
      addTearDown(watch.dispose);
      expect(watch.value, 'Consumer contract');

      store
          .document<UiScreenDocument>(
            UiScreenDocument.descriptor,
            document.screenId,
          )
          .patch(UiScreenDocumentPatch().withTitle('Patched v8'));
      // The watch effect runs on the reactive scheduler.
      await Future<void>.delayed(Duration.zero);

      expect(titleOf(), 'Patched v8');
      expect(watch.value, 'Patched v8');
      expect(store.revision, greaterThan(afterUpsert));
      emitVisual(<String, Object?>{
        'kind': 'store_patch',
        'status': 'passed',
        'revision': store.revision,
      });
    });
  });

  group('malformed UI JSON rejection', () {
    test('an unknown node type names /root/nodeType', () {
      final violations = _violations(
        _wireDocument(
          root: <String, Object?>{
            'nodeType': 'not_a_node',
            'contractId': 'contract.unknown',
          },
        ),
      );
      expect(violations.map((violation) => violation.path), <String>[
        '/root/nodeType',
      ]);
      expect(violations.single.expected, startsWith('String (one of:'));
      expect(violations.single.actual, 'String ("not_a_node")');
      emitVisual(<String, Object?>{
        'kind': 'malformed_ui_json',
        'status': 'passed',
        'case': 'unknown node type',
        'paths': violations.map((violation) => violation.path).toList(),
      });
    });

    test('a missing contractId names /root/contractId', () {
      final violations = _violations(
        _wireDocument(
          root: <String, Object?>{
            'nodeType': 'zfa_text_node',
            'text': 'hello v8',
          },
        ),
      );
      expect(violations.map((violation) => violation.path), <String>[
        '/root/contractId',
      ]);
      expect(violations.single.expected, 'String');
      expect(violations.single.actual, 'null');
    });

    test('a mistyped prop names /root/text with both types', () {
      final violations = _violations(
        _wireDocument(
          root: <String, Object?>{
            'nodeType': 'zfa_text_node',
            'contractId': 'contract.text',
            'text': 42,
          },
        ),
      );
      expect(violations.map((violation) => violation.path), <String>[
        '/root/text',
      ]);
      expect(violations.single.expected, 'String');
      expect(violations.single.actual, 'int ("42")');
    });

    test('an unsupported schema version names /schemaVersion and its code', () {
      for (final version in <int>[
        UiScreenSchemaVersion.minimum - 1,
        UiScreenSchemaVersion.current + 1,
      ]) {
        final violations = _violations(_wireDocument(schemaVersion: version));
        expect(violations.map((violation) => violation.path), <String>[
          '/schemaVersion',
        ]);
        expect(violations.single.code, 'unsupported_schema_version');
        expect(violations.single.actual, '$version');
      }
    });

    test('a non-map root names /root', () {
      final wire = _wireDocument();
      wire['root'] = 'root';
      final violations = _violations(wire);
      expect(violations.map((violation) => violation.path), contains('/root'));
      final root = violations.firstWhere(
        (violation) => violation.path == '/root',
      );
      expect(root.expected, 'Map<String, Object?>');
      expect(root.actual, 'String ("root")');
    });
  });
}
