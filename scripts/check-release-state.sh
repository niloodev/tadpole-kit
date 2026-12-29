#!/usr/bin/env bash
# skills/ at the repository root is the released state: it may change only in a release commit, the one
# that also bumps the version and writes the changelog. This fails when another commit touched skills/.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT" || exit 1
if [ ! -d skills ] || [ -z "$(git ls-files skills | head -1)" ]; then
  echo "check-release-state: OK (nothing released yet, no skills/)"; exit 0
fi
last="$(git log -1 --format=%H -- skills 2>/dev/null)"
files="$(git show --name-only --format= "$last" 2>/dev/null)"
if printf '%s\n' "$files" | grep -qx '.claude-plugin/plugin.json' && printf '%s\n' "$files" | grep -qx 'CHANGELOG.md'; then
  echo "check-release-state: OK (skills/ last changed in the release commit $(git rev-parse --short "$last"))"
  exit 0
fi
echo "check-release-state: commit $(git rev-parse --short "$last") changed skills/ without being a release"
echo "  (a release commit also changes .claude-plugin/plugin.json and CHANGELOG.md)."
echo "  Edit src/skills, handbook, templates, checklists or tools; scripts/release.sh rebuilds skills/."
exit 1
