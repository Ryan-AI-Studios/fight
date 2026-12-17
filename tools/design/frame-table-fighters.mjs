import assert from 'node:assert/strict';

export function checkFrameTableFighters({ read, inputs, glossary }) {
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
  return moves;
}
