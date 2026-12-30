#!/usr/bin/env bash
# Counts what the kit ships, one method for every public number (decision 15).
#   bash scripts/count.sh           print the line the README quotes
#   bash scripts/count.sh --check   exit 1 unless README.md has that exact line
#   bash scripts/count.sh --write   put the line in README.md (the release script does, after the version bump)
set -eu
cd "$(dirname "$0")/.."
n() { find "$@" -type f ! -name '.DS_Store' ! -name 'Thumbs.db' | wc -l | tr -d '[:space:]'; }
version="$(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' .claude-plugin/plugin.json | head -1)"
[ -n "$version" ] || { echo "count: no version in .claude-plugin/plugin.json"; exit 1; }
line="v$version: $(n handbook -name '*.md') chapters, $(n templates ! -name '*.tsv') template files ($(n templates/claude/agents) reviewers, $(n templates/claude/skills -name SKILL.md ! -path '*/_*') skills, $(n templates/claude/hooks) hooks, $(n templates/github/workflows) workflows), $(n checklists) checklists, $(n tools) tools and $(n src/skills -name SKILL.md) installable skills."
if [ "${1:-}" = "--write" ]; then
  grep -q '^v[0-9][0-9.]*: [0-9][0-9]* chapters, ' README.md || { echo "count: README.md has no count line to replace"; exit 1; }
  awk -v line="$line" '/^v[0-9][0-9.]*: [0-9][0-9]* chapters, / { print line; next } { print }' README.md > README.md.tmp && mv README.md.tmp README.md
  echo "count: README.md updated"
elif [ "${1:-}" = "--check" ]; then
  grep -qF "$line" README.md || { echo "count: README.md does not have this line:"; echo "  $line"; exit 1; }
  echo "count: OK"
else
  echo "$line"
fi
