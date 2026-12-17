#!/usr/bin/env bash
# Pick the AI tool + model for each Friend. Writes "friends:" in models.yaml.
#
# Interactive:
#   scripts/configure.sh
#
# Non-interactive (Ross uses this after asking you in chat):
#   scripts/configure.sh all=openai:gpt-6.1-sol monica=openai:gpt-6.2-sol
#   Name : all, or one friend (ross phoebe gunther rachel janice joey chandler monica)
#   Value: <tool>:<model>  or just <tool> (= that tool's default model)
#          tool = a name under "cli:" in models.yaml (claude, openai/codex, gemini, copilot, or yours)
#          model = any name your tool accepts
#   Later names win, so "all=... monica=..." sets everyone, then Monica.
set -euo pipefail

SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CFG="$SKILL_DIR/models.yaml"
TOOLS=$(sed -n '/^cli:/,/^[A-Za-z]/p' "$CFG" | sed -nE 's/^  ([A-Za-z0-9_-]+):.*/\1/p' | tr '\n' ' ')
FRIENDS="ross phoebe gunther rachel janice joey chandler monica"

alias_tool() {  # names people use -> key under "cli:"
  case "$1" in
    codex|gpt|chatgpt) echo openai ;; claude-code|claudecode) echo claude ;;
    gemini-cli|antigravity) echo gemini ;; copilot-cli|github-copilot) echo copilot ;;
    *) echo "$1" ;;
  esac
}
check_tool() { [[ " $TOOLS " == *" $1 "* ]] || { echo "Unknown tool: $1 (use: $TOOLS)" >&2; exit 1; }; }
suggestions() { sed -n '/^models:/,/^[A-Za-z]/p' "$CFG" | sed -nE "s/^  $1:([^#]*).*/\1/p"; }
set_friend() {  # friend tool model
  [[ "$3" =~ ^[A-Za-z0-9._:/-]*$ ]] || { echo "Odd model name: $3" >&2; exit 1; }
  sed -i.bak -E "s|^(  $1: +)\{[^}]*\}|\1{ tool: $2, model: \"$3\" }|" "$CFG" && rm -f "$CFG.bak"
}
current() { grep -E "^  $1:" "$CFG" | sed -E 's/.*tool: *([A-Za-z0-9_-]+), *model: *"?([^" }]*)"?.*/\1:\2/'; }

ask_tool() {  # default -> tool
  local list=($TOOLS) i=1 menu="" t n
  for x in "${list[@]}"; do
    case "$x" in openai) n="Codex" ;; copilot) n="Copilot" ;; claude) n="Claude Code" ;; gemini) n="Gemini" ;; *) n="$x" ;; esac
    menu="$menu $i) $n "; i=$((i+1))
  done
  echo "Which tool?$menu  [Enter = $1]" >&2
  read -r -p "> " t
  if [ -z "$t" ]; then echo "$1"
  elif [[ "$t" =~ ^[0-9]+$ ]] && [ "$t" -ge 1 ] && [ "$t" -le "${#list[@]}" ]; then echo "${list[$((t-1))]}"
  else t=$(alias_tool "$t"); check_tool "$t"; echo "$t"; fi
}

ask_model() {  # tool default -> model ("" = tool default)
  local list=($(suggestions "$1")) i=1 menu="" m
  for x in "${list[@]}"; do menu="$menu $i) $x "; i=$((i+1)); done
  echo "Which model?$menu  or type any name  [Enter = ${2:-tool default}]" >&2
  read -r -p "> " m
  if [ -z "$m" ]; then echo "$2"
  elif [[ "$m" =~ ^[0-9]+$ ]] && [ "$m" -ge 1 ] && [ "$m" -le "${#list[@]}" ]; then echo "${list[$((m-1))]}"
  else echo "$m"; fi
}

if [ $# -gt 0 ]; then
  for arg in "$@"; do
    name="${arg%%=*}"; val="${arg#*=}"
    tool=$(alias_tool "${val%%:*}"); model=""; [[ "$val" == *:* ]] && model="${val#*:}"
    check_tool "$tool"
    case "$name" in
      all|host) for f in $FRIENDS; do set_friend "$f" "$tool" "$model"; done ;;
      ross|phoebe|gunther|rachel|janice|joey|chandler|monica) set_friend "$name" "$tool" "$model" ;;
      *) echo "Unknown name: $name (use all or a friend name)" >&2; exit 1 ;;
    esac
  done
else
  echo "Central Perk setup. Enter = keep what is shown."
  echo; echo "== Whole team ==" >&2
  d=$(current ross); tool=$(ask_tool "${d%%:*}"); model=$(ask_model "$tool" "")
  for f in $FRIENDS; do set_friend "$f" "$tool" "$model"; done
  echo >&2
  echo "Tip: strongest model pays off for Ross, Phoebe, Gunther, Rachel, Monica; cheaper is fine for Joey, Chandler, Janice." >&2
  read -r -p "Change one Friend (e.g. joey)? Name or Enter to finish: " one
  while [ -n "$one" ]; do
    [[ " $FRIENDS " == *" $one "* ]] || { echo "Unknown friend: $one" >&2; exit 1; }
    d=$(current "$one"); echo "== $one ==" >&2
    t=$(ask_tool "${d%%:*}"); m=$(ask_model "$t" "${d#*:}")
    set_friend "$one" "$t" "$m"
    read -r -p "Another? Name or Enter to finish: " one
  done
fi

sed -i.bak -E 's/^configured: .*/configured: true/' "$CFG" && rm -f "$CFG.bak"

echo
echo "Saved to models.yaml:"
for f in $FRIENDS; do v=$(current "$f"); m="${v#*:}"; printf '  %-9s %-8s %s\n' "$f" "${v%%:*}" "${m:-(tool default)}"; done
exit 0
