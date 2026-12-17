#!/usr/bin/env bash
# Usage: setup_task.sh <task-id> [roles...]
# Creates work/<task-id>/ with a folder per character, each holding
# INSTRUCTIONS.md (from agents/), BRIEF.md and OUTPUT.md.
# Default roles: all seven core Friends (Rachel + Janice only matter for user-facing changes). Joey, Chandler and Monica are always added.
# Gunther (tech scout) only when named, e.g.: setup_task.sh PROJ-1 phoebe gunther
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "Usage: $0 <task-id> [roles...]" >&2
  exit 1
fi

TASK_ID="$1"; shift
SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK_ROOT="${WORK_ROOT:-$PWD/work}"
TASK_DIR="$WORK_ROOT/$TASK_ID"

if [ $# -gt 0 ]; then
  ROLES=("ross" "$@" "joey" "chandler" "monica")
else
  ROLES=(ross phoebe rachel janice joey chandler monica)
fi
# de-duplicate, keep order
# (no mapfile: macOS ships bash 3.2)
UNIQ=(); for r in "${ROLES[@]}"; do [[ " ${UNIQ[*]-} " == *" $r "* ]] || UNIQ+=("$r"); done
ROLES=("${UNIQ[@]}")

mkdir -p "$TASK_DIR/repos"
[ -f "$TASK_DIR/COSTS.md" ] || printf '# Cost per step — %s\n\n| Step | Friend | Tool | Model | Time | Tokens | Cost |\n|---|---|---|---|---|---|---|\n' "$TASK_ID" > "$TASK_DIR/COSTS.md"
[ -f "$TASK_DIR/STATUS.md" ] || printf '# STATUS — %s\n\nRead this first after a compact or a new session. Ross updates it after every step.\n\n- Now: setup\n- Next: Phoebe (criteria + edge cases)\n- Waiting on user: —\n- Fix round: 0 / 3\n\n## Friends\n' "$TASK_ID" > "$TASK_DIR/STATUS.md"
for f in TASK.md REPOS.md; do
  [ -f "$TASK_DIR/$f" ] || printf '# %s — %s\n\n' "${f%.md}" "$TASK_ID" > "$TASK_DIR/$f"
done

if [ ! -f "$TASK_DIR/SPEC.md" ]; then
  sed -e "s/{TASK_ID}/$TASK_ID/g" -e "s/{DATE}/$(date +%F)/g" \
    "$SKILL_DIR/templates/SPEC.md" > "$TASK_DIR/SPEC.md"
fi

for role in "${ROLES[@]}"; do
  src="$SKILL_DIR/agents/$role.md"
  if [ ! -f "$src" ]; then
    echo "Unknown role: $role (no $src)" >&2
    exit 1
  fi
  dir="$TASK_DIR/$role"
  mkdir -p "$dir"
  cp "$src" "$dir/INSTRUCTIONS.md"
  if [ "$role" = gunther ]; then
    mkdir -p "$dir/research"
    for f in QUESTIONS SCOPE OPTIONS; do
      [ -f "$dir/$f.md" ] || printf '# %s — %s\n\n' "$f" "$TASK_ID" > "$dir/$f.md"
    done
  fi
  if [ "$role" = janice ]; then
    [ -f "$dir/FLOW.md" ] || printf '# FLOW — %s\n\n## Who uses it\n\n## Flow now vs after\n\n## API / CLI usage\n\n## What breaks for who\n\n## Find it\n\n## Docs to change\n' "$TASK_ID" > "$dir/FLOW.md"
  fi
  [ -f "$dir/BRIEF.md" ]  || printf '# Brief for %s — %s\n\n_Ross fills this in._\n' "$role" "$TASK_ID" > "$dir/BRIEF.md"
  [ -f "$dir/OUTPUT.md" ] || printf '# %s output — %s\n\n## Open questions\n\n## Report\n- Did:\n- Why:\n- Why best:\n' "$role" "$TASK_ID" > "$dir/OUTPUT.md"
  echo "- [ ] $role" >> "$TASK_DIR/STATUS.md"
done

echo "Workspace ready: $TASK_DIR (${ROLES[*]})"
