# The Greatest Showdown

**All rights reserved.** This public repository grants no additional permission to use the game code, artwork, data or documentation. See the [proprietary rights notice](LICENSE).

Ruckus is a disgruntled raccoon stagehand who accidentally becomes the biggest attraction in a traveling stunt show. Max, the ringmaster, has to narrate his own upstaging. In this original Godot platform fighter, up to eight friends share an arena and launch each other out of bounds. One to four players can take on Max in the Arcade Tour, mixing couch and online play.

The Steam launch target is 17 playable fighters including Max, eight arenas with three layouts each, ranked 1v1, and casual matchmaking. Private online lobbies let up to eight friends play across any mix of households, including four people on each of two PCs. Xbox follows Steam. Cross-play and cross-progression are long-term goals. The Epic Games Store, PlayStation, and Nintendo platforms are possible later releases.

**Play the prototype on Windows.** With Node 26 installed, double-click [Play.cmd](Play.cmd). Two local players can try Ruckus and Granite Gus with three actions each. See [controls and the springboard challenge](docs/framework.md). Online play and the full roster are planned.

Start with the [design brief](docs/design-brief.md), [full-game plan](docs/game-plan.md), and [glossary](GLOSSARY.md). The [decision records](docs/adr/) explain the major design commitments.

The approved character references are [Ruckus · The Rigger](art/concepts/ruckus/a-rigger.png), [Granite Gus · Living Mountain](art/concepts/granite-gus/b-mountain.png), and [Max · The Ringmaster](art/concepts/max/a-ringmaster.png). [The Showman](art/concepts/max/README.md) inspires the costume earned by beating [Max's three boss phases](docs/game-plan.md#the-finale-against-max).

The [first playable matchup](docs/game-plan.md#first-playable-matchup) pairs [Ruckus](docs/fighters/ruckus.md) with [Granite Gus](docs/fighters/granite-gus.md) at [The Stunt Rig](docs/arenas/stunt-rig.md). Both 22-move lists are approved as the starting balance. See the [matchup guide](docs/fighters/README.md) and [approved backstage setting](art/concepts/stunt-rig/a-backstage.png).

## Development

See the [target stack and verification](docs/dependencies.md#target-stack-and-verification), [parallel assignments](docs/development.md#parallel-assignments) and [optional WhiteBoard workflow](.agents/skills/whiteboard/SKILL.md).

Follow the [current work](.agents/skills/onboarding/references/Active.md), [upcoming work](.agents/skills/onboarding/references/Planned.md), [deferred items](.agents/skills/onboarding/references/Deferred.md) and [completed work](.agents/skills/onboarding/references/Archived.md). The [tooling guide](.agents/skills/tooling/SKILL.md) explains what to run in the cloud and on the laptop.

Start with the [repository onboarding skill](.agents/skills/onboarding/SKILL.md). The [roster](docs/game-plan.md#meet-the-performers) has written plans for 17 fighters. The newest playtest proposals cover [Madame Strings](docs/fighters/madame-strings.md), [Madame Shatter](docs/fighters/madame-shatter.md) and [Professor Ribbit](docs/fighters/professor-ribbit.md).

The approved [simulation architecture](docs/adr/0005-separate-simulation-from-presentation.md) keeps the 60 Hz gameplay clock independent of rendering. The commands below are for authorized project development.

Use the [cloud and laptop workflow](docs/development.md) and [dependency register](docs/dependencies.md). Run `node tools/verify.mjs --setup` once on Windows or Linux x64 with Node 26, then `node tools/verify.mjs`. OpenCode users can run `/fight-check`. GitHub Actions runs the same tests on main and pull requests.
