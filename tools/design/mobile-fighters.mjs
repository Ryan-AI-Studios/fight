import assert from 'node:assert/strict';
import { checkExtras } from './fighter-extras.mjs';

export function checkMobileFighters({ read, inputs, glossary, moves, usedNames, plan }) {
  const zip = JSON.parse(read('data/fighters/zip.json'));
  const zipLines = read('docs/fighters/zip.md').split(/\r?\n/);
  const zipRows = zipLines.filter(line => /^\| \d\d \|/.test(line));
  const zipSlots = new Map();
  zipRows.forEach(line => {
    const [, number, input, name, damage, action, response] = line.split('|').map(value => value.trim());
    const slot = Number(number);
    assert.equal(input, inputs[slot - 1], name);
    if (slot === 12) {
      assert.equal(damage, 'Evasion');
    } else {
      const approved = zip.damage_percent[name];
      assert(approved !== undefined, 'Missing Zip damage for ' + name);
      assert.equal(damage, (Array.isArray(approved) ? approved.join('–') : approved) + '%', name);
    }
    assert(name && action && response && !zipSlots.has(slot), line);
    assert(!usedNames.has(name), 'Duplicate move ' + name);
    if (slot === 8) assert.match(action, /meteor/i, name);
    if (slot === 10) assert(action.includes(zip.express_reversal_ticks + ' frames'), name);
    if ((slot >= 9 && slot <= 12) || slot === 22) assert(glossary.includes('**' + name + '**:'), 'Missing Zip move ' + name);
    zipSlots.set(slot, name);
    usedNames.add(name);
  });
  assert.deepEqual([...zipSlots.keys()], inputs.map((_, index) => index + 1));
  assert.equal(Object.keys(zip.damage_percent).length, 21, 'Zip damage entries');
  assert.deepEqual([zip.bubble_wrap_hits, zip.bubble_wrap_damage_per_hit], [3, 2]);
  assert.equal(zip.bubble_wrap_hits * zip.bubble_wrap_damage_per_hit, zip.damage_percent['Bubble Wrap']);
  assert.deepEqual(zip.relative_to_ruckus_percent, {
    weight: 78, run_speed: 140, acceleration: 175, air_steering: 145, jump_height: 105
  });
  assert.equal(zipSlots.get(22), 'Same-Day Delivery');
  assert.equal(zipSlots.get(11), 'Next-Day Air');
  assert.equal(moves.get('Return to Sender')?.fighter, 'boingo');
  assert(plan.includes('| Return to Sender | Eliminate someone with a reflected projectile. |'));
  checkExtras(glossary, 'Zip', zipLines, zipSlots, ['Registered Mail', 'Fast Track', 'Overnight Guarantee', 'Change of Address']);
  assert(zipLines.some(line => line.includes('**Fast Track**') && line.includes(zip.enhancements.express_reversal_ticks + ' frames')));

  const slush = JSON.parse(read('data/fighters/slush.json'));
  const slushLines = read('docs/fighters/slush.md').split(/\r?\n/);
  const slushRows = slushLines.filter(line => /^\| \d\d \|/.test(line));
  const slushSlots = new Map();
  slushRows.forEach(line => {
    const [, number, input, name, damage, action, response] = line.split('|').map(value => value.trim());
    const slot = Number(number);
    assert.equal(input, inputs[slot - 1], name);
    const approved = slush.damage_percent[name];
    assert(approved !== undefined, 'Missing Slush damage for ' + name);
    assert.equal(damage, (Array.isArray(approved) ? approved.join('–') : approved) + '%', name);
    assert(name && action && response && !usedNames.has(name) && !slushSlots.has(slot), line);
    if (slot === 8) assert.match(action, /meteor/i, name);
    if ((slot >= 9 && slot <= 12) || slot === 22) assert(glossary.includes('**' + name + '**:'), 'Missing Slush move ' + name);
    slushSlots.set(slot, name);
    usedNames.add(name);
  });
  assert.deepEqual([...slushSlots.keys()], inputs.map((_, index) => index + 1));
  assert.equal(Object.keys(slush.damage_percent).length, 22, 'Slush damage entries');
  assert.deepEqual(slush.relative_to_ruckus_percent, {
    weight: 95, run_speed: 125, skating_speed: 155, acceleration: 110, air_steering: 85, jump_height: 95
  });
  assert.deepEqual([slush.sprinkle_hits, slush.sprinkle_damage], [3, 2]);
  assert.equal(slush.sprinkle_hits * slush.sprinkle_damage, slush.damage_percent['Rainbow Sprinkles']);
  assert.equal(slush.scoop_waves * slush.wave_damage + slush.avalanche_damage,
    slush.damage_percent['The Great Brain Freeze'], 'Slush ultimate total');
  assert.equal(slushSlots.get(9), 'Brain Freeze');
  assert.equal(slushSlots.get(12), 'Ice Rink');
  assert.equal(slushSlots.get(22), 'The Great Brain Freeze');
  checkExtras(glossary, 'Slush', slushLines, slushSlots, ['Polar Vortex', 'Double Dip', 'Big Gulp', 'Winter Wonderland']);

  const dustyLines = read('docs/fighters/dusty.md').split(/\r?\n/);
  const dustyRows = dustyLines.filter(line => /^\| \d\d \|/.test(line));
  const dusty = JSON.parse(read('data/fighters/dusty.json'));
  const dustySlots = new Map();
  dustyRows.forEach(line => {
    const [, number, input, name, damage, action, response] = line.split('|').map(value => value.trim());
    const slot = Number(number);
    assert.equal(input, inputs[slot - 1], name);
    const approved = dusty.damage_percent[name];
    assert(approved !== undefined, 'Missing Dusty damage for ' + name);
    assert.equal(damage, (Array.isArray(approved) ? approved.join(slot === 21 ? ' or ' : '–') : approved) + '%', name);
    assert(name && action && response && !usedNames.has(name) && !dustySlots.has(slot), line);
    if ((slot >= 8 && slot <= 12) || slot === 22) assert(glossary.includes('**' + name + '**:'), 'Missing Dusty move ' + name);
    if (slot === 8 || slot === 10) assert.match(action, /meteor/i, name);
    if (slot === 10) assert(action.includes(dusty.vault_miss_ticks + ' frames'), name);
    dustySlots.set(slot, name);
    usedNames.add(name);
  });
  assert.deepEqual([...dustySlots.keys()], inputs.map((_, index) => index + 1));
  assert.equal(Object.keys(dusty.damage_percent).length, 22);
  assert.deepEqual(dusty.relative_to_ruckus_percent, {
    weight: 82, run_speed: 135, acceleration: 160, air_steering: 110, jump_height: 95
  });
  for (const [move, hits] of Object.entries(dusty.hit_damage)) {
    assert.equal(hits.reduce((sum, damage) => sum + damage, 0), dusty.damage_percent[move], move);
  }
  assert.equal(dusty.hit_damage['Spur of the Moment'].length, dusty.spur_kicks);
  assert.equal(dusty.ultimate.facades * dusty.ultimate.facade_damage + dusty.ultimate.shockwave_damage,
    dusty.damage_percent[dustySlots.get(22)], 'Dusty ultimate total');
  assert.equal(dustySlots.get(7), 'Spur of the Moment');
  assert.equal(dusty.spur_kicks, 3);
  assert.equal(dustySlots.get(10), 'Stunt Double');
  assert.equal(dustySlots.get(22), 'The Greatest Stunt Never Credited');
  checkExtras(glossary, 'Dusty', dustyLines, dustySlots, ['Prairie Cyclone', 'Double Feature', 'Sky High', 'Third Time Lucky']);
}
