# 00. Index

This page maps the handbook: what each chapter covers, which order to read them in, and where each bootstrap phase is written.

## Contents

- [How to use this handbook](#how-to-use-this-handbook)
- [Chapter map](#chapter-map)
- [Reading paths](#reading-paths)
- [Phase matrix](#phase-matrix)
- [Repository layout](#repository-layout)
- [Glossary](#glossary)

## How to use this handbook

The handbook does not depend on any technology. It tells you how to start a project and keep it healthy when AI coding agents write most of the code, and it explains why each practice exists. Every practice came from a real project, and an `Origin:` note says which one.

There are three kinds of material:

| Kind | Where | Use it for |
|---|---|---|
| Handbook | `handbook/` | Understanding why and how. Read selectively. |
| Templates | `templates/` | Copying files into a new project and filling the `{{PLACEHOLDERS}}`. |
| Checklists | `checklists/` | Ticking items at the end of a bootstrap, a stage, a new module or a security change. |

To point an agent at this repo, say something like: "Read `AGENTS.md` in this repo and bootstrap my project." The agent follows [02. Bootstrap playbook](02-bootstrap-playbook.md) and opens other chapters only as each phase needs them.

## Chapter map

| # | Chapter | One line |
|---|---|---|
| 00 | Index (this page) | Map, reading paths, phase matrix, glossary |
| 01 | [Principles](01-principles.md) | The ideas everything else is built on |
| 02 | [Bootstrap playbook](02-bootstrap-playbook.md) | The ordered procedure for starting or retrofitting a project |
| 03 | [Architecture](03-architecture.md) | Layers, units, contracts and naming that work on any stack |
| 04 | [Context engineering](04-context-engineering.md) | Spending fewer tokens: router files, an always-loaded core, docs loaded on demand |
| 05 | [Documentation system](05-documentation-system.md) | Which documents exist, what each holds, and size caps |
| 06 | [Agent harness](06-agent-harness.md) | Agent files, settings, hooks, reviewer subagents, skills; memory beside them |
| 07 | [Review agents](07-review-agents.md) | Read-only specialist reviewers that run in parallel |
| 08 | [Skills](08-skills.md) | Writing, chaining and testing skills; adopting third-party ones |
| 09 | [Development workflow](09-development-workflow.md) | The stage loop, branches, commits, the pre-PR pass, CI and releases |
| 10 | [Quality and testing](10-quality-and-testing.md) | Tests by layer, a11y, budgets, enforced boundaries |
| 11 | [Security baseline](11-security-baseline.md) | Auth, validation, secrets, supply chain, agent safety |
| 12 | [Design system](12-design-system.md) | Design first, token layers, skeletons, design critique, visual review |
| 13 | [Writing and presentation](13-writing-and-presentation.md) | Language policy, writing rules, README and repo description |
| 14 | [Case studies](14-case-studies.md) | How these practices evolved, and mistakes worth avoiding |

## Reading paths

### Human, first time

1. Skim [01. Principles](01-principles.md), about 10 minutes.
2. Read [02. Bootstrap playbook](02-bootstrap-playbook.md) all the way through so you know the phases.
3. Read [07. Review agents](07-review-agents.md) and [04. Context engineering](04-context-engineering.md). Most of the leverage is there.
4. Read the rest when a topic comes up.

### Agent, bootstrapping a project

1. `AGENTS.md` at the repo root (the router).
2. [02. Bootstrap playbook](02-bootstrap-playbook.md), or the `bootstrap-project` skill, which executes it.
3. For each phase, read only the sections its **Read** line names.
4. Copy templates, fill the placeholders, and run the [bootstrap checklist](../checklists/bootstrap.md).

### Agent, working in a project that is already bootstrapped

The project's own root agent file takes over. Come back here only for a specific question, such as how to add a reviewer lens ([07](07-review-agents.md)) or how to write a skill ([08](08-skills.md)). With the kit installed, the `tadpole-handbook` skill finds the section for you.

## Phase matrix

What to read in each phase is written once, on the **Read** line of that phase in the playbook. Which template files a project gets is [templates/manifest.tsv](../templates/manifest.tsv).

| Phase | Goal | Playbook section |
|---|---|---|
| 0. Brief and interview | Understand the product; pick the size and settle the conditions | [Phase 0](02-bootstrap-playbook.md#phase-0-brief-and-interview) |
| 1. Scope and out-of-scope | In scope and out of scope, in `docs/DOMAIN.md` | [Phase 1](02-bootstrap-playbook.md#phase-1-scope-and-out-of-scope) |
| 2. Seed the decision log | Record the decisions already made | [Phase 2](02-bootstrap-playbook.md#phase-2-seed-the-decision-log) |
| 3. Adapt the architecture | This project's `ARCH.md` and `RULES.md` | [Phase 3](02-bootstrap-playbook.md#phase-3-adapt-the-architecture) |
| 4. Repository skeleton and tooling | Repository, toolchain, entry point, CI | [Phase 4](02-bootstrap-playbook.md#phase-4-repository-skeleton-and-tooling) |
| 5. Agent harness | Agent files, settings, hooks, reviewers, skills | [Phase 5](02-bootstrap-playbook.md#phase-5-agent-harness) |
| 6. Documentation set | The docs the manifest gives the project | [Phase 6](02-bootstrap-playbook.md#phase-6-documentation-set) |
| 7. Roadmap | Stages with acceptance criteria | [Phase 7](02-bootstrap-playbook.md#phase-7-roadmap) |
| 8. Verify, first commit, publish | Checks, stamp, commit, publish when approved | [Phase 8](02-bootstrap-playbook.md#phase-8-verify-first-commit-publish) |

## Repository layout

```
AGENTS.md                   router for agents pointed at this repo
.claude-plugin/             plugin and marketplace manifests
src/skills/                 the skills' own instructions: bootstrap-project, tadpole-handbook, upgrade-project
skills/                     the released, installable skills: built by the release script, never edited
handbook/                   this material
templates/
  root/                     AGENTS.template.md, CLAUDE.template.md, README.md, LICENSE-MIT, editor and git configs, env.example
  manifest.tsv              which file each size gets; placeholders.tsv: where each value comes from
  docs/                     ARCH, RULES, DESIGN, DOMAIN, SECURITY, DEPLOY, API, ROADMAP, DECISIONS, CHANGELOG, VALIDATE, concept, module-SUMMARY, adr
  claude/                   hooks/, agents/, skills/
  github/                   workflows/, pull_request_template.md, ISSUE_TEMPLATE/
checklists/                 bootstrap, definition-of-done, stage-close, new-module, security-change
tools/                      verify.sh, make-settings.sh, stamp.sh, upgrade-plan.sh: run by the skills in the target project
docs/                       this repo's own roadmap, decision log, ADRs and audit
```

## Glossary

| Term | Meaning |
|---|---|
| **Context ladder** | Docs ordered from cheapest to most detailed: root agent file, then architecture map, then module index, then per-module summary, then code. An agent climbs only as high as the task needs. See [04](04-context-engineering.md). |
| **Router file** | The root agent file (`AGENTS.md` / `CLAUDE.md`). Its job is to point to rules and docs, not to hold them. Short, mostly tables and pointers. |
| **Always-loaded core** | The docs imported into every session: ARCH and RULES, plus DESIGN with a UI. DOMAIN is read on demand. Sizes: [context budget](04-context-engineering.md#context-budget). |
| **Concept index** | One line per concept doc (keywords and code paths), in the root agent file. See [04](04-context-engineering.md#concept-index). |
| **Concept doc** | One doc per feature area holding its rules, implementation and design. It loads automatically only when the agent reads files in that area (path-scoped). |
| **Module summary** | `SUMMARY.md` next to a package or module: public API, state, invariants. 40 lines or fewer. |
| **Reviewer lens** | One review perspective (security, performance, quality, a11y, docs, visual, domain). Each lens is its own read-only subagent. |
| **Verdict line** | The fixed last line of a reviewer report, e.g. `VERDICT: approved` or `VERDICT: fix before finishing`. Easy to grep and easy for the orchestrator to act on. |
| **Stage** | The unit of delivery in a project's roadmap: one row with an acceptance criterion, closed by the [stage loop](09-development-workflow.md#1-the-stage-loop). **Phase** is used only for the bootstrap's phases, and **step** for a step inside the stage loop or a procedure. |
| **The checks** | One fixed set of automated checks, defined in [09](09-development-workflow.md#the-checks). |
| **Gate** | The Stop hook review gate ([06](06-agent-harness.md#stop-the-review-gate)): it blocks the end of a turn while changes are unreviewed. Every other stop in this handbook is called a check or an approval. |
| **Harness** | The agent files, settings, hooks, reviewers and skills of a project. Docs and CI are separate. |
| **Decision log** | An append-only, numbered record of product and architecture decisions with date and reason. How an entry supersedes another: [05](05-documentation-system.md#decision-log). |
| **Pre-PR pass** | The `pr-review` skill run on the whole branch against the base before every push that opens or updates a PR. Catches what reviewers and CI skip; fixes only what the human approves. |
| **Design critique** | An optional critic skill (such as Impeccable) run on UI after checks and before human validation. A first pass on taste; the human still decides. |
| **Validate queue** | `VALIDATE.md`: dated checklists of what a human must try in the running app, collected while agents work on their own. |
| **Entry** | A route, command, handler or event. Thin: it parses input, delegates to a service and maps the result. No business rules ("thin entry"). |
| **Service** | The layer that holds business rules and use cases: validates with the shared schema, checks permission, returns the envelope. |
| **Model** | Persistence and other infrastructure adapters behind an interface. Layers: [03](03-architecture.md#the-data-edge-entry-service-model). |
| **Entry point** | The one command every project command goes through (package scripts, a `Makefile`, `scripts/dev.sh`). Not an entry. See [09](09-development-workflow.md#8-the-single-entry-script). |
| **Envelope** | The uniform result shape a service returns, e.g. `{ message, payload } \| { error }`. |
| **Error catalog** | A per-entity constant map of user-facing error messages. Services return keys from it, never ad hoc strings. |
| **Reference scale** | The realistic worst case a project is measured and reviewed against (records, users, file sizes). See [10](10-quality-and-testing.md#7-measured-budgets). |
| **Barrel** | A module's `index` file, the only allowed import path into it. |
| **Unit** | One folder that holds one component, model or service plus its suffix files (`.types`, `.hook`, `.test`...). |
| **Retrofit mode** | Applying this handbook to a project that already exists, step by step, without a rewrite. |

## Related

- [01. Principles](01-principles.md)
- [02. Bootstrap playbook](02-bootstrap-playbook.md)
- [Bootstrap checklist](../checklists/bootstrap.md)
