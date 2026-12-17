# Party challenges and cooperative modes

Use [Couch Party](game-plan.md#couch-party) for joining, rotation and controller assignment. The host can mix individual challenges into a [party playlist](game-plan.md#party-playlists-and-awards). Let players retry a favorite event directly.

## Twelve minigames

Target all twelve for launch. Give stage challenges simultaneous starts and opportunities to knock rivals off the course. The examples below are starting points for playtests. Keep a hazard-only survival option in the lineup.

| Event | Objective | First multiplayer test |
| --- | --- | --- |
| Human Cannonball | Fly through increasingly difficult targets. | Jostle for the best launch pad before takeoff. |
| The Floor Is Gone | Survive a collapsing arena. | Shove a rival onto a cracking panel, then race them to the remaining platform. |
| Hot Potato | Pass an unstable prop before its timer runs out. | Fight over routes across the stage while the holder tries to tag someone. |
| King of the Spotlight | Accumulate time inside a moving spotlight. | Knock rivals outside the light or off the edge to take control. |
| Springboard Showdown | Launch opponents through scoring hoops. | Reverse the board as a rival commits to a slam. |
| Bull in a Big Top | Survive the mechanical bull's increasingly unpredictable charges. | Dodge the bull and knock rivals into its path. Keep a readable warning before every charge. |
| Prop Panic | Deliver oversized props across obstacles. | Contest a narrow bridge while another player carries a piece of scenery. |
| Curtain Call | Race through a scrolling platform course. | Shove a rival off a moving platform or take a longer route over the crowd. |
| Stayin' Alive | Survive escalating enemy waves. | Share a small arena and cover each other's recoveries. |
| Copycat | Reproduce increasingly complex movement sequences. | Perform the same routine together and compare timing. |
| The Great Escape | Outrun a wall of collapsing scenery. | Knock a rival back while escaping, risking the time spent attacking. |
| Last Performer Standing | Survive randomized hazards without direct attacks. | Read the same stage warnings and compete for safe footing. |

**First prototype.** Use The Floor Is Gone at [The Stunt Rig](arenas/stunt-rig.md). Start two players on opposite ends of the same deck. Crack one panel and give it the usual visual and sound warning. Test whether the player who gets shoved off can catch the edge, jump back and reverse the situation. Repeat with four and eight players. Track how often the camera loses someone, how long anyone spends watching and whether the winner can survive by avoiding every fight.

## Obstacle races

Start up to eight racers together on the same course. They can contest a platform, interrupt an approach or throw someone into a swinging pendulum. After a grab escape or throw, prevent anyone from grabbing that racer for two seconds (120 ticks). Ordinary attacks still connect. This is a race rule. Test Gus throwing Ruckus toward the pendulum and Ruckus reversing the springboard on the return trip.

| Combat setting | Available actions |
| --- | --- |
| Peaceful | Movement and environmental hazards only |
| Mischief, the obstacle-course default | Shoves, grabs, throws and a limited selection of attacks |
| Full Chaos | Complete fighter movesets and environmental interactions |

### Falls and off-screen racers

| Situation | Result |
| --- | --- |
| Ordinary fall with a usable checkpoint | Return to the last checkpoint after two seconds (120 ticks). Give brief protection and preserve completed sections. |
| Racer too far off screen, including a return point left far behind | Immediately put the racer on safe footing near the back of the visible group. Add three seconds to their finishing time. Preserve progress and skip the respawn wait. |
| Optional moving boundary catches a racer | Use checkpoint recovery or elimination according to the selected rules. Reserve elimination for the explicit survival variant. |

A player can trail the pack without falling. Add three seconds once per incident and show the change on their clock. A return must avoid active hazards and cannot count as crossing the finish. Avoid charging a penalty on top of a boundary ruling for the same incident.

For the prototype, use a common course position to decide who has fallen too far behind. All peers use the same value. A different screen shape, spectator camera or dramatic zoom cannot change someone's result. Test a racer who catches up and falls behind again. Repeat after correcting a late online input.

### Race standings and collectibles

Rank racers by elapsed time plus three seconds for each off-screen return, minus one second per golden ticket. Compare simulation ticks before rounding for display. Show the raw time, adjustments and final time so players can see how Gus won despite crossing last.

| Finish order | Elapsed | Penalty | Adjusted | Place |
| --- | ---: | ---: | ---: | ---: |
| Ruckus | 60 s | +6 s | 66 s | 3 |
| Max | 62 s | +3 s | 65 s | 2 |
| Gus | 63 s | 0 s | 63 s | 1 |

Offer optional pickups on risky routes. Golden tickets shave a second off the clock. Spring boots temporarily increase jump height. A golden glove strengthens the next shove. A safety net prevents one fall penalty. A spotlight token briefly increases speed. Disable gameplay and scoring bonuses in standardized time trials. Decide whether the safety net also covers a trailing racer.

### Course assembly

Combine handcrafted sections using a reproducible seed. Test rotating platforms, swinging pendulums, collapsing bridges, conveyor belts, springboards, moving walls, disappearing platforms, launch cannons, rolling circus props and mechanical bulls. Place checkpoints at regular intervals. Check every section and transition with the least mobile fighter. Also test eight simultaneous arrivals at a narrow exit.

**Routes.** Give racers a longer safe path, a shorter technical path and a risky shortcut with opportunities for sabotage. Every fighter needs at least one viable path. Try a lower bridge with solid footing, a series of jumps over moving pads and a launch cannon aimed through the pendulum's arc. Check that faster routes rejoin without trapping the slowest racer off screen.

**Interactive obstacles.** Players can reverse conveyors and rotating platforms, activate swings, retract bridges temporarily, open alternate routes, redirect cannons and trigger collapsing platforms. Show a warning before the change and a cooldown before reuse. Test two racers trying to operate the same switch on consecutive ticks.

| Format | Target duration |
| --- | --- |
| Sprint | 30–60 seconds |
| Standard | 1–2 minutes |
| Marathon | 3–5 minutes |
| Endless | Until elimination |

### The Gauntlet

Run an obstacle championship with [playlist scoring](game-plan.md#party-playlists-and-awards). Start with an opening race, collapsing platform survival, team prop delivery, mechanical bull elimination and a final combat race. Max calls out the standings between rounds.

### Heckler Mode

With this optional party rule, eliminated players can activate designated hazards, drop harmless distractions, trigger moving platforms, vote on temporary rules or cheer. Apply cooldowns and targeting restrictions. Keep Heckler Mode disabled in competitive play. Test several spectators trying to target the same leader.

### Minigame records

Track fastest times, longest survival, high scores, opponents knocked off, fewest falls and cooperative scores. Show personal and friends' records, plus global rankings where appropriate. Require standardized rules for official results. Compare only equivalent course layouts and rules. Include time penalties in the final result. Show the leading result on each [course record panel](workshop.md#course-records).

**Ghost races.** Race against a personal best, a friend's run, a developer time, a verified world-record run, another leaderboard recording or the previous attempt. Draw ghosts translucently. They cannot collide, trigger switches, take pickups, obstruct a racer or affect the camera. Match the gameplay revision, route and rules to the ghost recording. Offer checkpoint comparisons showing how far ahead or behind the player is. Use the [oldest-first tie rule](workshop.md#ranking-and-verification) when listing equal records.

### Course creator

Start with a [versioned course example](../data/courses/backstage-sprint.json). Use integer X/Y positions, 100 units per Ruckus, 60 ticks per second and local section coordinates. Join sections at the previous section's exit. Keep the ordered section IDs and seed with the recording. The sample is a layout for testing the format. Its completion time and traversability still need controller tests.

Target a controller-friendly public editor for a later update. Include grid snapping, platform paths, hazard timing, checkpoints, spawn points, switches, gravity zones and instant playtesting. Support local saving and sharing, with optional online sharing. Require a successful completion check before publication. Treat edited courses as new revisions for records and replays.

Let creators combine scenery, props, lighting, materials and music from all eight arena themes without external modeling tools. Provide a controller-friendly event-and-action editor. Start with a switch opening a door, a platform collapsing when three players stand on it, a conveyor reversing every five seconds, a checkpoint starting a hazard and five tickets opening a shortcut. Check the minimum player count before allowing a mandatory group switch to block a solo route.

### Community course browser

[The Workshop](workshop.md) lets players discover, play and rate other creators' courses directly in the game. Use a platform-independent course format so compatible releases can exchange creations where platform rules permit. Online sharing remains optional. Keep downloaded courses playable offline.

1. **Find a course.** Browse Featured, Popular This Week, Newest or developer-curated collections. Filter by supported player count. Show community ratings, difficulty, completion percentage and estimated completion time.
2. **Choose how to play.** Where [profile permissions](workshop.md#creator-profiles-and-privacy) allow, browse the creator's other courses. Otherwise keep the course accessible. Players can play the selected course, mark it as a favorite or download it for later. Show whether the installed revision supports the current group size.
3. **Rate the experience.** After a run, offer an optional course rating and a separate difficulty assessment. A hard course can still be excellent. Show the vote count alongside the rating. Provide a report action and a moderation process for flagged submissions.
4. **Play again.** Find saved courses in the offline library and keep the course revision with records and ghosts. An update must not silently change the course under an existing time trial.

**Ratings.** Use separate five-star quality and difficulty scales and optional [feedback tags](workshop.md#ratings-and-feedback). Allow one editable rating per account after a genuine attempt, including an unfinished run. Reject self-ratings. Test a new course with no votes, an edited rating, a four-player group browsing solo-only courses and an offline download.

**Naming decision.** Curtain Call also names [Ruckus's ultimate](fighters/ruckus.md). Choose a distinct name for the race before recording announcements.

## Brawls and survival

**Backstage Brawl.** One to four players fight through scrolling stages solo, locally or online. Reuse [Arcade Tour encounters](game-plan.md#the-stunt-rig-and-the-first-boss). Mix waves of comedic enemies, destructible scenery, interactive scenery, cooperative attacks, mini-bosses and final bosses. Offer selectable difficulty and score multipliers. Try a pair of players knocking a stagehand through a backdrop to open a shortcut.

**Boss Rush.** Face the Tour bosses consecutively. Offer a standard run, a one-life challenge, co-op, randomized order, time attack and enhanced boss variants. Test whether each entry gives enough warning to recognize the next boss before its first attack.

**The Never-Ending Show.** Increase pressure through enemy waves and stage hazards. Offer temporary upgrade choices after every fifth wave and a boss every tenth wave. On wave 10, defeat the boss before choosing the upgrade. Keep bonuses scoped to this run. Test waves 5, 10 and 15 and confirm a return to versus restores ordinary fighter attributes.

## Max's Mad Rules

Max periodically announces temporary rule changes. Let players disable individual modifiers. Start with low gravity, giant fighters, tiny fighters, reversed movement, extra jumps, slippery floors, accelerated movement, unlimited Showmanship, sudden stage destruction and transforming everyone into the same randomly selected fighter.

Test that a disabled rule never appears. Check a transformation with eight players sharing the same fighter. Preserve slot identity and restore the original selections when the effect ends. Decide the warning, duration, overlap and restoration rules before balancing combinations.

## Party boss battles

| Format | Human slots at full capacity | Boss control |
| --- | --- | --- |
| Seven challengers versus one boss | Eight including the boss player | A player controls an enhanced boss. |
| Eight challengers versus one boss | Eight challengers | The game controls the boss as a separate encounter actor. |

Scale boss health, knockback resistance, attack frequency and available abilities with challenger count. Keep attacks readable as more players join. Test how players finish the boss and how defeated teammates return.

**Performance test.** The AI format adds a ninth active combatant while keeping eight player inputs. Include boss decisions, cooldowns, damage and stage changes in replay snapshots. Compare a clean run with four to seven ticks of corrected inputs at 60 simulation ticks per second. Measure frame time, camera coverage and warning visibility separately from the eight-fighter versus test. The [four-player Arcade Tour](game-plan.md#arcade-tour) keeps its own limit.
