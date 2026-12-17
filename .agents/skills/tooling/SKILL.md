---
name: tooling
description: Checks available tools, hosted services and hardware for The Greatest Showdown before setup, simulation tests, cloud work, asset work or project tool changes. Use in this fight checkout on either a worker or the laptop.
---

# Select tools for this checkout

Run `node tools/inspect-tools.mjs` from the repository root on the machine doing the work. Use `--json` for automation. The command reports the Git revision, dirty state, OS, Node version, pinned editor presence and commands on PATH. It makes no service requests. If Node is missing, inspect the host with PowerShell `Get-Command` or shell `command -v` first.

Before setup, verify write access in the actual target. On Linux, check `test -w .` and `test -w "$(git rev-parse --git-dir)"` separately. A successful check is preliminary. Respect the worker's policy and any actual write denial. On a read-only worker, review via GitHub at the exact revision and report the files checked. This worked for the skills and work lists even when that worker could not update its checkout.

Check the actual execution location from the task client. Linux alone cannot identify a cloud worker. For a required command, verify its version and perform the smallest useful test. A PATH entry may be a launcher or stub. Verify repository access, authentication and write permission separately when needed. Never include personal paths, account details, credentials, environment dumps or private SDK contents in reports.

## Route by capability

Use the [architecture fallback](references/advice.md#architecture-fallback) to replace unavailable Fable or Neon with OpenCode DeepSeek V4.1 Flash 1214. Keep [PR review](references/advice.md#pr-review) separate. For mock review files use the [targeted cleanup command](references/advice.md#cleanup-after-routing-tests).

For [Meshy](../meshy/SKILL.md), use local OpenCode with Helping Hands MCP. The architecture review folder has an intentionally restrictive configuration. Start a dedicated desktop session from the project checkout. Verify `opencode mcp list` reports `hands` connected and that the assigned session can observe the app. If a specific operation is denied, check that session's permissions before troubleshooting the connection. Preserve the review policy. Use the desktop app for generation. See the [first environment exercise](../../../docs/framework.md#first-environment-art-test) for an example brief.

For shared status use the [WhiteBoard skill](../whiteboard/SKILL.md) on the configured laptop only. A successful read proves connectivity. Confirm writes separately when authorized. Keep board credentials out of agent assignments and CI.

| Where | What to use | What to verify |
| --- | --- | --- |
| Any checkout | Git, Node 26 and the built-in design checker | Confirm the requested branch and revision, read AGENTS.md and run `node tools/check-design.mjs`. No npm dependencies. |
| Linux x64 worker or Windows x64 laptop | Godot 4.8 standard under .local, curl, Linux unzip or Windows tar.exe | Run `node tools/verify.mjs --setup` if the editor is missing. It checks the download hash. Repeat with `node tools/verify.mjs` and check exit status. A system Godot installation alone does not satisfy this script. |
| Codex Cloud | Independent code, simulation, tests, documentation and data checks | Use [fight-handoff](../fight-handoff/SKILL.md) to verify inputs. Report the actual checkout, tool probe and results. A saved environment and a default task can differ. |
| GitHub | Repository history, branches, pull requests and Actions | Use the connected GitHub tools or an authorized Git/gh session. The verify workflow runs on main pushes, pull requests or manual dispatch. Check the run and SHA. |
| Other hosted workers | Antigravity with Gemini or Claude Code where explicitly connected | Prefer Codex Cloud. Check the actual connection and supported models. A locally installed client says nothing about remote availability. |
| Laptop | OpenCode, Codex, GitHub CLI, Python, Blender via blender-launcher, FFmpeg, local art tools | Probe each command first. Read the relevant workstation instructions under the sibling webdesign checkout when using those tools. Keep OpenCode settings intact. |
| Laptop and real hardware | Controller hot-plugging, display latency, audio, performance, restricted SDKs, signing and storefront work | A headless pass cannot verify these. Keep private tools and accounts local. |
| Hosted asset services | Meshy and Tripo may have laptop clients | A paid subscription can still consume credits. Avoid paid or credit-consuming jobs without separate authorization. Prefer existing assets and free tools. |

## Native compilers

When comparing native toolchains, check the actual host. On the laptop `rustc --version` and `cargo --version` worked. MSVC can be installed even when `cl` is missing from PATH. Use Visual Studio Installer's `vswhere.exe -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property displayName` to check components. Installation alone establishes neither engine compatibility nor a speed advantage. Follow the [profiling decision](../../../docs/adr/0006-profile-before-native-code.md) before adding native dependencies.

## Cloud checks

Read `docs/development.md` for the shared environment and checkout flow. On a Codex CLI with `--cloud` in `codex exec --help`, a bounded read-only inventory can use the following command.

```sh
codex exec --cloud -m gpt-6-luna "In the fight checkout, report git rev-parse HEAD and run node tools/inspect-tools.mjs. Make no changes. If the script is missing, report that."
```

Use the least costly capable available model within the owner's authorization. For a particular saved environment use `--env` with the actual environment ID. Never guess it from a display name. Check the returned workspace and revision before claiming that a named environment was tested. Do not start a nested cloud job from a worker assigned to run the checks.

A cloud task can start on the default branch. Ask it to fetch the agreed branch when permitted and verify the supplied SHA before testing. If remote access is restricted to checkout only, use available files or return the missing input. Keep local edits intact. Do not transfer login tokens.

## Cloud failures

| Symptom | Check and response |
| --- | --- |
| The CLI says `cloud` is an unrecognized subcommand. | Inspect `codex exec --help` for the **flag** `--cloud`. CLI 0.178.0 accepted `codex exec --cloud`. The absence of a subcommand does not establish that cloud execution is unavailable. |
| Thread startup fails with a generic RPC error when using `--env`. | Check the saved ID. Passing the display name Fight failed here. Omitting `--env` started a default cloud task. Use that only when any suitable worker is acceptable, and report that the named environment remains unverified. |
| CLI rejects local options with `--cloud`. | Omit local provider, profile, sandbox and worktree flags. In particular, `--sandbox workspace-write` cannot grant cloud write access. Use the cloud task's own allowed access. |
| Git can read origin but cannot write FETCH_HEAD, or setup cannot create .local. | Check HEAD, branch visibility and actual workspace permissions separately. A read-only checkout cannot fetch into its own Git metadata or install Godot there. Stop repeating that operation. Use an authorized writable worker for changes. In a read-only session review the exact branch through GitHub if available, or run checks only on the revision already present. Use the branch-specific Actions run for independent Linux verification. |
| The onboarding skill or tool probe is missing. | Compare HEAD to the assigned SHA first. A new task here checked out an older main with Node 24 and no project Godot even after a saved environment was published. Select the intended branch before evaluating tooling. Verify environment identity separately. |

## Keep the inventory useful

When a verified setup step, recurring failure or tool changes, update this skill and the relevant setup guide in the same change. Update the probe and its checks if a command or editor path changes. Record new dependencies and license reviews in `docs/dependencies.md`. Keep temporary results in the task report or the work lists. Recheck capabilities after changing machines.
