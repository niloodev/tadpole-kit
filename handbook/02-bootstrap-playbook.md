# 02. Bootstrap playbook

This is the step-by-step procedure an agent (or a person) follows to start a project, or to retrofit an existing one, so that it is ready for AI-assisted development from the first commit.

## Contents

- [How to run this playbook](#how-to-run-this-playbook)
- [Sizing: minimal vs full harness](#sizing-minimal-vs-full-harness)
- [Phase 0. Brief and interview](#phase-0-brief-and-interview)
- [Phase 1. Scope and out-of-scope](#phase-1-scope-and-out-of-scope)
- [Phase 2. Seed the decision log](#phase-2-seed-the-decision-log)
- [Phase 3. Adapt the architecture](#phase-3-adapt-the-architecture)
- [Phase 4. Repository skeleton and tooling](#phase-4-repository-skeleton-and-tooling)
- [Phase 5. Agent harness](#phase-5-agent-harness)
- [Phase 6. Documentation set](#phase-6-documentation-set)
- [Phase 7. Roadmap](#phase-7-roadmap)
- [Phase 8. Verify, first commit, publish](#phase-8-verify-first-commit-publish)
- [Retrofit mode: the project already exists](#retrofit-mode-the-project-already-exists)
- [Common mistakes](#common-mistakes)

## How to run this playbook

- Run the phases **in order**. Each phase has exit criteria; do not start the next phase until they hold.
- **Stop and ask** when the brief is ambiguous. Phase 0 is the only phase with a long conversation, and the rest should need few questions.
- Every phase produces **files**, not just decisions in chat. A decision that lives only in a conversation is lost.
- When a phase points to a template, copy it, replace every `{{PLACEHOLDER}}`, and delete sections that do not apply. An empty section is worse than a missing one.
- The executable version of this playbook is the skill at [`.claude/skills/bootstrap-project/SKILL.md`](../.claude/skills/bootstrap-project/SKILL.md). The [bootstrap checklist](../checklists/bootstrap.md) is the one-page gate.

```
0 Brief -> 1 Scope -> 2 Decisions -> 3 Architecture -> 4 Skeleton -> 5 Harness -> 6 Docs -> 7 Roadmap -> 8 Commit
   talk      DOMAIN     DECISIONS       ARCH/RULES       repo+CI      .claude/     docs/      ROADMAP      publish
```

## Sizing: minimal vs full harness

Not every project needs everything. Pick a size in Phase 0 and record it as a decision. **This table is the single source for sizing**: other chapters link here instead of restating it.

| Size | Fits | Shape |
|---|---|---|
| **S** | Solo tool, script, library, CLI | Smallest harness that still keeps decisions and rules on disk |
| **M** | Product with users (one app, maybe API + client) | Full stage loop with reviewers and skills |
| **L** | Multi-app monorepo, or a team | Everything in M plus path-scoped docs and enforced gates |

| Piece | S | M | L |
|---|---|---|---|
| Root `AGENTS.md` + `CLAUDE.md` | Yes (aim for 15-30 lines) | Yes (up to 60 lines) | Yes (up to 60 lines) plus nested `CLAUDE.md` per app (3-6 bullets) |
| `docs/ARCH.md`, `docs/RULES.md` | Short, or as sections inside AGENTS.md | Yes | Yes, with per-app dependency rules |
| `docs/DECISIONS.md` | Yes | Yes | Yes, plus ADR files for measured decisions |
| `docs/DOMAIN.md` (with `## Scope`) | Yes | Yes | Yes |
| `docs/ROADMAP.md` | Optional | Yes | Yes |
| `CHANGELOG.md` | Optional | Yes | Yes |
| `docs/SECURITY.md` | Only if secrets, network or untrusted input | Yes | Yes |
| `docs/DEPLOY.md` | Only if deployed or distributed | If deployed or distributed | If deployed or distributed |
| `docs/DESIGN.md` | Only if UI | If UI | If UI |
| `docs/API.md` | Only if it exposes an interface others consume (public library API, HTTP/RPC, or a CLI with more than ~5 commands); otherwise a Usage section in README | Yes, for every interface (HTTP, RPC, events, CLI) | Yes, for every interface (HTTP, RPC, events, CLI) |
| `.env.example` + env schema | Only if the project reads env vars | Only if the project reads env vars | Only if the project reads env vars |
| Concept docs (path-scoped) | No | Optional (4+ feature areas) | Yes |
| Per-module `SUMMARY.md` | No | Optional | Yes for every package or crate |
| `VALIDATE.md` queue | No | When agents work autonomously | Yes |
| `settings.json` allowlist | Yes | Yes | Yes |
| PostToolUse format hook | Optional | Yes | Yes |
| Stop review gate hook | No | Optional: add it when agents run long autonomous sessions | Yes |
| Reviewer agents | `quality`; add `security` only if the project touches secrets, network or untrusted input | `security` + `quality` always; `a11y`/`visual` if UI; `performance` if budgets; `domain` if business rules; `docs` if docs-heavy | Same as M, usually all that apply |
| Skills and commands | None (the verify checklist may be a section in AGENTS.md; a pre-PR rule line if the project uses PRs) | `new-feature`, `verify`, `review-change`, `pr-review` + `close-stage` command | Same as M plus domain skills |
| CI | Lint + test (+ build) | Lint, format, typecheck, test, build, drift check if generated code | Same as M plus e2e |
| Docker | Only if there is a DB or service | If there is a DB or service | Yes, with profiles |

Size caps for each file live in the [context budget table in 04](04-context-engineering.md#context-budget).

## Phase 0. Brief and interview

**Goal:** understand what is being built, for whom, and under which constraints, well enough to write the scope.

**Inputs:** the user's brief (a message, a doc, a Figma link, an existing repo).

**Steps:**

1. Read everything the user provided. Summarize it back in 5-10 bullets.
2. Ask the questions below that the brief does not already answer. Group them; ask once, not one at a time.
3. Propose a stack if the user left it open. Give one recommendation with a short reason per choice, not a survey.
4. Pick the harness size (**S**, **M** or **L**) from the [sizing table](#sizing-minimal-vs-full-harness). It is recorded as a decision in Phase 2.

**Interview questions:**

| # | Topic | Question | Why it matters |
|---|---|---|---|
| 1 | Product | What is it, in one sentence? What problem does it solve? | Becomes the pitch in README and AGENTS.md |
| 2 | Users and roles | Who uses it? Which roles exist and what can each do? | Drives the permission model and the role hierarchy |
| 3 | Platforms | Web, mobile, desktop, CLI, API, MCP server? Which OSes? | Shapes the layout (single app vs monorepo) |
| 4 | Stack | Hard constraints (language, framework, hosting)? Or should the agent propose? | Fills the technology slot table |
| 5 | Budgets | Any performance, cost or size targets? (RAM, p95, bundle, monthly cost) | Becomes the Goal / Target / Measured table |
| 6 | Language policy | Language of code identifiers, UI text, docs, commits, agent replies? | Goes into RULES.md and AGENTS.md |
| 7 | Data sensitivity | Personal data? Payments? Health? Public records? Legal requirements? | Sets the security baseline and the need for a domain reviewer |
| 8 | Accessibility | Target level (WCAG 2.2 AA is the default)? Specific audiences (older users, low vision)? | Sets a11y tests and the a11y reviewer |
| 9 | Deploy target | Where does it run? (VPS + Docker, serverless, app stores, desktop installer) | Shapes DEPLOY.md, Docker and release workflow |
| 10 | Visibility and license | Public or private repo? License? | LICENSE file, README author block, CI permissions |
| 11 | Design source | Figma, a prototype, a written brief, or "agent designs"? With UI: use a design critic skill (e.g. Impeccable) before human validation? | Decides whether a design-first phase is needed and whether the stage loop has a design critique step ([12](12-design-system.md)) |
| 12 | Integrations | External APIs, official data sources, auth providers? | Becomes `docs/integrations/` and env vars |
| 13 | Out of scope | What should explicitly NOT be built now? | Seeds the out-of-scope list |
| 14 | Review process | Who approves changes? Should the agent ask for approval before each commit? | Shapes the stage loop and the `review-change` skill |

**Outputs:** a confirmed brief (in chat, written to files in Phase 1). Harness size chosen.

**Exit criteria:** the user confirmed the summary; every question is answered or deliberately deferred.

## Phase 1. Scope and out-of-scope

**Goal:** write down what will be built and what will not.

**Inputs:** the confirmed brief.

**Steps:**

1. Open `docs/DOMAIN.md` from the template. Scope always lives in its `## Scope` section. Write the product pitch (one sentence) and status line there.
2. List roles with a hierarchy if one applies (e.g. `STUDENT < PROFESSOR < ADMIN`). Every route or tool will later declare a minimum role.
3. List features grouped by role or area. Keep each to one line.
4. Write the **out-of-scope** list with the guard sentence: "Do not build these without a recorded decision."
5. If the domain has rules (legal requirements, state machines, value invariants), write them in `docs/DOMAIN.md`.

**Outputs:** `docs/DOMAIN.md` with a `## Scope` section (pitch, roles, features, out of scope) plus domain rules; the pitch and out-of-scope list ready for AGENTS.md.

**Templates:** [DOMAIN.md](../templates/docs/DOMAIN.md).

**Exit criteria:** every feature is in scope or out of scope; nothing is "maybe".

## Phase 2. Seed the decision log

**Goal:** record the decisions already made so nobody re-argues them later.

**Steps:**

1. Create `docs/DECISIONS.md` as one numbered table: `| # | Date | Decision | Reason |`.
2. Add the decisions from Phases 0 and 1. Typical first entries:
   - Stack choices (one entry per slot), each with a reason.
   - Harness size (S, M or L) and the reviewer lenses it implies.
   - Language policy.
   - Repo layout (single app vs monorepo, workspace tool).
   - Accessibility target.
   - Hosting and deploy model.
3. For decisions that need measurement (performance budgets, a library chosen after a benchmark), create an ADR file from [adr.md](../templates/docs/adr.md) and link it from the table.

**Outputs:** `docs/DECISIONS.md`, optional `docs/adr/0001-*.md`.

**Templates:** [DECISIONS.md](../templates/docs/DECISIONS.md), [adr.md](../templates/docs/adr.md).

**Exit criteria:** every stack slot has a decision with a reason.

## Phase 3. Adapt the architecture

**Goal:** turn the stack-agnostic architecture into this project's `ARCH.md`.

**Steps:**

1. Read [03. Architecture](03-architecture.md).
2. Copy [ARCH.md](../templates/docs/ARCH.md). Fill in:
   - The layer diagram with real folder names.
   - The dependency rule, and how it is enforced (linter config, compiler setting, grep check).
   - The unit anatomy table with this stack's file suffixes.
   - The result envelope and error catalog format.
   - The contract strategy (shared schema, OpenAPI, typed events).
   - The route/tool permission table header (filled as routes appear).
   - Definition of Done and anti-patterns.
   - The technology slot table.
3. If the project is not UI-shaped (API only, CLI, Rust workspace, mobile), use the matching section in [Adapting to other shapes](03-architecture.md#adapting-to-other-shapes).
4. Copy [RULES.md](../templates/docs/RULES.md): 10-15 terse code rules (comments policy, no `any`, import order, naming, language, writing style).

**Outputs:** `docs/ARCH.md`, `docs/RULES.md`.

**Templates:** [ARCH.md](../templates/docs/ARCH.md), [RULES.md](../templates/docs/RULES.md).

**Exit criteria:** an agent could create a new unit from ARCH.md alone, without asking where it goes.

## Phase 4. Repository skeleton and tooling

**Goal:** a repo where `lint`, `format:check`, `typecheck`, `test` and `build` all run green on an empty skeleton.

**Steps:**

1. `git init -b main`. Add `.editorconfig`, `.gitattributes` (`* text=auto eol=lf`), `.gitignore` (include `.env`, `.claude/settings.local.json`, build output).
2. Create the folder skeleton from ARCH.md. Use placeholder files only where a tool needs them; do not create empty abstractions.
3. Set up the toolchain: formatter, linter (with layer rules), type checker, test runner, e2e runner if there is a UI. Pin the runtime version (`.nvmrc`, `rust-toolchain.toml`, `.python-version`, `go.mod`).
4. Create **one entry point** for every command: root package scripts, a `Makefile`, `justfile` or `scripts/dev.sh`. Agents and humans use the same commands.
5. If there is a database or service, add `docker-compose.yml` with services bound to `127.0.0.1`, non-default host ports, and profiles for test/e2e.
6. If the project reads env vars, add `.env.example` with every variable commented, including how to generate secrets, and a fail-fast env schema in the code.
7. Add CI from [ci.yml](../templates/github/workflows/ci.yml) with the jobs the [sizing table](#sizing-minimal-vs-full-harness) gives this size (S: lint + test + build; M: plus format, typecheck, drift check if generated code; L: plus e2e).
8. Add one trivial test per layer so the runners are proven to work.

**Outputs:** the skeleton, configs, CI workflow, entry point script, `.env.example` (if env vars).

**Templates:** [root/](../templates/root/AGENTS.md) (editorconfig, gitattributes, gitignore snippet, env.example), [ci.yml](../templates/github/workflows/ci.yml).

**Read:** [09](09-development-workflow.md), [10](10-quality-and-testing.md), [11](11-security-baseline.md).

**Exit criteria:** every check command passes locally; the commands are listed in one place.

## Phase 5. Agent harness

**Goal:** the agent files, permissions, hooks, reviewers and skills that make the workflow automatic.

**Steps:**

1. Write `AGENTS.md` from [the template](../templates/root/AGENTS.md): pitch, status, "Where things are" table, layout, commands, workflow, hard rules, out-of-scope. Keep it a router.
2. Write `CLAUDE.md` as `@AGENTS.md` plus `@` imports of the always-loaded core (ARCH, RULES, and DESIGN if there is UI). See [04](04-context-engineering.md).
3. Add `.claude/settings.json` from [the template](../templates/claude/settings.json): allow the entry point scripts and read-only git/docker. No absolute paths.
4. Add hooks:
   - PostToolUse format hook from [format.sh](../templates/claude/hooks/format.sh): sizes M and L; optional for S. Never blocks.
   - Stop review gate from [review-gate.sh](../templates/claude/hooks/review-gate.sh): size L always; size M when agents run long autonomous sessions; never for S. Without the gate, also remove the `review-gate.sh --mark` entry from the allowlist.
5. Add reviewer agents for the lenses the [sizing table](#sizing-minimal-vs-full-harness) gives this size, starting from [security-reviewer.md](../templates/claude/agents/security-reviewer.md) and its siblings. Fill each one's "mandatory context" with this project's docs.
6. Size M and L: add the skills `new-feature`, `verify`, `review-change` and `pr-review` (start from [new-feature](../templates/claude/skills/new-feature/SKILL.md) and [pr-review](../templates/claude/skills/pr-review/SKILL.md)) and the stage-closing command from [close-stage.md](../templates/claude/commands/close-stage.md). Size S: skip skills; put a short "Verify" checklist section in AGENTS.md instead (plus the pre-PR rule line if the project uses PRs).
7. UI projects, if the user chose a design critic in phase 0: ask before installing it (e.g. Impeccable, project scope, pinned version), record the choice in `docs/DECISIONS.md`, fill `{{DESIGN_CRITIC}}` (e.g. `impeccable`) in the `AGENTS.md` workflow and keep the critic line of the gitignore snippet. Without a critic, delete both. See [08](08-skills.md#15-third-party-skills).
8. Size L: add path-scoped concept docs (Phase 6) and CI e2e.
9. Write nested `CLAUDE.md` files (3-6 bullets) in each app folder of a monorepo.

**Outputs:** `AGENTS.md`, `CLAUDE.md`, `.claude/settings.json`, `.claude/hooks/*`, `.claude/agents/*`, `.claude/skills/*`, `.claude/commands/*`.

**Read:** [06](06-agent-harness.md), [07](07-review-agents.md), [08](08-skills.md).

**Exit criteria:** `jq . .claude/settings.json` passes; hook scripts pass `bash -n`. If the Stop gate is installed, its test passes ([06](06-agent-harness.md#stop-the-review-gate)).

## Phase 6. Documentation set

**Goal:** the minimum set of docs for this project's size, each within its cap.

**Steps:**

1. Choose docs from the [catalog in 05](05-documentation-system.md#the-catalog) based on the size.
2. Copy and fill the docs the [sizing table](#sizing-minimal-vs-full-harness) gives this size: SECURITY (controls plus change checklist), DEPLOY (dev, prod, env table, backup), API (interface, minimum role, purpose), DESIGN, CHANGELOG with an `[Unreleased]` section.
3. For products with several feature areas, create the concept index and the first concept docs with `paths:` frontmatter and `.claude/rules/` symlinks ([04](04-context-engineering.md#path-scoped-concept-docs)).
4. For workspaces, add a `SUMMARY.md` per package from [module-SUMMARY.md](../templates/docs/module-SUMMARY.md).
5. Fill the "Where things are" table in AGENTS.md so every doc is reachable.

**Outputs:** `docs/*`, `CHANGELOG.md`, `.claude/rules/*` symlinks.

**Templates:** everything under [templates/docs/](../templates/docs/ARCH.md).

**Exit criteria:** every doc is linked from AGENTS.md; no doc repeats another; measure the always-loaded size ([04](04-context-engineering.md#measuring-context-size)).

## Phase 7. Roadmap

**Goal:** a numbered list of milestones, each with acceptance criteria.

**Steps:**

1. Copy [ROADMAP.md](../templates/docs/ROADMAP.md) (sizes M and L; optional for S, which may skip this phase).
2. Milestone 0 is always **Bootstrap**: git, docs, harness, CI green. It is done at the end of this playbook.
3. Split the scope into milestones that each deliver something a human can try. Each row has: number, delivery, acceptance criterion, status.
4. Add the closing rule at the top: "Each milestone ends with checks green, design critique (UI, optional), human validation, review, docs updated and a commit."
5. Leave room for inserted milestones (7.5, 7.6) for audits and fixes found later.

**Outputs:** `docs/ROADMAP.md`.

**Exit criteria:** every in-scope feature belongs to a milestone; every milestone has a testable criterion.

## Phase 8. Verify, first commit, publish

**Goal:** a clean first commit and, if wanted, a published repo.

**Steps:**

1. Run every check. Report as a pass/fail table. Do not claim a step you did not run.
2. Run the [bootstrap checklist](../checklists/bootstrap.md).
3. Write the README from [the template](../templates/root/README.md) and the LICENSE.
4. Commit with Conventional Commits, e.g. `chore: bootstrap repository` with a body listing what was created. Add the agent co-author trailer if your policy uses one.
5. **Ask before publishing.** Creating a remote repo and pushing is outward-facing. When approved:
   ```bash
   gh repo create {{OWNER}}/{{REPO}} --{{VISIBILITY}} --source . --push \
     --description "{{ONE_SENTENCE}}. ~ {{STACK_LIST}}"
   ```
6. Mark milestone 0 as done in the roadmap (size S without a ROADMAP: confirm the decisions are recorded and the Verify section is green).

**Exit criteria:** CI is green on the remote (if published); milestone 0 is checked off in ROADMAP (size S without a ROADMAP: decisions recorded and Verify green).

## Retrofit mode: the project already exists

Apply the playbook to an existing repo without a rewrite. Order matters: start with the changes that cost the least and give the most.

| Step | Do | Cost | Payoff |
|---|---|---|---|
| 1 | Read the repo: README, manifests, folder tree, git log. Write a 10-line summary and confirm it. | Low | Shared understanding |
| 2 | Write a router `AGENTS.md` + `CLAUDE.md` (`@AGENTS.md`) with commands and a "Where things are" table pointing to existing docs. | Low | Immediate token savings |
| 3 | Add `.claude/settings.json` allowlist; gitignore `settings.local.json`; remove any committed local settings with absolute paths. | Low | Fewer prompts, safer |
| 4 | Create `docs/DECISIONS.md` and backfill the 5-10 decisions everyone already relies on. | Low | Stops re-arguing |
| 5 | Add the reviewer agents the [sizing table](#sizing-minimal-vs-full-harness) gives this size, plus a `verify` skill (M and L; S: a Verify section in AGENTS.md). Run them once on the whole repo as an audit; record findings as a roadmap milestone ("N.5 Audit and fixes"). | Medium | Finds existing issues |
| 6 | Write `ARCH.md` describing the architecture **as it is**, with a "Target" section for where it should go. Do not move files yet. | Medium | Agents stop adding inconsistency |
| 7 | Enforce one boundary in the linter (the most violated one). Fix violations in a dedicated commit. | Medium | The rule holds from now on |
| 8 | Split a large always-loaded doc into concept docs loaded on demand. Measure before and after. | Medium | Large token savings |
| 9 | Add the format hook (M and L; optional for S) and the Stop review gate (L; M with long autonomous sessions; never S). | Low | The process runs without anyone remembering it |
| 10 | Migrate folders toward the target architecture area by area, each in its own stage. | High | Long-term consistency |

Rules for retrofit:

- Never mix a structural migration with a feature change in one commit.
- Describe reality first, then the target. A doc that describes an architecture the code does not follow misleads every agent that reads it.
- Keep the existing commit convention if there is one. Fix inconsistencies (e.g. `feature:` vs `feat:`) going forward and record the choice as a decision.

## Common mistakes

| Mistake | Fix |
|---|---|
| Writing a 500-line CLAUDE.md on day one | Router file plus docs; see [04](04-context-engineering.md) |
| Adding every reviewer lens to a 200-line script | Use the sizing table |
| Decisions agreed in chat but never written | Phase 2 produces a file |
| Empty template sections left in place | Delete sections that do not apply |
| Publishing without asking | Phase 8 step 5 is a gate |
| Committing `.claude/settings.local.json` | Gitignore it in Phase 4 |
| Architecture doc copied from another project unchanged | Adapt it: real folder names, real enforcement |
| No trivial test per layer | The first real test then fails for setup reasons, not code reasons |

## Related

- [00. Index](00-index.md) (phase matrix)
- [03. Architecture](03-architecture.md)
- [05. Documentation system](05-documentation-system.md)
- [06. Agent harness](06-agent-harness.md)
- [09. Development workflow](09-development-workflow.md)
- [Bootstrap checklist](../checklists/bootstrap.md)
- [Bootstrap skill](../.claude/skills/bootstrap-project/SKILL.md)
