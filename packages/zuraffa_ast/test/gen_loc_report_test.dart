// #528: the codegen-amplification metric must classify generated vs
// production files under a lib/ tree and report gen_loc / prod_loc plus the
// largest single generated file's share, and its --check guard must pass
// within ceilings and fail above them.
import 'dart:io';

import 'package:test/test.dart';

import '../tool/gen_loc_report.dart';

/// Writes [files] (relative path -> content) under a temp `lib/` tree and
/// returns the lib directory. Each content is built by [lines] so the LOC of
/// every fixture file is unambiguous (one trailing newline per line).
Directory fixtureLib(Map<String, String> files) {
  final root = Directory.systemTemp.createTempSync('gen_loc_report_');
  final lib = Directory('${root.path}/lib')..createSync();
  files.forEach((rel, content) {
    final f = File('${lib.path}/$rel')..createSync(recursive: true);
    f.writeAsStringSync(content);
  });
  return lib;
}

/// Builds [count] lines, each terminated by a newline, so `wc -l` and the
/// tool's line count both agree on [count].
String lines(int count) => List.generate(count, (i) => 'line $i\n').join();

/// Runs the CLI entrypoint (`tool/gen_loc_report.dart`'s `main`) as a
/// subprocess and returns its exit code. The `codegen-tracking` CI job
/// depends on this exit contract (`exit(checkCeilings(...))`), so it is
/// asserted end-to-end here as well as through the library functions.
/// `dart test` runs with the package root as CWD, so the tool path is
/// relative to it.
Future<int> runCli(Directory libDir, List<String> ceilings) async {
  final result = await Process.run('dart', [
    'tool/gen_loc_report.dart',
    '--lib',
    libDir.path,
    '--check',
    ...ceilings,
  ]);
  return result.exitCode;
}

void main() {
  group('gen_loc_report', () {
    test('classifies generated vs production and computes the metric', () {
      final lib = fixtureLib(<String, String>{
        'a.zorphy.dart': lines(100),
        'b.zorphy.dart': lines(200),
        'c.freezed.dart': lines(300),
        'x.dart': lines(50),
        'y.dart': lines(50),
        'deep/nested.zorphy.dart': lines(50),
      });
      addTearDown(() => Directory(lib.path).parent.deleteSync(recursive: true));

      final m = measureDir(lib.path);
      // generated: 100 + 200 + 300 + 50 = 650; production: 50 + 50 = 100
      expect(m.genLoc, 650);
      expect(m.prodLoc, 100);
      expect(m.ratio, 6.5);
      expect(m.largestGeneratedFileLoc, 300);
      expect(m.largestShareOfGen, closeTo(300 / 650, 1e-9));
      expect(m.largestGeneratedFilePath, endsWith('c.freezed.dart'));
    });

    test('an empty tree reports zero generated and zero production', () {
      final lib = fixtureLib(<String, String>{});
      addTearDown(() => Directory(lib.path).parent.deleteSync(recursive: true));

      final m = measureDir(lib.path);
      expect(m.genLoc, 0);
      expect(m.prodLoc, 0);
      expect(m.ratio, 0);
      expect(m.largestShareOfGen, 0);
    });

    test('--check passes within ceilings and fails above them', () {
      final lib = fixtureLib(<String, String>{
        'a.zorphy.dart': lines(100),
        'b.zorphy.dart': lines(100),
        'x.dart': lines(100),
      });
      addTearDown(() => Directory(lib.path).parent.deleteSync(recursive: true));

      final m = measureDir(lib.path);
      // gen 200 / prod 100 = ratio 2.0; largest share 100/200 = 0.5
      expect(
        checkCeilings(m, ratioCeiling: 3, largestShareCeiling: 0.9),
        0,
      );
      expect(
        checkCeilings(m, ratioCeiling: 1.5, largestShareCeiling: 0.9),
        1, // ratio 2.0 > 1.5
      );
      expect(
        checkCeilings(m, ratioCeiling: 3, largestShareCeiling: 0.4),
        1, // largest share 0.5 > 0.4
      );
    });
  });

  group('CLI entrypoint exit contract', () {
    test('exits 0 under ceilings and 1 over each limb', () async {
      final lib = fixtureLib(<String, String>{
        'a.zorphy.dart': lines(100),
        'b.zorphy.dart': lines(100),
        'x.dart': lines(100),
      });
      addTearDown(() => Directory(lib.path).parent.deleteSync(recursive: true));
      // gen 200 / prod 100 = ratio 2.0; largest share 100/200 = 0.5
      expect(
        await runCli(lib, [
          '--ratio-ceiling',
          '3',
          '--largest-share-ceiling',
          '0.9',
        ]),
        0, // within both ceilings
      );
      expect(
        await runCli(
          lib,
          ['--ratio-ceiling', '1.5', '--largest-share-ceiling', '0.9'],
        ),
        1, // ratio 2.0 > 1.5
      );
      expect(
        await runCli(
          lib,
          ['--ratio-ceiling', '3', '--largest-share-ceiling', '0.4'],
        ),
        1, // largest share 0.5 > 0.4
      );
    });

    test('fails closed on an empty tree (no .dart files)', () async {
      final lib = fixtureLib(<String, String>{});
      addTearDown(() => Directory(lib.path).parent.deleteSync(recursive: true));
      expect(
        await runCli(
          lib,
          ['--ratio-ceiling', '12', '--largest-share-ceiling', '0.96'],
        ),
        1, // empty input must not pass the guard
      );
    });
  });

  test('checkCeilings fails closed on an empty metrics tree', () {
    const empty = CodegenMetrics(
      genLoc: 0,
      prodLoc: 0,
      largestGeneratedFileLoc: 0,
    );
    expect(checkCeilings(empty), 1);
  });
}
