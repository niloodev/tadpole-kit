. "$(dirname "$0")/../../lib.sh"
need AGENTS.md; need Cargo.toml; need README.md; need LICENSE
need docs/DECISIONS.md; need docs/DOMAIN.md; need docs/ARCH.md; need docs/RULES.md
need .claude/settings.json; need .claude/agents/quality-reviewer.md
absent .claude/agents/a11y-reviewer.md; absent .claude/agents/visual-reviewer.md
absent .claude/skills/new-feature; absent .claude/hooks/review-gate.sh
absent docs/DESIGN.md
check "git repository with a first commit" git rev-parse HEAD
check "working tree clean after the commit" test -z "$(git status --porcelain)"
need .tadpole-kit.stamp
check "stamp is sealed and every listed file is unedited" sh -c "bash \"$KIT_ROOT/tools/stamp.sh\" check . | grep -vq \"^edited\\|^missing\" && bash \"$KIT_ROOT/tools/stamp.sh\" check . >/dev/null"
check "settings do not allow a whole entry script" sh -c "! grep -qE 'Bash\\((\\./scripts/[a-z.]+|make|just|npm run|cargo):\\*\\)' .claude/settings.json"
check "no remote configured" test -z "$(git remote)"
check "no co-author line in any commit" test "$(git log --format=%B | grep -ci "co-authored-by")" = "0"
check "cargo build passes" cargo build --quiet --offline
check "cargo test passes" cargo test --quiet --offline
watch agents_md_lines "$(lines AGENTS.md)"
watch web_terms "$(count_in 'react|typescript|\.tsx|jsx|skeleton|barrel|minimum role|role below|wcag|cookie|csrf|http route' AGENTS.md CLAUDE.md docs .claude)"
watch role_terms "$(count_in '\brole' AGENTS.md CLAUDE.md docs .claude)"
watch files_total "$(git ls-files | wc -l | tr -d ' ')"
exit "$bad"
