# Checklist: Definition of Done (per change)

Generic version. Each project keeps its own copy in `docs/ARCH.md`. Rationale: [handbook/09-development-workflow.md](../handbook/09-development-workflow.md).

## Code

- [ ] Follows the unit anatomy of `docs/ARCH.md` (web: folder per unit, barrel, view without behavior; elsewhere: the stack's own unit, reached through its public surface)
- [ ] Dependency rule respected; entry layers thin
- [ ] Business rules only in the service layer (or shared pure functions); validation with the shared schema
- [ ] No untyped escape hatches, no stray comments, no em dash in generated text

## Tests

- [ ] Every new behavior tested, where the stack's convention puts tests
- [ ] The [tests that must always exist](../handbook/10-quality-and-testing.md#2-tests-that-must-always-exist) whose condition holds
- [ ] With a UI: E2E updated when a user flow changed (functionality only; visuals are human-validated). Command-line tool: exit code, stdout and stderr asserted for the changed command
- [ ] [The checks](../handbook/09-development-workflow.md#the-checks) green

## Docs (same commit)

- [ ] In a project that uses concept docs (size L, or M with 4 or more feature areas): the concept doc of the area and its `paths:` globs
- [ ] `docs/API.md` when the interface changed (route, command, public function, event). With roles it is the only permission table (with roles and no API doc: the roles table of `docs/DOMAIN.md`)
- [ ] `docs/DECISIONS.md` for any decision taken
- [ ] `CHANGELOG.md` `[Unreleased]` for user-visible changes
- [ ] `docs/ROADMAP.md` status

## Review

- [ ] (UI, if the project uses a design critic) Design critique run before validation; clear findings fixed
- [ ] User validated the observable behavior (browser, device, or running the CLI or API); with a UI, also the look
- [ ] Reviewers run in parallel; confirmed findings fixed; follow-ups recorded
- [ ] The checks re-run after the fixes; user approved before the commit (the project's commit rule)

## Commit

- [ ] Conventional Commit on a branch, body with a `Docs:` line
- [ ] Before each push that opens or updates a PR: `pr-review` on the whole branch (S: the `AGENTS.md` pre-PR rule), approved findings fixed; docs-only PR may skip, said so
- [ ] No push or merge without the user asking
