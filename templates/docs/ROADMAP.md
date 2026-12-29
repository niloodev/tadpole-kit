<!-- TEMPLATE: milestones ledger. Target: /docs/ROADMAP.md (read when starting or closing a stage). Delete this comment. -->
# Roadmap

## How a stage closes

1. Scope implemented; lint, typecheck, tests and build green.
   (UI, if a design critic is installed) critique and audit run; clear findings fixed.
2. User validates it (browser, device or CLI). Agent-done but not yet validated = `✅ (validate)`.
3. The user runs `/close-stage N`: checks, reviewers in parallel, confirmed findings fixed, checks re-run.
4. This file updated (status + history row), decisions recorded, commit on the stage branch.

## Stages

| # | Delivery | Acceptance criterion | Status |
|---|---|---|---|
| 0 | Bootstrap: repo, docs, harness, CI | `{{TEST_CMD}}` green on a clean clone | ✅ |
| 1 | {{DELIVERY}} | {{MEASURABLE_CRITERION}} | |

Inserted stages use decimals (e.g. 3.5 "Audit and fixes").

## v1.0.0 acceptance

- [ ] {{CRITERION}}

## History

| Date | Stage | Reviewer verdicts | Pending / follow-ups |
|---|---|---|---|
| {{DATE}} | 0 | bootstrap: checks and `verify.sh` green, no reviewers yet | {{FOLLOW_UP}} |
