import assert from 'node:assert/strict';

export function checkRoster(plan, glossary) {
  const cast = plan.split('### Meet the performers')[1].trim().split(/\r?\n\r?\n/)[0];
  const names = cast.split(/\r?\n/).slice(2).map(row => row.split('|')[1].trim());
  assert.equal(names.length, 17, 'Launch roster including Max');
  assert.equal(new Set(names).size, names.length, 'Duplicate performer');
  for (const name of names) {
    assert(glossary.includes('**' + name + '**:'), name + ' missing from glossary');
  }
  console.log(names.length, 'distinct launch fighters checked against glossary');

  for (const kind of ['friendships', 'rivalries']) {
    const table = plan.split('### Cast ' + kind)[1].trim().split(/\r?\n\r?\n/)[0];
    const pairs = new Set();
    const participants = new Set();
    for (const row of table.split(/\r?\n/).slice(2)) {
      const [a, b] = row.split('|').slice(1, 3).map(cell => cell.trim());
      assert(names.includes(a) && names.includes(b), 'Unknown performer in ' + row);
      assert.notEqual(a, b, 'Self-pair in ' + kind + ' for ' + a);
      const key = [a, b].sort().join(' | ');
      assert(!pairs.has(key), 'Duplicate pair in ' + kind + ' for ' + key);
      pairs.add(key);
      participants.add(a).add(b);
    }
    for (const name of names) assert(participants.has(name), name + ' missing from ' + kind);
    console.log(pairs.size, kind, 'cover all', participants.size, 'fighters');
  }
  return names;
}
