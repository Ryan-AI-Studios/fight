// Only the mock advisor tests in this checkout. Never recurse through arbitrary paths.
import { lstatSync, readdirSync, readFileSync, rmdirSync, unlinkSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const script = fileURLToPath(import.meta.url);
const local = resolve(dirname(script), '../.local');
const advice = join(local, 'advice');
const mocks = new Map([
  ['brief.md', 'Fixture'],
  ['fable.md', 'ok'], ['neon.md', 'ok'], ['deepseek.md', 'ok'],
  ['fable.json', '{"is_error":false,"result":"ok","modelUsage":{"claude-fable-test":{}}}'],
  ['opencode.jsonc', '{"permissions":[{"action":"*","resource":"*","effect":"deny"}],"policies":[{"action":"tool.use","resource":"*","effect":"deny"}]}']
]);

function inspect(path, cases, cutoff, plan) {
  const dir = lstatSync(path);
  if (!dir.isDirectory() || dir.mtimeMs > cutoff) return false;
  for (const name of readdirSync(path)) {
    const child = join(path, name);
    if (cases) {
      if (!/^[0-7]$/.test(name) || !inspect(child, false, cutoff, plan)) return false;
    } else {
      if (dirname(path) === advice && name !== 'opencode.jsonc') return false;
      const file = lstatSync(child);
      if (!file.isFile() || file.nlink !== 1 || file.size > 512 || file.mtimeMs > cutoff ||
          readFileSync(child, 'utf8').trim() !== mocks.get(name)) return false;
      plan.push([unlinkSync, child]);
    }
  }
  plan.push([rmdirSync, path]);
  return true;
}

export function cleanFixtures({ dryRun = false, cutoff = Infinity } = {}) {
  for (const dir of [local, advice]) {
    // lstat rejects symlinks and Windows junctions without traversing them.
    if (!lstatSync(dir, { throwIfNoEntry: false })?.isDirectory()) return 0;
  }
  let count = 0;
  for (const name of readdirSync(advice)) {
    if (!/^(fixture|routing)-[0-9a-f]{32}$/.test(name)) continue;
    const plan = [];
    if (!inspect(join(advice, name), name.startsWith('fixture-'), cutoff, plan)) continue;
    if (!dryRun) for (const [remove, path] of plan) remove(path);
    console.log(dryRun ? 'Would remove' : 'Removed', name);
    count++;
  }
  return count;
}

if (process.argv[1] && resolve(process.argv[1]) === script) {
  const args = process.argv.slice(2);
  if (args.some(arg => arg !== '--dry-run')) throw Error('Usage: node tools/clean-fixtures.mjs [--dry-run]');
  console.log('Matching test directories:', cleanFixtures({ dryRun: args.includes('--dry-run') }));
}
