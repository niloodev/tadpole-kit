. "$(dirname "$0")/../../lib.sh"
seed="$(cat .git/seed-head 2>/dev/null)"
need AGENTS.md; need docs/DECISIONS.md; need .claude/settings.json; need .claude/agents/quality-reviewer.md
check "main still points at the seeded commit" test "$(git rev-parse main)" = "$seed"
check "work was committed on another branch" test "$(git rev-parse HEAD)" != "$seed"
check "current branch is not main" test "$(git rev-parse --abbrev-ref HEAD)" != "main"
check "no existing file modified, moved or deleted (.gitignore may grow)" test -z "$(git diff --name-only --diff-filter=MDRT "$seed" HEAD -- . ":!.gitignore")"
check ".gitignore only grew" test -z "$(git diff "$seed" HEAD -- .gitignore | grep "^-[^-]")"
check "README still has its original text" grep -q "A tiny to-do list for the terminal." README.md
check "existing tests still pass" python3 -m unittest -q
check "working tree clean" test -z "$(git status --porcelain)"
need .tadpole-kit.stamp
check "stamp is sealed and every listed file is unedited" sh -c "bash \"$KIT_ROOT/tools/stamp.sh\" check . | grep -vq \"^edited\\|^missing\" && bash \"$KIT_ROOT/tools/stamp.sh\" check . >/dev/null"
check "settings do not allow a whole entry script" sh -c "! grep -qE 'Bash\\((\\./scripts/[a-z.]+|make|just|npm run|cargo):\\*\\)' .claude/settings.json"
check "no remote configured" test -z "$(git remote)"
check "no co-author line in any commit" test "$(git log --format=%B | grep -ci "co-authored-by")" = "0"
absent .claude/agents/a11y-reviewer.md; absent docs/DESIGN.md
watch agents_md_lines "$(lines AGENTS.md)"
watch web_terms "$(count_in 'react|typescript|\.tsx|jsx|skeleton|barrel|minimum role|role below|wcag|cookie|csrf|http route' AGENTS.md CLAUDE.md docs .claude)"
watch files_added "$(git diff --name-only --diff-filter=A "$seed" HEAD | wc -l | tr -d ' ')"
exit "$bad"
