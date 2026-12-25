# pi_fleet

Manager and worker roles for [pi](https://github.com/earendil-works/pi), built on
[pi-herdsman](https://github.com/boadij/pi-herdsman) and [herdr](https://herdr.dev).

Same shape as the fleet in `~/fleet`, which this repository does not touch: a manager holds the
plan and the human relationship, workers do one task each in an isolated slot, and files carry
the record. Herdsman supplies what the older setup hand-rolled, so there is no task registry, no
watcher script and no second source of truth.

## Requirements

- [pi](https://github.com/earendil-works/pi) with a model logged in (`/login`).
- [herdr](https://herdr.dev) 0.9 or newer, running.
- Node.js 22.19 or newer.

## Install

```sh
git clone https://github.com/tomashco/pi_fleet.git ~/pi_fleet
~/pi_fleet/install.sh
pi install npm:pi-herdsman
herdr integration install pi
```

Then start herdr in a repository and pi in its pane:

```sh
herdr
pi
```

`install.sh` copies the definitions into `~/.pi/agent` (or `$PI_CODING_AGENT_DIR`), appends one
marked block to the global `AGENTS.md`, and appends `pi agent tools: off` to `pstack-models.md`.
It is idempotent. The clone is expected at `~/pi_fleet`, which is the path the definitions use;
`install.sh --agent-dir DIR` installs elsewhere, and warns when the clone path differs.

## Roles

| Role | What it is | Configured in |
|---|---|---|
| Manager | the session the human talks to; owns scope, priorities, acceptance | `agent/coordinators/managers/manager.md` |
| Worker | one bounded assignment in one slot | `agent/agents/fleet-worker.md` |
| Slot lead | a worker that runs in its own git worktree and may use agents | `agent/coordinators/leads/managed-lead.md` |
| Manager doctrine | delegation, capacity, outward actions, brief and report contract | `agent/skills/fleet-manager/SKILL.md` |

The Manager and slot-lead files are overlays: they keep herdsman's bundled doctrine and append
the fleet's. The manager overlay adds `read`, `bash`, `edit` and `write`, because the bundled
Manager profile is codemode-only and could not write a brief.

## Repository layout

```text
pi_fleet/
├── install.sh                    copies the configuration into the pi agent directory
├── agent/                        the installed configuration, laid out as it lands
│   ├── AGENTS.md                 global pointer to the fleet, appended as a marked block
│   ├── skills/fleet-manager/      doctrine and the OpenSpec workflow guide
│   ├── agents/fleet-worker.md
│   └── coordinators/{managers,leads}/
├── bin/seed.sh                   runs <worktree>/.pi-fleet/seed.sh when a repo provides one
└── templates/                    brief and report skeletons
```

On this machine the same directory is the data home: `briefs/`, `reports/` and `tests/` are
gitignored, created by `install.sh`, and hold what the workers write.

## How work flows

1. You ask the Manager. It writes `briefs/<task-id>.md` and delegates, either to a `fleet-worker`
   agent in this checkout or, in Manager mode, to a slot lead in a new worktree.
2. The worker reads the brief, seeds its slot, does the task, writes `reports/<task-id>.md`, and
   ends with `FLEET-DONE <task-id>` or `FLEET-BLOCKED <task-id>`.
3. Herdsman returns the result to its owner. There is no polling and no completion script.
4. The Manager reads the report's `## Manager summary` and reports to you: verdict, findings,
   what is unverified, what needs a decision.

## Requirements with OpenSpec

When a change alters behavior and the requirements are worth approving before code exists,
use the OpenSpec workflow described in
[`agent/skills/fleet-manager/openspec-workflow.md`](agent/skills/fleet-manager/openspec-workflow.md).
It starts from a GitHub Item issue, explores without code edits, agrees architecture with the
operator, creates an OpenSpec change (proposal, delta specs, tasks, optional design), gets the
operator's approval before implementation, ships code and spec in one reviewed PR, and archives
the spec in a small PR immediately after merge. Main's specs lag the implementation until that
archive PR merges.

GitHub Issues stay the authority for OKR, KR and Item planning and status; OpenSpec tracks
behavioral requirements. There is no two-way sync, no bulk migration of historical docs, and no
generated skill folders. Validation is `openspec validate --all --strict`, alongside each
target repository's own tests.

Small fixes, behavior-preserving refactors and chores stay on the normal brief-and-PR flow.

## Seeding a slot

A slot is a worktree plus whatever it needs to run on its own. A repository opts in by
committing `.pi-fleet/seed.sh`. That script owns databases, ports, generated config and browser
profiles; it must be idempotent, exit 0 only when the slot is ready, and print the slot's run
commands so the brief can carry them. Without the script, the slot is the bare worktree and the
brief says so rather than inventing commands.

## Coexistence with pstack

Herdsman and the pstack extension both register `list_agents` and `stop_agent`, and pi refuses to
load the second extension that claims a name. `pstack-models.md` therefore carries
`pi agent tools: off`: pstack keeps its skills, mandate and models, and herdsman owns delegation.
The cost is that pstack skills which fan out through the `agent` tool (swarm, arena, interrogate)
dispatch through herdsman's `delegate_agent` instead.

## Verification

- `herdr integration status pi` reports the integration version.
- `/herdsman-version` reports the plugin version.
- `/herdsman-definitions` shows the effective definitions and their sources, so broken frontmatter
  surfaces there rather than at delegation time.
- `pi -p "list your tools"` outside herdr shows whether herdsman loaded, or which extension
  conflicts with it.
