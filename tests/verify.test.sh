#!/usr/bin/env bash
# Tests tools/verify.sh: a clean fixture passes with no WARN, each seeded defect fails the named step and
# only that step, and things that belong to the project are left alone.
set -u

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VERIFY="$ROOT/tools/verify.sh"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
P="$WORK/p"
failed=0

fixture() {
  rm -rf "$P"
  mkdir -p "$P/docs" "$P/.claude/hooks" "$P/.github/workflows"
  printf '# Demo\n\nA demo project.\n' > "$P/AGENTS.md"
  printf '# Rules\n\n1. Keep it small.\n' > "$P/docs/RULES.md"
  printf '{"hooks":{"PostToolUse":[{"hooks":[{"type":"command","command":"bash \\"$CLAUDE_PROJECT_DIR/.claude/hooks/format.sh\\""}]}]}}\n' > "$P/.claude/settings.json"
  printf '#!/usr/bin/env bash\nexit 0\n' > "$P/.claude/hooks/format.sh"
  printf 'on: push\nconcurrency:\n  group: ci-${{ github.ref }}\n' > "$P/.github/workflows/ci.yml"
  printf 'schema 1\nsize S\nfile docs/RULES.md - docs/RULES.md\n' > "$P/.tadpole-kit.stamp"
  bash "$ROOT/tools/stamp.sh" seal "$P" >/dev/null 2>&1
}

gitify() { # turns the fixture into a repository with one commit
  ( cd "$P" && git init -q -b main . && git add -A \
    && git -c commit.gpgsign=false -c user.name=t -c user.email=t@example.invalid commit -q -m seed ) >/dev/null 2>&1
}

lines() { i=0; while [ "$i" -lt "$2" ]; do echo "- line $i" >> "$1"; i=$((i + 1)); done; }

run() { out="$(bash "$VERIFY" "$@" 2>&1)"; rc=$?; }

report() { # name ok
  if [ "$2" -eq 1 ]; then echo "ok    $1"; else
    echo "FAIL  $1 (exit $rc)"; printf '%s\n' "$out" | sed 's/^/      /'; failed=1
  fi
}

expect_fail() { # name step -> exit 1, that step FAIL, no other FAIL
  run "$P"; ok=1
  [ "$rc" -eq 1 ] || ok=0
  printf '%s\n' "$out" | grep -q "^| $2 | FAIL |" || ok=0
  [ "$(printf '%s\n' "$out" | grep -c '| FAIL |')" -eq 1 ] || ok=0
  report "$1" "$ok"
}

expect_warn() { # name step -> exit 0, that step WARN, no FAIL
  run "$P"; ok=1
  [ "$rc" -eq 0 ] || ok=0
  printf '%s\n' "$out" | grep -q "^| $2 | WARN |" || ok=0
  printf '%s\n' "$out" | grep -q '| FAIL |' && ok=0
  report "$1" "$ok"
}

expect_clean() { # name [extra verify args] -> exit 0, no WARN, no FAIL
  name="$1"; shift
  run "$P" "$@"; ok=1
  [ "$rc" -eq 0 ] || ok=0
  # A machine with no JSON parser reports that as a warning; it says nothing about the fixture.
  printf '%s\n' "$out" | grep -v 'JSON not parsed' | grep -qE '\| (FAIL|WARN) \|' && ok=0
  report "$name" "$ok"
}

fixture; expect_clean "clean fixture passes with no warning"
fixture; gitify; expect_clean "clean fixture passes inside a git repository"

