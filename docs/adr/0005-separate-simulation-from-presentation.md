# Keep gameplay independent of rendering

**Decision.** Run the authoritative match simulation at 60 ticks per second. Feed it player inputs indexed by tick and slot, the rules, versioned fighter and stage data, and a reproducible random seed. Keep collision and hit detection on [the X/Y plane](0001-keep-combat-on-a-2d-plane.md). Rendering reads completed states. A visible pose, a sound finishing, a dropped render frame or a change of camera angle cannot decide a hit.

**Why.** The same exchange needs to work on the laptop, in a headless test, in replay and after a late network input. Fixed ticks let us compare events precisely. The cost is that gameplay state must be stored explicitly. We need to test reproducibility across platforms, including rounding and contact order. A fixed tick rate alone cannot prove determinism.

**Presentation.** Support higher rendering rates where hardware permits. On a 60, 120, 144 or 240 Hz display, replay the same inputs for the same number of ticks. Compare gameplay state and score at every tick. Interpolate visual transforms between snapshots. Reconcile effects by event identity and play confirmed commentary once.

**Tuning and replay.** Keep fighter attributes and moves in editable data. Validate the values and bind each match to one data revision. Record the seed, rules, initial state, revision and inputs. To correct a prediction, restore the snapshot immediately before the first changed tick and replay to the present. Compare the corrected state and events with a run that had the right inputs from the beginning. Include four to seven ticks of rewind in regression tests from the start.

**Developer menu.** In local practice, let the owner tune damage, knockback, movement and jumps, inspect hitboxes and hurtboxes, pause and advance exactly one tick, choose CPU behavior, toggle hazards and reset the match instantly. Keep overrides isolated from ranked and ordinary online play. Start a new recording after settings change. Show the active revision and offer a return to the approved baseline.

**Delivery.** Advance the playable prototype alongside the full design. Prove each mechanic with a headless example and a controller exercise before scaling content. The first replay case is the Stunt Rig reversal. Future tests need to include fighter state, rider slots, meter, score and confirmed effects.
