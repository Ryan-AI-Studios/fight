// Local inventory only. Never contact a service or print paths or credentials.
import { execFileSync } from 'node:child_process';
import { accessSync, constants } from 'node:fs';
import { delimiter, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = fileURLToPath(new URL('../', import.meta.url));
const windows = process.platform === 'win32';
const paths = (process.env.PATH ?? '').split(delimiter).filter(Boolean);
function executable(file) {
  try {
    accessSync(file, constants.X_OK);
    return true;
  } catch {
    return false;
  }
}
function onPath(command) {
  const extensions = windows ? ['.exe', '.cmd', '.bat', '.ps1'] : [''];
  return paths.some(dir => extensions.some(ext => executable(join(dir, command + ext))));
}
function git(...args) {
  try {
    return execFileSync('git', args, {
      cwd: root, encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'], timeout: 10000
    }).trim();
  } catch {
    return null;
  }
}

const status = git('status', '--porcelain');
const supported = process.arch === 'x64' && (windows || process.platform === 'linux');
const editor = join(root, '.local', 'godot', '4.8-stable',
  windows ? 'Godot_v4.8-stable_win64_console.exe' : 'Godot_v4.8-stable_linux.x86_64');
const commands = ['git', 'curl', windows ? 'tar' : 'unzip', 'gh', 'codex', 'opencode', 'agy',
  'claude', 'python', 'python3', 'blender', 'blender-launcher', 'ffmpeg', 'meshy', 'tripo', 'artcraft'];
const available = commands.filter(onPath);
const report = {
  platform: process.platform + '-' + process.arch,
  revision: git('rev-parse', 'HEAD'),
  checkout: status === null ? 'unknown' : status ? 'modified' : 'clean',
  node: process.version,
  node26: process.versions.node.split('.')[0] === '26',
  pinnedEditor: !supported ? 'unsupported platform' : executable(editor) ? 'present' : 'missing',
  available,
  missing: commands.filter(name => !available.includes(name))
};
if (process.argv.includes('--json')) {
  console.log(JSON.stringify(report, null, 2));
} else {
  console.log(report.platform, report.revision ?? 'unknown revision', report.checkout);
  console.log('Node', report.node, report.node26 ? '(project version)' : '(project targets Node 26)');
  console.log('Project Godot 4.8 executable:', report.pinnedEditor);
  console.log('Found on PATH:', available.join(', ') || 'none');
  console.log('Absent from PATH:', report.missing.join(', ') || 'none');
  console.log('No account, service, billing or hardware checks performed.');
}
