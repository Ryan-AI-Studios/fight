# Current state

Updated 2026-12-16 on `design/match-rules`. Compare the checkout with the [work lists](../SKILL.md#track-the-work) before acting.

**Milestone.** First playable matchup. The repository has a headless simulator and written kits for 17 fighters. The Godot project has no playable main scene yet.

**Next action.** PLAY-001 starts with extending [springboard.gd](../../../../game/simulation/springboard.gd) to track riders and reset the board after a slam. Test empty and occupied ends, protected floor, one launch per rider and one score after replay. Keep the [frame 22 and 23 cases](../../../../docs/fighters/README.md#springboard-reversal) distinct.

**Verified.** Windows and [Linux Actions](https://github.com/Ryan-AI-Studios/fight/actions/runs/49954504153) passed 5,681 simulation checks at `ed0f986`. The [code map](../../../../docs/development.md#where-to-start-in-the-code) points to the existing tests. See OPS-005 in [Archived](Archived.md) for the new source checks and WhiteBoard read.

**Blocked.** OPS-003 needs a writable, identified cloud checkout of the intended revision. The local matchup can proceed independently.

**Unverified.** Controller feel, camera readability and eight-player hardware behavior still need a running game. Revisit TEST-001 when an attack can be shown and advanced one tick at a time.

Keep the [release obligations](../../../../docs/development.md#release-obligations) visible through every handoff.
