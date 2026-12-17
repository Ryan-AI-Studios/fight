import assert from 'node:assert/strict';

export function checkTraining(read) {
  const config = JSON.parse(read('game/data/training.json'));
  const arena = JSON.parse(read('data/arenas/stunt-rig.json'));
  for (const key of ['id', 'deck', 'blast', 'platforms', 'spawn_x', 'springboard']) {
    assert.deepEqual(config.arena[key], arena[key], 'Playable arena drift: ' + key);
  }
  assert(Number.isSafeInteger(config.revision) && config.revision > 0);
  assert.equal(config.stocks, 3);
  assert.deepEqual(config.fighters.map(f => f.id), ['ruckus', 'granite-gus']);
  for (const kit of config.fighters) {
    const rows = read('docs/fighters/' + kit.id + '.md').split(/\r?\n/);
    for (const value of [kit.speed, kit.jump, kit.air_jumps]) assert(Number.isSafeInteger(value) && value > 0);
    assert(kit.air_jumps <= 3);
    for (const [name, slot] of [['jab', '01'], ['special', kit.id === 'ruckus' ? '10' : '12'], ['recover', '11']]) {
      const row = rows.find(line => line.startsWith('| ' + slot + ' |'));
      const [, , , , damage, timing] = row.split('|');
      const stats = kit[name];
      assert.equal(stats.length, 5);
      assert(stats.every(n => Number.isSafeInteger(n) && n > 0));
      assert.deepEqual(stats.slice(0, 4), [Number.parseInt(damage), ...timing.split('/').map(Number)], kit.id + ' ' + name);
    }
  }
  console.log('Training data matches the arena and 6 move timings');
}
