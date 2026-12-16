# The Greatest Showdown

A platform fighter where players control original fighters and launch opponents out of the arena.

## Language

**Simulation Tick**:
One gameplay step, lasting 1/60 of a second. The graphics system can draw several frames during a single step.

**Deterministic Replay**:
Repeating the same initial state, rules, data revision, seed and inputs to reproduce the same gameplay results on each **Simulation Tick**.

**Rollback**:
Restoring an earlier match state and replaying corrected inputs when a late input differs from the prediction.

**Fighter**:
A playable member of the traveling stunt show with a recognizable silhouette, a job or act, and a distinct way of fighting.

**Ruckus**:
The raccoon stagehand who accidentally becomes the show's star. He is a beginner-friendly **Fighter** who improvises with **Stage Props** using oversized stunt gloves.

**Soft Landing**:
Ruckus's **Passive** reduces the landing delay from ten frames to six when he lands during an aerial normal that hit a rival.

**Curtain Call**:
Ruckus's **Ultimate Attack** closes padded curtains across a marked area and launches opponents upward.

**The Stunt Rig**:
The first arena, a training stage for the traveling stunt show. Its **Party Layout** puts the **Springboard** between the fighters. The approved setting is Big Top Backstage.

**Max**:
The human ringmaster who rigs the show, manipulates the **Spotlight**, and commentates even when he's fighting. He is a playable **Fighter** in versus and the three-phase final boss of the **Arcade Tour**.

**Spotlight**:
The area **Max** marks to redirect his tailcoat sweep. A rival hit inside it launches upward. A rival hit outside it launches sideways. Max can use it in **Hazard-off** matches.

**Granite Gus**:
The show's gentle, meticulous stone strongman. This heavyweight **Fighter** launches opponents upward with a ground slam and sideways with a **Springboard** slam. He has one **Aerial Jump**, **Bedrock**, **Heavy Lifting** and **World Record**.

**Bedrock**:
**Granite Gus** takes 10% less knockback from small hits when planted. This **Passive** preserves full damage and leaves him vulnerable to grabs, throws and heavy launches.

**Heavy Lifting**:
The **Recovery Special** that sends **Granite Gus** upward behind both fists with limited sideways steering.

**World Record**:
The **Ultimate Attack** where **Granite Gus** pauses for photos with a giant weight overhead, then drops it to send shockwaves along the floor.

**Springboard**:
The shared **Stage Prop** at the stunt rig where **Ruckus** and **Granite Gus** face off in the first playable matchup.

**Springboard Reversal**:
A timed shove by **Ruckus** that flips the **Springboard** before **Granite Gus** lands his slam. If that launch causes a **Ring-out**, **Ruckus** earns the knockout. On simultaneous contact the slam wins.

**Rivalry**:
A personal feud between two **Fighters** that changes their introductions, reactions, victory lines, and occasional **Arcade Tour** encounters.

**Couch Play**:
A match for up to eight people playing together on one screen.

**Player Slot**:
One participant's place in a match or **Tour Run**. Friends sharing a screen each occupy a separate slot.

**Host Migration**:
The automatic transfer of a private lobby to another participant when the current host leaves and a replacement is available.

**Headliner**:
The highest ranked division, reserved for the top 100 players.

**Cross-play**:
Players on different supported platforms joining the same game.

**Cross-progression**:
A player's earned progress carrying across supported platforms.

**Arcade Tour**:
The campaign for one to four players in any mix of local and online play, with branching routes, scrolling brawls, boss fights, and replayable challenges at stunt show venues.

**Tour Run**:
One trip through four **Arcade Tour** venues along a chosen route, ending in a final boss fight if the group reaches the end.

**Tour Upgrade**:
A temporary ability or bonus earned during a **Tour Run**. A permanent unlock can add an upgrade to the choices offered in future runs.

**Rescue**:
An interruptible action that lets a teammate bring a knocked-out **Fighter** back into an **Arcade Tour** encounter.

**Continue**:
A shared retry of the current encounter after the whole group is knocked out. The group keeps the **Tour Upgrades** it brought into that encounter.

**Arena Interaction**:
A move or action that uses terrain or a stage prop to change a **Fighter**'s movement, recovery, or attack options.

**Stage Prop**:
An interactive object supplied by the arena, such as a switch or springboard.

