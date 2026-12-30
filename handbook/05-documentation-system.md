# 05. Documentation system

Which documents a project has, what each one holds, who reads it, and how big it may get. Plus the rules that keep the set current.

## Contents

- [Rules for every doc](#rules-for-every-doc)
- [The catalog](#the-catalog)
- [Choosing the set by project size](#choosing-the-set-by-project-size)
- [ARCH](#arch)
- [MODULES](#modules)
- [RULES](#rules)
- [DOMAIN](#domain)
- [API](#api)
- [SECURITY](#security)
- [DEPLOY](#deploy)
- [Decision log](#decision-log)
- [ADR files](#adr-files)
- [Roadmap](#roadmap)
- [CHANGELOG](#changelog)
- [VALIDATE queue](#validate-queue)
- [Demo script guarded by e2e](#demo-script-guarded-by-e2e)
- [Integration and reference docs](#integration-and-reference-docs)
- [Humans vs agents](#humans-vs-agents)

## Rules for every doc

1. **Docs change in the same commit as the code they describe.** A commit body ends with a `Docs:` line listing them.
2. **One fact, one place.** Other docs link to it.
3. **Tables over prose.** Short bullets when a table does not fit.
4. **Each doc has a cap**, listed in the [context budget table in 04](04-context-engineering.md#context-budget). When a doc grows past it, split by concept.
5. **Every doc is reachable** from the router's "Where things are" table.
6. **Describe reality.** A "Target" or "Backlog" section is fine; presenting plans as current facts is not.
7. **Cite decisions by number** ("decision #22") instead of re-explaining them.

## The catalog

| Doc | Purpose | Main reader | Template |
|---|---|---|---|
| `README.md` | What it is, setup, production, tools, author | Humans | [README.md](../templates/root/README.md) |
| `AGENTS.md` / `CLAUDE.md` | Router: pointers, commands, hard rules | Agents | [AGENTS.md](../templates/root/AGENTS.template.md) |
| `docs/ARCH.md` | Layers, dependency rule, unit anatomy, DoD, anti-patterns, slots | Both | [ARCH.md](../templates/docs/ARCH.md) |
| `docs/RULES.md` | Terse code and writing rules | Agents | [RULES.md](../templates/docs/RULES.md) |
| `docs/DESIGN.md` | Tokens, recipes, a11y, skeletons, design file map | Both | [DESIGN.md](../templates/docs/DESIGN.md) |
| `docs/DOMAIN.md` | `## Scope` (roles, features, out of scope), domain rules, state machines, invariants | Both | [DOMAIN.md](../templates/docs/DOMAIN.md) |
| `docs/API.md` | Routes, tools and events with minimum role: the only permission table | Both | [API.md](../templates/docs/API.md) |
| `docs/SECURITY.md` | Controls, known accepted risks, change checklist | Both | [SECURITY.md](../templates/docs/SECURITY.md) |
| `docs/DEPLOY.md` | Dev, prod, env table, backup, scaling | Humans, agents on trigger | [DEPLOY.md](../templates/docs/DEPLOY.md) |
| `docs/DECISIONS.md` | Append-only numbered decision log | Both | [DECISIONS.md](../templates/docs/DECISIONS.md) |
| `docs/adr/NNNN-slug.md` | Decisions that need measurement or a long argument | Both | [adr.md](../templates/docs/adr.md) |
| `docs/ROADMAP.md` | Stages, acceptance criteria, history | Both | [ROADMAP.md](../templates/docs/ROADMAP.md) |
| `CHANGELOG.md` | User-visible changes per version | Humans | [CHANGELOG.md](../templates/docs/CHANGELOG.md) |
| `docs/VALIDATE.md` | What a human must check in the running app | Humans | [VALIDATE.md](../templates/docs/VALIDATE.md) |
| `docs/concepts/*.md` | One feature area: rules, implementation, design | Agents (path-scoped) | [concept.md](../templates/docs/concept.md) |
| `<package>/SUMMARY.md` | One package or crate: API, state, invariants | Agents | [module-SUMMARY.md](../templates/docs/module-SUMMARY.md) |
| `## Modules index` in ARCH, or `MODULES.md` | Module contract, index and "new module" recipe | Both | Optional section in [ARCH.md](../templates/docs/ARCH.md) |

## Choosing the set by project size

Which docs exist depends on the harness size (S, M or L). [`templates/manifest.tsv`](../templates/manifest.tsv) is the single source for which docs each size gets ([sizing in 02](02-bootstrap-playbook.md#sizing-minimal-vs-full-harness) covers the rest); caps are in the [context budget table in 04](04-context-engineering.md#context-budget).

## ARCH

One file for every project: `docs/ARCH.md`. Its sections depend on the project.

| Project | Sections |
|---|---|
| Layered app (web, mobile, API) | Layers + dependency rule, data edge and envelope, unit anatomy table, composition levels (UI), DoD, anti-patterns, slots |
| Native or workspace project | Scope line, Goals table (Goal / Target / Measured), crates or packages table, threads table (thread / waits on / when it exists), flows as arrow chains, invariants, slots |

Both adapt [03. Architecture](03-architecture.md). Who may use which route or command is not in ARCH: see [API](#api). Example flow line (frog-devland): `sensor -> nilo::Msg::Measured -> Nilo::wanted_height -> resize`.

## MODULES

Optional. Use a `## Modules index` section inside ARCH for most projects, or a separate `MODULES.md` for plug-in or workspace projects with many modules. It holds:

- The informal module contract (state, messages, view, subscription, external actions).
- A table: module, status, crate or folder.
- The recipe: "New module: crate in `crates/modules/<x>`, id in the registry, branch in `view`/`subscription`, `SUMMARY.md` and one line here."

## RULES

10-15 terse, testable rules. Typical set (from vee, magista-rpg and a public-transparency portal):

- No code comments except doc comments (JSDoc, `///`, docstrings) on public API.
- Never use the em dash in generated text (UI, docs, commits).
- No `any` (or the stack's equivalent escape hatch).
- Fixed import order.
- Identifiers in English; UI text in the users' language.
- Secrets only in `.env`; never in code or docs.
- Skeletons shaped like the final layout; no bare spinners or "Loading..." text.
- Every new route declares who can use it.
- Named exports only.

## DOMAIN

Holds the rules that do not come from engineering:

- Roles and hierarchy.
- Domain vocabulary (the terms the UI must use, and terms it must avoid).
- State machines with entry requirements per state.
- Value invariants (e.g. `authorized >= released >= committed >= paid`).
- External requirements (regulations, required fields mapped to columns).
- `## Scope`: roles, features, out of scope (the pitch lives in the root agent file and the README). **Scope always lives here**, never in a separate scope file.

A domain reviewer checks the diff against this doc ([07](07-review-agents.md)).

## API

One table, one row per route: `| Method | Path | Min role | Purpose |`. Every new route adds a row in the same commit. This is the only home of the permission table; a project with roles and no API doc keeps who may do what in the roles table of [DOMAIN](#domain). The example table and the permission rules behind it (fail-closed default, minimum role per route, denied-path tests) live in [11. Authorization](11-security-baseline.md#1-authorization).

Add sections for realtime events (event, direction, payload schema, who may emit) and MCP or RPC tools (tool, min role, maps to service).

## SECURITY

Three sections:

1. **Controls:** `| Area | Control | Where |`.
2. **Known points (accepted):** risks consciously accepted, with the decision number.
3. **Checklist for changes:** what to do when adding a route, an input, an event, an env var, an upload. Both the implementer and the security reviewer use it. See [11](11-security-baseline.md) and [checklists/security-change.md](../checklists/security-change.md).

## DEPLOY

Dev setup, production setup, first publication, env var table (`| Variable | Default | Required in prod | Purpose |`), backup and restore, scaling notes, cache purge. A new variable follows the [env triple rule](09-development-workflow.md#9-environment-variables).

## Decision log

One file, one table, append-only:

```markdown
# Decisions

Every product or architecture decision goes here with its date and reason.
To change a decision, add a new entry that supersedes the old one; do not delete history.

| # | Date | Decision | Reason |
|---|---|---|---|
| 1 | 2026-03-02 | Monorepo with backend/, app/, web/ | One repo, one CI, shared docs |
| 16 | 2026-04-10 | Uploads go to S3-compatible storage | Container disk is ephemeral |
| 52 | 2026-09-01 | Uploads limited to images; supersedes #16 (upload part) | PDFs were never used |
```

- Number every entry; never renumber.
- Append-only. To change a decision, add an entry that says "Supersedes #N". The only edit allowed to an old row is adding "(superseded by #M)".
- Cite numbers everywhere: code (rarely), docs, CHANGELOG, `.env.example`, reviewer prompts.

Origin: a gym-management monorepo (61 entries in one table).

## ADR files

Use a separate file when a decision needs measurement, a risk table or a long argument.

```markdown
# 0001. Native renderer instead of a web view

Status: **accepted** · 2026-10-02 (budget revised by 0003)

## Decision
## Measurement      | Stage | RAM idle | CPU idle |
## Why
## Risks            | Risk | Mitigation |
## Exceptions       | Exception | Why it is allowed |   (e.g. the only allowed polling timer)
```

ADRs can also record **pivots**: a Before / Now table and a "Removed" list ("deleted, not disabled"). The exceptions table is the only place where a banned pattern (polling, shelling out) may be justified, and reviewers check it. Origin: frog-devland (ADR 0001 budget with benchmark tables, ADR 0002 scope pivot and timer exception).

## Roadmap

One format, the one of the [template](../templates/docs/ROADMAP.md), which carries the three items of "How a stage closes":

```markdown
# Roadmap

## How a stage closes
1. Scope implemented, the checks green.
2. The user validates it.
3. The user runs `/close-stage N`, which runs the checks and the reviewers, fixes confirmed findings,
   records the stage in the roadmap, the decision log and the changelog, asks for approval and commits.

## Stages
| # | Delivery | Acceptance criterion | Status |
|---|---|---|---|
| 0 | Bootstrap: repo, docs, harness, CI | Tests green on a clean clone | ✅ |
| 1 | System island | Data matches the OS task manager | ✅ |
| 2 | Docker island | Start/stop reflects within 1 s | ✅ (validate) |
| 2.5 | Audit and fixes | All high findings closed | ◐ |

## v1.0.0 acceptance
- [ ] ...

## History
| Date | Stage | Reviewer verdicts | Pending / follow-ups |
|---|---|---|---|
| 2026-11-02 | 2 | security: fix -> fixed · a11y: approved · domain: approved | contrast in high-contrast mode |
```

- Status symbols and numbering conventions: [09, Roadmap and stages](09-development-workflow.md#2-roadmap-and-stages).
- The history table records each reviewer's verdict per stage. It is the audit trail.

Origin: frog-devland (acceptance criteria, "✅ (validate)"), a gym-management monorepo (decimal inserts), a public-transparency portal (history table with verdicts).

## CHANGELOG

Keep a Changelog format with SemVer. `[Unreleased]` at the top. Entries are written in user terms, include API changes, and cite decisions ("Decision #52"). Updated in the same commit as the change.

## VALIDATE queue

When agents work autonomously, they cannot judge visuals or feel. They collect what a human must check:

```markdown
# Validate

## 2026-11-14 · Stage 3 (round 2)
- [ ] Docker island: stopping a container updates the row within 1 s
- [ ] Light theme: badge text readable on accent background
- [ ] ~~Hover color on rows~~ (replaced in round 3)

Changes to your environment: edited `config.toml` (backup: `config.toml.bak-islands`).
```

- Dated sections, newest first.
- Superseded items struck through with a note.
- **Disclose every change made to the user's real environment** and where the backup is.
- Old scope moves under a "History" divider.

Origin: frog-devland (`docs/VALIDAR.md`, 248 lines over seven stages).

## Demo script guarded by e2e

If the product is demoed, write the demo as a timed script (`docs/DEMO.md`) and add an e2e spec that walks the same steps. The demo then never breaks unnoticed. Origin: a public-transparency portal ("so the rehearsal never breaks").

## Integration and reference docs

- `docs/integrations/<service>.md`: contract, auth, rate limits, failure modes, a sample payload.
- `docs/references/<product>.md`: a competitor or inspiration, labeled "reference only".
- An external contract to hand to a third party is a doc too: versioned, in the repo.

## Humans vs agents

| Audience | Language | Docs |
|---|---|---|
| Public / humans | Usually English | README, CHANGELOG, LICENSE |
| Agents and the team | The team's language (record it as a decision) | AGENTS.md, docs/*, concept docs, agents, skills |

Whatever the split, write it down in the router so agents answer and write in the right language. See [13](13-writing-and-presentation.md).

## Related

- [04. Context engineering](04-context-engineering.md)
- [07. Review agents](07-review-agents.md) (docs reviewer)
- [09. Development workflow](09-development-workflow.md)
- [13. Writing and presentation](13-writing-and-presentation.md)
- [templates/docs/DECISIONS.md](../templates/docs/DECISIONS.md)
- [templates/docs/ROADMAP.md](../templates/docs/ROADMAP.md)
- [templates/docs/VALIDATE.md](../templates/docs/VALIDATE.md)
- [checklists/stage-close.md](../checklists/stage-close.md)
