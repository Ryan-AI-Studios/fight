import assert from 'node:assert/strict';
import { checkExtras } from './fighter-extras.mjs';

export function checkDjClaws({ read, inputs, glossary, usedNames, moves, plan }, bigTop) {
  const dj = JSON.parse(read('data/fighters/dj-claws.json'));
  const djGuide = read('docs/fighters/dj-claws.md');
  assert.equal(dj.air_jumps, 1);
  assert.deepEqual(dj.relative_to_ruckus_percent, {
    weight: 112, run_speed: 125, acceleration: 135, air_steering: 90, jump_height: 85
  });
  assert.deepEqual(dj.recovery, { width_milliwidths: 4000, rise_milliheights: 2500 });
  assert.deepEqual(dj.grab, { reach_percent: 125, first_frame: 8, active_ticks: 3, miss_ticks: 21 });
  assert.deepEqual(dj.speaker, { range_milliwidths: 3000, pull_milliwidths: 1500, cooldown_ticks: 120 });
  assert.deepEqual(dj.dash_rules, {
    distance_milliwidths: 3000, travel_ticks: 18, cancel_first: 6, cancel_last: 16, brake_ticks: 20
  });
  for (const title of ['Starting balance', 'Cast interactions']) {
    assert(djGuide.includes('## ' + title));
    assert(plan.includes('fighters/dj-claws.md#' + title.toLowerCase().replaceAll(' ', '-')));
  }
  for (const scene of ['Facing Maestro Peck', 'Facing Madame Strings', 'Winning with Madame Strings']) {
    assert(djGuide.includes('**' + scene + '.**'), 'Missing DJ scene ' + scene);
  }
  assert.equal(dj.passive, 'Turn the Tables');
  assert.equal(dj.beat_knockback_percent, 120);
  assert(djGuide.includes('## ' + dj.passive) && glossary.includes('**' + dj.passive + '**:'));
  assert(djGuide.includes((dj.beat_knockback_percent - 100) + '% more knockback'));
  assert(glossary.includes('**' + dj.counter.name + '**:'));
  assert(djGuide.includes('Grabs, projectiles and environmental hazards bypass the spin'));
  assert.deepEqual(dj.struggle, bigTop.struggle);
  assert.equal(dj.bpm, 120);
  assert.equal(dj.beat_ticks * dj.bpm, 60 * 60);
  assert.equal(dj.tolerance_ticks * 2 + 1, 5);
  assert.equal(dj.hold_ticks, 72);
  assert(djGuide.includes('every ' + dj.beat_ticks + ' ticks'));
  assert(djGuide.includes('up to ' + dj.hold_ticks + ' ticks'));
  for (const beat of [dj.beat_ticks, 2 * dj.beat_ticks]) {
    assert(djGuide.includes('Ticks ' + (beat - dj.tolerance_ticks) + '–' + (beat + dj.tolerance_ticks)));
  }
  assert.deepEqual(dj.counter, {
    name: 'Scratch That!', slot: 12, active_ticks: 5, miss_ticks: 30, damage: 10, knockback_percent: 110,
    cap: { fighter: 'ruckus', slot: 14, move: 'Loading Dock', charge_percent: 100 }
  });
  const reference = moves.get(dj.counter.cap.move);
  assert.equal(reference.fighter, dj.counter.cap.fighter);
  assert.equal(reference.slot, dj.counter.cap.slot);
  assert(djGuide.includes('fully charged ' + dj.counter.cap.move));
  assert.equal(dj.normals.length, 8);
  assert.equal(dj.double_click_snaps, 3);
  assert.equal(dj.specials.length, 4);
  assert.equal(dj.charged.length, 4);
  assert.deepEqual(dj.ledge_clip, { move: 'Fishing for Fans', input: 'Down + LB', miss_ticks: 36, damage: 7 });
  const fishing = djGuide.split('## Fishing for Fans')[1]?.split('## ')[0];
  assert(fishing?.includes(dj.ledge_clip.input) && fishing.includes(dj.ledge_clip.miss_ticks + ' frames'));
  assert(glossary.includes('**' + dj.ledge_clip.move + '**:'));
  assert(plan.includes('fighters/dj-claws.md#fishing-for-fans'));
  assert(fishing.includes(dj.ledge_clip.damage + '% damage') && fishing.includes('longest'));
  assert.deepEqual(dj.throws, ['Eject Button', 'B-Side', 'Chart Topper', 'Heavy Rotation']);
  assert.equal(dj.ultimate.warning_ticks, 60);
  assert.equal(dj.ultimate.blasts, 3);
  assert.equal(dj.ultimate.blast_damage, 5);
  assert.equal(dj.ultimate.finisher_damage, 15);
  const concertTotal = dj.ultimate.blasts * dj.ultimate.blast_damage + dj.ultimate.finisher_damage;
  assert.equal(concertTotal, 30);
  assert(djGuide.includes(concertTotal + '% maximum per rival'));
  assert(glossary.includes('**Perfect Throw**:') && glossary.includes('**' + dj.ultimate.name + '**:'));
  const djNames = [...dj.normals, ...dj.specials, ...dj.charged, ...dj.throws, dj.dash, dj.ultimate.name];
  assert.equal(djNames.length, inputs.length);
  const djRows = djGuide.split(/\r?\n/).filter(line => /^\| \d\d \|/.test(line));
  const hitSum = hits => hits.reduce((total, hit) => total + hit, 0);
  const djDamage = [
    ...dj.damage.normals.map(hitSum), 0, 0, hitSum(dj.damage.tornado), dj.counter.damage,
    ...dj.damage.charged.map(range => hitSum(range.min) + '–' + hitSum(range.max)),
    ...dj.damage.throws, dj.damage.dash, concertTotal
  ];
  assert.equal(dj.pincer_horizontal_percent, 125);
  assert.equal(hitSum(dj.damage.tornado) + dj.damage.hurricane_finisher, 11);
  assert.equal(dj.ultimate.achievement, 'Sold Out!');
  assert(djGuide.includes('### ' + dj.ultimate.achievement));
  assert.equal(djRows.length, djNames.length);
  djRows.forEach((line, index) => {
    const [, number, input, name, ...fields] = line.split('|').map(value => value.trim());
    const slot = Number(number);
    assert.equal(slot, index + 1);
    assert.equal(name, djNames[index]);
    assert.equal(input, inputs[slot - 1]);
    assert.equal(fields.shift(), djDamage[index] + '%', name + ' damage');
    if (slot === dj.counter.slot) assert.equal(name, dj.counter.name);
    const [action, response] = fields;
    assert(name && action && response && !usedNames.has(name), line);
    if ([1, 5, 6, 8, 9, 10, 11].includes(slot)) assert(glossary.includes('**' + name + '**:'), name);
    if (slot === 6) assert.match(action, /pincers.*horizontal knockback/i);
    if (slot === 8) assert.match(action, /meteor/i);
    if (slot === 9) assert.match(response, /shield.*pull/i);
    if (slot === 10) assert.match(action, /cancel.*claw attack.*grab/i);
    if (slot === 11) assert.match(action, /moderate lift.*light hits/i);
    if (slot === dj.counter.slot) assert(response.includes(dj.counter.miss_ticks + ' frames'));
    usedNames.add(name);
  });
  assert(!usedNames.has(dj.ledge_clip.move));
  assert.deepEqual(dj.enhancements, {
    cost_segments: 1, speaker_range_percent: 140, pull_strength_percent: 130,
    dash_distance_percent: 135, dash_reversals: 1, recovery_height_percent: 135, recovery_width_percent: 125,
    counter_active_ticks: 8, counter_damage: 13, counter_knockback_percent: 125
  });
  const djSlots = new Map(djNames.map((name, index) => [index + 1, name]));
  checkExtras(glossary, 'DJ Claws', djGuide.split(/\r?\n/), djSlots,
    ['Maximum Volume', 'Fast Forward', 'Hurricane Season', 'Instant Replay']);
  for (const [direction, name] of Object.entries({
    Up: 'Maximum Hype', Right: 'Technical Difficulties', Down: 'No Requests', Left: 'Crate Digging'
  })) assert(djGuide.includes('| ' + direction + ' | ' + name + ' |'), 'DJ Claws taunt ' + name);
}
