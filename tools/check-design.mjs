// Run with Node 26 from any directory. Uses only built-in modules.
import assert from 'node:assert/strict';
import { existsSync, readFileSync, readdirSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = fileURLToPath(new URL('../', import.meta.url));
const read = file => readFileSync(resolve(root, file), 'utf8');
const documents = ['AGENTS.md', 'CLAUDE.md', 'GLOSSARY.md', 'README.md'];
for (const folder of ['art/concepts', 'docs', '.agents/skills', '.opencode/commands']) {
  const paths = readdirSync(join(root, folder), { recursive: true });
  for (const path of paths) if (path.endsWith('.md')) documents.push(join(folder, path));
}

let links = 0;
for (const file of documents) {
  for (const [, link] of read(file).matchAll(/\]\(([^)]+)\)/g)) {
    if (/^https?:\/\//.test(link)) continue;
    const [target, anchor] = link.split('#');
    const path = resolve(root, target ? join(dirname(file), target) : file);
    assert(existsSync(path), file + ' missing link ' + link);
    if (anchor) {
      const slugs = [...read(path).matchAll(/^#+ (.+)$/gm)].map(([, title]) =>
        title.trim().toLowerCase().replace(/[^a-z0-9 -]/g, '').replaceAll(' ', '-'));
      assert(slugs.includes(anchor), file + ' missing heading ' + link);
    }
    links++;
  }
}
console.log(documents.length, 'documents and', links, 'local links checked');

const inputs = [
  'Ground X', 'Ground side X', 'Ground up X', 'Ground down X',
  'Air X', 'Air side X', 'Air up X', 'Air down X',
  'Neutral B', 'Side B', 'Up B', 'Down B',
  'Hold X', 'Hold side X', 'Hold up X', 'Hold down X',
  'LB then forward', 'LB then back', 'LB then up', 'LB then down',
  'Dash X', 'RB + X + B'
];
const moves = new Map();
for (const fighter of ['ruckus', 'granite-gus']) {
  const content = read('docs/fighters/' + fighter + '.md');
  const lines = content.split(/\r?\n/);
  const rows = lines.filter(line => /^\| \d\d \|/.test(line));
  const variants = lines.filter(line => /^\| \d\d ·/.test(line));
  const taunts = lines.filter(line => /^\| (Up|Right|Down|Left) \|/.test(line));
  assert.equal(rows.length, 22, fighter + ' base moves');
  assert.equal(variants.length, 4, fighter + ' enhancements');
  assert.equal(taunts.length, 4, fighter + ' taunts');
  assert.equal(new Set(taunts.map(line => line.split('|')[1])).size, 4, fighter + ' taunt directions');
  rows.forEach((line, index) => {
    const fields = line.split('|').slice(1, -1).map(value => value.trim());
    assert.equal(fields.length, 6, line);
    const [number, input, name, damage, frames, action] = fields;
    assert.equal(Number(number), index + 1, name);
    assert.equal(input, inputs[index], name);
    assert(name && !moves.has(name), 'Empty or duplicate move ' + name);
    assert.match(damage, /^\d+(–\d+)?%$/, name);
    assert.match(frames, /^[1-9]\d*(–\d+)? \/ [1-9]\d* \/ [1-9]\d*$/, name);
    assert(action.length > 0, name + ' missing action');
    if (index === 7) assert.match(action, /meteor/i, name);
    if (index >= 8 && index <= 11) {
      assert(variants[index - 8].startsWith('| ' + number + ' · ' + name + ' |'), name + ' enhancement');
    }
    if (index >= 12 && index <= 15) {
      for (const range of [damage.slice(0, -1), frames.split(' / ')[0]]) {
        const [low, high] = range.split('–').map(Number);
        assert(low < high, name + ' invalid charge range');
      }
    }
    moves.set(name, { first: parseInt(frames, 10), fighter });
  });
  for (const pose of ['Entrance', 'Idle', 'Victory', 'Defeat']) {
    assert(content.includes('**' + pose + '.**'), fighter + ' missing ' + pose);
  }
  console.log(fighter, '22 moves, 4 enhancements, 4 taunts, 4 poses');
}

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
