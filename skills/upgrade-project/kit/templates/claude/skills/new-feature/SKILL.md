---
name: new-feature
description: Adds a feature layer by layer, from the data model to docs, with tests at each layer, then verify and review. Use when implementing a new capability or changing behavior ("add X", "let <role> do Y", "support Z"). Do not use for docs-only edits, dependency bumps or a bug fix that changes no behavior on purpose.
---
<!-- TEMPLATE: project skill. Target: .claude/skills/new-feature/SKILL.md. Rename the layers to the ones in docs/ARCH.md, delete the lines whose marker does not apply (on a heading, the whole section), then the markers and this comment, and renumber the steps. See handbook/08-skills.md. -->
# New feature

## Read first

`AGENTS.md` and the `## Scope` section of `docs/DOMAIN.md`.
(L, or M with 4+ areas) The concept docs of the areas involved.

## Stop conditions

Stop and ask if the feature is listed as out of scope, contradicts `docs/DECISIONS.md`, or needs a decision nobody made (a new dependency, a new permission, a change of contract).

## Steps

Work layer by layer. **Each layer's tests pass before moving to the next.**

1. **Data and contract**: the types or schema this feature needs, defined once, where `docs/ARCH.md` puts contracts.
2. (if a database) **Migration**: `{{MIGRATE_CMD}}`.
3. **Rules**: the business rules where `docs/ARCH.md` says they live, with unit tests for the rules and their edge cases.
4. (if roles) **Permissions**: who may do it, enforced where the rules live, with a test for an allowed role and one for the role below.
5. **Entry** (route, command, handler, event, exported function): thin; it parses input and delegates. Tests for the happy path and for invalid input.
6. **Parity**, where the same capability is exposed twice (e.g. HTTP and a CLI): the second channel reuses the same code; assert the same input gives the same result.
7. (if generated code) **Generated code**: `{{GENERATE_CMD}}`; commit the result; never edit it by hand.
8. (UI only) **UI**: units following `docs/ARCH.md`; every state designed (empty, loading, error).
9. **Docs**, in the same change: a `docs/DECISIONS.md` entry if a choice was made, a `CHANGELOG.md` line in user terms, and where the project has them `docs/API.md`, the concept doc and the roadmap status.
10. Run the `verify` skill.
11. (if a design critic) Run its critique on the changed screens, fix clear findings, list the rest, and run `verify` again if anything changed.
12. Review, one of two ways. Inside a roadmap stage: stop, ask the owner to validate, and when they are happy they run `/close-stage N`, which reviews, records and commits the whole stage. Outside a stage: run the `review-change` skill.
13. **Commit only after the owner approves.** One logical change per commit.

## Never

- Put a business rule outside the layer `docs/ARCH.md` names for it.
- (if generated code) Edit generated code by hand.
- Commit before approval, or mix a refactor into the feature commit.

## Output

What changed in user terms, the tests added per layer, and the report of `verify` (and of `review-change`, when it ran).

## Next

(if the project uses PRs)

Before a push that opens or updates a pull request: the `pr-review` skill, on the whole branch.
