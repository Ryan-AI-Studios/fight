---
name: meshy
description: Delegate Fight asset creation, remeshing, texturing, rigging, animation and GLB export to local OpenCode using Helping Hands MCP and the Meshy desktop app. Use for planning or verifying a Meshy handoff as well.
---

# Meshy desktop assets

Use a dedicated laptop OpenCode session for Meshy work. A cloud worker can prepare a brief, review public references or test the game with placeholders. Keep desktop operation and private exports on the laptop. Use the desktop app through Helping Hands. The CLI and API require a separate request.

## Prepare the assignment

1. Read the [lessons](references/lessons.md) and check `git status --short --branch`. Check existing approved art and staged assets before requesting another generation.
2. Read [Fight asset rules](references/fight-assets.md) for source art, trial budgets and Godot checks. Read [generation and post-processing](references/best-practices.md) when choosing model settings. Treat recorded costs and model names as observations. Check the current app before acting.
3. Give OpenCode one concrete outcome, approved reference, silhouette requirements, file name, scale, pose, triangle and texture targets, authorized spend, staging directory and acceptance test. State which operations the owner has authorized. A setup check or design question needs no generation.
4. For the first environment exercise, use the [Stunt Rig spotlight brief](../../../docs/framework.md#first-environment-art-test). Treat [concept art](../../../art/concepts/) as read-only. Before attaching a file, confirm the specific reference is approved for that service and check the image and metadata for private details. Stage work under `.local/assets/<asset>/` unless another path is agreed.

## Check access before controlling the desktop

- Read the [desktop workflow](references/app-workflow.md). Check `opencode mcp list` for `hands` connected. In the assigned session verify `tools.hands.*` is available and observe the current Meshy window before interacting. A connected server alone cannot prove that the session has control.
- Allow task-scoped observation, activation, pointer and keyboard actions in Meshy and its file dialogs. Allow reading approved images, observation sidecars and the selected export, and writing to the agreed staging folder. Keep the tool-denying [architecture reviewer](../tooling/references/advice.md#architecture-fallback) in its own session.
- If access fails, identify the denied action and address that permission in the assigned session. Keep global permissions and confirmation prompts intact. On a frozen desk lease stop input, wait for the owner to go idle and retry once.
- Confirm only the authorized prompt and operation. Chat messages can also consume credits. Check the estimate and remaining allowance privately before sending or approving. Stop if costs exceed the brief. Never infer authorization for purchases, upgrades, publication, deletion or unrestricted project commands.

## Verify the result

- Use a clear single reference for an approved design. For rigged fighters request an A-pose or T-pose. Keep the silhouette readable at gameplay distance. Use a unique filename. Tell the desktop agent to avoid shell and Godot commands.
- Inspect the actual output from multiple angles. When needed, remesh before UVs, then texture, rig, animate and export. Check compatibility before remeshing split parts or changing quad topology. Rigging and animation are optional for static props.
- Match the exported GLB to the selected asset and request. Verify it opens, inspect actual mesh and material counts, scale and pivots, and record missing rigging or clips. A successful click or recent file timestamp cannot prove a match.
- Review in the [playable scene](../../../docs/framework.md) under game lighting. Keep collisions, hit detection, animation timing and the springboard rules in the simulation. Check a representative gameplay view and the F3 overlay. Mark untested camera distances or device counts.
- Return the staging path, source, settings, measured counts, checks and limitations. Keep raw prompts, user paths, account balances, screenshots and rights evidence in ignored local notes. Follow [release obligations](../../../docs/development.md#release-obligations) before publishing assets. Record reusable findings in the relevant reference, with private details removed.
