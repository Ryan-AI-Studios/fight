import assert from 'node:assert/strict';

// References in the text may cross lists. Only the first cell owns an ID.
export function checkWork(read) {
  const folder = '.agents/skills/onboarding/';
  const onboarding = read(folder + 'SKILL.md');
  const owners = new Map();
  const references = new Set();
  const counts = {};
  for (const name of ['Planned', 'Active', 'Deferred', 'Archived']) {
    const file = 'references/' + name + '.md';
    assert(onboarding.includes('](' + file + ')'), 'Onboarding must link ' + file);
    const source = read(folder + file);
    assert.equal(source.split(/\r?\n/)[0], '# ' + name, file);
    const rows = source.split(/\r?\n/).filter(line => line.trim().startsWith('|'));
    assert.match(rows[0] ?? '', /^\| ID \| Outcome \| .+ \|$/, file + ' header');
    assert.equal(rows[1], '| --- | --- | --- |', file + ' table divider');
    counts[name] = rows.length - 2;
    for (const row of rows.slice(2)) {
      const cells = row.trim().split('|');
      assert.equal(cells.length, 5, file + ' needs three columns: ' + row);
      const [, id, outcome, details, end] = cells.map(s => s.trim());
      assert.match(id, /^[A-Z]+-\d{3,}$/, file + ' invalid work ID');
      assert(outcome && details && !end, file + ' incomplete row ' + id);
      assert(!owners.has(id), id + ' already appears in ' + owners.get(id));
      owners.set(id, name);
      for (const ref of (outcome + ' ' + details).matchAll(/\b[A-Z]+-\d{3,}\b/g)) references.add(ref[0]);
    }
  }
  for (const ref of references) assert(owners.has(ref), 'Missing work item ' + ref);
  const handoff = read(folder + 'references/current-state.md');
  const next = [...handoff.matchAll(/^\*\*Next action\.\*\* (.*)$/gm)];
  assert.equal(next.length, 1, 'Keep one next action in current-state.md');
  const id = next[0][1].match(/^([A-Z]+-\d{3,})\b\s+\S+/)?.[1];
  if (counts.Active + counts.Planned) {
    assert(['Active', 'Planned'].includes(owners.get(id)), 'Next action must start with an Active or Planned ID');
  } else {
    assert(next[0][1].startsWith('None.'), 'Explain why no task is ready');
  }
  assert(handoff.includes('(../../../../docs/development.md#release-obligations)'), 'Keep the release obligations link');
  return counts;
}
