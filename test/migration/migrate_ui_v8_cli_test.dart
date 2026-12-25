// The CLI is compiled once in setUpAll before any test runs; on a loaded
// fleet host that compile can outlast the 30 s default, so the whole file
// gets a generous budget while each subprocess keeps its own timeout.
@Timeout(Duration(minutes: 5))
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../bin/migrate_ui_v8.dart' as cli;

/// End-to-end CLI tests for `bin/migrate_ui_v8.dart`
/// (arrrrny/zuraffa_ui#258).
///
/// The write-path tests drive the real script in a subprocess, because the
/// properties under test are process-level: the exit code of a missing
/// option value, an atomic rename instead of a truncating write, and a
/// traversal that never follows a symlink.
void main() {
  group('migrate_ui_v8 CLI (#258)', () {
    late Directory root;

    // Every test drives the CLI in a fresh process, and `dart run` recompiles
    // the entrypoint each time: measured at 33 s on the loaded fleet host,
    // which is what made this file's 60 s traversal budget (and the suite's
    // default test timeout) flake. Compiling the kernel ONCE keeps every
    // process-level property under test (exit codes, atomic rename, symlink
    // traversal) and takes the repeated compile off the critical path.
    late Directory kernelRoot;
    late String cliKernel;

    setUpAll(() async {
      kernelRoot = await Directory.systemTemp.createTemp(
        'migrate_ui_v8_258_kernel_',
      );
      cliKernel = '${kernelRoot.path}/migrate_ui_v8.dill';
      final result = await Process.run('dart', <String>[
        'compile',
        'kernel',
        'bin/migrate_ui_v8.dart',
        '-o',
        cliKernel,
      ]);
      expect(result.exitCode, 0, reason: '${result.stderr}');
    });

    tearDownAll(() async {
      if (kernelRoot.existsSync()) await kernelRoot.delete(recursive: true);
    });

    setUp(() async {
      root = await Directory.systemTemp.createTemp('migrate_ui_v8_258_');
    });

    tearDown(() async {
      if (root.existsSync()) await root.delete(recursive: true);
    });

    String v7(String label) => jsonEncode(<String, Object?>{
      'schemaVersion': 1,
      'root': <String, Object?>{
        'widgetType': 'button',
        'label': label,
        'variant': 'primary',
      },
    });

    Future<File> writeV7(String relativePath, String label) async {
      final file = File('${root.path}/$relativePath');
      await file.parent.create(recursive: true);
      await file.writeAsString(v7(label));
      return file;
    }

    /// Runs the compiled CLI as a real process. The timeout kills a traversal
    /// that never terminates, so a symlink-following regression fails the test
    /// instead of hanging the suite.
    Future<ProcessResult> runCli(
      List<String> arguments, {
      Duration timeout = const Duration(minutes: 2),
    }) async {
      final process = await Process.start('dart', <String>[
        cliKernel,
        ...arguments,
      ], workingDirectory: Directory.current.path);
      final stdoutText = process.stdout.transform(utf8.decoder).join();
      final stderrText = process.stderr.transform(utf8.decoder).join();
      final code = await process.exitCode.timeout(
        timeout,
        onTimeout: () {
          process.kill(ProcessSignal.sigkill);
          return -1;
        },
      );
      return ProcessResult(
        process.pid,
        code,
        await stdoutText,
        await stderrText,
      );
    }

    test('--out-dir keeps every nested file under its relative path', () async {
      await writeV7('a/home.json', 'A');
      await writeV7('b/home.json', 'B');
      final out = Directory('${root.path}/out');

      final result = await runCli(<String>[
        '--apply',
        '--out-dir',
        out.path,
        root.path,
      ]);

      expect(result.exitCode, 0, reason: '${result.stderr}');
      final a = File('${out.path}/a/home.v8.json');
      final b = File('${out.path}/b/home.v8.json');
      expect(a.existsSync(), isTrue, reason: '${result.stdout}');
      expect(b.existsSync(), isTrue, reason: '${result.stdout}');
      // Both files survived: the second migration did not overwrite the
      // first one's output.
      expect(await a.readAsString(), isNot(await b.readAsString()));
    });

    test('--out-dir fails loudly on a remaining target collision', () async {
      final first = await writeV7('a/home.json', 'A');
      final second = await writeV7('b/home.json', 'B');
      final out = Directory('${root.path}/out');

      final result = await runCli(<String>[
        '--apply',
        '--out-dir',
        out.path,
        first.path,
        second.path,
      ]);

      expect(result.exitCode, isNot(0));
      expect(result.stderr, contains('collision'));
      expect(
        File('${out.path}/home.v8.json').existsSync(),
        isFalse,
        reason: 'a colliding batch must not write anything',
      );
    });

    test(
      '--out-dir fails loudly when two roots share a relative path',
      () async {
        await writeV7('r1/a/home.json', 'A');
        await writeV7('r2/a/home.json', 'B');
        final out = Directory('${root.path}/out');

        final result = await runCli(<String>[
          '--apply',
          '--out-dir',
          out.path,
          '${root.path}/r1',
          '${root.path}/r2',
        ]);

        expect(result.exitCode, isNot(0));
        expect(result.stderr, contains('collision'));
        expect(
          File('${out.path}/a/home.v8.json').existsSync(),
          isFalse,
          reason: 'a colliding batch must not write anything',
        );
      },
    );

    test('one document under two spellings is migrated once', () async {
      final source = await writeV7('a/home.json', 'Once');
      final out = Directory('${root.path}/out');

      final result = await runCli(<String>[
        '--apply',
        '--out-dir',
        out.path,
        source.path,
        '${root.path}/a/../a/home.json',
      ]);

      expect(result.exitCode, 0, reason: '${result.stderr}');
      expect(File('${out.path}/home.v8.json').existsSync(), isTrue);
    });

    test(
      'a missing option value sets exitCode 64 instead of exiting',
      () async {
        final previous = exitCode;
        addTearDown(() => exitCode = previous);
        exitCode = 0;

        // In-process on purpose: a direct exit(64) would kill this isolate,
        // which is exactly the untestable hard exit the issue reports.
        await cli.main(<String>['--out-dir']);

        expect(exitCode, 64);
      },
    );

    test('--in-place replaces the file atomically', () async {
      final source = await writeV7('screen.json', 'Atomic');
      final original = await source.readAsString();
      // A hard link shares the inode. A rename swaps the directory entry
      // (the witness keeps the original bytes); a truncating write mutates
      // the shared inode and the witness changes too.
      final witness = '${root.path}/witness.json';
      final linked = await Process.run('ln', <String>[source.path, witness]);
      expect(linked.exitCode, 0, reason: '${linked.stderr}');

      final result = await runCli(<String>[
        '--apply',
        '--in-place',
        source.path,
      ]);

      expect(result.exitCode, 0, reason: '${result.stderr}');
      expect(await File(witness).readAsString(), original);
      final migrated = await source.readAsString();
      expect(migrated, isNot(original));
      expect(() => jsonDecode(migrated), returnsNormally);
      expect(await File('${source.path}.v7.bak').readAsString(), original);
      final leftovers = root
          .listSync(recursive: true)
          .where((entity) => entity.path.contains('.tmp-'))
          .toList();
      expect(leftovers, isEmpty, reason: 'the sibling temp file must be gone');
    });

    test(
      '--in-place repairs a partial backup instead of trusting it',
      () async {
        final source = await writeV7('screen.json', 'Repair');
        final original = await source.readAsString();
        await File('${source.path}.v7.bak').writeAsString('{"partial":');

        final result = await runCli(<String>[
          '--apply',
          '--in-place',
          source.path,
        ]);

        expect(result.exitCode, 0, reason: '${result.stderr}');
        expect(await File('${source.path}.v7.bak').readAsString(), original);
      },
    );

    test('--in-place keeps the source file mode', () async {
      final source = await writeV7('screen.json', 'Mode');
      final chmod = await Process.run('chmod', <String>['600', source.path]);
      expect(chmod.exitCode, 0, reason: '${chmod.stderr}');

      final result = await runCli(<String>[
        '--apply',
        '--in-place',
        source.path,
      ]);

      expect(result.exitCode, 0, reason: '${result.stderr}');
      final mode = source.statSync().mode & 0xfff;
      expect(mode.toRadixString(8), '600');
    });

    test(
      '--in-place on a symlink migrates its target and keeps the link',
      () async {
        final source = await writeV7('real/screen.json', 'Linked');
        final original = await source.readAsString();
        final link = Link('${root.path}/link.json');
        await link.create(source.path);

        final result = await runCli(<String>[
          '--apply',
          '--in-place',
          link.path,
        ]);

        expect(result.exitCode, 0, reason: '${result.stderr}');
        expect(
          FileSystemEntity.typeSync(link.path, followLinks: false),
          FileSystemEntityType.link,
        );
        expect(await source.readAsString(), isNot(original));
        expect(await File('${link.path}.v7.bak').readAsString(), original);
      },
    );

    test('directory traversal never follows symlinks', () async {
      await writeV7('input/real/home.json', 'Real');
      await writeV7('outside/hidden.json', 'Hidden');
      await Link('${root.path}/input/linked').create('${root.path}/outside');
      await Link('${root.path}/input/loop').create('${root.path}/input');
      await Link(
        '${root.path}/input/broken',
      ).create('${root.path}/missing.json');

      final result = await runCli(<String>[
        '${root.path}/input',
      ], timeout: const Duration(seconds: 60));

      expect(result.exitCode, 0, reason: 'stderr: ${result.stderr}');
      expect(result.stdout, contains('real/home.json'));
      expect(result.stdout, isNot(contains('hidden.json')));
    });
  });
}
