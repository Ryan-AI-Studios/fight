# The Greatest Showdown

A platform fighter where players control original fighters and launch opponents out of the arena.

## Language

**Simulation Tick**:
One gameplay step, lasting 1/60 of a second. The graphics system can draw several frames during a single step.

**Deterministic Replay**:
Repeating the same initial state, rules, data revision, seed and inputs to reproduce the same gameplay results on each **Simulation Tick**.

**Saved Replay**:
A recording of a **Game** that can be rewound, inspected and shared. It identifies the game version and balance patch used to play it.

**Favorite**:
A saved replay the player keeps when older matches leave the automatic history.

**Replay Takeover**:
Practice that starts from a selected tick in a **Saved Replay**. The player controls their fighter while the original recording stays intact. Opponents can use recorded inputs, adaptive CPU control, another local controller or training dummy instructions.

**The Greatest Hits**:
An optional montage of automatic highlights from a game or play session.

**Rollback**:
Restoring an earlier match state and replaying corrected inputs when a late input differs from the prediction.

**Fighter**:
A playable member of the traveling stunt show with a recognizable silhouette, a job or act, and a distinct way of fighting.

**Ruckus**:
The raccoon stagehand who accidentally becomes the show's star. He is a beginner-friendly **Fighter** who improvises with **Stage Props** using oversized stunt gloves.

**Boingo**:
The [rubber seal](docs/fighters/boingo.md) who thinks everyone is playing. He communicates through honks, squeaks, flipper claps and facial expressions.

**Flipper Snatcher**:
Boingo's charged down attack and only **Ledge Clip**. Away from a ledge he strikes the floor on both sides. At the edge his flipper visibly coils before striking below the lip and retracts slowly after a miss.

**The Big Bounce**:
Boingo's **Ultimate Attack** traps rivals in a marked inflatable castle. After 0.8 seconds of warning, two bounces deal 3% each before a giant inflatable seal launches each captive for another 20%.

**Elastic Rebound**:
Boingo's **Passive** bounces him off a wall once per airborne sequence when he moves under his own power. Enemy knockback cannot trigger it.

**Bouncy Business**:
Boingo's neutral special creates a shared bounce pad for six seconds. Each rider must wait half a second to bounce from the same pad again. Bouncing preserves remaining air jumps and recovery options. Each Boingo replaces only his own pad.

**Human Cannonball**:
Boingo's side special sends him forward with one wall ricochet independent of **Elastic Rebound**. A single wall contact can trigger only one bounce. The [party minigame](docs/party-modes.md#twelve-minigames) shares this name.

**Inflate-A-Seal**:
Boingo's **Recovery Special** inflates him and releases air to propel him upward.

**Flipper Flop**:
Boingo flattens and springs up to launch nearby rivals. Correct timing lets him absorb one ordinary strike. Grabs and heavy attacks beat it.

**Super Trampoline**:
The enhanced **Bouncy Business** pad is 50% wider and bounces everyone 25% higher.

**Pinball Wizard**:
The enhanced **Human Cannonball** allows two ricochets and limited steering between them. Each rival can take damage once per activation.

**Party Balloon**:
The enhanced **Inflate-A-Seal** increases recovery distance by 25% and gives Boingo a short optional delay before ascent.

**Extra Fluffy**:
The enhanced **Flipper Flop** withstands two ordinary strikes and launches rivals higher. Grabs and heavy strikes still interrupt it.

**Maestro Peck**:
The [woodpecker drum major](docs/fighters/maestro-peck.md) who leads the parade. His rhythm mechanics have visual timing cues.

**Encore**:
Maestro Peck's **Passive** repeats the final beak strike of One, Two, Three! or the closing sweep of Tap Dance at its original position after 24 frames, even on a miss. Each Peck can have one pending repeat. It deals 50% of the finishing strike's damage and 40% of its knockback.

**Symphony of Destruction**:
Maestro Peck's **Ultimate Attack** sends three musical shockwaves through a marked area. A golden gong delivers the finishing launch.

**Drumroll**:
Peck's series of rapid beak strikes and a finishing beat. Holding the input extends the roll and leaves Peck more exposed.

**Marching Orders**:
Peck's advancing baton swings with limited steering before the final strike.

**Crescendo**:
Peck's **Recovery Special**. He spins his baton overhead to rise quickly.

**Metronome**:
Peck's floor marker emits three 3% pulses half a second apart. One direct attack destroys it. Each Peck has one marker and waits one second after it ends to place either version.

**Thunderous Applause**:
Peck's enhanced **Drumroll** speeds up the beak strikes and ends with an explosive diagonal launch.

**Military Precision**:
Two ghostly musicians extend the reach of **Marching Orders**. The whole formation can land one finishing hit per rival.

**Flight of the Bumblebee**:
Peck's enhanced **Crescendo** rises 25% higher and allows limited horizontal steering.

**Double Time**:
Peck's enhanced **Metronome** emits five 2% pulses 0.3 seconds apart. It occupies the same single marker slot and opponents can destroy it.

