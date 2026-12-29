# Checklist: close a stage

Executable version: [templates/claude/skills/close-stage/SKILL.md](../templates/claude/skills/close-stage/SKILL.md). Rationale: [handbook/07-review-agents.md](../handbook/07-review-agents.md) and [handbook/09-development-workflow.md](../handbook/09-development-workflow.md).

1. [ ] **Gate**: the user validated the stage in this conversation (after the optional design critique for UI). If not, stop and ask.
2. [ ] **Checks**: lint, typecheck, tests, build, e2e (UI only, app up). Each reported; none claimed without running.
3. [ ] **Reviewers**: launched in parallel in one message, each briefed (goal, changed files, flows, roles, risks).
4. [ ] **Triage**: confirmed in-scope findings fixed; suspected ones verified or listed; out-of-scope ones become follow-ups.
5. [ ] **Re-check**: step 2 again after the fixes.
6. [ ] **Record**: ROADMAP status + history row (date, verdicts, pending); DECISIONS; CHANGELOG. With the review gate installed, mark the changes as reviewed.
7. [ ] **Approval**: verdicts, fix diff and follow-ups shown; explicit approve from the user (the earlier validation did not cover the reviewer fixes).
8. [ ] **Commit** on the stage branch; no push or merge unless asked.
9. [ ] **Summary** to the user: verdicts, fixes, pending, next stage.
10. [ ] **Before the PR** (after the skill, not part of it): the `pr-review` skill on the whole branch against the base; approved findings fixed; push or open the PR only when asked (and repeat on every update push).
