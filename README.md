<p align="center">
  <img src="./assets/banner.svg" alt="tadpole-kit: how I work with AI agents, written down" width="720">
</p>

<h4 align="center">Every project starts as a tadpole. A technology-agnostic handbook to bootstrap any project with AI coding agents: architecture, context-efficient docs, parallel review agents, skills, hooks and a development workflow, distilled from real projects. Install it as three skills and start building, with <a href="https://claude.com/claude-code" target="_blank">Claude Code</a> or any agent that reads <a href="https://agents.md/" target="_blank">AGENTS.md</a>.</h4>

<p align="center">
  <a href="#about">About</a> •
  <a href="#install">Install</a> •
  <a href="#how-to-use">How to use</a> •
  <a href="#contents">Contents</a> •
  <a href="#principles">Principles</a> •
  <a href="#structure">Structure</a> •
  <a href="#tools">Tools</a> •
  <a href="#author">Author</a>
</p>

## About

- A **playbook, not a framework**. It describes how to start a project so that people and agents can work on it from the first commit: what to ask, which docs to write, how to shape the code, how changes are reviewed and shipped.
- **Agent-first.** [`AGENTS.md`](./AGENTS.md) tells an agent what to do when pointed here, and the [`bootstrap-project`](./src/skills/bootstrap-project/SKILL.md) skill runs the whole bootstrap as an interview → adapt → generate → verify loop.
- **Technology-agnostic.** Principles come first and technology fills slots. The same practices are shown for web, backend, mobile, desktop (Rust) and CLI projects.
- **Built on real projects.** Every practice records where it came from (for example [frog-devland](https://github.com/niloodev/frog-devland), [magista-rpg](https://github.com/niloodev/magista-rpg), [vee](https://github.com/niloodev/vee) and two private products). Chapter [14](./handbook/14-case-studies.md) shows how the practices evolved and which mistakes to avoid.
- **Copy-ready.** [`templates/`](./templates) holds the actual files: `AGENTS.md`, `CLAUDE.md`, docs, reviewer subagents, skills, hooks, CI and release workflows, plus a manifest of which file each project size gets. Fill the `{{PLACEHOLDERS}}` and go.

In numbers, counted by [`scripts/count.sh`](./scripts/count.sh) at each release:

v0.0.0: 15 chapters, 43 template files (7 reviewers, 5 skills, 2 hooks, 2 workflows), 5 checklists, 4 tools and 3 installable skills.

## Install

In Claude Code:

```
/plugin marketplace add niloodev/tadpole-kit
/plugin install tadpole-kit@niloodev
```

In other agents that load skill folders (Codex, Cursor and others):

```
npx skills add niloodev/tadpole-kit
```

Each skill carries the handbook, the templates and the tools with it: nothing is fetched at run time. The skills run with your permissions, so read [`SECURITY.md`](./SECURITY.md) first. To stay on one version, install a tag: `npx skills add niloodev/tadpole-kit#v1.0.0`. To update: `claude plugin update tadpole-kit@niloodev` or `npx skills update`. What each version changed: [releases](https://github.com/niloodev/tadpole-kit/releases).

## How to use

| You want to | Say | Skill |
|---|---|---|
| Start a new project | "bootstrap this project", in the empty folder | `bootstrap-project` |
| Bring the practices to a project that exists | "retrofit this project with tadpole-kit" | `bootstrap-project`: it audits what exists and proposes only what is missing |
| Know how the kit does one thing, or add one piece | "how does tadpole-kit say to write commits?", "add a reviewer the tadpole way" | `tadpole-handbook`: answers from the section that covers it and names the source |
| Move a bootstrapped project to a newer kit | "upgrade this project to the new tadpole-kit" | `upgrade-project`: refreshes what you never edited, shows a diff for what you did |

In Claude Code the skills are also commands: `/tadpole-kit:bootstrap-project`, `/tadpole-kit:tadpole-handbook`, `/tadpole-kit:upgrade-project`.

- **Without installing:** clone this repository and tell your agent: "Bootstrap this project following `<path to the clone>`. Read its AGENTS.md first."
- **Copied the skill by hand before?** Delete `~/.claude/skills/bootstrap-project` and install as above: the skill now carries the handbook and templates with it and no longer clones this repository at run time.
- **Reading as a human:** start at [`handbook/00-index.md`](./handbook/00-index.md), then [01](./handbook/01-principles.md) and [02](./handbook/02-bootstrap-playbook.md); pick the rest by need.

## Contents

| # | Chapter | What you get |
|---|---|---|
| 00 | [Index](./handbook/00-index.md) | Map, reading paths, glossary |
| 01 | [Principles](./handbook/01-principles.md) | The ideas everything else follows from |
| 02 | [Bootstrap playbook](./handbook/02-bootstrap-playbook.md) | The ordered procedure, from interview to first commit |
| 03 | [Architecture](./handbook/03-architecture.md) | Stack-agnostic layers (entry, service, model), unit anatomy, recipes |
| 04 | [Context engineering](./handbook/04-context-engineering.md) | Docs that save tokens: router files, on-demand and path-scoped docs |
| 05 | [Documentation system](./handbook/05-documentation-system.md) | Which docs exist, what each holds, size caps |
| 06 | [Agent harness](./handbook/06-agent-harness.md) | CLAUDE.md / AGENTS.md, settings, hooks, subagents, memory |
| 07 | [Review agents](./handbook/07-review-agents.md) | How parallel specialist reviewers work and how to enforce them |
| 08 | [Skills](./handbook/08-skills.md) | Writing skills, skill chains, autonomy tiers, third-party skills |
| 09 | [Development workflow](./handbook/09-development-workflow.md) | Stage loop, branches, commits, pre-PR pass, CI, releases |
| 10 | [Quality and testing](./handbook/10-quality-and-testing.md) | Tests by layer, accessibility, measured budgets |
| 11 | [Security baseline](./handbook/11-security-baseline.md) | Fail-closed auth, secrets, env, agent safety |
| 12 | [Design system](./handbook/12-design-system.md) | Prototype first, token layers, skeletons, design critique |
| 13 | [Writing and presentation](./handbook/13-writing-and-presentation.md) | Writing rules, README and commit style |
| 14 | [Case studies](./handbook/14-case-studies.md) | How the practices evolved, mistakes to avoid |

One-page checklists live in [`checklists/`](./checklists): bootstrap, definition of done, stage close, new module, security change.

## Principles

- **Docs are a context ladder:** a tiny root file routes to an architecture map, then to per-area docs, then to code. Agents read only the rung they need.
- **Humans validate, agents review:** an optional design critic makes a first pass on UI, the user checks behavior and visuals, then read-only specialist reviewers run in parallel on the diff, and nothing is "done" until their verdicts are handled. Every PR push gets a last pre-PR pass on the whole branch.
- **One source of truth per fact:** schemas and contracts generate types and clients, business rules live in one layer, decisions live in one log.
- **Docs change in the same commit as the code.**
- **Budgets are measured, not hoped for:** targets sit next to measured values, re-measured every stage.
- **Out of scope until a decision says otherwise,** and removed scope is deleted, not disabled.

## Structure

```
AGENTS.md                 entry point for agents
.claude-plugin/           plugin and marketplace manifests
src/skills/               the skills' own instructions
skills/                   the released, installable skills (built by scripts/release.sh; do not edit)
handbook/                 the material (00 to 14)
templates/
  root/                   AGENTS and CLAUDE templates, README, LICENSE, editor and git config, env example
  docs/                   ARCH, RULES, DESIGN, DOMAIN, SECURITY, DEPLOY, API, ROADMAP, DECISIONS, ...
  claude/                 hooks, reviewer agents, skills
  manifest.tsv            which file each size gets; placeholders.tsv: where each value comes from
  github/                 CI, release, PR and issue templates
checklists/               one-page checklists
docs/                     this repo's own roadmap, decision log, ADRs and audit
.claude/                  this repo's own docs reviewer
tools/                    scripts the skills run in a project: verify.sh, make-settings.sh, stamp.sh, upgrade-plan.sh
evals/ tests/             trigger cases, full bootstrap cases, and tests of the tools
scripts/                  checks run in CI, sync-skills.sh (builds the skills), release.sh (prepares a release)
assets/                   the symbol (symbol.txt) and the images scripts/make-assets.py draws from it
```

## Tools

##### Agents.

- [Claude Code](https://claude.com/claude-code) (Primary target: subagents, skills, hooks, memory)
- [AGENTS.md](https://agents.md/) (Tool-neutral entry file read by Codex, Cursor, Copilot, Gemini and others)

##### Conventions.

- [Conventional Commits](https://www.conventionalcommits.org/) (Commit messages)
- [Semantic Versioning](https://semver.org/) and [Keep a Changelog](https://keepachangelog.com/) (Releases)
- [Atomic Design](https://atomicdesign.bradfrost.com/) (UI composition levels)
- [WCAG 2.2](https://www.w3.org/TR/WCAG22/) (Accessibility baseline)

##### Code formatter, and other environment development tools.

- [EditorConfig](https://editorconfig.org/) (Consistent whitespace and line endings)
- [GitHub Actions](https://github.com/features/actions) (Runs the free checks on every pull request and push to `main`)

## Author

**made by niloodev | Ezequiel Nilo**

Distributed under the **MIT** license. See [`LICENSE`](./LICENSE) for more details.

**ANY TIPS OR FEEDBACK IS HIGHLY APPRECIATED! 🐸**

---