**Sir Squeezington**:
The [accordion walrus](docs/fighters/sir-squeezington.md) who apologizes after launching opponents and worries about spilling tea.

**Under Pressure**:
Sir Squeezington's **Passive** stores one visible charge from a **Perfect Shield** or uninterrupted **Afternoon Tea**. Damage, grabs and other moves preserve it. Using **The Royal Belly Flop** or losing a stock clears it.

**Concertina Crunch**:
The bellows draw nearby rivals inward before a final chord launches them away.

**The Royal Belly Flop**:
Sir Squeezington's horizontal leap and belly-first landing. **Under Pressure** increases travel distance and knockback and grants brief **Partial Armor** against one ordinary strike during forward movement.

**Hot Air Heir**:
Sir Squeezington's **Recovery Special** uses a downward gust from his accordion to lift him.

**Afternoon Tea**:
An interruptible sip that fills the same single charge as a **Perfect Shield**.

**Grand Concertina**:
The enhanced **Concertina Crunch** pulls from 40% farther away. Opponents can shield or escape during preparation.

**The Imperial Belly Flop**:
The enhanced **Royal Belly Flop** allows limited landing control. With **Under Pressure**, it adds a landing shockwave. Each rival can take one finishing hit from the body or the wave.

**The Hindenbelly**:
The enhanced **Hot Air Heir** rises 25% higher with limited horizontal steering.

**High Tea**:
An invisible butler reduces **Afternoon Tea** preparation time by 40%. Opponents can still interrupt the sip. The single charge limit stays in effect.

**The Royal Philharmonic**:
Sir Squeezington's **Ultimate Attack** sustains a concert organ chord over a marked area. His hat shoots upward as a single shockwave launches rivals. **Under Pressure** stays available.

**Fender**:
The heavyweight rhinoceros beetle in the stunt ramp act. He has one air jump and the highest top running speed among heavyweights.

**Redline**:
Fender's three visible levels of momentum. Each lit level adds 5% of base knockback to Blind Spot, Head-On Collision, Full Throttle and Hit and Run. Damage stays unchanged. Braking and ordinary turns cost momentum. A hit resets it.

**Rev It Up**:
Fender's interruptible neutral special builds Redline while he stands still.

**Full Throttle**:
Fender's straight horn charge. Momentum sets distance and knockback. Walls and shields reverse his path, ramps send him into the air and each rival can take one hit per charge.

**Emergency Takeoff**:
Fender's tiny wings carry him upward. His existing momentum determines horizontal travel.

**Handbrake Turn**:
Fender's sliding shell strike reverses direction while preserving some momentum.

**Crash Landing**:
Fender's downward aerial can meteor a rival. Missing into the floor traps his horn for 36 frames.

**The Fender Grand Prix**:
Fender's **Ultimate Attack** marks three increasingly fast passes across a miniature racetrack. The third pass delivers the finishing launch.

**Turbocharged**:
Fender's enhanced **Rev It Up** doubles the rate of momentum gain.

**Nitro Boost**:
Fender's enhanced **Full Throttle** travels 30% farther and adds 15% knockback. A miss takes longer to stop.

**First Class**:
Fender's enhanced **Emergency Takeoff** rises 30% higher and allows limited steering.

**Tokyo Drift**:
Fender's enhanced **Handbrake Turn** preserves 90% of momentum and widens the shell strike.

**Zip**:
The lightweight gecko courier with the fastest initial acceleration, two **Aerial Jumps** and a talent for delivering the wrong package on time.

**Sticky Situation**:
Zip shares two seconds of grip across all walls. Holding still and climbing both use stamina. He remains vulnerable and can kick away into an immediate attack without spending an air jump. Landing restores stamina.

**Special Delivery**:
Zip punches with a spring-loaded glove from his satchel. Its occasional recoil gag is harmless.

**Express Lane**:
Zip dashes through a rival with a tail strike. A successful hit allows one damage-free reversal within 12 frames. A miss or shield contact grants none. Remaining aerial jumps stay available.

**Next-Day Air**:
Zip's recovery reels him toward a platform or ledge using his adhesive tongue. With no reachable surface he makes a weaker leap.

**Wrong Address**:
Zip uses a cardboard decoy to slip behind an approaching rival. A grab bypasses the move and poor timing leaves him vulnerable.

**Registered Mail**:
Zip's enhanced **Special Delivery** extends the glove 50% farther and pulls unshielded rivals half a character width inward on retraction.

**Fast Track**:
Zip's enhanced **Express Lane** travels 35% farther and extends the single reversal window to 18 frames.

**Overnight Guarantee**:
Zip's enhanced **Next-Day Air** adds 40% tongue reach, one midair adjustment and a 25% stronger fallback leap.

**Change of Address**:
Zip's enhanced **Wrong Address** leaves two decoys. A successful evasion places Zip farther behind the rival and cuts recovery time by 25%. Grabs still catch him.

