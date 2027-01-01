import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/durable.dart';
import 'package:zuraffa_ui/ast.dart' as ast;
import 'package:zuraffa_ui/slice_preview.dart';
import 'package:zuraffa_ui_testing/zuraffa_ui_testing.dart';

void registerReq15To17({void Function()? onPassed}) {
  testWidgets('REQ-15: Slice preview protocol & canonical receipt digest', (
    tester,
  ) async {
    expect(slicePreviewRendererVersion, isNotEmpty);
    expect(slicePreviewReceiptSchema, isNotEmpty);

    // Canonical JSON & stable digest determinism regardless of key order.
    final mapA = <String, Object?>{
      'z': 1,
      'a': <String, Object?>{
        'd': null,
        'c': [2, 1],
      },
    };
    final mapB = <String, Object?>{
      'a': <String, Object?>{
        'c': [2, 1],
        'd': null,
      },
      'z': 1,
    };
    expect(canonicalJson(mapA), canonicalJson(mapB));
    expect(
      stableDigest(canonicalJson(mapA)),
      stableDigest(canonicalJson(mapB)),
    );

    // SlicePreviewScenarioState covers every SliceScenario.
    for (final scenario in SliceScenario.values) {
      final state = SlicePreviewScenarioState.of(scenario);
      expect(state.hash, hasLength(8));
    }

    const docWire = <String, Object?>{
      'screenId': 'checkout.confirm',
      'title': 'Confirm',
      'schemaVersion': 8,
      'initialLocalParams': <String, Object?>{},
      'root': <String, Object?>{
        'nodeType': 'zfa_text_node',
        'contractId': 'checkout.title',
        'text': 'Order Ready',
      },
    };
    const spec = SlicePreviewSpec(
      sliceId: 'checkout',
      initialRoute: '/checkout/confirm',
      routes: [
        SlicePreviewRoute(
          path: '/checkout/confirm',
          documentPath: 'checkout/confirm.ui.json',
        ),
        SlicePreviewRoute(
          path: '/checkout/missing',
          documentPath: 'checkout/missing.ui.json',
        ),
      ],
    );
    const assets = SlicePreviewAssets(
      documents: <String, Map<String, Object?>>{
        'checkout/confirm.ui.json': docWire,
      },
    );

    const resolver = SlicePreviewResolver();
    final SlicePreviewResolution resolution = resolver.resolve(spec, assets);
    final SlicePreviewResolvedRoute? resolvedRoute = resolution.route(
      '/checkout/confirm',
    );
    expect(resolvedRoute, isNotNull);
    expect(resolvedRoute!.contractIds, ['checkout.title']);
    expect(
      resolution.diagnostics.any(
        (d) =>
            d.code == SlicePreviewDiagnosticCode.missingDocument &&
            d.severity == SlicePreviewSeverity.error,
      ),
      isTrue,
    );

    // SlicePreviewDiagnostic & SlicePreviewInteractionRecord companion round-trips.
    final diag = resolution.diagnostics.first;
    final diagWire = SlicePreviewDiagnostic.fromWire(diag.toWire());
    expect((diagWire as BoundaryOk<SlicePreviewDiagnostic>).value, diag);

    const interaction = SlicePreviewInteractionRecord(
      contractId: 'checkout.title',
      role: 'expectVisible',
      status: 'passed',
    );
    final intWire = SlicePreviewInteractionRecord.fromWire(
      interaction.toWire(),
    );
    expect(
      (intWire as BoundaryOk<SlicePreviewInteractionRecord>).value,
      interaction,
    );

    final receipt = SlicePreviewReceipt(
      sliceId: 'checkout',
      route: '/checkout/confirm',
      scenario: SliceScenario.ready.name,
      verdict: SlicePreviewVerdict.pass,
      interactions: const [interaction],
      diagnostics: const [],
      requiredContractIds: const {'checkout.title'},
      documentHash: resolvedRoute.documentHash,
    );
    expect(receipt.isGreen, isTrue);
    expect(receipt.missingContractIds, isEmpty);
    expect(receipt.normalizedHash, hasLength(8));

    // Mount SlicePreviewHost offline with NoopZfaController & ZfaStore.
    final store = ZfaStore(registry: ZfaTypeRegistry());
    addTearDown(store.dispose);
    await tester.pumpWidget(
      SlicePreviewHost(
        resolution: resolution,
        route: '/checkout/confirm',
        controller: NoopZfaController(),
        store: store,
      ),
    );
    await tester.pump();
    expect(find.text('Order Ready'), findsOneWidget);
    expect(tester.takeException(), isNull);
    print('[PASS] REQ-15: Slice Preview Protocol & Canonical Receipt Digest');
    onPassed?.call();
  });

  test('REQ-16: Pure-Dart AST facade closure (lib/ast.dart)', () {
    final astFile = File('../lib/ast.dart');
    expect(astFile.existsSync(), isTrue);
    final contents = astFile.readAsStringSync();
    final exports = RegExp(
      r"export '([^']+)'",
    ).allMatches(contents).map((m) => m.group(1)!).toList();
    expect(exports, hasLength(17));
    expect(contents, isNot(contains('ui_theme_tokens.dart')));
    expect(contents, isNot(contains('package:flutter')));

    // Verify no file exported by lib/ast.dart imports flutter.
    // `package:zuraffa_ast/...` exports resolve into the workspace member;
    // relative `src/...` exports resolve under lib/.
    for (final rel in exports) {
      final target = rel.startsWith('package:zuraffa_ast/')
          ? File(
              '../packages/zuraffa_ast/lib/${rel.substring('package:zuraffa_ast/'.length)}',
            )
          : File('../lib/$rel');
      expect(target.existsSync(), isTrue, reason: 'missing $rel');
      final text = target.readAsStringSync();
      expect(text, isNot(contains('package:flutter')));
    }

    // Round-trip UiScreenDocument + UiScreenPatchFrame via package:zuraffa_ui/ast.dart.
    final doc = ast.UiScreenDocument.fromWire(const <String, Object?>{
      'screenId': 'ast.test',
      'title': 'AST Facade',
      'schemaVersion': 8,
      'initialLocalParams': <String, Object?>{},
      'root': <String, Object?>{
        'nodeType': 'zfa_text_node',
        'contractId': 'ast.title',
        'text': 'Before',
      },
    }).getOrThrow();

    final frame = ast.UiScreenPatchFrame.fromWire(const <String, Object?>{
      'protocolVersion': 1,
      'revision': 1,
      'ops': <Object?>[
        <String, Object?>{
          'op': 'set',
          'contractId': 'ast.title',
          'field': 'text',
          'value': 'After',
        },
      ],
    }).getOrThrow();

    final patched = frame.apply(doc);
    expect((patched.root as ast.ZfaTextNode).text, 'After');
    print('[PASS] REQ-16: Pure-Dart AST Facade Closure');
    onPassed?.call();
  });

  test(
    'REQ-17: Subprocess v8 migration CLI (bin/migrate_ui_v8.dart)',
    () async {
      final repoRoot = Directory('..').absolute.path;
      final script = '$repoRoot/bin/migrate_ui_v8.dart';
      final tempDir = Directory.systemTemp.createTempSync('zui_migrate_cli_');
      addTearDown(() => tempDir.deleteSync(recursive: true));

      // Resolve dart binary cleanly when running under flutter_tester.
      final dartBin =
          File(
            '/usr/local/share/flutter/bin/cache/dart-sdk/bin/dart',
          ).existsSync()
          ? '/usr/local/share/flutter/bin/cache/dart-sdk/bin/dart'
          : 'dart';
      final dillPath = '${tempDir.path}/migrate_ui_v8.dill';
      final compile = await Process.run(dartBin, [
        'compile',
        'kernel',
        script,
        '-o',
        dillPath,
      ], workingDirectory: repoRoot);
      expect(compile.exitCode, 0, reason: '${compile.stderr}');
      Future<ProcessResult> runDartCli(List<String> args) =>
          Process.run(dartBin, [dillPath, ...args], workingDirectory: repoRoot);

      // 1. --help exits 0.
      final help = await runDartCli(['--help']);
      expect(help.exitCode, 0, reason: '${help.stderr}');
      expect('${help.stdout}', contains('Usage:'));

      // Prepare v7 fixture + manual-work fixture inside nested dir.
      final srcDir = Directory('${tempDir.path}/src/nested')
        ..createSync(recursive: true);
      final v7File = File('${srcDir.path}/screen.json');
      const v7Source = '''
{
  "schemaVersion": 1,
  "root": {
    "widgetType": "column",
    "children": [
      {"widgetType": "text", "text": "Hello"},
      {"widgetType": "customLegacyThing"}
    ]
  }
}
''';
      v7File.writeAsStringSync(v7Source);

      // 2. Dry-run must not modify source.
      final dryRun = await runDartCli([v7File.path]);
      expect(dryRun.exitCode, 0, reason: '${dryRun.stderr}');
      expect(v7File.readAsStringSync(), v7Source);

      // 3. --strict exits 2 on manual work.
      final strict = await runDartCli(['--strict', v7File.path]);
      expect(strict.exitCode, 2, reason: 'stdout=${strict.stdout}');

      // 4. --json outputs valid JSON.
      final jsonRes = await runDartCli(['--json', v7File.path]);
      expect(jsonRes.exitCode, 0);
      final decoded = jsonDecode('${jsonRes.stdout}') as Map<String, Object?>;
      expect(decoded['apply'], isFalse);
      expect(decoded['documents'], isList);

      // 5. --apply --out-dir preserves nested directory structure + overrides.
      final outDir = Directory('${tempDir.path}/out');
      final applyOut = await runDartCli([
        '--apply',
        '--out-dir',
        outDir.path,
        '--screen-id',
        'custom.id',
        '--title',
        'Custom Title',
        '${tempDir.path}/src',
      ]);
      expect(applyOut.exitCode, 0, reason: '${applyOut.stderr}');
      final migratedOut = File('${outDir.path}/nested/screen.v8.json');
      expect(migratedOut.existsSync(), isTrue);
      final migratedJson =
          jsonDecode(migratedOut.readAsStringSync()) as Map<String, Object?>;
      expect(migratedJson['screenId'], 'custom.id');
      expect(migratedJson['title'], 'Custom Title');
      expect(migratedJson['schemaVersion'], 8);

      // 6. Second-run idempotence on already migrated file.
      final secondRun = await runDartCli(['--json', migratedOut.path]);
      expect(secondRun.exitCode, 0);
      final secondJson =
          jsonDecode('${secondRun.stdout}') as Map<String, Object?>;
      final secondDocs = secondJson['documents'] as List<Object?>;
      expect((secondDocs.first as Map<String, Object?>)['changed'], isFalse);

      // 7. --apply --in-place creates .v7.bak rollback file.
      final inPlace = await runDartCli(['--apply', '--in-place', v7File.path]);
      expect(inPlace.exitCode, 0, reason: '${inPlace.stderr}');
      final backup = File('${v7File.path}.v7.bak');
      expect(backup.existsSync(), isTrue);
      expect(backup.readAsStringSync(), v7Source);

      // 8. Missing path exits 66.
      final missing = await runDartCli(['${tempDir.path}/does_not_exist.json']);
      expect(missing.exitCode, 66);

      // 9. Unknown flag exits 64.
      final unknownFlag = await runDartCli(['--no-such-flag', v7File.path]);
      expect(unknownFlag.exitCode, 64);

      // 10. Mutually exclusive --in-place + --out-dir exits 64.
      final exclusive = await runDartCli([
        '--apply',
        '--in-place',
        '--out-dir',
        outDir.path,
        v7File.path,
      ]);
      expect(exclusive.exitCode, 64);

      print(
        '[PASS] REQ-17: Subprocess v8 Migration CLI (bin/migrate_ui_v8.dart)',
      );
      onPassed?.call();
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
