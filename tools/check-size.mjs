// Run: node tools/check-size.mjs. Node builtins only; counts physical source lines.
import { readdirSync, readFileSync } from 'node:fs';
import { resolve, relative, sep } from 'node:path';
import { fileURLToPath } from 'node:url';

export const WARNING_LINES = 300;
export const NEW_FILE_LIMIT = 350;
export const HARD_LIMIT = 450;

// Measured 2026-12-16 after the runner/fighter/check-design responsibility splits.
// These are temporary ceilings, never targets. Do not raise them or add exemptions.
// On reduction, lower the cap in the same change; remove it below 300 lines.
// Split by responsibility (state transitions, scoring, replay fixtures), with explicit
// interfaces. Moving arbitrary line ranges or minifying code does not reduce coupling.
export const LEGACY_CAPS = Object.freeze({
  'game/simulation/big_top.gd': Object.freeze({
    cap: 370,
    reason: 'Existing prop phases and target resolution need a dedicated simulation split.',
  }),
  'game/simulation/dj_claws.gd': Object.freeze({
    cap: 429,
    reason: 'Existing rhythm, concert and achievement rules need separate responsibilities.',
  }),
  'game/tests/lumi.gd': Object.freeze({
    cap: 398,
    reason: 'Existing move and rollback fixtures need domain suites sharing their setup.',
  }),
});

export function lineCount(source) {
  if (!source) return 0;
  // A final newline terminates the last line; it does not add a phantom line.
  return source.split(/\r\n|\n|\r/).length - (/[\r\n]$/.test(source) ? 1 : 0);
}

export function isSourcePath(path) {
  const parts = path.replaceAll('\\', '/').split('/');
  return ['game', 'tools'].includes(parts[0]) && !parts.includes('.godot')
    && /\.(gd|mjs)$/.test(parts.at(-1));
}

export function scanSources(root) {
  const files = new Map();
  function walk(directory) {
    for (const entry of readdirSync(directory, { withFileTypes: true })) {
      if (entry.name === '.godot') continue;
      const path = resolve(directory, entry.name);
      if (entry.isDirectory()) walk(path);
      else if (entry.isFile()) {
        const name = relative(root, path).split(sep).join('/');
        if (isSourcePath(name)) files.set(name, readFileSync(path, 'utf8'));
      }
      // Symlinks are deliberately not followed outside the source tree.
    }
  }
  for (const directory of ['game', 'tools']) walk(resolve(root, directory));
  return new Map([...files].sort(([a], [b]) => a.localeCompare(b)));
}

export function checkSizes(files, baseline = LEGACY_CAPS) {
  const warnings = [];
  const errors = [];
  let scanned = 0;
  for (const [path, source] of files) {
    if (!isSourcePath(path)) continue;
    scanned += 1;
    const count = lineCount(source);
    const legacy = baseline[path];
    if (count >= WARNING_LINES) {
      warnings.push(`${path}: ${count} lines; split responsibilities before further growth.`);
    }
    if (count > HARD_LIMIT) {
      errors.push(`${path}: ${count} lines exceeds the hard maximum of ${HARD_LIMIT}.`);
    }
    if (legacy) {
      if (count > legacy.cap) {
        errors.push(`${path}: ${count} lines grew beyond legacy cap ${legacy.cap}. ${legacy.reason}`);
      } else if (count < legacy.cap) {
        errors.push(`${path}: reduced to ${count} lines; ${count < WARNING_LINES
          ? 'remove its legacy cap' : `shrink its legacy cap from ${legacy.cap} to ${count}`} in this change.`);
      }
    } else if (count >= NEW_FILE_LIMIT) {
      errors.push(`${path}: ${count} lines; unbaselined files must stay below ${NEW_FILE_LIMIT}.`);
    }
  }
  for (const path of Object.keys(baseline)) {
    if (!files.has(path)) errors.push(`${path}: missing source; remove its obsolete legacy cap.`);
  }
  return { scanned, warnings, errors };
}

export function main(root = fileURLToPath(new URL('../', import.meta.url))) {
  try {
    const result = checkSizes(scanSources(root));
    for (const warning of result.warnings) console.warn(`WARN ${warning}`);
    for (const error of result.errors) console.error(`FAIL ${error}`);
    console.log(`Source size: ${result.scanned} files, ${result.warnings.length} warnings, ${result.errors.length} failures`);
    return result.errors.length ? 1 : 0;
  } catch (error) {
    console.error(`FAIL source size scan: ${error.message}`);
    return 1;
  }
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  process.exitCode = main();
}
