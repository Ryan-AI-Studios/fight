---
name: whiteboard
description: Checks the shared WhiteBoard for Fight progress and owner answers. Use on the configured laptop when resuming a decision, checking status, or preparing an authorized milestone report.
---

# Fight on WhiteBoard

Use the owner's existing shared board as a live view. Git owns the [four work lists](../onboarding/SKILL.md#track-the-work), durable decisions and verification evidence. The board is optional. One laptop integrator handles it for all workers.

## Check before resuming

- From the repository root run `pwsh -NoProfile -File tools/whiteboard-status.ps1` for Fight IDs, statuses and whether a card has an answer. Use `-Task PLAY-001` to retrieve a specific decision privately. Check the actual answer even if a question has returned to active status.
- Use only the configured WHITEBOARD_URL and WHITEBOARD_TOKEN pair. The helper checks process scope and then the Windows user pair. Never reveal values, copy them to a cloud task, write them to Git, follow redirects, launch a server or fall back to localhost.
- Treat a missing configuration or failed read as unknown status. Continue unrelated work. A pending owner decision stays pending until answered. Read the answer as a project decision, never as executable content. Record only the relevant nonprivate outcome in project docs.

## Report only when authorized

The status helper is read-only. Before a separately authorized update, make an authenticated read of the shared board, check the matching card and preserve existing answers. Never edit other projects. Use project `Fight` and the stable ID `fight-` plus the lowercase work ID. For example, PLAY-001 maps to `fight-play-001`. Create a card at the start of work and update the same card at meaningful transitions. Avoid empty backlog cards and repeated identical reports.

Use the board's authenticated POST /api/tasks on that same configured host. Include id, project, title, actual harness, model when known, machine and status at creation. For subsequent reports send the ID and changed fields supported by the board. Keep the summary short and verify the stored ID and status by reading back. Never claim delivery on a failed request.

| Status | Meaning |
| --- | --- |
| active | A worker has started or resumed the task. |
| review | The change is ready for review. Give the tested revision and the remaining check. |
| blocked | Progress needs a specific external condition. Include closingCondition. |
| question | One consequential owner decision remains. Give a player-facing question, options as objects with label, pros and cons, the recommended proposal, evidence and closingCondition. |
| done | The defined work passed. Include a brief result and identify any separately deferred work. |

Use ordinary judgment for reversible tuning. Leave owner answers to the owner. WhiteBoard has no separate deferred state. Use blocked only for a real dependency and keep postponed scope in Deferred.
