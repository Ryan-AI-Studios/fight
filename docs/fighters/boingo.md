# Boingo, the rubber seal

[Roster](../game-plan.md#meet-the-performers) · [Movement](../game-plan.md#fighter-specific-jumps) · [Ledges](../game-plan.md#ledge-interactions)

Boingo thinks everyone came to play. Dusty dares him to try ever bigger stunts. Big Top is still waiting for the applause Boingo got for landing nose-first in a cake.

**Acting direction.** Keep him cheerful and fearless. He speaks entirely through honks, squeaks, flipper claps and facial expressions. Give the turquoise body a white belly, huge red nose, yellow bow tie and tiny striped circus hat. Stretch him on takeoff and squash him on impact. Let a big hit leave him comically misshapen for a moment. The [gameplay shapes](../adr/0001-keep-combat-on-a-2d-plane.md) stay predictable while the model deforms.

**Play him like this.** Boingo is a lightweight beginner fighter with average running speed, excellent aerial steering, one ground jump, one air jump and strong recovery. Put a pad where a rival wants to land. Get there first to bounce above them, or let them take it and meet them in the air. A rival can steal the pad to escape.

## Approved moves

**Elastic Rebound** automatically bounces Boingo away from a wall once per airborne sequence when he moves under his own power. Enemy knockback cannot activate it. A player launched into the wall can still try the [standard tech](../game-plan.md#teching-and-directional-influence).

**Two separate bounces.** Human Cannonball has its own single wall ricochet. During the special only its ricochet can trigger. Once the move ends, Boingo can still use an unspent Elastic Rebound on a later wall contact before landing. Using the passive first also leaves the special's ricochet available. The two never activate on the same contact.

**Starting values.** All 22 moves are approved. Damage values for the four throws and the dash attack remain provisional. The ultimate has 48 approved warning frames. Other timings are playtest proposals. Read [timing](README.md#reading-the-move-lists) as first contact / active frames / recovery at 60 frames per second. Use the middle number for travel on recovery, for the placement event on Bouncy Business and for the capture window on The Big Bounce.

| # | Input | Move | Damage | Frames | Action and response |
| --- | --- | --- | ---: | --- | --- |
| 01 | Ground X | Happy Claps | 5% | 5 / 8 / 10 | Clap the flippers rapidly, then slap the rival forward with one exaggerated swing. |
| 02 | Ground side X | Honk Honk | 7% | 9 / 3 / 16 | Stretch the neck to poke a distant rival with the red nose. The nose squeaks on contact. |
| 03 | Ground up X | Balancing Act | 6% | 8 / 4 / 14 | Balance a colorful circus ball on the nose and bounce it overhead to launch a rival upward. |
| 04 | Ground down X | Banana Peel | 4% | 7 / 4 / 13 | Slip onto the belly and slide a short distance, sweeping rivals off their feet. |
| 05 | Air X | Rubber Band | 5% | 6 / 6 / 14 | Stretch both flippers outward and spin like a helicopter to strike nearby rivals. |
| 06 | Air side X | Belly Bump | 9% | 11 / 4 / 18 | Inflate the belly and thrust it forward with a loud rubbery boing. Launch the rival strongly sideways. |
| 07 | Air up X | Beach Ball | 5% | 7 / 4 / 13 | Round into a ball and bump a rival upward. Follow with another aerial. |
| 08 | Air down X | Pancake Express | 11% | 15 / 4 / 24 | Stretch vertically, plunge and flatten on impact. A precisely timed hit sends the rival straight down for a meteor. A late hit deals 5%. |
| 09 | Neutral B | Bouncy Business | 0% | 14 / 1 / 16 | Place a rubber bounce pad anyone can use. It lasts six seconds. Each Boingo has one active pad. Placing a new one replaces his old one. |
| 10 | Side B | Human Cannonball | 9% | 13 / 12 / 24 | Compress into a ball and shoot forward. Ricochet once off a solid wall. A miss leaves Boingo exposed. |
| 11 | Up B | Inflate-A-Seal | 0% | 12 / 18 / 20 | Inflate like a balloon, then squeal as escaping air propels Boingo upward. A ledge grab restores this recovery move while a spent air jump stays spent. |
| 12 | Down B | Flipper Flop | 8% | 11 / 4 / 22 | Flatten into a pancake and spring up to launch nearby rivals. Time the flattening to absorb one ordinary strike. Grabs and heavy attacks beat it. |
| 13 | Hold X | Pop Goes the Seal | 8–15% | 16–46 / 4 / 21 | Inflate into a worried-looking sphere, then blast out compressed air at close range. The longer Boingo holds the charge, the more worried he looks. |
| 14 | Hold side X | Super Honk | 11–19% | 21–51 / 4 / 28 | Pull the red nose back like a slingshot. Release it with a deep foghorn blast for Boingo's strongest horizontal finisher. |
| 15 | Hold up X | Jackpot | 10–17% | 18–48 / 5 / 24 | Juggle three circus balls and smash them together overhead to launch rivals vertically. The scattered balls are harmless. |
| 16 | Hold down X | Flipper Snatcher | 8–15% | 20–50 / 4 / 30 | Strike the floor on both sides away from ledges. At the lip, visibly coil a flipper and snap it down over the edge. On a miss the flipper retracts slowly, leaving Boingo open. |
| 17 | LB then forward | Fetch! | 7% | 9 / 1 / 14 | Toss the rival forward and clap expectantly, waiting for them to come back. |
| 18 | LB then back | Return to Sender | 10% | 15 / 1 / 20 | Stretch around the rival like a rubber band and sling them backward. Boingo's strongest horizontal throw. |
| 19 | LB then up | Balancing Buddy | 5% | 9 / 1 / 14 | Balance the rival on Boingo's nose, then sneeze them skyward for an aerial follow-up. |
| 20 | LB then down | Whoopee Cushion | 5% | 10 / 1 / 16 | Set the rival on an enormous whoopee cushion. Belly-flop onto it for a short upward bounce and an absurd sound. |
| 21 | Dash X | Slip 'N Slide | 7% | 8 / 6 / 21 | Dive onto the belly and scoop a rival upward with the nose. On a miss, skid helplessly before regaining control. |
| 22 | RB + X + B | The Big Bounce | 26% | 49 / 6 / 36 | Inflate a giant bouncy castle across a marked section of the arena. Rivals caught inside ricochet between the walls. A giant inflatable seal bursts through the roof and launches them skyward. |

**At the ledge.** Flipper Snatcher is Boingo's only [ledge clip](../game-plan.md#ledge-interactions). Hold down and attack to charge it. Tapping the same direction gives Banana Peel, which stops at the lip. To meteor a hanging rival with Pancake Express, jump offstage and line up the hit. Boingo's long flippers and exaggerated poses never extend an attack through the stage.

**The Big Bounce.** As the castle deflates with an embarrassingly long squeak, Boingo applauds himself. Keep the ground warning readable during inflation. Let players outside the castle continue fighting. In short presentation mode, trim the deflation gag while preserving the attack timing. Use the [shared ultimate rules](../game-plan.md#combat) including the Ranked restriction.

**Flipper Flop and Cushion Crew.** Boingo springs up even when nobody strikes him. [Ruckus](ruckus.md) needs a frontal strike to catch an attacker. Boingo takes damage and finishes the move through one ordinary hit, or two with Extra Fluffy. A heavy strike or grab interrupts either version.

## Four enhanced specials

Hold RB with the matching special. Each upgrade costs one Showmanship segment. Use the [shared meter rules](README.md#spending-showmanship).

| Base | Enhancement | What to watch for |
| --- | --- | --- |
| 09 · Bouncy Business | **Super Trampoline** is 50% wider and sends fighters 25% higher. | Everyone gets the stronger bounce. It occupies Boingo's one pad slot for the same six seconds. |
| 10 · Human Cannonball | **Pinball Wizard** permits two wall ricochets with limited steering between them. | Each rival can take damage once per activation, even if Boingo crosses their path on the return trip. Elastic Rebound stays separate. |
| 11 · Inflate-A-Seal | **Party Balloon** increases recovery distance by 25% and lets Boingo briefly delay the ascent. | The little hat clings to his ballooning head. Watch the release before committing to an interception. |
| 12 · Flipper Flop | **Extra Fluffy** absorbs two ordinary strikes before springing up with a stronger launch. | A third ordinary hit interrupts the move. A grab or heavy strike beats it immediately. |

## Character performance

Each directional taunt uses the [shared taunt rules](README.md#spending-showmanship). Keep the jokes cosmetic. In the menu, identify Standing Ovation as Boingo's left taunt to distinguish it from Max's neutral aerial.

| D-pad | Taunt | Finish pose |
| --- | --- | --- |
| Up | Fish, Please! | Shake an empty bucket and turn enormous pleading eyes toward the crowd. |
| Right | Honk Solo | Squeeze out a tune on his nose. Occasionally the last note goes spectacularly wrong. |
| Down | Nap Time | Curl into a ball and fall asleep. A giant nose bubble swells and pops. |
| Left | Standing Ovation | Applaud the opponent and proudly hold up a 10/10 scorecard upside down. |

- **Entrance.** Bounce twice inside a huge beach ball and burst out.
- **Idle.** Balance increasingly absurd objects on his nose until the whole stack tumbles.
- **Victory.** Accept an enormous fish and struggle to lift it.
- **Defeat.** Celebrate the winner with such delight that everyone wonders whether Boingo noticed the result.

## Starting balance

Use Ruckus's dimensions as the reference for pad size and recovery distance. The [fighter data](../../data/fighters/boingo.json) stores the approved starting values.

- **Movement.** Match Ruckus's run speed. Set horizontal air speed to 110% of his. Target 110% of his launch distance from the same ordinary hit.
- **Pads.** A regular pad spans two character widths and lifts riders two character heights. Super Trampoline spans three widths and lifts them 2.5 heights. A rider who bounces on tick 10 can reuse that pad on tick 40. Other riders can bounce immediately, including on tick 10. Keep spent air jumps and recovery moves spent.
- **Pinball.** Both versions deal 9% per rival. Pinball Wizard allows up to 15 degrees of steering between ricochets.
- **Recovery.** Inflate-A-Seal rises 3.2 character heights. Party Balloon rises four heights and can delay release by up to 12 frames. Neither grants invincibility.
- **Defense.** Both versions of Flipper Flop deal 8% and take ordinary damage during absorption. Extra Fluffy increases upward knockback by 20%. Test frames 5 through 10 as the initial flattening window.
- **Contact.** Happy Claps deals 5% total. Pancake Express deals 11% on a direct meteor and 5% on a late hit. Super Honk is the strongest horizontal finisher. Test 30 frames of recovery on a missed Flipper Snatcher.
- **Ultimate.** Give 48 full frames of warning before the first possible capture on frame 49. Limit damage to 26% per captive. The first two bounces deal 3% each. Extra contacts add nothing. The final launch deals 20% once.

## Prototype and open questions

The [fighter data](../../data/fighters/boingo.json) sets the pad lifetime to 360 simulation ticks and flags slot 16 as a ledge clip. The [headless prototype](../../game/simulation/boingo.gd) tracks each owner's pad, expiration, replacement and rider cooldowns. It budgets castle damage independently for each captive. A replacement starts with fresh cooldowns for the first playtest. It also selects a wall rebound, scales target distances, tracks which rivals Pinball Wizard has hit and checks which attacks interrupt a timed flattening. Steering, delayed ascent and the stronger launch still need a playable test. The [ledge check](../../game/simulation/defense.gd) takes the attacker's offstage status and hit overlap as inputs. Collision detection, pad physics, launch velocities, animations and controller play still need implementation.

**Details to test.** The prototype uses the distance to a reachable ledge to choose Flipper Snatcher's attack area. At exactly the reach limit it selects the ledge. Otherwise, when there is no ledge in range, the floor strike extends equally to either side. Test the transition before settling on a reach. Try resetting Elastic Rebound on solid ground and leaving it spent after a ledge grab or pad bounce. Check what happens when a player deliberately presses wall jump on the same frame.

**Controller exercises.**

1. Approach the same wall under your own power, after being launched and during Human Cannonball. Repeat with a second wall before landing. Watch for unintended extra height.
2. Place a pad on Flat. Have a rival use it first. Try two Boingos and a third player, replace one pad and verify the other remains. Repeat with hazards disabled.
3. Fight Ruckus. Time Flipper Flop against Glove Check, then have Ruckus wait, grab or release a full charge. Check that the flattening is readable with sound muted.
4. Spend the air jump and Inflate-A-Seal, catch the ledge and drop. Try the recovery again. Confirm the air jump stays spent.
5. Have a rival hang from each end of the stage in turn. Tap down and attack, then charge it. Repeat after the rival grabs the ledge again. Only the coiled flipper should connect from the deck. Check the opponent has time to respond after a miss.
6. Catch two rivals in the castle while a third recovers at the edge. Check that the third player can see the ledge throughout and continue moving. Replay with reduced effects and sound off.
7. Stand between two rivals at center stage and charge Flipper Snatcher. Repeat one step at a time toward each lip. Confirm the floor strike reaches both sides in the middle and the coiled flipper signals the switch before it snaps.
8. Try Balancing Buddy into Beach Ball, then Whoopee Cushion into Happy Claps. Have the other player steer away or defend to check which follow-ups they can escape.
9. Bounce a rival and Boingo on the same enhanced pad. Ricochet through one rival twice and another once. Verify two damage events across the three contacts.
10. Try each taunt with commentary muted and reduced effects. Check that the wrong note, bubble pop and upside-down card still make sense without sound. Interrupt the performances before they end and check that they award no meter.
