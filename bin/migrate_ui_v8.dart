// Migrates v7 ShadNodeTree JSON documents to the v8 UiScreenDocument schema.
//
// Dry-run by default: it prints what each document would become and every
// semantic decision, and writes nothing. `--apply` writes the migrated JSON;
// a second run over the output is a no-op (idempotence).
//
// Usage:
//   dart run bin/migrate_ui_v8.dart [options] <file-or-directory>...
//
// Options:
//   --apply             write the migrated documents (default: dry run)
//   --in-place          with --apply, overwrite the source and keep its
//                       original bytes at <file>.v7.bak (the rollback)
//   --out-dir <dir>     with --apply, write each document into <dir>, keeping
//                       its path relative to the input directory
//   --screen-id <id>    override the document's screenId (single document)
//   --title <title>     override the document's title
//   --json              print the machine-readable report instead of text
//   --strict            exit 2 when a document reports manual work
//   --help, -h          print this help
import 'dart:convert';
import 'dart:io';

import 'package:zuraffa_ui/src/migration/ui_v8_codemod.dart';

const _usage = '''
Migrate v7 ShadNodeTree JSON documents to the v8 UiScreenDocument schema.

Usage: dart run bin/migrate_ui_v8.dart [options] <file-or-directory>...

Options:
  --apply             write the migrated documents (default: dry run)
  --in-place          with --apply, overwrite the source, keeping the original
                      bytes at <file>.v7.bak (the rollback)
  --out-dir <dir>     with --apply, write each document into <dir>, keeping
                      its path relative to the input directory
  --screen-id <id>    override the document's screenId (single document)
  --title <title>     override the document's title
  --json              print the machine-readable report instead of text
  --strict            exit 2 when a document reports manual work
  --help, -h          print this help
''';

