#!/usr/bin/env bash
# Usage: simplicity.sh <repo-dir> [base-branch]
# Facts for Monica's simplicity check. 0 model tokens.
# Prints lines added/removed per file, new files, changed dependency files, and
# (if installed) complexity before vs after from lizard.
set -euo pipefail

[ $# -ge 1 ] || { echo "Usage: $0 <repo-dir> [base-branch]" >&2; exit 1; }
cd "$1"
BASE="${2:-}"
if [ -z "$BASE" ]; then
  for b in main master develop; do git rev-parse -q --verify "$b" >/dev/null && { BASE=$b; break; }; done
fi
[ -n "$BASE" ] || { echo "No base branch found. Pass one: $0 <repo> <base>" >&2; exit 1; }
FROM=$(git merge-base "$BASE" HEAD)

echo "# Simplicity facts — $(git rev-parse --abbrev-ref HEAD) vs $BASE"
echo
echo "## Lines per file (added / removed / net)"
git diff --numstat "$FROM" | awk '
  $1 != "-" { a+=$1; d+=$2; printf "%+6d  %5d / %-5d %s\n", $1-$2, $1, $2, $3 }
  END { printf "%+6d  %5d / %-5d TOTAL\n", a-d, a, d }'
echo
echo "## New files"
git diff --name-only --diff-filter=A "$FROM" | sed 's/^/- /' | grep . || echo "- none"
echo
echo "## Dependency files changed (new package? needs a reason)"
git diff --name-only "$FROM" | grep -E '(^|/)(package\.json|requirements[^/]*\.txt|pyproject\.toml|Pipfile|go\.mod|Cargo\.toml|Gemfile|pom\.xml|build\.gradle(\.kts)?|[^/]+\.csproj|composer\.json)$' | sed 's/^/- /' || echo "- none"

if command -v lizard >/dev/null 2>&1; then
  echo
  echo "## Complexity of changed functions (lizard: CCN = branches, NLOC = lines)"
  files=$(git diff --name-only --diff-filter=AM "$FROM" | grep -E '\.(py|js|jsx|ts|tsx|go|java|cs|rb|php|c|cc|cpp|h|swift|kt|rs|scala)$' || true)
  if [ -n "$files" ]; then
    # shellcheck disable=SC2086
    lizard -w -C 10 -L 60 -a 5 $files || true   # -w: print only functions over the limits
    echo "(no lines above = no function over CCN 10, 60 lines or 5 params)"
  else
    echo "no code files changed"
  fi
else
  echo
  echo "(lizard not installed: no complexity numbers. Optional: pip install lizard)"
fi
