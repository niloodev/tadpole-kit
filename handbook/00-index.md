# 00. Index

This page maps the handbook: what each chapter covers, which order to read them in, and which chapters and templates each bootstrap phase uses.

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
| Checklists | `checklists/` | Ticking items at a gate: bootstrap, end of stage, new module, security change. |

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
| 06 | [Agent harness](06-agent-harness.md) | Agent files, settings, hooks, subagents, skills, commands and memory |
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
2. [02. Bootstrap playbook](02-bootstrap-playbook.md), or the executable version in `../src/skills/bootstrap-project/SKILL.md`.
3. For each phase, open only the chapters listed for it in the [phase matrix](#phase-matrix).
4. Copy templates, fill the placeholders, and run the [bootstrap checklist](../checklists/bootstrap.md).

### Agent, working in a project that is already bootstrapped

The project's own root agent file takes over. Come back here only for a specific question, such as how to add a reviewer lens ([07](07-review-agents.md)) or how to write a skill ([08](08-skills.md)).

## Phase matrix

| Phase | Goal | Chapters | Templates |
|---|---|---|---|
| 0. Brief | Understand the product and pick the harness size (S, M, L) | [02](02-bootstrap-playbook.md#phase-0-brief-and-interview), [01](01-principles.md) | none |
| 1. Scope | `## Scope` in DOMAIN.md: in scope and out of scope | [02](02-bootstrap-playbook.md#phase-1-scope-and-out-of-scope), [05](05-documentation-system.md) | [DOMAIN.md](../templates/docs/DOMAIN.md) |
| 2. Decisions | Seed the decision log | [05](05-documentation-system.md#decision-log) | [DECISIONS.md](../templates/docs/DECISIONS.md), [adr.md](../templates/docs/adr.md) |
| 3. Architecture | Adapt the stack-agnostic architecture | [03](03-architecture.md) | [ARCH.md](../templates/docs/ARCH.md), [RULES.md](../templates/docs/RULES.md) |
| 4. Skeleton and tooling | Repo, lint, format, tests, Docker, CI | [09](09-development-workflow.md), [10](10-quality-and-testing.md), [11](11-security-baseline.md) | [root/](../templates/root/AGENTS.template.md), [ci.yml](../templates/github/workflows/ci.yml) |
| 5. Agent harness | Agent files, settings, hooks, reviewers, skills | [06](06-agent-harness.md), [07](07-review-agents.md), [08](08-skills.md), [04](04-context-engineering.md) | [claude/](../templates/claude/hooks/format.sh), [make-settings.sh](../tools/make-settings.sh), [manifest](../templates/manifest.tsv) |
| 6. Docs set | The minimum doc set for the project's size | [05](05-documentation-system.md), [04](04-context-engineering.md), [12](12-design-system.md) | [docs/](../templates/docs/ARCH.md) |
| 7. Roadmap | Milestones with acceptance criteria | [05](05-documentation-system.md#roadmap), [09](09-development-workflow.md) | [ROADMAP.md](../templates/docs/ROADMAP.md) |
| 8. First commit | Verify, commit, publish | [09](09-development-workflow.md), [13](13-writing-and-presentation.md) | [README.md](../templates/root/README.md), [LICENSE-MIT](../templates/root/LICENSE-MIT) |

## Repository layout

```
AGENTS.md                   router for agents pointed at this repo
.claude-plugin/             plugin and marketplace manifests
src/skills/                 the skills' own instructions (the playbook as an executable skill)
skills/                     the released, installable skills: built by the release script, never edited
handbook/                   this material
templates/
  root/                     AGENTS.md, CLAUDE.md, README.md, LICENSE-MIT, editor and git configs, env.example
  manifest.tsv              which file each size gets; placeholders.tsv: where each value comes from
  docs/                     ARCH, RULES, DESIGN, DOMAIN, SECURITY, DEPLOY, API, ROADMAP, DECISIONS, CHANGELOG, VALIDATE, concept, module-SUMMARY, adr
  claude/                   hooks/, agents/, skills/
  github/                   workflows/, pull_request_template.md, ISSUE_TEMPLATE/
checklists/                 bootstrap, definition-of-done, stage-close, new-module, security-change
tools/                      verify.sh, make-settings.sh, stamp.sh: run by the skills in the target project
docs/                       this repo's own roadmap, decision log, ADRs and audit
```

## Glossary

| Term | Meaning |
|---|---|
| **Context ladder** | Docs ordered from cheapest to most detailed: root agent file, then architecture map, then module index, then per-module summary, then code. An agent climbs only as high as the task needs. See [04](04-context-engineering.md). |
| **Router file** | The root agent file (`AGENTS.md` / `CLAUDE.md`). Its job is to point to rules and docs, not to hold them. Short, mostly tables and pointers. |
| **Always-loaded core** | The few docs imported into every session (typically ARCH, RULES, DESIGN). Kept small on purpose. |
| **Concept doc** | One doc per feature area holding its rules, implementation and design. It loads automatically only when the agent reads files in that area (path-scoped). |
| **Module summary** | `SUMMARY.md` next to a package or module: public API, state, invariants. 40 lines or fewer. |
| **Reviewer lens** | One review perspective (security, performance, quality, a11y, docs, visual, domain). Each lens is its own read-only subagent. |
| **Verdict line** | The fixed last line of a reviewer report, e.g. `VERDICT: approved` or `VERDICT: fix before finishing`. Easy to grep and easy for the orchestrator to act on. |
| **Stage** | One unit of delivery: a milestone in the roadmap with acceptance criteria. Each stage ends with checks, an optional design critique (UI), human validation, review, a record and a commit; a pre-PR pass runs before each PR push. |
| **Decision log** | An append-only, numbered record of product and architecture decisions with date and reason. Decisions are never edited; a new entry supersedes an old one. |
| **Pre-PR pass** | The `pr-review` skill run on the whole branch against the base before every push that opens or updates a PR. Catches what reviewers and CI skip; fixes only what the human approves. |
| **Design critique** | An optional critic skill (such as Impeccable) run on UI after checks and before human validation. A first pass on taste; the human still decides. |
| **Validate queue** | `VALIDATE.md`: dated checklists of what a human must try in the running app, collected while agents work on their own. |
| **Envelope** | The uniform result shape returned by controllers, e.g. `{ message, payload } \| { error }`. |
| **Error catalog** | A per-entity constant map of user-facing error messages. Controllers return keys from it, never ad hoc strings. |
| **Barrel** | A module's `index` file, the only allowed import path into it. |
| **Unit** | One folder that holds one component, model or service plus its suffix files (`.types`, `.hook`, `.test`...). |
| **Thin entry** | A route, CLI command or handler that only parses input and delegates to a controller. No business rules. |
| **Retrofit mode** | Applying this handbook to a project that already exists, step by step, without a rewrite. |

## Related

- [01. Principles](01-principles.md)
- [02. Bootstrap playbook](02-bootstrap-playbook.md)
- [Bootstrap checklist](../checklists/bootstrap.md)
- [Bootstrap skill](../src/skills/bootstrap-project/SKILL.md)
