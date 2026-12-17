import assert from 'node:assert/strict';
import { checkExtras } from './fighter-extras.mjs';

export function checkBigTop({ read, inputs, glossary, usedNames }) {
  const bigTop = JSON.parse(read('data/fighters/big-top.json'));
  const acrobat = read('docs/fighters/big-top.md');
  assert.equal(bigTop.air_jumps, 1);
  assert.equal(bigTop.grab_reach_percent, 200);
  assert.deepEqual(bigTop.relative_to_granite_gus_percent, {
    weight: 97, run_speed: 95, acceleration: 90, air_steering: 85, jump_height: 105
  });
  assert.equal(bigTop.recovery_height_percent, 400);
  assert.equal(bigTop.recovery_width_percent, 100);
  assert.deepEqual(bigTop.grab, { first_frame: 12, active_ticks: 4, miss_ticks: 27 });
  assert.deepEqual(bigTop.rescue, { single_damage: 8, combined_damage: 12, window_ticks: 30 });
  assert.equal(bigTop.bystander_damage, 8);
  assert.equal(bigTop.carry_ticks, 150);
  assert.equal(bigTop.carry_walk_percent, 45);
  assert(acrobat.includes(bigTop.carry_ticks + ' ticks') && acrobat.includes(bigTop.carry_walk_percent + '%'));
  assert(glossary.includes('**Handle With Trunk**:'));
  assert.deepEqual(bigTop.struggle, {
    struggle_step_ticks: 6, base_steps: 6, damage_per_extra_step: 25, max_steps: 12, regrab_delay_ticks: 30
  });
  assert.equal(bigTop.trunk_slaps, 2);
  assert.equal(bigTop.dismount_miss_ticks, 36);
  assert.equal(bigTop.ball_limit, 1);
  assert.deepEqual(bigTop.rally, { gain_percent: 15, max_boosts: 3, burst_return: 5 });
  assert.equal(bigTop.juggle_count, 3);
  assert.equal(bigTop.throws.length, 4);
  assert.deepEqual(bigTop.ultimate, { waves: 3, landing_damage: 20, wave_damage: 4 });
  const finaleDamage = bigTop.ultimate.landing_damage + bigTop.ultimate.waves * bigTop.ultimate.wave_damage;
  assert.equal(bigTop.damage_percent['Elephant in the Room'], finaleDamage);
  assert(acrobat.includes(finaleDamage + '% per rival'));
  assert.equal(bigTop.tip_knockback_percent, 125);
  assert.equal(bigTop.dismount_wave_damage, 7);
  assert.equal(bigTop.stomp_tremors, 3);
  assert.equal(Object.keys(bigTop.damage_percent).length, inputs.length);
  assert.deepEqual(bigTop.hit_damage['Trunk Show'], [3, 3, 5]);
  assert.deepEqual(bigTop.hit_damage['Pachyderm Pirouette'], [3, 3, 3]);
  assert.deepEqual(bigTop.hit_damage['Juggling Act'], [3, 3, 3, 6]);
  for (const [name, hits] of Object.entries(bigTop.hit_damage)) {
    assert.equal(hits.reduce((sum, damage) => sum + damage, 0), bigTop.damage_percent[name], name);
  }
  assert(acrobat.includes((100 + bigTop.rally.gain_percent * bigTop.rally.max_boosts) + '%'));
  const clip = bigTop.ledge_clip;
  assert.deepEqual(clip, { move: 'Trunk Call', input: 'Down + LB', miss_ticks: 36, damage: 6 });
  assert(acrobat.includes(clip.damage + '% damage. He cannot carry'));
  const clipText = acrobat.split(/^## /m).find(section => section.startsWith(clip.move));
  assert(clipText?.includes(clip.input) && clipText.includes(clip.miss_ticks + ' frames'));
  assert(clipText.includes('longest'));
  assert(glossary.includes('**' + clip.move + '**:'));
  const bigTopLines = acrobat.split(/\r?\n/);
  const bigTopRows = bigTopLines.filter(line => /^\| \d\d \|/.test(line));
  const bigTopSlots = new Map();
  assert.equal(bigTopRows.length, inputs.length);
  bigTopRows.forEach((line, index) => {
    const [, number, input, name, damage, action, response] = line.split('|').map(value => value.trim());
    const approved = bigTop.damage_percent[name];
    assert.equal(damage, (Array.isArray(approved) ? approved.join('–') : approved) + '%', name);
    const slot = index + 1;
    assert.equal(Number(number), slot);
    assert.equal(input, inputs[slot - 1], name);
    assert(name && action && response && !usedNames.has(name), line);
    if ([3, 6, 8, 9, 10, 11, 12, 16, 22].includes(slot)) assert(glossary.includes('**' + name + '**:'), 'Missing Big Top move ' + name);
    if (slot === 3) assert.match(response, /shield/i);
    if (slot === 6) assert.match(action, /fingertips.*horizontal knockback/i);
    if (slot === 8) {
      assert.match(action, /meteor/i);
      assert(response.includes(bigTop.dismount_miss_ticks + ' frames'));
    }
    if (slot === 9) assert.match(action, /one ball in play/i);
    if (slot === 10) assert.match(action, /shield.*behind him/i);
    if (slot === 11) assert.match(action, /limited steering and no invincibility/i);
    if (slot === 12) assert.match(action, /descending opponents.*falling teammates/i);
    if (slot >= 17 && slot <= 20) assert.equal(name, bigTop.throws[slot - 17]);
    if (slot === 22) assert.match(action, /spotlight.*three expanding shockwaves/i);
    bigTopSlots.set(slot, name);
    usedNames.add(name);
  });
  assert(!usedNames.has(clip.move), 'Trunk Call is a contextual grab');
  assert.deepEqual(bigTop.enhancements, {
    cost_segments: 1, ball_size_percent: 150, ball_initial_damage_percent: 125,
    lunge_reach_percent: 135, lunge_knockback_percent: 120, recovery_height_percent: 135,
    recovery_width_percent: 200, recovery_gust_damage: 6, net_width_percent: 150, net_height_percent: 125
  });
  assert.equal(bigTop.damage_percent['Ball of Fame'] * bigTop.enhancements.ball_initial_damage_percent / 100, 10);
  for (let returns = 0; returns <= bigTop.rally.max_boosts; returns++) {
    const speed = 100 + bigTop.rally.gain_percent * returns;
    const label = returns === bigTop.rally.max_boosts ? '3 or 4' : returns;
    const base = bigTop.damage_percent['Ball of Fame'] * speed;
    const enhanced = base * bigTop.enhancements.ball_initial_damage_percent;
    assert(acrobat.includes(`| ${label} | ${speed}% | ${base / 100}% | ${enhanced / 10000}% |`), 'Big Top rally ' + label);
  }
  checkExtras(glossary, 'Big Top', bigTopLines, bigTopSlots,
    ['Overinflated', 'Stretch Goal', 'Frequent Flyer', 'Safety First']);
  for (const scene of ['Facing Boingo', 'Facing Professor Ribbit', 'Winning with Professor Ribbit']) {
    assert(acrobat.includes('**' + scene + '.**'), 'Big Top scene ' + scene);
  }
  assert(acrobat.includes([bigTop.grab.first_frame, bigTop.grab.active_ticks, bigTop.grab.miss_ticks].join(' / ')));
  assert(acrobat.includes(bigTop.rescue.combined_damage + '% within ' + bigTop.rescue.window_ticks + ' frames'));
  assert(acrobat.includes(bigTop.bystander_damage + '% damage and moderate knockback'));
  for (const [direction, name] of Object.entries({
    Up: 'Medal Ceremony', Right: 'A Modest Request', Down: 'Structural Inspection', Left: 'Artistic Differences'
  })) assert(acrobat.includes('| ' + direction + ' | ' + name + ' |'), 'Big Top taunt ' + name);
  return bigTop;
}
