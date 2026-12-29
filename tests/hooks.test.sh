#!/usr/bin/env bash
# Tests the two hook templates as a project would run them: filled in, inside a throwaway git repository.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
failed=0
ok() { echo "ok    $1"; }
no() { echo "FAIL  $1"; failed=1; }
G() { git -c commit.gpgsign=false -c user.name=t -c user.email=t@example.invalid "$@"; }

repo() { # fresh repository on main with one commit and both hooks installed
  P="$WORK/p$RANDOM"; mkdir -p "$P/.claude/hooks" "$P/src"
  sed -e 's/{{REVIEWERS}}/quality-reviewer/' -e 's/{{LINT_CMD}}/make lint/' -e 's/{{TEST_CMD}}/make test/' \
      -e 's/{{MAIN_BRANCH}}/main/' "$ROOT/templates/claude/hooks/review-gate.sh" > "$P/.claude/hooks/review-gate.sh"
  cp "$ROOT/templates/claude/hooks/format.sh" "$P/.claude/hooks/format.sh"
  printf '.claude/.review-state\n.claude/.review-baseline\n' > "$P/.gitignore"
  echo "one" > "$P/src/a.txt"
  ( cd "$P" && git init -q -b main . && G add -A && G commit -q -m seed ) >/dev/null 2>&1
}
gate() { ( cd "$P" && printf '%s' "${1:-{\}}" | CLAUDE_PROJECT_DIR="$P" bash .claude/hooks/review-gate.sh ); }
mark() { ( cd "$P" && CLAUDE_PROJECT_DIR="$P" bash .claude/hooks/review-gate.sh "$1" ) >/dev/null; }
blocks() { case "$(gate "${1:-}")" in *'"decision":"block"'*) return 0 ;; *) return 1 ;; esac; }
silent() { [ -z "$(gate "${1:-}")" ]; }
check() { if "$2" "${3:-}"; then ok "$1"; else no "$1"; fi; }

repo; check "a clean tree passes" silent
repo; echo "two" >> "$P/src/a.txt"; check "an uncommitted edit blocks" blocks
out="$(gate)"; if printf '%s' "$out" | grep -q 'quality-reviewer' && printf '%s' "$out" | grep -q 'make lint && make test'; then ok "the reason names the reviewers and the checks"; else no "the reason names the reviewers and the checks"; fi
if command -v python3 >/dev/null 2>&1 && python3 -c 'import json' >/dev/null 2>&1; then
  if printf '%s' "$out" | python3 -c 'import json,sys; d=json.load(sys.stdin); sys.exit(0 if d["decision"]=="block" and d["reason"] else 1)'; then ok "the output is valid JSON"; else no "the output is valid JSON"; fi
fi
check "the retry of the same stop passes" silent '{"stop_hook_active": true}'
mark --mark; check "after the mark it passes" silent
echo "three" >> "$P/src/a.txt"; check "a new edit after the mark blocks again" blocks
repo; echo "new" > "$P/src/new file.txt"; check "a new file with a space in its name blocks" blocks
mark --mark; echo "changed" > "$P/src/new file.txt"; check "editing that new file blocks again" blocks
repo; printf 'x' > "$P/src/caf$(printf '\303\251').txt"; mark --mark; printf 'y' > "$P/src/caf$(printf '\303\251').txt"
check "editing a new file with a non-ASCII name blocks" blocks
repo; ( cd "$P" && git checkout -q -b feature && echo "two" >> src/a.txt && G commit -q -am work ) >/dev/null 2>&1
check "work committed on a branch still blocks" blocks
mark --mark; check "and passes once marked" silent
repo; echo "left by someone" >> "$P/src/a.txt"; mark --baseline
check "a tree that was already dirty when the session began passes" silent
echo "by the agent" >> "$P/src/a.txt"; check "a change made after the baseline blocks" blocks
repo; echo x >> "$P/src/a.txt"
if ( cd "$P" && printf '{}' | PATH="$(dirname "$(command -v git)"):/usr/bin:/bin" CLAUDE_PROJECT_DIR="$P" bash .claude/hooks/review-gate.sh | grep -q '"decision":"block"' ); then ok "it blocks with a bare PATH (no jq, no python needed)"; else no "it blocks with a bare PATH (no jq, no python needed)"; fi
N="$WORK/nogit"; mkdir -p "$N/.claude/hooks"; cp "$P/.claude/hooks/review-gate.sh" "$N/.claude/hooks/"
if [ -z "$(cd "$N" && printf '{}' | CLAUDE_PROJECT_DIR="$N" bash .claude/hooks/review-gate.sh 2>&1)" ]; then ok "outside a git repository it stays silent"; else no "outside a git repository it stays silent"; fi
repo; chmod a-x "$P/.claude/hooks/"*.sh; echo x >> "$P/src/a.txt"; check "it runs without the executable bit" blocks

