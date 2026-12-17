import assert from 'node:assert/strict';
import { checkExtras } from './fighter-extras.mjs';

export function checkDataDrivenFighters({ read, inputs, glossary, usedNames, names, plan }) {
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
    checkExtras(glossary, fighter, lines, slots, kit.enhancements);
  }
  assert.equal(usedNames.size, names.length * inputs.length);
  assert(plan.includes(usedNames.size + ' distinct base moves across ' + names.length + ' fighters'));
  console.log(usedNames.size, 'distinct base moves across', names.length, 'fighters');
}
