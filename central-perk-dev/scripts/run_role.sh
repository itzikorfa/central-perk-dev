#!/usr/bin/env bash
# Usage: run_role.sh <task-id> <friend>
# Runs one Friend through the CLI set in models.yaml.
# Use only when your agent cannot spawn subagents with model choice itself.
# DRY_RUN=1 prints the command without running it.
set -euo pipefail

if [ $# -ne 2 ]; then
  echo "Usage: $0 <task-id> <friend>" >&2
  exit 1
fi

TASK_ID="$1"; FRIEND="$2"
SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK_ROOT="${WORK_ROOT:-$PWD/work}"
TASK_DIR="$WORK_ROOT/$TASK_ID"
CFG="$SKILL_DIR/models.yaml"

[ -d "$TASK_DIR/$FRIEND" ] || { echo "No folder $TASK_DIR/$FRIEND. Run setup_task.sh first." >&2; exit 1; }

# Tiny YAML reader for this file's simple layout (no external deps).
friend_line=$(grep -E "^  $FRIEND:" "$CFG" || true)
[ -n "$friend_line" ] || { echo "No entry for $FRIEND in models.yaml" >&2; exit 1; }
provider=$(sed -E 's/.*provider: *([a-z]+).*/\1/' <<<"$friend_line")
tier=$(sed -E 's/.*tier: *([a-z]+).*/\1/' <<<"$friend_line")

model=$(awk -v p="$provider" -v t="$tier" '
  /^tiers:/ {in_t=1; next}
  /^[a-z]/ && !/^tiers:/ {in_t=0}
  in_t && $0 ~ "^  "p":" {in_p=1; next}
  in_t && /^  [a-z]/ {in_p=0}
  in_p && $1 == t":" {v=$2; gsub(/"/,"",v); print v; exit}
' "$CFG")

cmd=$(grep -E "^  $provider:" <(sed -n '/^cli:/,/^[a-z]/p' "$CFG") | sed -E "s/^  $provider: *//")
[ -n "$cmd" ] || { echo "No CLI for provider $provider in models.yaml" >&2; exit 1; }

if [ -n "$model" ]; then
  cmd="${cmd//\{model\}/$model}"
else
  cmd=$(sed -E 's/ *--model \{model\}//' <<<"$cmd")   # use CLI default model
fi

prompt="You are $FRIEND on the Central Perk dev team.
Follow these instructions:
$(cat "$TASK_DIR/$FRIEND/INSTRUCTIONS.md")

Your brief:
$(cat "$TASK_DIR/$FRIEND/BRIEF.md")

Task folder: $TASK_DIR (read TASK.md, REPOS.md, and other Friends' OUTPUT.md files there).
Friends lines: $SKILL_DIR/phrases.md
Write your results to $TASK_DIR/$FRIEND/OUTPUT.md."

echo "Running $FRIEND via: $cmd" >&2
if [ "${DRY_RUN:-0}" = "1" ]; then
  echo "(dry run — nothing started)" >&2
  exit 0
fi
cd "$TASK_DIR"
# shellcheck disable=SC2086
$cmd "$prompt"
