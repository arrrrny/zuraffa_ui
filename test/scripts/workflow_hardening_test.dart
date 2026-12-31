import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

/// Guards the fix for arrrrny/zuraffa_ui#173.
///
/// The workflows are this repo's security boundary: a comment-triggered job
/// that hands a secret to any commenter, an `eval` over grep output, or an
/// unpinned action is a live exposure. The package metadata is the same kind
/// of quiet regression (a stale upstream `documentation:` URL, a testing
/// package lagging the root version). Every acceptance item of #173 is pinned
/// here so a later edit cannot undo it.
const workflowsDir = '.github/workflows';

const allowedAssociations = <String>['OWNER', 'MEMBER', 'COLLABORATOR'];

Map<String, YamlMap> loadWorkflows() {
  final dir = Directory(workflowsDir);
  if (!dir.existsSync()) {
    throw StateError('$workflowsDir must exist');
  }
  final workflows = <String, YamlMap>{};
  for (final entity in dir.listSync()) {
    if (entity is! File) {
      continue;
    }
    final name = entity.uri.pathSegments.last;
    if (!name.endsWith('.yml') && !name.endsWith('.yaml')) {
      continue;
    }
    final doc = loadYaml(entity.readAsStringSync());
    if (doc is! YamlMap) {
      throw StateError('$name must parse as a YAML mapping');
    }
    workflows[name] = doc;
  }
  return workflows;
}

/// The workflow's `on:` section. The YAML 1.1 reading of the bare key `on`
/// is the boolean `true`; handle both so the test does not depend on which
/// schema the parser implements.
Object? onSection(YamlMap workflow) => workflow['on'] ?? workflow[true];

/// Every `uses:` value in a workflow, wherever it is nested. Parsing (over a
/// text regex) keeps commented-out examples out of the audit.
Iterable<String> collectUses(Object? node) sync* {
  if (node is YamlMap) {
    for (final entry in node.entries) {
      if (entry.key == 'uses' && entry.value is String) {
        yield entry.value as String;
      }
      yield* collectUses(entry.value);
    }
  } else if (node is YamlList) {
    for (final item in node) {
      yield* collectUses(item);
    }
  }
}

/// The job-level `if:` conditions of a workflow, joined.
String jobConditions(YamlMap workflow) {
  final jobs = workflow['jobs'] as YamlMap;
  return [
    for (final job in jobs.values.cast<YamlMap>())
      if (job['if'] is String) job['if'] as String,
  ].join('\n');
}

/// The event payload paths an `if:` reads `author_association` from.
Set<String> associationRefs(String condition) => RegExp(
  r'github\.event\.(\w+)\.author_association',
).allMatches(condition).map((match) => match[1]!).toSet();

void expectTrustedAssociations(String condition) {
  for (final association in allowedAssociations) {
    expect(
      condition,
      contains(association),
      reason: 'the gate must allow $association',
    );
  }
}

