#!/usr/bin/env bash
# Pick which tool + model each Friend uses. Writes models.yaml.
#
# Interactive (run once after install):
#   scripts/configure.sh
#
# Non-interactive (Ross uses this after asking you in chat):
#   scripts/configure.sh planners=claude:top rachel=claude:top builders=openai:standard
#   Names: groups planners (ross, phoebe, gunther), builders (joey, chandler, monica),
#          or any single friend (ross, phoebe, gunther, rachel, joey, chandler, monica).
#   Value: <tool>:<strength>  tool = claude | openai | gemini | copilot
#                             strength = top | standard
#   Later names win, so "builders=claude:standard monica=claude:top" works.
set -euo pipefail

SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CFG="$SKILL_DIR/models.yaml"
TOOLS="claude openai gemini copilot"
FRIENDS="ross phoebe gunther rachel joey chandler monica"

members() {
  case "$1" in
    planners) echo "ross phoebe gunther" ;;
    builders) echo "joey chandler monica" ;;
    ross|phoebe|gunther|rachel|joey|chandler|monica) echo "$1" ;;
    *) echo "Unknown name: $1 (use planners, builders, or a friend name)" >&2; exit 1 ;;
  esac
}

check() {
  local tool="${1%%:*}" tier="${1#*:}"
  [[ " $TOOLS " == *" $tool "* ]] || { echo "Unknown tool: $tool (use: $TOOLS)" >&2; exit 1; }
  [[ "$tier" == top || "$tier" == standard ]] || { echo "Unknown strength: $tier (use top or standard)" >&2; exit 1; }
}

set_friend() {  # friend tool tier
  sed -i.bak -E "s/^(  $1: +)\{[^}]*\}/\1{ provider: $2, tier: $3 }/" "$CFG" && rm -f "$CFG.bak"
}

current() { grep -E "^  $1:" "$CFG" | sed -E 's/.*provider: *([a-z]+), *tier: *([a-z]+).*/\1:\2/'; }

ask() {  # label default -> echoes tool:tier
  local label="$1" def="$2" tool tier
  echo >&2
  echo "== $label ==" >&2
  echo "Which tool? 1) Claude  2) Codex (OpenAI)  3) Gemini  4) GitHub Copilot   [now: ${def%%:*}]" >&2
  read -r -p "> " t
  case "$t" in
    1) tool=claude ;; 2) tool=openai ;; 3) tool=gemini ;; 4) tool=copilot ;;
    "") tool="${def%%:*}" ;;
    *) echo "Pick 1-4." >&2; exit 1 ;;
  esac
  echo "Which strength? 1) top (best, slower, costs more)  2) standard (fast, cheaper)   [now: ${def#*:}]" >&2
  read -r -p "> " s
  case "$s" in
    1) tier=top ;; 2) tier=standard ;; "") tier="${def#*:}" ;;
    *) echo "Pick 1-2." >&2; exit 1 ;;
  esac
  echo "$tool:$tier"
}

if [ $# -gt 0 ]; then
  for arg in "$@"; do
    name="${arg%%=*}"; val="${arg#*=}"
    check "$val"
    for f in $(members "$name"); do set_friend "$f" "${val%%:*}" "${val#*:}"; done
  done
else
  echo "Central Perk setup — pick tool + model strength per group. Enter = keep current."
  v=$(ask "Planners: Ross (boss) + Phoebe (requirements, edge cases) + Gunther (tech scout)" "$(current ross)")
  for f in ross phoebe gunther; do set_friend "$f" "${v%%:*}" "${v#*:}"; done
  v=$(ask "Designer: Rachel" "$(current rachel)")
  set_friend rachel "${v%%:*}" "${v#*:}"
  v=$(ask "Builders: Joey (code) + Chandler (test) + Monica (review, security)" "$(current joey)")
  for f in joey chandler monica; do set_friend "$f" "${v%%:*}" "${v#*:}"; done
  echo >&2
  read -r -p "Change one friend on their own (e.g. monica)? Name or Enter to finish: " one
  while [ -n "$one" ]; do
    members "$one" >/dev/null
    v=$(ask "$one" "$(current "$one")")
    set_friend "$one" "${v%%:*}" "${v#*:}"
    read -r -p "Another? Name or Enter to finish: " one
  done
fi

sed -i.bak -E 's/^configured: .*/configured: true/' "$CFG" && rm -f "$CFG.bak"

echo
echo "Saved to models.yaml:"
for f in $FRIENDS; do printf '  %-9s %s\n' "$f" "$(current "$f")"; done
for f in $FRIENDS; do
  v=$(current "$f"); p="${v%%:*}"; t="${v#*:}"
  m=$(awk -v p="$p" -v t="$t" '
    /^tiers:/ {in_t=1; next}
    /^[a-z]/ {in_t=0}
    in_t && $0 ~ "^  "p":" {in_p=1; next}
    in_t && /^  [a-z]/ {in_p=0}
    in_p && $1 == t":" {v=$2; gsub(/"/,"",v); print v; exit}
  ' "$CFG")
  [ -z "$m" ] && echo "Note: $f uses $p ($t) with no model name set, so $p's default model is used. Set it under tiers in models.yaml to pin one."
done
exit 0