**Same-Day Delivery**:
Zip's **Ultimate Attack** gives one second of warning. Harmless conveyors run for 1.5 seconds while rivals can jump or dodge away. The parcel deals 26% and launches each caught rival diagonally upward once.

**Slush**:
The snow-cone slug who skates through the aisles selling concessions. He has fast ground movement, slow braking and two aerial jumps.

**Slippery When Wet**:
Slush's running trail lasts four seconds. Everyone brakes less effectively on it, including Slush. He can skate on his own trail to build speed. Jumping clears the effect and overlapping trails do not compound it.

**Brain Freeze**:
Slush's mist reduces movement speed by 25% for 1.5 seconds, followed by two seconds of slowdown immunity. The effect cannot stack. Attack speed, jump height and defensive and recovery options are preserved.

**Sundae Driver**:
Slush's sweeping skate kick travels farther and launches rivals harder on his own running trail or **Ice Rink**.

**Soda Fountain**:
Slush recovers by riding a soda jet upward, spinning and spraying syrup.

**Ice Rink**:
Slush slams down a giant scoop of shaved ice. A small shockwave hits nearby rivals and a slick patch grants its owner both skating and **Sundae Driver** bonuses for six seconds. A new rink from the same player or destruction of the supporting floor removes it.

**Polar Vortex**:
Slush's enhanced **Brain Freeze** reaches 50% farther and spreads 30% wider. The slowdown and immunity rules stay the same.

**Double Dip**:
Slush's enhanced **Sundae Driver** adds a second kick after a hit. The second kick deals half the original damage and delivers the finishing launch.

**Big Gulp**:
Slush's enhanced **Soda Fountain** rises 35% higher with limited horizontal steering and a burst of colorful bubbles.

**Winter Wonderland**:
Slush's enhanced **Ice Rink** is 50% wider, lasts eight seconds and produces a larger initial shockwave. Both versions share one rink slot per player.

**The Great Brain Freeze**:
Slush's **Ultimate Attack** drops three marked waves of giant scoops. The machine shakes before a final avalanche launches caught rivals.

**Dusty**:
The lightweight tumbleweed stunt double with quick acceleration, two aerial jumps and strong downward kicks.

**Roll With It**:
Dusty's sprint reduces his vulnerable height by 40%. Low strikes, grabs and floor hazards still hit. He can attack or jump immediately. Reversing costs 25% of his current speed.

**Rolling Thunder**:
Dusty's dash attack deals 9%, rising to 12% after 30 continuous sprint frames. A full-speed miss costs 24 recovery frames.

**Dust Devil**:
Dusty spins in place to pull rivals within 1.5 widths inward, then kicks them away with both boots.

**Stunt Double**:
Dusty vaults over the nearest eligible rival ahead within two character widths and keeps his remaining air jumps. A shield permits the vault. Invincibility prevents targeting. The descending kick can be shielded or parried, and a precise hit can meteor. A miss costs 30 frames.

**Boots First**:
Dusty's downward aerial bounces him one character height on hit without replenishing aerial jumps or recovery. Precise contact delivers a meteor. A shield costs 20 recovery frames, a floor miss buries him for 30 frames and an offstage miss leaves him falling.

**Emergency Ejection**:
Springs in Dusty's boots launch him three heights upward. His helmet sometimes lags behind.

**Take Two**:
Dusty collapses into twigs for eight counter frames. A strike triggers a spinning kick from behind the attacker. Grabs bypass the counter. A miss leaves Dusty vulnerable for 28 frames.

**Prairie Cyclone**:
Dusty's enhanced **Dust Devil** pulls from 40% farther away with the same finishing kick and damage.

**Double Feature**:
Dusty's enhanced **Stunt Double** reaches 2.75 widths and allows one half-width midair landing adjustment. A miss still costs 30 frames.

**Sky High**:
Dusty's enhanced **Emergency Ejection** rises 30% higher with limited horizontal steering. The parachuting helmet is harmless.

**Third Time Lucky**:
Dusty's enhanced **Take Two** counters for two additional frames and adds 15% knockback on success. Grabs still bypass it.

**The Greatest Stunt Never Credited**:
Dusty's **Ultimate Attack** gives one second of warning before three Western movie facades fall half a second apart. Each deals 4% outside marked openings. The finishing shockwave deals 18% and delivers the only major launch.

**Swoop**:
The lightweight kite bird and high-wire performer. His three **Aerial Jumps** reach 80%, 60% and 40% of his ground jump height.

**Catch the Wind**:
Swoop's passive. Holding jump on descent gives 40% of normal fall speed and 130% horizontal steering, without invincibility. Releasing jump or starting an aerial attack preserves unused time. Swoop gets 120 glide ticks and one **Bank** until he lands on solid ground.

**Bank**:
Flick opposite Swoop's travel while gliding to reverse direction, retaining 80% of his horizontal speed and gaining a quarter of a Ruckus height. Gradual steering preserves the bank. A ledge catch does not restore the turn.

