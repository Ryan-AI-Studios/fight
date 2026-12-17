# Swoop, the high-wire performer

[Roster](../game-plan.md#meet-the-performers) · [Movement](../game-plan.md#fighter-specific-jumps) · [Controls](../game-plan.md#controls)

**Appearance.** Swoop is a turquoise kite bird with enormous triangular wings, a bright yellow beak, long coral-red ribbon tail feathers and tiny gold acrobat slippers. At full extension the outline reads as a kite. Keep the ribbon tips visible as he banks so a player across the room can follow the turn.

**Performance.** Every fight is a choreographed aerial routine, and Swoop takes interruptions personally. Give him an elegant, slightly pretentious theatrical voice. He savors every syllable until something startles a real bird noise out of him.

> “Observe the precision, the elegance, the— SQUAWK!”

In the air he can stop a turn with his slippers perfectly aligned. On the ground he sometimes steps on his own ribbons and trips. Keep the stumble cosmetic, with no change to control, timing or collision.

**At the show.** His best friend Lumi rehearses aerial routines with him every evening. His rival Dusty got the credit for the high-wire act Swoop created. See their [friendship](../game-plan.md#cast-friendships) and [rivalry](../game-plan.md#cast-rivalries).

**How he plays.** Swoop is among the lightest fighters. His ground speed and grounded attacks are below average. Use the air to change the timing of an approach. Against Swoop, watch his spread wings, wait for the turn and cover the landing. Once he runs out of glide time his descent is much easier to predict.

## Starting balance

Use Ruckus as the 100% reference for the five attributes below. Swoop trades ground speed and weight for precise aerial movement. His three flaps scale from his own jump height. One second is 60 simulation ticks.

| Attribute | Relative to Ruckus |
| --- | ---: |
| Weight | 72% |
| Running speed | 85% |
| Ground acceleration | 90% |
| Air steering | 150% |
| Jump height | 110% |

The move tables show damage before combo scaling. Ranges go from earliest release to full charge. Measure distances in Ruckus widths and heights. The movement factors below apply to Swoop's own starting attributes.

## Catch the Wind

Hold jump while descending to spread the wings. Swoop falls at **40% of his normal fall speed** and steers horizontally at **130% of his normal steering strength**. He remains vulnerable. These percentages apply to ordinary movement each tick. The steering bonus never compounds and does not raise his speed by 30% every frame.

Swoop has **two seconds of glide time** across the entire trip through the air. At 60 simulation ticks per second, only the 120 ticks spent gliding count. Release jump to fold the wings and pause the timer. The next glide uses the time left. The last tick still gets the glide benefits.

| Action | What changes | What remains |
| --- | --- | --- |
| Bank during a glide | Reverse direction at 80% of current horizontal speed and gain a quarter of a Ruckus height. | One turn for the whole trip. Reopening the wings cannot earn another. |
| Start an aerial attack | Leave the glide immediately and start the attack. | Keep unused glide time, unused jumps and any unspent bank. Wait until free to move before gliding again. |
| Spend an air jump | Flap to regain height. The wings open for gliding only on descent. | Keep the remaining glide time and bank status. |
| Catch a ledge | Restore the recovery special under the [shared rules](../game-plan.md#fighter-specific-jumps). | Keep the remaining flaps, glide time and bank status. |
| Land on solid ground | Restore three flaps, the full 120 ticks and one bank. | Start the next jump with all flight options. |

### Flight controls

| Input | Result |
| --- | --- |
| Press either jump binding in the air | Spend one available flap immediately. Holding the button never spends a second flap. |
| Hold jump through the top of the jump | Glide on descent while time remains. With all flaps spent, a new jump hold can still glide. |
| Keep jump held through an aerial attack | Resume gliding on the first free descending tick after the attack, provided there is time left. |
| Hold the optional, remappable Glide Only action | Glide on descent without spending an available flap. Release to pause. |
| Flick the movement stick opposite the direction of travel during a glide | Spend the bank. Moving the stick gradually steers normally. |

**Try it.** Glide toward an opponent, start Pinwheel and keep jump held. As the spin ends, the wings spread again. To change height instead, release jump and press it again once free to act. To reopen the wings after releasing jump while saving a flap, use Glide Only.

### Three diminishing flaps

Measure each flap against Swoop's own ground jump. Use progressively smaller wing strokes so rivals can count them without looking away.

| Air jump | Height | Visual cue |
| --- | ---: | --- |
| First | 80% | Sweep both wings through a broad arc. |
| Second | 60% | Shorten the stroke. |
| Third | 40% | Give one small, desperate flick. |

**Example.** Glide for 45 ticks, including a bank to cross above a platform. Attack, then use the first flap. On the way down Swoop has 75 glide ticks, two flaps and no bank. Catching a ledge preserves those numbers. Landing on the platform resets them.

## Ground and aerial attacks

Use the [shared inputs](README.md#reading-the-move-lists). Swoop can start any aerial directly from a glide.

| Slot | Input | Move | Damage | What Swoop does | How to respond |
| --- | --- | --- | --- | --- | --- |
| 01 | Ground X | Pecking Order | 6% | Peck twice in quick succession, slap with a wing and glance at the audience for applause. | Shield through the slap. |
| 02 | Ground side X | Wingtip | 7% | Extend one wing in a fencing flourish. Long reach, modest damage and a narrow line of contact. | Hop over the wing and approach from above. |
| 03 | Ground up X | Grand Jeté | 6% | Kick one gold slipper straight overhead in a ballet leap. Launch a rival upward for an aerial follow-up. | Drift to the side of the slipper. |
| 04 | Ground down X | Ribbon Trip | 4% | Sweep the ribbon feathers across the floor. Catch a rival at the ankles and pop them slightly upward. | Jump the low sweep. |
| 05 | Air X | Pinwheel | 8% | Spin with wings spread for four light hits on both sides. Retain horizontal momentum. | Watch which way Swoop is traveling and shield until the wings pass. |
| 06 | Air side X | Leading Edge | 11% | Fold one wing and sweep the other forward diagonally. The outermost tip delivers 25% more knockback. | Move inside the tip to soften the launch or shield the sweep. |
| 07 | Air up X | Loop the Loop | 9% | Somersault backward and strike overhead with both slippers. Follow a rising rival with another flap. | Steer away from the arc before Swoop gets underneath. |
| 08 | Air down X | Plummeting Perfection | 14% | Fold both wings and dive beak-first. Hits on active frames 1–4 deliver a meteor. Later hits launch diagonally downward. | Move aside over solid ground to leave Swoop stuck. |

Pecking Order deals 1% per peck and 4% for the slap. Pinwheel deals 2% on each of four hits. Leading Edge deals the same 11% across the entire wing. Only the outer tip gets the knockback bonus.

### Plummeting Perfection

Count from the first active frame of the dive. A hit on frame four sends a rival straight down. A hit on frame five sends them diagonally downward. Both deal 14%.

**Pull out of the dive.** Press jump before impact to spend one remaining flap, cancel the attack immediately and keep horizontal momentum. The jump uses the next available flap height. Holding jump from before the dive or pressing Glide Only cannot trigger the escape. Once the beak connects with a rival or shield, the opportunity has passed.

On a miss into solid ground, the beak sticks for 30 frames (half a second) and the tiny gold slippers kick frantically until Swoop pulls free. Over open air there is nothing to catch him. The dive never replenishes jumps, bank or glide time. Only the [shared landing rule](../game-plan.md#fighter-specific-jumps) refreshes those resources. The meteor follows the [ledge rules](../game-plan.md#ledge-interactions).

**Example.** Swoop has one flap and 19 glide ticks left. A fresh jump one frame before impact cancels the dive, lifts him 40% of his ground jump height and leaves all 19 glide ticks available. If he commits to the dive and hits a shield, he keeps the flap but loses the chance to cancel.

## Four specials

| Slot | Input | Move | Damage | What Swoop does | How to respond |
| --- | --- | --- | --- | --- | --- |
| 09 | Neutral B | Gust of Applause | 5% | Clap the wings together to produce a short cone of wind. Deal damage and push rivals away. Airborne rivals travel 35% farther horizontally. | Stay grounded to limit the push or wait outside the cone. |
| 10 | Side B | Ribbon Run | 10% | Corkscrew forward about three widths with the ribbons spiraling around him. Aim level or 15° up or down. A miss costs 26 frames. | Change height after he commits and catch him as the ribbons unwind. |
| 11 | Up B | Updraft | 0% | Spread both wings and ride a short-lived vertical current. Allies and rivals can ride it too. | Follow him up or cover his landing. |
| 12 | Down B | Air Brake | 9% | Spread both wings to stop horizontal and vertical momentum briefly, then kick downward with both slippers. No invincibility. | Strike during the pause or step out from under the slippers. |

### Ribbon Run and Updraft

One airborne Ribbon Run is available per trip. It preserves remaining jumps. Catching a ledge restores Updraft alone. Land on solid ground to restore Ribbon Run and Air Brake as well.

Each Swoop can maintain one current. Creating another replaces only his own. **In doubles**, rise beside a teammate who has spent their jumps so they can catch the same current. Watch who follows them. An opponent below the ledge can use the rescue too.

## Charged attacks

| Slot | Input | Move | Damage | What Swoop does | How to respond |
| --- | --- | --- | --- | --- | --- |
| 13 | Hold X | Gale Force | 9–17% | Fold the wings tightly, then snap them open to launch nearby rivals diagonally outward. | Back away when the wings fold. |
| 14 | Hold side X | Final Approach | 11–21% | Lean back like a gymnast preparing to vault, then thrust both slippers forward for his strongest sideways finish. | Jump over the slippers or get behind him. |
| 15 | Hold up X | Sky Ballet | 10–20% | Pirouette with wings extended overhead. Strike several times before launching rivals straight up. | Steer away from the space above the turn. |
| 16 | Hold down X | Ribbon Dance | 9–18% | Sweep the ribbons in a wide circle along the ground, launching rivals on either side at a low angle. | Hop over the ribbons. |

## Throws

Use the [shared grab break window](../game-plan.md#invincibility-and-armor) before release.

| Slot | Input | Move | Damage | What Swoop does | How to respond |
| --- | --- | --- | --- | --- | --- |
| 17 | LB then forward | Pass the Baton | 7% | Wrap the rival in ribbons, spin through a graceful handoff and fling them forward. | Watch the direction Swoop faces as the ribbons tighten. |
| 18 | LB then back | Return Flight | 9% | Leap over the rival without letting go. Use the swing to catapult them behind him. | Anticipate a launch toward the edge behind his starting position. |
| 19 | LB then up | Skyward Bound | 6% | Balance the rival precariously on the beak, then flick them straight up. | Steer away from his overhead somersault. |
| 20 | LB then down | Perfect Landing | 7% | Somersault, plant the rival in the floor and pose on their back. | Watch for the first chance to get up. |

## Dash attack and ultimate

| Slot | Input | Move | Damage | What Swoop does | How to respond |
| --- | --- | --- | --- | --- | --- |
| 21 | Dash X | Running Start | 8% | Attempt a graceful takeoff, trip over the ribbons and tumble into a spectacular cartwheel that launches rivals diagonally upward. A miss costs 20 frames. | Shield the cartwheel and watch for the follow-up jump. |
| 22 | RB + X + B | The Perfect Ten | 30% | Race through three illuminated hoops, leaving damaging wind trails. Finish with a diving spiral that launches rivals upward. | Read the marked paths, cross between passes and clear the final spiral. |

Give Running Start a clear running windup so players can distinguish the attack from Swoop's harmless idle stumble.

### The Perfect Ten

Give opponents one second of warning. A rival can take 4% once from each trail and 18% once from the spiral, for **30% maximum**. Count elapsed ticks from zero.

| Pass | Starts | Dangerous ticks | Damage |
| --- | --- | --- | ---: |
| First hoop | 1 second | 60–79 | 4% |
| Second hoop | 1.5 seconds | 90–109 | 4% |
| Third hoop | 2 seconds | 120–139 | 4% |
| Diving spiral | 2.5 seconds in the trial | 150 in the trial | 18% |

Each trail lasts 20 ticks. Entering the first trail on tick 79 still counts. Entering on tick 80 is safe. Only the spiral delivers the powerful upward launch.

Three enormous illuminated hoops appear across the arena. Trace Swoop's upcoming flight path before each high-speed pass. Give the damaging trail a distinct shape so players can tell where the next pass will go and where the previous one can still hit. Mark the final dive clearly and keep opponents in control throughout.

The judges raise their cards in sequence. **10. 10. 9.9.** Swoop spots the final decimal and furiously turns on the third judge.

Ruckus announces, “A flawless performance, unfortunately followed by a personality.”

Keep the flight warnings and combat timing identical in the [short presentation](../game-plan.md#cast-relationships-and-character-pages). Keep the judges clear of the play area. Follow the [shared ultimate rules](../game-plan.md#combat), including the Ranked restriction.

## Four enhanced specials

Hold RB with the matching B input to spend one [Showmanship segment](README.md#spending-showmanship) when the move starts. With less than one segment, use the base move and keep the meter. An unavailable move costs nothing.

| Base | Enhancement | How to respond |
| --- | --- | --- |
| 09 · Gust of Applause | **Standing Gust** reaches 40% farther and pushes 25% harder horizontally. Damage stays the same. | Leave more space in front of the wings and stay grounded to reduce the push. |
| 10 · Ribbon Run | **Double Corkscrew** travels four widths and allows one directional adjustment in flight. It shares the base move's airborne use. | Watch for the change in angle before intercepting. |
| 11 · Updraft | **Second Wind** raises recovery height by 30% and widens the current by 40%. The current lasts 2.5 seconds. | Allies and opponents can ride it. Watch who follows Swoop up. |
| 12 · Air Brake | **Emergency Stop** lets Swoop hold still for up to 24 frames (0.4 seconds). Release early or reach the limit to deliver one stronger downward kick. | Move beside him and strike during the pause. He remains vulnerable. |

**One brake per trip.** Air Brake and Emergency Stop share a single airborne use. Starting either one spends it, even if Swoop is interrupted. Neither restores jumps, bank, glide time or other moves. A ledge catch leaves the brake spent. A solid landing restores it.

**Example.** Swoop uses Air Brake over the edge, rides Second Wind back up and grabs the ledge. If he drops again he can use Updraft, but he cannot buy Emergency Stop. His meter stays intact when he tries.

| Special | Base | Enhanced |
| --- | --- | --- |
| Gust of Applause | Reach 2 widths and deal 5% | Reach 2.8 widths and deal 5% |
| Ribbon Run | Travel 3 widths at 0° or 15° up or down | Travel 4 widths with one change of angle |
| Updraft | Rise 2.5 heights. Leave the current for 1.5 seconds | Rise 3.25 heights. Leave a wider current for 2.5 seconds |
| Air Brake | Pause for 8 frames and kick for 9% | Hold for up to 24 frames and kick for 13% |

## Character performance

Use the [shared taunt rules](README.md#spending-showmanship). All four directions commit Swoop for 48 frames. The scorecards, poses and props are cosmetic. A successful knockdown taunt earns the usual Showmanship reward.

| D-pad | Taunt | Finish pose |
| --- | --- | --- |
| Up | Autograph Session | Produce a photograph of himself, sign it with a feather and offer it to the opponent. “Try not to smudge it.” |
| Right | Technical Deduction | Raise a judge's scorecard showing **2.0**. Look the opponent up and down, reconsider and flip it to **1.5**. |
| Down | Feather Emergency | Gasp at a single misplaced feather and frantically smooth it down. A different feather pops up. |
| Left | Mockingbird | Strike an exaggerated, unflattering version of the opponent's fighting stance. Hold the silhouette long enough for the other player to recognize it. |

- **Entrance.** Descend from a high wire, perform three flawless aerial rotations and land perfectly. Take one step and trip over the ribbons. “I meant to do that.”
- **Idle.** Balance on one gold slipper while preening. Occasionally wobble and flap both wings in a desperate effort to stay upright.
- **Victory.** Perform an aerial routine beneath a shower of rose petals. Bow again and again. Notice the applause has stopped, cup a wing to one ear and announce, “An encore? Oh, if you insist.”
- **Defeat.** Lie face-down under a pile of disheveled feathers. One wing emerges holding a formal complaint addressed to the judges.

### Mockingbird impressions

Plan one impression for every launch fighter, including a mirror match. Give future DLC fighters their own impression too. These are draft poses for the animator. Each takes the same 48 frames and uses Swoop's normal vulnerable area. The imitation grants none of the other fighter's abilities.

| Opponent | Draft pose |
| --- | --- |
| Ruckus | Puff both wingtips into enormous work gloves. Try to raise a guard and sag under their imaginary weight. |
| Boingo | Balance on the belly with both slippers up. Squash the beak into a round nose and honk it. |
| Maestro Peck | Stretch one wing straight up like a towering hat. Conduct with the other until the hat droops over both eyes. |
| Granite Gus | Hunch into a massive double flex. Look down in horror at two tiny trembling legs. |
| Sir Squeezington | Curl the ribbons into a grand mustache. Squeeze the wings together for one wheezy accordion note. |
| Fender | Point the beak forward like a horn. Paw the floor so fast that the rear slipper starts to smoke. |
| Zip | Crouch in a sprinter's stance and pat an imaginary satchel. Frantically check the other hip. |
| Slush | Lower imaginary sunglasses with one feather. Lean back into a skating pose until the slippers slip apart. |
| Dusty | Tuck into a ball with only the slippers showing. Two outrageously bushy feather eyebrows rise over the top. |
| Swoop | Copy the rival's perfect one-legged stance. Tilt the beak higher and higher until it tips the whole pose backward. |
| Lumi | Fold the wings into a lampshade around the face. Peek out and snap them shut at the sight of a shadow. |
| Big Top | Curl both ribbons into a trunk. Hoist an imaginary heavyweight, then let the trunk droop to the floor. |
| DJ Claws | Cup one wing over an ear and pinch the other into a claw. Scratch an imaginary record with one foot. |
| Madame Shatter | Bat impossibly long feather lashes. Catch an imaginary falling teacup on the head without breaking the smile. |
| Professor Ribbit | Squat low with the wingtips curled into goggles. Blink one enormous eye at a time. |
| Madame Strings | Dangle a ribbon like a puppet string. Let the slipper at the other end take control and yank the wing down. |
| Max | Flare the wings into a tailcoat. Present an imaginary star with a grand flourish, then elbow the star aside. |

**Crowded-match trial.** Pick the opponent once at the start. Prefer the rival already selected for a knockdown taunt. Otherwise try the nearest opponent, breaking a tie by lower player slot. Keep that impression if someone else moves closer. Choosing a pose never changes who qualifies for a [taunt reward](../game-plan.md#knockdown-taunts-and-counterplay).

### Cast interactions

**Team victory with Lumi.** Lumi follows Swoop's aerial ballet with a beautiful spotlight. He finishes, turns toward her and extends a wing. As she joins him in the light, he steps aside to give her room for a shy bow. This celebration happens after the result is confirmed.

**Before a match against Dusty.** Play this [rivalry](../game-plan.md#cast-rivalries) exchange before the countdown. Let players skip it without changing the starting positions, clock or meter.

| Speaker | Line |
| --- | --- |
| Swoop | “I trust you'll refrain from stealing my act this evening.” |
| Dusty | “Depends. You planning on finishing it this time?” |
| Ruckus | “And apparently we're starting early.” |

## Prototype and open decisions

The [fighter data](../../data/fighters/swoop.json), [simulation](../../game/simulation/swoop.gd) and [tests](../../game/tests/swoop.gd) cover flight resources, input history, turn speed, wingtip contact and dive outcomes. The caller supplies the accepted action, movement, remapped inputs and confirmed contacts on the gameplay plane. Ignore a bank request at rest and give an attack priority over a simultaneous bank in this trial.

**Flick trial.** Sample the movement stick along the direction opposite travel. Try a crossing from at most 25% to at least 80% in three ticks or fewer. Holding the stick past the threshold through an attack cannot trigger a delayed bank. Test sensitivity with different controllers.

**Dive trial.** Resolve a hit or shield before a simultaneous floor miss. Impact beats a jump on that same tick. The prototype leaves the landing refresh to the movement system.

**Specials trial.** Count each rider once per tick even where currents overlap. The stage supplies current overlaps. Apply the airborne push bonus to the enhanced push, giving Standing Gust 168.75% of the ordinary grounded push against an airborne rival. Try the same 26-frame miss penalty for both versions of Ribbon Run. Contact areas, launch forces, physical flight paths, controller bindings and animation still need playable implementations.

**Enhanced moves and ultimate trial.** Double Corkscrew can switch between upward, level and downward travel once, keeping its horizontal direction. Emergency Stop spends up to 24 ticks stationary, then kicks on the following tick if held throughout. Try one spiral impact half a second after the third pass starts. Route placement and the spiral timing remain open. Warning markers and scorecards are harmless.

## Controller exercises

1. Hold jump through takeoff and the apex. Check that gliding begins only on descent and all three flaps remain available. Compare the descent after the timer expires.
2. Reproduce the 45-tick example. Try a ledge drop, then repeat with a solid landing. Look for any extra bank or free glide time.
3. Approach a platform from each side, bank away from its edge and attack immediately. Repeat with an opponent covering the landing and check that Swoop can be hit during the glide.
4. With eight players and effects reduced, ask a spectator to count the flaps and call the bank. Check that the ribbon tips and the cosmetic stumble never decide an impact.
5. Hold jump through Pinwheel, then release and press jump again. Repeat with Glide Only. Compare remaining flaps after each run. Try gradual and sharp stick reversals in both directions.
6. Place two opponents across the same Leading Edge sweep. Check that only the rival touching the outermost tip receives extra knockback. Compare a dive that connects on active frame four with one that connects on frame five.
7. Dive over solid ground and open air with no flaps left. Watch for accidental flight refreshes. Confirm when control returns after the beak pulls free.
8. Try a fresh jump one frame before contact, on contact and after contact with a rival, shield or floor. Repeat while holding jump throughout. Check that only a successful escape consumes a flap.
9. Try both angled Ribbon Runs, grab a ledge and attempt a second run. Compare with a solid landing. Step out of range and measure how much time the defender has to punish the miss.
10. Share Updraft with seven other players. Overlap a second Swoop's current and replace the first. Check each rider's height and verify that the second current remains visible.
11. Compare the same wing clap against grounded and airborne rivals. During Air Brake, try hitting Swoop from the side before the slippers come down.
12. Try both brakes in either order with two segments available. Grab a ledge between attempts and check that the second attempt costs nothing. Repeat after landing. Release Emergency Stop early, then hold for the full pause.
13. Change Double Corkscrew's angle twice during one flight. Verify only the first change takes effect. Replace a regular Updraft with Second Wind and check that the wider column carries allies and opponents for 2.5 seconds.
14. Run The Perfect Ten with seven rivals. Have one dodge every marked path and one stay in a trail for several ticks. Check that each trail hits at most once per rival and the judges never hide a player.
15. Try Mockingbird against every launch fighter, including another Swoop. In an eight-player match, have two rivals cross during the taunt. Check that the impression stays recognizable and that an interruption cancels the usual reward.
16. Compare a skipped Dusty exchange with a full one. Repeat a doubles win with Lumi with performances enabled and muted. Check that the same inputs produce the same match result.
17. Miss with Ribbon Run and Running Start. Check that Swoop regains control after 26 and 20 frames respectively. Repeat against a shield to test the separate guard response.
18. Enter each wind trail on its last dangerous frame, then one frame later. Compare the result with a rival who stays in every trail and takes the spiral. Check that no rival takes more than 30%.
