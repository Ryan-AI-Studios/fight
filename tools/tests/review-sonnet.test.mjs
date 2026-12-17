import assert from 'node:assert/strict';
import test from 'node:test';
import { reviewArgs, reviewWithFallback } from '../review-pr.mjs';
import { checkSubscription } from '../review-sonnet.mjs';

const prompt = 'Review only a published fixture.';
const args = reviewArgs(prompt);
const usage = 'Gemini Models\tWeekly Limit Remaining\t0%\nGemini Models\tFive Hour Limit Remaining\t99%';
const account = { loggedIn: true, authMethod: 'claude.ai', subscriptionType: 'max' };
const limits = [
  'You are currently using your subscription to power your Claude Code usage',
  'Current session: 10% used · resets later',
  'Current week (all models): 45% used',
  'Current week (Fable): 100% used'
].join('\r\n');
const ok = { is_error: false, subtype: 'success', modelUsage: { 'claude-sonnet-fixture': {} }, result: 'No findings.' };

test('confirmed empty Gemini balance selects tool-free subscription Sonnet once', () => {
  const calls = [];
  const replies = [usage, JSON.stringify(account), limits, JSON.stringify(ok)];
  const result = reviewWithFallback(prompt, args, (bin, flags) => {
    calls.push([bin, flags]);
    return replies.shift();
  });
  assert.equal(result, ok.result);
  assert.deepEqual(calls.map(call => call[0]), ['agy', 'claude', 'claude', 'claude']);
  assert.deepEqual(calls[0][1], ['usage']);
  assert.deepEqual(calls[1][1], ['auth', 'status', '--json']);
  assert.equal(calls[2][1].at(-1), '/usage');
  const flags = calls[3][1];
  assert.equal(flags[flags.indexOf('--tools') + 1], '');
  assert.equal(flags[flags.indexOf('--model') + 1], 'sonnet');
  for (const flag of ['--restricted', '--strict-mcp-config', '--no-session-persistence']) assert(flags.includes(flag));
  assert.equal(flags.at(-1), prompt);
  assert.equal(calls.filter(([, options]) => options.includes(prompt)).length, 1);
});

test('unknown or low included capacity blocks the Sonnet prompt', () => {
  checkSubscription(account, limits);
  for (const text of ['', limits.replace('10%', '95%'), limits.replace('45%', '100%'),
    limits.replace('Fable', 'Sonnet'), limits.replace('subscription', 'API key')]) {
    assert.throws(() => checkSubscription(account, text), /skipped/);
  }
  for (const status of [{ ...account, authMethod: 'api_key' }, { ...account, loggedIn: false }, {}]) {
    assert.throws(() => checkSubscription(status, limits), /skipped/);
  }
});

test('unrecognized Gemini usage and failed live calls do not re-route a prompt', () => {
  for (const report of ['', usage.replace('0%', '30%')]) {
    const calls = [];
    assert.throws(() => reviewWithFallback(prompt, args, (bin, flags) => {
      calls.push(bin);
      if (flags[0] === 'usage') return report;
      throw Error('transport failed');
    }), /Cannot confirm|transport failed/);
    assert(!calls.includes('claude'));
  }
});

test('wrong model, error and empty Sonnet responses are never counted as reviews', () => {
  for (const reply of [{ ...ok, modelUsage: {} }, { ...ok, is_error: true }, { ...ok, result: '' }]) {
    const replies = [usage, JSON.stringify(account), limits, JSON.stringify(reply)];
    assert.throws(() => reviewWithFallback(prompt, args, () => replies.shift()), /No verified/);
  }
});