# Each defect, in each folder the kit writes to.
fixture; printf 'Run {{LINT_CMD}} first.\n' >> "$P/AGENTS.md"
expect_fail "placeholder in the root agent file" "Placeholders"
fixture; printf 'run: {{TEST_CMD}} # ${{ github.ref }}\n' >> "$P/.github/workflows/ci.yml"
expect_fail "placeholder beside workflow syntax" "Placeholders"
fixture; mkdir -p "$P/.claude/agents"; printf 'Project: {{PROJECT_NAME}}\n' > "$P/.claude/agents/quality-reviewer.md"
expect_fail "placeholder in an agent file" "Placeholders"
fixture; printf '<!-- TEMPLATE: delete this comment. -->\n' >> "$P/docs/RULES.md"
expect_fail "template header in a doc" "Template headers"
fixture; printf '# TEMPLATE: delete this line.\n' >> "$P/.github/workflows/ci.yml"
expect_fail "template header in a workflow" "Template headers"
fixture; printf -- '- (UI only) Design system in docs/DESIGN.md\n' >> "$P/AGENTS.md"
expect_fail "stack marker" "Markers"
fixture; printf -- '- (M+) Roadmap in docs/ROADMAP.md\n' >> "$P/AGENTS.md"
expect_fail "size marker" "Markers"
fixture; printf '  # (L, when there are user flows) delete this whole job otherwise\n' >> "$P/.github/workflows/ci.yml"
expect_fail "size marker in a workflow comment" "Markers"
fixture; printf '      # (if dependencies) delete this step\n' >> "$P/.github/workflows/ci.yml"
expect_warn "indented condition marker in a workflow is a warning" "Markers"
fixture; printf -- '- (if services) Docker runs the database\n' >> "$P/AGENTS.md"
expect_warn "condition marker is a warning" "Markers"
fixture; printf '(UI only, if a design critic) Run the critique first.\n' >> "$P/docs/RULES.md"
expect_fail "combined UI marker" "Markers"
fixture; printf -- '- [ ] (if roles) A test for the denied path\n' >> "$P/docs/RULES.md"
expect_warn "condition marker after a checkbox is a warning" "Markers"
fixture; printf '# (if a design critic) per-machine config\n.critic/local.json\n' >> "$P/.gitignore"
expect_warn "condition marker left in the ignore file is a warning" "Markers"
fixture; printf 'One thing \xe2\x80\x94 and another.\n' >> "$P/docs/RULES.md"
expect_fail "em dash" "Em dash"
fixture; rm "$P/.claude/hooks/format.sh"
expect_fail "settings name a missing hook" "Settings"
fixture; printf '{"hooks": \n' > "$P/.claude/settings.json"
expect_fail "settings are cut short" "Settings"
fixture; : > "$P/.claude/settings.json"
expect_fail "settings are empty" "Settings"
fixture; rm "$P/.claude/settings.json"
expect_warn "no settings file is a warning" "Settings"
fixture; printf '#!/usr/bin/env bash\nif then fi (\n' > "$P/.claude/hooks/format.sh"
expect_fail "hook does not parse" "Hooks"
fixture; mkdir -p "$P/.claude/rules/web"
if ln -s ../../../docs/concepts/missing.md "$P/.claude/rules/web/missing.md" 2>/dev/null && [ -L "$P/.claude/rules/web/missing.md" ]; then
  expect_fail "broken rule link in a subfolder" "Rule links"
else
  echo "skip  broken rule link (this system cannot create a dangling symlink)"
fi
fixture; lines "$P/AGENTS.md" 70
expect_fail "oversize root agent file" "Size caps"
fixture; lines "$P/docs/RULES.md" 50
expect_fail "oversize rules" "Size caps"
fixture; mkdir -p "$P/my pkg"; printf '# Summary\n' > "$P/my pkg/SUMMARY.md"; lines "$P/my pkg/SUMMARY.md" 60
expect_fail "oversize module summary in a folder with a space" "Size caps"
fixture; mkdir -p "$P/docs/adr"; printf '# 0001\n' > "$P/docs/adr/0001 a choice.md"; lines "$P/docs/adr/0001 a choice.md" 100
expect_warn "oversize decision record is a warning" "Size caps"