**Hazard-off**:
A rules setting that disables shared **Stage Props** and stage hazards while keeping ordinary terrain available to fighters.

**Party Layout**:
The version of an arena with interactive **Stage Props**, moving terrain, and hazards.

**Competitive Layout**:
An arena layout that defaults to **Hazard-off** with predictable terrain. Custom matches can enable scripted hazards and select which elements can break.

**Flat Layout**:
The stripped-down version of an arena with a single fighting surface and its edges.

**Ring-out**:
A knockout caused by a **Fighter** crossing a **Blast Zone**.

**Self-destruct**:
A **Ring-out** for which no opponent receives credit.

**Sudden Death**:
A tiebreaker in which the tied leaders each start with one life at 150% **Damage Percentage** as the **Blast Zones** gradually close in.

**Timed Match**:
A match in which players score points for **Ring-outs** and respawn until the clock expires.

**Stock Match**:
A match in which players have a limited number of lives and a **Ring-out** costs a life.

**Blast Zone**:
A boundary outside the playable stage that causes a **Ring-out** when a **Fighter** crosses it.

**Damage Percentage**:
A **Fighter**'s accumulated damage, starting at 0% and capped at 999%. Higher values make the fighter easier to launch when hit.

**Normal Attack**:
A grounded or aerial strike selected with the attack button and a neutral, side, up, or down direction. The right stick also selects directional strikes.

**Charged Attack**:
A strike powered up by holding the normal attack button. A longer charge increases damage and knockback while leaving the **Fighter** exposed.

**Dash Attack**:
A strike performed out of a dash.

**Throw**:
A directional move that launches an opponent caught in a **Grab**.

**Passive**:
A **Fighter**'s unique trait that takes effect automatically when its conditions are met.

**Special Attack**:
A move selected with the special button and a neutral, side, up, or down direction.

**Showmanship**:
The crowd excitement a **Fighter** earns through aggressive play, successful counters, risky recoveries, and completed **Knockdown Taunts**. The four-segment Showmanship Meter tracks how much the fighter can spend.

**Enhanced Special**:
A version of a **Special Attack** powered by **Showmanship**.

**Knockdown Taunt**:
A taunt performed over a downed opponent that awards **Showmanship** if completed uninterrupted. Repeated successes against the same opponent earn diminishing rewards.

**Attack Cancel**:
Spending **Showmanship** to cut short the end of an attack and take another action.

**Combo Escape**:
A defensive action that spends three segments of **Showmanship** to break out of a combo. A **Fighter** can use it once per combo, before a finishing launch and outside a throw.

**Ultimate Attack**:
A **Fighter**'s signature move that spends a full **Showmanship** meter when the match rules enable it. Its visible windup gives opponents a chance to interrupt it while play continues in the arena.

**Shield**:
A defensive stance that blocks strikes and leaves the **Fighter** vulnerable to a **Grab**. Holding it drains durability and releasing it restores durability.

**Shield Break**:
The brief stun a **Fighter** suffers when their **Shield** runs out of durability.

**Tech**:
A timed defensive input at wall or floor impact that prevents a hard bounce after a launch and lets the **Fighter** act sooner.

**Parry**:
A precisely timed defense that opens a brief chance to counterattack.

**Directional Influence**:
The control a **Fighter** has over their launch angle when struck.

**Grab**:
A close-range move that catches an opposing **Fighter** even while their **Shield** is up.

**Dodge**:
A brief evasive move that leaves the **Fighter** vulnerable as it ends.

**Recovery**:
A **Fighter**'s attempt to return to the stage after being launched or moving off its edge.

**Aerial Jump**:
A jump a **Fighter** can spend after leaving the ground. Fighters have one to three aerial jumps, replenished by landing on solid ground.

**Recovery Special**:
A **Special Attack** that helps a **Fighter** return to the stage. Grabbing a ledge restores its availability.

**Ledge Hang**:
The state between catching a ledge and climbing, jumping, dropping, or being knocked away. Multiple **Fighters** can share the same ledge.

**Ledge Clip**:
A designated move that can reach below the lip from the stage and hit a **Fighter** in a **Ledge Hang**.

**Meteor Attack**:
An attack that launches an opponent directly downward. Each **Fighter** has at least one.

**Hitbox**:
The area in which an attack can connect.

**Hurtbox**:
The area of a **Fighter** that can be hit by an attack.
