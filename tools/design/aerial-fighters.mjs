import assert from 'node:assert/strict';
import { checkExtras } from './fighter-extras.mjs';

export function checkAerialFighters({ read, inputs, glossary, usedNames, names }) {
  const swoop = JSON.parse(read('data/fighters/swoop.json'));
  const flight = read('docs/fighters/swoop.md');
  assert.equal(swoop.air_jumps, swoop.flap_height_percent.length);
  assert.deepEqual(swoop.flap_height_percent, [80, 60, 40]);
  assert.deepEqual(swoop.flap_height_percent, [...flight.matchAll(/^\| (?:First|Second|Third) \| (\d+)% \|/gm)]
    .map(match => Number(match[1])), 'Swoop jump heights');
  assert(glossary.includes('**Catch the Wind**:') && glossary.includes('**Bank**:'));
  assert(flight.includes(swoop.glide.ticks + ' ticks spent gliding'));
  const swoopRows = flight.split(/\r?\n/).filter(line => /^\| \d\d \|/.test(line));
  const swoopSlots = new Map();
  assert.equal(swoopRows.length, inputs.length);
  assert.equal(swoop.pecks_before_slap, 2);
  assert.equal(swoop.embedded_ticks, 30);
  assert(flight.includes('sticks for ' + swoop.embedded_ticks + ' frames'));
  swoopRows.forEach((line, index) => {
    const [, number, input, name, damage, action, response] = line.split('|').map(value => value.trim());
    const approved = swoop.damage_percent[name];
    assert(approved !== undefined, 'Missing Swoop damage for ' + name);
    assert.equal(damage, (Array.isArray(approved) ? approved.join('–') : approved) + '%', name);
    const slot = index + 1;
    assert.equal(Number(number), slot);
    assert.equal(input, inputs[slot - 1], name);
    assert(name && action && response && !usedNames.has(name), line);
    if (slot === 6) assert.match(action, /tip.*knockback/i);
    if (slot === 8) assert.match(action, /meteor/i);
    if ((slot >= 9 && slot <= 12) || slot === 22) assert(glossary.includes('**' + name + '**:'), 'Missing Swoop move ' + name);
    swoopSlots.set(slot, name);
    usedNames.add(name);
  });
  assert.equal(swoop.ultimate_hoops, 3);
  assert.equal(Object.keys(swoop.damage_percent).length, 22);
  assert.deepEqual(swoop.relative_to_ruckus_percent, {
    weight: 72, run_speed: 85, acceleration: 90, air_steering: 150, jump_height: 110
  });
  assert.deepEqual(swoop.hit_damage['Pecking Order'], [1, 1, 4]);
  assert.deepEqual(swoop.hit_damage.Pinwheel, [2, 2, 2, 2]);
  for (const [name, hits] of Object.entries(swoop.hit_damage)) {
    assert.equal(hits.reduce((total, hit) => total + hit, 0), swoop.damage_percent[name], name);
  }
  assert(swoop.ultimate.trail_ticks <= swoop.ultimate.interval_ticks);
  assert(swoop.ultimate.trail_ticks <= swoop.playtest.spiral_delay_ticks);
  assert.equal(swoop.ultimate_hoops * swoop.ultimate.trail_damage + swoop.ultimate.spiral_damage,
    swoop.damage_percent['The Perfect Ten'], 'Swoop ultimate total');
  assert.equal(swoopSlots.get(22), 'The Perfect Ten');
  checkExtras(glossary, 'Swoop', flight.split(/\r?\n/), swoopSlots,
    ['Standing Gust', 'Double Corkscrew', 'Second Wind', 'Emergency Stop']);
  assert(flight.includes('| Left | Mockingbird |') && glossary.includes('**Mockingbird**:'));
  const impressions = flight.split('### Mockingbird impressions')[1].split('### Cast interactions')[0]
    .split(/\r?\n/).filter(line => /^\| [A-Z]/.test(line)).slice(1)
    .map(line => line.split('|').slice(1, 3).map(cell => cell.trim()));
  assert.deepEqual(impressions.map(([name]) => name).sort(), [...names].sort(), 'Mockingbird launch roster');
  assert(impressions.every(([, pose]) => pose), 'Missing Mockingbird pose');
  assert.equal(new Set(impressions.map(([, pose]) => pose)).size, names.length, 'Duplicate Mockingbird pose');
  console.log('Mockingbird', impressions.length, 'distinct draft impressions');

  const lumi = JSON.parse(read('data/fighters/lumi.json'));
  const moth = read('docs/fighters/lumi.md');
  assert.equal(lumi.air_jumps, 3);
  assert.equal(lumi.hover_horizontal_percent, 50);
  assert(moth.includes(lumi.air_jump_height_percent + '% of her own ground jump height'));
  assert(moth.includes(lumi.hover_ticks + ' ticks at 60 ticks per second'));
  assert(glossary.includes('**Night Light**:') && glossary.includes('**Butterfly Landing Warning**:'));
  assert.equal(lumi.nervous_flutter_slaps, 2);
  assert.equal(lumi.falling_star_miss_ticks, 30);
  assert(glossary.includes('**Hover Only**:'));
  const lumiRows = moth.split(/\r?\n/).filter(line => /^\| \d\d \|/.test(line));
  const lumiSlots = new Map();
  assert.equal(lumiRows.length, inputs.length);
  assert.equal(lumi.lantern_ticks, 4 * 60);
  assert(moth.includes('four seconds') && moth.includes('one lantern at a time'));
  lumiRows.forEach((line, index) => {
    const [, number, input, name, damage, action, response] = line.split('|').map(value => value.trim());
    const approved = lumi.damage_percent[name];
    assert(approved !== undefined, 'Missing Lumi damage for ' + name);
    assert.equal(damage, (Array.isArray(approved) ? approved.join('–') : approved) + '%', name);
    const slot = index + 1;
    assert.equal(Number(number), slot);
    assert.equal(input, inputs[slot - 1], name);
    assert(name && action && response && !usedNames.has(name), line);
    if (slot === 2 || (slot >= 8 && slot <= 12) || slot === 22) assert(glossary.includes('**' + name + '**:'), 'Missing Lumi move ' + name);
    lumiSlots.set(slot, name);
    if (slot === 2) assert.match(action, /tip.*knockback/i);
    if (slot === 8) {
      assert.match(action, /meteor/i);
      assert(response.includes(lumi.falling_star_miss_ticks + ' frames'));
    }
    usedNames.add(name);
  });
  assert.equal(lumi.ultimate_lamps, 3);
  assert.deepEqual(lumi.relative_to_ruckus_percent, {
    weight: 70, run_speed: 80, acceleration: 95, air_steering: 115, jump_height: 115
  });
  assert.equal(Object.keys(lumi.damage_percent).length, inputs.length);
  assert.deepEqual(lumi.hit_damage['Nervous Flutter'], [1, 1, 4]);
  assert.deepEqual(lumi.hit_damage.Mothball, [2, 2, 2, 2]);
  for (const [name, hits] of Object.entries(lumi.hit_damage)) {
    assert.equal(hits.reduce((total, hit) => total + hit, 0), lumi.damage_percent[name], name);
  }
  assert.equal(lumi.ultimate_lamps * lumi.ultimate.lamp_damage + lumi.ultimate.shockwave_damage,
    lumi.damage_percent['Please Leave a Light On'], 'Lumi ultimate total');
  assert.equal(lumiSlots.get(22), 'Please Leave a Light On');
  checkExtras(glossary, 'Lumi', moth.split(/\r?\n/), lumiSlots,
    ['Lantern Festival', 'Guiding Light', 'High Beams', 'Night Terror']);
  const lumiScenes = moth.split('### Cast interactions')[1].split('## Prototype and open decisions')[0];
  for (const opponent of ['Swoop', 'Slush']) {
    assert(lumiScenes.includes('| ' + opponent + ' |'), 'Missing Lumi exchange with ' + opponent);
  }
}
