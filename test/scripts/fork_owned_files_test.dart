import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the fix for arrrrny/zuraffa_ui#145.
///
/// `.github/FORK_OWNED_FILES` is `<path> :: <survival marker>`, and the sync
/// workflow checks every marker with `grep -q -F` — a fixed substring. The
/// `lib/zfa.dart` marker used to end in `;`, so the legitimate
/// `export '…/zfa_engine_aliases.dart' hide ZfaBreakpoint;` added by #126 read
/// as "upstream dropped fork-owned code" and failed the daily sync. These
/// tests pin the list against the working tree so a marker that no longer
/// matches is caught here, not on the next upstream merge.
void main() {
  final entries = <(String, String)>[];
  final malformed = <String>[];

  for (final line in File('.github/FORK_OWNED_FILES').readAsLinesSync()) {
    final trimmed = line.trim();
    if (trimmed.isEmpty || trimmed.startsWith('#')) {
      continue;
    }
    final split = line.indexOf('::');
    final path = split > 0 ? line.substring(0, split).trim() : '';
    final marker = split > 0 ? line.substring(split + 2).trim() : '';
    if (path.isEmpty || marker.isEmpty) {
      malformed.add(line);
    } else {
      entries.add((path, marker));
    }
  }

  group('FORK_OWNED_FILES guardrail', () {
    test('every entry is a well-formed `path :: marker` line', () {
      expect(malformed, isEmpty, reason: 'expected `<path> :: <marker>`');
      expect(entries, isNotEmpty, reason: 'the list must not be empty');
    });

    test('every listed path exists', () {
      final missing = [
        for (final (path, _) in entries)
          if (!File(path).existsSync()) path,
      ];
      expect(
        missing,
        isEmpty,
        reason:
            'a fork-owned path is gone; restore it on a '
            '`sync/fork-marker-restoration` branch or retire it from '
            '.github/FORK_OWNED_FILES',
      );
    });

    test('every listed path still contains its survival marker', () {
      // `String.contains` is the same fixed-substring match as the workflow's
      // `grep -q -F`: a marker must never depend on punctuation a legitimate
      // edit (a `hide` clause, a trailing `;`) can move.
      final missing = [
        for (final (path, marker) in entries)
          if (File(path).existsSync() &&
              !File(path).readAsStringSync().contains(marker))
            '$path (missing marker: $marker)',
      ];
      expect(
        missing,
        isEmpty,
        reason:
            'the sync guardrail would fail and open a sync issue for these; '
            'update the marker when the fork-owned piece intentionally '
            'changes shape',
      );
    });
  });
}