void main() {
  final workflows = loadWorkflows();

  group('claude jobs are gated to trusted author associations', () {
    test('claude.yml checks every trigger event', () {
      final condition = jobConditions(workflows['claude.yml']!);
      for (final event in <String>[
        'issue_comment',
        'pull_request_review_comment',
        'pull_request_review',
        'issues',
      ]) {
        expect(
          condition,
          contains("github.event_name == '$event'"),
          reason: 'the $event trigger must be handled',
        );
      }
      expect(
        associationRefs(condition),
        containsAll(<String>['comment', 'review', 'issue']),
      );
      expectTrustedAssociations(condition);
    });

    test('claude-code-review.yml checks the pull request author', () {
      final condition = jobConditions(workflows['claude-code-review.yml']!);
      expect(associationRefs(condition), contains('pull_request'));
      expectTrustedAssociations(condition);
    });

    test('claude-code-review.yml passes the PR number through env', () {
      final jobs = workflows['claude-code-review.yml']!['jobs'] as YamlMap;
      final steps = (jobs['claude-review'] as YamlMap)['steps'] as YamlList;
      final step = steps.cast<YamlMap>().firstWhere(
        (step) => (step['with'] as YamlMap?)?.containsKey('prompt') ?? false,
      );
      final prompt = '${(step['with'] as YamlMap)['prompt']}';
      final env = step['env'] as YamlMap?;
      expect(
        prompt,
        isNot(contains('github.event.pull_request.number')),
        reason: 'the PR number must not be interpolated straight into `with:`',
      );
      expect(
        '${env?['PR_NUMBER']}',
        contains('github.event.pull_request.number'),
      );
      expect(prompt, contains('env.PR_NUMBER'));
    });
  });

  group('check-imports.yaml', () {
    YamlMap job() =>
        (workflows['check-imports.yaml']!['jobs'] as YamlMap)['check-imports']
            as YamlMap;

    String checkScript() {
      final steps = job()['steps'] as YamlList;
      return steps
          .cast<YamlMap>()
          .map((step) => step['run'])
          .whereType<String>()
          .firstWhere(
            (run) => run.contains('EXCLUDED_FILES'),
          );
    }

    Future<ProcessResult> runScript(Directory sandbox) {
      final script = File('${sandbox.path}/check.sh')
        ..writeAsStringSync(checkScript());
      return Process.run(
        'bash',
        <String>['-e', script.path],
        workingDirectory: sandbox.path,
      );
    }

    void writeLib(Directory sandbox, String path, String contents) {
      File('${sandbox.path}/$path')
        ..createSync(recursive: true)
        ..writeAsStringSync(contents);
    }

    test('no longer evals grep output', () {
      final offending = File('$workflowsDir/check-imports.yaml')
          .readAsLinesSync()
          .where((line) => !line.trimLeft().startsWith('#'))
          .where((line) => RegExp(r'\beval\b').hasMatch(line))
          .toList();
      expect(offending, isEmpty);
    });

    test('flags a banned import and honors the certified exemptions', () async {
      final sandbox = await Directory.systemTemp.createTemp(
        'issue173_imports_',
      );
      addTearDown(() => sandbox.delete(recursive: true));
      // A certified exemption: material is allowed here.
      writeLib(
        sandbox,
        'lib/src/identified/components/zfa_dialog.dart',
        "import 'package:flutter/material.dart';\n",
      );
      // A comment is documentation, not an import.
      writeLib(
        sandbox,
        'lib/src/identified/components/zfa_button.dart',
        "// import 'package:flutter/material.dart';\n",
      );
      final clean = await runScript(sandbox);
      expect(
        clean.exitCode,
        0,
        reason: '${clean.stdout}${clean.stderr}',
      );

      writeLib(
        sandbox,
        'lib/src/identified/components/zfa_card.dart',
        "import 'package:flutter/cupertino.dart';\n",
      );
      final failing = await runScript(sandbox);
      expect(
        failing.exitCode,
        1,
        reason: 'a banned import outside the exemption list must fail',
      );
      expect('${failing.stdout}', contains('zfa_card.dart'));
      expect('${failing.stdout}', isNot(contains('zfa_dialog.dart')));
      expect('${failing.stdout}', isNot(contains('zfa_button.dart')));
    });
  });

  group('every workflow declares explicit permissions', () {
    for (final name in workflows.keys) {
      test(name, () {
        expect(
          workflows[name]!.containsKey('permissions'),
          isTrue,
          reason: '$name must declare a top-level `permissions:` block',
        );
      });
    }
  });

  group('every action is pinned to a full SHA', () {
    final shaPin = RegExp(r'^[^@\s]+@[0-9a-f]{40}$');
    for (final entry in workflows.entries) {
      test(entry.key, () {
        final refs = collectUses(
          entry.value,
        ).where((ref) => !ref.startsWith('./')).toList();
        for (final ref in refs) {
          expect(
            shaPin.hasMatch(ref),
            isTrue,
            reason: '$ref must be pinned to a 40-character commit SHA',
          );
        }
      });
    }
  });

  group('publish.yaml', () {
    test('tags use the unprefixed semver namespace', () {
      final on = onSection(workflows['publish.yaml']!);
      final push = on is YamlMap ? on['push'] as YamlMap? : null;
      final rawTags = push?['tags'];
      final tags = rawTags is YamlList
          ? rawTags.cast<String>()
          : const <String>[];
      expect(tags, isNotEmpty);
      for (final tag in tags) {
        expect(
          tag.startsWith('v'),
          isFalse,
          reason: '$tag collides with the inherited upstream v* tags',
        );
      }
    });
  });

  group('package metadata', () {
    final root = loadYaml(File('pubspec.yaml').readAsStringSync()) as YamlMap;

    test('.pubignore keeps planning files out of the archive', () {
      final patterns = File('.pubignore')
          .readAsLinesSync()
          .map((line) => line.trim())
          .where((line) => line.isNotEmpty && !line.startsWith('#'))
          .toSet();
      expect(
        patterns,
        containsAll(<String>['README_ISSUES.md', '*.xlsx', 'issues/']),
      );
    });

    test('no .pubignore rule hides a publishable workspace member', () {
      // `dart pub publish` in a workspace member reads the workspace-root
      // ignore file too, so a rule matching the member's directory hides the
      // member's whole archive ("The pubspec is hidden"). Guard the fix for
      // arrrrny/zuraffa_ui#211: no root rule may match a member that is meant
      // to be published (`publish_to: none` members are excluded on purpose).
      final members =
          (root['workspace'] as YamlList?)?.cast<String>() ?? const <String>[];
      final publishable = members.where((member) {
        final pubspec = File('$member/pubspec.yaml');
        if (!pubspec.existsSync()) return false;
        final memberRoot = loadYaml(pubspec.readAsStringSync());
        return memberRoot is YamlMap && memberRoot['publish_to'] != 'none';
      }).toList();
      expect(publishable, isNotEmpty);

      final scratch = Directory.systemTemp.createTempSync(
        'pubignore-workspace-members-',
      );
      try {
        // git is the reference implementation of the ignore format: evaluate
        // the rules through `git check-ignore` instead of a hand-rolled
        // matcher (`dart pub publish` reads `.pubignore` in place of
        // `.gitignore`).
        Process.runSync('git', [
          'init',
          '--quiet',
        ], workingDirectory: scratch.path);
        File(
          '${scratch.path}/.gitignore',
        ).writeAsStringSync(File('.pubignore').readAsStringSync());
        for (final member in publishable) {
          final check = Process.runSync('git', [
            '-c',
            'core.excludesFile=${Platform.isWindows ? 'NUL' : '/dev/null'}',
            'check-ignore',
            '--quiet',
            member,
          ], workingDirectory: scratch.path);
          expect(
            check.exitCode,
            // `git check-ignore --quiet` is 0 = ignored, 1 = not ignored,
            // 128 = error. Asserting only "not 0" would let an error pass as
            // a clean answer.
            equals(1),
            reason:
                'git check-ignore must report $member as not ignored: a '
                '.pubignore rule hiding a publishable workspace member '
                'breaks its `dart pub publish` (stderr: ${check.stderr})',
          );
        }
      } finally {
        scratch.deleteSync(recursive: true);
      }
    });

    test("the documentation URL is the fork's own, not upstream's", () {
      final documentation = '${root['documentation']}';
      expect(documentation, startsWith('https://'));
      expect(documentation, isNot(contains('mariuti.com')));
    });

    test('zuraffa_ui_testing tracks the root version', () {
      final testing =
          loadYaml(
                File(
                  'packages/zuraffa_ui_testing/pubspec.yaml',
                ).readAsStringSync(),
              )
              as YamlMap;
      expect(testing['version'], root['version']);
    });
  });

  // ---------------------------------------------------------------------------
  // #523 — CI gate drift: loc-ceiling coverage, ZURAFFA_CI_VERSION alignment,
  // and tracking the advisory gates' exit criteria. TDD: these were RED
  // against the pre-fix ci.yaml (root-only `find lib`, ^1.5.7, advisory
  // comments without exit criteria) and go GREEN with the fix.
  // ---------------------------------------------------------------------------

  YamlMap loadCiYaml() =>
      loadYaml(File('.github/workflows/ci.yaml').readAsStringSync()) as YamlMap;

  /// The `run:` script of the step named [stepName] in job [jobName].
  String jobStepRun(String jobName, String stepName) {
    final jobs = loadCiYaml()['jobs'] as YamlMap;
    final job = jobs[jobName] as YamlMap;
    final steps = job['steps'] as YamlList;
    for (final step in steps.cast<YamlMap>()) {
      if (step['name'] == stepName) return step['run'] as String;
    }
    throw StateError('step "$stepName" not found in job "$jobName"');
  }

  /// Raw text of one top-level job block in ci.yaml (for comment-aware checks).
  String jobRawText(String jobName) {
    final lines = File('.github/workflows/ci.yaml').readAsLinesSync();
    final start = lines.indexWhere((l) => l == '  $jobName:');
    if (start < 0) throw StateError('job "$jobName" not found');
    final buf = <String>[];
    for (var i = start; i < lines.length; i++) {
      if (i > start && RegExp(r'^  \w+:$').hasMatch(lines[i])) break;
      buf.add(lines[i]);
    }
    return buf.join('\n');
  }

  group('loc-ceiling job covers the monorepo packages (#523)', () {
    test('scans root lib and both package lib dirs', () {
      final run = jobStepRun(
        'loc-ceiling',
        'Fail on any hand-written lib file over 600 LOC',
      );
      expect(
        run,
        contains('find lib'),
        reason: 'root lib must stay in the scan',
      );
      expect(run, contains('packages/zuraffa_ast/lib'));
      expect(run, contains('packages/zuraffa_ui_testing/lib'));
    });

    test('explicitly handles the generated schema payload', () {
      final run = jobStepRun(
        'loc-ceiling',
        'Fail on any hand-written lib file over 600 LOC',
      );
      expect(
        run,
        contains('ui_screen_json_schema_payload.dart'),
        reason:
            'the generated schema payload must be explicitly '
            'excluded/handled, not silently counted',
      );
    });
  });

  group('ZURAFFA_CI_VERSION matches the package zuraffa_ci floor (#523)', () {
    test(
      'ci.yaml caret floor equals the pubspec zuraffa_ci pin (no drift)',
      () {
        final env = loadCiYaml()['env'] as YamlMap;
        final ciVersion = '${env['ZURAFFA_CI_VERSION']}';
        final root =
            loadYaml(File('pubspec.yaml').readAsStringSync()) as YamlMap;
        final devDeps = root['dev_dependencies'] as YamlMap;
        final pubspecVersion = '${devDeps['zuraffa_ci']}';
        expect(
          ciVersion,
          '^$pubspecVersion',
          reason:
              'ci.yaml ZURAFFA_CI_VERSION ($ciVersion) must carry the same '
              'floor as pubspec zuraffa_ci ($pubspecVersion) — a caret floor '
              'below the package pin is the drift #523 reports',
        );
      },
    );
  });

  group('advisory gates document their exit criteria (#523)', () {
    // proof & tdd stay advisory (continue-on-error: true) until their exit
    // criteria are met; the criteria must be tracked so the removal is a
    // decision, not drift. Forward-compatible: a job flipped to blocking once
    // its criteria are met is no longer advisory and the check is skipped.
    for (final jobName in ['proof', 'tdd']) {
      test('$jobName is advisory and documents its exit criteria', () {
        final raw = jobRawText(jobName);
        final advisory = raw.contains('continue-on-error: true');
        if (advisory) {
          expect(
            raw,
            contains('exit criteria'),
            reason:
                '$jobName is advisory (continue-on-error: true) but does not '
                'document the exit criteria that would let it go blocking',
          );
        }
      });
    }
  });
}
