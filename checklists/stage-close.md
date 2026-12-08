# Checklist: close a stage

Executable version: [templates/claude/commands/close-stage.md](../templates/claude/commands/close-stage.md). Rationale: [handbook/07-review-agents.md](../handbook/07-review-agents.md) and [handbook/09-development-workflow.md](../handbook/09-development-workflow.md).

1. [ ] **Gate**: the user validated the stage in this conversation. If not, stop and ask.
2. [ ] **Checks**: lint, typecheck, tests, build, e2e (app up). Each reported; none claimed without running.
3. [ ] **Reviewers**: launched in parallel in one message, each briefed (goal, changed files, flows, roles, risks).
4. [ ] **Triage**: confirmed in-scope findings fixed; suspected ones verified or listed; out-of-scope ones become follow-ups.
5. [ ] **Re-check**: step 2 again after the fixes.
6. [ ] **Record**: ROADMAP status + history row (date, verdicts, pending); DECISIONS; CHANGELOG.
7. [ ] **Commit** on the stage branch; no push or merge unless asked.
8. [ ] **Summary** to the user: verdicts, fixes, pending, next stage.
