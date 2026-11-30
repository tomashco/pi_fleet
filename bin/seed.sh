#!/usr/bin/env bash
# Seed a fleet slot: prepare a fresh worktree so a worker can run its project's
# app and tests without touching the canonical checkout or another slot.
#
#   seed.sh <worktree> [task-id]
#
# A repository opts in by committing <worktree>/.pi-fleet/seed.sh. That script
# owns everything project-specific: databases, ports, generated config, browser
# profile. Without it, seeding is a no-op and the slot is the bare worktree.
#
# Contract for .pi-fleet/seed.sh:
#   - idempotent: a resumed slot may be seeded again
#   - exit 0 only when the slot is ready to work in
#   - print the slot's run commands (port, how to start the app, how to test)
#     so the worker can be briefed with them
#   - FLEET_TASK and FLEET_WORKTREE are set in its environment
set -euo pipefail

WT=${1:?usage: seed.sh <worktree> [task-id]}
TASK=${2:-}
[ -d "$WT" ] || { echo "seed.sh: no such worktree: $WT" >&2; exit 2; }
WT=$(cd "$WT" && pwd)

SEED="$WT/.pi-fleet/seed.sh"
if [ ! -f "$SEED" ]; then
  echo "seed.sh: no .pi-fleet/seed.sh in $WT; nothing to seed."
  exit 0
fi

echo "seed.sh: seeding $WT${TASK:+ for task $TASK}"
FLEET_TASK="$TASK" FLEET_WORKTREE="$WT" bash "$SEED"
echo "seed.sh: ready"
