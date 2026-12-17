# Ruckus versus Granite Gus

[The Greatest Showdown](../../README.md) · [Full cast](../game-plan.md#candidate-roster) · [Controls](../game-plan.md#controls) · [Match rules](../game-plan.md#match-presets-and-scoring) · [First matchup](../game-plan.md#first-playable-matchup)

Pick **[Ruckus](ruckus.md)** to get close, change sides, and turn the springboard against its operator. Pick **[Granite Gus](granite-gus.md)** to stand your ground, read a landing, and send someone through the roof.

| First thing to try | Ruckus | Granite Gus |
| --- | --- | --- |
| On the deck | Tap down + X to pop someone up, then jump after them. | Tap up + X as someone descends toward your shoulder. |
| At the stunt rig | Shove the board with side + B while Gus lifts his fists. | Use down + B when a rival steps on the end marked by the arrow. |
| Offstage | Drift toward the ledge and reach for it with up + B. | Save the air jump for distance and rise from below with up + B. |
| At high damage | Send a rival off the side with a charged shove or a back throw. | Catch a predictable landing with a charged swing or an overhead throw. |

## Reading the move lists

**Approved starting balance.** Both 22-move kits, their passives, enhancements and performance beats are the first playtest baseline. Ruckus has Soft Landing and Curtain Call. Gus has Bedrock, Heavy Lifting and World Record. Ruckus earns the knockout if a reversed board sends Gus out. Damage and timing can change with playtest evidence.

**Inputs.** Neutral means release the stick. Side means left or right. Tap X on the ground for rows 01–04 or in the air for 05–08. Use B for 09–12. Hold grounded X for 13–16. Catch a rival with LB, then choose a direction relative to facing for 17–20. Tap X during a dash for 21. Use RB + X + B for 22 when enabled. All bindings are remappable.

**Timing.** Read 6 / 3 / 12 as first contact on frame 6, contact possible for 3 frames, then 12 frames before the next action. Count from 1 at 60 steps per second. A 30-frame windup lasts about half a second. A move hits each rival once unless specified. Damage adds percentage points, up to 999%. Launch direction describes the initial path before the defender steers. A small hit has a deliberately short launch. A finisher aims for a ring-out at high damage. Exact launch distances and guaranteed combos need a running build.

**Small hits.** Only rows marked “small” count for Bedrock. This lets two moves with similar damage push differently. Full charges, throws, springboard launches, meteors and ultimates always give full launch. A blocked hit never activates an on-hit bonus.

## Input and animation rules to try

- **Tap or charge.** Begin the pose immediately. On frame 4, commit to the normal if X has been released, or continue charging if it is still held. Right-stick flicks always give a normal. Each charge row lists earliest and latest contact from the initial press. Queue a very early release for the earliest contact. Between the endpoints increase damage and launch strength together, then release automatically at the maximum. Show the limit with a pose and a chime. All charge time is interruptible.
- **Dash and air.** A dash attack takes priority while dashing. Stop the dash to start a charge. In the air, holding X gives one aerial. Landing during an aerial normal's active or recovery frames ends the attack and takes 10 frames to settle, subject to Ruckus's passive. Landing during its windup cancels the attack. Keep the remaining recovery of specials on landing, except where a move describes a landing impact.
- **Grab.** Try a short reach with 7 / 2 / 17 for Ruckus and 9 / 3 / 21 for Gus. A grab beats shield and armor. Invincibility makes it miss. Give the defender a short [grab break window](../game-plan.md#invincibility-and-armor) even if the attacker chooses a direction immediately. On a catch, take direction for up to 20 frames, then default to forward. A throw's timing starts at selection. The single active frame releases the captive. The throw affects only that fighter. A third party interrupting before release frees the captive. No combo escape during the throw.
- **Recovery.** Both start with one ground jump, one air jump, one air dodge and one aerial parry attempt. Up + B spends the recovery special once, including enhanced versions. A ledge grab restores that special while spent jumps, air dodges and parry attempts stay spent. Landing on solid ground restores all movement options. Keep aerial dodges, fast falls, wall jumps and ordinary jumps available under the shared movement rules. Neither kit has an onstage ledge clip. Both have a downward meteor in row 08.
- **Parry exercise.** Have Gus [parry](../game-plan.md#directional-parries) Ruckus's Glove Check and answer with Tap Test. Try a return parry on frame 6 or 7, then repeat on frame 5 to miss. Check the frame advantage, remaining dodge fatigue, 15% shield restoration and Showmanship. Repeat with their positions reversed.
- **Visual clarity.** Place attack and vulnerable areas on the X/Y plane. Animate hands and tails in depth without moving those areas in Z. Match the first active frame to a readable contact pose. Try 3 frames of impact pause for small hits, 5 for ordinary strikes and 8 for finishers. Freeze only the participants. Keep warnings, player symbols and the board arrow visible with effects reduced.

## Spending Showmanship

| Action | Default input | Test rule |
| --- | --- | --- |
| Enhanced special | RB + direction + B | Spend 1 at the start. Neutral uses no direction. Each variant replaces its base action once. Less than one segment falls back to the base move. |
| Attack cancel | RB + A | Spend 2 to leave recovery after a direct normal hit and keep momentum. Try once per combo. A miss, shield, throw or prop launch gives no cancel. |
| Last Laugh | RB + LT or RB + RT during a finishing launch | Spend 2 within six ticks of a predicted ring-out. Keep 40% of outward momentum. Preserve spent jumps and recovery specials. See [mode limits](../game-plan.md#last-laugh). |
| Combo escape | RB + LT or RT | Spend 3 once per combo, outside throws and before a finishing launch. |
| Ultimate | RB + X + B | Require all 4 and solid footing. An interruption during windup costs 2. On activation spend 4 even if everyone escapes. Keep the entire match live. |

Resolve the ultimate command first. A disabled ultimate or failed full command spends nothing. Keep enhanced specials, cancels and escapes available in Ranked. A ring-out retains half the remaining meter. See [Showmanship](../game-plan.md#showmanship) for the shared rules. Offer separate bindings for Last Laugh and combo escape. Test that pressing the shared command at the transition to a finishing launch spends meter only once.

**Taunts.** Give all four directions the same 48-frame commitment. The player who caused the knockdown must start nearby, finish uninterrupted and respect the [repeat limits](../game-plan.md#knockdown-taunts-and-counterplay). The rival can get up normally. The reward is meter only. Chalk, gestures and prop jokes have no hitboxes.

## Springboard reversal

**Agreed outcome.** Ruckus can flip the board during Gus's windup. If the reversed launch sends Gus out, credit Ruckus. In a timed match Ruckus gains one point and Gus loses one. In a stock match Gus loses one life. The board gives one sideways launch in place of the ordinary upward slam. The shove must connect strictly before impact. Gus wins a tie.

**Baseline timing.** Stand Gus on the left end with the arrow pointing right. Start his down special on frame 1. His fists land on frame 30. Ruckus's side special first connects on its eighth frame.

| What Ruckus does | What the player sees | Ruling |
| --- | --- | --- |
| Starts the shove on frame 12 | The arrow flips left on frame 19. Gus has already committed. | On frame 30 Gus flies left if his boots are still on that end. |
| Starts on frame 22 | Contact on frame 29, one frame before the slam. | The reversal counts. Check whether observers can follow such a late change. |
| Starts on frame 23 | Both contacts occur on frame 30. | Use the arrow visible at the start of frame 30. The slam wins a tie. Ignore that shove on this board. |
| Jumps clear without shoving | The arrow keeps pointing right. | An empty end launches nobody. Gus still has to recover from the slam. |

**Board behavior.** Use the board's painted center as the shove target. When a glove touches that target, use the shove to flip it instead of also hitting Gus. One shove flips once. When the slam hits the board, launch only the riders on the marked end. A missed board target leaves an ordinary shove. Try a short reset until the board levels out. Keep the arrow visible on both ends with matching animation and sound cues.

Store the reversing player's slot with the launch. If another opponent hits Gus and a hazard then sends him out, use the [five-second knockout credit rule](../game-plan.md#knockout-credit). A successful recovery clears pending credit. Test a repeated simulation step online for duplicate score, meter, announcement or launch events.

## First playtest

| Trial | What to watch for |
| --- | --- |
| Two new players, then swap characters | Can each land a hit, recover from an ordinary launch without meter and explain which end fires? |
| Flat, no hazards, then Party | Both have a useful side special and down special without the board. Compare launches at 0%, 60% and 140%. |
| Defend against the slam | Try a jump, a shield, an interrupt and the reversal. Check that the long windup gives distinct choices. |
| Both use up + B after spending their air jump | Hang, drop and use up + B again. The spent jump stays spent until a landing. Neither grounded kit can hit a hanging target. |
| Four segments with ultimates enabled, then disabled | Interrupt each windup, dodge each active move, then try the input in Ranked. Check the meter after every case. |
| Eight players, four copies of each fighter, commentary muted | Identify the owner of each reversal and the safe escape from each ultimate. Check that input order cannot award two points for a single elimination. |

Record actual contact frames, missed inputs and a short description of what each player thought happened. Start with the largest mismatch between a visible pose and the outcome.
