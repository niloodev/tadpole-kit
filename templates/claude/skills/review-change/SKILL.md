---
name: review-change
description: Review one change with parallel specialist reviewers, fix confirmed findings, prepare the environment and ask the owner for approval. Use after verify passes, before the commit of a feature or fix ("review this", "ready to ship?"). Do not use to close a whole roadmap stage (that is /close-stage).
---
<!-- TEMPLATE: project skill. Target: .claude/skills/review-change/SKILL.md. Fill reviewers, demo accounts and the environment command; delete this comment. See handbook/07-review-agents.md. -->
# Review change

Skip only for docs-only changes, and say that you skipped it.

## 0. Owner validation first

If the change has observable behavior and the owner has not validated it in this conversation (in a browser, on a device, or by running the CLI or API), do not launch reviewers yet. Bring up the environment (`{{ENV_UP_CMD}}`), ask the owner to try it, adjust until they say ok. Review tokens spent on a version that will still change are wasted.
(if a design critic) Run the critique before asking the owner.

## 1. Scope

`git diff {{MAIN_BRANCH}}...HEAD --stat`, `git diff HEAD --stat` and `git status --short`. Write a reviewer brief: goal, files, which checks ran and how they ended, flows, roles involved, risky spots.

## 2. Reviewers in parallel

Launch {{REVIEWERS}} **in one message** (project subagents, or general-purpose agents told to read `.claude/agents/<name>.md`).
Each one gets the brief, works read-only, verifies every finding in the code and returns severity, `file:line`, failure scenario, fix, what is already right, and a `VERDICT:` line.

## 3. Fix

Fix confirmed in-scope findings. Pre-existing or out-of-scope findings become follow-ups. Re-run the `verify` skill.
(if the review gate is installed) Then run `bash .claude/hooks/review-gate.sh --mark`, so the gate does not ask for the review that just ran.

## 4. Environment for the owner

Bring up what the owner needs to try it (`{{ENV_UP_CMD}}`), check health, and keep it running.

## 5. Ask for approval (sign-off after review)

In {{AGENT_LANGUAGE}}, tell the owner:

- what changed, in user terms;
- where to try it and with which demo account ({{DEMO_ACCOUNTS}});
- a short test script, including the edge cases the reviewers raised;
- findings, fixes and follow-ups.

Then ask approve / adjust. **Do not commit or report the change as finished before the owner approves.**

## Next

(if the project uses PRs) After the commit, before any push that opens or updates a PR: the `pr-review` skill.