repo; echo "new" > "$P/src/added.txt"; mark --mark; ( cd "$P" && G add -A && G commit -q -m add ) >/dev/null 2>&1
check "marking and then committing a new file stays marked" silent
repo; echo "tracked by mistake" > "$P/.claude/.review-state"; ( cd "$P" && G add -f .claude/.review-state && G commit -q -m oops ) >/dev/null 2>&1
echo x >> "$P/src/a.txt"; mark --mark; check "a state file committed by mistake does not block forever" silent
repo; ( cd "$P" && git checkout -q -b feature && echo two >> src/a.txt && G commit -q -am work && git update-ref refs/remotes/origin/main refs/heads/main && git branch -q -D main ) >/dev/null 2>&1
check "with only origin/main, committed work still blocks" blocks
repo; sed -i.bak "s|^CHECKS=.*|CHECKS='go test \$(touch pwned) ./... \&\& pytest -k \"a and b\" 100%'|" "$P/.claude/hooks/review-gate.sh"; echo x >> "$P/src/a.txt"
out="$(gate)"
if [ ! -e "$P/pwned" ] && printf '%s' "$out" | grep -q '"decision":"block"'; then ok "a check command with \$( ) and quotes is never run and still blocks"; else no "a check command with \$( ) and quotes is never run and still blocks"; fi
if command -v python3 >/dev/null 2>&1 && python3 -c 'import json' >/dev/null 2>&1; then
  if printf '%s' "$out" | python3 -c 'import json,sys; d=json.load(sys.stdin); sys.exit(0 if "a and b" in d["reason"] and "100%" in d["reason"] else 1)'; then ok "quotes and percent signs survive in the JSON reason"; else no "quotes and percent signs survive in the JSON reason"; fi
fi

# format.sh: fill the Python branch with a marker command so a run is visible.
fmt_repo() {
  repo
  sed 's|    # {{FORMAT_CMD_PY}}.*|    printf "%s\\n" "$REL" >> .formatted|; /^  \*\.py)$/,/^    : ;;$/ s|^    : ;;$|    ;;|' \
    "$ROOT/templates/claude/hooks/format.sh" > "$P/.claude/hooks/format.sh"
  mkdir -p "$P/src/node_modules/x"; echo "a = 1" > "$P/src/app.py"; echo "a = 1" > "$P/src/node_modules/x/v.py"
}
fmt() { ( cd "$P" && printf '%s' "$1" | CLAUDE_PROJECT_DIR="${2:-$P}" bash .claude/hooks/format.sh; echo "rc=$?" ) 2>&1; }
ran() { [ -f "$P/.formatted" ] && grep -qx "$1" "$P/.formatted"; }
fmt_repo; out="$(fmt "{\"tool_input\":{\"file_path\":\"$P/src/app.py\"}}")"
if ran "src/app.py" && [ "$out" = "rc=0" ]; then ok "format runs on an edited file inside the project"; else no "format runs on an edited file inside the project ($out)"; fi
fmt_repo; fmt "{\"tool_name\":\"Edit\",\"tool_input\":{\"old_string\":\"a \\\"b\\\"\",\"file_path\":\"$P/src/app.py\",\"new_string\":\"x\"}}" >/dev/null
if ran "src/app.py"; then ok "format finds the path among other fields"; else no "format finds the path among other fields"; fi
fmt_repo; fmt '{"tool_input":{"file_path":"D:\\other\\src\\app.py"}}' >/dev/null 2>&1
if [ ! -f "$P/.formatted" ]; then ok "a path on another drive is left alone"; else no "a path on another drive is left alone"; fi
fmt_repo; out="$(fmt "{\"tool_input\":{\"file_path\":\"$WORK/outside.py\"}}")"; echo "a=1" > "$WORK/outside.py"; fmt "{\"tool_input\":{\"file_path\":\"$WORK/outside.py\"}}" >/dev/null
if [ ! -f "$P/.formatted" ]; then ok "a file outside the project is skipped"; else no "a file outside the project is skipped"; fi
fmt_repo; fmt "{\"tool_input\":{\"file_path\":\"$P/src/node_modules/x/v.py\"}}" >/dev/null
if [ ! -f "$P/.formatted" ]; then ok "vendored code is skipped"; else no "vendored code is skipped"; fi
fmt_repo; out="$(fmt 'not json at all')"; if [ "$out" = "rc=0" ] && [ ! -f "$P/.formatted" ]; then ok "bad input never blocks the edit"; else no "bad input never blocks the edit ($out)"; fi
fmt_repo; B="$(printf '%s' "$P/src/app.py" | sed 's|/|\\\\|g')"; fmt "{\"tool_input\":{\"file_path\":\"$B\"}}" "$(printf '%s' "$P" | tr '/' '\\')" >/dev/null
if ran "src/app.py"; then ok "a path written with backslashes is understood"; else no "a path written with backslashes is understood"; fi

fmt_repo; sed -i.bak 's|printf "%s\\n" "$REL" >> .formatted|no-such-formatter "$REL"|' "$P/.claude/hooks/format.sh"
out="$(fmt "{\"tool_input\":{\"file_path\":\"$P/src/app.py\"}}")"
if [ "$out" = "rc=0" ]; then ok "a formatter that fails never blocks the edit"; else no "a formatter that fails never blocks the edit ($out)"; fi
fmt_repo; fmt "{\"tool_input\":{\"file_path\":\"$P/src/../../escape.py\"}}" >/dev/null
if [ ! -f "$P/.formatted" ]; then ok "a path that climbs out of the project is skipped"; else no "a path that climbs out of the project is skipped"; fi

if [ "$failed" -eq 0 ]; then echo "hooks.test: OK"; fi
exit "$failed"
