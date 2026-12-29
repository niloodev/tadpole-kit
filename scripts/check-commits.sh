#!/usr/bin/env bash
# Reads commit titles on stdin, one per line, and fails on any that is not a Conventional Commit.
#   git log --format=%s main..HEAD | bash scripts/check-commits.sh
# Types: feat and fix reach the changelog and bump the version, and only they may carry "!" for a breaking
# change; perf and revert are listed under Changed; the others stay out. See CONTRIBUTING.md.
set -u
bad=0
while IFS= read -r title || [ -n "$title" ]; do
  [ -n "$title" ] || continue
  case "$title" in "Merge "*|"Revert \""*) continue ;; esac
  if ! printf '%s' "$title" | grep -Eq '^((feat|fix)(\([a-z0-9._/-]+\))?!?|(docs|test|chore|ci|refactor|perf|style|revert)(\([a-z0-9._/-]+\))?): [^ ].*$'; then
    echo "NOT CONVENTIONAL  $title"; bad=1
  elif [ "${#title}" -gt 100 ]; then
    echo "TOO LONG (over 100)  $title"; bad=1
  fi
done
[ "$bad" -eq 0 ] && echo "check-commits: OK"
exit "$bad"
