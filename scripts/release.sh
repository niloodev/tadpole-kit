#!/usr/bin/env bash
# Prepares a release on your machine. It never commits, tags or pushes: you do, with your own signature.
#   bash scripts/release.sh                 next version from the commit titles since the last release
#   bash scripts/release.sh --as 1.0.0      this exact version (the first release, or a deliberate jump)
#   bash scripts/release.sh --dry-run       show the next version and changelog, change nothing
# What it does, in order:
#   1. refuses to run with uncommitted changes, off the main branch, behind or ahead of origin, or when
#      the current version was never published (its tag is missing: CI creates tags, so it fetches them)
#   2. runs the free checks (docs, manifest, tool tests)
#   3. bumps the version in .claude-plugin/plugin.json, writes CHANGELOG.md and the count line of README.md;
#      stops if no feat or fix
#      commit happened since the last release
#   4. rebuilds skills/ from the sources (scripts/sync-skills.sh --release)
#   5. checks the result again and validates the plugin (if the claude CLI is installed)
#   6. prints the commit command. Pushing that commit to the main branch makes CI tag and publish it.
# If a step after the bump fails, the working tree is put back as it was.
# Needs node (npx). The release tool is pinned; change the version here on purpose.
set -u

TOOL="commit-and-tag-version@13.6.3"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT" || exit 1

as=""; dry=0
while [ $# -gt 0 ]; do
  case "$1" in
    --as) as="${2:-}"; [ -n "$as" ] || { echo "release: --as needs a version"; exit 2; }; shift 2 ;;
    --dry-run) dry=1; shift ;;
    *) echo "release: unknown option $1"; exit 2 ;;
  esac
done
if [ -n "$as" ] && ! printf '%s' "$as" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$'; then
  echo "release: version must look like 1.2.3"; exit 2
fi
command -v npx >/dev/null 2>&1 || { echo "release: node (npx) is needed"; exit 2; }

current="$(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' .claude-plugin/plugin.json | head -1)"
if [ -n "$as" ] && [ "$(printf '%s\n%s\n' "$current" "$as" | sort -V | tail -1)" != "$as" -o "$as" = "$current" ]; then
  echo "release: $as is not above the current version $current"; exit 2
fi

if git remote get-url origin >/dev/null 2>&1; then
  git fetch -q --tags origin 2>/dev/null || echo "release: could not fetch from origin; using local tags"
fi
if [ "$current" != "0.0.0" ] && ! git rev-parse -q --verify "refs/tags/v$current" >/dev/null; then
  echo "release: the current version $current has no tag, so the last release was never published."
  echo "  Push it and let CI tag it (or see CONTRIBUTING.md, Releasing) before preparing another."
  exit 1
fi

if [ "$dry" -eq 0 ]; then
  [ -z "$(git status --porcelain)" ] || { echo "release: commit or stash your changes first"; exit 1; }
  branch="$(git rev-parse --abbrev-ref HEAD)"
  [ "$branch" = "main" ] || { echo "release: you are on $branch; releases are cut from main"; exit 1; }
  if git rev-parse -q --verify refs/remotes/origin/main >/dev/null \
    && [ "$(git rev-parse HEAD)" != "$(git rev-parse refs/remotes/origin/main)" ]; then
    echo "release: main and origin/main differ; pull or push first"; exit 1
  fi
fi

echo "== checks"
bash scripts/check-docs.sh || exit 1
bash scripts/check-manifest.sh || exit 1
bash scripts/count.sh --check || exit 1
for t in tests/*.test.sh; do bash "$t" >/dev/null || { echo "release: $t failed"; exit 1; }; done
echo "checks: OK"

echo "== version and changelog"
if [ "$dry" -eq 1 ]; then
  npx -y "$TOOL" --dry-run ${as:+--release-as "$as"} || exit 1
  exit 0
fi

undo() { # the tree was clean when we started, so everything changed or new is ours
  git checkout -q -- . 2>/dev/null
  git clean -fdq -- skills CHANGELOG.md 2>/dev/null
  echo "release: $1. The working tree was put back as it was."
  exit 1
}

npx -y "$TOOL" --silent ${as:+--release-as "$as"} || undo "the release tool failed"
version="$(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' .claude-plugin/plugin.json | head -1)"
[ "$version" != "$current" ] || undo "the version did not change"
git rev-parse -q --verify "refs/tags/v$version" >/dev/null && undo "v$version already exists"
# The new section must list at least one change: a release with only docs, tests or tooling is no release.
items="$(awk -v v="$version" '
  /^## / { if (on) exit; on = (index($0, "## [" v "]") == 1 || index($0, "## " v " ") == 1); next }
  on && /^\* / { n++ }
  END { print n + 0 }' CHANGELOG.md)"
[ "$items" -gt 0 ] || undo "no feat or fix commit since v$current, so there is nothing to release"

bash scripts/count.sh --write || undo "the count line of README.md could not be written"

echo "== skills"
bash scripts/sync-skills.sh --release || undo "building skills/ failed"
bash scripts/sync-skills.sh --check || undo "skills/ does not match the sources"

echo "== the result"
bash scripts/check-docs.sh || undo "the docs check fails on the release (a commit title put something in CHANGELOG.md that the check rejects)"
bash scripts/count.sh --check || undo "the count line of README.md is not the counted one"
if command -v claude >/dev/null 2>&1; then
  claude plugin validate . --strict >/dev/null 2>&1 || undo "plugin validation failed (claude plugin validate . --strict)"
  echo "plugin: valid"
else
  echo "plugin: not validated (claude CLI not found); CI validates it"
fi

echo
echo "Ready: v$version ($items change(s) in the changelog). Review with: git status --short && git diff"
echo "Then commit it yourself (signed), on main:"
echo "  git add -A && git commit -m \"chore: release v$version\""
echo "Pushing that commit makes CI create the tag v$version and the GitHub release."
