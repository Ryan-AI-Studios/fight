import test from 'node:test';
import assert from 'node:assert/strict';
import { copyFileSync, existsSync, mkdirSync, mkdtempDisposableSync, symlinkSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';

test('cleanup only removes complete mock-only trees and skips recent work', async () => {
  using sandbox = mkdtempDisposableSync(join(tmpdir(), 'fight-cleanup-'));
  const root = sandbox.path;
  const script = join(root, 'tools', 'clean-fixtures.mjs');
  mkdirSync(join(root, 'tools'));
  copyFileSync(new URL('../clean-fixtures.mjs', import.meta.url), script);
  const { cleanFixtures } = await import(pathToFileURL(script));
  assert.equal(cleanFixtures(), 0);
  const advice = join(root, '.local', 'advice');
  function fixture(id, text) {
    const dir = join(advice, 'fixture-' + id.repeat(32));
    mkdirSync(join(dir, '0'), { recursive: true });
    writeFileSync(join(dir, '0', 'brief.md'), text);
    return dir;
  }
  const mock = fixture('a', 'Fixture\r\n');
  const real = fixture('b', 'Design decision');
  const mixed = fixture('c', 'Fixture');
  writeFileSync(join(mixed, 'notes.md'), 'preserve');
  const linked = fixture('d', 'Fixture');
  symlinkSync(mock, join(linked, '1'), 'junction');
  const routing = join(advice, 'routing-' + 'e'.repeat(32));
  mkdirSync(routing);
  const review = join(advice, 'pr-1.md');
  writeFileSync(review, 'keep');
  assert.equal(cleanFixtures({ cutoff: Date.now() - 86400000 }), 0);
  assert.equal(cleanFixtures({ dryRun: true }), 2);
  assert(existsSync(mock) && existsSync(routing));
  assert.equal(cleanFixtures(), 2);
  assert(!existsSync(mock) && !existsSync(routing));
  for (const path of [real, mixed, linked]) assert(existsSync(join(path, '0', 'brief.md')));
  assert(existsSync(review));
  assert.equal(cleanFixtures(), 0);
});
