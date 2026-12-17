---
name: fight-handoff
description: Prepares, verifies and reviews portable tasks for The Greatest Showdown. Use when dividing work between Codex Cloud and the owner's laptop, returning a cloud change or evaluating a proposed dependency.
---

# Cloud and laptop handoff

Run from the repository root. Read AGENTS.md and docs/development.md. For dependency changes, also read docs/dependencies.md.

## Before assigning work

- Check the current branch, revision and working tree. If there is no baseline commit or remote, describe the work as local preparation. A cloud task needs access to the relevant files.
- Check the selected origin branch and all required inputs with `node tools/check-handoff.mjs main AGENTS.md tools game data docs .agents/skills`. Substitute the actual branch and narrow paths for a smaller job. A mismatch means the worker would be missing changes. A match still needs confirmation of the worker's checkout SHA. See [remote checks](../../../docs/development.md#check-the-remote-before-delegating).
- Check available task tools and CLI help before dispatch. An interactive remote session may be unavailable from a noninteractive terminal. If no remote is usable, run local checks, split off independent work locally and report the limitation. A queue entry alone cannot establish that a task ran.
- State one player-visible outcome, files in scope, inputs, expected result and an acceptance check. Include the base revision when available.
- Send portable logic, test data, docs and automation to a cloud checkout. Keep workstation-only skills, credentials, paid generation, controllers, signing and restricted SDKs local. Never require the laptop's absolute paths in shared code.
- For [Meshy assets](../meshy/SKILL.md), send a public-safe brief to the laptop integrator. Specify the reference, asset name, visual goal, authorized operations and spend, staging destination and test. Assign one OpenCode session to the desktop. Return the asset identifier, measured counts, Godot checks and limitations. Keep account details, observation sidecars and unpublished files on the laptop.
- Split overlapping scene or binary changes into ordered steps with a single integrator. Independent tests can run alongside design work using a shared fixture.
- Prefer maintained free and open-source dependencies with commercial redistribution rights. Record exact license, version, platform coverage, a compatibility test and any paid or restricted exception.

## Verify the checkout

Compare the worker's `git rev-parse HEAD` with the requested SHA before running project checks. Seeing the branch via `git ls-remote` only proves remote visibility. A passing test on another commit belongs to that commit alone. A read-only worker can review source or run design checks on files it already has. Check the [tooling recovery notes](../tooling/SKILL.md#cloud-failures) before retrying a missing revision, blocked write or setup failure.

Use Node 26. Run `node tools/verify.mjs --setup` on a fresh Linux or Windows x64 checkout with the official archives accessible, then `node tools/verify.mjs` for repeat runs. For design-only tasks `node tools/check-design.mjs` does not need the editor. See docs/development.md for Codex Cloud, Antigravity, Claude Code and local OpenCode. Use the same tests across workers. GitHub Actions verifies Windows and Linux independently and requires both results.

For a springboard change, compare the contacts immediately before, on and after the slam. Confirm that a tied contact preserves the current arrow and awards no reversal. A successful reversal that launches Gus out credits Ruckus.

## Return the task

Check [timing and coverage](../../../docs/development.md#test-maintenance) when changing tests. Report expensive additions and which distinct mistakes they catch. For an authorized squash merge, verify the PR head, compare the resulting tree, confirm main CI, and prune only the integrated branch. Squashing changes ancestry, so ordinary merged-branch lists may omit it. Preserve unrelated worktrees and edits.

The integrator checks [merge and source rules](../../../docs/development.md#merge-and-source-checks), Windows and Linux results, the replay digest and the exact PR head. Report the actual reviewer, [PR review](../tooling/references/advice.md#pr-review) scope and any gaps. Zero human approvals are required. Keep local advice, SDKs and subscription sessions off runners.

Separate the cloud task's results from GitHub Actions, even if both use Linux. Report the revision each tested. Include any repeatable failure and the corresponding skill update. If the assigned worker cannot edit skills, send the correction to the integrator to apply during the handoff.

Report the revision, files changed, checks and their outcomes. Call out anything unverified and give one short exercise in plain language for the owner to play on the laptop. Keep branch publication, account connections and paid actions within the owner's authorization.
