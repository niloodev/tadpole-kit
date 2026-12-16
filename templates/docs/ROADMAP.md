<!-- TEMPLATE: milestones ledger. Target: /docs/ROADMAP.md (read when starting or closing a stage). Delete this comment. -->
# Roadmap

## How a stage closes

1. Scope implemented; lint, typecheck, tests and build green.
   (UI, if a design critic is installed) critique and audit run; clear findings fixed.
2. User validates it (browser, device or CLI). Agent-done but not yet validated = `✅ (validate)`.
3. `/close-stage`: e2e, reviewers in parallel, confirmed findings fixed, checks re-run.
4. This file updated (status + history row), decisions recorded, commit on the stage branch.

## Stages

| # | Delivery | Acceptance criterion | Status |
|---|---|---|---|
| 0 | Bootstrap: repo, docs, harness, CI | `./scripts/dev.sh test all` green on a clean clone | ✅ |
| 1 | {{DELIVERY}} | {{MEASURABLE_CRITERION}} | ◐ |

Inserted stages use decimals (e.g. 3.5 "Audit and fixes").

## v1.0.0 acceptance

- [ ] {{CRITERION}}

## History

| Date | Stage | Reviewer verdicts | Pending / follow-ups |
|---|---|---|---|
| {{DATE}} | 0 | security: approved · quality: fix -> fixed · docs: approved | {{FOLLOW_UP}} |
