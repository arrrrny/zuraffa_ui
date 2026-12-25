'use strict';

// Tests for `.github/scripts/sync_push.sh` — the push step of the daily
// upstream sync. The sync job can spend hours in the runner queue, and a
// commit merged to master in that window makes a plain `git push` a
// non-fast-forward: run 49964804303 failed exactly that way (issue #202).
// The script merges the new tip into the sync merge before pushing and
// retries a bounded number of times.
//
// Run with: node --test .github/scripts

const test = require('node:test');
const assert = require('node:assert');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const { execFileSync, spawnSync } = require('node:child_process');

const SCRIPT = path.join(__dirname, 'sync_push.sh');

function git(cwd, args) {
  return execFileSync('git', args, { cwd, encoding: 'utf8' }).trim();
}

function gitBare(bare, args) {
  return execFileSync('git', ['--git-dir', bare, ...args], { encoding: 'utf8' }).trim();
}

function write(cwd, file, contents) {
  const full = path.join(cwd, file);
  fs.mkdirSync(path.dirname(full), { recursive: true });
  fs.writeFileSync(full, contents);
}

function configure(dir) {
  git(dir, ['config', 'user.name', 'Test']);
  git(dir, ['config', 'user.email', 'test@example.com']);
  git(dir, ['config', 'commit.gpgsign', 'false']);
}

// Builds the sync job's world:
//   origin.git  the fork's master (a bare remote)
//   seed        a second checkout that advances origin/master behind the
//               sync job's back, like a PR merged while the job was queued
//   work        the sync job's clone: an upstream merge committed on master
function makeRepos(t, { upstreamEdits = {} } = {}) {
  const root = fs.mkdtempSync(path.join(os.tmpdir(), 'sync-push-'));
  t.after(() => fs.rmSync(root, { recursive: true, force: true }));

  const bare = path.join(root, 'origin.git');
  execFileSync('git', ['init', '-q', '--bare', '-b', 'master', bare]);

  const seed = path.join(root, 'seed');
  fs.mkdirSync(seed);
  git(seed, ['init', '-q', '-b', 'master']);
  configure(seed);
  write(seed, 'README.md', 'fork readme\n');
  git(seed, ['add', '-A']);
  git(seed, ['commit', '-q', '-m', 'base']);
  git(seed, ['remote', 'add', 'origin', bare]);
  git(seed, ['push', '-q', 'origin', 'master']);

  const work = path.join(root, 'work');
  execFileSync('git', ['clone', '-q', bare, work]);
  configure(work);

  git(work, ['checkout', '-q', '-b', 'upstream']);
  write(work, 'UPSTREAM.md', 'upstream work\n');
  for (const [file, contents] of Object.entries(upstreamEdits)) {
    write(work, file, contents);
  }
  git(work, ['add', '-A']);
  git(work, ['commit', '-q', '-m', 'upstream work']);
  git(work, ['checkout', '-q', 'master']);
  git(work, ['merge', '--no-ff', '--no-edit', '-q', 'upstream']);

  const syncMerge = git(work, ['rev-parse', 'HEAD']);
  return { root, bare, seed, work, syncMerge };
}

function advanceOrigin(seed, file, contents, message = 'concurrent merge') {
  write(seed, file, contents);
  git(seed, ['add', '-A']);
  git(seed, ['commit', '-q', '-m', message]);
  git(seed, ['push', '-q', 'origin', 'master']);
  return git(seed, ['rev-parse', 'HEAD']);
}

function runScript(work, env = {}) {
  const result = spawnSync('bash', [SCRIPT], {
    cwd: work,
    encoding: 'utf8',
    env: { ...process.env, PUSH_RETRY_SLEEP: '0', ...env },
  });
  return { status: result.status, stdout: result.stdout, stderr: result.stderr };
}

test('pushes the sync merge when master did not move', (t) => {
  const { bare, work, syncMerge } = makeRepos(t);

  const run = runScript(work);

  assert.strictEqual(run.status, 0, run.stderr);
  assert.strictEqual(gitBare(bare, ['rev-parse', 'master']), syncMerge);
});

test('merges a master that advanced while the job was queued, then pushes', (t) => {
  const { bare, seed, work, syncMerge } = makeRepos(t);
  const concurrent = advanceOrigin(seed, 'CONCURRENT.md', 'merged while queued\n');

  const run = runScript(work);

  assert.strictEqual(run.status, 0, run.stderr);
  // Both lines of work survive: the sync merge and the concurrent commit.
  assert.strictEqual(gitBare(bare, ['show', 'master:UPSTREAM.md']), 'upstream work');
  assert.strictEqual(gitBare(bare, ['show', 'master:CONCURRENT.md']), 'merged while queued');
  assert.strictEqual(
    spawnSync('git', ['--git-dir', bare, 'merge-base', '--is-ancestor', syncMerge, 'master']).status,
    0,
  );
  assert.strictEqual(
    spawnSync('git', ['--git-dir', bare, 'merge-base', '--is-ancestor', concurrent, 'master']).status,
    0,
  );
});

