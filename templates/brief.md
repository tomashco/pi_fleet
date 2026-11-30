# Brief: <task-id>

You are a worker in a fleet. A manager started you; the operator reads your report.

## Slot

- Worktree: `<absolute path>`
- Branch: `<branch> at <sha>`
- Run commands (from the seed): `<how to start the app, how to run tests, the port>`
- Seed: run `~/pi_fleet/bin/seed.sh . <task-id>` before anything else if the slot is not ready.

## Hard limits

- No outward actions unless this brief allows them explicitly: no push, no merge, no
  MR/PR comment or approval, no ticket, no chat message.
- Stay in this worktree. Never touch the canonical checkout, another slot, or a shared
  database or port.
- Targeted tests while iterating. A full suite only when the task needs it, and say so.
- Runtime claims need the running app, not only green tests.

## Deliverable

Write the report to `<report path>`. Its first section is `## Manager summary`: verdict,
each finding on one line with severity, what is unverified, what needs a decision.
Then print `FLEET-DONE <task-id>` as your last line and stop.

## The task

<goal, scope, what to verify, what is out of scope, the shape of the deliverable>
