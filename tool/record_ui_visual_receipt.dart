// ZUI-019: assembles `.zfa/receipts/ui_visual.v1.json` from real run evidence.
//
// The receipt is a build artifact, not source: it records the machine that ran
// the suites (hostname, pub-cache paths, commit), so it is gitignored and
// regenerated per run instead of being committed and going stale.
//
// The visual suites print one `ZFA_VISUAL_V1: {json}` marker line per record
// (accessibility matrix configuration, keyboard traversal, localized
// currency, live-patch preservation, consumer contract checks) and the
// integration driver writes semantics/screenshot artifacts. This tool reads
// those evidence logs plus the resolved package graph, validates that the
// required targets and consumer checks are actually present, and only then
// writes the receipt. It never invents a record a run did not produce.
import 'dart:convert';
import 'dart:io';

import 'package:yaml/yaml.dart';

/// Evidence line prefix shared with every visual suite.
const String visualMarker = 'ZFA_VISUAL_V1:';

/// Receipt schema id.
const String receiptSchema = 'ui_visual.v1';

/// Targets the issue's matrix requires.
const List<String> requiredTargets = <String>[
  'macos',
  'ios-simulator',
  'android-emulator',
];

/// Consumer checks the Zuraffa v8 receipt requires.
const List<String> requiredConsumerKinds = <String>[
  'consumer_artifacts',
  'resolve_path',
  'intent_dispatch',
  'store_patch',
  'malformed_ui_json',
];

void main(List<String> arguments) {
  final options = _Options.parse(arguments);
  if (options.error != null) {
    stderr.writeln(options.error);
    stderr.writeln(_usage);
    exitCode = 64;
    return;
  }

  final problems = <String>[];
  final records = <Map<String, Object?>>[];
  for (final evidence in options.evidence) {
    final type = FileSystemEntity.typeSync(evidence);
    if (type == FileSystemEntityType.directory) {
      final files =
          Directory(
              evidence,
            ).listSync(recursive: true).whereType<File>().toList()
            ..sort((a, b) => a.path.compareTo(b.path));
      if (files.isEmpty) {
        problems.add('evidence directory has no files: $evidence');
      }
      for (final file in files) {
        records.addAll(_recordsOf(file));
      }
    } else if (type == FileSystemEntityType.file) {
      records.addAll(_recordsOf(File(evidence)));
    } else {
      problems.add('evidence not found: $evidence');
    }
  }
  if (records.isEmpty) {
    problems.add('no $visualMarker records in the evidence');
  }

  final receipt = _buildReceipt(
    options: options,
    records: records,
    problems: problems,
  );

  if (problems.isNotEmpty) {
    stderr.writeln('receipt NOT written: ${problems.length} problem(s)');
    for (final problem in problems) {
      stderr.writeln('  - $problem');
    }
    exitCode = 2;
    return;
  }

  final out = File(options.out);
  out.parent.createSync(recursive: true);
  final temporary = File('${out.path}.tmp')
    ..writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(receipt)}\n',
    );
  temporary.renameSync(out.path);
  stdout.writeln('wrote ${out.path}');
  final targetSummary = (receipt['targets']! as Map<String, Object?>).entries
      .map((entry) {
        final target = entry.value! as Map<String, Object?>;
        return '${entry.key}=${target['status']}';
      })
      .join(' ');
  stdout.writeln('targets: $targetSummary');
}

const String _usage = r'''
usage: dart run tool/record_ui_visual_receipt.dart \
  --evidence <file-or-dir>... [--artifacts <dir>]... \
  [--out .zfa/receipts/ui_visual.v1.json] \
  [--allow-target-gap <target>=<reason>]... [--repo-root <dir>]''';

/// Parsed command line.
final class _Options {
  _Options._({
    required this.evidence,
    required this.artifacts,
    required this.out,
    required this.gaps,
    required this.repoRoot,
    this.error,
  });

