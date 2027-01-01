// Codegen-amplification metric for issue #528.
//
// Measures generated LOC (`*.zorphy.dart` and siblings) against production LOC
// under a lib/ tree, plus the share held by the largest single generated file.
// `ui_node.zorphy.dart` alone is 40,223 of 43,086 zuraffa_ast generated LOC
// (93.4%) — the concentration this tracks so a future split lands visibly.
// Generated files are codegen output and are never hand-edited (fork rule);
// this tool only reads them.
import 'dart:io';

/// Codegen-owned suffixes; every other `.dart` under lib/ is production.
const Set<String> kGeneratedSuffixes = {
  '.zorphy.dart',
  '.g.dart',
  '.g.theme.dart',
  '.freezed.dart',
  '.generated.dart',
};

class CodegenMetrics {
  const CodegenMetrics({
    required this.genLoc,
    required this.prodLoc,
    required this.largestGeneratedFileLoc,
    this.largestGeneratedFilePath,
  });

  final int genLoc;
  final int prodLoc;
  final int largestGeneratedFileLoc;
  final String? largestGeneratedFilePath;

  /// gen_loc / prod_loc; 0 when both are empty, infinity when only generated.
  double get ratio {
    if (prodLoc == 0) return genLoc == 0 ? 0 : double.infinity;
    return genLoc / prodLoc;
  }

  /// Largest generated file's share of total generated LOC.
  double get largestShareOfGen =>
      genLoc == 0 ? 0 : largestGeneratedFileLoc / genLoc;
}

int _locOf(File f) {
  final lines = f.readAsStringSync().split('\n');
  // A trailing newline does not start an extra line.
  return lines.length - (lines.last.isEmpty ? 1 : 0);
}

/// Measures [libDir] recursively: generated LOC vs production LOC and the
/// largest single generated file.
CodegenMetrics measureDir(String libDir) {
  final gen = <File>[];
  final prod = <File>[];
  for (final entity in Directory(libDir).listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    (kGeneratedSuffixes.any(entity.path.endsWith) ? gen : prod).add(entity);
  }
  var genLoc = 0;
  var prodLoc = 0;
  var largest = 0;
  String? largestPath;
  for (final f in gen) {
    final loc = _locOf(f);
    genLoc += loc;
    if (loc > largest) {
      largest = loc;
      largestPath = f.path;
    }
  }
  for (final f in prod) {
    prodLoc += _locOf(f);
  }
  return CodegenMetrics(
    genLoc: genLoc,
    prodLoc: prodLoc,
    largestGeneratedFileLoc: largest,
    largestGeneratedFilePath: largestPath,
  );
}

String _fmt(double v) => v.isFinite ? v.toStringAsFixed(2) : 'inf';

String _pct(double v) => '${(v * 100).toStringAsFixed(1)}%';

String formatReport(CodegenMetrics m, String libDir) {
  return 'codegen amplification — $libDir\n'
      '  gen_loc (generated)  : ${m.genLoc}\n'
      '  prod_loc (production): ${m.prodLoc}\n'
      '  gen/prod ratio       : ${_fmt(m.ratio)}\n'
      '  largest generated    : ${m.largestGeneratedFileLoc} LOC '
      '(${m.largestGeneratedFilePath ?? 'n/a'})\n'
      '  largest share of gen : ${_pct(m.largestShareOfGen)}\n';
}

/// 0 when within ceilings, 1 when any is exceeded or the tree holds no
/// `.dart` files at all (fails closed on empty input).
int checkCeilings(
  CodegenMetrics m, {
  double ratioCeiling = double.infinity,
  double largestShareCeiling = double.infinity,
}) {
  if (m.genLoc == 0 && m.prodLoc == 0) {
    stderr.writeln(
      'codegen: no .dart files found (empty tree), failing closed',
    );
    return 1;
  }
  final violations = <String>[];
  if (m.ratio > ratioCeiling) {
    violations.add(
      'gen/prod ratio ${_fmt(m.ratio)} > ceiling ${_fmt(ratioCeiling)}',
    );
  }
  if (m.largestShareOfGen > largestShareCeiling) {
    violations.add(
      'largest generated file share ${_pct(m.largestShareOfGen)} '
      '> ceiling ${_pct(largestShareCeiling)} '
      '(${m.largestGeneratedFilePath ?? 'n/a'})',
    );
  }
  if (violations.isEmpty) return 0;
  stderr.writeln('codegen amplification over ceiling:');
  for (final v in violations) {
    stderr.writeln('  - $v');
  }
  return 1;
}

void main(List<String> args) {
  var libDir = 'lib';
  var check = false;
  var ratioCeiling = double.infinity;
  var largestShareCeiling = double.infinity;
  for (var i = 0; i < args.length; i++) {
    switch (args[i]) {
      case '--lib':
        libDir = args[++i];
      case '--check':
        check = true;
      case '--ratio-ceiling':
        ratioCeiling = double.parse(args[++i]);
      case '--largest-share-ceiling':
        largestShareCeiling = double.parse(args[++i]);
      default:
        stderr.writeln('unknown argument: ${args[i]}');
        exit(64);
    }
  }
  final m = measureDir(libDir);
  stdout.write(formatReport(m, libDir));
  if (!check) exit(0);
  exit(
    checkCeilings(
      m,
      ratioCeiling: ratioCeiling,
      largestShareCeiling: largestShareCeiling,
    ),
  );
}
