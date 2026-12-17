# Play and extend the first match

On Windows with Node 26, double-click [Play.cmd](../Play.cmd). First launch needs internet for the pinned engine if it is missing. On Linux x64 run `node tools/verify.mjs --setup` and launch `.local/godot/4.8-stable/Godot_v4.8-stable_linux.x86_64 --path game`.

Two local slots are ready immediately. Walk in, land hits to raise damage, and send a rival past the boundary three times. Jump again in midair or use recovery to get back. Each pad controls its corresponding slot alongside the keyboard.

| Action | Ruckus | Granite Gus | Gamepad |
| --- | --- | --- | --- |
| Move | A / D | Left / Right | Left stick or D-pad |
| Jump | W | Up | A |
| Hit | F | K | X |
| Shove / slam | G | L | B |
| Recover | H | Semicolon | Y |
| Pause / restart | Esc / R | Esc / R | Start / Back |

Press F3 for the green hurtboxes, coral attacks and tick counter. Esc pauses. With F3 on, tap the period key once per tick. Press an attack on the same tick as a step. Hold period to check that it advances only once. If jump and an available recovery are pressed together, recovery wins and preserves your air jump.

**Try the reversal.** Walk past each other until Gus is on the left half of the board and Ruckus is on the right facing left. Start Gus's slam. Aim Ruckus at the pivot and shove while Gus still has his hands up. The arrow flips and launches Gus left. For a precise check, start the shove on slam frame 22, then repeat on 23. The latter ties on frame 30 and launches Ruckus instead. [Timing guide](fighters/README.md#springboard-reversal)

**Scope.** This is a stock-match exercise with three actions per fighter, temporary 3D models, a fixed camera and static pads. The launch kits, advanced defense, ledge grabs, audio, networking, controller rejoin flow and eight-person presentation remain future work. Visible stage edges and blast boundaries are different. A player outside the fixed view can still recover briefly.

## Where a new feature goes

1. [Local input](../game/adapters/local_input.gd) samples devices and produces one mask per slot. [Main](../game/main.gd) owns the clock, session and presentation. Keep pause and diagnostics out of recorded commands.
2. [Session](../game/simulation/match_session.gd) owns eight snapshots and pending events. Supply two to eight masks per tick. Use `step_local` for authoritative offline inputs and immediate confirmation. For prediction, `step` refuses a ninth outstanding tick. Correct an unconfirmed tick by restoring the preceding state and replaying through the present. Confirm a monotonically advancing prefix once. Wait for confirmation or resync if the window fills. Never mix offline and predicted input while predictions are pending.
3. [Match](../game/simulation/training_match.gd) orders [movement](../game/simulation/training_movement.gd), [contacts](../game/simulation/training_combat.gd) and simultaneous scoring. Fighters use integer hundredths of a world unit. Board contacts have priority. Competing direct hits currently use stable slot order per target. This is provisional balancing.
4. [Training data](../game/data/training.json) travels inside the project. Move arrays store damage, first active tick, active duration, recovery duration and reach. Increase the revision on changes. Verification checks the arena and move values against their sources. Confirm intended behavior before updating the [reference digest](../game/tests/match_session.gd). Compare the first divergent tick and event, and explain any approved change in the PR.
5. [Presentation](../game/presentation/) reads completed state. Use the same XY boxes for diagnostics. Keep sound, commentary, camera and animation outside gameplay. Run the [performance test](adr/0006-profile-before-native-code.md) before adding a second implementation.

## First environment art test

Use the [approved backstage concept](../art/concepts/stunt-rig/a-backstage.png). Try a single reusable spotlight housing first. Stage GLB files under ignored `.local/assets/stunt-rig/` and keep generation records and rights evidence locally. Begin with 200–2,000 triangles for one prop, 1,000–5,000 for an arena module and shared materials. These are trial budgets. Use the Meshy desktop skill when available. No generation is needed to run the prototype.

Import a copy into a test scene. Inspect pivot, scale, UVs, lighting and texture memory. Compare draw calls, frame time and cleanup effort with the existing shape. In grayscale at the widest camera distance, check with and without the F3 overlay that nobody mistakes a prop for a platform. Preserve arrow contrast. Place drapes, trunks and housings behind play. Keep spring motion, ledge boundaries, moving parts and hit detection authored separately. Repeat only if the asset improves readability or saves work. Review provenance and [release obligations](development.md#release-obligations) before sharing.
