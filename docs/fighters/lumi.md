# Lumi, the lantern moth

[Roster](../game-plan.md#meet-the-performers) · [Movement](../game-plan.md#fighter-specific-jumps) · [Controls](../game-plan.md#controls)

**Appearance.** A small, fluffy golden moth with enormous lavender eyes, curled antennae and a glowing abdomen. Her oversized wings have scalloped edges. Folded together, they give her the silhouette of a vintage theater lamp.

**Performance.** Lumi is sweet, timid and quick to apologize. A scare can send a rival flying before she knows what happened. Give her a soft, slightly breathless voice that rises into a squeak when she panics.

> “Oh goodness! Are you okay? You went really far!”

She's terrified of the dark despite making her own light. Occasionally she spots her shadow, screams and takes a careful step away. The shadow takes the same step.

**At the show.** Lumi runs the follow spot and rehearses with her best friend Swoop each evening. In their [team celebration](swoop.md#cast-interactions), he invites her into the light for the last bow. Her [rival Slush](../game-plan.md#cast-rivalries) keeps freezing her equipment because her lamps melt him.

**How she plays.** Get above a rival and vary the moment you drop. Save a jump for the return trip. Lumi is extremely light, moves slowly on the ground and has little horizontal recovery. Against Lumi, get above her wings or step out of her landing warning. Missing a powerful dive leaves her exposed.

## Starting balance

Use Ruckus as the 100% reference. Lumi jumps slightly higher than Swoop but has less air steering. Her hover buys time above a rival. It leaves little room for a last-second course correction.

| Attribute | Relative to Ruckus |
| --- | ---: |
| Weight | 70% |
| Running speed | 80% |
| Ground acceleration | 95% |
| Air steering | 115% |
| Jump height | 115% |

Use Ruckus widths and heights for distances. One second is 60 simulation ticks. The move tables show damage before combo scaling, with charged attacks ranging from the earliest release to full charge. Read the separate effects below before adding up damage for a move.

## Night Light

Hold jump while descending to stop at the current height. Lumi can move sideways at **half her normal horizontal movement** and can still be hit. Release jump to fall and save the unused hover time. Holding jump while rising cannot start a hover.

| Resource | Starting supply | How to read it |
| --- | --- | --- |
| Hover | 1.5 seconds total, or 90 ticks at 60 ticks per second | The abdomen dims as hover time runs out. Keep her body outline visible even at zero. |
| Air jumps | Three, each reaching 55% of her own ground jump height | Three markings across her curled antennae show the jumps left. Extinguish one per jump. |

The two supplies are independent. Landing on solid ground restores both. Grabbing a ledge restores the [recovery special](../game-plan.md#fighter-specific-jumps) alone. A hit interrupts the hover. Its remaining time cannot protect her from the launch.

**Example.** Hover for 45 ticks, let go, then use one jump. Two antenna markings remain lit and the abdomen is at half glow. Hovering again for 45 ticks uses the remaining time. Lumi can still jump twice. A player watching the wings should be able to see when she starts falling again.

### Hover controls

Use the [shared jump bindings](../game-plan.md#controls). Like [Swoop](swoop.md#flight-controls), Lumi distinguishes a fresh press from a continuing hold.

| Input | What happens |
| --- | --- |
| Press jump in the air | Spend one available air jump. If all three are spent, holding the button can still start a hover on descent. |
| Hold jump through the apex | Begin hovering as soon as Lumi starts descending. |
| Release jump | Let Lumi fall. Save the remaining hover time. |
| Hold the optional, independently remappable Hover Only button | Hover on descent without spending a jump. |
| Attack during a hover | Start the aerial immediately and pause the hover timer. Keep jump held to resume on the first free descending frame if time remains. |

**Example.** With 45 ticks left, start Mothball and hold jump throughout the spin. Keep all 45 ticks through the attack and its recovery. Once Lumi is free and descending, the first resumed hover tick leaves 44. Releasing jump during the spin lets her fall instead.

## Ground and aerial attacks

Use the [shared inputs](README.md#reading-the-move-lists). Keep Lumi's reactions readable without extending the time before players can act.

| Slot | Input | Move | Damage | What Lumi does | How to respond |
| --- | --- | --- | --- | --- | --- |
| 01 | Ground X | Nervous Flutter | 6% | Give two frantic wing slaps, accidentally headbutt the rival and check whether they're okay. | Shield through the headbutt. |
| 02 | Ground side X | Light Touch | 7% | Extend one antenna and concentrate a burst of golden light at its tip. The tip delivers 20% more knockback. | Step inside the tip to soften the launch or duck the line of attack. |
| 03 | Ground up X | Reading Light | 8% | Snap the lampshade wings open overhead to launch a rival straight up. | Drift clear of the opening wings. |
| 04 | Ground down X | Pull Chain | 5% | Tug a decorative lamp chain. The wings snap shut across the rival's ankles and pop them slightly upward. | Hop over the sweep when the chain moves. |
| 05 | Air X | Mothball | 8% | Curl into a glowing ball of fluff. Flutter rapidly for four light hits around her body. | Wait just beyond the flutter and approach as the wings unfold. |
| 06 | Air side X | Lampshade Shuffle | 10% | Swing both folded wings sideways for a powerful horizontal strike. Recoil slightly backward. | Shield the swing and watch where the recoil carries her. |
| 07 | Air up X | Bug Light | 7% | Extend both antennae and form a short arc of golden energy overhead. | Stay above the tips until the arc fades. |
| 08 | Air down X | Falling Star | 15% | Fold both wings tight and plunge vertically like a falling lantern. The first five descent frames deliver a meteor. A separate landing burst deals 5%. | Leave the butterfly outline and clear the burst. A miss leaves Lumi vulnerable for 30 frames. |

Nervous Flutter deals 1% with each slap and 4% with the headbutt. Mothball hits four times for 2% each. Light Touch deals 7% across the antenna. Only the tip gets the 20% knockback bonus.

### Falling Star

Show the [butterfly warning](#butterfly-landing-warning) for 18 frames (0.3 seconds) before descent. The timing below starts when Lumi drops.

| Contact | Damage | Result |
| --- | ---: | --- |
| Direct hit on descent frames 1–5 | 15% | Meteor straight down. |
| Later direct hit | 15% | Ordinary dive hit without the meteor. |
| Landing burst | 5% | Reach 1.5 widths on either side of the landing point. Only rivals missed by the descent can take this hit. |

**Example.** The dive catches Gus on frame five. Zip stands a width from the landing point. Gus takes 15% and Zip takes 5%, even if Gus is still inside the burst. The burst needs a landing surface. After a miss, tiny stars orbit Lumi's antennae as she emerges dizzy for 30 frames. Keep the stars separate from the markings that count remaining jumps.

The attack itself grants no jumps or hover time. Only the [shared landing rule](../game-plan.md#fighter-specific-jumps) restores them. An opponent hanging from a ledge retains the [usual protection](../game-plan.md#ledge-interactions) against an onstage burst.

## Butterfly landing warning

When Lumi prepares a designated dive, project a golden pool of light with a butterfly outline onto the landing surface beneath her. Keep the scalloped wings recognizable at the widest camera distance and with effects reduced. An opponent can step out of the light before the dive.

The butterfly signals where Lumi will land. It deals no damage and never changes launch direction. [Max's Spotlight](max.md#approved-moves) is a circle that changes how Take a Bow launches a rival. Show both outlines when they overlap. Only the circle affects Max's move.

**Platform trial.** During preparation, use the nearest landable surface directly below Lumi. Recalculate when she moves or a platform breaks. A gap with no surface below has no floor marker. Clear the warning if the dive is interrupted. On the Stunt Rig, stand Max on the main deck and hover Lumi over a moving pad above him. Her butterfly should follow the pad while his circle stays on the deck.

## Four specials

| Slot | Input | Move | Damage | What Lumi does | How to respond |
| --- | --- | --- | --- | --- | --- |
| 09 | Neutral B | Paper Lantern | 10% | Place a floating lantern for four seconds. Press again to start a visible pulse before an explosion launches rivals upward. | Strike the lantern to destroy it or step clear during the pulse. |
| 10 | Side B | Moth to a Flame | 9% | Chase a light ahead and accidentally headbutt rivals along the way. Alternatively, fly toward her own nearby lantern and consume it on arrival for a small explosion. | Watch the line between Lumi and her lantern. Destroy it before she arrives or step away from the destination. |
| 11 | Up B | Emergency Lighting | 0% | Rocket toward an emergency light overhead, trailing golden sparks. Hug the light for a moment before realizing where she is. Strong vertical rise, limited steering and no invincibility. | Approach from the side and intercept her ascent. |
| 12 | Down B | Bump in the Night | 13% | Switch off the abdomen and hide beneath folded wings. A well-timed incoming strike prompts a scream and a defensive burst around Lumi. | Grab her through the counter or wait for the wings to reopen. |

Keep Bump in the Night's light local to Lumi. Show the edge of the burst without washing out other fighters or obscuring their inputs. The temporary blackout leaves her hover allowance intact.

### Paper Lantern in doubles

The lantern pulses for 12 frames before its 10% upward explosion. A teammate can set it in motion for a 4% contact hit. If Lumi reaches it with Moth to a Flame, the smaller arrival explosion deals 6% in place of the ordinary detonation.

Each Lumi can have one lantern at a time. It floats in place until a teammate strikes it toward a rival. The moving lantern becomes a hazard. Only its owner can request detonation, and opponents can destroy it even after a redirect. Each redirection leaves the original four-second expiry unchanged.

**Example.** Lumi places a lantern beside a platform. Two seconds later Swoop bats it across the deck. It has two seconds left. Lumi can trigger the upward explosion while it moves. A rival can step past it, knock it out during the pulse or bait Lumi into chasing it.

Keep teammate redirects enabled by default. A competitive preset can switch them off if playtests show a balance problem. With redirects off, a teammate's strike leaves the lantern alone. Opponents can still destroy it and the owner retains both special interactions. This setting is separate from friendly fire.

### Moth to a Flame targeting

Begin the windup on press. Release before the fourth held frame to headbutt. At four consecutive held frames, target Lumi's own lantern if it is within three widths. The ordinary headbutt travels two widths and deals 9%.

| Side B input | Flight |
| --- | --- |
| Tap | Fly forward with the headbutt even if a lantern is nearby. |
| Hold with a lantern in reach | Show a thin line connecting Lumi to her own lantern. Fly to its recorded location. Reaching the lantern consumes it and creates a small burst. |
| Hold without an available target | Use the ordinary forward headbutt. |
| Lantern destroyed during flight | Continue to its last recorded position. There is no arrival explosion. |

The connecting line is a targeting cue. It cannot hit anyone. Keep it visually distinct from the butterfly landing warning.

## Charged attacks

| Slot | Input | Move | Damage | What Lumi does | How to respond |
| --- | --- | --- | --- | --- | --- |
| 13 | Hold X | Power Surge | 10–19% | The abdomen swells with energy. A golden pulse erupts all around her and leaves every tuft of fluff standing on end. | Move out as the abdomen swells. |
| 14 | Hold side X | Floor Lamp | 12–22% | Swing an oversized vintage floor lamp like a baseball bat for her strongest sideways finish. | Hop over the swing or get behind her as she winds up. |
| 15 | Hold up X | Chandelier | 11–21% | An ornate chandelier unfolds overhead, hits several times and launches rivals vertically. | Drift off the center line as the arms unfold. |
| 16 | Hold down X | Lights Out | 9–18% | Slam both lampshade wings into the ground, sending small bursts of light along the floor in both directions. | Jump over the advancing light. |

## Throws

Use the [shared grab break window](../game-plan.md#invincibility-and-armor) before release.

| Slot | Input | Move | Damage | What Lumi does | How to respond |
| --- | --- | --- | --- | --- | --- |
| 17 | LB then forward | Free Hugs | 7% | Squeeze the rival a little too hard. Let go in a panic and fling them forward while apologizing. | Expect a launch toward the edge Lumi faces. |
| 18 | LB then back | Night Shift | 9% | Wrap the rival in both wings, spin around in confusion and fling them backward. | Watch the edge behind Lumi's starting position. |
| 19 | LB then up | Over the Moon | 8% | Balance the rival on a miniature lantern that rises rapidly and bursts, launching them upward. | Drift away from Lumi's next aerial. |
| 20 | LB then down | Tuck In | 6% | Lay the rival down gently, pull up a tiny blanket and flatten them with an enormous pillow. The bounce sets up a possible follow-up. | Watch for the first chance to escape after the bounce. |

## Dash attack and ultimate

| Slot | Input | Move | Damage | What Lumi does | How to respond |
| --- | --- | --- | --- | --- | --- |
| 21 | Dash X | Blind Panic | 9% | Spot her own shadow, squeeze her eyes shut and run straight into a rival. The accidental tackle launches diagonally upward. | Jump over the tackle. A miss leaves Lumi exposed for 22 frames. |
| 22 | RB + X + B | Please Leave a Light On | 30% | Three theatrical lamps drop onto butterfly warnings. An enormous chandelier crashes down and sends out a powerful golden shockwave. | Step clear of the marked locations and watch the chandelier for the final impact. |

### Please Leave a Light On

Give the arena a full second of warning. Space impacts half a second apart. Each lamp can hit a given opponent once. The final shockwave deals 18% and launches diagonally. A rival caught by every impact takes **30% maximum**.

| Elapsed time | Impact | Damage | Cumulative maximum |
| --- | --- | ---: | ---: |
| 1 second | First lamp | 4% | 4% |
| 1.5 seconds | Second lamp | 4% | 8% |
| 2 seconds | Third lamp | 4% | 12% |
| 2.5 seconds | Chandelier shockwave | 18% | 30% |

Briefly dim the scenery behind the arena. Lumi panics and tries every switch she can reach. Hundreds of decorative paper lanterns light up the background. Three enormous golden [butterfly warnings](#butterfly-landing-warning) mark where the theatrical lamps will land. Lumi hits one switch too many. A chandelier crashes down and a golden shockwave spreads across the stage.

Lumi emerges under a tiny bedside lamp. “There. That's much better.”

Ruckus replies, “And there goes our electricity budget.”

Keep fighters, platforms, warnings and the HUD fully visible. Preserve the three outlines and shockwave timing with effects reduced and during the [short multiplayer presentation](../game-plan.md#cast-relationships-and-character-pages). Follow the [shared ultimate rules](../game-plan.md#combat), including the Ranked restriction.

## Four enhanced specials

Hold RB with the corresponding B input. Spend one [Showmanship segment](README.md#spending-showmanship) at startup. With less than a segment, use the ordinary move and keep the meter.

| Base | Enhancement | How to respond |
| --- | --- | --- |
| 09 · Paper Lantern | **Lantern Festival** lasts six seconds and increases the detonation radius by 40%. Both versions share one lantern slot. | Strike the lantern during the warning pulse or leave the wider blast area. |
| 10 · Moth to a Flame | **Guiding Light** extends ordinary travel by 30% and lantern targeting range by 50%. Adjust direction slightly once during flight. | Watch for the adjustment. Destroying the target prevents its burst. |
| 11 · Emergency Lighting | **High Beams** rises 35% higher with better horizontal steering. Reaching the light creates a small damaging burst. Lumi remains vulnerable. | Intercept her before she reaches the light or wait outside the burst. |
| 12 · Bump in the Night | **Night Terror** adds two counter frames, increases the defensive burst radius by 35% and adds 15% knockback. | Grab through the counter or wait two more frames before striking. |

| Special | Base | Enhanced |
| --- | --- | --- |
| Paper Lantern | Lasts 4 seconds. A normal detonation deals 10% | Lasts 6 seconds. The 10% detonation covers a 40% larger radius |
| Moth to a Flame | Fly 2 widths or target a lantern within 3 widths | Fly 2.6 widths or target a lantern within 4.5 widths |
| Emergency Lighting | Rise 3.5 heights without dealing damage | Rise 4.725 heights. The arrival burst deals 6% |
| Bump in the Night | Counter for 8 frames | Counter for 10 frames with 35% more radius and 15% more knockback |

Both counters deal 13% on success. Missing either leaves Lumi vulnerable for 30 frames. Grabs still bypass the counter.

## Character performance

Follow the [shared taunt rules](README.md#spending-showmanship). Each direction commits Lumi for 48 frames. The props have no hitboxes. A successful [knockdown taunt](../game-plan.md#knockdown-taunts-and-counterplay) earns the usual Showmanship reward.

| D-pad | Taunt | Finish pose |
| --- | --- | --- |
| Up | Hello, Little Friend | A tiny firefly lands on an antenna. Lumi waves excitedly, sneezes it away and calls after it, “Oh! Sorry!” |
| Right | Shadow Boxing | Spot her shadow and square up in a surprisingly intimidating fighting stance. When it copies her, squeak and hide behind both wings. |
| Down | Emergency Blanket | Wrap up in a tiny blanket and peek out with enormous nervous eyes. The glow through the fabric turns the bundle into a little camping lantern. |
| Left | Extremely Sincere Apology | Offer the opponent a handwritten card. Hold it steady with **SORRY ABOUT THAT** in huge, uneven letters. |

**Reading the poses.** Give the firefly a pair of visible wings and let it land beyond the last antenna marking. Keep the three [jump markings](#night-light) easy to count. The blanket follows the brightness of Lumi's abdomen. It never places a Paper Lantern. Keep both feet planted in Shadow Boxing so the pose reads differently from the running tackle in Blind Panic.

- **Entrance.** A stagehand switches on a theatrical spotlight. Fly straight toward it, bump into the lamp and tumble onto the stage. Pop up as though the whole thing was planned. “I'm here! I'm okay!”
- **Idle.** Gently clean the antennae. Occasionally catch sight of a speck of dust in the glow and follow it with an eager little flutter.
- **Victory.** Accept the trophy in astonishment. Immediately offer the defeated opponent the other handle. “Are you sure? I thought we were just practicing!”
- **Defeat.** Curl into a tiny ball of fluff beneath the wings. The abdomen dims briefly. The little firefly from Hello, Little Friend returns and settles beside her.

### Cast interactions

Play these exchanges before the countdown. Let players skip them without changing starting positions, time, meter or movement resources.

**Facing Swoop.** The two friends usually rehearse together. When they win as teammates, use their [shared bow](swoop.md#cast-interactions).

| Speaker | Line |
| --- | --- |
| Lumi | “You'll go easy on me, right?” |
| Swoop | “Naturally. A true professional always exercises restraint.” |
| Lumi | “Oh, good!” |

Lumi turns toward him in relief and accidentally lights up his face. Every feather stands on end. Hold on Swoop's expression for a beat. Keep the light on him and leave the rest of the screen clear.

**Facing Slush.** Their [dispute over the stage lights](../game-plan.md#cast-rivalries) starts up again.

| Speaker | Line |
| --- | --- |
| Slush | “Dude, we talked about the heat.” |
| Lumi | “I'm trying! I can't turn myself off!” |
| Slush | “Then explain the switch.” |

Lumi looks down and discovers the tiny decorative chain from Pull Chain.

> Lumi whispers, “…Oh.”

## Prototype and open decisions

The [fighter data](../../data/fighters/lumi.json) sets jump height, hover allowance and dive recovery. The [headless simulation](../../game/simulation/lumi.gd) samples jump and Hover Only separately, checks antenna-tip contacts and resolves Falling Star. The [tests](../../game/tests/lumi.gd) replay interrupted hovers and corrected burst contacts and check the warning against Max's launch rules.

**Dive trial.** On simultaneous contact, give the direct strike priority for that rival. Apply the miss penalty only if neither part lands a hit. The caller supplies landing contact and filters burst candidates by height, defense and ledge protection. Shield response and launch strength need playable tests.

**Controls trial.** Give an accepted attack priority over a simultaneous jump. The light output is a percentage for the artist. The final brightness curve, markings, physical jump arcs, input bindings and animations need playable tests.

**Lantern trial.** If fewer than 13 ticks of lifetime remain, let the lantern expire quietly. A rival's strike on the explosion tick destroys it first. A moving lantern can hit each rival once during its lifetime. The stage supplies the redirect velocity and confirmed contacts. Test how clearly players can follow the moving pulse.

**Flight trial.** Record the target position at takeoff. A teammate can knock the lantern away before Lumi arrives. Only reaching that same lantern at the selected point triggers the small explosion. A replacement at the same spot cannot trigger it.

**Special and ultimate trials.** Pay for Lantern Festival on placement. Detonating or redirecting the lantern costs nothing extra. Keep the throw's miniature lantern and the ultimate's decorative lanterns separate from the player's Paper Lantern. The prototype checks each impact on one tick. Flight paths, launch distances and hit areas need tuning in a playable build.

## Controller exercises

1. Hold jump through the apex. Cross above a rival, pause and release. Compare travel at full stick deflection with and without hover. Repeat in both directions.
2. Reproduce the 45-tick example. Catch a ledge before landing and check that the remaining jumps and hover time stay spent until touchdown.
3. Approach from above and strike during the hover. Check that Lumi can be hit and that holding jump never cancels hitstun.
4. Put Lumi's butterfly over Max's circle. Remove the platform beneath her, then interrupt the dive. Check that the warning moves and clears without moving Max's circle.
5. With eight fighters and effects reduced, ask a spectator to count the lit markings and identify the landing surface. Repeat after the abdomen goes dark.
6. Try Mothball from a hover while holding jump, then while releasing it. Compare a fresh jump press with Hover Only when two jumps remain.
7. Hit two rivals in one Light Touch, one at the tip and one closer in. Check that only the rival at the tip gets extra knockback.
8. Dive through a rival onto a crowded platform. Keep the first rival inside the burst and put another just inside its edge. Check for one hit each, then repeat over open air. Miss both parts and count the frames until Lumi can shield.
9. Place eight lanterns. Redirect one twice and trigger it while moving. Destroy another during its pulse. Check ownership and expiry with redirects enabled and disabled.
10. Fly to a stationary lantern at the range limit. Repeat with a teammate redirect, an opponent strike and a replacement at the same spot. Compare the small arrival burst with the upward detonation.
11. Try a grab and a strike against the folded wings. Check that another player's landing warning stays visible through the burst. Intercept Emergency Lighting from the side.
12. Tap and hold Side B with a lantern just inside and just outside each range. Destroy the target before and after takeoff. Check the line, the flight destination and the absence of a burst on a destroyed target.
13. Redirect an enhanced lantern and trigger it after five seconds. Check its wider blast and a single meter charge. Use Over the Moon with a lantern already in play and check that it remains available.
14. Try the ultimate with eight players and reduced effects. Check each warning against the bright scenery. Keep every fighter, platform and percentage readable through the chandelier impact.
15. Play all four taunts with the camera pulled back. Check that the firefly never looks like an extra jump, the blanket stays distinct from a placed lantern and the apology card can be read before the pose ends. Interrupt each taunt with a get-up attack.
16. Watch and then skip each pre-match exchange. Compare starting positions, countdown, meter, jumps and hover time. Check that the entrance lamp leaves no Spotlight on the stage.
17. Compare descent frames five and six. Place rivals exactly 1.5 widths from the center on each side, then move them just outside. Check that the landing burst never adds damage to a rival hit during descent.
18. Try shielding as soon as Blind Panic misses and repeat after each counter misses. Check for 22 and 30 frames of vulnerability respectively.
19. Dodge the second lamp alone, then all three. A rival who takes the final shockwave should finish those sequences with 26% and 18% additional damage respectively.
