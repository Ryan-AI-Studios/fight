# Current state

Updated 2026-12-16 on `design/match-rules`. Compare the checkout with the [work lists](../SKILL.md#track-the-work) before acting.

**Milestone.** Two local slots can play Ruckus and Granite Gus on the Stunt Rig. See [controls and framework](../../../../docs/framework.md). Only three actions per fighter are wired into this match. The 17 written kits and isolated simulations have broader coverage.

**Next action.** PLAY-001 needs two people on the laptop to try the reversal on frames 22 and 23, verify recovery and rematch, and report whether the arrow, impact and fighters remain readable. Test two real pads. Keep PLAY-002 for advanced input conflicts.

**Verified.** Windows passed 5,766 simulation checks, 13 Node tests and a headless scene exercise including pause, frame advance and restart. A local 1280×720 capture showed the jab and projected combat boxes. [Windows and Linux](https://github.com/Ryan-AI-Studios/fight/actions/runs/49959322873) matched the replay digest at 8e09ff2. A scoped Neon review of that revision prompted additional input and spawn tests. Check the [Actions runs](https://github.com/Ryan-AI-Studios/fight/actions) for the exact revision before reuse.

**Blocked.** OPS-003 still needs a writable, identified Codex Cloud checkout of the intended revision. Local play and the Windows/Linux PR matrix can proceed independently.

**Unverified.** Device latency, real controller mapping, TV readability and eight-player hardware performance. NET-001 covers heavier loads. Keep the [release obligations](../../../../docs/development.md#release-obligations) visible through every handoff.
