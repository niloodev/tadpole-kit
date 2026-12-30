. "$(dirname "$0")/../../lib.sh"
need AGENTS.md; need CLAUDE.md; need README.md; need LICENSE; need CHANGELOG.md; need package.json
for d in ARCH RULES DOMAIN DECISIONS ROADMAP DESIGN SECURITY DEPLOY; do need "docs/$d.md"; done
need .claude/settings.json; need .claude/hooks/format.sh
for a in security quality a11y visual performance; do need ".claude/agents/$a-reviewer.md"; done
for s in new-feature verify review-change; do need ".claude/skills/$s/SKILL.md"; done
if grep -qx 'when prs' .tadpole-kit.stamp 2>/dev/null; then
  need .claude/skills/pr-review/SKILL.md; need .claude/skills/pr-review/references/checklist.md
else
  absent .claude/skills/pr-review
fi
need .github/workflows/ci.yml
need .claude/skills/close-stage/SKILL.md
check "git repository with a first commit" git rev-parse HEAD
check "working tree clean after the commit" test -z "$(git status --porcelain)"
need .tadpole-kit.stamp
check "stamp is sealed and every listed file is as generated" stamp_clean
check "settings do not allow a whole entry point" no_blanket_allow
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