test('aborts without pushing when the advanced master conflicts with the sync merge', (t) => {
  const { bare, seed, work } = makeRepos(t, { upstreamEdits: { 'README.md': 'upstream readme\n' } });
  const concurrent = advanceOrigin(seed, 'README.md', 'concurrent readme\n');

  const run = runScript(work);

  assert.strictEqual(run.status, 3, 'a conflict is the dedicated exit code');
  assert.match(run.stderr, /conflicted|resolve manually/);
  // Nothing was pushed and the working tree is not left mid-merge.
  assert.strictEqual(gitBare(bare, ['rev-parse', 'master']), concurrent);
  assert.strictEqual(git(work, ['status', '--porcelain']), '');
  assert.strictEqual(fs.existsSync(path.join(work, '.git', 'MERGE_HEAD')), false);
});

test('records the conflicted files and the advanced tip for the workflow', (t) => {
  const { root, seed, work } = makeRepos(t, { upstreamEdits: { 'README.md': 'upstream readme\n' } });
  const concurrent = advanceOrigin(seed, 'README.md', 'concurrent readme\n');
  const output = path.join(root, 'github-output');

  const run = runScript(work, { GITHUB_OUTPUT: output });

  assert.strictEqual(run.status, 3);
  const recorded = fs.readFileSync(output, 'utf8');
  assert.match(recorded, /conflicts<</);
  assert.match(recorded, /README\.md/);
  assert.match(recorded, new RegExp(`target_tip=${concurrent}`));
});

test('regenerates and commits derived artefacts when the advanced tip was merged', (t) => {
  const { bare, seed, work } = makeRepos(t);
  advanceOrigin(seed, 'lib/engine.dart', 'new engine name\n');

  const run = runScript(work, {
    POST_MERGE_CMD: 'echo "derived from $(cat lib/engine.dart)" > derived.txt',
  });

  assert.strictEqual(run.status, 0, run.stderr);
  assert.strictEqual(
    gitBare(bare, ['show', 'master:derived.txt']),
    'derived from new engine name',
  );
});

test('does not run the post-merge hook when master did not move', (t) => {
  const { work } = makeRepos(t);

  const run = runScript(work, { POST_MERGE_CMD: 'touch hook-ran.txt' });

  assert.strictEqual(run.status, 0, run.stderr);
  assert.strictEqual(fs.existsSync(path.join(work, 'hook-ran.txt')), false);
});

test('aborts without pushing when the post-merge hook fails', (t) => {
  const { bare, seed, work } = makeRepos(t);
  const concurrent = advanceOrigin(seed, 'CONCURRENT.md', 'merged while queued\n');

  const run = runScript(work, { POST_MERGE_CMD: 'exit 7' });

  assert.notStrictEqual(run.status, 0);
  assert.match(run.stderr, /regenerating the derived artefacts/);
  assert.strictEqual(gitBare(bare, ['rev-parse', 'master']), concurrent);
});

test('announces a retry only when another attempt follows', (t) => {
  const { bare, work } = makeRepos(t);
  const hook = path.join(bare, 'hooks', 'pre-receive');
  fs.writeFileSync(hook, '#!/usr/bin/env bash\necho "simulated rejection" >&2\nexit 1\n');
  fs.chmodSync(hook, 0o755);

  const single = runScript(work, { PUSH_ATTEMPTS: '1' });
  assert.notStrictEqual(single.status, 0);
  assert.doesNotMatch(single.stderr, /retrying/);

  const retried = runScript(work, { PUSH_ATTEMPTS: '2' });
  assert.notStrictEqual(retried.status, 0);
  assert.match(retried.stderr, /retrying \(1\/2\)/);
  assert.doesNotMatch(retried.stderr, /retrying \(2\/2\)/);
});

test('retries a rejected push', (t) => {
  const { bare, work, syncMerge } = makeRepos(t);
  const attempts = path.join(bare, 'push-attempts');
  const hook = path.join(bare, 'hooks', 'pre-receive');
  fs.writeFileSync(
    hook,
    '#!/usr/bin/env bash\n' +
      `n=0; [ -f "${attempts}" ] && n=$(cat "${attempts}")\n` +
      `n=$((n + 1)); echo "$n" > "${attempts}"\n` +
      `if [ "$n" -eq 1 ]; then echo "simulated transient rejection" >&2; exit 1; fi\n` +
      'exit 0\n',
  );
  fs.chmodSync(hook, 0o755);

  const run = runScript(work);

  assert.strictEqual(run.status, 0, run.stderr);
  assert.strictEqual(fs.readFileSync(attempts, 'utf8').trim(), '2');
  assert.strictEqual(gitBare(bare, ['rev-parse', 'master']), syncMerge);
});
