#!/usr/bin/env bash
# Runs the bootstrap skill for real on throwaway folders and measures the result.
#   bash tests/build/run.sh [--case NAME] [--runs N] [--model MODEL] [--budget USD] [--keep]
# Each case is tests/build/cases/<name>/ with request.md (what the user types), an optional seed.sh
# (prepares an existing repo; runs in the workspace) and expect.sh (assertions; runs in the workspace,
# prints one line per failure, exit 1 on any).
# A run is a headless Claude Code session with this repository loaded as a plugin and only project
# settings (no user instructions, skills or MCP servers). It makes real model calls on your account.
# The session runs with edits accepted and Bash allowed in the workspace, without your user settings:
# start it yourself, do not let an agent start it for you. To grade a workspace produced some other way,
# use tests/build/grade.sh.
# Results: tests/build/results/<timestamp>/ (transcripts, verify output, summary.json). Not committed.
set -u

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
CASES="$ROOT/tests/build/cases"
only=""; runs=1; model="sonnet"; budget="12"; keep=0
while [ $# -gt 0 ]; do
  case "$1" in
    --case) only="$2"; shift 2 ;;
    --runs) runs="$2"; shift 2 ;;
    --model) model="$2"; shift 2 ;;
    --budget) budget="$2"; shift 2 ;;
    --keep) keep=1; shift ;;
    *) echo "unknown option $1"; exit 2 ;;
  esac
done
command -v claude >/dev/null 2>&1 || { echo "claude not found"; exit 2; }
command -v python3 >/dev/null 2>&1 || { echo "python3 not found"; exit 2; }

bash "$ROOT/scripts/sync-skills.sh" --check >/dev/null 2>&1 || {
  echo "skills/*/kit is out of sync with the source: run scripts/sync-skills.sh first"; exit 2; }

OUT="$ROOT/tests/build/results/$(date -u +%Y-%m-%dT%H-%M-%SZ)"
mkdir -p "$OUT"
fail=0

# The session must not use or change your git identity or signing key: it gets a throwaway git config.
GITCFG="$OUT/gitconfig"
printf '[user]\n\tname = Example Dev\n\temail = dev@example.invalid\n[commit]\n\tgpgsign = false\n[init]\n\tdefaultBranch = main\n' > "$GITCFG"

for dir in "$CASES"/*/; do
  name="$(basename "$dir")"
  [ -n "$only" ] && [ "$only" != "$name" ] && continue
  [ -f "$dir/request.md" ] || continue
  r=1
  while [ "$r" -le "$runs" ]; do
    id="$name-$r"
    work="$(mktemp -d "${TMPDIR:-/tmp}/tadpole-build-$name.XXXXXX")"
    mkdir -p "$OUT/$id"
    echo "== $id  workspace $work"
    if [ -f "$dir/seed.sh" ]; then
      if ! ( cd "$work" && GIT_CONFIG_GLOBAL="$GITCFG" GIT_CONFIG_NOSYSTEM=1 bash "$dir/seed.sh" ) > "$OUT/$id/seed.log" 2>&1; then
        echo "   seed failed, run skipped"; fail=1; rm -rf "$work"; r=$((r + 1)); continue
      fi
    fi
    start="$(date +%s)"
    ( cd "$work" && GIT_CONFIG_GLOBAL="$GITCFG" GIT_CONFIG_NOSYSTEM=1 timeout 3000 claude -p "$(cat "$dir/request.md")" \
        --plugin-dir "$ROOT" --setting-sources project \
        --permission-mode acceptEdits \
        --allowedTools Bash Read Write Edit Glob Grep Skill Agent TodoWrite \
        --disallowedTools "Bash(git push:*)" "Bash(git config --global:*)" "Bash(gh:*)" WebFetch WebSearch \
        --model "$model" --max-budget-usd "$budget" \
        --output-format stream-json --verbose ) > "$OUT/$id/transcript.jsonl" 2> "$OUT/$id/stderr.log"
    echo $(( $(date +%s) - start )) > "$OUT/$id/seconds"
    bash "$ROOT/tests/build/grade.sh" "$name" "$r" "$work" "$OUT/$id" || fail=1
    if [ "$keep" -eq 1 ]; then echo "$work" > "$OUT/$id/workspace"; else rm -rf "$work"; fi
    r=$((r + 1))
  done
done

python3 -I "$ROOT/tests/build/measure.py" --summary "$OUT" || fail=1
exit "$fail"
