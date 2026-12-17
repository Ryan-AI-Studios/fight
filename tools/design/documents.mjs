import assert from 'node:assert/strict';
import { existsSync, readdirSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { checkWork } from '../check-work.mjs';
import { checkSimulation } from '../check-simulation.mjs';

export function checkDocuments(root, read) {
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
}
