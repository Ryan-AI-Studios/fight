import assert from 'node:assert/strict';

// Catch common direct dependencies. Replay tests still own behavioral evidence.
export function checkSimulation(project, scripts) {
  const physics = project.split(/^\[physics\]\s*$/m)[1]?.split(/^\[/m)[0] ?? '';
  assert.match(physics, /^common\/physics_ticks_per_second\s*=\s*60\s*$/m, 'Simulation requires 60 ticks per second');
  assert(scripts.length, 'Missing simulation sources');
  for (const [path, source] of scripts) {
    // Mask comments and quoted text before looking for API calls.
    const code = source.replace(/#[^\r\n]*|"""[\s\S]*?"""|'''[\s\S]*?'''|"(?:\\.|[^"\\\n])*"|'(?:\\.|[^'\\\n])*'/g,
      text => text.replace(/[^\r\n]/g, ' '));
    const globals = /\b(?:Input|Time|OS|Engine|DisplayServer|RenderingServer|AudioServer|FileAccess|DirAccess|ResourceLoader|Steam)\s*\./;
    const calls = /(?:\b(?:get_tree|get_viewport|load|randomize)|(?<![.\w])(?:randf|randi|randf_range|randi_range|randfn))\s*\(/;
    const nodes = /^\s*extends\s+(?:SceneTree|Node\w*|Control|CharacterBody[23]D)\b/;
    for (const [i, line] of code.split('\n').entries()) {
      const bad = globals.exec(line) ?? calls.exec(line) ?? nodes.exec(line);
      assert(!bad, path + ':' + (i + 1) + ' simulation depends on ' + bad?.[0]?.trim() +
        '. Pass recorded inputs, deterministic state or confirmed contacts instead.');
    }
  }
}
