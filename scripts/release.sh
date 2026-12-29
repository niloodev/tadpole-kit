#!/usr/bin/env bash
# Prepares a release on your machine. It never commits, tags or pushes: you do, with your own signature.
#   bash scripts/release.sh                 next version from the commit titles since the last tag
#   bash scripts/release.sh --as 1.0.0      this exact version (the first release, or a deliberate jump)
#   bash scripts/release.sh --dry-run       show the next version and changelog, change nothing
# What it does, in order:
#   1. refuses to run with uncommitted changes, or off the main branch
#   2. runs the free checks (docs, manifest, tool tests)
#   3. bumps the version in .claude-plugin/plugin.json and writes CHANGELOG.md
#   4. rebuilds skills/ from the sources (scripts/sync-skills.sh --release)
#   5. validates the plugin (if the claude CLI is installed)
#   6. prints the commit command. Pushing that commit to the main branch makes CI tag and publish it.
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
case "$as" in ""|[0-9]*.[0-9]*.[0-9]*) ;; *) echo "release: version must look like 1.2.3"; exit 2 ;; esac
command -v npx >/dev/null 2>&1 || { echo "release: node (npx) is needed"; exit 2; }

if [ "$dry" -eq 0 ]; then
  [ -z "$(git status --porcelain)" ] || { echo "release: commit or stash your changes first"; exit 1; }
  branch="$(git rev-parse --abbrev-ref HEAD)"
  [ "$branch" = "main" ] || { echo "release: you are on $branch; releases are cut from main"; exit 1; }
fi

echo "== checks"
bash scripts/check-docs.sh || exit 1
bash scripts/check-manifest.sh || exit 1
for t in tests/*.test.sh; do bash "$t" >/dev/null || { echo "release: $t failed"; exit 1; }; done
echo "checks: OK"

echo "== version and changelog"
set -- --silent
[ -n "$as" ] && set -- "$@" --release-as "$as"
if [ "$dry" -eq 1 ]; then
  npx -y "$TOOL" --dry-run ${as:+--release-as "$as"} || exit 1
  exit 0
fi
npx -y "$TOOL" "$@" || { echo "release: the release tool failed"; exit 1; }
version="$(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' .claude-plugin/plugin.json | head -1)"
if git rev-parse -q --verify "refs/tags/v$version" >/dev/null; then
  echo "release: v$version already exists. Nothing releasable since the last tag?"; git checkout -- . ; exit 1
fi
if git diff --quiet -- .claude-plugin/plugin.json; then
  echo "release: the version did not change: no feat or fix commit since the last release"; git checkout -- . ; exit 1
fi

echo "== skill copies"
bash scripts/sync-skills.sh --release || exit 1
bash scripts/sync-skills.sh --check || exit 1

echo "== plugin"
if command -v claude >/dev/null 2>&1; then
  claude plugin validate . --strict >/dev/null 2>&1 || { echo "release: plugin validation failed: claude plugin validate . --strict"; exit 1; }
  echo "plugin: valid"
else
  echo "plugin: not validated (claude CLI not found); CI validates it"
fi

echo
echo "Ready: v$version. Review with: git diff --stat"
echo "Then commit it yourself (signed), on main:"
echo "  git add -A && git commit -m \"chore: release v$version\""
echo "Pushing that commit makes CI create the tag v$version and the GitHub release."
