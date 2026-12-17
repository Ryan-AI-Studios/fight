// Read-only. Check the exact remote revision against the task's local inputs.
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const cwd = fileURLToPath(new URL('../', import.meta.url));
const git = (...args) => execFileSync('git', args, { cwd, encoding: 'utf8' }).trim();
const [branch, ...paths] = process.argv.slice(2);
if (!branch || !paths.length) {
  console.error('Usage: node tools/check-handoff.mjs <origin-branch> <input-path> [...]');
  process.exit(2);
}
try {
  git('check-ref-format', '--branch', branch);
  const ref = 'refs/heads/' + branch;
  const result = git('ls-remote', '--heads', 'origin', ref);
  const sha = result.split('\t')[0];
  if (!/^[a-f0-9]{40,64}$/.test(sha)) throw new Error('No matching origin branch.');
  git('cat-file', '-e', sha + '^{commit}');
  console.log('Remote base', ref, sha);
  const files = new Set();
  for (const path of paths) {
    const matched = git('--literal-pathspecs', 'ls-tree', '-r', '--name-only', sha, '--', path);
    if (!matched) files.add(path);
  }
  for (const command of [
    ['diff', '--no-renames', '--name-only', sha],
    ['ls-files', '--others', '--exclude-standard']
  ]) {
    const output = git('--literal-pathspecs', ...command, '--', ...paths);
    if (output) for (const file of output.split('\n')) files.add(file);
  }
  if (files.size) {
    console.error('Missing or different inputs on the remote branch');
    for (const file of files) console.error('  ' + file);
    process.exitCode = 1;
  } else {
    console.log('Selected inputs match. Confirm this SHA in the remote worker before starting.');
  }
} catch (error) {
  console.error('Cannot verify the branch. Check access and whether the commit is available locally.');
  console.error(error.message);
  process.exitCode = 2;
}
