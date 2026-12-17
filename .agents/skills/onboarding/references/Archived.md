# Archived

Record completed outcomes and evidence here. If anything was postponed, cite its separate ID in [Deferred](Deferred.md). Search this file before reopening settled work. A completed prototype proves only the behavior named below.

| ID | Outcome | Evidence and follow-up |
| --- | --- | --- |
| DESIGN-001 | Documented the launch roster and move lists. | [Roster](../../../../docs/game-plan.md#meet-the-performers) and design checks cover 17 fighters and 374 distinct base moves. Their balance still needs match play in PLAY-001. |
| SIM-001 | Tested signature mechanics for DJ Claws, Strings, Shatter and Ribbit. | [Godot tests](../../../../game/tests/run.gd) cover individual mechanics and four-to-seven-tick corrections. Full scene integration belongs to PLAY-001 and subsequent fighter work. |
| CI-001 | Restored Linux baseline verification. | [GitHub Actions run](https://github.com/Ryan-AI-Studios/fight/actions/runs/49707278176) passed the 22 older springboard checks at 05528db. Newer branches need their own verification. |
| OPS-001 | Added the four work lists and [tooling skill](../../tooling/SKILL.md). | All three skills validated. Duplicate, dangling and incomplete task cases were rejected. Local Godot passed 5,681 checks. Cloud verification continues under OPS-002. |
| OPS-002 | Verified the published game branch and recorded cloud limitations. | At dab7f31, [Linux Actions](https://github.com/Ryan-AI-Studios/fight/actions/runs/49952191310) passed 5,681 checks. A read-only Codex Cloud worker confirmed the three skills and four work lists via GitHub. See [cloud failures](../../tooling/SKILL.md#cloud-failures). Running Godot inside the saved worker is deferred to OPS-003. |
| OPS-004 | Added the [resume snapshot](current-state.md), code map and evidence guidance. | Local verification passed 5,681 simulation checks. The work checker rejected closed, deferred, unknown, duplicate and missing next actions and a lost obligations link. A cold read exposed an ownership ambiguity, now clarified in onboarding. |
| OPS-005 | Documented the [stack](../../../../docs/dependencies.md#target-stack-and-verification), parallel ownership and [WhiteBoard](../../whiteboard/SKILL.md) workflow. | Authenticated read succeeded with no Fight cards. No post attempted. The simulation checker rejected 11 bad examples. All 25 simulation files and 5,681 local checks passed. Merge protection remains a repository setting. |
