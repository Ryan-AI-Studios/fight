# Madame Shatter, the disappearing magician

[Roster](../game-plan.md#meet-the-performers) · [Movement](../game-plan.md#fighter-specific-jumps) · [Controls](README.md#reading-the-move-lists)

**Proposed playtest design.** Madame Shatter is a porcelain magician with painted lashes, gold repair seams and a floating teacup hat. She is a nimble, low-weight trickster who marks a visible spot and can briefly disappear to reappear there. The opponent always sees the mark and gets a chance to cover it. Shatter is Gus's fragile friend. Her former partner Madame Strings is her rival after their disastrous disappearing act.

**Appearance and voice.** Keep her broken-then-mended porcelain silhouette readable with a broad teacup hat, expressive painted eyes, gold seams, and a few floating ceramic fragments that orbit without changing her collision shape. Her voice is theatrical and precise until a piece rattles loose. Her recurring joke is that every accident is “part of the illusion.”

**How she plays.** Shatter sets a single mark, pressures from unusual angles, and risks a short-range swap to escape or attack from the other side. She is light and has modest direct launch power. The mark is a visible destination that opponents can watch, occupy, or punish. Her swaps do not grant invincibility.

## Starting balance

Compare movement with Ruckus at 100%. These are proposed starting values for playtesting.

| Attribute | Relative to Ruckus |
| --- | ---: |
| Weight | 78% |
| Running speed | 112% |
| Acceleration | 120% |
| Air steering | 125% |
| Jump height | 105% |

Shatter has two air jumps, one air dodge, and the shared recovery special. Her light weight makes missed swaps and edge pressure risky. She has no wall jump or ledge clip in this proposal.

## The gold mark

Her passive, **Gilt Edge**, lets Shatter keep one **mark** on a solid platform at a time. Down + B places it at her feet (or replaces the old mark) with a bright gold ring and a small teacup silhouette. The mark lasts six seconds, follows a moving platform, and disappears if that platform breaks. It is visible to every player and has no hitbox. Place it while grounded and recover for 16 frames. A successful swap consumes the mark.

Side + B begins a 12-frame trick. Shatter stays at the starting point through frame 6. On frame 7 Shatter reappears at the mark if it remains valid and within four Ruckus widths. Otherwise the move fizzles in place. She keeps her facing and momentum is reduced to 25% on arrival. An occupied ring redirects her to the nearest safe point on the approach side within half a width, facing the rival. If that fails, or a solid wall separates the two positions, the move fizzles. Measure range along the XY line between the starting point and the ring. The move has no invincibility or armor. An attack can hit her during startup or arrival. Grabs work throughout. After a successful swap she cannot place another mark for 45 frames. A fizzle has 30 frames of recovery. One mark and one swap can be active per Shatter, independent in doubles.

Keep the ring visible through effects and make its destination consistent with the combat plane. A rival can stand on the mark, attack its arrival point, or force Shatter to spend the move before approaching it. The mark never conceals a player or makes an attack unavoidable.

## Ground and aerial attacks

| Slot | Input | Move | Damage | What Shatter does | How to respond |
| --- | --- | --- | ---: | --- | --- |
| 01 | Ground X | Porcelain Taps | 6% | Flicks two quick shards from her knuckles, then bumps forward with her teacup hat. | Shield through the taps and punish the short reach. |
| 02 | Ground side X | Grand Reveal | 10% | Whips a silk scarf forward. A ceramic dove pops out at the tip and bumps the rival away. | Step back from the scarf's short pause, then approach. |
| 03 | Ground up X | Tip the China | 8% | Tips her floating teacup hat upward. It spins once and clips overhead. | Move off the center line before the hat rises. |
| 04 | Ground down X | Sweep the Stage | 7% | Crouches and sweeps a wand along the floor, scattering harmless-looking saucers that are part of the strike. | Jump the low sweep. |
| 05 | Air X | Shard Carousel | 8% | Tucks into a quick spin as three orbiting porcelain pieces fan outward. | Stay outside the orbit until the last piece passes. |
| 06 | Air side X | Rabbit Out | 10% | Lunges sideways beneath a silk top hat and kicks it forward on landing. | Change height or shield the landing kick. |
| 07 | Air up X | Floating Teacup | 7% | Sends her teacup hat upward, then pulls herself after it with a ribbon. | Drift away from the hat's path. |
| 08 | Air down X | Drop the Act | 12% | Drops straight down with a wand-point. A precise tip hit sends the rival downward as a meteor. | Move aside and punish her landing recovery. |

Shard Carousel deals 2%, 2% and 4%. The pieces return immediately to her orbit.

## Four specials

| Slot | Input | Move | Damage | What Shatter does | How to respond |
| --- | --- | --- | ---: | --- | --- |
| 09 | Neutral B | Empty Cabinet | 0% | Opens a painted cabinet. After a 20-frame cue, she appears a short step behind herself. No mark is needed. | Watch the door, cover both sides, or interrupt the windup. |
| 10 | Side B | The Disappearing Act | 8% | Appears at the mark on frame 7 and lashes out with a ribbon on frame 12. | Watch the mark, occupy the destination, or hit her during startup. |
| 11 | Up B | Hat and Hare | 0% | Tosses the teacup hat upward and is lifted after it. Steer modestly while rising. | Track her actual body and contest the predictable arc. |
| 12 | Down B | Set the Mark | 0% | Places or replaces her single gold destination ring at her feet. | Watch the marked platform and be ready to guard its arrival point. |

The Disappearing Act's ribbon reaches a short distance in front of Shatter on frame 12. It deals 8% only if the lash connects. It does not automatically hit a rival standing on the mark. A blocked lash leaves her 22 frames to recover. If the mark is invalid or farther than four Ruckus widths, she reappears in place with 30 frames of recovery. Her arrival has no invulnerability.

Empty Cabinet leaves the mark untouched. It moves her 0.75 Ruckus widths backward relative to her facing and has no hitbox. If blocked by a wall she stays put. It can be grabbed or interrupted during its 20-frame startup and 8-frame exit.

## Charged attacks

| Slot | Input | Move | Damage | What Shatter does | How to respond |
| --- | --- | --- | ---: | --- | --- |
| 13 | Hold X | Shatterproof | 10–18% | Draws back one arm, then thrusts a fan of porcelain shards forward. | Interrupt the long windup or step behind the fan. |
| 14 | Hold side X | Saw Her in Half | 12–22% | Opens a hinged magician's box and snaps it shut around the space ahead. | Leave the marked box outline before the lid closes. |
| 15 | Hold up X | The Big Finish | 10–20% | Floats the teacup high, then drops a sparkling burst straight down around her. | Move away from the cup's shadow during the windup. |
| 16 | Hold down X | Broken Pieces | 9–17% | Drops to pieces and sends a low gold-seam shockwave left and right. | Jump the floor-level wave or interrupt her charge. |

Charged attack timing, commitment, and launch scaling follow the shared move-list rules. All anticipation is interruptible. The props and shards do not linger after their attack ends.

## Throws

Throws use the shared grab and direction-selection rules. Read forward and back from Shatter's facing at the catch.

| Slot | Input | Move | Damage | What Shatter does | How to respond |
| --- | --- | --- | ---: | --- | --- |
| 17 | LB then forward | Trapdoor Escape | 8% | Opens a tiny trapdoor under the captive and drops them forward onto the stage. | Save a jump if the throw sends you near an edge. |
| 18 | LB then back | Wrong Twin | 9% | Produces a porcelain double behind herself. It bumps the captive backward. | Watch the space behind Shatter after the catch. |
| 19 | LB then up | Floating Audience | 8% | Balances the captive on her teacup hat, then tosses them upward. | Drift away from her overhead follow-up. |
| 20 | LB then down | Pick a Card | 7% | Flicks a huge playing card across the floor. The rival bounces upward at its edge. | Prepare to defend against a quick grounded follow-up. |

## Dash attack and ultimate

| Slot | Input | Move | Damage | What Shatter does | How to respond |
| --- | --- | --- | ---: | --- | --- |
| 21 | Dash X | Silk Escape | 9% | Runs under a red curtain and pulls it down behind her, bumping rivals in its path upward. | Jump the curtain edge or punish her run if it misses. |
| 22 | RB + X + B | Now You See Everything | 30% | Marks a broad rectangle with gold rings. Shatter appears at three visible points, striking each time before a final burst. | Leave the marked area or interrupt the one-second warning. |

**Now You See Everything.** The rectangle and each of three arrival rings remain visible for the full warning and active sequence. The move takes place in the arena while all players retain control. Each pass deals 5%. The final burst deals 15%, for 30% maximum. Check who is inside at each hit. Interrupting the one-second warning costs Shatter two segments. Activation spends all four even if nobody is hit. Keep the outer boundary clear and make each destination readable at the eight-player camera distance.

## Four enhanced specials

Spend one Showmanship segment at startup. With less than one segment, perform the base special.

| Base | Enhancement | How to respond |
| --- | --- | --- |
| 09 · Empty Cabinet | **Cabinet of Mirrors** adds a second painted door after the first. Shatter's real exit is indicated by a gold seam. | Read the seam and punish the exit. The extra door has no hitbox. |
| 10 · The Disappearing Act | **Now You Don't** increases the valid mark range to six widths and makes the arrival lash deal 11%. No added protection. | Cover the mark and strike her during startup or arrival. |
| 11 · Hat and Hare | **High Hat** rises 30% higher and permits one steering correction. | Intercept her at the apex or wait for the landing. |
| 12 · Set the Mark | **Quick Change** places the mark one width ahead on the same platform if there is room, otherwise at her feet, and reduces placement recovery by 8 frames. | The gold ring still shows the exact destination. Move to contest it. |

## Taunts and character performance

All taunts take 48 frames and follow shared knockdown-taunt rules. Props are cosmetic and have no hitboxes.

| D-pad | Taunt | Finish pose |
| --- | --- | --- |
| Up | The Amazing Shatter | Raises both arms. One porcelain piece falls off. She catches it and bows as if planned. |
| Right | No, Really | Gestures at an empty cabinet. A tiny dove walks out, looks at the audience, and walks back in. |
| Down | Emergency Repairs | Takes out a little glue pot and carefully dabs a gold seam. The lid sticks to her finger. |
| Left | Choose a Card | Fans three blank cards, picks one, and reveals a tiny portrait of Madame Strings. She quickly hides it. |

- **Entrance.** A curtain opens on an empty cabinet. Shatter's teacup hat floats out. She tumbles after it, snaps herself back together, and bows.
- **Idle.** Her floating hat slowly circles. She checks a gold seam, then pretends the loose porcelain rattle came from backstage.
- **Victory.** She steps into an empty frame, reappears in a grand pose, and takes a bow. A teacup lands upside down on her head.
- **Defeat.** She breaks into neat pieces. One eye blinks from a shard. Her pieces pull themselves into a tidy pile as she sighs.

## Cast interactions

Keep scenes skippable. No scene changes combat state.

**With Granite Gus.** Before a match, Gus carefully places a glue pot beside Shatter. After Shatter rescues Gus in a Tour scene, he checks his pocket. She asks, “Did the glue survive?” Their shared victory pose ends with Gus holding up a tiny repair brush while Shatter insists she is “perfectly assembled.”

**With Madame Strings.** Their disappearing act failed when the puppet pulled the wrong thread. Both accuse the other of sabotage. Neither knows the puppet caused it. In their entrance, Shatter opens a cabinet and Strings's puppet pops out. Strings points at Shatter. Shatter points at the puppet. On a shared win, they start a synchronized bow, but the puppet quietly turns Shatter's mark around so both bow toward the wrong side.

## Playtest exercises

1. Compare Shatter's run, jump height and air steering with Ruckus at 0%, 100% and 150%. Check whether her low weight creates a clear cost for her mobility.
2. Place a mark on each side of the stage, then replace it. Confirm only the newest ring is active and its six-second timer is obvious.
3. Place the mark on a moving platform, ride it, then break the platform in Party rules. Confirm the ring follows and then disappears.
4. Try the swap at four widths and just beyond. Repeat with a rival occupying the destination, a wall behind it, and the mark disappearing during startup.
5. Attack, grab, shield and parry Shatter during the vanish and reappearance. Confirm the swap never grants invulnerability and the lash is separately defendable.
6. Use Empty Cabinet near a wall and at an edge. Verify it moves backward relative to facing and cannot be mistaken for the gold mark swap.
7. Recover after spending both jumps and Hat and Hare. Compare the ordinary and enhanced rise, then verify ledge grab restores only the recovery special.
8. Hit Drop the Act at its tip and with its body. Confirm only precise contact produces the meteor.
9. Try each charged attack against a shield, an interrupt, and a rival who leaves the visible attack area at the last moment.
10. Interrupt the ultimate on its last warning frame. Then dodge each marked pass separately and check damage totals and meter payment.
11. Play with eight fighters, reduced effects, and sound off. Confirm the mark and ultimate arrival rings remain distinct from player markers and stage hazards.
12. Try Shatter and Strings together, skip their entrance, and win with both. Verify the scene has no gameplay effect and stays skippable.

## Prototype scope

The [tuning data](../../data/fighters/madame-shatter.json) lists all 22 proposed moves. The [headless prototype](../../game/simulation/madame_shatter.gd) and [regression tests](../../game/tests/madame_shatter.gd) cover the mark and swap. Full match integration, controller feel and animation remain open.
