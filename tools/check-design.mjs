// Run with Node 26 from any directory. Uses only built-in modules.
import assert from 'node:assert/strict';
import { existsSync, readFileSync, readdirSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { checkWork } from './check-work.mjs';
import { checkSimulation } from './check-simulation.mjs';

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
console.log('Work lists', checkWork(read));
const simFiles = readdirSync(join(root, 'game/simulation'), { recursive: true })
  .filter(file => file.endsWith('.gd')).map(file => join('game/simulation', file));
checkSimulation(read('game/project.godot'), simFiles.map(file => [file, read(file)]));
console.log(simFiles.length, 'simulation files checked for direct engine and service dependencies');

const plan = read('docs/game-plan.md');
const glossary = read('GLOSSARY.md');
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

const inputs = [
  'Ground X', 'Ground side X', 'Ground up X', 'Ground down X',
  'Air X', 'Air side X', 'Air up X', 'Air down X',
  'Neutral B', 'Side B', 'Up B', 'Down B',
  'Hold X', 'Hold side X', 'Hold up X', 'Hold down X',
  'LB then forward', 'LB then back', 'LB then up', 'LB then down',
  'Dash X', 'RB + X + B'
];
const moves = new Map();
const boingo = JSON.parse(read('data/fighters/boingo.json'));
assert.equal(Object.keys(boingo.damage_percent).length, 17, 'Boingo approved damage entries');
assert.equal(boingo.castle.damaging_bounces * boingo.castle.bounce_damage + boingo.castle.finisher_damage,
  boingo.damage_percent['The Big Bounce'], 'Castle damage budget');
const maxBalance = JSON.parse(read('data/fighters/max.json'));
assert.equal(Object.keys(maxBalance.damage_percent).length, 21, 'Max approved damage entries');
const peck = JSON.parse(read('data/fighters/maestro-peck.json'));
assert.deepEqual(peck.encore_finisher_slots, [1, 4]);
assert.equal(Object.keys(peck.damage_percent).length, 17, 'Peck approved damage entries');
assert.equal(peck.symphony_waves * peck.wave_damage + peck.gong_damage,
  peck.damage_percent['Symphony of Destruction'], 'Peck ultimate damage');
const walrus = JSON.parse(read('data/fighters/sir-squeezington.json'));
assert.equal(walrus.charge_capacity, 1);
assert.equal(walrus.air_jumps, 1);
assert.equal(Object.keys(walrus.damage_percent).length, 21, 'Squeezington approved damage entries');
assert.equal(walrus.chord_hits * walrus.chord_damage + walrus.finisher_damage,
  walrus.damage_percent['The Royal Philharmonic'], 'Philharmonic damage');
const balanceByFighter = { max: maxBalance, boingo, 'maestro-peck': peck, 'sir-squeezington': walrus };
for (const fighter of ['ruckus', 'granite-gus', 'max', 'boingo', 'maestro-peck', 'sir-squeezington']) {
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
    if (fighter === 'sir-squeezington' && Number(number) === walrus.charged_move_slot) {
      assert.equal(name, 'The Royal Belly Flop');
    }
    if (fighter === 'maestro-peck') {
      assert.equal(action.includes('Encore'), peck.encore_finisher_slots.includes(Number(number)), 'Encore for ' + name);
      if (index === 0) assert.equal(name, 'One, Two, Three!');
      if (index === 3) assert.equal(name, 'Tap Dance');
    }
    if (fighter === 'boingo' && name === 'Flipper Snatcher') {
      assert.deepEqual(boingo.ledge_clip_slots, [Number(number)], 'Boingo ledge clip');
    }
    if (fighter === 'max' && index === 9) assert.equal(name, 'Take a Bow', 'Max spotlight move');
    const balance = balanceByFighter[fighter];
    if (balance) {
      const provisional = input === 'Dash X' || (['boingo', 'maestro-peck'].includes(fighter) && input.startsWith('LB then'));
      if (!provisional) {
        const approved = balance.damage_percent[name];
        assert.equal(damage, (Array.isArray(approved) ? approved.join('–') : approved) + '%', name);
      }
      if (index === 7 && fighter !== 'sir-squeezington') assert(action.includes(balance.late_meteor_damage_percent + '%'), name);
      if (fighter === 'sir-squeezington' && index === 11) assert.equal(parseInt(frames, 10), walrus.tea_ticks + 1, name);
      if (index === 21) assert.equal(parseInt(frames, 10), balance.ultimate_windup_ticks + 1, name);
    }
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
    moves.set(name, { first: parseInt(frames, 10), fighter, slot: Number(number) });
  });
  for (const pose of ['Entrance', 'Idle', 'Victory', 'Defeat']) {
    assert(content.includes('**' + pose + '.**'), fighter + ' missing ' + pose);
  }
  console.log(fighter, '22 moves, 4 enhancements, 4 taunts, 4 poses');
}

assert.equal(moves.get('Flipper Snatcher')?.fighter, 'boingo');

