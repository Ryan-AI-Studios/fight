// Shared entry point for cloud workers, CI and Windows. No npm packages.
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { chmodSync, existsSync, mkdirSync, readFileSync, renameSync } from 'node:fs';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { report } from './test-report.mjs';
import { cleanFixtures } from './clean-fixtures.mjs';

const root = fileURLToPath(new URL('../', import.meta.url));
const run = (bin, args, options = {}) =>
  execFileSync(bin, args, {cwd: root, stdio: 'inherit', timeout: 180000, ...options});
const phases = {};
let start = performance.now();
function finish(phase) {
  const now = performance.now();
  phases[phase] = now - start;
  start = now;
}
run(process.execPath, ['tools/check-design.mjs']);
finish('Design');
run(process.execPath, ['tools/check-size.mjs']);
finish('Source size');
run(process.execPath, ['--test', 'tools/tests/*.test.mjs']);
finish('Tool tests');

const targets = {
  'win32-x64': ['win64.exe', 'a7e86c1dcbf8a1846f5f26c3d35a2bdd222459b5fc74c52f13f4422941e38001'],
  'linux-x64': ['linux.x86_64', 'df6cc1aa1dab73ae61bfe9607a4cbcd8e9d8312f1c2792bc7234c2c3bb3b8893']
};
const target = targets[process.platform + '-' + process.arch];
if (!target) throw Error('Pinned editors available for Windows and Linux x64. Use node tools/check-design.mjs for portable design checks.');
const [suffix, digest] = target;
const version = '4.8-stable';
const folder = join(root, '.local', 'godot', version);
const name = 'Godot_v' + version + '_' + suffix;
const archive = join(folder, name + '.zip');
const win = process.platform === 'win32';
const godot = join(folder, win ? name.replace('.exe', '_console.exe') : name);
const hash = file => createHash('sha256').update(readFileSync(file)).digest('hex');

if (process.argv.includes('--setup')) {
  mkdirSync(folder, {recursive: true});
  if (!existsSync(archive) || hash(archive) !== digest) {
    const url = 'https://github.com/godotengine/godot-builds/releases/download/' + version + '/' + name + '.zip';
    run(win ? 'curl.exe' : 'curl', ['-fsSL', '--proto', '=https', '--retry', '2', '-o', archive + '.part', url]);
    if (hash(archive + '.part') !== digest) throw Error('Godot download checksum mismatch');
    renameSync(archive + '.part', archive);
  }
  // Existing and freshly downloaded archives were each verified above.
  if (win) run('tar.exe', ['-xf', archive, '-C', folder]);
  else {
    run('unzip', ['-qo', archive, '-d', folder]);
    chmodSync(godot, 0o755);
  }
}
if (!existsSync(godot)) throw Error('Run node tools/verify.mjs --setup first.');
const installed = run(godot, ['--version'], {stdio: 'pipe', encoding: 'utf8'}).trim();
if (!/^4\.8\.stable\.official\./.test(installed)) throw Error('Unexpected engine: ' + installed);
console.log('Godot', installed);
finish('Engine setup and version');
const testLog = join(folder, 'tests.log');
run(godot, ['--headless', '--path', 'game', '--log-file', testLog, '--script', 'res://tests/run.gd'], {timeout: 30000});
// Godot may leave a failing test function early and still exit successfully.
const log = readFileSync(testLog, 'utf8');
if (/^(?:SCRIPT )?ERROR:/m.test(log) || !/^Simulation checks: [1-9]\d*, failures: 0$/m.test(log)) {
  throw Error('Headless tests did not finish cleanly. Check ' + testLog);
}
finish('Simulation');
function runScene(script, success) {
  const path = join(folder, script + '.log');
  run(godot, ['--headless', '--path', 'game', '--log-file', path, '--script', 'res://tests/' + script + '.gd'], {timeout: 60000});
  const output = readFileSync(path, 'utf8');
  if (/^(?:SCRIPT )?ERROR:/m.test(output) || !output.includes(success)) throw Error('Inspect ' + path);
}
runScene('scene_smoke', 'Playable scene checks: PASS');
finish('Playable scene');
if (process.argv.includes('--benchmark')) {
  runScene('benchmark', 'Clean fingerprints + confirmed events matched');
  finish('Benchmark');
}
report(join(root, '.local'), phases, log);
if (!process.env.CI) {
  try { cleanFixtures({ cutoff: Date.now() - 86_400_000 }); }
  catch (error) { console.warn('Local fixture cleanup skipped:', error.message); }
}
