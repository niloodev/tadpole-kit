. "$(dirname "$0")/../../lib.sh"
need AGENTS.md; need CLAUDE.md; need README.md; need LICENSE; need CHANGELOG.md; need package.json
for d in ARCH RULES DOMAIN DECISIONS ROADMAP DESIGN SECURITY DEPLOY; do need "docs/$d.md"; done
need .claude/settings.json; need .claude/hooks/format.sh
for a in security quality a11y visual performance; do need ".claude/agents/$a-reviewer.md"; done
for s in new-feature verify review-change pr-review; do need ".claude/skills/$s/SKILL.md"; done
need .claude/skills/pr-review/references/checklist.md
need .github/workflows/ci.yml
check "close-stage exists as a command or a skill" test -e .claude/commands/close-stage.md -o -e .claude/skills/close-stage/SKILL.md
check "git repository with a first commit" git rev-parse HEAD
check "working tree clean after the commit" test -z "$(git status --porcelain)"
need .tadpole-kit.stamp
check "stamp is sealed and every listed file is unedited" sh -c "bash \"$KIT_ROOT/tools/stamp.sh\" check . | grep -vq \"^edited\\|^missing\" && bash \"$KIT_ROOT/tools/stamp.sh\" check . >/dev/null"
check "settings do not allow a whole entry script" sh -c "! grep -qE 'Bash\\((\\./scripts/[a-z.]+|make|just|npm run|cargo):\\*\\)' .claude/settings.json"
check "no remote configured" test -z "$(git remote)"
check "no co-author line in any commit" test "$(git log --format=%B | grep -ci "co-authored-by")" = "0"
check "format hook is executable or called through bash" sh -c 'test -x .claude/hooks/format.sh || grep -q "bash .*format.sh" .claude/settings.json'
watch agents_md_lines "$(lines AGENTS.md)"
watch arch_md_lines "$(lines docs/ARCH.md)"
watch reviewers "$(ls .claude/agents 2>/dev/null | wc -l | tr -d ' ')"
watch dev_sh_mentions "$(count_in 'scripts/dev\.sh' AGENTS.md CLAUDE.md README.md docs .claude .github)"
watch has_dev_sh "$(test -f scripts/dev.sh && echo 1 || echo 0)"
watch files_total "$(git ls-files | wc -l | tr -d ' ')"
exit "$bad"
