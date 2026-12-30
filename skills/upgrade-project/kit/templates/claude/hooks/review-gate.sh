#!/usr/bin/env bash
# TEMPLATE: Stop hook review gate. Target: .claude/hooks/review-gate.sh.
# Blocks the first Stop of a turn when the branch has changes that were not reviewed: everything that
# differs from the main branch, committed or not, plus new files. Claude Code sets stop_hook_active on
# the retry, so this is a strong nudge, not a hard lock. Needs only git and bash: no jq, no python.
# Usage:
#   (as Stop hook)   reads the hook JSON on stdin; prints {"decision":"block",...} when review is pending
#   --mark           records the current changes as reviewed
#   --baseline       (as SessionStart hook, on startup only) records what was already there when the
#                    session began, so a tree someone else left dirty does not block a turn that changed nothing
# Test: with a change on the branch, `echo '{}' | bash .claude/hooks/review-gate.sh` prints "decision":"block";
# after `bash .claude/hooks/review-gate.sh --mark` it prints nothing.
# Fill REVIEWERS, CHECKS and MAIN_BRANCH below, keeping the single quotes (they stop the shell from running
# anything in a value; write a single quote inside a value as '\''). Delete this header block (keep the shebang).
set -u

REVIEWERS='{{REVIEWERS}}'   # the reviewer agents this project installed, comma separated
CHECKS='{{LINT_CMD}} && {{TEST_CMD}}'   # the project's checks, as one shell command
MAIN_BRANCH='{{MAIN_BRANCH}}'

ROOT="${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null || true)}"
[ -n "$ROOT" ] || exit 0
cd "$ROOT" 2>/dev/null || exit 0
git rev-parse --git-dir >/dev/null 2>&1 || exit 0

STATE_FILE=".claude/.review-state"
BASELINE_FILE=".claude/.review-baseline"

# What the branch is compared with: where it left the main branch (the local one, or the remote one in a
# fresh clone). On the main branch itself, or when there is no such branch, the last commit.
base() {
  b="$(git merge-base HEAD "$MAIN_BRANCH" 2>/dev/null || git merge-base HEAD "origin/$MAIN_BRANCH" 2>/dev/null || true)"
  [ -n "$b" ] || b="$(git rev-parse --verify -q HEAD 2>/dev/null || true)"
  printf '%s' "$b"
}

# Every path that differs from the base, tracked or new, with the hash of its current content. The list
# is the same before and after a commit of the same content, so marking and then committing stays marked.
changes() {
  b="$(base)"
  {
    if [ -n "$b" ]; then git -c core.quotePath=false diff --name-only -z "$b" 2>/dev/null
    else git -c core.quotePath=false diff --name-only -z 2>/dev/null; fi
    git -c core.quotePath=false ls-files -z --others --exclude-standard 2>/dev/null
  } | LC_ALL=C sort -zu | {
    n=0
    while IFS= read -r -d '' f; do
      case "$f" in "$STATE_FILE"|"$BASELINE_FILE") continue ;; esac
      n=$((n + 1))
      # Past 2000 paths (an unignored dependency folder), names alone keep the hook fast.
      if [ "$n" -gt 2000 ]; then printf '%s\n' "$f"
      elif [ -f "$f" ]; then printf '%s %s\n' "$f" "$(git hash-object -- "$f" 2>/dev/null)"
      else printf '%s gone\n' "$f"; fi
    done
  }
}

fingerprint() { changes | git hash-object --stdin 2>/dev/null; }
has_changes() { [ -n "$(changes | head -1)" ]; }

case "${1:-}" in
  --mark)
    mkdir -p "$(dirname "$STATE_FILE")"
    fingerprint > "$STATE_FILE"
    echo "review-gate: current changes marked as reviewed"
    exit 0 ;;
  --baseline)
    mkdir -p "$(dirname "$BASELINE_FILE")"
    fingerprint > "$BASELINE_FILE"
    exit 0 ;;
esac

INPUT="$(cat 2>/dev/null || true)"

# Already continuing because of this hook: do not loop.
printf '%s' "$INPUT" | grep -Eq '"stop_hook_active"[[:space:]]*:[[:space:]]*true' && exit 0
has_changes || exit 0

CURRENT="$(fingerprint)"
[ -n "$CURRENT" ] || exit 0
[ -f "$STATE_FILE" ] && [ "$(cat "$STATE_FILE")" = "$CURRENT" ] && exit 0
[ -f "$BASELINE_FILE" ] && [ "$(cat "$BASELINE_FILE")" = "$CURRENT" ] && exit 0

REASON="Unreviewed changes on this branch. Before finishing: \
(1) Launch the reviewers ${REVIEWERS} IN PARALLEL, in ONE message. They start without the context of this conversation: brief each one with the goal of the change, the changed files, which checks ran and how they ended, the flows and roles involved, and what deserves attention. \
(2) Fix every CONFIRMED in-scope finding; record out-of-scope or pre-existing ones as follow-ups. \
(3) Re-run the checks: ${CHECKS}. \
(4) Run: bash .claude/hooks/review-gate.sh --mark \
(5) In your final summary, include each reviewer verdict, what was fixed and what is pending. \
If the reviewers already ran on exactly these changes in this turn, only run the mark command. \
If this change is not code (docs only, notes, config with no behavior), say so in one line and run the mark command without reviewers."

printf '{"decision":"block","reason":"%s"}\n' "$(printf '%s' "$REASON" | sed 's/\\/\\\\/g; s/"/\\"/g')"
exit 0
