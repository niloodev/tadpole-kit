# Checklist: Definition of Done (per change)

Generic version. Each project keeps its own copy in `docs/ARCH.md`. Rationale: [handbook/09-development-workflow.md](../handbook/09-development-workflow.md).

## Code

- [ ] Follows the unit anatomy (folder per unit, barrel, view without behavior)
- [ ] Dependency rule respected; entry layers thin
- [ ] Business rules only in the domain layer; validation with the shared schema
- [ ] No untyped escape hatches, no stray comments, no em dash in generated text

## Tests

- [ ] Every new behavior tested, next to the unit
- [ ] Every permission: allowed-role test and role-below test
- [ ] E2E updated when a user flow changed (functionality only; visuals are human-validated)
- [ ] Lint, format check, typecheck, tests and build green

## Docs (same commit)

- [ ] Concept doc of the area (and its `paths:` globs)
- [ ] `docs/API.md` and the ARCH permission table
- [ ] `docs/DECISIONS.md` for any decision taken
- [ ] `CHANGELOG.md` `[Unreleased]` for user-visible changes
- [ ] `docs/ROADMAP.md` status

## Review

- [ ] (UI, if the project uses a design critic) Design critique run before validation; clear findings fixed
- [ ] User validated the result (UI, CLI output or device)
- [ ] Reviewers run in parallel; confirmed findings fixed; follow-ups recorded
- [ ] Checks re-run after the fixes

## Commit

- [ ] Conventional Commit on a branch, body with a `Docs:` line
- [ ] Before each push that opens or updates a PR: `pr-review` on the whole branch (S: the `AGENTS.md` pre-PR rule), approved findings fixed; docs-only PR may skip, said so
- [ ] No push or merge without the user asking