fixture; rm "$P/.tadpole-kit.stamp"
expect_warn "no stamp is a warning" "Stamp"
fixture; printf 'schema 1\nsize S\nfile root/AGENTS.template.md - AGENTS.md\n' > "$P/.tadpole-kit.stamp"
expect_fail "stamp left as a draft" "Stamp"
fixture; printf 'size XL\nbogus line\n' >> "$P/.tadpole-kit.stamp"
expect_fail "stamp with lines outside its grammar" "Stamp"
fixture; printf '\n4. One more rule.\n' >> "$P/docs/RULES.md"
expect_warn "a listed file edited after sealing is a warning" "Stamp"

# Things that are not the kit's to judge.
fixture; mkdir -p "$P/src"; printf 'const a = <div style={{color: 1}} />; // {{NOT_OURS}}\n' > "$P/src/app.tsx"
expect_clean "project code with braces is not judged"
fixture; printf 'Templates use Mustache: `Hello {{VISITOR_GREETING}}`. TypeScript (TS) is used. See the PULL_REQUEST_TEMPLATE: it lists steps.\n' >> "$P/README.md"
expect_clean "the project's own braces, abbreviations and wording are not judged"
fixture; mkdir -p "$P/.claude/skills/bootstrap-project/kit/templates"; printf '<!-- TEMPLATE: x -->\n{{PROJECT_NAME}} (UI only)\n' > "$P/.claude/skills/bootstrap-project/kit/templates/AGENTS.md"; printf 'Fill every {{PLACEHOLDER}}.\n' > "$P/.claude/skills/bootstrap-project/SKILL.md"
expect_clean "the kit installed inside the project is not judged"
fixture; mkdir -p "$P/book/src"; printf '[book]\n' > "$P/book/book.toml"; printf '# Summary\n' > "$P/book/src/SUMMARY.md"; lines "$P/book/src/SUMMARY.md" 90
expect_clean "an mdBook table of contents is not a module summary"
fixture; mkdir -p "$P/.venv/lib/pkg"; printf '{{PROJECT_NAME}} \xe2\x80\x94\n' > "$P/.venv/lib/pkg/SUMMARY.md"; printf '.venv/\n' > "$P/.gitignore"; gitify
expect_clean "ignored third-party files are not judged"
fixture; printf 'Old text \xe2\x80\x94 from before.\n' > "$P/README.md"; gitify
base="$(cd "$P" && git rev-parse HEAD)"; printf '# Decisions\n' > "$P/docs/DECISIONS.md"
expect_clean "retrofit: text that was already there is not judged" "$base"
printf 'New {{PROJECT_NAME}}\n' >> "$P/docs/DECISIONS.md"
run "$P" "$base"; ok=1; [ "$rc" -eq 1 ] || ok=0; printf '%s\n' "$out" | grep -q '^| Placeholders | FAIL |' || ok=0
report "retrofit: a file added since the base is judged" "$ok"
( cd "$P" && git add -A ) >/dev/null 2>&1
run "$P" "$base"; ok=1; [ "$rc" -eq 1 ] || ok=0; printf '%s\n' "$out" | grep -q '^| Placeholders | FAIL |' || ok=0
report "retrofit: a staged new file is judged too" "$ok"

# Bad invocations.
run "$WORK/nowhere"; ok=1; [ "$rc" -eq 1 ] || ok=0; report "missing target exits 1" "$ok"
rm -rf "$P"; mkdir -p "$P/src"; echo x > "$P/src/a.txt"
run "$P"; ok=1; [ "$rc" -eq 1 ] || ok=0; report "a folder with no kit files exits 1" "$ok"
fixture; printf 'Run {{LINT_CMD}} first.\n' >> "$P/AGENTS.md"
( cd "$WORK" && CDPATH="$WORK/elsewhere" bash "$VERIFY" p >/dev/null 2>&1 ); rc=$?; out=""; ok=1; [ "$rc" -eq 1 ] || ok=0
report "a relative target is not redirected by CDPATH" "$ok"

if [ "$failed" -eq 0 ]; then echo "verify.test: OK"; fi
exit "$failed"
