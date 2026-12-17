// Invoked only after a confirmed zero Gemini balance, before sending any diff.
const FLAGS = ['-p', '--restricted', '--model', 'sonnet', '--tools', '', '--strict-mcp-config',
  '--no-session-persistence'];
const skip = reason => { throw Error(reason + ' Advisory review skipped.'); };

export function checkSubscription(status, usage) {
  if (!status.loggedIn || status.authMethod !== 'claude.ai' ||
      !['pro', 'max'].includes(status.subscriptionType) ||
      !/^You are currently using your subscription to power your Claude Code usage/m.test(usage)) {
    skip('Claude subscription usage is unconfirmed.');
  }
  const limits = [
    /^Current session: (\d+)% used\b/m,
    /^Current week \(all models\): (\d+)% used\b/m
  ];
  if (/^Current week \(Sonnet/im.test(usage)) {
    limits.push(/^Current week \(Sonnet[^)]*\): (\d+)% used\b/im);
  }
  for (const pattern of limits) {
    const used = Number(usage.match(pattern)?.[1]);
    if (!Number.isFinite(used) || used >= 95) skip('Claude included headroom is low or unknown.');
  }
}

export function reviewSonnet(prompt, invoke) {
  let status;
  try { status = JSON.parse(invoke(['auth', 'status', '--json'])); }
  catch { skip('Cannot verify Claude sign-in.'); }
  if (status?.authMethod !== 'claude.ai' || !status.loggedIn) skip('Claude subscription sign-in required.');
  checkSubscription(status, invoke([...FLAGS, '--', '/usage']));
  const raw = invoke([...FLAGS, '--output-format', 'json', '--', prompt]);
  let response;
  try { response = JSON.parse(raw); }
  catch { skip('Unrecognized Claude response.'); }
  const models = Object.keys(response?.modelUsage ?? {});
  if (response?.is_error !== false || response.subtype !== 'success' ||
      !models.some(model => /^claude-sonnet-/.test(model)) ||
      typeof response.result !== 'string' || !response.result.trim()) {
    skip('No verified Sonnet result.');
  }
  console.log('Reviewer: Claude Code ' + models.find(model => /^claude-sonnet-/.test(model)));
  return response.result.trim();
}
