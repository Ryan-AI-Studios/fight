# The Stunt Rig

[Art comparison](../../art/concepts/stunt-rig/README.md) · [Starting dimensions and timings](../../data/arenas/stunt-rig.json) · [Ruckus versus Gus](../fighters/README.md#springboard-reversal) · [Full game plan](../game-plan.md#arenas-and-items)

**Confirmed.** Use [A · Big Top Backstage](../../art/concepts/stunt-rig/a-backstage.png). The Stunt Rig is the first arena. Party includes moving pads, breakaway ledges and a swinging padded bag, each configurable. Every fighter can tilt the board by landing on an end. Ruckus can also shove it, and Gus wins simultaneous contact. The mechanical bull is the first Arcade Tour boss. Dimensions, timings, music and detailed choreography below are playtest proposals.

**What a player should learn.** Look at the arrow before landing on a springboard. An experienced player can win by changing where a rival expects to land. Someone who has never touched the controls can still see why a giant stone man just launched himself out of the ring.

## Floor plan

The center of the deck is (0, 0). Right and up are positive. A standing Ruckus is 100 units tall. Visual depth has no effect on X/Y collisions. The [data file](../../data/arenas/stunt-rig.json) supplies the proposed values for a blockout made of simple shapes.

| Part | Starting shape | Reason |
| --- | --- | --- |
| Main deck | X −900 to +900 at Y 0. Outer faces descend 110. | Both ends can be grabbed and used for wall jumps. Keep space below the lip clear of decorative collisions. |
| Upper pads | Centers at X ±520, Y 155. Each is 350 wide. | Jump through from below, stand on top or drop through. Only the main deck has grabbable ledges. |
| Board | X −180 to +180. A narrow center from −25 to +25 holds the pivot. | Each outer half can carry several fighters. Keep the pivot walkable and the arrow visible below their feet. |
| Blast zones | X ±1575, top +1000, bottom −625. | Test separately from the camera. Zooming out never changes who survives. |
| Opening marks | Add pairs at X ±265, ±430, ±595 and ±760, all on the deck. | Start near the middle for a duel. Mirror the first unpaired mark on alternate rounds for odd player counts. |

For teams, spread allies so a single opening hit cannot catch a whole team. Check for overlap with the widest fighter. On respawn, start the steerable platform above a solid mark away from opponents, warnings and the board when possible. Allow an early drop and release the fighter automatically at three seconds. Test a crowded return with the bag swinging and both ledges broken. Follow the [versus respawn rules](../game-plan.md#respawning-in-versus-play).

| Layout | Terrain and rules | First test |
| --- | --- | --- |
| Party | Center board, two vertically moving pads, marked breakaway sections and a swinging padded bag. | Start with just the board. Add movement, breakage and the bag separately so the cause of a missed return stays clear. |
| Competitive | Same deck, short outer walls and two fixed pads. Protect all surfaces. Remove the board and scripted events. | A sweep, dodge, wall jump, recovery and ordinary upward slam should work consistently. Keep Ranked locked. Allow custom destruction and hazard settings in private play. |
| Flat | One solid deck with two recoverable edges. Remove the pads, board, bag and breakage. | Compare Make Way and Ground Slam without prop contact. Ultimate availability follows the match preset. |

Turning all hazards off removes shared props and scripted events and parks the pads. In custom Party rules, expose separate switches for pad motion, bag swings and breakaway ledges. The scripted-event master parks both the pads and bag. The destruction master protects all surfaces. Switching off one hazard leaves the board available until shared props are disabled. Flat always keeps its structure.

## The springboard

Give the raised end a bright arrow, a stripe pattern and a mechanical click. Use a thin flat gameplay surface at deck height. Animate tilt around the pivot in 3D. Show the current rider zone on the deck trim so the apparent slope cannot hide the true boundary.

1. **Ready.** The right end starts armed. A fighter's foot-center X determines the zone. Both pivot boundaries count as center. The initial arrow can alternate in rematches if the right side shows a measurable advantage.
2. **Change sides.** Ruckus's Make Way touching the center swaps the active end once and consumes that shove. For every fighter, landing from a jump on an outer half depresses that half and raises the opposite one. Walking across preserves the setting. Opposing equal landings on one tick leave the arrow alone. Ruckus keeps the faster option of shoving the pivot without jumping.
3. **Launch.** Read the arrow at the start of the impact tick. A slam takes priority over same-tick changes. Send riders on the marked end sideways, each once, with the board damage from [Ground Slam](../fighters/granite-gus.md). A grounded pivot occupant is safe. A jump clears the effect. A shield blocks an ordinary strike. Try requiring riders to leave the moving board to avoid its launch.
4. **Reset.** Compress for 45 ticks with the arrow folded away. During that time no flip or second prop launch can occur. A new slam on the inactive surface behaves like an ordinary deck hit. Restore the previous active side and click once.

**Scoring example.** Gus starts on the left. Ruckus's shove on frame 22 connects on 29 and points the board left. Gus's slam on 30 sends Gus out. Ruckus gets +1 and Gus −1 in a timed match. A shove started on 23 connects on 30, so the old arrow wins. See [timing examples](../fighters/README.md#springboard-reversal). If another fighter hits Gus before the bag knocks him out, apply the [five-second credit rule](../game-plan.md#knockout-credit) to the new hit.

## Party events

**Twin hoists.** In an eight-second cycle both pads start at Y 155. Over two seconds the left rises to 250 while the right stays put. Over the next two seconds the left returns. Repeat on the right. Ease in and out using a fixed table indexed by simulation tick. Motion carries standing fighters. Jumping and dropping through release them. Leave the center and ledges open.

**Missed cue.** Twenty seconds after the bell a stagehand accidentally releases a padded rehearsal bag. A striped shadow and two drum taps give 90 ticks of warning on one side. It sweeps from X −700 to −230 across the lower lane over 60 ticks, for 8% and a modest inward launch. Mirror the next pass 24 seconds after the previous warning started. Jump, shield or stand outside the marked lane. One hit per fighter per pass. The bag never flips the board. Skip a pass when that side has a pending collapse. Show no warning for a skipped pass.

**Breakaway set.** With destruction enabled, try two heavy impacts to break an outer deck panel beyond X ±790 or an upper pad. A first strike cracks it. A second starts 60 ticks of striped warning and a descending whistle, then removes it for 360 ticks. Anyone hanging there drops with their remaining recovery resources. Expose a new grabbable lip on the intact deck. Keep the central deck and board foundation protected. A missing pad follows its scheduled path while invisible. Outline the returning surface for the last 60 ticks. Restore under descending feet without trapping anyone, with warning before a temporary lip moves. If the wall switch is on, let its decorative facing fall away to shorten the wall-jump surface while preserving the lip. Scenery breakage sends a painted moon rolling away in the background.

**Keep for replay.** Save tick, rules, rider slots, active side, last reversing player, board reset time, pad phase, each section's damage and timers, bag pass and hit slots. Derive scenery animation from that state. Play the click, applause and Max's line once per confirmed event. Rewind seven ticks over a reversal, occupied lip failure and simultaneous ring-outs. Compare score, launch, floor state and remaining jumps.

## Life behind the ring

The crew rehearses for the public big top. A small stagehand slowly winds a crank in the wrong direction. Once the first reversal happens, two assistants turn their instruction sheet upside down. After a third, the parked bull quietly backs away from the board. Give Max a chance to say “We practiced this. Apparently in reverse.” Keep the crew below the fighters' feet or beyond the edges. During the Tour boss introduction, wheel the bull from its parked position into the arena.

Keep the foreground deck bright against a quieter background. Use A's canvas and pulleys. Test B's high-contrast deck trim for readability. Dim the lower ring so nobody tries to land on it. At eight-player zoom, check that the arrow, exposed lips, all player markers and a falling rival remain legible. Reduce motion by locking camera roll, muting background movement and replacing flashes with held poses. All gameplay warnings need both shape and sound.

## Music and sound

**Working cue · One More Rehearsal.** Write an original 136 BPM, 4/4 circus swing in B-flat. A plucked bass and brushed snare carry the first eight bars. A muted trumpet asks a rising three-note question, and a bass clarinet answers an octave lower. Give Ruckus a woodblock pickup and Gus a low brass response. Drop the brass for four bars before the loop returns. Try 64 bars, about 113 seconds, with a clean cut back to the first beat.

Party adds handclaps and calliope. Competitive and Flat keep the pulse and a lighter melody. The bull replaces the snare with hoof rhythms, then drops the rhythm during the real two-scrape warning. Reserve the board click, panel whistle and warning taps for gameplay. Duck music for those sounds. Unmute commentary last. Never time a collision to the audio clock.

## Arcade Tour · Six-minute stop

| Beat | Target | Player decision |
| --- | --- | --- |
| Loading dock | 75 seconds | Scroll past scenery carts. Shield a padded performer's rush, grab a blocking partner or dodge around both. |
| Rehearsal | 45 seconds | Land on a board end to set its arrow, then launch a dummy through a paper star. Give every fighter a floor switch to trigger the rehearsal launch. |
| Mechanical bull | 180 seconds | Redirect a charge, attack during the opening and score a ring-out. |
| Encore and reward | 60 seconds | Optional timed challenge to hit three paper stars. Try a choice between a one-use bounce on the next stop and a movement perk. Keep upgrades inside this run. |

**Bull routine.** The bull picks a target, scrapes twice over 90 ticks and locks its direction on the second scrape. Show hoofprints along the crossing. It takes 60 ticks to cross the deck. A board arrow pointing back toward its entry side throws it through a breakaway backdrop, leaving it dazed for 120 ticks. Otherwise it brakes at the far end and exposes its back for 45 ticks. Normal hits build damage and can launch it out either way. The rigging puzzle speeds up the fight. Leave the bag parked and the deck intact during this introduction. If the board is resetting, delay the next warning until it is ready.

| Players | Variation |
| --- | --- |
| 1 | Give the target time to tilt the board and jump clear alone. |
| 2 | Show the chosen target's symbol. One can bait while the other tilts the board. |
| 3 | A helper tries to reset the board between charges. Interrupt it or wait and flip again. |
| 4 | Add a rolling foam barrier on one escape route. Telegraph its path and preserve a second route for a rescue. |

Keep the existing two-second rescue and shared continues. Adjust only the next attack when the active group shrinks. Check that a single survivor can complete every required step. Carry the board trick forward into Max's Cheater phase on routes that visited this venue.

## Build order and acceptance

1. Test the bare deck, two edges and board first. With the audio off, ask two new players which rider will fly and why. Replay the four shove timings in the data file.
2. Compare fixed pads and Flat with identical damage and inputs. Make sure both fighters return from ordinary launches without spending meter. Recheck an above-deck hit and a protected ledge hang.
3. Add each Party event separately. Force the break and restore timers with up to eight riders. Check simultaneous contacts in reversed player order. A late shove cannot change an earlier launch.
4. On the laptop verify the widest camera, physical controllers, effects and target frame time. Then test the boss solo and with four players. Record which cues players missed before adding art detail.