Future<void> main(List<String> arguments) async {
  final paths = <String>[];
  var apply = false;
  var inPlace = false;
  var strict = false;
  var asJson = false;
  String? outDir;
  String? screenId;
  String? title;

  try {
    for (var i = 0; i < arguments.length; i++) {
      final argument = arguments[i];
      switch (argument) {
        case '--apply':
          apply = true;
        case '--in-place':
          inPlace = true;
        case '--strict':
          strict = true;
        case '--json':
          asJson = true;
        case '--out-dir':
          outDir = _value(arguments, ++i, '--out-dir');
        case '--screen-id':
          screenId = _value(arguments, ++i, '--screen-id');
        case '--title':
          title = _value(arguments, ++i, '--title');
        case '--help' || '-h':
          stdout.write(_usage);
          return;
        default:
          if (argument.startsWith('-')) {
            stderr.writeln('unknown option: $argument');
            stderr.write(_usage);
            exitCode = 64;
            return;
          }
          paths.add(argument);
      }
    }
  } on _UsageException catch (error) {
    stderr.writeln(error.message);
    stderr.write(_usage);
    exitCode = 64;
    return;
  }
  if (paths.isEmpty) {
    stderr.write(_usage);
    exitCode = 64;
    return;
  }
  if (inPlace && outDir != null) {
    stderr.writeln('--in-place and --out-dir are mutually exclusive');
    exitCode = 64;
    return;
  }

  final files = await _collect(paths);
  if (files.isEmpty) {
    stderr.writeln('no JSON documents found in ${paths.join(', ')}');
    exitCode = 66;
    return;
  }

  const codemod = UiV8Codemod();
  final entries = <_MigratedFile>[];
  var hadError = false;
  for (final file in files) {
    final source = await File(file.path).readAsString();
    final result = codemod.migrate(
      source,
      document: file.path,
      screenId: screenId,
      title: title,
    );
    entries.add(_MigratedFile(file, source, result));
    if (!result.isOk) hadError = true;
  }

  // Fail a colliding batch BEFORE any write: with --out-dir two inputs can
  // still map to one target (explicit files sharing a basename).
  if (apply) {
    final targets = <String, List<String>>{};
    for (final entry in entries) {
      if (!entry.result.isOk || !entry.result.changed) continue;
      final target = _targetFor(entry.file, inPlace: inPlace, outDir: outDir);
      targets.putIfAbsent(target.path, () => <String>[]).add(entry.file.path);
    }
    final collisions = targets.entries.where((e) => e.value.length > 1);
    if (collisions.isNotEmpty) {
      for (final collision in collisions) {
        stderr.writeln(
          'target collision: ${collision.key} would be written by '
          '${collision.value.length} documents:',
        );
        for (final source in collision.value) {
          stderr.writeln('  $source');
        }
      }
      exitCode = 64;
      return;
    }
  }

  for (final entry in entries) {
    final result = entry.result;
    final file = entry.file.path;
    if (apply && result.isOk && result.changed) {
      final target = _targetFor(entry.file, inPlace: inPlace, outDir: outDir);
      if (inPlace) {
        // The backup is the documented rollback: write it atomically and
        // repair a partial one (crash, full disk) instead of trusting an
        // existsSync() guard that would keep corrupt bytes forever.
        final backup = File('$file.v7.bak');
        var needsBackup = true;
        if (backup.existsSync()) {
          try {
            needsBackup = await backup.readAsString() != entry.source;
          } on FileSystemException {
            needsBackup = true;
          }
        }
        if (needsBackup) await _writeAtomically(backup, entry.source);
      }
      final migrated = const JsonEncoder.withIndent(
        '  ',
      ).convert(result.migratedWire());
      await _writeAtomically(target, '$migrated\n');
      if (!asJson) stdout.writeln('WROTE   $file -> ${target.path}');
    } else if (!asJson) {
      final state = !result.isOk
          ? 'ERROR  '
          : result.changed
          ? (apply ? 'SKIP   ' : 'DRY-RUN')
          : 'NO-OP  ';
      final version = result.screen?.schemaVersion;
      stdout.writeln('$state $file${version == null ? '' : ' (v$version)'}');
    }
    if (!asJson) {
      if (result.error != null) stderr.writeln('  error: ${result.error}');
      for (final diagnostic in result.diagnostics) {
        stdout.writeln('  $diagnostic');
      }
    }
  }

  if (asJson) {
    stdout.writeln(
      const JsonEncoder.withIndent('  ').convert(<String, Object?>{
        'apply': apply,
        'documents': <Object?>[
          for (final entry in entries) entry.result.debugJson(),
        ],
      }),
    );
  } else {
    final manual = entries.where((e) => e.result.hasManualWork).length;
    stdout.writeln(
      '${apply ? 'Applied' : 'Dry run'}: ${entries.length} document(s), '
      '$manual with manual work'
      '${hadError ? ', at least one error' : ''}.',
    );
    if (!apply) {
      stdout.writeln('Re-run with --apply to write the migrated documents.');
    }
  }

  if (hadError) {
    exitCode = 1;
  } else if (strict && entries.any((e) => e.result.hasManualWork)) {
    exitCode = 2;
  }
}

String _value(List<String> arguments, int index, String option) {
  if (index >= arguments.length) {
    throw _UsageException('$option requires a value');
  }
  return arguments[index];
}

/// A bad command line: reported as exit code 64 by [main] instead of
/// terminating the process from deep inside argument parsing.
class _UsageException implements Exception {
  const _UsageException(this.message);

  final String message;
}

/// One input document: its path and the path it keeps relative to the
/// directory it was found under (its basename when it was named directly).
class _InputFile {
  const _InputFile(this.path, this.relativePath);

  final String path;
  final String relativePath;
}

class _MigratedFile {
  const _MigratedFile(this.file, this.source, this.result);

  final _InputFile file;
  final String source;
  final UiMigrationResult result;
}