**Glide Only**:
Swoop's optional remappable action for gliding without spending an air jump. Holding ordinary jump through an aerial attack also resumes gliding on descent when free to act.

**Leading Edge**:
Swoop's forward aerial deals 11%. The outermost wingtip adds 25% knockback.

**Plummeting Perfection**:
Swoop dives beak-first. Press jump before impact to spend one flap and pull out with horizontal momentum intact. The first four active frames deliver a meteor. Later hits send rivals diagonally downward. A shield or rival contact closes the escape window. A floor miss leaves his beak stuck for 30 frames.

**Gust of Applause**:
Swoop's wing clap reaches two widths and deals 5%. Airborne rivals get 35% more horizontal push.

**Ribbon Run**:
Swoop corkscrews three widths forward, level or 15 degrees up or down. He can use it once in the air before landing and keeps his remaining flaps. A miss costs 26 frames.

**Updraft**:
Swoop's recovery special lifts him 2.5 heights and leaves a current for 1.5 seconds. Teammates and opponents can ride it. Each Swoop can maintain one current.

**Air Brake**:
Swoop stops both horizontal and vertical motion for eight frames before kicking downward for 9%. He remains vulnerable.

**Standing Gust**:
Swoop's enhanced **Gust of Applause** reaches 40% farther and pushes 25% harder horizontally with unchanged damage.

**Double Corkscrew**:
Swoop's enhanced **Ribbon Run** travels four widths and allows one midflight adjustment. Both versions share one airborne use.

**Second Wind**:
Swoop's enhanced **Updraft** rises 30% higher and produces a 40% wider current lasting 2.5 seconds. Everyone can ride it.

**Emergency Stop**:
Swoop's enhanced **Air Brake** can hold for up to 24 vulnerable frames before a 13% downward kick. The two versions share one airborne use until a solid landing.

**The Perfect Ten**:
Swoop's **Ultimate Attack** gives one second of warning before three hoop passes spaced half a second apart. Each wind trail deals 4% once per rival over 20 frames. A diving spiral deals 18% and launches upward for a maximum combined 30%.

**Mockingbird**:
Swoop's left taunt exaggerates an opponent's fighting stance. Each fighter gets a distinct impression, including Swoop himself. Every version uses the same timing and knockdown reward rules.

**Lumi**:
The golden lantern moth who operates the follow spot. Three markings on her antennae show her remaining **Aerial Jumps**, each reaching 55% of her ground jump height.

**Night Light**:
Lumi's passive. Hold jump on descent to maintain altitude with half horizontal movement and no invincibility. Her abdomen dims as she spends 90 hover ticks. Release to pause. A solid landing restores the supply.

**Hover Only**:
Lumi's optional remappable action to hover on descent without spending an air jump. Holding ordinary jump through an aerial attack also resumes **Night Light** on the next free descending frame if time remains.

**Light Touch**:
Lumi's sideways antenna strike deals 7%. The tip delivers 20% extra knockback.

**Falling Star**:
Lumi shows the **Butterfly Landing Warning** for 18 frames. A direct hit deals 15% and delivers a meteor during the first five descent frames. The landing burst reaches 1.5 widths on both sides and deals 5% only to rivals missed by the dive. A miss leaves her vulnerable for 30 frames. The attack grants no aerial resources.

**Butterfly Landing Warning**:
The golden butterfly outline beneath Lumi during designated dive preparations. It marks the expected landing surface. It has no effect on launch direction, even inside Max's **Spotlight**.

**Paper Lantern**:
Lumi's neutral special places one floating lantern for four seconds. Press again for a 12-frame pulse and a 10% upward explosion. A teammate can redirect it into a moving hazard dealing 4% without extending its lifetime. Opponents can destroy it.

**Moth to a Flame**:
Tap Side B for Lumi's two-width headbutt or hold for four frames to target her **Paper Lantern** within three widths. A line shows the target. Reaching it consumes the lantern and creates a 6% explosion. Destroying it midflight leaves Lumi flying toward its recorded position without a burst.

**Emergency Lighting**:
Lumi's recovery rises 3.5 heights toward an overhead light with limited horizontal steering and no invincibility.

**Bump in the Night**:
Lumi folds her wings and darkens her abdomen. A strike during the eight-frame counter window triggers a 13% defensive burst. Grabs bypass it. A miss costs 30 frames.

**Lantern Festival**:
Lumi's enhanced **Paper Lantern** lasts six seconds and has a 40% larger detonation radius. Each Lumi can still maintain only one lantern.

**Guiding Light**:
Lumi's enhanced **Moth to a Flame** extends ordinary travel by 30% and targeting range by 50%, with one small midflight adjustment.

**High Beams**:
Lumi's enhanced **Emergency Lighting** rises 35% higher with improved steering and a small burst on arrival. It gives no invincibility.

**Night Terror**:
Lumi's enhanced **Bump in the Night** adds two counter frames, 35% more burst radius and 15% more knockback. Grabs bypass it.

