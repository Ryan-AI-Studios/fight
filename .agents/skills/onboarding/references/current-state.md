# Current state

Updated 2026-12-16 after [PR 3](https://github.com/Ryan-AI-Studios/fight/pull/3) reached main. Compare the checkout with the [work lists](../SKILL.md#track-the-work) before acting.

**Milestone.** Two local slots can play Ruckus and Granite Gus on the Stunt Rig. See [controls and framework](../../../../docs/framework.md). Only three actions per fighter are wired into this match. The 17 written kits and isolated simulations have broader coverage.

**Next action.** PLAY-001 needs two people on the laptop to try the reversal on frames 22 and 23, verify recovery and rematch, and report whether the arrow, impact and fighters remain readable. Test two real pads. Keep PLAY-002 for advanced input conflicts.

**Verified.** [Windows and Linux on main](https://github.com/Ryan-AI-Studios/fight/actions/runs/49966580012) passed at 122a530. See [test maintenance](../../../../docs/development.md#test-maintenance) for timing history and [review fixture cleanup](../../tooling/references/advice.md#cleanup-after-routing-tests) for housekeeping. The [Meshy skill](../../meshy/SKILL.md) documents laptop delegation. Recheck Hands access in the session assigned to the asset. Check [Actions](https://github.com/Ryan-AI-Studios/fight/actions) for the exact revision before reuse.

**Blocked.** OPS-003 still needs a writable, identified Codex Cloud checkout of the intended revision. Local play and the Windows/Linux PR matrix can proceed independently.

**Unverified.** Device latency, real controller mapping, TV readability and eight-player hardware performance. NET-001 covers heavier loads. Keep the [release obligations](../../../../docs/development.md#release-obligations) visible through every handoff.
