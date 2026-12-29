#!/usr/bin/env bash
# TEMPLATE: Stop hook review gate. Target: .claude/hooks/review-gate.sh (chmod +x).
# Blocks the first Stop of a turn whose working tree has changes that were not reviewed. Claude Code sets
# stop_hook_active on the retry, so this is a strong nudge, not a hard lock.
# Test: with uncommitted changes, `echo '{}' | .claude/hooks/review-gate.sh` prints "decision":"block"; after --mark it prints nothing.
# Usage:
#   (as Stop hook)  reads the hook JSON on stdin; prints {"decision":"block",...} when review is pending
#   --mark          records the current diff fingerprint as reviewed
# Fill REVIEWERS and CHECKS below; delete this header block (keep the shebang).
set -uo pipefail

REVIEWERS="security-reviewer, quality-reviewer, performance-reviewer"   # {{REVIEWERS}}
CHECKS="./scripts/dev.sh lint && ./scripts/dev.sh test all"            # {{LINT_CMD}} + {{TYPECHECK_CMD}} + {{TEST_CMD}}

ROOT="${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null || true)}"
[ -n "$ROOT" ] || exit 0
cd "$ROOT" 2>/dev/null || exit 0
git rev-parse --git-dir >/dev/null 2>&1 || exit 0

STATE_FILE=".claude/.review-state"

hash_stdin() {
  if command -v sha1sum >/dev/null 2>&1; then sha1sum | cut -d' ' -f1
  elif command -v shasum >/dev/null 2>&1; then shasum -a 1 | cut -d' ' -f1
  else cksum | cut -d' ' -f1
  fi
}

fingerprint() {
  {
    git diff HEAD 2>/dev/null || git diff 2>/dev/null
    git ls-files --others --exclude-standard 2>/dev/null | grep -vxF "$STATE_FILE" | sort | while IFS= read -r f; do
      [ -f "$f" ] && printf '%s %s\n' "$f" "$(hash_stdin < "$f")"
    done
  } | hash_stdin
}

has_changes() {
  [ -n "$(git status --porcelain 2>/dev/null | grep -vF "$STATE_FILE")" ]
}

if [ "${1:-}" = "--mark" ]; then
  mkdir -p "$(dirname "$STATE_FILE")"
  fingerprint > "$STATE_FILE"
  echo "review-gate: current diff marked as reviewed"
  exit 0
fi

INPUT="$(cat 2>/dev/null || true)"

stop_hook_active() {
  if command -v jq >/dev/null 2>&1; then
    [ "$(printf '%s' "$INPUT" | jq -r '.stop_hook_active // false' 2>/dev/null)" = "true" ]
  elif command -v python3 >/dev/null 2>&1; then
    printf '%s' "$INPUT" | python3 -I -c 'import json,sys
try: d=json.load(sys.stdin)
except Exception: d={}
sys.exit(0 if d.get("stop_hook_active") else 1)'
  else
    printf '%s' "$INPUT" | grep -Eq '"stop_hook_active"[[:space:]]*:[[:space:]]*true'
  fi
}

# Already continuing because of this hook: do not loop.
stop_hook_active && exit 0
has_changes || exit 0

CURRENT="$(fingerprint)"
[ -f "$STATE_FILE" ] && [ "$(cat "$STATE_FILE")" = "$CURRENT" ] && exit 0

REASON="Unreviewed changes in the working tree. Before finishing: \
(1) Launch the reviewers ${REVIEWERS} IN PARALLEL, in ONE message. They start without the context of this conversation: brief each one with the goal of the change, the changed files (git status --short, git diff HEAD --stat), the flows and roles involved, and what deserves attention. \
(2) Fix every CONFIRMED in-scope finding; record out-of-scope or pre-existing ones as follow-ups. \
(3) Re-run the checks: ${CHECKS}. \
(4) Run .claude/hooks/review-gate.sh --mark. \
(5) In your final summary, include each reviewer verdict, what was fixed and what is pending. \
If this change is not code (docs only, notes, config with no behavior), say so in one line and run .claude/hooks/review-gate.sh --mark without reviewers."

if command -v jq >/dev/null 2>&1; then
  jq -cn --arg r "$REASON" '{decision:"block",reason:$r}'
elif command -v python3 >/dev/null 2>&1; then
  python3 -I -c 'import json,sys; print(json.dumps({"decision":"block","reason":sys.argv[1]}))' "$REASON"
else
  printf '{"decision":"block","reason":"%s"}\n' "$(printf '%s' "$REASON" | sed 's/\\/\\\\/g; s/"/\\"/g')"
fi
exit 0
