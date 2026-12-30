---
name: verify
description: Runs every automated check and a consistency pass over the diff, then reports pass or fail per step without fixing anything. Use after implementing a change and before review, or when asked "is it green?", "run the checks", "verify". Do not use to review design or correctness (that is review-change).
---
<!-- TEMPLATE: project skill. Target: .claude/skills/verify/SKILL.md. Fill the commands, delete the lines whose marker does not apply (on a heading, the whole section), then the markers and this comment. See handbook/08-skills.md. -->
# Verify

Run every step, even if an earlier one fails, then report. **Never claim success for a step you did not run.**

## 1. Automated checks

| Step | Command |
|---|---|
| Lint | `{{LINT_CMD}}` |
| (if a formatter) Format | `{{FORMAT_CHECK_CMD}}` |
| (if a separate type check) Types | `{{TYPECHECK_CMD}}` |
| Tests | `{{TEST_CMD}}` |
| (if there is something to build) Build | `{{BUILD_CMD}}` |
| (if generated code) Generated artifacts up to date | `{{GENERATE_CMD}} && git diff --exit-code {{GENERATED_PATHS}}` |
| (UI only) E2E, when a user flow changed and the app is up | `{{E2E_CMD}}` |

## 2. Consistency against the diff

Use `git status --short` and `git diff {{MAIN_BRANCH}}...HEAD`:

- Every new behavior has a test.
- (if roles) Every permission has a test for an allowed role and one for the role below.
- No business rules outside the layer `docs/ARCH.md` names for them.
- (if generated code) Generated files regenerated and committed.
- Docs updated in the same change: `docs/DECISIONS.md`, `docs/ROADMAP.md`, `CHANGELOG.md` `[Unreleased]`, and where the project has them `docs/API.md` and the concept doc.
- Language and writing rules from `docs/RULES.md` (no em dash, no comments except doc comments).

## 3. Report

A table `Step | Result (pass / fail / not run) | Note`, then the list of problems.

Do not fix things silently inside this skill; report them so the caller decides.

## Next

The `review-change` skill for a single change. When a roadmap stage is done, the user runs `/close-stage N`.
