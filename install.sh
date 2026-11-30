#!/usr/bin/env bash
# Install the pi_fleet agent configuration into a pi agent directory.
#
#   install.sh [--agent-dir DIR]
#
# Copies the bundled definitions, then makes the two edits that cannot be plain
# copies: a marked block in the global AGENTS.md, and the pstack coexistence line
# in pstack-models.md. Both are idempotent, so re-running after an update is safe.
#
# The data home (briefs/, reports/, tests/) is created here if missing. This
# repository is designed to live at ~/pi_fleet, which is the path the definitions
# refer to; a clone elsewhere still installs, and prints the path mismatch.
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
AGENT_DIR=${PI_CODING_AGENT_DIR:-$HOME/.pi/agent}
DATA_HOME=$HOME/pi_fleet

while [ $# -gt 0 ]; do
  case "$1" in
    --agent-dir) AGENT_DIR=${2:?--agent-dir needs a path}; shift 2 ;;
    -h|--help) sed -n '2,12p' "$0"; exit 0 ;;
    *) echo "install.sh: unknown argument: $1" >&2; exit 2 ;;
  esac
done

[ -d "$AGENT_DIR" ] || { echo "install.sh: no pi agent directory at $AGENT_DIR" >&2; exit 1; }

mkdir -p "$AGENT_DIR"/{skills,agents,coordinators/managers,coordinators/leads}

cp -R "$ROOT/agent/skills/fleet-manager" "$AGENT_DIR/skills/"
cp "$ROOT/agent/agents/fleet-worker.md" "$AGENT_DIR/agents/"
cp "$ROOT/agent/coordinators/managers/manager.md" "$AGENT_DIR/coordinators/managers/"
cp "$ROOT/agent/coordinators/leads/managed-lead.md" "$AGENT_DIR/coordinators/leads/"

# Global instructions: one marked block, appended once.
AGENTS_MD="$AGENT_DIR/AGENTS.md"
if ! grep -q '^# >>> pi_fleet >>>$' "$AGENTS_MD" 2>/dev/null; then
  mkdir -p "$(dirname "$AGENTS_MD")"
  {
    printf '\n# >>> pi_fleet >>>\n'
    cat "$ROOT/agent/AGENTS.md"
    printf '# <<< pi_fleet <<<\n'
  } >>"$AGENTS_MD"
fi

# pi-herdsman and the pstack extension both claim list_agents and stop_agent, and
# pi refuses to load the second extension that claims a name. The line leaves
# delegation to herdsman; pstack keeps its skills, mandate and models.
SHEET="$AGENT_DIR/pstack-models.md"
if ! grep -qx 'pi agent tools: off' "$SHEET" 2>/dev/null; then
  mkdir -p "$(dirname "$SHEET")"
  {
    printf '\n# Delegation runs through pi-herdsman; see %s.\n' "$ROOT/README.md"
    printf 'pi agent tools: off\n'
  } >>"$SHEET"
fi

mkdir -p "$DATA_HOME"/{briefs,reports,tests}
if [ "$ROOT" != "$DATA_HOME" ]; then
  echo "install.sh: this clone is at $ROOT but the definitions refer to $DATA_HOME." >&2
  echo "install.sh: clone to ~/pi_fleet, or update the paths in the definitions." >&2
fi

cat <<EOF
Installed into $AGENT_DIR:
  skills/fleet-manager
  agents/fleet-worker.md
  coordinators/managers/manager.md
  coordinators/leads/managed-lead.md
  AGENTS.md (pi_fleet block)
  pstack-models.md (pi agent tools: off)

Data home: $DATA_HOME

Next:
  1. pi install npm:pi-herdsman
  2. herdr integration install pi
  3. herdr   (in a repository)
     pi      (in the herdr pane)
  4. /manager for branch-based work, or ask for fleet-worker for bounded tasks.
EOF
