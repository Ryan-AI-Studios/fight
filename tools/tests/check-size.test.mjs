import { test } from 'node:test';
import assert from 'node:assert/strict';
import { copyFileSync, mkdtempSync, mkdirSync, writeFileSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { resolve, dirname } from 'node:path';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { lineCount, isSourcePath, scanSources, checkSizes, LEGACY_CAPS } from '../check-size.mjs';

const source = count => 'pass\n'.repeat(count);
const check = (count, baseline = {}) => checkSizes(new Map([['game/example.gd', source(count)]]), baseline);
const legacy = cap => ({ 'game/example.gd': { cap, reason: 'Existing cohesive fixture awaiting a domain split.' } });

test('physical line counts handle empty files, endings, blank lines and CRLF', () => {
  for (const [text, expected] of [['', 0], ['x', 1], ['x\n', 1], ['\n', 1],
    ['x\n\n', 2], ['x\r\ny\r\n', 2], ['x\ry', 2]]) {
    assert.equal(lineCount(text), expected);
  }
});

test('warn at 300, reject new files at 350, enforce hard maximum above 450', () => {
  for (const count of [299, 300, 349, 350, 450, 451]) {
    const result = check(count);
    assert.equal(result.warnings.length, count >= 300 ? 1 : 0);
    assert.equal(result.errors.length, (count >= 350 ? 1 : 0) + (count > 450 ? 1 : 0));
  }
});

test('legacy files cannot grow and reductions require shrinking the cap', () => {
  assert.deepEqual(check(370, legacy(370)).errors, []);
  assert.match(check(371, legacy(370)).errors[0], /grew beyond legacy cap 370/);
  assert.match(check(369, legacy(370)).errors[0], /shrink its legacy cap from 370 to 369/);
  assert.match(check(299, legacy(370)).errors[0], /remove its legacy cap/);
  assert.deepEqual(check(369, legacy(369)).errors, []);
  assert.match(check(451, legacy(451)).errors[0], /hard maximum/);
  assert.match(checkSizes(new Map(), legacy(370)).errors[0], /obsolete legacy cap/);
});

test('only game/tools GDScript and mjs sources qualify, excluding .godot at any depth', () => {
  for (const path of ['game/a.gd', 'tools/tests/a.mjs', 'game\\nested\\a.gd']) assert.ok(isSourcePath(path));
  for (const path of ['docs/a.mjs', 'game/a.json', 'game/.godot/a.gd',
    'tools/nested/.godot/a.mjs', '.godot/game/a.gd']) assert.ok(!isSourcePath(path));
  assert.equal(checkSizes(new Map([['docs/a.mjs', source(900)]]), {}).scanned, 0);
});

test('scanner skips caches, main rejects stale caps, CLI resolves its checkout; fixtures are removed', () => {
  const directory = mkdtempSync(resolve(tmpdir(), 'fight-size-test-'));
  try {
    for (const name of ['game/nested', 'game/.godot', 'tools', 'docs']) mkdirSync(resolve(directory, name), { recursive: true });
    for (const name of ['game/nested/a.gd', 'game/.godot/cache.gd', 'tools/a.mjs', 'docs/a.mjs']) {
      writeFileSync(resolve(directory, name), source(10));
    }
    assert.deepEqual([...scanSources(directory).keys()], ['game/nested/a.gd', 'tools/a.mjs']);
    const result = spawnSync(process.execPath, ['--input-type=module', '-e',
      `import { main } from ${JSON.stringify(new URL('../check-size.mjs', import.meta.url).href)}; process.exitCode = main(process.argv[1]);`, directory], { encoding: 'utf8' });
    assert.equal(result.status, 1, result.stderr);
    assert.match(result.stderr, /obsolete legacy cap/);
    // Exercise checkout resolution against a tiny fixture instead of rescanning every game file.
    const module = resolve(directory, 'tools/check-size.mjs');
    copyFileSync(fileURLToPath(new URL('../check-size.mjs', import.meta.url)), module);
    for (const [path, { cap }] of Object.entries(LEGACY_CAPS)) {
      mkdirSync(dirname(resolve(directory, path)), { recursive: true });
      writeFileSync(resolve(directory, path), source(cap));
    }
    const cli = spawnSync(process.execPath, [module], { encoding: 'utf8', cwd: tmpdir() });
    assert.equal(cli.status, 0, cli.stderr);
    assert.match(cli.stdout, new RegExp('Source size: ' + (3 + Object.keys(LEGACY_CAPS).length) + ' files'));
  } finally {
    assert.equal(dirname(directory), resolve(tmpdir()));
    rmSync(directory, { recursive: true, force: true });
  }
});

test('all measured legacy entries retain a rationale and fit the hard ceiling', () => {
  assert.ok(Object.keys(LEGACY_CAPS).length <= 3);
  for (const entry of Object.values(LEGACY_CAPS)) {
    assert.ok(entry.cap >= 300 && entry.cap <= 450);
    assert.ok(entry.reason.length > 20);
  }
});
