# The Greatest Showdown

A bright, comedic platform fighter for up to eight friends on one screen. Each performer has a different way to turn the same piece of scenery into an attack, an escape route, or a trap the opponent can turn around. The [Steam launch targets](design-brief.md#steam-launch-targets) set the scope. Ruckus and Max, the ringmaster, anchor the cast. Granite Gus, the stone strongman, joins them as the first confirmed heavyweight. The other 14 fighters, seven remaining venues, and encounter details are proposals unless marked as agreed.

## World and presentation

Creatures, robots, and oddballs put on a traveling stunt show. At each stop, performers improvise with the local attractions in front of a live crowd. A player who learns to read the tilt of a springboard during a solo boss fight can use that knowledge against a friend on the same set.

**Art direction.** Build stylized 3D cartoon performers with exaggerated proportions, expressive faces, oversized hands and feet, saturated color blocks, and smooth, polished surfaces. Give each fighter a distinctive outline and a stance that suggests how they move. Check the silhouette at the widest eight-player camera distance. Test entrances and victory poses up close, where eyebrows and small visual gags can carry a joke.

**Comedy and voice.** Keep the show broadly family-friendly with slapstick, exaggerated reactions, sarcastic commentary, and occasional mild innuendo. Give each fighter a recognizable sound, from laughter and exertion to taunts and short victory lines. A creature can perform the entire role through vocalizations. The ringmaster opens with the polished delivery of a professional announcer. When a bridge falls apart, a dry “That concludes the load test” gives the crash room to land.

**Match presentation.** Give fighters clear anticipation, impact, and recovery poses and distinct sounds for shield, grab, knockdown, and ring-out. Use hitstop, particles, and camera framing to sell big hits. During a crowded match, keep the camera inclusive and prioritize warning sounds over repeated vocal reactions. Reserve dramatic zooms for confirmed endings or replay highlights, when nobody will lose sight of an active fighter.

### Ruckus and the ringmaster

Ruckus is a disgruntled stagehand. He wants the rig fixed so he can clock out. One improvised stunt makes him the audience's favorite, and Max is furious. The harder Max tries to rig the show against him, the more chances Ruckus gets to improvise.

**Ruckus.** [A · The Rigger](../art/concepts/ruckus/a-rigger.png) is the approved reference. Keep the orange gloves with cream stars, blue overalls, yellow neckerchief, and high striped tail readable at the widest camera distance. The [other studies](../art/concepts/ruckus/README.md) are costume and expression references.

**Springboard reversal.** Ruckus can shove the board during Gus's windup. If the reversed launch sends Gus out, Ruckus earns the knockout. His side special, Make Way, flips the board. Soft Landing cuts recovery from ten frames to six after a clean aerial hit if he lands during the move. On Flat it still works as a close-range attack. See [Ruckus's 22 moves](fighters/ruckus.md).

**Max.** [A · The Ringmaster](../art/concepts/max/a-ringmaster.png) is the approved design. Max is a towering human in a red tailcoat with a gold microphone and an enormous curled mustache. His public smile gets harder to hold every time the crowd chants for Ruckus. In the finale, he finally walks into the ring to show everyone how it's done.

**Dynamic commentary.** React to confirmed match events so a rollback correction cannot repeat a joke. Give combat cues and stage warnings priority. If several things happen together, play one timely line and let the rest go. Rotate lines and leave space between them. Max calls his own matches with shameless bias, even as the final boss. If two or more players pick Max, try one shared announcer voice. Let him object to the impostors once, then claim credit for whichever Max is ahead. Example lines follow.

| Moment | Max on the microphone |
| --- | --- |
| Ruckus enters the ring | “Would the owner of the unattended raccoon please report backstage?” |
| Ruckus reverses a rigged springboard | “Those arrows are for staff use only.” |
| A taunt gets interrupted | “A little early for the curtain call.” |
| A fighter misses the ledge | “Gravity remains undefeated.” |
| The bridge collapses | “That concludes the load test.” |
| Ruckus wins | “Who keeps letting that raccoon in here?” |
| A rival saves a teammate | “How touching. Do put him back.” |
| Max takes the stage | “Give me that microphone. Oh. I have it.” |
| Max takes the lead | “An entirely predictable display of excellence.” |
| Max loses the lead | “We're experiencing technical difficulties.” |
| Max launches himself out | “That was a rehearsal!” |
| Two players pick Max | “Security! There's an impersonator!” |

