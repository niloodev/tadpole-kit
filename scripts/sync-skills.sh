#!/usr/bin/env bash
# Fills skills/<name>/kit/ with a copy of handbook/, templates/ and checklists/, plus LICENSE.
# The root folders are the source; the copies are never edited by hand.
#   scripts/sync-skills.sh           write the copies
#   scripts/sync-skills.sh --check   exit 1 if a copy differs from the source (writes nothing)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
PARTS="handbook templates checklists"
mode="${1:-write}"
fail=0

for skill in skills/*/; do
  skill="${skill%/}"
  [ -f "$skill/SKILL.md" ] || continue
  if [ "$mode" = "--check" ]; then
    for part in $PARTS; do
      if ! diff -rq "$part" "$skill/kit/$part" >/dev/null 2>&1; then
        echo "OUT OF SYNC  $skill/kit/$part"
        fail=1
      fi
    done
    if ! cmp -s LICENSE "$skill/LICENSE"; then
      echo "OUT OF SYNC  $skill/LICENSE"
      fail=1
    fi
  else
    rm -rf "$skill/kit"
    mkdir -p "$skill/kit"
    for part in $PARTS; do
      cp -R "$part" "$skill/kit/$part"
    done
    cp LICENSE "$skill/LICENSE"
    echo "synced  $skill"
  fi
done

if [ "$mode" = "--check" ] && [ "$fail" -eq 0 ]; then echo "sync-skills: OK"; fi
exit "$fail"
