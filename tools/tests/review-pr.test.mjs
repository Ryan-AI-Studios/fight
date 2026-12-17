import assert from 'node:assert/strict';
import test from 'node:test';
import { REPO, SETTINGS, parseArgs, validateMetadata, checkPaths, reviewArgs, checkDiff, checkQuota, main } from '../review-pr.mjs';

test('advisory review skips exhausted or unrecognized Gemini limits', () => {
  const usage = 'Gemini Models\tWeekly Limit Remaining\t1%\tdate\r\nGemini Models\tFive Hour Limit Remaining\t100%\tdate';
  checkQuota(usage);
  assert.throws(() => checkQuota(usage.replace('1%', '0%')), /skipped/);
  assert.throws(() => checkQuota(usage.replace('100%', '0%')), /skipped/);
  assert.throws(() => checkQuota(usage.replace('1%', 'disabled')), /Cannot confirm/);
  assert.throws(() => checkQuota(''), /Cannot confirm/);
});

const repository = { nameWithOwner: REPO, isPrivate: false, url: `https://github.com/${REPO}` };
const pr = { url: `${repository.url}/pull/1`, headRefOid: 'a'.repeat(40), baseRefOid: 'b'.repeat(40),
  headRepository: { name: 'fight' }, headRepositoryOwner: { login: 'Ryan-AI-Studios' }, isCrossRepository: false };

test('accepts documented command and literal scopes', () => {
  assert.deepEqual(parseArgs(['1', '--dry-run', '--', 'game/simulation/springboard.gd']),
    { number: '1', dryRun: true, paths: ['game/simulation/springboard.gd'] });
  assert.equal(parseArgs(['1']).dryRun, false);
  for (const args of [['--help'], ['1', '--auto'], ['1', '--', '../.env'], ['1', '--', ':(glob)*'],
    ['1', '--', '-x'], ['1', '--', 'game/../.env']]) assert.throws(() => parseArgs(args));
});

test('rejects forks, private repositories, other owners and untrusted SHAs', () => {
  validateMetadata(repository, pr, '1');
  assert.throws(() => validateMetadata({ ...repository, isPrivate: true }, pr, '1'));
  assert.throws(() => validateMetadata({ ...repository, url: 'https://elsewhere' }, pr, '1'));
  for (const change of [{ isCrossRepository: true }, { headRepository: null },
    { headRepositoryOwner: { login: 'attacker' } }, { headRefOid: '--bad' }, { url: `${repository.url}/pull/2` }]) {
    assert.throws(() => validateMetadata(repository, { ...pr, ...change }, '1'));
  }
});

test('scopes reject hidden, credentials, binary and unsupported files', () => {
  checkPaths(['game/simulation/match.gd', 'data/fighters/ruckus.json', 'tools/review-pr.mjs', 'README.md']);
  for (const path of ['.env', 'tools/.env.json', 'data/credentials.json', 'docs/private.md', 'art/icon.png', '.github/workflows/verify.yml']) {
    assert.throws(() => checkPaths([path]));
  }
});

test('review invocation forbids tool use and dangerous autoapproval', () => {
  const args = reviewArgs('A small public diff');
  assert.equal(args[args.indexOf('--model') + 1], 'gemini-4-neon-medium');
  assert(!args.includes('--mode')); // Ignored by agy when slash commands are disabled.
  assert(args.includes('--disable-slash-commands'));
  assert(args.includes('--sandbox'));
  assert(!args.includes('--dangerously-skip-permissions'));
  assert.equal(SETTINGS.toolPermission, 'strict');
  assert.equal(SETTINGS.useG1Credits, false);
  assert.equal(SETTINGS.permissions.deny.length, 7);
  assert.throws(() => reviewArgs('x'.repeat(25000)), /Narrow scope/);
  assert.throws(() => reviewArgs('"'.repeat(15000)), /Narrow scope/);
});


test('dry run assembles only published-object diff and never invokes agy', () => {
  const calls = [];
  const log = console.log;
  console.log = () => {};
  try {
    main(['1', '--dry-run', '--', 'game/simulation/match.gd'], (bin, args, cwd) => {
      calls.push({ bin, args, cwd });
      if (bin === 'gh') return JSON.stringify(args[0] === 'repo' ? repository : pr);
      assert.equal(bin, 'git');
      if (args.includes('merge-base')) return 'c'.repeat(40) + '\n';
      if (args.includes('--name-only')) return 'game/simulation/match.gd\0';
      if (args.includes('diff')) return 'diff --git a/game/simulation/match.gd b/game/simulation/match.gd\n+safe example\n';
      return '';
    });
    assert(!calls.some(call => call.bin === 'agy'));
    const fetch = calls.find(call => call.args.includes('fetch'));
    assert(fetch.args.includes(`https://github.com/${REPO}.git`));
    assert(fetch.args.includes(pr.headRefOid));
    assert(fetch.args.includes(pr.baseRefOid));
    const diff = calls.find(call => call.args.includes('--unified=4'));
    assert(diff.args.includes('c'.repeat(40)));
    assert(diff.args.includes(pr.headRefOid));
    assert(diff.args.includes(':(literal)game/simulation/match.gd'));
    assert(diff.args.includes('--no-ext-diff'));
    assert(diff.args.includes('--no-textconv'));
  } finally { console.log = log; }
});


test('binary payloads and common credential signatures fail before model invocation', () => {
  checkDiff('+ordinary published code');
  for (const diff of ['Binary files a/a.png and b/a.png differ', 'GIT binary patch', 'abc\0def',
    '-----BEGIN PRIVATE KEY-----', 'ghp_' + 'x'.repeat(30)]) assert.throws(() => checkDiff(diff));
});
