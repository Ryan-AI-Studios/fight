---
name: onboarding
description: Orients agents starting or resuming The Greatest Showdown game, updating project conventions, or deciding which work belongs in a cloud checkout or on the laptop. Use for this fight repository only.
---

# The Greatest Showdown

## Resume from the checkout

1. Read `AGENTS.md` and [current state](references/current-state.md). Run `git status --short --branch`, `git rev-parse HEAD` and `git log --oneline -5`. Preserve edits. If the handoff and checkout disagree, inspect the intervening changes and work lists before relying on old results.
2. Read [tooling](../tooling/SKILL.md), then run `node tools/check-design.mjs` before substantial edits to establish a baseline. Report any existing failure separately and investigate it before relying on affected checks. Read `docs/design-brief.md` and `GLOSSARY.md`. List `docs/adr/` and read the decisions governing the change. Start from the [code map](../../../docs/development.md#where-to-start-in-the-code) and the relevant section of `docs/game-plan.md`. Verify actual files before claiming a feature is playable.
3. Continue the current task without asking the owner to endorse routine recommendations. Use the brief to choose reversible defaults. Label new numbers and uncertain mechanics as playtest proposals. Keep explicit owner decisions distinct. Escalate genuine conflicts, consequential choices the owner must make and missing authorization.
4. Explain changes through what a player sees, hears or can do. When the owner asks for a design interview, use the linked interview workflow in `AGENTS.md`.

## Track the work

Read [Active](references/Active.md), [Planned](references/Planned.md) and [Deferred](references/Deferred.md) in full before planning. Search [Archived](references/Archived.md) for prior results and reasons before reopening a task. Use the lists for coordination and link to the detailed design for scope.

Current state is a snapshot of the last handoff. An Active row may belong to another worker who is still editing. Respect the named owner and follow your specific assignment. When resuming the project without an assignment, use the next action only after checking that its ID is still open and its files are free. A review request does not transfer ownership.

For parallel work, follow [parallel assignments](../../../docs/development.md#parallel-assignments). If WhiteBoard is configured on the laptop, read [whiteboard](../whiteboard/SKILL.md) and check pending answers before resuming a decision-dependent task. Keep the lists authoritative even when the board is down.

1. Check every deferred trigger against the upcoming work. Fold related work into the plan when it fits, preserving its ID and acceptance check. Leave the rest deferred with a concrete reason to revisit.
2. Give each outcome a stable ID such as PLAY-004. Add one table row to Planned with a testable outcome. Move that row to Active when someone starts. Include the owner, scope and next check. Check for overlapping work before claiming files.
3. Move verified work from Active to Archived with evidence. If the entire item slips, move it to Deferred with its reason and trigger. For a partial result, archive only what passed and give each postponed part its own linked ID in Deferred. Resume deferred work through Planned or directly in Active if starting now.
4. Keep each ID in exactly one table at a time. Move rows in the same change as the work. When several agents share a task, one integrator updates the tables using their results. Empty tables need only their headings. The design checker validates the lists.

## Route the work

- Start playable work with the [match framework](../../../docs/framework.md). Keep each module responsible for one behavior. Extract unrelated concerns as soon as they appear. Follow the [source and merge checks](../../../docs/development.md#merge-and-source-checks) before adding another feature.
- For critical decisions use [independent Fable and Neon feedback](../tooling/references/advice.md). If either architectural advisor is unavailable, substitute OpenCode DeepSeek V4.1 Flash 1214 for that advisor. Keep notes local and validate the advice. For PRs use the [separate Neon to Sonnet review](../tooling/references/advice.md#pr-review).
- When adding tests, compare the scenarios already covered. At each milestone, every tenth PR or a recurring slowdown, review [test timings and overlap](../../../docs/development.md#test-maintenance). Record the outcome and any deferred work. Follow [merge and branch cleanup](../../../docs/development.md#merge-and-source-checks) when integrating.

Read [tooling](../tooling/SKILL.md) before setup, choosing a worker or running project commands. Check the actual execution host and tools there.

- For portable assignments, cloud availability checks, or returns, read [fight-handoff](../fight-handoff/SKILL.md) and `docs/development.md` in full. Prefer Codex Cloud for independent work with an accessible base. If a remote cannot see the files, give it a self-contained test case when possible. Continue locally if no suitable worker is available.
- Use the least costly capable subagent when useful and authorized. Try Luna for bounded writing, fixture audits and straightforward edits. Consider Terra for visual review and Sol for intertwined implementation and tests. Choose from the actual available models. Give each worker exclusive files, one outcome and a check. The integrator reviews the combined changes.
- Record where each task ran and what evidence came back. A local subagent, an automated workflow and a remote coding session are different. Keep the owner's OpenCode configuration intact.
- Proceed with useful work within the owner's no-extra-cost limit. Do not purchase credits, activate paid services, raise spending limits or consume paid asset credits on the strength of that preference.
- Reserve real controller, display, latency, sound and private platform checks for the laptop. Keep credentials, signing, restricted SDKs and paid asset jobs out of shared checkouts. Check `docs/dependencies.md` before adopting software.

## Keep design and code together

Use the [target stack](../../../docs/dependencies.md#target-stack-and-verification) to separate approved dependencies from proposals. The source checks catch common direct simulation dependencies. Review indirect calls and prove replay behavior separately. For new shared interfaces, agree on example inputs and outputs before dividing work.

- Check `docs/fighters/README.md` before changing a move. Follow the fighter's guide and corresponding data and tests. Preserve the shared 22 inputs and check move names across the cast. Clearly identify design-only content.
- Authoritative play uses 60 ticks per second and XY contacts. Keep camera, audio and animation outside the simulation. For changes to play, compare a clean replay with corrections four through seven ticks late. Include a controller exercise.
- Make each rollback case prove a different prediction before comparing the corrected replay. Change the input on a tick when the move reads it. Rewind from the snapshot just before that tick and replay exactly the requested depth. In GDScript tests invoke the supplied callable with `check.call(...)` and declare explicit types for values read from dictionaries. The runner can print a partial count after a script error. Trust the full verifier's exit status.
- Update the glossary when a term settles. Use a decision record for a durable choice with a consequential trade-off. Avoid duplicating balance tables here.

## Verify and maintain

Before publishing a laptop-authored skill, inspect the staged files, including references and agent metadata. Replace personal paths with portable instructions and remove account balances, private session identifiers and raw observations. Keep local evidence under ignored `.local/`. Confirm linked files are tracked together and run the design checker in a clean checkout or on CI. A local link can pass while its untracked target is missing on GitHub.

For substantial changes, define the player-visible outcome and what would prove it in the existing task before editing. Follow the [review and evidence guidance](../../../docs/development.md#review-and-evidence). Keep implementation, independent review and human playtesting separate.

At the end of a session that changed project state, the integrator refreshes [current state](references/current-state.md). Replace stale text with the date, milestone, **one** next action starting with an Active or Planned ID, verified evidence with its tested revision, blockers and unverified work. If both queues are empty, write `**Next action.** None.` and explain what would reopen work. Keep the release obligations link. Use Git and Archived for history. Keep this short enough to scan and avoid copying the task tables.

Run `node tools/verify.mjs --setup` for the first Windows or Linux x64 setup using Node 26. Repeat with `node tools/verify.mjs`. For a design-only checkout without Godot, use `node tools/check-design.mjs`. Report the checks actually run, their scope and any hardware gaps.

Capture reusable lessons as soon as the evidence is clear. Update the skill that owns the procedure in the same change. Record the symptom, how to recognize it, and the verified next action. Label unresolved limitations explicitly. Replace stale guidance at its source so the next worker can avoid the failed attempt. If the worker is read-only, return the exact proposed correction to the integrator. The integrator applies it before archiving.

Keep lengthy procedures in focused references and link them here with a reason to open them. Keep the skill map below current. Recheck links and commands from the repository root. Store task status in the four lists and lasting procedures in the skills.

| Local skill | When to read it |
| --- | --- |
| onboarding | Start or resume the project and maintain these conventions. |
| [tooling](../tooling/SKILL.md) | Check laptop, cloud, service and hardware capabilities. |
| [whiteboard](../whiteboard/SKILL.md) | Check shared Fight status, retrieve decisions and verify authorized reports. |
| [meshy](../meshy/SKILL.md) | Delegate Meshy desktop work to local OpenCode. Check Helping Hands MCP and task-scoped permissions first. |
| [fight-handoff](../fight-handoff/SKILL.md) | Divide, verify or integrate portable work and dependency reviews. |
