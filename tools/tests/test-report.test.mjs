import { test } from 'node:test';
import assert from 'node:assert/strict';
import { suiteResults, summary, warnings } from '../test-report.mjs';

const log = [
  'Suite control checks=1 usec=300',
  'Suite rollback_8 checks=2 usec=5678',
  'Simulation checks: 3, failures: 0'
].join('\r\n');
const record = { platform: 'win32-x64', setup: false, phases: { Simulation: 800 }, suites: suiteResults(log) };

test('rank by duration, preserve counts and handle Windows log output', () => {
  assert.equal(record.suites[0].name, 'rollback_8');
  assert.match(summary(record), /rollback_8 \| 2 \| 5.68/);
  assert.match(summary(record), /2 simulation suites \(3 checks\)/);
  assert.match(summary(record, 'refs/pull/20/merge'), /maintenance due/);
  assert.doesNotMatch(summary(record, 'refs/pull/21/merge'), /maintenance due/);
  assert.doesNotMatch(summary(record, 'refs/heads/main'), /maintenance due/);
});

test('reject missing, empty, duplicate, failed or inconsistent suite evidence', () => {
  for (const bad of ['', log.replace('Suite control', 'Suite rollback_8'),
    log.replace('checks=1', 'checks=0').replace('checks: 3', 'checks: 2'),
    log.replace('failures: 0', 'failures: 1'), log.replace('checks: 3', 'checks: 9')]) {
    assert.throws(() => suiteResults(bad), /Incomplete/);
  }
});

test('compare five like runs, ignore jitter, setup differences and a single slow outlier', () => {
  const slow = { ...record, phases: { Simulation: 1900 }, suites: [{ name: 'control', ms: 123 }] };
  const history = Array(4).fill(record);
  assert.deepEqual(warnings(slow, [...history, { ...record, setup: true }, { ...record, platform: 'linux-x64' }]), []);
  assert.equal(warnings(slow, [...history, slow]).length, 2);
  assert.deepEqual(warnings({ ...record, phases: { Simulation: 1400 } }, [...history, record]), []);
});
