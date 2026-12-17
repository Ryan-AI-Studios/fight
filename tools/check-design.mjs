// Run with Node 26 from any directory. Uses only built-in modules.
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { checkDocuments } from './design/documents.mjs';
import { checkRoster } from './design/roster.mjs';
import { checkFrameTableFighters } from './design/frame-table-fighters.mjs';
import { checkFender } from './design/fender.mjs';
import { checkMobileFighters } from './design/mobile-fighters.mjs';
import { checkAerialFighters } from './design/aerial-fighters.mjs';
import { checkBigTop } from './design/big-top.mjs';
import { checkDjClaws } from './design/dj-claws.mjs';
import { checkDataDrivenFighters } from './design/data-driven-fighters.mjs';
import { checkStages } from './design/stages.mjs';
import { checkTraining } from './design/training.mjs';

const root = fileURLToPath(new URL('../', import.meta.url));
const read = file => readFileSync(resolve(root, file), 'utf8');
checkDocuments(root, read);
const plan = read('docs/game-plan.md');
const glossary = read('GLOSSARY.md');
const names = checkRoster(plan, glossary);
const inputs = [
  'Ground X', 'Ground side X', 'Ground up X', 'Ground down X',
  'Air X', 'Air side X', 'Air up X', 'Air down X',
  'Neutral B', 'Side B', 'Up B', 'Down B',
  'Hold X', 'Hold side X', 'Hold up X', 'Hold down X',
  'LB then forward', 'LB then back', 'LB then up', 'LB then down',
  'Dash X', 'RB + X + B'
];

const context = { read, plan, glossary, names, inputs };
const moves = checkFrameTableFighters(context);
context.moves = moves;
const fenderSlots = checkFender(context);
// One registry spans every module so duplicates across fighters still fail.
context.usedNames = new Set([...moves.keys(), ...fenderSlots.values()]);
checkMobileFighters(context);
checkAerialFighters(context);
const bigTop = checkBigTop(context);
checkDjClaws(context, bigTop);
checkDataDrivenFighters(context);
checkStages(context);
checkTraining(read);
