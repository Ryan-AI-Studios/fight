# DJ Claws, the turntable grappler

[Roster](../game-plan.md#meet-the-performers) · [Movement](../game-plan.md#fighter-specific-jumps) · [Controls](../game-plan.md#controls)

DJ Claws has never played an opening set. As far as he's concerned, every fight is his concert. He greets a crowd of two with the confidence of a celebrity DJ headlining a sold-out arena.

**Silhouette.** A bright red crab with a massive upper body skitters on eight comically small walking legs. Give him oversized black-and-gold headphones, a grin full of gold teeth and a gold chain with a miniature vinyl record. One enormous claw houses a working turntable. The smaller claw scratches the record and delivers quick jabs. Keep the size difference visible at the eight-player camera distance.

**Voice.** Occasionally scratch the last syllable back into a line. Give the repeat room to land between combat cues.

> “You're about to get served—served—served!”

**Temper.** When he gets angry, his shell gradually deepens to crimson and a little steam escapes from his headphones. This is cosmetic. The color and steam never change his stats, hurtboxes, throw timing or meter.

**At the show.** [Madame Strings](../game-plan.md#cast-friendships) supplies the puppet for their dance act. It keeps better time than either of them. His [rival Maestro Peck](maestro-peck.md) still hasn't forgiven him for turning one sneeze into a hit record.

## Starting balance

Treat the move damage, follow-up rules and achievement below as proposed playtest values. Damage columns give the total when every strike connects. Ranges run from minimum to full charge.

Use Ruckus as the 100% reference for each attribute. Claws reaches top speed quickly on the ground. Once he leaves the deck, a rival can exploit his low jump and weaker steering.

| Weight | Run speed | Acceleration | Air steering | Jump height |
| --- | --- | --- | --- | --- |
| 112% | 125% | 135% | 90% | 85% |

Measure horizontal distances in Ruckus widths and vertical distances in Ruckus heights. Count the first frame of a move as frame 1 at 60 frames per second.

| Move | Ordinary | Enhanced |
| --- | --- | --- |
| Turntable Tornado | Up to 4 widths sideways and 2.5 heights up | Hurricane Season reaches 5 widths and 3.375 heights |
| Subwoofer | Reach 3 widths either way and pull up to 1.5 widths | Maximum Volume reaches 4.2 widths and pulls up to 1.95 widths |
| Side Hustle | Cover 3 widths in 18 frames | Fast Forward covers 4.05 widths in 18 frames and allows one turn |

**Standing grab.** LB reaches 125% of standard grab range in front of Claws. Catch on frames 8–10. On a miss, frames 11–31 leave him exposed for 21 frames. He can act again on frame 32.

**Speaker cooldown.** Wait two seconds between pulses. For the first playtest, start the 120-tick timer when Claws starts either version. Each DJ has a separate timer. Trying Maximum Volume too early costs no meter and leaves the timer alone.

**Dash commitment.** Cancel on any frame from 6 through 16, inclusive. A grab or claw attack stops the dash immediately. Finishing the run without attacking or missing the follow-up forces 20 frames of braking. For the first playtest, keep the enhanced run at 18 frames so players can use the same cancel timing.

## Movement and recovery

A middle-heavy grappler with excellent sideways ground movement and fast attacks up close. He struggles to climb vertically. Save his one air jump for height when returning from below the deck. His spinning recovery covers a wide horizontal gap with moderate lift. Against Claws, approach from above or force him to recover from low down.

**Footwork.** Let all eight legs scuttle in time with his personal 120 BPM beat whenever the stride permits. When he backs away, exaggerate the sideways moonwalk. Start, stop and reverse on player input. Only the leg poses follow the beat. The footwork never alters position, collision, speed or facing.

## Turn the Tables

Press LB to grab. On a catch, Claws automatically plants his turntable claw and spins the captive around it. The claw stays put on the deck. The defender keeps the [shared grab break](../game-plan.md#invincibility-and-armor).

| Control | Result |
| --- | --- |
| Hold the original LB press or release it | Keep spinning. Neither action alone throws the captive. |
| Press LB again with a direction | Throw forward, back, up or down. |
| Flick the right stick | Select the corresponding throw immediately. |
| Wait without throwing | Claws holds for up to 72 ticks (1.2 seconds), then lets go without a launch. |

**Throwing on the beat.** The record runs at **120 BPM** regardless of stage music. An ordinary throw works at any time after the break window. Release on the beat for **20% more knockback**. Damage stays the same. Near the edge, throwing early can be worth more than waiting for a stronger launch and risking an escape.

**Reading the beat.** Show a miniature vinyl record above his headphones. The marker meets the needle every 30 ticks, in sync with a bass hit and optional controller vibration. Keep the marker clear with sound muted. With reduced motion, let the marker approach a stationary needle along a short arc. Keep each cue local to its grab when several DJs share a stage.

| Time since catch | What happens |
| --- | --- |
| Tick 0 | Start the record. The catch itself gives no bonus. |
| Ticks 28–32 | First five-frame bonus window. The beat lands at tick 30, half a second in. |
| Ticks 33–57 | An ordinary throw goes out immediately. |
| Ticks 58–62 | Second five-frame bonus window. The beat lands at tick 60, one second in. |
| Ticks 63–71 | Last chance for an ordinary throw before automatic release. |

### Escaping the spin

After the opening break window, use [Big Top's struggle rules](big-top.md#struggling-free). Change direction, press buttons or use the accessible hold. All three share a limit of one step every six frames. The captive needs six steps at 0%, plus one per 25% damage, up to twelve. Escape prevents the same DJ from grabbing that fighter again for 30 frames.

**Test case.** With a six-frame opening window and continuous struggle, a rival at 0% can escape on tick 36. At 100%, the tenth step falls on tick 60 and beats a simultaneous throw in the prototype. At 150% or higher, step twelve would fall on tick 72. The hold has already expired by then. The opening break remains available at every damage level.

Keep all twelve steps at high damage even when the clock would release the captive first. A player who wants to escape sooner can still time the initial break. The six-frame window above is an example for testing.

## Ground and aerial attacks

Use the [shared controls](README.md#reading-the-move-lists). The small claw delivers fast snaps. The turntable claw gives a larger finishing pinch. Keep both easy to recognize when Claws faces left or right.

| Slot | Input | Move | Damage | What DJ Claws does | How to respond |
| --- | --- | --- | --- | --- | --- |
| 01 | Ground X | Double Click | 10% | Snap three times with the small claw, then finish with a powerful pinch from the turntable claw. | Guard through the fourth hit. The third snap can sound like the end of the move. |
| 02 | Ground side X | Crossfade | 9% | Slide sideways and sweep the giant claw horizontally to close a short gap. | Hop over the sweep or back away before the slide reaches you. |
| 03 | Ground up X | Pitch Shift | 8% | Flick a vinyl record overhead with the small claw. The record launches a rival vertically before Claws catches it. | Approach beside the claw or drift away from the rising record. |
| 04 | Ground down X | Ankle Biter | 6% | Crouch almost flat and pinch at the opponent's ankles in rapid succession. The last pinch can set up an LB grab. | Hop over the pinches. If you shield them, watch for the grab. |
| 05 | Air X | Record Scratch | 9% | Tuck in all eight legs and spin like a record, hitting several times with both claws extended. | Wait beyond the tips until the spin slows. |
| 06 | Air side X | Claw Machine | 11% | Extend the giant claw and snap it shut. Precise contact between the pincers adds 25% horizontal knockback for that target. Vertical launch and damage stay the same. | Drift inside the reach of the pincers or shield on landing. |
| 07 | Air up X | Bass Boost | 9% | Aim the headphones overhead. A concentrated bass burst launches rivals upward and pops the headphones off his head for a moment. | Move out from directly above him. |
| 08 | Air down X | Needle Drop | 13% | Flip upside down and plunge with the turntable needle extended. Only the needle tip delivers a meteor. | Drift away from the needle and catch his landing. |

**Damage by strike.** Double Click deals 2% per snap and 4% on the pinch. Ankle Biter deals 2% three times. Record Scratch deals 3% three times. A rival who enters late only takes damage from strikes that connect.

**Two different spins.** Record Scratch attacks in the air with both claws wide. For [Scratch That!](#scratch-that), keep the claws tucked close until a physical strike triggers the reversal. Give the two moves different sounds so the name of the aerial never makes a player think they just countered a strike.

**Needle Drop landing.** The record skips once when Claws touches down. Briefly repeat his last spoken syllable. If he has been silent, try the skip alone. Keep the effect cosmetic and preserve the [usual ledge protection](../game-plan.md#ledge-interactions). Claws has to jump off the stage to hit a hanging rival with the needle.

## Specials

| Slot | Input | Move | Damage | What DJ Claws does | How to respond |
| --- | --- | --- | --- | --- | --- |
| 09 | Neutral B | Subwoofer | 0% | Open the big claw to reveal a speaker. A bass pulse pulls nearby opponents toward Claws, setting up a grab. | Shield the pulse to block the pull. Watch for a separate LB grab if he gets close. |
| 10 | Side B | Side Hustle | 0% | Scuttle sideways at high speed, kicking up tiny dust clouds. Cancel with X into the Crossfade claw attack or LB into a grab before braking. | Jump the approach or make him miss, then punish him as he struggles to stop. |
| 11 | Up B | Turntable Tornado | 6% | Spin like a flying record. Steer across a wide gap with moderate lift, dealing several light hits along the way. | Approach from above or wait near his landing point. |

Both versions of the speaker and the dash deal 0%. The pull leaves the opponent free to escape before the grab. A missed dash grab incurs only the 20-frame brake. Turntable Tornado hits three times for 2% each. Hurricane Season adds a separate 5% finishing hit for 11% total.

**Try a mix-up.** Start just outside grab range. If a rival keeps walking toward you, open Subwoofer and grab after the pull. If they shield the bass pulse, close the gap with Side Hustle and choose the grab. If they start jumping over your approach, stop short and try Pitch Shift.

### Scratch That!

| Slot | Input | Move | Damage | What DJ Claws does | How to respond |
| --- | --- | --- | --- | --- | --- |
| 12 | Down B | Scratch That! | 10% | Spin to catch a physical strike and send the attacker in the opposite direction. | Grab through the spin or wait out its five active frames. A miss leaves Claws exposed for 30 frames. |

Return **110% of incoming knockback**, capped at the strength of [Ruckus's fully charged Loading Dock](ruckus.md#22-moves) against the same attacker at their current damage. Read their damage before the counter lands. Keep the reversed direction and deal 10% regardless of the cap. Grabs, projectiles and environmental hazards bypass the spin. The [shared directional parry](../game-plan.md#directional-parries) remains available against eligible projectiles.

For example, if Gus swings at Claws while Gus has 75% damage, use the launch that a fully charged Loading Dock would give Gus at 75%. Claws's own percentage plays no part in that comparison. Gus takes just the counter's 10% and ends up at 85%.

**On success.** Play a dramatic record scratch and briefly cut Claws's personal music. Keep the match soundtrack and other players' beat cues running. Occasionally give [Max](../game-plan.md#meet-the-performers) the line below when commentary is enabled and nothing more important needs announcing.

> “He takes requests. That one went straight back.”

## Charged attacks

| Slot | Input | Move | Damage | What DJ Claws does | How to respond |
| --- | --- | --- | --- | --- | --- |
| 13 | Hold X | Breakbeat | 10–18% | Breakdance on one claw. Finish the rapid spin with a powerful strike that launches nearby opponents diagonally. | Keep clear of the spin or guard through the final hit. |
| 14 | Hold side X | Double Platinum | 14–24% | Smash two enormous golden records together around a rival for his strongest horizontal finish. | Jump or move behind him as he separates the records. |
| 15 | Hold up X | Crowd Surfer | 12–21% | Raise both claws and release a vertical burst of sound. A tiny crowd cheers as the rival flies upward. | Drift off the center line before the burst. |
| 16 | Hold down X | Shell Shock | 10–19% | Retract into his shell, spin and extend both claws along the floor at once. Launch rivals outward on either side. | Hop above the ground sweep. Neither claw reaches a hanging fighter from the deck. |

Breakbeat deals 2% twice, followed by a 6–14% finishing strike. Only that last strike gains damage from charge.

## Throws

Select a direction with the [spin controls](#turn-the-tables). Read forward and back from the facing at the catch. These throws share the two timing windows and the same 20% knockback bonus.

| Slot | Input | Move | Damage | What DJ Claws does | How to respond |
| --- | --- | --- | --- | --- | --- |
| 17 | LB then forward | Eject Button | 12% | Smack an oversized eject button on the turntable claw. The captive shoots out horizontally like a record. | If Claws faces the near edge, break early or save your jump for the trip back. |
| 18 | LB then back | B-Side | 11% | Flip the rival like a record and fling them backward over his shell. | Watch the edge behind him even while you swing in front. |
| 19 | LB then up | Chart Topper | 11% | Balance the captive on the turntable, spin it at ridiculous speed and fire them straight up with a triumphant airhorn. | Drift away from his next overhead attack. |
| 20 | LB then down | Heavy Rotation | 7% | Spin the captive against the floor, then release them into a short upward bounce that can start a combo. | Look for the first opportunity to dodge the follow-up. |

### Perfect throws

On a successful throw within either bonus window, flash a small golden musical note and give Claws a satisfied grin. Play one distinctive bass hit. On the exact beat this replaces the usual beat sound. The bonus increases knockback only.

**Against Maestro Peck.** Occasionally replace the perfect bass hit with a sample of [Peck's infamous sneeze](maestro-peck.md). Peck looks furious. Keep the golden note and grin. The sample never changes damage, timing or knockback.

## Dash attack

| Slot | Input | Move | Damage | What DJ Claws does | How to respond |
| --- | --- | --- | --- | --- | --- |
| 21 | Dash X | Skip Track | 9% | Trip over the headphone cable and slide forward on his shell, knocking opponents upward. Pop up and nod as though the whole thing was intentional. | Jump over the sliding shell and land behind him. |

## The Vinyl Countdown

| Slot | Input | Move | Damage | What DJ Claws does | How to respond |
| --- | --- | --- | --- | --- | --- |
| 22 | RB + X + B | The Vinyl Countdown | 30% | Set up a giant outdoor concert. Two speakers trade three bass blasts across a spinning record, then fire together for one finishing launch. | Interrupt the setup during the one-second warning or jump above the marked area. |

Claws marks the stage between two giant speakers. Keep the upper edge of the warning visible so players can judge the jump. The record, lights and speaker effects stay inside the marked area. Everyone keeps control and the camera keeps the other players in view. Use the [shared ultimate rules](../game-plan.md#showmanship).

| Moment | What happens | Damage to each rival still inside |
| --- | --- | ---: |
| First 60 ticks | Show the warning. A successful interruption ends the concert and costs Claws two segments. | 0% |
| Opening blast | The left speaker pushes right. Activation costs all four segments even if the area is empty. | 5% |
| Second blast | The right speaker pushes left. | 5% |
| Third blast | The left speaker pushes right again. | 5% |
| Finale | Both speakers fire together. Count one finishing hit, even in the center. | 15% |

Check who is inside at each blast. A player who takes the first two hits and jumps clear for the rest takes 10%. Staying inside for all four hits deals **30% maximum per rival**. Claws closes every concert with the same shout, even in broad daylight.

> “GOODNIGHT, EVERYBODY!”

### Sold Out!

In an eight-player match, hit all seven opponents with the same finale to earn **Sold Out!** Earlier blasts, separate concerts and allies caught by friendly fire cannot contribute. Nobody needs to leave the arena. Wait for the confirmed finale before awarding credit and playing Max’s line once.

> “Seven people showed up to his concert, and he threw every single one of them out!”

## Fishing for Fans

Press **Down + LB** on the deck near a ledge with both claws free. Plant one claw visibly in the deck and swing the other below the lip. Flip the eligible rival who has hung there longest a short distance **back onto the stage** for **7% damage**. Everyone else stays attached. A miss pins Claws in place for **36 frames** (0.6 seconds) while he pulls the planted claw free.

This is his only [ledge clip](../game-plan.md#ledge-interactions). It is a contextual grab outside the 22 base moves. With someone already spinning, Down + LB selects a down throw. If you are hanging, watch for the planted claw, drop before the sweep and return during the miss recovery.

## Four enhanced specials

Hold RB with the corresponding B input to spend one [Showmanship segment](README.md#spending-showmanship) at startup. With less than a segment, use the ordinary special and keep the meter. Turning, hitting several rivals and countering a strike all use the original payment.

| Base | Enhancement | How to respond |
| --- | --- | --- |
| 09 · Subwoofer | **Maximum Volume** extends the speaker's reach by 40% and strengthens the pull by 30%. | Shield the pulse, then watch for a grab. |
| 10 · Side Hustle | **Fast Forward** travels 35% farther. Reverse direction once during the dash before committing to a claw attack or grab. | Wait for the turn or the start of the follow-up, then move out of its path. |
| 11 · Turntable Tornado | **Hurricane Season** rises 35% higher, reaches 25% farther sideways and adds a stronger final hit after the light hits. | Stay clear through the last spin before approaching his landing. |
| 12 · Scratch That! | **Instant Replay** catches physical strikes for eight frames. A success deals 13% and returns 125% of incoming knockback with the same [Loading Dock cap](#scratch-that). | Grab, use a projectile or wait through frame eight. A miss still costs 30 recovery frames. |

**Fast Forward example.** Scuttle forward for six frames to cover 1.35 widths. Turn on frame seven and use the remaining twelve frames to travel 2.7 widths back. Claws finishes 1.35 widths behind his starting point. Committing to a claw attack or grab ends the run.

## Character performance

Use the [shared taunt timing](README.md#spending-showmanship). Each direction commits Claws for 48 frames. Only a completed [knockdown taunt](../game-plan.md#knockdown-taunts-and-counterplay) can earn Showmanship. Let voice lines and audience responses finish without delaying movement. Prioritize combat warnings and the throw beat in the mix.

| D-pad | Taunt | Finish pose |
| --- | --- | --- |
| Up | Maximum Hype | Raise both claws and shout, “WHEN I SAY DJ, YOU SAY CLAWS!” Call out “DJ!” and let the audience roar “CLAWS!” |
| Right | Technical Difficulties | Attempt a spectacular record scratch. The turntable emits a tiny squeak. Point an accusing claw at a nearby stagehand. |
| Down | No Requests | Lean toward the fallen opponent, cup an ear as if listening to a song request, then announce, “Absolutely not.” |
| Left | Crate Digging | Flip through a miniature crate of vinyl. Pause on an album with Maestro Peck's face on the cover. Toss it over one shoulder without a second look. |

Keep the crate and discarded album cosmetic. The discarded cover tumbles behind Claws and fades so players can distinguish it from Pitch Shift's rising record. If a get-up attack interrupts Maximum Hype, cut the call short and let the opponent steal the moment.

- **Entrance.** Ride in on a giant spinning vinyl record. Leap off, strike a pose and announce, “Your favorite DJ's favorite DJ!” The record rolls away before the countdown.
- **Idle.** Adjust the headphones, bob to his 120 BPM beat and casually scratch the record on his claw. Occasionally lift one tiny leg after another to untangle the headphone cable. The other seven hold him in place.
- **Victory.** Claws plays an extravagant solo under a sky full of fireworks. He drops the mic. The cable goes taut and yanks the headphones off his head.
- **Defeat.** Claws disappears into his shell. A tiny claw pokes out holding a sign that reads “TECHNICAL DIFFICULTIES”.

### Cast interactions

Keep each scene skippable. Cut the sample or the dance cleanly when the players skip.

**Facing Maestro Peck.** Peck jabs a wing at the turntable.

> **Peck** “Your so-called music is an insult to civilization!”
>
> **Claws** “Bro, your sneeze just went triple platinum.”
>
> **Peck** “MY WHAT?!”

Claws immediately samples “MY WHAT?!” and drops it into the beat. Peck clamps his beak shut.

**Facing Madame Strings.** Claws plays a beat. Strings makes her puppet dance. It suddenly pulls off an impossible breakdance routine, spinning on one fingertip while the strings hang slack. Both performers stare in silence.

**Winning with Madame Strings.** They start a synchronized dance and miss the pose by half a beat. The puppet stops the music, counts them back in and demonstrates the entire routine. Claws and Strings watch its feet and try to keep up.

## Prototype and open decisions

The [fighter data](../../data/fighters/dj-claws.json), [simulation](../../game/simulation/dj_claws.gd) and [tests](../../game/tests/dj_claws.gd) use the [60-tick simulation](../adr/0005-separate-simulation-from-presentation.md) for timing. The display, music and controller follow that clock. Reconcile feedback after rollback and play confirmed commentary once.

- **Throw controls.** Read forward and back from the facing at the catch. A simultaneous right-stick flick takes precedence over LB. An early throw waits for the break window. An interruption or completed struggle on the release tick cancels the throw and cue. Try the same regrab delay after a break, struggle, interruption or timeout. The two grapplers share [throw selection and struggle logic](../../game/simulation/grapple.gd).
- **Pivot.** Try half a turn per beat. The captive crosses the planted claw halfway to each beat. The claw stays fixed relative to its platform. Test pivot radius and stage collisions in play.
- **Reversal.** Try one direct normal, aerial or physical special per spin. For now armor breakers and ultimates bypass it. Count the five active frames from the first counter frame. The prototype requests Ruckus's slot 14 at full charge for the attacking player. Tests supply sample launch values until the shared launch calculation is playable. Startup and recovery after success remain open.
- **Standard attacks.** The stage supplies contacts for each strike, including the precise contacts for Claw Machine and Needle Drop. Test one hit per rival per strike and stop the Crossfade slide at the deck edge. Tune timing, slide length and precise contact areas with controllers.
- **Subwoofer and Side Hustle.** Try one horizontal pull per rival per pulse. A shielded rival stays safe if they lower the shield before the pulse disappears. Try giving a grab priority over a simultaneous claw attack. Check that the dash grab does not stack standing recovery on top of the brake.
- **Turntable Tornado and charged attacks.** Try three hits during the recovery and three during Breakbeat, including its finisher. The two Shell Shock claws share one hit per rival. The simulation accepts steering steps and confirmed contacts. Recovery speed and charge times remain open.
- **Crowded ledges.** Use Big Top's [longest eligible hang](big-top.md#trunk-call) rule. Try breaking exact ties by lower player slot. Check the original lip again at the sweep. A disappearing lip or a late drop can turn a predicted flip into a miss. The prototype supplies the inward direction. Tune flip height and landing distance in play.
- **Concert.** Try a left-speaker start and 15 ticks between hits, half a beat at 120 BPM. Test the marked area's size, vertical escape route and final launch angle. Check targets again at each hit after friendly-fire and defense rules.
- **Peck's sneeze.** Try every fourth confirmed perfect throw against Peck. Use a presentation count so a replayed prediction cannot trigger a second sample.
- **Enhancements.** The prototype measures pull strength as distance moved by one pulse. Fast Forward shares one travel allowance between directions. If a reversal and attack arrive together, the attack wins. The Hurricane Season finisher gets its own contact check. Its launch strength remains open. Instant Replay uses the same 30-frame miss recovery and contact exclusions as Scratch That!
- **Presentation.** The prototype produces timing and feedback events. The record animation, sound, controller vibration, music interruption, commentary playback and permanent achievement storage still need integration.

## Controller exercises

1. Grab near each edge. Throw immediately, then try waiting for the first beat. Compare the launch from the same starting position and damage. Break a grab on the last available frame.
2. Repeat with the music off, with all sound off and with reduced motion. Check whether a new player can anticipate the second beat from the record alone.
3. Put two DJs on the same moving platform and stagger their grabs. Verify that each captive follows the correct claw and that both players can distinguish their own beat.
4. Test a jab, a descending kick, a grab, a rolling ball and a moving hazard against the spin. Only the jab and kick should send their attackers back.
5. Compare a wide return and a low return using the same jump and recovery. Check that the weaker vertical route still gets him back after an ordinary launch.
6. Repeat both throw controls facing left and right. Release on ticks 27, 28, 32 and 33. Compare the launch distance with equal damage and a fixed starting point.
7. Compare repeated inputs and the accessible hold at 0%, 100% and 150%. Check the second beat against a last-moment escape.
8. Test a light jab and a fully charged side attack against Scratch That! Verify the cap near the edge on Flat, then try punishing a missed spin on the last vulnerable frame.
9. Compare a heavy and a light attacker at 0%, 75% and 150%. Freeze the frame before each reversal. Use a fully charged Loading Dock against the same fighter at that percentage to check the maximum initial launch strength.
10. Bring a second rival into Double Click for just the fourth hit. Check that only those caught by the giant claw receive its finishing pinch. Try Ankle Biter into LB against a rival who jumps out.
11. Compare contact at the wrist and between the pincers for Claw Machine. Check that only precise contact increases the horizontal launch. Land Needle Drop after a hit and after a miss. Listen for a single skip each time.
12. Stand on both sides of the speaker. Shield with one player, then release during the pulse. Check that only the unshielded player moves.
13. Try each Side Hustle cancel, miss both ways, and attempt another grab while braking. Change direction halfway between beats and check for immediate movement.
14. Steer Turntable Tornado both ways. Try a low return after spending the air jump. Verify that the spinning record and steering controls remain readable with effects reduced.
15. Stand a rival on each side for Shell Shock, with another hanging below the lip. Try Fishing for Fans from both edges. Drop during the warning and check that a missed sweep leaves Claws exposed for the full 36 frames.
16. Try all four throws facing each way. Compare an ordinary release, the first tick of the bonus window and the exact beat. Listen for one bass cue. Try four perfect throws against Peck and repeat against a different rival.
17. Keep one player inside the concert, jump another above it and leave a third outside. Check that the finisher hits only once. Interrupt the last warning frame and compare the meter cost with an empty concert.
18. Stack three rivals on a ledge. Drop the longest-hanging rival during the warning. Only the next eligible rival should take 7% and land just inside the deck.
19. Try each enhancement with just under one segment and with exactly one. Shield Maximum Volume at its outer edge, then let the pulse connect from the same position.
20. Reverse Fast Forward twice during one run. Only the first change should work. Try a turn after committing to a grab and check that a miss still forces braking.
21. Compare both recovery paths on a grid. Catch two rivals in the last hit of Hurricane Season. Try a fresh reversal on frames five, six, eight and nine against the same physical strike.
22. View each taunt at the eight-player camera distance. Interrupt Maximum Hype, compare Crate Digging with Pitch Shift and check that the idle scratch is easy to tell apart from a successful reversal.
23. Compare Ruckus and Claws in a short race, a jump and a midair turn. From each side, try a grab at the very tip of the claw and one step beyond. Punish the miss on frame 31.
24. Start with Subwoofer and try Maximum Volume on ticks 119 and 120. Repeat in reverse. Check that a second DJ can still use the speaker independently.
25. Cancel both scuttles on frames 5, 6, 16 and 17. Only 6 and 16 should work in this test. Miss a follow-up and try to move on the last braking frame.
26. Play against Peck and Strings, then win with Strings. Skip during the sample and the puppet's count. Check that no audio spills into the next screen. Watch both solo results with sound off and check the cable gag and sign are clear.
27. Bring seven opponents into the finale. Let one escape on the last frame. Compare with seven hits, a teammate inside and two concerts that each hit different rivals. Only one clean seven-opponent finale should trigger Sold Out!
28. Catch two opponents with Claw Machine in the same frame. Place one between the pincers and the other at the wrist. Only the first should gain sideways launch.
