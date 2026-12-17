# Working across coding tools

**Goal.** The owner directs the game and plays each change. Codex handles the implementation, automated checks and explanation of what to try. Use cloud work for tasks that can finish from a clean checkout. Use the laptop for things that depend on its screen, controllers, private tools, credentials or build environment.

Use the repository's [fight-handoff skill](../.agents/skills/fight-handoff/SKILL.md) to prepare or review a task on either machine.

## Shared setup

Read the [tooling skill](../.agents/skills/tooling/SKILL.md) and run `node tools/inspect-tools.mjs` in each checkout. Report the actual revision and tools. A worker missing this command may have started from an older branch. Compare it with the assignment's revision before changing setup.

The public repository is [Ryan-AI-Studios/fight](https://github.com/Ryan-AI-Studios/fight). The laptop checkout is C:/dev/fight. Start from a named revision. Use one branch per change. The [playable scene](framework.md) and headless tests share a simulation. The editor lives outside version control.

Use Node 26 LTS on Windows or Linux x64 with curl and either tar.exe (Windows) or unzip (Linux). From the repository root, run `node tools/verify.mjs --setup`. It checks the design, verifies the official Godot 4.8 archive against the pinned hash, installs the editor under .local and runs the headless tests. Run `node tools/verify.mjs` to repeat without downloading. A clean worker needs setup again if the ignored folder is missing.

## Codex Cloud first

If the environment is already published, select it for a fresh task. Check the checkout revision and tool inventory first. In the CLI, `codex exec --cloud` can start a cloud task when supported. The optional `--env` argument takes an environment ID. Verify the actual execution location and tools in the result. Follow the setup steps below only when a reusable environment is needed.

1. In [Cloud environments](https://learn.chatgpt.com/docs/environments/cloud-environments), choose **Work in → Cloud → Select environment → Create environment**. Select Ryan-AI-Studios/fight. Name the environment **Fight**. Keep publishing the environment separate from sharing access with others.
2. Ask setup to use Linux x64, Node 26, curl and unzip. Use `node tools/verify.mjs --setup` as the installation command from the checkout root. Allow the official GitHub release download and redirect hosts during setup. No npm install, custom tokens, personal skills or local paths are needed.
3. Confirm the setup report shows the pinned Godot version, design checks and zero simulation failures. Review the environment settings and publish. Start a fresh task to confirm the editor is present. Use the rehearsal below. The GitHub workflow verifies the Linux commands independently of Codex Cloud.
4. Use a pull request for shared changes. A task cannot see unsaved desktop edits. Keep one owner per shared scene, project setting or binary asset. Review and test the integrated result before merging.

## Check the remote before delegating

Run `node tools/check-handoff.mjs main AGENTS.md tools game data docs .agents/skills` from the root. Substitute the intended origin branch and include every path the assignment needs. The check reads the remote branch tip and compares it with the local files, including untracked inputs. It publishes nothing. Exit 0 means the named inputs match, 1 means missing or different files, and 2 means the comparison could not run. If the tip is missing locally, fetch the branch and check again. Have the cloud worker report its actual revision before trusting results.

If the base differs, work on a matching subset or use a self-contained problem with no private data. Check which cloud connections are actually available. Use the lowest capable worker for each bounded assignment, review the result and rerun the combined tests locally. Keep billing and account settings unchanged. Report whether a cloud job actually completed.

## Other workers

- **OpenCode on the laptop.** In PowerShell run `Set-Location C:/dev/fight`, then `opencode`. Use `/fight-check` for a local verification report. The project uses [OpenCode's AGENTS.md support](https://opencode.ai/docs/instructions/) and a [custom command](https://opencode.ai/docs/commands/). Keep existing local model and permission choices. The project does not override providers or credentials.
- **Google Antigravity.** If the account offers [Remote Agents](https://antigravity.google/docs/remote-agents/) and [Gemini 4 Neon](https://blog.google/innovation-and-ai/models-and-research/gemini-models/introducing-gemini-4-neon/), use the project repository with a scoped connection and select Neon in the model picker. The [rules loader](https://antigravity.google/docs/rules/) accepts AGENTS.md. Use the shared setup in an x64 Linux checkout. If the environment cannot fetch the editor, start with the design checker.
- **Claude Code.** Use [Claude Code in the cloud](https://code.claude.com/docs/en/claude-code-on-the-web) and select [Fable](https://www.anthropic.com/claude/fable) if available. Prefer repository-specific access through its GitHub app. [CLAUDE.md](../CLAUDE.md) imports the [common instructions](../AGENTS.md). Set up the same Linux checks. Avoid transferring a personal GitHub CLI credential.
- **Privacy.** The repository, commit history and Actions logs are public. Public visibility does not give a service write access. Connect a service only when the owner chooses it. Keep private SDKs, account exports, paid service credentials, personal data and signing keys outside Git and public build output. The [rights notice](../LICENSE) applies to project materials.

## Who does what

| Work | Cloud task | Laptop acceptance |
| --- | --- | --- |
| Combat and bots | Inputs, state transitions, launch rules, bot decisions, match scoring, deterministic test cases | Compare move feel, buffering, readability and frame pacing on the target PC. |
| The Stunt Rig | Validate layout data, implement prop rules, timers, rewind and scoring fixtures | Test two humans reversing the board, camera limits, audio cues and eight-controller tracking. |
| Fighters and art | Data, move timing, animation events, scene wiring, import tests against approved GLBs | Meshy jobs, Blender cleanup, rigs, animation poses, exports, GPU and audio review. |
| Menus and saves | Navigation logic, remapping, serialization, migrations, offline and fake platform providers | Physical pads and keyboards, hot-plugging, overscan, readability at couch distance and a fresh Windows profile. |
| Networking | Replay hashes, simulated loss, late input, reconnect and host-migration scenarios | Real households, Steam sessions, controller combinations, latency, frame spikes and offline startup. |
| Shipping | Release checklist, notice inventory, changelog draft, build scripts without secrets | Restricted SDKs, authorized hardware, signing, storefront accounts, certification and publishing. |

## Parallel assignments

Start from the same verified commit and agree on inputs, units, output events and one concrete example. Each worker gets a branch and isolated checkout or worktree. The integrator records one row per independent task in Active, including its owner, files and acceptance check. Keep one writer per shared file.

| First playable work | Files owned | Can start when |
| --- | --- | --- |
| Springboard rules | Board simulation and its dedicated test file | Rider IDs, contact ticks, arrow direction and launch results are agreed. |
| Stage data | Stunt Rig layout data and loader tests | Both workers use the same stable board and ledge IDs. |
| Controller input | Input adapter and recorded two-player fixtures | Player slots and button events are agreed. Hardware checks run locally. |
| Presentation | Placeholder fighter and arena scenes | A small fixed example supplies both poses and a launch event. |
| Integration | Main scene, project settings, shared runner, work lists and handoff | Integrate each dependency in order. Rerun verification against the combined revision. |

Use separate files for new tests. Give the integrator the registration change for the shared runner. If two changes require the same scene or data contract, split the shared change out first or serialize them. An available agent can review another branch read-only while its author works. Never count a worker's clean result as a test of the combined revision.

The laptop integrator can use [WhiteBoard](../.agents/skills/whiteboard/SKILL.md) for status and genuine owner decisions. Keep credentials on the configured machine. The board does not schedule work or prevent edit conflicts.

## Where to start in the code

Read the [current handoff](../.agents/skills/onboarding/references/current-state.md) for the immediate task. The [test runner](../game/tests/run.gd) registers focused suites. Start with the [playable match tests](../game/tests/match_session.gd). Read the function and its callers before editing.

| Player question | Implementation | First check |
| --- | --- | --- |
| Did the shove beat the slam? | [springboard.gd](../game/simulation/springboard.gd) · `resolve` takes contacts on the current tick. The [matchup guide](fighters/README.md#springboard-reversal) gives input start frames. | `replay_board` in the [board suite](../game/tests/suites/springboard.gd) takes the contact tick. A frame 22 start contacts on 29. A frame 23 start ties the slam on 30. Check `test_rollback`. |
| Can a fighter on the deck hit a hanging rival? | [defense.gd](../game/simulation/defense.gd) · `can_hit_hanging` | [`test_defense`](../game/tests/suites/defense.gd) |
| Who wins a timed ranked game? | [match_rules.gd](../game/simulation/match_rules.gd) · `ranked_timeout` | [`test_match_rules`](../game/tests/suites/match_rules.gd) |
| Which inputs change in a takeover? | [replay.gd](../game/profile/replay.gd) · `takeover_inputs` | [`test_takeover`](../game/tests/suites/profiles.gd) covers input replacement. A playable replay viewer still needs integration. |

Keep this map short. Update affected entries when code moves. Update the relevant fighter or arena guide, player-facing control description and glossary alongside a changed rule. Preserve the distinction between a proposed playtest value, simulated behavior and something players can try in a build.

## Merge and source checks

For authorized integration, fetch and prune stale tracking refs. Inspect the diff, unresolved threads, actual review scope, head and base. Check that both matrix jobs and the aggregate passed for the current head. Squash using that expected head SHA. Stop on drift and review again. Verify the resulting commit on main and its CI before removing the feature branch.

Fast-forward the laptop main. Verify the merged PR, the unchanged source tip and tree equality with the squash commit. Where the base changed, compare the integrated diff explicitly. Preserve unrelated edits, branches and worktrees. Delete only the reviewed remote tip with a lease. Remove its matching local branch and tracking configuration when unused. Fetch with pruning and verify the final checkout. Never use a blanket forced branch deletion.

The [main ruleset](https://github.com/Ryan-AI-Studios/fight/rules/29760347) requires a PR, resolved review conversations and a passing up-to-date GitHub Actions `check`. Zero approvals are required. No bypass, deletion or force push on main. After an update verify the head SHA and rerun checks. Preserve the aggregate job name. The [workflow](../.github/workflows/verify.yml) runs the same verifier on Windows and Linux, including a reference match digest, a playable scene test and source guards. Keep the [local PR review](../.agents/skills/tooling/references/advice.md#pr-review) advisory.

When a module begins mixing independent responsibilities, extract one with a narrow interface and tests before extending it. Look for unrelated state, duplicate setup or a change that keeps touching several unrelated features. Do this even below 300 lines. For example, separate action selection, contact resolution and scoring. Preserve behavior with replay and focused checks. Avoid arbitrary numbered parts and compressed statements.

The [size check](../tools/check-size.mjs) scans GDScript and Node modules under game and tools. It warns at 300 lines and rejects unlisted files at 350. Three existing files have shrinking ceilings and none may exceed 450. Reduce the ceiling with each reduction and remove it below 300. Data belongs in versioned resources. Review the policy if it forces artificial splits.

## Test maintenance

The [verifier](../tools/verify.mjs) records phase durations and the slowest five Godot suites in each Actions job summary. Logs include every suite name, check count and elapsed time. Compare the same OS, setup mode and workload. Check Actions step durations for checkout, Node setup and runner waits separately. Keep the opt-in rollback benchmark outside routine CI.

Local runs keep the last 20 successful reports in ignored `.local/test-history.json`. A warning needs five comparable runs, an increase above 50% of their median and at least one extra second for a phase or 100 ms for a suite. Investigate repeated changes. Timing noise alone cannot fail a merge.

Before adding a test, identify the defect it catches. Register each suite once in [run.gd](../game/tests/run.gd) with a unique basename and top-level `static func run(` in the test root or suites directory. The runner checks missing, duplicate and empty suites. Keep distinct rollback depths, edge frames, slot symmetry, scene integration and both OS replay checks. Consolidate redundant setup and assertions covering identical inputs, state and outcomes. Prove a retained test still catches the failure.

Every tenth PR, milestone or recurring warning, compare five recent green runs per OS if available. Inspect the slowest suites, repeated scenarios, flaky retries, tool startup and downloads. Record findings, decisions and evidence in the handoff. This is part of normal reviews and adds no scheduled CI job. Superseded PR runs cancel automatically. Main verification still runs after each merge.

## Review and evidence

For substantial work, write a concrete expected result and a way to check it in the task. Use existing research and decisions before commissioning more. When a design depends on an outside claim, record the source and distinguish observation from inference. Keep experimental tuning clearly labeled.

At handoff, record the tested revision, relevant commands and results, what failed or remains untested, and the next useful check. Reuse evidence only when the revision, inputs and scope match. Keep any human approval or actual hardware observations separate.

For judgments such as whether eight players can see a warning, ask an independent reviewer when available. Give them the criteria and actual captures, including the viewport size and game state. Ask which criteria passed, failed, lacked evidence or remained unclear. Record what the reviewer saw. A screenshot cannot establish input latency. Verify that with the intended hardware.

## Release obligations

Keep this list visible in handoffs. Review it before export or publication. Update the [dependency register](dependencies.md) when obligations change and record evidence against the release candidate.

- Include the matching engine license and third-party notices from the [dependency inventory](dependencies.md#first-milestone). Check the packaged build.
- Verify commercial use, credits and provenance for every shipped asset. Retain evidence for AI-assisted work and check the [store disclosure and platform requirements](dependencies.md#exceptions-and-rights). Keep restricted material and credentials out of public files.
- Check the [project rights notice](../LICENSE) and third-party terms separately. Resolve outstanding permissions with the owner before shipping affected material.

## Assignment examples

**Independent combat review.** No checkout required. In an eight-slot match, player 3 starts a concert. The first three pulses hit everyone. In one prediction the finale hits all opponents. Correct that prediction four through seven ticks later when slot 7 escapes. Give the two target masks, the achievement result in each case and the difference if slot 7 is an ally who takes friendly fire. Check that only a confirmed finale can play the award line.

**Roster integration.** On a matching revision, test the puppet hit on the same tick as the glove, a broken platform on Shatter's arrival frame, and two simultaneous overlapping steps in both player orders. Limit changes to the relevant simulation and test pair per worker. Return any divergent tick and a minimal reproduction. Keep controller and camera review on the laptop.

**First cloud rehearsal.** “Read AGENTS.md and docs/development.md. Run node tools/verify.mjs. Report the revision, editor version and results. Explain why shove starts on frames 22 and 23 give different outcomes. Change no tracked files.”

**Independent work.** One branch can own the layout loader and validation. Another can own input playback with a fake controller source. A third can draft practice prompts and accessible warning text against the approved timing examples. Agree on a single data format first. One integrator owns the shared scene and project settings. Avoid two branches editing the same binary, scene or project settings. Rebase or update against integrated work and rerun checks before merging.

## Verification and return

Current, from the checkout root on either machine

```sh
node tools/verify.mjs
```

To check only the design on a worker without the editor, run the command below. It verifies document references and the baseline data. [Godot headless operation](https://docs.godotengine.org/en/stable/tutorials/editor/command_line_tutorial.html) is covered by the full verification command above.

```sh
node tools/check-design.mjs
```

Use a small test runner that exits nonzero on failure and prints the first divergent tick, seed and player slot. Feed the same recorded inputs to Windows and the cloud editor. Compare serialized gameplay state and event counts. Keep camera, audio and decorative animation out of the comparison. A headless run cannot establish visual quality, input delay or real controller support.

**Handoff to the owner.** Include the base commit, changes, tests run, known gaps and one short controller exercise. For example, “Start The Stunt Rig with Ruckus on the right. Press side + B at the board while Gus raises his fists. An early shove sends Gus left. A simultaneous shove leaves the arrow alone.” Give the laptop agent the job of fetching the reviewed branch and running the local checks. The owner can focus on how the match feels.