**Please Leave a Light On**:
Lumi's **Ultimate Attack** gives one second of warning before three lamps fall half a second apart for 4% each. The chandelier's 18% shockwave launches diagonally for a combined maximum of 30%. Only background scenery dims.

**Big Top**:
The pink elephant acrobat with one aerial jump, strong vertical recovery and a long trunk. His **Handle With Trunk** grab lets him carry a rival toward a throw. Big Top Backstage is the setting of **The Stunt Rig**.

**Handle With Trunk**:
Big Top's grab reaches roughly twice the ordinary distance on frames 12–15. He can walk at 45% speed with a captive for up to 2.5 seconds and choose any throw direction. A **Grab Break**, a successful **Struggle** or a rescue frees the captive. Rescuers must deal 8% in one strike or 12% across 30 frames. A thrown fighter deals 8% and moderate knockback to each eligible bystander once per throw and can hit working props and active hazards.

**Struggle**:
After the opening grab-break window against Big Top or DJ Claws, a captive needs six to twelve inputs depending on damage. Count at most one every six frames. The accessible hold option matches this rate. Escape prevents the same grappler from regrabbing that fighter for 30 frames.

**Trunk Lift**:
Big Top's shieldable upward trunk strike launches rivals vertically. It cannot start a carry.

**Flying Trapeze**:
Big Top reaches forward in the air. The strike deals 13%. Contact at the fingertips adds 25% horizontal knockback.

**The Dismount**:
Big Top dives feet-first with a meteor on precise contact. Each rival can take one hit from the feet (16%) or a landing wave (7%). He salutes even on a miss, leaving himself vulnerable for 36 frames. The floor cracks are cosmetic.

**Sumo Stomp**:
Big Top's charged down attack sends three tremors along the floor. Each rival takes at most one hit for 11–20% depending on charge.

**Ball of Fame**:
Big Top rolls a red circus ball toward rivals. Each of the first three returns adds 15% of the original speed and damage. The fifth bursts the ball into confetti. Each Big Top has one ball in play at a time.

**Trunk and Disorderly**:
Big Top's lunging grab catches a shielding rival and automatically throws them behind him after the **Grab Break** window.

**Jumbo Jet**:
Big Top flaps his ears for a high vertical recovery with limited steering and no invincibility.

**Safety Net**:
Big Top catches descending fighters, launching rivals upward and bouncing teammates to safety. The net restores a teammate's spent recovery special once per airborne trip. Air jumps stay unchanged.

**Trunk Call**:
Big Top's only **Ledge Clip**. Down + LB near the edge with an empty trunk tosses the eligible rival who has hung there longest. Everyone else stays attached. He cannot carry the target. A miss leaves him exposed for 36 frames.

**Elephant in the Room**:
Big Top's ultimate. A circus spotlight shows the landing point and locks when he commits. The center delivers the strongest knockback. The landing deals 20%. Three jumpable waves deal 4% each, for a total of up to 32% per rival.

**Overinflated**:
The enhanced **Ball of Fame** rolls a 50% larger ball with 25% more initial damage. Rivals can return it.

**Stretch Goal**:
The enhanced **Trunk and Disorderly** extends lunge reach by 35% and increases throw knockback by 20%. The **Grab Break** window stays the same.

**Frequent Flyer**:
The enhanced **Jumbo Jet** rises 35% higher with improved steering and a 6% takeoff gust. Big Top stays vulnerable.

**Safety First**:
The enhanced **Safety Net** is 50% wider and launches both allies and rivals 25% higher. Both versions share one recovery refill per airborne trip for each ally.

**DJ Claws**:
The middle-heavy crab DJ with a turntable in one claw. He runs 25% faster than Ruckus and has one aerial jump. His standing grab reaches 125% of standard range on frames 8–10. A miss leaves him exposed for 21 frames. His crimson flush and steaming headphones are cosmetic.

**Turn the Tables**:
DJ Claws automatically spins a captive for up to 1.2 seconds. A 120 BPM record marks two five-frame windows for 20% extra throw knockback. Press LB again with a direction or flick the right stick. Ordinary throws remain available between beats. Captives can **Struggle**.

**Scratch That!**:
DJ Claws's Down B spin reverses one physical attacker for 10% damage and 110% of incoming knockback. Cap the launch at Ruckus's fully charged Loading Dock against that attacker at their current damage. The spin has five active frames and 30 recovery frames on a miss. Grabs, projectiles and stage hazards bypass it.

**Double Click**:
DJ Claws snaps three times with the small claw, then pinches once with the turntable claw.

**Record Scratch**:
DJ Claws's neutral aerial extends both claws for a series of spinning hits. His defensive reversal uses Down B.

**Claw Machine**:
DJ Claws reaches forward in the air. Try 25% more horizontal knockback only for opponents caught between the pincers.

**Needle Drop**:
DJ Claws plunges upside down. A precise needle hit delivers a meteor. The record skips when he lands and briefly repeats his last syllable.

