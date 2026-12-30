#!/usr/bin/env bash
# Builds the installable skills from their sources. A built skill folder is self-contained:
#   SKILL.md   from src/skills/<name>/SKILL.md
#   kit/       a copy of handbook/, templates/, checklists/ and tools/
#   LICENSE    a copy of the root LICENSE
#   CHANGELOG.md  a copy of the root changelog, once a release wrote one: an upgrade reads it
#   VERSION    the version in .claude-plugin/plugin.json
# Modes:
#   --dev       build into build/plugin/ (gitignored), with the manifests and evals beside it, for tests
#               and local use: claude --plugin-dir build/plugin. VERSION ends in "+dev".
#   --release   build into skills/ at the repository root. Only scripts/release.sh runs this: skills/
#               changes in release commits and nowhere else, so every install gets a released state.
#   --check     exit 1 unless skills/ is exactly what --release would write (run at a release).
set -eu

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
PARTS="handbook templates checklists tools"
mode="${1:-}"
version="$(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' .claude-plugin/plugin.json | head -1)"
[ -n "$version" ] || { echo "sync-skills: no version in .claude-plugin/plugin.json"; exit 1; }

build() { # out-dir version-string
  rm -rf "$1"
  for src in src/skills/*/; do
    name="$(basename "$src")"
    [ -f "$src/SKILL.md" ] || continue
    mkdir -p "$1/$name/kit"
    cp "$src/SKILL.md" "$1/$name/SKILL.md"
    for part in $PARTS; do cp -R "$part" "$1/$name/kit/$part"; done
    cp LICENSE "$1/$name/LICENSE"
    if [ -f CHANGELOG.md ]; then cp CHANGELOG.md "$1/$name/CHANGELOG.md"; fi
    printf '%s\n' "$2" > "$1/$name/VERSION"
    echo "built  $1/$name"
  done
}

case "$mode" in
  --dev)
    rm -rf build/plugin
    mkdir -p build/plugin/.claude-plugin
    cp .claude-plugin/plugin.json .claude-plugin/marketplace.json build/plugin/.claude-plugin/
    if [ -f .claude-plugin/icon.png ]; then cp .claude-plugin/icon.png build/plugin/.claude-plugin/; fi
    build build/plugin/skills "$version+dev"
    if [ -d evals ]; then cp -R evals build/plugin/evals; rm -rf build/plugin/evals/results; fi
    ;;
  --release)
    build skills "$version"
    ;;
  --check)
    tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
    build "$tmp/skills" "$version" >/dev/null
    if [ -d skills ] && diff -r "$tmp/skills" skills >/dev/null 2>&1; then
      echo "sync-skills: OK (skills/ matches the sources at $version)"
    else
      echo "sync-skills: skills/ is not what the sources build at $version:"
      diff -rq "$tmp/skills" skills 2>&1 | sed 's|'"$tmp"'/skills|built:|g' | head -20
      exit 1
    fi
    ;;
  *) echo "usage: sync-skills.sh --dev | --release | --check"; exit 2 ;;
esac
