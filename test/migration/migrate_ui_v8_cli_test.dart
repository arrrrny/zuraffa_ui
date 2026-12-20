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

    /// Runs the CLI as a real process. The timeout kills a traversal that
    /// never terminates, so a symlink-following regression fails the test
    /// instead of hanging the suite.
    Future<ProcessResult> runCli(
      List<String> arguments, {
      Duration timeout = const Duration(minutes: 2),
    }) async {
      final process = await Process.start('dart', <String>[
        'run',
        'bin/migrate_ui_v8.dart',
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
