#!/usr/bin/env bash
# skills/ at the repository root is the released state: it may change only in a release commit, the one
# that also rewrites CHANGELOG.md. This fails when a commit touched skills/ on its own.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT" || exit 1
if [ ! -d skills ] || [ -z "$(git ls-files skills | head -1)" ]; then
  echo "check-release-state: OK (nothing released yet, no skills/)"; exit 0
fi
last_skills="$(git log -1 --format=%H -- skills 2>/dev/null)"
last_changelog="$(git log -1 --format=%H -- CHANGELOG.md 2>/dev/null)"
if [ -n "$last_skills" ] && [ "$last_skills" = "$last_changelog" ]; then
  echo "check-release-state: OK (skills/ last changed in the release commit ${last_skills%????????????????????????????????})"
  exit 0
fi
echo "check-release-state: skills/ was changed outside a release commit."
echo "  Edit src/skills, handbook, templates, checklists or tools; scripts/release.sh rebuilds skills/."
exit 1
