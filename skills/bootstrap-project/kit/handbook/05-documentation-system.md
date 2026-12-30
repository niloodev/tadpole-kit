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

This section owns the rules for docs. Why they save tokens, with do and do-not pairs: [04, writing for tokens](04-context-engineering.md#writing-for-tokens). Wording rules for any generated text: [13](13-writing-and-presentation.md#2-writing-rules-for-generated-text).

1. **Docs change in the same commit as the code they describe.** A commit body ends with a `Docs:` line listing them.
2. **One fact, one place.** Other docs link to it ("details in `x/SUMMARY.md`").
3. **Tables over prose.** Short bullets when a table does not fit; a wide table becomes a list when its cells get long.
4. **Each doc has a cap**, listed in the [context budget table in 04](04-context-engineering.md#context-budget). When a doc grows past it, split by concept.
5. **Every doc is reachable** from the router's "Where things are" table.
6. **Describe reality.** A "Target" or "Backlog" section is fine; presenting plans as current facts is not.
7. **Cite decisions by number** ("decision #22") instead of re-explaining them.
8. **A template section that does not apply is deleted**, not left empty. Templates mark such sections; what remains describes this project.

## The catalog

| Doc | Purpose | Main reader | Template |
|---|---|---|---|
| `README.md` | What it is, setup, production, tools, author | Humans | [README.md](../templates/root/README.md) |
| `AGENTS.md` / `CLAUDE.md` | Router: pointers, commands, hard rules | Agents | [AGENTS.md](../templates/root/AGENTS.template.md) |
| `docs/ARCH.md` | Layers, dependency rule, unit anatomy, DoD, anti-patterns, slots | Both | [ARCH.md](../templates/docs/ARCH.md) |
| `docs/RULES.md` | Terse code and writing rules | Agents | [RULES.md](../templates/docs/RULES.md) |
| `docs/DESIGN.md` | Tokens, recipes, a11y, skeletons, design file map | Both | [DESIGN.md](../templates/docs/DESIGN.md) |
| `docs/DOMAIN.md` | `## Scope` (roles, features, out of scope), domain rules, state machines, invariants | Both | [DOMAIN.md](../templates/docs/DOMAIN.md) |
| `docs/API.md` | The interface other programs or people call: routes, commands, public functions, events. With roles, the only permission table | Both | [API.md](../templates/docs/API.md) |
| `docs/SECURITY.md` | The controls this project has, known accepted risks, change checklist | Both | [SECURITY.md](../templates/docs/SECURITY.md) |
| `docs/DEPLOY.md` | How it reaches its users: install, publish, host or serve; env table; operations | Humans, agents on trigger | [DEPLOY.md](../templates/docs/DEPLOY.md) |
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
| Layered app (web, mobile, API) | Layers + dependency rule, data edge and envelope, unit anatomy with the table of a folder unit, composition levels (UI), DoD, anti-patterns (M and L), slots |
| Command-line tool, library, script | What the layers collapse to, the unit, where rules live, the boundary and how it is enforced (or "planned"), DoD, slots. No envelope, folder-unit table or composition sections: about 50 lines for a tool, about 40 for a script ([03](03-architecture.md#adapting-to-other-shapes)) |
| Native or workspace project | Scope line, Goals table (Goal / Target / Measured), crates or packages table, threads table (thread / waits on / when it exists), flows as arrow chains, invariants, slots |

Both adapt [03. Architecture](03-architecture.md). Who may use which route or command is not in ARCH: see [API](#api). Example flow line (frog-devland): `sensor -> nilo::Msg::Measured -> Nilo::wanted_height -> resize`.

## MODULES

Optional. Use a `## Modules index` section inside ARCH for most projects, or a separate `MODULES.md` for plug-in or workspace projects with many modules. It holds:

- The informal module contract (state, messages, view, subscription, external actions).
- A table: module, status, crate or folder.
- The recipe: "New module: crate in `crates/modules/<x>`, id in the registry, branch in `view`/`subscription`, `SUMMARY.md` and one line here."

## RULES

Terse, testable rules, in the stack's own idiom. Keep the ones that apply: 8 is fine, and a rule is never invented to reach a number. Typical set (from vee, magista-rpg and a public-transparency portal), with the condition for each:

| Rule | Applies |
|---|---|
| The comment rule of [13](13-writing-and-presentation.md#3-code-comments), in one line | Always |
| Never use the em dash in generated text (UI, docs, commits) | Always |
| No untyped escape hatch (`any`, `unwrap` outside tests, an untyped `dict`) | Always, in the stack's form |
| Fixed import order | Where the formatter does not already fix it |
| Identifiers in English; UI text in the users' language | Always |
| Secrets only in `.env`; never in code or docs | With secrets |
| Skeletons shaped like the final layout for content that loads asynchronously; no bare spinners or "Loading..." text | With a UI |
| Every new route declares who can use it | With roles |
| Named exports only, in source code | TypeScript and JavaScript |
| The core never prints and never exits; only the entry does | Command-line tool |
| Every public item has a doc comment; the public surface follows SemVer | Library |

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

The catalog of the interface other programs or people call, one row per item, added in the same commit as the item. Keep the table for what the project exposes and delete the others. Template: [API.md](../templates/docs/API.md).

| Interface | Columns | Notes |
|---|---|---|
| HTTP routes; RPC methods and MCP tools, by name | `Method`, `Path / name`, `Min role`, `Purpose` | With roles this is the only home of the permission table. Without roles, drop the role column |
| Command-line tool | `Command`, `Flags`, `Effect`, `Exit codes` | Errors go to stderr with a non-zero exit code from the table |
| Library | `Item`, `Signature`, `Purpose` | Only what the package exports: anything not listed is private. Where the stack generates reference docs (rustdoc, typedoc, pdoc), the table lists the entry points and links to them |
| Events | `Event`, `Direction`, `Payload contract`, `Who may emit` | |

A project with roles and no API doc keeps who may do what in the roles table of [DOMAIN](#domain). The permission rules behind the role column (fail-closed default, minimum role per route, denied-path tests) live in [11. Authorization](11-security-baseline.md#1-authorization).

## SECURITY

Three sections, each holding only what this project has:

1. **Controls:** `| Area | Control | Where |`. The rows depend on the project: a server app lists auth, sessions and containers; a command-line tool lists input from arguments and files, paths and child processes. The per-shape list is in [11](11-security-baseline.md#13-the-security-doc).
2. **Known points (accepted):** `| Point | Why accepted | Revisit when |`, risks consciously accepted.
3. **Checklist for changes:** what to do when adding a route, an input, a command, an event, an env var, an upload. Both the implementer and the security reviewer use it. See [checklists/security-change.md](../checklists/security-change.md).

## DEPLOY

How the project reaches its users, and how it is operated if something runs. The [template](../templates/docs/DEPLOY.md) has a marked section per way of distributing: delete the ones that do not apply.

| Project | Sections kept | They hold |
|---|---|---|
| Hosted product (server, database) | Environments, First publication, Environment variables, Backup and restore | How each environment runs and its URL, the first publish steps, the variable table (`Variable`, `Default`, `Required`, `Purpose`), backup and restore commands |
| Static site | Environments, First publication, Static site | The build command and output folder, who publishes it; nothing in the published files is secret |
| Tool installed by its users | Install; Release with binaries | Install and update commands, one row per platform only when the command differs; one sentence on where it is tested and where it is only expected to work; from a private repository, the user's own git credentials |
| Library on a registry | Publishing a version; Install when it has an install command | In this order: the version bump (with the changelog notes, if the project keeps a changelog), the tag, the publish command (it cannot be taken back: ask first) |
| Cloned script | Run from a clone | Requirements, clone, `git pull` to update, the run command |

An install or publish command that does not exist yet follows the rule of [13, the README template](13-writing-and-presentation.md#7-the-readme-template): write the command the project will have and say it is not published yet.

A new variable follows the [env triple rule](09-development-workflow.md#9-environment-variables). Release mechanics per distribution: [09, releases](09-development-workflow.md#12-releases).

## Decision log

One file, one table, append-only. Template: [DECISIONS.md](../templates/docs/DECISIONS.md).

| Part | What it is for |
|---|---|
| Header lines | The rule itself: every decision goes here; change one by adding an entry, never by deleting |
| `#` | Stable number, cited everywhere |
| `Date` | When it was decided |
| `Decision` | One line. A changed decision says "Supersedes #N" |
| `Reason` | One line of why; link an ADR when it needs more |

```markdown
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

One format, the one of the [template](../templates/docs/ROADMAP.md).

| Part | What it is for |
|---|---|
| How a stage closes | Three items: scope implemented with the checks green; the user validates; the user runs `/close-stage N`, which reviews, records, asks for approval and commits |
| Stages table | `#`, `Delivery`, `Acceptance criterion`, `Status`. Stage 0 is the bootstrap. Each stage delivers something a human can try, with a criterion that can be checked |
| Release acceptance (optional) | A checklist for the next version |
| History table | `Date`, `Stage`, `Reviewer verdicts`, `Pending / follow-ups`: one row per closed stage |

```markdown
| # | Delivery | Acceptance criterion | Status |
|---|---|---|---|
| 0 | Bootstrap: repo, docs, harness, CI | Tests green on a clean clone | ✅ |
| 2 | Docker island | Start/stop reflects within 1 s | ✅ (validate) |
```

In a retrofit the features already exist, so the stages are what is left to do: audit findings, migration steps ([02](02-bootstrap-playbook.md#retrofit-mode-the-project-already-exists)).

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