assert.equal(moves.get('The Royal Belly Flop')?.fighter, 'sir-squeezington');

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
function checkEnhancements(fighter, lines, slots, names) {
  const upgrades = lines.filter(line => /^\| \d\d ·/.test(line));
  assert.equal(upgrades.length, 4, fighter + ' enhancements');
  names.forEach((name, index) => {
    const slot = index + 9;
    assert(upgrades[index].startsWith('| ' + String(slot).padStart(2, '0') + ' · ' + slots.get(slot) +
      ' | **' + name + '**'), fighter + ' enhancement ' + name);
    assert(glossary.includes('**' + name + '**:'), 'Missing enhancement ' + name);
  });
}
function checkExtras(fighter, lines, slots, names) {
  const poses = ['Entrance', 'Idle', 'Victory', 'Defeat'];
  checkEnhancements(fighter, lines, slots, names);
  const taunts = lines.filter(line => /^\| (Up|Right|Down|Left) \|/.test(line));
  assert.deepEqual(taunts.map(line => line.split('|')[1].trim()), ['Up', 'Right', 'Down', 'Left']);
  assert.equal(new Set(taunts.map(line => line.split('|')[2].trim())).size, 4, fighter + ' taunts');
  for (const pose of poses) {
    assert(lines.some(line => line.startsWith('- **' + pose + '.**')), fighter + ' missing ' + pose);
  }
  console.log(fighter, slots.size, 'moves, 4 enhancements, 4 taunts,', poses.length, 'poses');
}
checkExtras('Fender', fenderLines, fenderSlots, ['Turbocharged', 'Nitro Boost', 'First Class', 'Tokyo Drift']);

const zip = JSON.parse(read('data/fighters/zip.json'));
const zipLines = read('docs/fighters/zip.md').split(/\r?\n/);
const zipRows = zipLines.filter(line => /^\| \d\d \|/.test(line));
const zipSlots = new Map();
const usedNames = new Set([...moves.keys(), ...fenderSlots.values()]);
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
checkExtras('Zip', zipLines, zipSlots, ['Registered Mail', 'Fast Track', 'Overnight Guarantee', 'Change of Address']);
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
checkExtras('Slush', slushLines, slushSlots, ['Polar Vortex', 'Double Dip', 'Big Gulp', 'Winter Wonderland']);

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
checkExtras('Dusty', dustyLines, dustySlots, ['Prairie Cyclone', 'Double Feature', 'Sky High', 'Third Time Lucky']);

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
checkExtras('Swoop', flight.split(/\r?\n/), swoopSlots,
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
checkExtras('Lumi', moth.split(/\r?\n/), lumiSlots,
  ['Lantern Festival', 'Guiding Light', 'High Beams', 'Night Terror']);
const lumiScenes = moth.split('### Cast interactions')[1].split('## Prototype and open decisions')[0];
for (const opponent of ['Swoop', 'Slush']) {
  assert(lumiScenes.includes('| ' + opponent + ' |'), 'Missing Lumi exchange with ' + opponent);
}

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
checkExtras('Big Top', bigTopLines, bigTopSlots,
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
checkExtras('DJ Claws', djGuide.split(/\r?\n/), djSlots,
  ['Maximum Volume', 'Fast Forward', 'Hurricane Season', 'Instant Replay']);
for (const [direction, name] of Object.entries({
  Up: 'Maximum Hype', Right: 'Technical Difficulties', Down: 'No Requests', Left: 'Crate Digging'
})) assert(djGuide.includes('| ' + direction + ' | ' + name + ' |'), 'DJ Claws taunt ' + name);
for (const fighter of ['Madame Strings', 'Madame Shatter', 'Professor Ribbit']) {
  const slug = fighter.toLowerCase().replaceAll(' ', '-');
  const kit = JSON.parse(read('data/fighters/' + slug + '.json'));
  const guide = read('docs/fighters/' + slug + '.md');
  const lines = guide.split(/\r?\n/);
  const rows = lines.filter(line => /^\| \d\d \|/.test(line));
  assert(names.includes(fighter) && plan.includes('fighters/' + slug + '.md'));
  assert.equal(kit.id, slug.replaceAll('-', '_'));
  assert([1, 2, 3].includes(kit.air_jumps) && plan.includes('| ' + fighter + ' | ' + kit.air_jumps + ' |'));
  assert(guide.includes(kit.passive) && glossary.includes('**' + kit.passive + '**:'));
  assert.equal(kit.moves.length, inputs.length);
  assert.equal(rows.length, inputs.length);
  const slots = new Map();
  kit.moves.forEach(({slot, name, damage}, index) => {
    const cells = rows[index].split('|').slice(1, -1).map(s => s.trim());
    assert.equal(cells.length, 6, rows[index]);
    assert.equal(slot, index + 1);
    assert.equal(cells[0], String(slot).padStart(2, '0'));
    assert.equal(cells[1], inputs[index], name);
    assert.equal(cells[2], name);
    assert(name && !usedNames.has(name), 'Duplicate move ' + name);
    assert(cells[4] && cells[5], name + ' needs action and counterplay');
    const charged = slot >= 13 && slot <= 16;
    if (charged) assert(Array.isArray(damage) && damage.length === 2 && damage[0] < damage[1], name);
    const values = charged ? damage : [damage];
    assert(values.every(n => Number.isInteger(n) && n >= 0 && n <= 999), name);
    assert.equal(cells[3], values.join('–') + '%', name);
    usedNames.add(name);
    slots.set(slot, name);
  });
  assert.equal(new Set(kit.enhancements).size, 4);
  checkExtras(fighter, lines, slots, kit.enhancements);
}
assert.equal(usedNames.size, names.length * inputs.length);
assert(plan.includes(usedNames.size + ' distinct base moves across ' + names.length + ' fighters'));
console.log(usedNames.size, 'distinct base moves across', names.length, 'fighters');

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
