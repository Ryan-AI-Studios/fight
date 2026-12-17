// Timings help decide where to investigate. Correctness alone gates a merge.
import { appendFileSync, existsSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

export function suiteResults(log) {
  const rows = [...log.matchAll(/^Suite ([a-z0-9_]+) checks=(\d+) usec=(\d+)$/gm)]
    .map(([, name, count, usec]) => ({ name, checks: Number(count), ms: Number(usec) / 1000 }));
  const total = Number(log.match(/^Simulation checks: (\d+), failures: 0$/m)?.[1]);
  if (!rows.length || rows.some(row => !row.checks) || new Set(rows.map(r => r.name)).size !== rows.length ||
      rows.reduce((n, row) => n + row.checks, 0) !== total) {
    throw Error('Incomplete or duplicate simulation suite results');
  }
  return rows.sort((a, b) => b.ms - a.ms);
}

export function warnings(current, history) {
  const prior = history.filter(r => r.platform === current.platform && r.setup === current.setup).slice(-5);
  if (prior.length < 5) return [];
  const messages = [];
  function compare(label, time, times, minChange) {
    if (!times.every(Number.isFinite)) return;
    const median = times.sort((a, b) => a - b)[2];
    if (time > median * 1.5 && time - median >= minChange) {
      messages.push(label + ' rose from a five-run median of ' + median.toFixed(1) + ' ms to ' + time.toFixed(1) + ' ms');
    }
  }
  for (const [phase, time] of Object.entries(current.phases)) {
    if (phase !== 'Benchmark') compare(phase, time, prior.map(r => r.phases[phase]), 1000);
  }
  for (const row of current.suites) {
    compare(row.name, row.ms, prior.map(r => r.suites.find(s => s.name === row.name)?.ms), 100);
  }
  return messages;
}

export function summary(record, ref = '') {
  const rows = record.suites;
  const total = rows.reduce((sum, row) => sum + row.checks, 0);
  const periodic = /^refs\/pull\/[1-9]\d*0\/merge$/.test(ref);
  return [
    '### Verification on ' + record.platform,
    ...(periodic ? ['', '**Test maintenance due** — Review recent timings and overlapping scenarios per docs/development.md.'] : []),
    '', '| Phase | Wall time (ms) |', '|---|---:|',
    ...Object.entries(record.phases).map(([phase, ms]) => '| ' + phase + ' | ' + ms.toFixed(1) + ' |'),
    '', 'Slowest 5 of ' + rows.length + ' simulation suites (' + total + ' checks)',
    '', '| Suite | Checks | Body time (ms) |', '|---|---:|---:|',
    ...rows.slice(0, 5).map(row => '| ' + row.name + ' | ' + row.checks + ' | ' + row.ms.toFixed(2) + ' |'),
    '', 'Body times exclude startup and fixture loading. Full suite counts and times are in the job log.', ''
  ].join('\n');
}

export function report(folder, phases, log) {
  const suites = suiteResults(log);
  const record = { date: new Date().toISOString(), platform: process.platform + '-' + process.arch,
    setup: process.argv.includes('--setup'), phases, suites };
  const table = summary(record, process.env.GITHUB_REF);
  console.log(table);
  try {
    if (process.env.GITHUB_STEP_SUMMARY) {
      appendFileSync(process.env.GITHUB_STEP_SUMMARY, table);
    } else {
      const path = join(folder, 'test-history.json');
      const history = existsSync(path) ? JSON.parse(readFileSync(path, 'utf8')) : [];
      for (const message of warnings(record, history)) console.warn('Timing review:', message);
      writeFileSync(path, JSON.stringify([...history.slice(-19), record], null, 2) + '\n');
    }
  } catch (error) {
    console.warn('Could not record optional timing history:', error.message);
  }
}
