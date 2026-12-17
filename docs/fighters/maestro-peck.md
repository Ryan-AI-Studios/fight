# Maestro Peck, the drum major

[Roster](../game-plan.md#meet-the-performers) · [Controls](../game-plan.md#controls) · [Cast rivalries](../game-plan.md#cast-rivalries)

Maestro Peck believes he is the greatest musical genius of his generation. His most popular recording is a sneeze. DJ Claws remixed it into a hit that outsold all of Peck's compositions combined. Sir Squeezington, his childhood friend, is still the only musician who can argue with him through an entire performance without missing a note.

**Art and performance.** Give him brilliant red feathers, a yellow beak, a white chest, an oversized marching-band hat, gold shoulder decorations, white gloves and a conductor's baton. His exaggerated aristocratic accent gets even more pronounced when he corrects someone's grammar. Try this exchange after a loss. DJ Claws says, "You played real good." Peck answers, "Well. I played exceptionally well. You, regrettably, won."

**Play him like this.** Peck is a beginner-friendly middleweight with average movement speed, moderate attack power, one ground jump and one air jump. Put a beat where a rival wants to land. As they move away, approach with the baton. If they return to the marked spot, the repeat can start a follow-up. Against Peck, look for the warning and step clear or jump over the next pulse.

## Approved moves

**Encore** repeats an eligible finishing strike once at its original position after 24 simulation ticks (0.4 seconds), even if it missed. Each Peck can have one pending Encore. The repeat carries 50% of the finishing strike's damage and 40% of its knockback. For example, a finishing strike worth 4% produces a 2% repeat before combo scaling. Peck can move away without carrying the attack with him.

**Starting balance.** Damage values are approved except for the throws and dash attack. Use the approved rhythm intervals and ultimate warning below. Other frame timings remain playtest proposals. Read [timing](README.md#reading-the-move-lists) as first contact / active span / recovery at 60 ticks per second. For a sequence, the span includes gaps between strikes. For Metronome, it marks placement. Damage covers a full base sequence before combo scaling, except that Metronome shows damage per pulse. Encore is counted separately.

| # | Input | Move | Damage | Frames | Action and response |
| --- | --- | --- | ---: | --- | --- |
| 01 | Ground X | One, Two, Three! | 6% | 6 / 9 / 13 | Tap twice with the baton, then drive the beak forward. Encore repeats only the finishing beak strike. |
| 02 | Ground side X | Wrong Note | 7% | 9 / 3 / 16 | Jab the baton outward as though correcting a musician. Long reach with moderate knockback. |
| 03 | Ground up X | High C | 7% | 8 / 4 / 16 | Belt out a short operatic blast overhead. The pitch briefly cracks Peck's glasses. |
| 04 | Ground down X | Tap Dance | 6% | 7 / 10 / 15 | Rattle the rival's ankles with rapid footwork. Encore repeats only the low baton sweep that ends the dance. |
| 05 | Air X | Whirling Dervish | 6% | 7 / 6 / 15 | Spread both wings and spin to a frantic violin flourish, striking in a circle. |
| 06 | Air side X | Brass Knuckles | 9% | 11 / 4 / 20 | Blow an oversized trumpet for a concentrated blast that launches rivals sideways. |
| 07 | Air up X | Cymbal Crash | 8% | 10 / 4 / 17 | Smash two enormous cymbals together overhead to launch rivals upward. Peck startles himself. |
| 08 | Air down X | Beak Dive | 12% | 16 / 4 / 24 | Dive headfirst. A precisely timed hit is a downward meteor. Land after a miss and the beak briefly sticks in the floor. A late hit deals 6%. |
| 09 | Neutral B | Drumroll | 10% | 8 / 17 / 22 | Peck rapidly with the beak, then land a finishing drumbeat. Hold for up to 14% total and eight extra recovery frames at full extension. |
| 10 | Side B | Marching Orders | 10% | 13 / 10 / 24 | March forward swinging the baton. Adjust direction slightly before committing to the last strike. |
| 11 | Up B | Crescendo | 5% | 10 / 6 / 22 | Spin the baton overhead like a helicopter and rise quickly as the orchestra builds to a frantic finish. |
| 12 | Down B | Metronome | 3% | 16 / 1 / 22 | Place a temporary marker on the floor. It emits three upward pulses. A rival can destroy it. Each Peck has one active marker. |
| 13 | Hold X | Fortissimo | 9–16% | 17–47 / 4 / 22 | Raise the baton, then conduct an explosive burst of sound around Peck. The blast briefly blows his hat off. |
| 14 | Hold side X | Off Key | 12–20% | 22–52 / 4 / 29 | Swing an oversized piano key horizontally. Peck's strongest sideways finisher hits a painfully wrong note. |
| 15 | Hold up X | Grand Finale | 11–19% | 20–50 / 5 / 27 | A miniature pipe organ springs up beneath Peck. The pipes extend to launch rivals vertically, then retract. |
| 16 | Hold down X | Bass Drop | 9–17% | 21–51 / 6 / 27 | Strike a huge bass drum to send shockwaves along the floor on both sides. Peck looks appalled at how much he enjoyed that. |
| 17 | LB then forward | You're Out of the Band! | 7% | 10 / 1 / 15 | Tear up the rival's audition paperwork and boot them forward. |
| 18 | LB then back | Orchestra Pit | 11% | 16 / 1 / 22 | Hook the baton around the rival and spin them backward into an imaginary orchestra pit. Peck's strongest horizontal throw. |
| 19 | LB then up | First Chair | 6% | 10 / 1 / 15 | Seat the rival on a folding chair. It snaps shut like a spring and launches them upward for an aerial follow-up. |
| 20 | LB then down | Practice Makes Perfect | 5% | 11 / 1 / 17 | Rush the rival through a tiny piano exercise. Slam the keyboard lid for a short upward bounce. |
| 21 | Dash X | Late for Rehearsal | 8% | 9 / 6 / 21 | Rush forward checking a pocket watch. Accidentally collide with a rival and send them diagonally upward. |
| 22 | RB + X + B | Symphony of Destruction | 27% | 49 / 37 / 36 | An orchestra of extravagantly dressed animals plays three synchronized shockwaves through the marked area. A huge golden gong delivers the finishing launch. |

**Encore in a crowd.** The final beak strike of One, Two, Three! and the final sweep of Tap Dance are the two approved triggers. The earlier taps and steps never repeat. If the finisher reaches three rivals, show one repeat at its original position. To cover a landing, finish Tap Dance on empty floor and move to the side. A rival who lands on the marked spot as the countdown expires can still get hit.

**First playtest rule.** Start the countdown when the finishing strike becomes active. An interruption before that moment leaves no warning. While a warning is visible, another finisher from that Peck deals its ordinary attack but leaves the earlier countdown and location intact. Try this first so opponents can rely on the warning. Each other Peck has an independent countdown. Metronome has a separate marker slot.

**Beak Dive.** Peck has to go offstage to reach a hanging opponent. The meteor grants no [ledge clip](../game-plan.md#ledge-interactions). If he misses over open air, there is no floor to catch his beak.

**Symphony of Destruction.** The crowd gives the orchestra a standing ovation. Peck bows, then realizes everyone is applauding the triangle player. Keep the other fighters in control and the stage edges visible throughout. For the [short presentation](../game-plan.md#cast-relationships-and-character-pages), shorten the bow while preserving the warnings, shockwaves and gong timing. The [shared ultimate rules](../game-plan.md#combat) keep this move disabled in Ranked.

## Four enhanced specials

Hold RB with the matching special. Each costs one Showmanship segment. Follow the [shared meter rules](README.md#spending-showmanship).

| Base | Enhancement | What to watch for |
| --- | --- | --- |
| 09 · Drumroll | **Thunderous Applause** speeds up the beak strikes and ends in an explosive drumbeat that launches diagonally upward. | Keep the final beat distinct as the warning marks fill faster. |
| 10 · Marching Orders | **Military Precision** brings in two ghostly marching-band members to extend Peck's reach. | Peck and both musicians share a single finishing hit per rival for the whole activation. Show where the formation ends. |
| 11 · Crescendo | **Flight of the Bumblebee** raises recovery height by 25% and adds limited horizontal steering. | Peck's hat spins independently of his body. Follow the baton to track the ascent. |
| 12 · Metronome | **Double Time** produces five faster upward pulses. | Rivals can destroy the marker. It occupies the same one-marker slot as the base special. |

## Character performance

Use the [shared taunt timing](README.md#spending-showmanship). Keep the props cosmetic, including the scroll dangling off the edge. Caption the spoken jokes and show Peck's embarrassment even with commentary muted.

| D-pad | Taunt | Finish pose |
| --- | --- | --- |
| Up | A Little Flat | Listen to a tuning fork. "You're approximately three octaves below acceptable." |
| Right | Uncultured | Adjust his glasses and peer through a miniature opera telescope. "How dreadfully pedestrian." |
| Down | The Sneeze | Try desperately to hold it in. Sneeze in the rhythm of DJ Claws's remix. The crowd cheers. Peck looks mortified. |
| Left | Constructive Criticism | Unroll a list of the rival's mistakes. The paper crosses the floor and keeps tumbling offstage. |

- **Entrance.** Conduct a miniature marching band. It marches straight past him.
- **Idle.** Rehearse an elaborate conducting gesture, correct an imaginary musician and meticulously rearrange his feathers.
- **Victory.** Conduct his own triumphant fanfare. Demand a second round of applause.
- **Defeat.** Blame the acoustics. Snap the baton, recognize his favorite and immediately try to fit the pieces back together.

## Reading the rhythm

Give every rhythm mechanic a visible timing indicator. The player should be able to predict the next beat with music and effects muted. Keep owner symbols, shapes and motion readable with reduced flashing and without relying on color.

| Action | Proposed visual cue | What to check with audio off |
| --- | --- | --- |
| Encore | A hollow ring closes around a fixed note at the original strike. | Identify where the repeat will land after Peck leaves. |
| Drumroll | A row of drum marks fills toward a larger final beat. | Distinguish an extended roll from the finishing strike. |
| Marching Orders | A baton trail narrows toward a pointed tip as the final swing approaches. | Tell when steering ends. |
| Crescendo | Feather shapes rise beside the baton as the spin accelerates. | Read takeoff and ascent without the orchestra. |
| Metronome | A swinging needle counts down to each pulse. Three solid marks disappear one at a time. Show five for Double Time. | Predict the next pulse and count how many remain. |
| Symphony of Destruction | Mark the affected area. Three bars count down the waves, then a gong outline closes around the final beat. | Tell the last shockwave from the finishing launch while the orchestra plays in the background. |

## Starting balance

- **Movement.** Match Ruckus's weight and run speed. Use 95% of his horizontal air speed and one air jump.
- **Encore.** The last strike of One, Two, Three! or Tap Dance contributes 4% of the sequence's 6% damage. An Encore adds 2% before combo scaling. The repeat still appears 24 frames after the finishing strike on a miss.
- **Drumroll.** Deal 10% normally or up to 14% when held. Add eight recovery frames at full extension. Thunderous Applause plays the sequence faster.
- **Marching Orders.** Deal 10% total. Military Precision extends the formation by half a character width on each side at the same damage.
- **Recovery.** Crescendo rises three character heights. Flight of the Bumblebee rises 3.75 heights with limited steering. Both versions deal 5% during the initial ascent.
- **Beak Dive.** The direct meteor deals 12%. A late hit deals 6%.
- **Symphony of Destruction.** Give 48 complete warning frames before the first wave. Three 3% waves and an 18% gong deal 27% combined before scaling.

### Marker timing

| Marker | Pulse ticks after placement | Damage per pulse | Total before scaling |
| --- | --- | --- | --- |
| Metronome | 30, 60, 90 | 3% | 9% |
| Double Time | 18, 36, 54, 72, 90 | 2% | 10% |

One direct attack breaks either marker. Both versions share a one-second cooldown for that Peck after destruction or expiration. An uninterrupted marker placed on tick 0 ends on tick 90 and becomes available again on tick 150. If destroyed on tick 25, it becomes available on tick 85.

**First playtest choices.** Keep the current marker until it expires or is destroyed. Ignore attempts to replace it while active. Resolve a direct hit before a pulse on the same tick so the defender can silence the beat at the last moment. Check availability before spending meter.

### Timing details to try

Use four 1% taps on frames 8, 12, 16 and 20 for Drumroll followed by a 6% beat on frame 24. Add up to four taps when held. Try three frames between enhanced taps. Split Marching Orders into a 3% opening and 7% finish. Let the enhanced recovery steer half a character width either way. Try 12 extra landing frames for a missed Beak Dive that sticks in the floor. Test the ultimate waves on frames 49, 61 and 73 with the gong on frame 85.

## Prototype and open decisions

The [fighter data](../../data/fighters/maestro-peck.json) records the air jump, Encore delay and multipliers, eligible finishers, pulse count and shockwave count. The [headless timing prototype](../../game/simulation/peck.gd) schedules events and produces countdown data. Playback speed and soundtrack changes cannot move a beat. Each Encore event carries its damage and knockback multipliers. The prototype also calculates drum spacing, the height bonus and one finishing hit per rival across all three marchers. Collision detection, launch physics, visual and audio cues, and controller play remain open.

Repeats, marker pulses, shockwaves and the gong cannot trigger Encore. The [tests](../../game/tests/peck.gd) cover both approved marker schedules, one-hit destruction, shared cooldowns and independent marker owners. Some tests use shorter intervals to force simultaneous beats. The exact timing of Drumroll and the ultimate's later beats, along with behavior on moving platforms, still needs playtesting.

## Controller exercises

1. Strike near a ledge and immediately move toward center. Ask the other player to point out the next strike before it happens. Repeat with the sound off.
2. Place a Metronome, wait for one pulse and destroy it. Try Double Time immediately, then one second later. Check that the early attempt spends no meter and that the old countdown disappears.
3. Try a mirror match with two Pecks. Cross their warnings, then repeat with eight players and reduced effects. Ask which mark belongs to which player.
4. Hold Drumroll, then release early on the next attempt. Check whether a beginner can spot the difference and use the opening after the longer version.
5. Interrupt One, Two, Three! after the second tap, then let the beak strike finish on the next attempt. Check that only the completed strike leaves a warning. Repeat with Tap Dance.
6. In Party, trigger the orchestra while a rival destroys a Metronome. Count three waves and one gong. Have a third player recover outside the marked area and check that the camera keeps their ledge in view.
7. Finish Tap Dance short of a rival. Have them step onto the mark just as the repeat lands. Compare the repeat's damage and knockback with a direct finishing sweep on a fresh target.
8. Try First Chair into Cymbal Crash and Practice Makes Perfect into Tap Dance. Give the defender chances to drift, dodge or interrupt. Record which responses work.
7. Line up three rivals across Military Precision. Put one where Peck and both musicians overlap. Verify one finishing hit per rival even if contact lasts several frames.
8. Compare normal and enhanced Metronome on the same floor. Destroy Double Time just before its fifth pulse. Verify that the countdown clears and no delayed hit lands.
9. Try each directional taunt beside a downed opponent. Interrupt the performance just before the last pose and confirm that no meter is awarded.
