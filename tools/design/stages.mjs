import assert from 'node:assert/strict';

export function checkStages({ read, moves }) {
  const rig = JSON.parse(read('data/arenas/stunt-rig.json'));
  const { deck, blast, springboard, layouts, spawn_x, platforms, lift, hazard, breakaway } = rig;
  assert.equal(rig.ticks_per_second, 60);
  assert.equal(rig.art, 'a-backstage');
  assert.equal(rig.first_tour_boss, 'mechanical_bull');
  assert.equal(springboard.tilt_on_landing, true);
  for (const key of ['moving_pads', 'breakaway_ledges', 'swinging_bag']) {
    assert.equal(rig.party_options[key], true, 'Party setting ' + key);
  }
  assert(blast.left < deck.left && deck.left < 0 && deck.right > 0 && deck.right < blast.right);
  assert(blast.bottom < deck.y - deck.wall_depth && blast.top > deck.y);
  assert(springboard.center_half_width > 0 && springboard.center_half_width < springboard.half_width);
  assert.equal(new Set(spawn_x).size, 8, 'eight distinct starting marks');
  for (const x of spawn_x) {
    assert(spawn_x.includes(-x) && Math.abs(x) > springboard.half_width, 'invalid spawn ' + x);
    assert(x > deck.left && x < deck.right && Math.abs(x) < breakaway.start_abs_x);
  }
  assert.equal(platforms.length, 2);
  for (const pad of platforms) {
    assert(pad.width > 0 && pad.x - pad.width / 2 > deck.left && pad.x + pad.width / 2 < deck.right);
    assert(pad.y > deck.y && pad.y + lift.height < blast.top);
  }
  assert(lift.cycle_ticks > 0 && lift.cycle_ticks % 4 === 0);
  assert(hazard.warning_ticks + hazard.travel_ticks < hazard.period_ticks);
  assert(breakaway.restore_warning_ticks <= breakaway.absent_ticks);
  assert.deepEqual(Object.keys(layouts).sort(), ['competitive', 'flat', 'party']);
  for (const [name, layout] of Object.entries(layouts)) {
    assert.equal(layout.platforms, name !== 'flat', name + ' pads');
    for (const key of ['springboard', 'scripted', 'destruction']) {
      assert.equal(layout[key], name === 'party', name + ' default ' + key);
    }
  }

  // Timing arithmetic against the design tables. No engine or physics simulation here.
  const shove = moves.get('Make Way');
  const slam = moves.get('Ground Slam');
  assert.equal(shove.fighter, 'ruckus');
  assert.equal(slam.fighter, 'granite-gus');
  assert.equal(springboard.same_tick_winner, 'slam');
  const offsets = new Set();
  for (const test of rig.reversal_examples) {
    const contact = test.shove_start + shove.first - 1;
    const winner = contact < slam.first ? 'shove' : 'slam';
    assert.equal(contact, test.expected_contact, 'shove contact frame');
    assert.equal(winner, test.winner, 'ruling at frame ' + contact);
    offsets.add(contact - slam.first);
  }
  for (const offset of [-1, 0, 1]) assert(offsets.has(offset), 'missing timing case ' + offset);
  console.log('Stunt Rig: 3 layouts, 8 starting positions,', rig.reversal_examples.length, 'reversal cases');

  const course = JSON.parse(read('data/courses/backstage-sprint.json'));
  assert.equal(course.format_version, 1);
  assert.equal(course.ticks_per_second, rig.ticks_per_second);
  assert.equal(course.units_per_ruckus, rig.units_per_ruckus);
  assert.equal(course.combat, 'mischief');
  assert.equal(course.spawn_x.length, 8);
  assert.equal(new Set(course.spawn_x).size, 8);
  const onDeck = (section, [x, y]) => section.platforms.some(p =>
    !p.path_offsets && !p.break_after_ticks && p.from[1] === y && p.to[1] === y &&
    p.from[0] <= x && x <= p.to[0]);
  const startSection = course.sections[course.route[0]];
  for (const x of course.spawn_x) assert(onDeck(startSection, [x, course.spawn_y]), 'unsupported spawn');
  for (const [index, id] of course.route.entries()) {
    const section = course.sections[id];
    assert(section && section.exit[0] > 0, 'invalid section ' + id);
    assert(onDeck(section, [0, 0]) && onDeck(section, section.exit), 'unconnected section ' + id);
    assert(onDeck(section, section.checkpoint), 'unsafe checkpoint ' + id);
    if (index === course.route.length - 1) assert(onDeck(section, section.finish), 'unsupported finish');
  }
  console.log('Backstage Sprint:', course.route.length, 'sections, 8 starting positions');
}