  factory _Options.parse(List<String> arguments) {
    final evidence = <String>[];
    final artifacts = <String>[];
    final gaps = <String, String>{};
    var out = '.zfa/receipts/ui_visual.v1.json';
    var repoRoot = '.';
    String? error;
    String? take(int index) =>
        index + 1 < arguments.length ? arguments[index + 1] : null;
    for (var index = 0; index < arguments.length; index++) {
      final argument = arguments[index];
      switch (argument) {
        case '--evidence':
          final value = take(index);
          if (value == null) {
            error = '--evidence needs a value';
          } else {
            evidence.add(value);
            index++;
          }
        case '--artifacts':
          final value = take(index);
          if (value == null) {
            error = '--artifacts needs a value';
          } else {
            artifacts.add(value);
            index++;
          }
        case '--out':
          final value = take(index);
          if (value == null) {
            error = '--out needs a value';
          } else {
            out = value;
            index++;
          }
        case '--repo-root':
          final value = take(index);
          if (value == null) {
            error = '--repo-root needs a value';
          } else {
            repoRoot = value;
            index++;
          }
        case '--allow-target-gap':
          final value = take(index);
          if (value == null || !value.contains('=')) {
            error = '--allow-target-gap needs <target>=<reason>';
          } else {
            final split = value.indexOf('=');
            gaps[value.substring(0, split)] = value.substring(split + 1);
            index++;
          }
        default:
          error = 'unknown argument: $argument';
      }
    }
    if (evidence.isEmpty) error ??= 'at least one --evidence is required';
    return _Options._(
      evidence: evidence,
      artifacts: artifacts,
      out: out,
      gaps: gaps,
      repoRoot: repoRoot,
      error: error,
    );
  }

  final List<String> evidence;
  final List<String> artifacts;
  final String out;
  final Map<String, String> gaps;
  final String repoRoot;
  final String? error;
}

/// Every marker record in [file].
List<Map<String, Object?>> _recordsOf(File file) {
  final records = <Map<String, Object?>>[];
  for (final line in file.readAsLinesSync()) {
    final at = line.indexOf(visualMarker);
    if (at < 0) continue;
    final payload = line.substring(at + visualMarker.length).trim();
    if (payload.isEmpty) continue;
    final decoded = jsonDecode(payload);
    if (decoded is Map<String, Object?>) {
      records.add(decoded);
    } else if (decoded is Map) {
      records.add(Map<String, Object?>.from(decoded));
    }
  }
  return records;
}

/// Reads the resolved package facts out of package_config + the lockfile.
Map<String, Object?> _packageFacts(String repoRoot, List<String> problems) {
  final configFile = File('$repoRoot/.dart_tool/package_config.json');
  if (!configFile.existsSync()) {
    problems.add('missing ${configFile.path}');
    return <String, Object?>{};
  }
  final config =
      jsonDecode(configFile.readAsStringSync()) as Map<String, Object?>;
  final lockFile = File('$repoRoot/pubspec.lock');
  final lock = lockFile.existsSync()
      ? loadYaml(lockFile.readAsStringSync())
      : null;
  final lockPackages = lock is YamlMap
      ? lock['packages'] as YamlMap? ?? YamlMap()
      : YamlMap();

  final facts = <String, Object?>{};
  for (final entry
      in (config['packages']! as List<Object?>).cast<Map<String, Object?>>()) {
    final name = entry['name']! as String;
    if (!const <String>{
      'zuraffa_core',
      'zorphy_annotation',
      'zorphy',
      'zuraffa_ui',
    }.contains(name)) {
      continue;
    }
    // rootUri may be relative to the package_config file and may lack the
    // trailing slash that makes `resolve` treat it as a directory.
    final declared = entry['rootUri']! as String;
    final base = configFile.absolute.uri;
    var rootUri = base.resolve(declared).toString();
    if (!rootUri.endsWith('/')) rootUri = '$rootUri/';
    final hosted = rootUri.contains('/hosted/pub.dev/');
    final locked = lockPackages[name] as YamlMap?;
    final description = locked?['description'] as YamlMap?;
    final sha = locked?['sha256'] ?? description?['sha256'];
    facts[name] = <String, Object?>{
      'version': _packageVersion(rootUri),
      'source': hosted ? 'hosted' : 'local',
      'rootUri': rootUri,
      'sha256': ?sha,
    };
  }
  return facts;
}

