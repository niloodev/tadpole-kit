#!/usr/bin/env bash
# Tests tools/verify.sh: a clean fixture passes, and each seeded defect makes the named step fail.
set -u

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VERIFY="$ROOT/tools/verify.sh"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
failed=0

fixture() { # dir
  rm -rf "$1"
  mkdir -p "$1/docs" "$1/.claude/hooks" "$1/.github/workflows"
  printf '# Demo\n\nA demo project.\n' > "$1/AGENTS.md"
  printf '# Rules\n\n1. Keep it small.\n' > "$1/docs/RULES.md"
  printf '{"hooks":{"PostToolUse":[{"hooks":[{"type":"command","command":"bash \\"$CLAUDE_PROJECT_DIR/.claude/hooks/format.sh\\""}]}]}}\n' > "$1/.claude/settings.json"
  printf '#!/usr/bin/env bash\nexit 0\n' > "$1/.claude/hooks/format.sh"
  printf 'on: push\nconcurrency:\n  group: ci-${{ github.ref }}\n' > "$1/.github/workflows/ci.yml"
}

expect() { # name wanted-exit step-that-must-fail(or "")
  out="$(bash "$VERIFY" "$WORK/p" 2>&1)"; rc=$?
  ok=1
  [ "$rc" -eq "$2" ] || ok=0
  if [ -n "$3" ]; then
    printf '%s\n' "$out" | grep -q "^| $3 | FAIL |" || ok=0
    [ "$(printf '%s\n' "$out" | grep -c '| FAIL |')" -eq 1 ] || ok=0
  fi
  if [ "$ok" -eq 1 ]; then
    echo "ok    $1"
  else
    echo "FAIL  $1 (exit $rc)"; printf '%s\n' "$out" | sed 's/^/      /'
    failed=1
  fi
}

fixture "$WORK/p"
expect "clean fixture passes" 0 ""

fixture "$WORK/p"; printf 'Run {{LINT_CMD}} first.\n' >> "$WORK/p/AGENTS.md"
expect "leftover placeholder" 1 "Placeholders"

fixture "$WORK/p"; printf '<!-- TEMPLATE: delete this comment. -->\n' >> "$WORK/p/docs/RULES.md"
expect "leftover template header" 1 "Template headers"

fixture "$WORK/p"; printf -- '- (UI only) Design system in docs/DESIGN.md\n' >> "$WORK/p/AGENTS.md"
expect "leftover marker" 1 "Markers"

fixture "$WORK/p"; printf 'One thing \xe2\x80\x94 and another.\n' >> "$WORK/p/docs/RULES.md"
expect "em dash" 1 "Em dash"

fixture "$WORK/p"; rm "$WORK/p/.claude/hooks/format.sh"
expect "settings name a missing hook" 1 "Settings"

fixture "$WORK/p"; printf '{"hooks": \n' > "$WORK/p/.claude/settings.json"
expect "settings are not JSON" 1 "Settings"

fixture "$WORK/p"; printf '#!/usr/bin/env bash\nif then fi (\n' > "$WORK/p/.claude/hooks/format.sh"
expect "hook does not parse" 1 "Hooks"

fixture "$WORK/p"; mkdir -p "$WORK/p/.claude/rules"
if ln -s ../../docs/concepts/missing.md "$WORK/p/.claude/rules/missing.md" 2>/dev/null && [ -L "$WORK/p/.claude/rules/missing.md" ]; then
  expect "broken rule link" 1 "Rule links"
else
  echo "skip  broken rule link (this system cannot create a dangling symlink)"
fi

fixture "$WORK/p"; i=0; while [ "$i" -lt 70 ]; do echo "- line $i" >> "$WORK/p/AGENTS.md"; i=$((i + 1)); done
expect "oversize root agent file" 1 "Size caps"

fixture "$WORK/p"; mkdir -p "$WORK/p/src"; printf 'const a = <div style={{color: 1}} />; // {{NOT_OURS}}\n' > "$WORK/p/src/app.tsx"
expect "project code with braces is not judged" 0 ""

if [ "$failed" -eq 0 ]; then echo "verify.test: OK"; fi
exit "$failed"
