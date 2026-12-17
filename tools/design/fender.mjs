import assert from 'node:assert/strict';
import { checkExtras } from './fighter-extras.mjs';

export function checkFender({ read, inputs, glossary, moves }) {
  const fender = JSON.parse(read('data/fighters/fender.json'));
  const fenderProfile = read('docs/fighters/fender.md');
  const fenderLines = fenderProfile.split(/\r?\n/);
  const fenderRows = fenderLines.filter(line => /^\| \d\d \|/.test(line));
  const fenderSlots = new Map();
  fenderRows.forEach(line => {
    const [, number, input, name, damage, action, response] = line.split('|').map(value => value.trim());
    const slot = Number(number);
    assert.equal(input, inputs[slot - 1], name);
    if (slot === 9) {
      assert.equal(damage, 'Builds momentum');
    } else {
      const approved = fender.damage_percent[name];
      assert.equal(damage, (Array.isArray(approved) ? approved.join('–') : approved) + '%', name);
    }
    assert(name && !moves.has(name) && ![...fenderSlots.values()].includes(name), 'Empty or duplicate move ' + name);
    assert(!fenderSlots.has(slot) && action && response, line);
    if ((slot >= 8 && slot <= 12) || slot === 22) assert(glossary.includes('**' + name + '**:'), 'Missing Fender move ' + name);
    if (slot === 8) {
      assert.match(action, /meteor/i, name);
      assert(action.includes(fender.crash_landing_miss_ticks + ' frames'), name);
    }
    fenderSlots.set(slot, name);
  });
  assert.deepEqual([...fenderSlots.keys()], inputs.map((_, index) => index + 1));
  assert.equal(Object.keys(fender.damage_percent).length, 21, 'Fender approved damage entries');
  assert.equal(fender.grand_prix_passes, 3);
  assert.equal(fender.grand_prix_damage.length, fender.grand_prix_passes);
  assert.equal(fender.grand_prix_damage.reduce((sum, damage) => sum + damage, 0),
    fender.damage_percent['The Fender Grand Prix'], 'Grand Prix total damage');
  assert.deepEqual(fender.redline_knockback_slots.map(slot => fenderSlots.get(slot)),
    ['Blind Spot', 'Head-On Collision', 'Full Throttle', 'Hit and Run']);
  assert.deepEqual(fender.redline_knockback_bonus_percent, [0, 5, 10, 15]);
  checkExtras(glossary, 'Fender', fenderLines, fenderSlots, ['Turbocharged', 'Nitro Boost', 'First Class', 'Tokyo Drift']);
  return fenderSlots;
}
