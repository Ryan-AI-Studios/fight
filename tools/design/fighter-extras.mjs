import assert from 'node:assert/strict';

function checkEnhancements(glossary, fighter, lines, slots, names) {
  const upgrades = lines.filter(line => /^\| \d\d ·/.test(line));
  assert.equal(upgrades.length, 4, fighter + ' enhancements');
  names.forEach((name, index) => {
    const slot = index + 9;
    assert(upgrades[index].startsWith('| ' + String(slot).padStart(2, '0') + ' · ' + slots.get(slot) +
      ' | **' + name + '**'), fighter + ' enhancement ' + name);
    assert(glossary.includes('**' + name + '**:'), 'Missing enhancement ' + name);
  });
}
export function checkExtras(glossary, fighter, lines, slots, names) {
  const poses = ['Entrance', 'Idle', 'Victory', 'Defeat'];
  checkEnhancements(glossary, fighter, lines, slots, names);
  const taunts = lines.filter(line => /^\| (Up|Right|Down|Left) \|/.test(line));
  assert.deepEqual(taunts.map(line => line.split('|')[1].trim()), ['Up', 'Right', 'Down', 'Left']);
  assert.equal(new Set(taunts.map(line => line.split('|')[2].trim())).size, 4, fighter + ' taunts');
  for (const pose of poses) {
    assert(lines.some(line => line.startsWith('- **' + pose + '.**')), fighter + ' missing ' + pose);
  }
  console.log(fighter, slots.size, 'moves, 4 enhancements, 4 taunts,', poses.length, 'poses');
}
