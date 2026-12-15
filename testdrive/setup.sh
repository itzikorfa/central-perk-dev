#!/usr/bin/env bash
# Makes a fresh copy of the sample repo as a git repo, ready for a test drive.
# Usage: ./setup.sh [target-dir]   (default: ./drive-<date-time>)
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="${1:-$HERE/drive-$(date +%Y%m%d-%H%M%S)}"

mkdir -p "$TARGET"
cp -r "$HERE/sample-repo" "$TARGET/demo-shop"
cp "$HERE/TICKET-DEMO-1.md" "$TARGET/"
cd "$TARGET/demo-shop"
git init -q -b main
git add .
git -c user.name="Test Drive" -c user.email="testdrive@example.com" commit -q -m "Initial demo shop"
python3 -m unittest discover -s tests -t . 2>&1 | tail -1

echo "Ready: $TARGET"
echo "Next: install the skill (see README.md), cd $TARGET, and paste the prompt from README.md."
