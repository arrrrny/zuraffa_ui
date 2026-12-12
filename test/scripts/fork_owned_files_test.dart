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
const listPath = '.github/FORK_OWNED_FILES';

/// Parses the list with the exact semantics of the `Verify fork-owned file
/// markers` step in `.github/workflows/sync-upstream.yml`:
///
/// - a line is skipped only when it is empty or starts with `#` at column 0;
/// - the path is everything before the FIRST `::`, minus trailing whitespace
///   (leading whitespace is kept);
/// - the marker is everything after the LAST `::`, trimmed.
///
/// Keep this in step with that step: the test is only as strong as the parser
/// it mirrors.
({List<(String, String)> entries, List<String> malformed}) parseEntries(
  List<String> lines,
) {
  final entries = <(String, String)>[];
  final malformed = <String>[];
  for (final line in lines) {
    if (line.isEmpty || line.startsWith('#')) {
      continue;
    }
    final first = line.indexOf('::');
    final last = line.lastIndexOf('::');
    final path = (first < 0 ? line : line.substring(0, first)).trimRight();
    final marker = last < 0 ? line.trim() : line.substring(last + 2).trim();
    if (path.isEmpty || marker.isEmpty) {
      malformed.add(line);
    } else {
      entries.add((path, marker));
    }
  }
  return (entries: entries, malformed: malformed);
}

/// `grep -q -F` is line-oriented: the marker must appear inside a single line
/// of the file, not merely somewhere in its whole text.
bool fileContainsMarkerOnALine(String path, String marker) =>
    File(path).readAsLinesSync().any((line) => line.contains(marker));

void main() {
  group('FORK_OWNED_FILES guardrail', () {
    late List<(String, String)> entries;
    late List<String> malformed;

    setUpAll(() {
      final file = File(listPath);
      expect(
        file.existsSync(),
        isTrue,
        reason: '$listPath is the sync guardrail list; it must exist',
      );
      final parsed = parseEntries(file.readAsLinesSync());
      entries = parsed.entries;
      malformed = parsed.malformed;
    });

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
      // Same fixed-substring, line-oriented match as the workflow's
      // `grep -q -F`: a marker must never depend on punctuation a legitimate
      // edit (a `hide` clause, a trailing `;`) can move.
      final missing = [
        for (final (path, marker) in entries)
          if (File(path).existsSync() &&
              !fileContainsMarkerOnALine(path, marker))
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