**Subwoofer**:
DJ Claws's speaker pulse reaches three Ruckus widths and pulls opponents up to 1.5 widths toward him. Shielding blocks the pull. Try a shared two-second cooldown with **Maximum Volume** for each DJ.

**Side Hustle**:
DJ Claws scuttles three Ruckus widths in 18 frames. Cancel with X into Crossfade or LB into a grab on frames 6–16. An uncanceled run or a missed follow-up costs 20 frames of braking.

**Turntable Tornado**:
DJ Claws's spinning recovery covers up to four Ruckus widths sideways and 2.5 Ruckus heights up, with several light hits.

**Fishing for Fans**:
DJ Claws's only **Ledge Clip**. Down + LB near a ledge flips the longest-hanging eligible rival a short distance onto the deck for 7%. A miss leaves him pinned for 36 frames.

**Perfect Throw**:
DJ Claws releases a captive during a **Turn the Tables** bonus window for 20% extra knockback. A golden note, grin and distinctive bass hit confirm the timing. Against Maestro Peck, his sampled sneeze occasionally replaces the bass.

**The Vinyl Countdown**:
DJ Claws's ultimate. After one second of interruptible setup, three alternating speaker blasts deal 5% each. Both speakers fire together for one 15% finish. Jump above the marked area to escape.

**Maximum Volume**:
DJ Claws's enhanced **Subwoofer** reaches 40% farther and pulls 30% harder. Shielding blocks it.

**Fast Forward**:
DJ Claws's enhanced **Side Hustle** travels 35% farther and allows one turn before committing to a claw attack or grab.

**Hurricane Season**:
The enhanced **Turntable Tornado** gains 35% height, 25% horizontal distance and a stronger final hit.

**Instant Replay**:
DJ Claws's enhanced **Scratch That!** has eight active frames. It deals 13% and returns 125% knockback up to the same fully charged Loading Dock limit.

**Sold Out!**:
Proposed achievement for hitting all seven opponents with one confirmed finale of The Vinyl Countdown. Friendly fire, earlier hits and separate activations cannot fill missing spots.

**Madame Shatter**:
The porcelain magician who uses illusions and short position swaps. Her reassembly after a knockout is part of her performance.

**Gilt Edge**:
Shatter's proposed passive keeps a single gold mark on a platform for six seconds. The Disappearing Act uses it for an interruptible swap. Breaking the platform removes the mark.

**Cabinet of Mirrors**:
Empty Cabinet gains a decoy door. A gold seam gives the real exit away.

**Now You Don't**:
The Disappearing Act gains range and a stronger ribbon strike on arrival.

**High Hat**:
Hat and Hare gains height and one steering correction.

**Quick Change**:
Set the Mark can reach one width ahead and recovers sooner.

**Professor Ribbit**:
The frog inventor who builds temporary platforms, uses malfunctioning gadgets and moves objects with his tongue.

**The Stepper**:
Ribbit's proposed temporary platform supports anyone and restores no movement resources. Each Ribbit can build one at a time. The assembly cooldown begins when the step breaks or expires.

**Peer-Reviewed Parasol**:
Unreliable Umbrella snaps twice in the same spot.

**Long-Distance Hypothesis**:
Tongue Tether reaches farther and pulls Ribbit farther toward contact.

**Revised Trajectory**:
Rocket Equation gains a course correction and more damage.

**Reinforced for Testing**:
Assemble Step builds faster. The second ordinary hit breaks the step.

**Madame Strings**:
The spider puppeteer who controls her own attacks and a wooden puppet at once. Hitting the puppet can interrupt her combination.

**Two to Tango**:
Madame Strings controls the puppet's reach on a visible thread. A paired swipe starts with the puppet and ends with a glove. A puppet hit interrupts the sequence without hurting Strings unless her own body also takes a hit.

**Loose End**:
Proposed ledge clip that lowers the puppet on a thread. Strike the puppet during the warning to interrupt it.

**Front-Row Seats**:
Take Your Places gains reach and jab damage.

**Reel Them In**:
Tug of War adds damage and draws the rival closer.

**Flying Solo**:
Upward Pull carries Strings farther on recovery.

**Knot Again**:
Cut the Strings halves the bracing time on recall.

**Soft Landing**:
Ruckus's **Passive** reduces the landing delay from ten frames to six when he lands during an aerial normal that hit a rival.

**Curtain Call**:
Ruckus's **Ultimate Attack** closes padded curtains across a marked area and launches opponents upward.

**The Stunt Rig**:
The first arena, a training stage for the traveling stunt show. Its **Party Layout** puts the **Springboard** between the fighters. The approved setting is Big Top Backstage.

**Max**:
The human ringmaster who rigs the show, manipulates the **Spotlight**, and commentates even when he's fighting. He is a playable **Fighter** in versus and the three-phase final boss of the **Arcade Tour**.

**Spotlight**:
The five-second circle placed by **Max** with neutral special. It deals no damage. Each Max can maintain one in **Hazard-off** and other matches.