**Playable Max.** All players can select Max in versus from the first match. He commands space with a spotlight. His microphone, cane, and sweeping tailcoat help him steer opponents into position. Save the rigged attractions and extra phases for the [Arcade Tour finale](#the-finale-against-max). Beating him unlocks his final-boss costume. Fit the fan collar, golden boots, and white pompadour from [B · The Showman](../art/concepts/max/b-showman.png) to A's proportions. Equipping it preserves his normal versus reach, timing, damage, and hurtboxes.

**Spotlight.** When Max connects with a tailcoat sweep, the rival's position determines the launch. Outside his spotlight the hit sends them sideways. Inside it the hit sends them upward for a follow-up. A rival can leave the circle, shield the sweep, or interrupt Max. The spotlight belongs to his moveset and works with hazards off.

**Proposed controls and cues.** Tap neutral special to mark a patch of ground a short distance ahead. Max points his cane and an upward arrow appears in the light. Try a short duration and let the sweep do all the damage.

Try the move on Flat with stage hazards off. Test a rival just inside the light and just outside it. Then switch to a Competitive layout and put the rival on a platform overhead. Check the marked strip on the chosen surface in the gameplay plane so the decorative cone of light never catches a fighter on a higher deck. In a mirror match, show the owner's player symbol and allow one active mark per Max. Test whether spectators can predict the launch direction with commentary muted.

### Granite Gus

[B · Living Mountain](../art/concepts/granite-gus/b-mountain.png) is the approved design for Granite Gus. Keep the angular purple granite, low fists, tiny boots, striped singlet and championship belt. See [his 22 moves](fighters/granite-gus.md) and [the other studies](../art/concepts/granite-gus/README.md).

**The perfectionist.** Gus measures each lift to the inch and apologizes to the scenery when he breaks it. He can hold a perfect victory flex right up until a finger falls off. In his entrance, try having him mark his footing with a tiny stick of chalk. He dusts his hands and waits for absolute silence. Ruckus squeaks a sneaker.

**Ground slam.** Gus predicts where a rival will land and commits to a long windup. On ordinary terrain his slam launches nearby opponents upward. On the springboard it launches riders sideways. A heavy impact can destroy a marked surface if the rules allow it. With destruction disabled, the launch still works. Keep his ordinary slam above the lip of the ledge.

**Bedrock and Heavy Lifting.** When Gus is planted, his passive reduces knockback from small hits by 10%. He takes full damage. Grabs, strong hits and airborne launches work normally. He has one aerial jump. For Heavy Lifting he crouches, then rockets up with both fists overhead. He steers very little once airborne. His tiny legs tremble on landing.

### First playable matchup

Ruckus faces Granite Gus at [The Stunt Rig](arenas/stunt-rig.md) with one shared springboard. Gus wants a clean record lift. Ruckus keeps moving the board under his feet.

**Reversal.** Treat the board like a seesaw. The painted arrow marks the end that will launch its rider and which way they'll fly. Gus raises both fists. Ruckus can jump clear, interrupt him, or risk a last-second shove that swaps the active end. If Gus is standing on that end when his fists come down, he sends himself flying. Credit Ruckus if this launch sends Gus out. Gus wins when both contacts land on the same frame. See [shove timing and simultaneous contacts](fighters/README.md#springboard-reversal).

**Rivalry ideas.** Use a few seconds before the match or after the result for jokes that need a close-up. During play, leave both players in control.

| Beat | Proposed performance |
| --- | --- |
| Entrance | Gus draws a chalk line around the board. Ruckus nudges it one inch outside the line. |
| Leg day | Ruckus points at Gus's calves. “You ever do leg day?” Gus produces a training calendar. “February 29th. Never missed one.” |
| First reversed slam | Gus checks his landing spot. Ruckus studies the ceiling and whistles. |
| Victory | Ruckus measures the dent with his paws. If Gus wins, he holds up the entire springboard and says “Move it now.” |
| Tour challenge | Redirect three slams into marked targets before Gus finishes his act. Every fighter can tilt the board by landing on it. Ruckus can also shove it. |

**Playtest checklist.** Swap fighters after the first round. Ask each player to predict the launch before the next impact, land a hit, recover, and explain what happened when the board changed direction.

| Setup | Expected result |
| --- | --- |
| Gus slams beside Ruckus on the deck | Ruckus launches upward. A jump during the windup can avoid the hit. |
| Ruckus stands on the active end when Gus hits the board | Ruckus launches sideways once. The ground slam adds no second launch. |
| Ruckus reverses the board before impact with Gus on the newly active end | Gus launches himself. Ruckus earns the knockout if Gus flies out. A late shove cannot change a completed launch. |
| Shove and slam contact on the same frame | Use the board's existing arrow. Gus wins the tie. The shove cannot flip the board afterward. |
| Repeat on protected terrain with the board enabled | The board works. The floor remains intact. |
| Switch to Flat | The board is absent. Gus can still launch Ruckus upward and Ruckus can still shove Gus sideways. |
| Send Gus low, then far out to the side | One air jump and the rising special should save a low return. A wide launch should demand earlier steering. |

## Controls

All actions are remappable. Use these Xbox defaults and offer optional dedicated inputs for each Showmanship action. Update button prompts when a player remaps an action.

| Default input | Action |
| --- | --- |
| Left stick | Move and choose a direction for attacks. |
| Right stick | Perform a directional normal attack. |
| A or Y | Jump. Y is the second binding for the same action. |
| X | Normal attack. Hold to charge, then release to strike. |
| B | Special attack. |
| LB | Grab. |
| RB | Showmanship modifier. |
| LT or RT | Shield, dodge, parry, or tech according to timing and movement. |
| D-pad | Four taunts, one per direction. |
| Menu | Pause. |
| View | Match information. |

| Showmanship input | Action | Cost in segments |
| --- | --- | --- |
| RB + B | Enhanced special | 1 |
| RB + A | Attack cancel | 2 |
| RB + LT or RB + RT | Combo escape | 3 |
| RB + X + B | Ultimate attack | 4 on activation, 2 if interrupted during windup |

### Input tests for the first playable

- **Tap or hold.** Try starting the windup on the first frame of a grounded X press. A tap continues into the normal attack. Holding through the windup enters the charge. Compare quick taps against right-stick attacks and watch for unintended charges. Tune the timing with players holding controllers.
- **Overlapping commands.** Test the ultimate with X and B pressed in both orders while RB is held. Aim for a single action and one meter charge. Verify that a dedicated binding produces the same move, cost, and timing. Try the same combination in ranked, where ultimates are disabled, and check for accidental meter spending.
- **Two players on one keyboard.** Give each player a separate remappable key layout. Try simultaneous movement, jumping, shielding, and Showmanship inputs. Check that a key assigned to one player cannot act for the other. Repeat with six gamepads for a full local match.
- **Context.** Check grounded and aerial attacks, charging during a dash, and the transition from a grab to a throw. Test Menu during an online match separately from offline pause. Online pause behavior is still open.

## Combat

- Every fighter can shield, grab, and dodge. A shield blocks strikes. A grab catches a shielding opponent. A dodge can escape a grab, but a player who anticipates the dodge can wait and strike as it ends. Test that both players can tell why each exchange went their way or how to respond next time.
- Keep movement fast and responsive with enough weight for a landing or sharp turn to feel deliberate. Give each fighter a distinct jump count and limitations. Make remaining jumps and recovery options easy to read from the fighter's pose and effects.
- Make launch angles and knockback legible at low and high damage. A fighter who crosses a blast zone is knocked out even if a prop or hazard was the last thing to move them. Show who received credit for each ring-out.
- Each performer has a unique ultimate attack. Party matches enable ultimates by default. Ranked disables them. In custom matches, the ultimate setting is independent of arena layout, hazards, and items.
- Give each fighter at least one arena interaction that works with ordinary terrain and a distinct way to use selected shared props. Keep interaction timing visible. An opponent should usually be able to interrupt the setup, avoid its launch path, or use the same prop against the fighter.

### Movement and defense

| Technique | What it lets a player do |
| --- | --- |
| Wavedash | Air dodge diagonally into the floor and slide into position. |
| Dash dance | Reverse a starting dash repeatedly to bait an attack. |
| Fast fall | Accelerate a descent to change the timing of a landing. |
| Short hop | Tap jump for a low arc and a quick aerial attack. |
| Wall jump | Kick away from a wall to change direction or recover height. |
| Platform drop | Pass down through a one-way platform to escape pressure or attack below. |
| Dodge jump | Carry movement from a dodge into a jump. |
| Momentum-preserving attack cancel | Spend Showmanship to cut an attack short and carry speed into the next action. |

**Shield durability.** Holding shield blocks basic strikes and gradually drains durability. Releasing it lets durability regenerate. At zero, the shield breaks and the fighter is briefly stunned. Perfect shielding and parrying reward precise timing with a short counterattack opportunity. Try a last-moment shield press for parries. Test a visible thinning outline and a warning sound so players can recognize a shield close to breaking in a crowded match.

**Teching.** A timed defensive input at wall or floor impact prevents a hard bounce and lets the fighter act sooner. For example, after Gus throws the gecko into a wall, the gecko can time a tech to avoid bouncing back into another strike. Compare an early press, an on-time press, and a late press. Test the same launch against a breakable wall and verify that the fighter can only tech against a surface that still exists at impact.

Directional influence lets the defender steer the angle of a launch with the stick. Test one hit at a fixed damage percentage with the stick neutral, toward the stage, and away. A skilled defender should be able to change the landing or follow-up without erasing the impact of a strong hit.

### Fighter-specific jumps

Every fighter has one ground jump and one to three aerial jumps, for a maximum of four jumps including takeoff. The starting distribution gives heavyweights and balanced fighters one aerial jump, agile fighters two, and aerial specialists three. Each fighter needs a reliable route back. Stronger recovery comes with a trade-off elsewhere in the kit.

| Fighter | Aerial jumps | Limitation and alternative route |
| --- | --- | --- |
| Granite Gus | 1 | Heavy Lifting covers a large vertical gap with little horizontal steering. |
| Ruckus | 1 | The gloves catch an edge and pull him upward. Rivals can anticipate his path once he reaches out. |
| Gecko courier | 2 | The gecko can change direction twice and kick off a wall. Give its quick hits less launch power to balance that flexibility. |
| Kite bird | 3 | Each flap gains less height. Gliding provides horizontal reach but exposes a predictable landing. |

**Refresh rules.** Landing on solid ground refreshes all movement resources. Grabbing a ledge restores the recovery special while leaving the remaining aerial jump count unchanged. If Gus spends his jump and special to reach a ledge, he can drop and use the special again. He gets his aerial jump back when he lands. A bird that arrives with one unused flap still has one after catching the ledge.

**Balance test.** Compare height, horizontal range, route changes, and the risk of interception alongside launch power and survivability. A heavy hitter could have excellent vertical recovery with limited steering. A more agile fighter could change direction several times but struggle to finish a ring-out. Test every fighter after a full jump, a walk off the edge, a launch from center stage, and a floor collapse. Check that all 17 can recover from an ordinary launch on Flat without spending Showmanship.

### Ledge interactions

Several fighters can hang from the same ledge. Offset their poses for readability while keeping the same 2D collision rules for everyone. Protection against ordinary onstage attacks stays consistent across repeated grabs. An attacker can jump offstage to hit a hanging fighter and then has to make it back.

Give roughly four fighters a ledge clip. Show a clear windup, a visible sweep below the lip, and a long enough miss for a rival to respond. Every fighter also gets a meteor attack that sends an opponent directly downward. A meteor's launch direction alone grants no ledge-clipping reach.

| Situation | Ruling or question to test |
| --- | --- |
| Gus stays on the deck and slams near a hanging gecko. | An ordinary slam stops at the lip. The pose alone cannot grant a ledge clip. |
| Gus jumps out and meets the gecko in open air before it grabs the ledge. | The aerial attack can connect. Gus must still get back. |
| The gecko grabs the ledge for the third time. | Apply the same protection as on the first grab. |
| Gus jumps off and swings while the gecko is still hanging. | The hit connects if the aerial attack reaches the gecko. |
| Two rivals share the ledge and a third grabs it. | All three can hang. Verify that changing their visual order never changes who an incoming hit reaches. |
| The gecko rises above the lip before landing. | Open question. Should an ordinary onstage hit connect as soon as the gecko is exposed above the deck? |
| A performer uses a designated ledge clip from the deck. | The move can hit and dislodge a hanging fighter. |

**Four candidate ledge clips.** These performers already have a clear way to reach around a corner. Each commits to a different action.

| Performer | Visible warning | Opening after a miss |
| --- | --- | --- |
| Circus elephant | Raises its trunk, then curls it beneath the edge for a short upward toss. | The trunk takes a moment to uncoil. |
| Turntable crab | Locks one claw into the deck before swinging the other below the lip. | The planted claw pins the crab in place until it pulls free. |
| Rubber sea creature | Winds an arm into a coil before snapping it down the wall. | The arm retracts slowly enough to leave the body exposed. |
| Marionette spider | Walks its puppet to the brink and lowers it on a visible thread. | The rival can hit the dangling puppet to force a reset. |

### Showmanship

The crowd rewards aggressive play, successful counters, risky recoveries, and knockdown taunts. Each fighter has four segments of Showmanship. Show the meter beside the player's damage percentage and give a short audio cue when a new option becomes available.

The costs below apply across the roster. The move examples and timing windows are proposals for playtesting.

| Spend | Cost | What the player gets | How an opponent can respond |
| --- | --- | --- | --- |
| Enhanced special | 1 segment | A twist on the move, such as steering the gecko's leap once in midair | Watch for the steering cue and cover the landing. |
| Attack cancel | 2 segments | After a hit, cut the end of a move short to jump or follow up once per combo | Change the launch direction with the stick or save meter to escape. |
| Combo escape | 3 segments | Break out once per combo, outside throws and before a finishing launch | Stop the string early and wait for the burst to end. |
| Ultimate, when enabled | 4 segments to activate, 2 if interrupted during windup | A big, visible signature attack with a warning and a clear escape route | Move outside the marked area or interrupt the windup. |

**Ultimate cost.** Start with a full meter. An interruption during windup leaves two segments. Once the move activates, it consumes the full meter even if it misses. If a hit interrupts the windup and then causes a ring-out, the fighter returns with one segment after the 50% carryover.

**Combo escape.** An escape cannot reverse a finishing launch or interrupt a throw. For playtesting, treat a string of hits as one combo until the defender regains normal control. A second attacker joining the same string would keep the existing escape limit. Test a two-on-one juggle and a throw that leads into an aerial follow-up.

**Ring-outs.** Retain half of the fighter's current meter. A fighter knocked out at three segments returns with one and a half, enough to enhance a special. A fighter knocked out at four returns with two, enough to cancel an attack. Apply the loss once when the fighter crosses a blast zone, including when a teammate later rescues them.

**Ranked.** The meter holds four segments even with ultimates disabled. A player at full meter can escape a combo for three and still have one for an enhanced special. Keep the ultimate cue hidden whenever the move is disabled.

**Party.** Every ultimate has a visible windup that opponents can interrupt. The entire attack plays out in the arena. All other players keep control and the camera keeps them in view. For World Record, Gus hoists a circus weight, poses for photographs, then drops it to send waves along the floor. Rivals can interrupt the lift or jump the waves. Ruckus's [Curtain Call](fighters/ruckus.md) closes padded curtains to launch rivals upward. Test both windups at once in an eight-player match.

### Knockdown taunts and counterplay

Finishing a taunt over a downed opponent earns Showmanship. Any interruption costs the performer the reward. Repeated taunts against the same rival pay less.

Try these limits in the first playtest.

- Reward the player who caused the knockdown. Check proximity when the taunt starts. Give the downed fighter their normal chance to get up and interrupt it. Make each knockdown eligible once, even if the player has several taunts equipped.
- Try half a segment for the first success against that rival, a quarter for the second, then zero until the pair goes 30 seconds without a successful taunt. Keep the timing identical across cosmetic taunts. Cap one taunt at one payout even if three fighters fall together.
- Reward a successful opening hit once per exchange. Give credit for returning from offstage under pressure once per trip. Test a multi-hit attack in a crowd and repeated safe jumps from the ledge to check for easy meter farming.
- Compare meter earned by the leader and the trailing player after the first knockdown. Watch whether the winner can repeatedly fund another cancel before the defender earns a chance to escape. Tune rewards if that loop dominates.

## Fighter movesets

Each fighter has 22 combat moves before enhanced variations. Holding a normal attack charges a stronger strike. Longer charges increase damage and knockback, and an opponent can interrupt the windup. Read [Ruckus](fighters/ruckus.md) and [Granite Gus](fighters/granite-gus.md) alongside the [shared inputs and timing guide](fighters/README.md). Both kits are approved as the initial balance baseline. Tune damage and timing after playtesting.

| Move family | Per fighter | Across 17 fighters |
| --- | ---: | ---: |
| Grounded normals | 4 | 68 |
| Aerial normals | 4 | 68 |
| Directional specials | 4 | 68 |
| Charged attacks | 4 | 68 |
| Throws | 4 | 68 |
| Dash attack | 1 | 17 |
| Ultimate attack | 1 | 17 |
| **Total** | **22** | **374** |

Grounded normals, aerial normals, charged attacks, and specials each cover neutral, side, up, and down. For throws, try forward, back, up, and down relative to facing. Give each fighter at least one meteor attack within the moveset. Keep ledge clipping a property of selected moves.

Beyond the 374 moves, plan for 17 unique passives and 68 expressive taunts. Each performer needs an entrance, idle animation, victory pose, and defeat reaction that show their personality. Gus holds a perfect victory flex until one stone finger drops off. The gecko could finish a delivery, check the address, then sprint back the way it came.

Estimate the work after completing both sample fighters. Track how long it takes to design, animate, add sound to, and balance their 44 moves, plus their enhanced variations and character performances. A move can need several animations, and one animation can support multiple variations.

## Candidate roster

The launch target is 17 playable fighters, comprising the original 16 performers and Max, the bonus fighter. Each needs its own basic attacks, specials, animation, movement, recovery, terrain interaction, and ultimate. Shared controls let players take familiar inputs to a fighter with a different strategy. Allowing duplicate picks with distinct player colors would let the team test eight-player matches with the early roster.

Ruckus, Granite Gus, and Max are confirmed. The other 14 performers and their show jobs are a first casting pass. A fighter's primary archetype describes the skill a player learns first.

| Archetype | Slots | Proposed performers and show jobs |
| --- | ---: | --- |
| Balanced and beginner-friendly | 3 | Ruckus on the stage crew, rubber seal in the ball act, woodpecker leading the parade |
| Heavyweight bruiser | 3 | Granite Gus in the feats of strength act, accordion walrus in the pit band, roller beetle in the stunt ramp act |
| Agile rushdown | 3 | Gecko delivering props, snow cone slug skating concessions through the aisles, tumbleweed standing in for injured performers |
| Aerial specialist | 2 | Kite bird on the high wire, lantern moth operating the follow spot |
| Grappler | 2 | Elephant catching acrobats, turntable crab wrestling in the midway tent |
| Trickster | 2 | Porcelain magician performing a disappearing act, frog inventor building trick platforms |
| Technical wildcard | 1 | Marionette spider running the puppet theater |
| Bonus fighter | 1 | Max, the ringmaster, host and final opponent |

The crab needs a grab that makes its grappler role clear. Try a pivot throw that swings a rival around the planted claw and releases them to either side. The elephant can carry a rival across the stage, giving the two grapplers different decisions after a catch.

| Fighter concept | How they fight | Arena use and counterplay |
| --- | --- | --- |
| Granite Gus | Slow heavyweight with powerful slams, one aerial jump, and limited steering on recovery | Slams launch upward on the ground and sideways on a springboard. Jump during his windup or interrupt him. |
| Gecko courier | Fast climber with light aerial strings | Can take a steep angle off a springboard or kick off a wall to recover. Repeating an approach gives opponents a path to intercept. |
| Porcelain magician | Feints and short-range position swaps | Leaves a visible mark on a platform and can swap to it once. Opponents can pressure the destination or force an early swap. |
| Ruckus | Balanced raccoon with oversized stunt gloves, short shoves, and quick follow-ups | Shove the opponent or flip a springboard. A rival can shield the shove or react to the board's changed angle. |
| Kite bird | Delayed falls and shifting aerial momentum | Can bank off a platform edge into a readable glide. Opponents can contest the landing and force grounded fights. |
| Roller beetle | Ground speed, shoulder charges, and wall rebounds | Turns a solid wall into an attack route and can ride a ramp into the air. Missed charges leave a clear recovery window. |
| Rubber sea creature | Stretchy pokes and close-range bounce setups | Can drop a temporary bounce patch that both sides can use. Opponents can use the patch before its owner gets back to it. |
| Frog inventor | Close-range gadgets and improvised escapes | Can place a short-lived step to reach terrain or change a recovery path. Opponents can destroy the step or challenge the setup. |
| Accordion walrus | Compresses under pressure, then lunges with a big belly flop | A timed block stores one spring forward along the floor. The bellows visibly fill. Grab it or make it overshoot the edge. |
| Turntable crab | Alternates quick claw jabs with spinning reversals | Plants one claw in the floor to pivot around it and flip the direction of an incoming hit. Wait out the spin or attack from above. |
| Lantern moth | Slips through crowds with diving cuts and a sudden stop | Hangs briefly above a chosen landing spot with wings folded like a lampshade. A bright pool of light gives away the dive. Move aside and punish the landing. |
| Circus elephant | Catches and carries opponents for a short walking throw | Can carry a rival toward an edge or load them onto a prop. Struggle free before the toss, or jump over its low, slow trunk sweep. |
| Snow cone slug | Skates behind short sweeping kicks and sharp braking strikes | Lays a short slick trail along the floor. Both players can slide through it. Jump the patch or let the slug carry itself past you. |
| Drum major woodpecker | Chains rapid taps into a delayed finishing beat | Taps out a short rhythm on the floor that repeats once at the same spot. The first taps give a warning. Move away or jump the last beat. |
| Marionette spider | Changes the reach of paired swipes by reeling its puppet in and out | A single visible string connects the performer to a puppet planted on the ground. Slip inside the arc or hit the puppet to force a reset. |
| Tumbleweed stunt double | Breaks an advancing roll into a sudden low sweep or vault | Can vault over a planted opponent or prop and strike on the way down. Back away to deny the vault or intercept the leap. |
| Max | Spotlight control with a microphone, cane, and tailcoat | His sweep launches sideways outside his spotlight and upward inside it. Rivals can shield, step clear, or interrupt the cue. |

### How to test for overlap

Play each pair on Flat first. Watch which moves players use to approach, start a combo, escape pressure, and finish a ring-out. If two fighters produce the same decisions with different animations, change one kit. Repeat on Competitive to check terrain tricks and Party to check prop interactions.

- **Gus and elephant.** Gus wins by predicting where someone will land and committing to a slam. The elephant must close the distance, catch a moving player, and choose a destination before the escape.
- **Gecko, kite bird, and moth.** The gecko climbs and changes direction, the bird stretches horizontal travel, and the moth threatens the space directly below. The gecko needs a useful kick from the side of the main deck even on Flat.
- **Beetle, slug, and tumbleweed.** The beetle commits to a straight charge, the slug changes how both players brake, and the tumbleweed needs a target to vault. Give the beetle a way to rebound off a shield on Flat.
- **Magician and spider.** The magician changes its own position. The spider controls a second attack location while its own body stays vulnerable.

## Arenas and items

Eight venues each offer three layouts for 24 configurations. **Party** enables the attractions. **Competitive** defaults to predictable terrain with hazards and shared props off. **Flat** uses a single deck with two recoverable edges. Keep each venue's backdrop and music recognizable across all three layouts. Test the Competitive layouts individually before selecting a ranked pool.

| Venue | Party attraction | Competitive terrain | Arcade Tour challenge idea |
| --- | --- | --- | --- |
| [The Stunt Rig · Big Top Backstage](arenas/stunt-rig.md) | Landing on either end tilts the board. Moving pads, breakaway ledges and a swinging bag have individual switches. | Fixed pads and short walls | Redirect the first boss, a mechanical bull, through a breakaway backdrop. |
| Rooftops | Window-washing lift with a warning bell | Staggered roof edges | Chase a rival across gaps before the final bell. |
| Fairground | Tilting footbridge | Level crossing and side platforms | Keep a parade of unruly mascots off the center mark. |
| Pool set | Drifting raft | Diving platforms and pool walls | Return to the high board after a series of launches. |
| Workshop | Conveyor that reverses after a warning light | Fixed floor and overhead catwalk | Redirect runaway props into marked bays. |
| Big top | Trapezes sweep across the stage on a visible arc | Two raised side decks | Keep a moving spotlight on the act while crossing the ring, passing it between teammates in co-op. |
| Parade float | Giant parade balloons lift riders until they pop | Tiered float with open edges | Escort the band past a rival crew without losing the beat. |
| Soundstage | Rotating scenery swaps the high and low routes | Two low platforms below a central perch | Hit the right stage marks before the director calls cut. |

Give party players a hazard switch and a few item presets. Start with items that change short-term positioning, such as a visible spring pad or a throwable foam prop. The strongest items should have clear tell sounds and paths. Use predictable pickup placement during early playtests so the item itself can be evaluated. Review crowded matches for fighters hidden by effects, ambiguity over who activated a hazard, and spawn points that feed players straight back into danger.

### Destructible terrain

In Party matches, player attacks and scripted hazards can break platforms, collapse scenery, and open temporary holes in the floor. A heavy impact can crack a surface, repeated blows can finish it off, and a falling prop can start a chain reaction. Restore each broken section after a predictable interval.

The master destruction switch protects all terrain when off. When on, individual settings determine which marked parts can break. Scripted hazards have a separate switch. For example, a custom match can run a conveyor while keeping the floor intact. Flat layouts keep their single deck intact.

| Stage element | Party default | Custom Competitive | Ranked |
| --- | --- | --- | --- |
| Main floor and its ledges | Breakable where marked | Toggle | Protected |
| Secondary platforms | Breakable where marked | Toggle | Protected |
| Walls | Breakable where marked | Toggle | Protected |
| Scenery | Breakable where marked | Toggle | Protected |
| Scripted hazards | Enabled | Toggle | Disabled |

**Occupied ledges.** Show cracks and play a warning sound before the ledge breaks so hanging fighters have time to react. Anyone still hanging when the ledge gives way falls. A collapse is a loss of footing, so spent jumps stay spent. Fighters can use their remaining jumps and the recovery special restored by grabbing the ledge.

For the first test, try a breakaway panel in the fairground bridge. Outline the missing panel before it reforms. Let players finish passing through a returning panel safely. Test several fighters hanging on the same section, including one who climbs away during the warning. Verify that replaying an online exchange restores the same platform state, ledges, jump counts, and regeneration timing.

## Match presets and scoring

| Setting | Party default | Ranked |
| --- | --- | --- |
| Players | 2–8 | 1v1 |
| Format | Timed, unlimited respawns | 3 stocks each |
| Clock | 4 minutes | 7 minutes |
| Items and stage hazards | On | Off |
| Destruction | On | Off |
| Showmanship | On | On |
| Ultimates | On | Off |
| Friendly fire | Off in team play | Inapplicable |

Private matches allow custom rules, including a separate ultimate switch. Party players can choose a stock match. Ranked enforces its preset.

**Timed scoring.** A credited knockout earns one point. Each ring-out costs the eliminated player one point. A self-destruct deducts one point total and awards nobody a point. Successful knockdown taunts earn Showmanship only. Highest score wins when time expires.

| Event | Score change |
| --- | --- |
| The gecko launches Gus and the beetle through a blast zone together. | Gecko +2, Gus −1, beetle −1 |
| Ruckus flips the springboard just before Gus slams it and Gus flies out. | Ruckus +1, Gus −1 |
| The gecko then misses a jump unassisted. | Gecko −1 |
| Two rivals knock each other out at the same time and each receives credit. | Both score +1 and lose 1, for a net change of zero each. |

**Sudden death.** Only players tied for the lead return. Each starts at 150% damage with one life. The blast zones gradually move inward. The last surviving fighter wins.

**Cases to settle.** A fighter lands a hit, then a moving prop sends the opponent out several seconds later. Decide when credit expires. At the ranked time limit, define how to compare remaining stocks and damage before declaring a tie. If the last fighters cross a blast zone on the same simulation step in sudden death, define how to resolve the repeat tie.

## Ways to play

| Mode | Proposed experience |
| --- | --- |
| Couch Party | Up to eight local players on one screen. Timed free-for-all is the default. Offer stocks, team rules, and settings for items, hazards, match time, and lives. Test controller join, leave, rejoin, and player colors on an actual TV. |
| Ranked 1v1 | Three stocks each on a competitive stage with the ranked preset. Evaluate recoveries, counterplay, and latency here. |
| Team Play | Start with shared scoring and friendly-fire settings. Playtest 2v2 rescues and combo setups before designing kits around a partner. A later assist experiment can reuse the same short, readable team interactions. |
| Training and AI | Teach movement, recovery, launching, and basic defense with short playable challenges. Offer adjustable bot difficulty, bot-only practice matches, and bots to fill local games. |
| Arcade Tour | One to four players, local or online, choose a route through randomized brawls, bosses, and replayable challenges. Difficulty scales with party size. |
| Party Challenges | Candidate timed games with shared controls, such as springboard target practice, prop delivery, and recovery races. Let players replay a short challenge directly after it ends. |
| Custom Content | Structure internal fighter and stage data so creators can iterate. Public authoring, sharing, moderation, and platform support are a later product decision. Community content would need its own matchmaking and compatibility rules. |

## Arcade Tour

Each run takes roughly 25–35 minutes and visits four of the eight venues. The group chooses a branching route through randomized encounters and optional challenges. The fourth stop ends in a showdown with Max.

### The finale against Max

Max has three stocks, one per phase. The first ring-out ends The Showman and brings him back at 0% as The Cheater. The second starts The Meltdown at 0%. The third wins the Tour. For the first playtest, try carrying the players' damage and upgrades between phases.

| Phase | What the audience sees | Proposed way to beat him |
| --- | --- | --- |
| 1 · The Showman | Max glides into his spotlight, takes a bow, and delivers a polished version of his versus act. | Step outside the mark, let his coat sweep miss, and catch him mid-bow. Learn what the arrow means before the arena gets busy. |
| 2 · The Cheater | He snaps his fingers. Stagehands wheel in a rigged attraction from a venue the group visited. | Recognize the earlier cue and turn it against him. On a stunt rig route, flip the springboard as Max runs up. His own grand entrance sends him flying. |
| 3 · The Meltdown | His costume comes apart, his mustache droops, and the stage collapses around him. He keeps talking into a microphone that has lost its head. | Follow the cracks and warning sounds to safe footing. Max still insists on finishing his bow after a miss. Use that opening to send him through the blast zone. |

**Max at the microphone.** Try a running joke as he loses control. Give the player a moment to hear each line before the next attack warning.

| Cue | Sample line |
| --- | --- |
| Opening bow | “For my first trick, I shall require a volunteer.” |
| First ring-out | “For my second trick, I shall require the entire staff.” |
| The floor gives way | “For my third trick, I shall require a floor.” |

**Finale playtest.** Choose a returning attraction the group has already used. A solo player must have enough time to reverse it and get clear. With four players, try an extra stagehand who tries to reset it while teammates cover the approach. Keep a recoverable central platform until the winning launch, then let the last piece of scenery fall on Max's final word. Check that a player can still win through ordinary hits if the trick goes wrong.

Try a full solo run and a four-player run with commentary off. Players should be able to explain what changes each phase and which surface will fall next. Check that a simultaneous launch advances the fight only once, and that a continue restores the fight's opening state without duplicating upgrades.

**Costume unlock test.** Start on a fresh profile and select Max in versus. Clear the Tour, equip his final-boss costume, and replay the same attacks. Verify that the costume persists after a restart, that repeat clears keep a single unlock, and that the same attacks connect at the same distances in both outfits.

### Playing together

Play solo, share one screen, or invite friends privately online. Any combination of households can fill the four player slots. Two friends on one PC can invite two more on separate PCs. All four share the route and the same two continues. Test that every screen agrees on the next venue, boss state, rescues, and earned upgrades after a reconnect.

**Example route.** Start at the stunt rig. At the first fork, the rooftops offer a recovery upgrade for beating a rival to the bell. The workshop offers a tougher brawl for a bonus to enhanced specials. The group chooses the workshop, tackles a parade escort at the third stop, and closes the show against the final boss in the big top. Aim for six minutes at each of the first three venues, nine minutes for the finale, and three minutes total for route and reward choices. Test the pace in solo and four-player runs.

### Progress between runs

During a run, players earn temporary upgrades. When a run ends, its temporary bonuses expire. Permanent unlocks add upgrade choices, challenge modifiers, alternate boss encounters, costumes, and trophies. All base fighters and arenas are available from the start. Versus play uses the same fighter abilities regardless of Tour progress.

For example, defeating the mechanical bull could permanently add a bounce upgrade to the reward pool. A player who picks it on a later run gets the bounce for the rest of that run. Test that a fresh player can still finish the Tour and that selecting the same fighter in ranked restores the standard moveset.

### The Stunt Rig and the first boss

See the [arena plan](arenas/stunt-rig.md) for the layouts, hazard timing, music and mechanical bull fight.

1. **Backstage brawl.** Fight across the loading dock while the crew rolls scenery into place. A padded performer telegraphs a rush, giving the player room to practice shielding, grabbing, or dodging.
2. **Rehearsal.** A springboard has a painted arrow that follows its tilt. Launch a practice dummy through a paper target. Gus can slam the board down, while the gecko can spring above the dummy and hit it from the other side. Every fighter needs a way to complete the challenge.
3. **Main event.** A runaway mechanical bull charges across the stage. Its hooves scrape twice before it moves. The player can bait it onto the board, redirect it through a breakaway backdrop, then land hits while it untangles itself. As damage rises, the player can finish with a ring-out.
4. **Encore.** Replay the target challenge for a better time or try the encounter with a different performer. Test whether players recognize the springboard trick later in a party match.

One possible boss reward lets the player bounce off the first prop they touch after being launched. Test this perk in the next venue so players can see how their choice changes a familiar fight.

### Co-op difficulty and rescues

Scale difficulty with the number of players. Add enemies, coordinated boss attacks, and simultaneous objectives while preserving clear warning cues. Try these variations in the stunt rig encounter.

| Players across all screens | Backstage brawl | Mechanical bull encounter |
| --- | --- | --- |
| 1 | Introduce one opponent at a time before combining them. | The player can lure the bull and tilt the board in the same charge. |
| 2 | Add a second approach from the opposite side. | The bull visibly picks a target. One player can bait while the other operates the board. |
| 3 | Add a stagehand who rolls a foam obstacle along the floor. | A stagehand tries to reset the board between charges. A teammate can intercept. |
| 4 | Stagger two pairs of rivals and let the group clear one wave before the next. | A stagehand rolls a barrier across one escape route while the bull lines up. Show the barrier's path first. Players can clear it, lure the bull, and work the board together. |

**Rescues and defeat.** A teammate can revive a knocked-out player in two uninterrupted seconds. A hit on the rescuer interrupts the attempt. The group shares two continues per run. When everyone is out, a continue restarts the current encounter with the upgrades the group brought into it. With none left, the run ends. A solo player reaches this decision when knocked out.

**Proposed playtest.** Hold Grab on a marked spot to rescue a teammate. If someone stays active, return any waiting players after 12 seconds or at the next wave, whichever comes first. If the final active player falls during a rescue, stop the return timers and handle the group defeat once. Check that a retry cannot award the same boss reward twice.

Keep every required action possible for one surviving player. Recalculate the next wave or boss pattern when the group size changes. Finish any attack that already showed its warning. Compare completion times, time spent watching, and whether players can tell which attack caught them. Tune simultaneous threats before adjusting boss durability.

## Online play

| Format | Players | Entry and rules |
| --- | --- | --- |
| Ranked | 1v1 | Human players only. Use the ranked preset and skill-based matching. |
| Casual Duel | 1v1 | Unranked head-to-head play. |
| Casual Doubles | 2v2 | Two teams of two. |
| Party | 3–8 | Public party matches with optional bots in empty slots. Local parties can still start with two. |
| Private Lobby | 2–8 | Invited friends, mixed local and online groups, and custom match rules. |
| Arcade Tour | 1–4 | Solo, couch co-op, or private invitations for a shared run. |

Players can select multiple acceptable casual formats at once. For example, someone who checks Duel and Doubles should only get one of those formats. Show the available formats for the group's size. Make filling vacant Party slots with bots an explicit choice before matchmaking. Distinguish that choice from a bot temporarily taking over for a disconnected player.

### Ranked seasons

Placement matches establish an initial rank. The ladder runs from Bronze through Silver, Gold, Platinum, Diamond, Master, Grandmaster, and Headliner. Reserve Headliner for the top 100. Offer regional leaderboards and seasonal cosmetic rewards. The scope of the top 100, season length, and placement count are open.

Record a match result only once, even if both players report it again after reconnecting. Test the case where a player disconnects as the final ring-out happens. Decide what evidence settles a disputed result before publishing a leaderboard.

### Disconnects and host migration

| Event | Expected behavior |
| --- | --- |
| Casual or private versus player loses connection | A bot takes the slot. The player has 60 seconds to reclaim the same fighter with its current damage, meter, score, and stocks. |
| A household disconnects | Apply the takeover to each of its slots. Other households keep control of their own fighters. |
| Ranked player disconnects | Give the player a short chance to return. If that expires, the disconnected player forfeits. Ranked stays human-only. |
| Private host leaves | Automatically transfer hosting to a suitable remaining participant whenever possible. Preserve the lobby, selected rules, and match state. |

**Example.** Three people on the host PC lose their connection during an eight-player private match. One of the remaining PCs takes over hosting. Three bots cover the missing fighters. If the household returns after 40 seconds, each player resumes their own fighter in its current state. Keep the replacement host in charge to avoid another handover. Test how the match recovers if the original host drops during a simultaneous ring-out.

### Mixed local and online play

Private online matches support any mix of households up to eight total players. Four friends on one PC can join four on another. A group of three can join a pair and three solo players. Each person gets a separate [player slot](adr/0004-support-multiple-players-per-connection.md), fighter selection, controls, score, and meter.

Test a full lobby with two groups of four, a 3+2+1+1+1 split, and eight solo players. Verify that a controller reconnect restores its original fighter. Simulate one household losing its connection while hosting and while joining. Check that a reconnect cannot duplicate a fighter or score.

## Release platforms and progression

The Steam release is a one-time purchase with a tentative US price of $19.99, a free demo, and free balance updates. All 17 fighters and all 24 arena configurations are available from the start in versus. Players can earn costumes, alternate colors, taunts, announcers, and trophies. Keep battle passes, premium currencies, and paid advantages out of the design. Future DLC remains open.

Xbox follows Steam. The Epic Games Store, PlayStation, and Nintendo platforms are candidates for future releases. Cross-play and cross-progression are long-term goals subject to platform requirements and operating costs. Plan for them from the first save format and online prototype.

Keep couch matches and the Arcade Tour playable offline. Separate a person's saved progress from their controller slot and platform sign-in. A visiting player should be able to join on a second controller without overwriting the host's progress. Decide which unlocks, ranks, and guest rewards follow a player between devices and how to reconcile two offline saves. Keep combat rules independent of storefront services. Use the [engineering checks in the design brief](design-brief.md#engineering-ideas-to-validate) for eight controllers, rollback performance, and the relay trial.

## Production milestones

The [development workflow](development.md) separates portable cloud tasks from laptop playtests. Consult the [dependency register](dependencies.md) before adding a library, SDK or asset tool. Use Godot 4.8 standard and GDScript, starting without third-party game add-ons.

Build the first playable alongside full-game planning. Follow the [simulation and presentation decision](adr/0005-separate-simulation-from-presentation.md). Advance combat at 60 ticks per second and let graphics render faster. Store fighter attributes and moves in editable data files. Include deterministic replay and rollback tests from the outset.

**Developer menu acceptance test.** In local practice, select a CPU response, pause with Gus winding up, show both fighters' hitboxes and hurtboxes, and advance one tick at a time. Reset immediately. Change damage, knockback, speed, jump height or stage hazards and repeat. Restore the baseline and replay the original inputs. Verify that the original outcome returns.

| Milestone | Evidence to move forward |
| --- | --- |
| First playable | [Ruckus and Granite Gus](#first-playable-matchup) use the stunt rig's springboard in distinct ways. Players can recover, predict a launch, and play again without instructions from the developer. |
| Couch play proof | Eight real controllers can join and rejoin. At normal TV distance, players can track their fighter, the score, and active hazards. An eight-player timed match finishes and restarts cleanly. |
| Polished sample | Finish two original fighters and one arena to the intended visual and audio standard. Time the work from silhouette and temporary moves through animation, effects, and tuning. Use Blender and Meshy as candidates once the placeholder kits work. |
| Full production and online tests | Estimate the remaining 15 fighters, the ringmaster’s separate boss encounter, and seven venues from the polished sample. Test the Arcade Tour with one to four players locally and online. Verify eight-player rollback, ranked results, multi-format matchmaking, reconnects, and host migration on real networks. |
| Steam release | Ship the agreed roster, arena and mode package with no grind required to access baseline fighters. Verify offline play, input remapping, controller prompts, readable HUD and player markers, reduced camera shake and flash settings, and restart and reconnect paths. |
| Xbox release | Verify the chosen Godot console port, input on actual hardware, local guest handling, platform integration, performance, and Xbox submission requirements. |

## Decisions to settle next

Playtest The Stunt Rig's Party hazards and springboard timing. Review the other 14 roster proposals. Test the overlapping controller inputs and settle how online menus work. Other open decisions include ranked timeouts, repeated sudden-death ties, delayed prop-assisted ring-out credit, the ranked reconnect window, the scope of Headliner, failed host migration, and a disconnected friend's Tour progress.
