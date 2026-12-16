---
name: new-feature
description: End-to-end checklist for adding a feature layer by layer, from data model to clients and docs. Use when implementing any new capability (e.g. "add X", "let <role> do Y", "new endpoint/screen/command for Z").
---
<!-- TEMPLATE: project skill. Target: .claude/skills/new-feature/SKILL.md. Rename layers to match the project (drop the ones that do not exist). Delete this comment. See handbook/08-skills.md. -->
# New feature

Before starting, read `AGENTS.md`, `docs/DOMAIN.md` and the concept docs of the areas involved.
If the feature is listed as out of scope, or contradicts `docs/DECISIONS.md`, **stop and ask**.

Work layer by layer. **Each layer's tests pass before moving to the next.**

1. **Contract / data model**: schema in `{{SHARED_DIR}}` (single source of truth), migration with `{{MIGRATE_CMD}}`.
2. **Service / model**: business rules and unit tests, including role restrictions and edge cases.
3. **Controller**: validate input with the schema, return the envelope, add error codes to the catalog.
4. **Entry** (route, command, tool, event): thin; declare the min role; integration tests for happy path, validation error, allowed role, role below denied.
5. **Parity**: if exposed through a second channel (e.g. MCP, socket, CLI), reuse the same service and assert parity.
6. **Generated clients**: `{{GENERATE_CMD}}`; commit the generated files; never edit them by hand.
7. **UI**: units following the anatomy in `docs/ARCH.md` (view, hook, types, skeleton, test); all states (empty, loading, error, offline).
8. **Docs**: concept doc (widen `paths:` if new files), `docs/API.md` and ARCH permission table, `docs/DECISIONS.md` entry, `CHANGELOG.md` line, roadmap status.
9. **Verify**: run the `verify` skill.
10. **(UI, if a design critic is installed) Design critique**: run its critique and audit on the changed screens, fix clear findings, list the rest for the owner, re-run `verify` if anything changed.
11. **Review and approval**: run the `review-change` skill.
12. **Commit** only after approval, one logical change per commit.
13. **Before a PR**: run the `pr-review` skill on the whole branch. Push or open the PR only when the owner asks.
