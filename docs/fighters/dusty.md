# Dusty, the tumbleweed stunt double

[Roster](../game-plan.md#meet-the-performers) · [Movement](../game-plan.md#fighter-specific-jumps) · [Controls](README.md#reading-the-move-lists)

Dusty has performed nearly every dangerous stunt in the show. He'd settle for seeing his name spelled right once. Give him a gravelly Western drawl and a deadpan delivery. After a spectacular crash, let the dust settle before he says, “Well, that tickled.”

**Appearance.** A golden-brown tumbleweed with enormous expressive eyebrows, oversized red cowboy boots, a battered stunt helmet and a tiny red neckerchief. Let the eyebrows do the acting. Keep the red boots easy to track through a roll and a descending kick.

**At the show.** Dusty and his best friend Boingo keep daring each other into bigger stunts and forgetting who's supposed to catch whom. The one time Dusty gets top billing, it's for a high-wire routine Swoop created. Swoop wants the credit for inventing it. Dusty wants someone to notice who fills in when a performer gets hurt.

**How he plays.** Excellent ground acceleration, a naturally small body and two air jumps help Dusty get close. His strongest angles are downward. His low weight makes a missed approach dangerous. Watch the height of the next swing, roll under it and vault over the rival before dropping a boot behind them.

## Starting balance

Compare movement with Ruckus at 100%. Measure distances in Ruckus widths and heights. One second is 60 simulation ticks. The move lists give damage before combo scaling. Charged attacks show the range from earliest release to full charge.

| Attribute | Relative to Ruckus |
| --- | ---: |
| Weight | 82% |
| Running speed | 135% |
| Acceleration | 160% |
| Air steering | 110% |
| Jump height | 95% |

Dusty has two air jumps. His quick start lets him slip under a high attack, but turning around costs momentum and his low weight makes a bad read dangerous near the edge.

## Roll With It

Sprinting automatically tucks Dusty into a roll. His vulnerable area shrinks to 60% of his standing height, so a sufficiently high strike passes overhead. He gains no invincibility. Low attacks, grabs and floor hazards still connect. Dusty can jump or attack directly out of the roll. Reversing direction costs 25% of his current speed.

**Reading the roll.** Keep the helmet low and the boots tucked in. Give the sprint a continuous rolling sound so players can distinguish it from a [defensive roll](../game-plan.md#dodge-timing-and-fatigue). Measure contact against the gameplay plane even when a twig or the tip of a boot swings toward the camera.

## Ground and aerial attacks

| Slot | Input | Move | Damage | What Dusty does | How to respond |
| --- | --- | --- | --- | --- | --- |
| 01 | Ground X | Boot Camp | 8% | Alternate two quick kicks, then strike with both boots hard enough to scatter Dusty into twigs for a moment. | Guard through the double kick. |
| 02 | Ground side X | High Noon | 9% | Strike a Western showdown pose, then shoot one oversized cowboy boot straight ahead with surprising reach. | Watch the planted boot and jump over the extension. |
| 03 | Ground up X | Hat Trick | 7% | Spring the helmet straight up with both eyebrows, hit the rival overhead and catch it back on his head. | Drift away from the helmet's upward path. |
| 04 | Ground down X | Brush Off | 5% | Flatten into a spinning bundle of twigs and sweep both boots across a rival's ankles. | Hop over the sweep. |
| 05 | Air X | Thornado | 8% | Spin rapidly with both boots extended for several small hits in every direction. | Stay beyond the boots until the last hit. |
| 06 | Air side X | Flying Cowboy | 10% | Dropkick horizontally with both boots. Launch the rival sideways and recoil slightly backward. | Change height to avoid the boots and watch where Dusty lands. |
| 07 | Air up X | Spur of the Moment | 6% | Flip upside down and kick upward three times to set up an aerial follow-up. | Steer away from the third kick. |
| 08 | Air down X | Boots First | 13% | Plunge boots-first. A hit bounces Dusty up one character height. Precise contact also delivers a powerful meteor. | Shield to stop the bounce or move aside and catch him pulling free. |

**Multiple hits.** Boot Camp deals 2% with each quick kick and 4% with the double kick. Thornado hits four times for 2% each. Spur of the Moment hits three times for 2% each.

### Boots First landing rules

| Outcome | What happens to Dusty |
| --- | --- |
| Clean hit | Bounce one Ruckus height. Keep the remaining air jumps and recovery special exactly as they were before impact. |
| Shield contact | No bounce. Recover for 20 frames, about a third of a second. |
| Miss into solid ground | Stay buried for 30 frames (half a second) with only the boots showing. |
| Miss over open air | Continue falling normally. |

**At the edge.** To reach an opponent hanging from a ledge, Dusty must move offstage under the shared [ledge rules](../game-plan.md#ledge-interactions). Missing Boots First over open air leaves him falling. Save a jump or Emergency Ejection for the trip back.

## Four specials

| Slot | Input | Move | Damage | What Dusty does | How to respond |
| --- | --- | --- | --- | --- | --- |
| 09 | Neutral B | Dust Devil | 8% | Spin in place. A miniature whirlwind pulls nearby rivals inward before both boots kick them away. | Stay beyond the pull and approach after the kick. |
| 10 | Side B | Stunt Double | 12% | Roll toward the nearest eligible rival ahead within two character widths. Vault overhead and kick down from behind. A precise kick delivers a meteor. A miss costs 30 frames of recovery. | Back away, intercept Dusty in the air, shield or parry the descending kick. |
| 11 | Up B | Emergency Ejection | 0% | Giant springs pop out of both boots and propel Dusty upward. Sometimes the helmet hangs in the air for a beat before catching up. | Track the boots to anticipate where Dusty will land. |
| 12 | Down B | Take Two | 14% | Collapse into a pile of twigs. A strike during the counter window triggers a quick reassembly behind the attacker and a spinning double-boot kick. | Grab through the counter or wait for the window to close. |

### Stunt Double targeting

Select the nearest eligible opponent ahead, including one exactly two Ruckus widths away. Skip invincible opponents. Shielding opponents remain eligible. The vault preserves however many air jumps Dusty has left, including zero.

Resolve defense again when the kick reaches the opponent. A shield can block it, and a correctly timed [directional parry](../game-plan.md#directional-parries) can deflect it. Resolve [attack clashes](../game-plan.md#attack-clashes) before the kick. A confirmed interception cancels the descent attack.

**Example.** An invincible rival stands one width ahead. A shielding rival stands two widths ahead. Dusty vaults over the shielding rival. If they release the shield early, the kick can land. If both rivals are out of reach, Dusty rolls past and stumbles for 30 ticks (half a second).

## Charged attacks

| Slot | Input | Move | Damage | What Dusty does | How to respond |
| --- | --- | --- | --- | --- | --- |
| 13 | Hold X | Dust to Dust | 10–19% | Compress into a tiny ball, then burst into an enormous spinning tumbleweed and launch nearby rivals diagonally upward. | Back away when the twigs draw inward. |
| 14 | Hold side X | Into the Sunset | 12–23% | Plant one boot firmly and extend the other in an absurdly long horizontal kick. Dusty's strongest sideways finisher. | Jump the kick or get behind the planted boot. |
| 15 | Hold up X | Boot Hill | 11–21% | Briefly burrow beneath the floor, then erupt with both boots extended to launch rivals overhead. | Move away from the spot where Dusty disappears. |
| 16 | Hold down X | Stampede | 10–18% | Stomp rapidly to send miniature dust tornadoes along the ground in opposite directions. | Jump over the approaching tornado. |

## Throws

Use the shared [grab break window](../game-plan.md#invincibility-and-armor) before release. Give the boots and eyebrows a distinct pose for each direction.

| Slot | Input | Move | Damage | What Dusty does | How to respond |
| --- | --- | --- | --- | --- | --- |
| 17 | LB then forward | Saddle Up | 8% | Hoist the rival onto his back like a rodeo rider, then buck them forward. | Watch the direction Dusty faces before the buck. |
| 18 | LB then back | Back in the Saddle | 10% | Roll under the rival, catch them with both boots and catapult them backward. | Expect a launch toward the edge behind Dusty. |
| 19 | LB then up | High Horse | 7% | Stay planted as the springs in both boots launch the rival upward. | Steer away from Dusty's follow-up as you rise. |
| 20 | LB then down | Face Plant | 6% | Spin the rival around rodeo-style and plant them face-first in the floor. A small bounce sets up a possible follow-up. | Look for the first chance to escape after the bounce. |

## Dash attack and ultimate

| Slot | Input | Move | Damage | What Dusty does | How to respond |
| --- | --- | --- | --- | --- | --- |
| 21 | Dash X | Rolling Thunder | 9 or 12% | Accelerate into an exaggerated tumbleweed roll, collect harmless debris and burst outward with a powerful kick. | Watch the boots emerge and shield the kick. The debris is harmless. |
| 22 | RB + X + B | The Greatest Stunt Never Credited | 30% | Race through a collapsing Western movie set, jump through a giant stunt hoop and land boots-first to send out a finishing shockwave. | Follow the warnings, move into a marked opening and watch for the landing. |

### Rolling Thunder

Start the dash attack after 30 uninterrupted sprint frames (half a second) to deal 12% instead of 9%. A full-speed miss takes 24 frames to recover. Check the sprint duration as the attack starts. A break in the sprint resets the count.

### The Greatest Stunt Never Credited

Give opponents a full second of warning. Facades drop at 1, 1.5 and 2 seconds, each dealing 4% once per rival. Only the finishing shockwave delivers major knockback. It deals 18%, bringing the maximum to 30% per rival. A player who avoids one collapse takes at most 26%.

A miniature Western movie set rises across the arena. Mark the footprint of each falling wooden facade and show exactly where its openings will land. Dusty races across the set, narrowly dodging each collapse. Opponents can line up with the openings to escape. Dusty sails through a huge stunt hoop and lands on both boots, sending a powerful shockwave across the floor.

A director's clapperboard snaps shut. **STUNT PERFORMED BY: UNKNOWN** fills the credit line. Dusty stares silently into the camera.

Ruckus announces, “Absolutely incredible! Somebody really ought to learn that guy's name.” Keep the arena in view and opponents in control. Use the [short presentation](../game-plan.md#cast-relationships-and-character-pages) during multiplayer, with the same warnings and combat timing. Follow the [shared ultimate rules](../game-plan.md#combat), including the Ranked restriction.

## Four enhanced specials

Hold RB with the matching B input to spend one [Showmanship segment](README.md#spending-showmanship) when the move starts. With less than one segment Dusty performs the base move and keeps his meter.

| Base | Enhancement | How to respond |
| --- | --- | --- |
| 09 · Dust Devil | **Prairie Cyclone** pulls from 40% farther away. The finishing kick and damage stay the same. | Back away earlier or wait for the boots to come down. |
| 10 · Stunt Double | **Double Feature** can reach a rival 2.75 widths away. Dusty can adjust his landing once in midair. The same targeting rules and 30-frame miss penalty apply. | Intercept the vault or save a shield or parry for the descending kick. |
| 11 · Emergency Ejection | **Sky High** rises 30% higher with limited horizontal steering. The helmet follows under a ridiculously small parachute. | Track Dusty's boots as he steers. The helmet is harmless. |
| 12 · Take Two | **Third Time Lucky** adds two frames to the counter window. A successful counter launches with 15% more knockback. | Grab Dusty in the twig pile or delay the strike for two more frames. |

| Special | Base | Enhanced |
| --- | --- | --- |
| Dust Devil | Pull within 1.5 widths | Pull within 2.1 widths |
| Stunt Double | Vault within 2 widths | Vault within 2.75 widths and adjust the landing by half a width once |
| Emergency Ejection | Rise 3 heights | Rise 3.9 heights with limited steering |
| Take Two | Counter for 8 frames | Counter for 10 frames with 15% extra knockback |

Missing either counter leaves Dusty vulnerable for 28 frames. Both versions deal 14% on success.

## Character performance

Follow the [shared taunt rules](README.md#spending-showmanship). Each gag has 48 frames to land. Keep the props harmless. Give the poster large lettering and put the reward on its own line.

| D-pad | Taunt | Finish pose |
| --- | --- | --- |
| Up | Wanted | Unfurl a poster of himself reading “WANTED / NAME UNKNOWN / REWARD $0.25.” Squint at the amount. “That's gone up.” |
| Right | Occupational Hazard | Shake a horseshoe, a cactus and an impossibly large wagon wheel out of one boot. |
| Down | Somewhere to Sit | Settle proudly into a director's chair. Notice **EXTRA** on the back. Let both eyebrows slowly droop. |
| Left | High Noon | Stare down a much smaller tumbleweed. A breeze carries it away. “Thought so.” |

High Noon shares its name with the side attack. Keep both boots planted during the taunt so the little tumbleweed signals the joke immediately.

- **Entrance.** Crash through a wooden movie-set wall, roll across the stage and casually straighten the neckerchief.
- **Idle.** Pick loose twigs out of the tangle. Occasionally pull out a household object and give it a puzzled look.
- **Victory.** Stand proudly as the movie credits roll. Scan the last few names in vain. “Every. Single. Time.”
- **Defeat.** Lie flattened beneath the helmet. Raise one boot. “Ready for another take.”

## Prototype and open decisions

The [fighter data](../../data/fighters/dusty.json) records the starting attributes, damage, distances and timings. The [headless simulation](../../game/simulation/dusty.gd) and [tests](../../game/tests/dusty.gd) measure low contact relative to Dusty's own standing height. His absolute dimensions still need a playable model.

**Ultimate trial.** Allow half a second after the last collapse for the hoop jump, putting the shockwave at 2.5 seconds. This gap is provisional. The prototype checks each impact on a single tick using supplied contacts. The openings protect against the falling facade only. Try separate warnings for the final shockwave.

**Timing to try.** Check targets at the vault point. Break exact distance ties by lower player slot. Apply the 30-frame miss penalty both when there is no target and when the kick lands on empty ground. Shield and parry contacts use their own defense rules. For Boots First, a clean hit on the landing tick gives the bounce. Test whether the height and timing feel fair in a crowd.

**Enhancement trial.** Double Feature takes the first left or right steering command while airborne. An interruption, kick contact or landing on that tick takes priority. Grabs and floor hazards still connect throughout the twig pose. Physical movement, counter positioning, full combat integration, animation and sound still need playable implementations.

## Controller exercises

1. Repeat the same high swing against a standing Dusty and a sprinting Dusty. Then try a low sweep, grab and floor hazard. Turn around, jump and attack from the roll to check responsiveness.
2. Roll toward a rival who steps out of reach. Watch for the stumble. Repeat with a rival who jumps into the vault and interrupts the kick.
3. Line up two rivals, swap their distances and try the vault from both directions. Test a crowded landing with eight players and the camera zoomed out.
4. Strike the twig pile early, on time and late. Try a grab. Check where Dusty reappears when the attacker has their back to a wall or ledge.
5. Use Emergency Ejection twice with the same inputs. Verify that the helmet gag leaves the recovery path unchanged.
6. Try Stunt Double with zero, one and two unused air jumps. Have the target hold a shield, release it early, then parry. Compare the result with a rival standing just outside the two-width limit.
7. Aim Boots First at an airborne rival, a rival about to land, an empty platform and open air. Check that only floor misses bury Dusty and only a precise hit sends the rival downward.
8. Spend both jumps and Emergency Ejection, then land Boots First on a rival. Verify that the bounce restores no resources. Repeat against a shield and check that the 20-frame penalty does not turn into a burial.
9. Try the ultimate with eight players. Stand one rival inside a marked opening and one just outside. Move another into the shockwave late. Check for one launch each and keep the clapperboard clear of live play.
10. Try Double Feature at exactly 2.75 widths and just beyond it. Adjust left, then right. Repeat with the stick held from takeoff and check whether the turn feels intentional.
11. Compare both whirlwinds at the edge of the pull. Track the boots through both recovery arcs. Strike during each extra counter frame and try a grab at the same time in a separate attempt.
12. Try all four taunts in a crowd. Check that the reward is legible, that the wagon wheel never looks dangerous and that viewers can distinguish the High Noon taunt from the kick.
13. Start Rolling Thunder after 29 and 30 sprint frames. Compare the damage, miss at full speed and check when Dusty can shield again. Reverse direction during a separate sprint and measure the speed loss.
14. Dodge one facade, all three and then the shockwave. Check the damage after each run. Watch for enough time to see Dusty clear the hoop before the final impact.