/// The version a package's own pubspec declares.
String? _packageVersion(String rootUri) {
  final file = File.fromUri(Uri.parse(rootUri).resolve('pubspec.yaml'));
  if (!file.existsSync()) return null;
  final yaml = loadYaml(file.readAsStringSync());
  return yaml is YamlMap ? yaml['version'] as String? : null;
}

/// Runs git in [repoRoot] and returns stdout, or null.
String? _git(String repoRoot, List<String> arguments) {
  try {
    final result = Process.runSync(
      'git',
      arguments,
      workingDirectory: repoRoot,
    );
    if (result.exitCode != 0) return null;
    return '${result.stdout}'.trim();
  } on ProcessException {
    return null;
  }
}

/// A small deterministic digest for artifact identity (FNV-1a 32 bit).
String _digest(List<int> bytes) {
  var hash = 0x811c9dc5;
  for (final byte in bytes) {
    hash ^= byte;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash.toRadixString(16).padLeft(8, '0');
}

/// Every artifact file under the given directories.
List<Map<String, Object?>> _artifactFacts(List<String> directories) {
  final facts = <Map<String, Object?>>[];
  for (final directory in directories) {
    final root = Directory(directory);
    if (!root.existsSync()) continue;
    for (final entity in root.listSync(recursive: true)) {
      if (entity is! File) continue;
      final bytes = entity.readAsBytesSync();
      facts.add(<String, Object?>{
        'path': entity.path,
        'bytes': bytes.length,
        'digest': 'fnv1a32:${_digest(bytes)}',
      });
    }
  }
  facts.sort((a, b) => '${a['path']}'.compareTo('${b['path']}'));
  return facts;
}

/// The receipt document, with [problems] appended for every unmet gate.
Map<String, Object?> _buildReceipt({
  required _Options options,
  required List<Map<String, Object?>> records,
  required List<String> problems,
}) {
  final packages = _packageFacts(options.repoRoot, problems);
  for (final name in <String>['zuraffa_core', 'zorphy_annotation']) {
    final package = packages[name] as Map<String, Object?>?;
    if (package == null) {
      problems.add('$name did not resolve');
      continue;
    }
    if (package['source'] != 'hosted') {
      problems.add(
        '$name resolves from ${package['source']}: ${package['rootUri']}',
      );
    }
    final expectedMajor = name == 'zuraffa_core' ? '8' : '3';
    if (!'${package['version']}'.startsWith('$expectedMajor.')) {
      problems.add('$name is ${package['version']}, expected v$expectedMajor');
    }
  }

  final byKind = <String, List<Map<String, Object?>>>{};
  for (final record in records) {
    byKind
        .putIfAbsent('${record['kind']}', () => <Map<String, Object?>>[])
        .add(record);
  }

  // The consumer contract: every named check must have passed.
  final consumerChecks = <Map<String, Object?>>[];
  for (final kind in requiredConsumerKinds) {
    final matches = byKind[kind] ?? const <Map<String, Object?>>[];
    if (matches.isEmpty) {
      problems.add('consumer contract: no "$kind" record');
    } else {
      consumerChecks.addAll(matches);
    }
  }

  // The accessibility matrix must cover every named dimension.
  final matrix =
      byKind['accessibility_matrix'] ?? const <Map<String, Object?>>[];
  final scales = matrix.map((record) => record['textScale']).toSet();
  final directions = matrix.map((record) => record['textDirection']).toSet();
  final brightnesses = matrix.map((record) => record['brightness']).toSet();
  final sizes = matrix.map((record) => record['size']).toSet();
  for (final scale in <Object?>{1.0, 1.3, 2.0}) {
    if (!scales.contains(scale)) {
      problems.add('accessibility matrix: text scale $scale not covered');
    }
  }
  for (final direction in <Object?>{'ltr', 'rtl'}) {
    if (!directions.contains(direction)) {
      problems.add('accessibility matrix: $direction not covered');
    }
  }
  for (final brightness in <Object?>{'light', 'dark'}) {
    if (!brightnesses.contains(brightness)) {
      problems.add('accessibility matrix: $brightness theme not covered');
    }
  }
  if (!matrix.any((record) => record['highContrast'] == true)) {
    problems.add('accessibility matrix: high contrast not covered');
  }
  if (!matrix.any((record) => record['disableAnimations'] == true)) {
    problems.add('accessibility matrix: reduced motion not covered');
  }
  if (sizes.length < 3) {
    problems.add('accessibility matrix: fewer than 3 breakpoints');
  }
  for (final kind in <String>[
    'keyboard_traversal',
    'localized_currency',
    'live_patch_preservation',
  ]) {
    if ((byKind[kind] ?? const <Map<String, Object?>>[]).isEmpty) {
      problems.add('accessibility: no "$kind" record');
    }
  }

  // Real targets: each needs a device record AND behavioural evidence.
  final targets = <String, Object?>{};
  for (final target in requiredTargets) {
    final device = (byKind['device'] ?? const <Map<String, Object?>>[])
        .where((record) => record['target'] == target)
        .toList();
    final behavioural = records
        .where((record) => record['target'] == target)
        .where((record) => record['kind'] != 'device')
        .toList();
    final gap = options.gaps[target];
    if (device.isEmpty || behavioural.isEmpty) {
      if (gap == null) {
        problems.add(
          'target $target has device=${device.length} '
          'behavioural=${behavioural.length} (pass --allow-target-gap '
          '$target=<reason> to record an explicit gap)',
        );
        targets[target] = <String, Object?>{'status': 'missing'};
      } else {
        targets[target] = <String, Object?>{
          'status': 'not_run',
          'reason': gap,
        };
      }
      continue;
    }
    targets[target] = <String, Object?>{
      'status': 'passed',
      'device': device.first,
      'records': behavioural.map((record) => record['kind']).toList(),
      'screenshots': records
          .where((record) => record['target'] == target)
          .where((record) => record['kind'] == 'screenshot')
          .map((record) => record['name'])
          .toList(),
      'semantics': records
          .where((record) => record['target'] == target)
          .where((record) => record['kind'] == 'semantics')
          .map((record) => record['artifact'])
          .toList(),
    };
  }

  final commit = _git(options.repoRoot, <String>['rev-parse', 'HEAD']);
  final branch = _git(options.repoRoot, <String>[
    'rev-parse',
    '--abbrev-ref',
    'HEAD',
  ]);
  return <String, Object?>{
    'schema': receiptSchema,
    'generatedAt': DateTime.now().toUtc().toIso8601String(),
    'repo': <String, Object?>{
      'name': 'arrrrny/zuraffa_ui',
      'branch': branch,
      'commit': commit,
    },
    'toolchain': <String, Object?>{
      'dart': Platform.version.split(' ').first,
      'hostOs':
          '${Platform.operatingSystem} '
          '${Platform.operatingSystemVersion}',
    },
    'packages': packages,
    'targets': targets,
    'consumerContract': <String, Object?>{
      'status': consumerChecks.length == requiredConsumerKinds.length
          ? 'passed'
          : 'incomplete',
      'checks': consumerChecks,
    },
    'accessibility': <String, Object?>{
      'configurations': matrix,
      'keyboardTraversal': byKind['keyboard_traversal'],
      'localizedCurrency': byKind['localized_currency'],
      'livePatchPreservation': byKind['live_patch_preservation'],
    },
    'artifacts': <String, Object?>{
      'files': _artifactFacts(options.artifacts),
    },
    'records': records,
  };
}
