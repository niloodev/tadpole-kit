---
name: close-stage
description: Close a roadmap stage after the user validated it - checks, parallel reviewers, fixes, roadmap record and commit. Run it by name with the stage number (/close-stage 4). For a single change outside a stage, use review-change.
argument-hint: "[stage number]"
disable-model-invocation: true
---
<!-- TEMPLATE: project skill that only the user starts (disable-model-invocation). Target: .claude/skills/close-stage/SKILL.md, invoked as /close-stage N. Fill the reviewer list and commands; delete this comment. See handbook/09-development-workflow.md. -->
Close stage $ARGUMENTS of {{PROJECT_NAME}}.

**Validation first**: only run this flow if the user already validated this stage in this conversation (in a browser, on a device, or by running the CLI or API). If they did not, stop and ask for the validation. Do not spend review on a version that will still change. A stage with nothing to observe (docs only) says so and goes on.

## 1. Checks

Run the `verify` skill (every automated check and the consistency pass).
(UI only) Also run `{{E2E_CMD}}` with the app up.
Report each result; never claim a step you did not run.

## 2. Reviewers

Launch NOW, in parallel (in the same message), the agents: {{REVIEWERS}} (e.g. `security-reviewer`, `quality-reviewer`, `a11y-reviewer`, `domain-reviewer`).
In each prompt describe: the stage goal, the changed files (`git diff {{MAIN_BRANCH}}...HEAD --stat` for what is committed, `git diff HEAD --stat` and `git status --short` for what is not), which checks ran and how they ended, the flows and roles involved, and what deserves attention. They start without the context of this conversation.

## 3. Fixes

- Fix every **confirmed** in-scope finding.
- Record out-of-scope or pre-existing findings as follow-ups (ROADMAP history row).
- Re-run the checks from step 1.

## 4. Record

- `docs/ROADMAP.md`: mark the stage done; add a history row with the date, each reviewer verdict and what is pending.
- `docs/DECISIONS.md`: any decision taken during the stage.
- `CHANGELOG.md` `[Unreleased]`: user-visible changes.
- (if the review gate is installed) Then run `bash .claude/hooks/review-gate.sh --mark`, so the gate does not ask for the review that just ran.

## 5. Approval

Show the user the verdicts, the files the fixes touched, the record and the follow-ups, then ask approve / adjust. The earlier validation covered the stage, not the reviewer fixes. **Commit only after an explicit approve.**

## 6. Commit

Conventional Commits on the stage branch (`stage-N-<slug>`), body as bullets ending with a `Docs:` line, no em dash. Do not push or merge unless the user asks. If commit signing times out, leave the changes staged and give the user the exact commit command.

## 7. Summary

Verdicts, what was fixed, what is pending, and the next stage.
(if the project uses PRs) Say that the `pr-review` skill runs on the whole branch before the push that opens a pull request, and before every push that updates it.