**Center of Attention**:
Max's **Passive** applies only to **Take a Bow**. It launches a rival upward inside his own **Spotlight** at contact and sideways outside it.

**Take a Bow**:
Max's side special. He bows and sweeps with his cane and tailcoat, leaving himself open if he misses.

**Grand Entrance**:
Max's **Recovery Special**. A retractable aerial cable lifts him into a heroic pose.

**Prime Time**:
The enhanced **Spotlight** is 50% wider and lasts five seconds.

**Standing Room Only**:
The enhanced **Take a Bow** adds a second sweep that opponents can shield, leaving Max open to a counterattack.

**VIP Entrance**:
The enhanced **Grand Entrance** gives Max extra reach and limited horizontal steering.

**Autograph Please**:
Max flicks a signed photograph a short distance. An opponent can reflect it.

**Limited Edition**:
The enhanced **Autograph Please** throws three photos in a fan. Each can be reflected separately. A fighter can take damage only once from the entire fan.

**The Greatest Show on Earth**:
Max's **Ultimate Attack** features synchronized dancers, confetti and a giant golden statue that flattens Max in the closing gag.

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

**Character Page**:
A guide to one **Fighter** with a biography, difficulty rating, strengths, weaknesses, moves, video demonstrations and strategies.

**Friendship**:
A [bond between performers](docs/game-plan.md#cast-friendships) expressed through cooperative celebrations, teammate dialogue, rescue reactions and occasional **Arcade Tour** encounters. It gives no competitive bonus and is independent of the players' friends lists.

**Rivalry**:
A [personal feud](docs/game-plan.md#cast-rivalries) between two **Fighters** that changes their introductions, reactions and victory lines. In the **Arcade Tour**, rivals can form temporary alliances, help each other and reconcile.

**Couch Play**:
A match for up to eight people playing together on one screen.

**Couch Party**:
A local session for up to 32 registered participants rotating through at most eight active **Player Slots**.

**Party Host**:
The participant who controls shared session settings and can hand them to someone else. Network hosting can stay on the same machine.

**Party Playlist**:
An ordered series of matches and minigames with points toward an overall winner.

**Rotation**:
One pass through the registered couch participants, with each person playing once in a balanced group.

**Mischief**:
The default obstacle-course setting, with shoves, grabs, throws and limited attacks.

**The Gauntlet**:
A points-based obstacle championship that mixes races, survival and team challenges.

**Heckler Mode**:
An optional party rule that lets eliminated players influence an active event through limited interactions. Competitive play disables it.

**Adjusted Time**:
A racer's elapsed time plus off-screen penalties and minus earned time bonuses. The lowest adjusted time wins.

**Ghost**:
A translucent recording of a previous race that cannot affect the current course or competitors.

**Course Rating**:
A player's assessment of a community course's quality. Difficulty has its own five-star scale.

**Course Record**:
The best eligible performance for a course gameplay revision, route, rules and player format. Exact ties share rank, with the earliest submission listed first.

**Beat the Builder**:
A badge earned by beating a course creator's verified benchmark under matching conditions.

**The Grand Spectacular**:
The annual community championship for fighting, racing, Boss Rush, survival, course creation and entertaining replays.

**The Workshop**:
The community hub for discovering, creating, collecting and publishing content.

**Course Code**:
A unique shareable identifier for a published course.

**Remix**:
A modified version of another creator's course. The original creator chooses whether editing and republication are permitted. Published remixes retain their source history.

**Backstage Brawl**:
A scrolling beat-'em-up for one to four players using encounters and scenery from the **Arcade Tour**.

**Boss Rush**:
A succession of **Arcade Tour** boss encounters.

**The Never-Ending Show**:
Endless survival with upgrade choices every five waves and bosses every ten.

**Max's Mad Rules**:
A party mode in which Max announces temporary changes to play.

**Mystery Pick**:
A random fighter choice kept hidden until the entrance animation.

**Player Slot**:
One participant's place in a match or **Tour Run**. Friends sharing a screen each occupy a separate slot.

**Host Migration**:
The automatic transfer of a private lobby to another participant when the current host leaves and a replacement is available.

**Headliner**:
The highest ranked division, reserved for the global top 100 players.

**The Main Attraction**:
A temporary title held by the player currently ranked first worldwide.

**Account Level**:
A permanent measure of overall experience across eligible modes, capped at 999. It has no effect on matchmaking.

**Fighter Mastery**:
A 50-level progression track for one performer. Milestones unlock cosmetic rewards and leave the fighter's combat abilities unchanged.

**Local Profile**:
A player's saved progression, controls, accessibility preferences, achievements, cosmetics and statistics. It follows the person across controller changes.

**Guest Profile**:
A temporary local player record that can become a permanent **Local Profile** with its session progress intact.

**Fighter Preset**:
One of five cosmetic combinations a player can save for a fighter and select before a match.

**Account Rank**:
A player's overall competitive standing across the roster.

**Fighter Rating**:
A player's proficiency with a specific **Fighter**, updated after each confirmed **Game**. It supplies 30% of the initial matchmaking calculation. Overall account skill supplies the remaining 70%.

**Placement Set**:
A completed ranked **Set** counted toward initial placement or seasonal recalibration. A drawn set counts. A verified connection failure does not.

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

**Knockout Credit**:
Recognition for causing another **Fighter**'s **Ring-out**. A hit can earn credit for an environmental knockout for five seconds, until recovery or a rival's intervening hit.

**Respawn Platform**:
A temporary platform a returning player can steer sideways for up to three seconds before dropping back into play.

**Respawn Protection**:
Protection while riding the **Respawn Platform**, followed by two seconds of invincibility starting on release. Starting an attack, grab or special ends it immediately.

**Invincibility Frame (i-frame)**:
One simulation tick during which a **Fighter** is immune to incoming hits. At 60 ticks per second, six such ticks last a tenth of a second.

**Super Armor**:
Protection that lets a **Fighter** continue a move through incoming strikes while still taking damage.

**Partial Armor**:
Protection that lets a **Fighter** continue a move through strikes below a strength threshold while still taking damage.

**Armor Breaker**:
A designated strike that breaks armor even when the accumulated damage has yet to reach its limit.

**Combat Inspector**:
A training tool for examining inputs, hit detection, move timing and protection one simulation tick at a time.

**Game**:
One contest with its own clock, score or stocks, and any **Sudden Death** needed to resolve it.

**Set**:
A series of **Games** between the same competitors. Winning two games wins a ranked best-of-three set. Two consecutive drawn games end a ranked set without a winner.

**Stage Ban**:
Removing a stage from the pool of choices for an upcoming game.

**Ranked Rematch**:
The one extra **Set** the same opponents can play immediately before returning to matchmaking. Replaying a drawn **Game** is part of the current set.

**Tournament**:
An organized event for up to 32 entrants with automatic bracket progression or round-robin standings.

**Spectator Delay**:
A time gap between live play and what spectators can see or hear, including results, replays and commentary.

**Elimination Tiebreaker**:
A one-stock game at 100% damage that resolves two consecutive draws in an elimination bracket. Repeat until there is a winner.

**Sudden Death**:
A tiebreaker with one life per tied leader and shrinking **Blast Zones**. Start at 150% damage. Simultaneous elimination of the last contenders leads to retries at 200%, 250% and 300%, then a draw.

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

**Last Laugh**:
A defensive action that spends two segments of **Showmanship** to reduce outward momentum by 60% during the six ticks before a predicted **Ring-out**. Availability depends on the mode.

**Combo Scaling**:
A gradual reduction in damage and hitstun during an uninterrupted sequence of hits.

**Infinite Combo**:
A repeating sequence that keeps a **Fighter** from regaining control indefinitely. The game interrupts the loop and separates the fighters.

**Ultimate Attack**:
A **Fighter**'s signature move that spends a full **Showmanship** meter when the match rules enable it. Its visible windup gives opponents a chance to interrupt it while play continues in the arena.

**Shield**:
A defensive stance that blocks strikes and leaves the **Fighter** vulnerable to a **Grab**. Holding it drains durability and releasing it restores durability.

**Shield Break**:
The brief stun a **Fighter** suffers when their **Shield** runs out of durability.

**Tech**:
A timed defensive input at wall or floor impact that prevents a hard bounce after a launch, grants four invincibility frames and lets the **Fighter** act sooner.

**Perfect Shield**:
A timed **Shield** that costs no durability on the block and lets the defender recover sooner.

**Parry**:
A timed tap toward the incoming attack together with shield. Success deflects an eligible hit and opens a brief chance to counterattack.

**Counter-parry**:
A **Parry** against a reply during the 12-frame disadvantage. The first counter-parry has a two-frame window and the last has one.

**Reflection**:
A **Parry** that returns a projectile and transfers its ownership to the defender. Four reflections raise speed and damage in steps. The fifth destroys the projectile. Reflections have a separate count from melee counter-parries.

**Clash**:
Contact between opposing active attack hitboxes on the ground or in the air. Higher priority wins. At equal priority both attacks stop and both fighters recover together.

**Perfect Dodge**:
An evasion that narrowly avoids an attack during the first two protected frames of a **Dodge**, earning one-eighth of a **Showmanship** segment and cutting recovery by 25%.

**Directional Influence**:
The control a **Fighter** has over their launch angle when struck.

**Grab**:
A close-range move that catches an opposing **Fighter** through a **Shield** or armor.

**Grab Break**:
A timed defense that frees a caught **Fighter** before a throw. The escape gets harder as **Damage Percentage** rises.

**Dodge**:
An evasive move with vulnerable startup and recovery around a short window of invincibility.

**Dodge Fatigue**:
A shared penalty across a **Fighter**'s dodges. Each use adds two frames of fatigue up to four. Every half-second without dodging restores one frame of protection.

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