Future<List<_InputFile>> _collect(List<String> paths) async {
  final byCanonicalPath = <String, _InputFile>{};
  for (final path in paths) {
    // One top-level path check is cheap and sync by repo lint; the actual
    // traversal below is the async, symlink-free one.
    final type = FileSystemEntity.typeSync(path);
    if (type == FileSystemEntityType.file) {
      byCanonicalPath.putIfAbsent(
        _canonicalPath(path),
        () => _InputFile(path, _basename(path)),
      );
    } else if (type == FileSystemEntityType.directory) {
      // Async and symlink-free: a link is reported as a Link and never
      // followed, so a symlink loop cannot hang or crash the traversal.
      final root = Directory(path).absolute;
      await for (final entity in root.list(
        recursive: true,
        followLinks: false,
      )) {
        if (entity is! File || !entity.path.endsWith('.json')) continue;
        byCanonicalPath.putIfAbsent(
          _canonicalPath(entity.path),
          () => _InputFile(entity.path, _relativeTo(root.path, entity.path)),
        );
      }
    } else {
      stderr.writeln('not found: $path');
    }
  }
  final files = byCanonicalPath.values.toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  return files;
}

String _basename(String path) => path.split(Platform.pathSeparator).last;

/// A canonical identity for [path]: absolute, with `.`/`..` collapsed and
/// symlinks resolved. `File.absolute.path` only prefixes the cwd, so the same
/// document reached through another spelling would otherwise be processed
/// twice.
String _canonicalPath(String path) {
  try {
    return File(path).resolveSymbolicLinksSync();
  } on FileSystemException {
    return File(path).absolute.path;
  }
}

String _relativeTo(String root, String path) {
  final prefix = root.endsWith(Platform.pathSeparator)
      ? root
      : '$root${Platform.pathSeparator}';
  return path.startsWith(prefix)
      ? path.substring(prefix.length)
      : _basename(path);
}

File _targetFor(_InputFile source, {required bool inPlace, String? outDir}) {
  if (inPlace) {
    // Write THROUGH a symlinked source: `rename` replaces the directory
    // entry itself, which would turn the link into a regular file and leave
    // the real document at its v7 bytes. Resolving keeps the link intact.
    if (FileSystemEntity.typeSync(source.path, followLinks: false) ==
        FileSystemEntityType.link) {
      return File(Link(source.path).resolveSymbolicLinksSync());
    }
    return File(source.path);
  }
  if (outDir != null) {
    return File('$outDir/${_migratedName(source.relativePath)}');
  }
  final directory = File(source.path).parent.path;
  return File('$directory/${_migratedName(_basename(source.path))}');
}

String _migratedName(String path) {
  final base = path.endsWith('.json')
      ? path.substring(0, path.length - '.json'.length)
      : path;
  return '$base.v8.json';
}

/// Writes [contents] through a unique sibling temp file and an atomic
/// rename, so an interrupted run (crash, disk full) leaves the previous
/// file untouched instead of truncating it.
Future<void> _writeAtomically(File target, String contents) async {
  await target.parent.create(recursive: true);
  final temp = File(
    '${target.path}.tmp-$pid-${DateTime.now().microsecondsSinceEpoch}',
  );
  try {
    await temp.writeAsString(contents, flush: true);
    _preserveMode(target, temp);
    await temp.rename(target.path);
  } on FileSystemException {
    if (temp.existsSync()) await temp.delete();
    rethrow;
  }
}

/// `rename` replaces the directory entry, so the target would inherit the
/// temp file's umask-default mode. Copy an existing target's permission bits
/// onto [temp] first; ownership stays with the process user, which the OS
/// keeps on the renamed entry.
void _preserveMode(File target, File temp) {
  if (Platform.isWindows || !target.existsSync()) return;
  final mode = target.statSync().mode & 0xfff;
  final chmod = Process.runSync('chmod', <String>[
    mode.toRadixString(8),
    temp.path,
  ]);
  if (chmod.exitCode != 0) {
    stderr.writeln('warning: could not preserve the mode of ${target.path}');
  }
}
