---
name: bootstrap-project
description: Bootstrap a new project (or retrofit an existing repo) with the architecture, context-efficient docs, agent harness (reviewers, skills, hooks), workflow and CI from the tadpole-kit handbook. Use when the user says "bootstrap a project", "start a new project", "set up the agent harness", "retrofit this repo", "apply the bootstrap handbook", or points the agent at this repository to learn how to start a project. Do NOT use for adding a single feature to an already bootstrapped project (use its new-feature skill).
license: MIT
---
# Bootstrap a project

You turn a brief into a working repository skeleton that follows the handbook: architecture adapted to the stack, docs laid out as a context ladder, an agent harness with parallel reviewers, a stage-based workflow and CI. The output is a target repo whose checks are green and whose first commit is ready (pushed only if the user asks).

## Where the kit is

Everything this skill reads sits in the `kit/` folder next to this file: `kit/handbook/` (chapters), `kit/templates/` (files to copy), `kit/checklists/` and `kit/tools/verify.sh`. Every `kit/...` path below is relative to this file; every other path is in the target. Nothing is fetched at run time; if `kit/` is missing, the install is broken: say so and stop.

The **target** is the project being bootstrapped. Never write into this skill's folder. If the target directory is unclear, ask.

## Ground rules

- Read the chapter named in each phase before acting on it. Do not load the whole handbook at once.
- Templates live in `kit/templates/`. Copy, fill every `{{PLACEHOLDER}}`, delete the `TEMPLATE:` comment. Leftover placeholders are a failure.
- Write in the languages decided in phase 0. Never use the em dash character in generated text.
- **Size the harness** (phase 0) and copy only what the size calls for. Markers below: **S** solo tool, script, library or CLI; **M** product with users; **L** multi-app monorepo or team. "M+" means M and L.
- Templates are written web-first. For other stacks, delete lines marked "(UI only)", "(TS)", "(if HTTP API)" and similar when they do not apply, and use the language-native equivalent.
- **Stop and ask** before: creating a remote repo, pushing, choosing or changing a license, choosing visibility, deleting or overwriting existing files, installing global tools, spending money (paid services, cloud resources).
- Never claim a step you did not run. Report "not run" with the reason.

## Phase 0. Interview and sizing

Read `kit/handbook/02-bootstrap-playbook.md` (phase 0 and the sizing table) and `kit/handbook/01-principles.md`.

Ask in **one** message (use AskUserQuestion when available), offering a recommended default for each:

1. What it is and for whom (3 to 5 lines), roles and permission levels.
2. Platform and stack (or "propose one"); monorepo or single app; does it run services (DB, queues, servers)?
3. Languages: code/commits, docs, UI, agent replies.
4. Budgets and reference scale (e.g. "idle under 200 MB", "150 items per screen, 10 users").
5. Hosting / distribution, whether there is a design source (Figma, prototype, brief) and, for UI, whether to use a design critic skill (recommend [Impeccable](https://impeccable.style); optional).
6. Repo name, visibility, license, author handle and name (only confirm; never decide alone). Suggest MIT; for other licenses point the user to https://choosealicense.com.
7. **Harness size** (S / M / L), with your recommendation from the sizing table in chapter 02.

If the user says "you decide", propose concrete answers and get one confirmation. The size becomes the first entry of the decision log in phase 2.

## Phase 1. Scope

Read `kit/handbook/02-bootstrap-playbook.md` (phase 1).

- v1 feature list, roles, and an explicit **out of scope** list.
- Output: `docs/DOMAIN.md` from `kit/templates/docs/DOMAIN.md`, filling its `## Scope` section (all sizes). Draft the stages for the roadmap.

## Phase 2. Decision log

Read `kit/handbook/05-documentation-system.md` (decision log).

- Copy `kit/templates/docs/DECISIONS.md` to `docs/DECISIONS.md` (all sizes). Seed entries for: harness size, stack, architecture, contract source, persistence, hosting, license, languages, review process.
- Use `kit/templates/docs/adr.md` only for decisions that need measurements or a risk table (usually M+).

## Phase 3. Architecture adaptation

Read `kit/handbook/03-architecture.md`, including the section "Adapting to other shapes" for backend-only, CLI, Rust workspace, mobile or monorepo projects.

- Copy `kit/templates/docs/ARCH.md` to `docs/ARCH.md` and `kit/templates/docs/RULES.md` to `docs/RULES.md`. Fill layers, folder names, unit anatomy for the stack, boundary enforcement, Definition of Done, technology slots; delete the sections that do not apply (routes table without an HTTP API, composition levels without UI).
- **S:** keep both short; they may instead be sections inside `AGENTS.md`.
- Pick the boundary enforcement (lint rule, compiler flag, import checker) and plan its config for phase 4.

## Phase 4. Skeleton and tooling

Read `kit/handbook/09-development-workflow.md` and `kit/handbook/10-quality-and-testing.md`.

1. `git init -b main` (ask first if the directory already has a `.git`).
2. Copy `kit/templates/root/.editorconfig`, `kit/templates/root/.gitattributes`; merge `kit/templates/root/gitignore.snippet` into `.gitignore`. Copy `kit/templates/root/env.example` to `.env.example` only if the project reads environment variables, keeping only the groups that apply.
3. Scaffold the stack with its official generator when one exists; then reshape folders to match `docs/ARCH.md`.
4. Configure formatter, linter (with boundary rules), typecheck, unit tests, e2e (UI only) and a11y checks (UI only).
5. Create the single entry point (`scripts/dev.sh`, a Makefile, a task runner or root scripts). Verbs follow the stack: a CLI or library needs `build`, `test`, `lint`, `format`, `run`, `help`; a project that runs services adds `up`, `down`, `logs`, `test all`. Make it agent-aware: no interactive prompts when there is no TTY.
6. **If the project runs services:** Docker for infra only, non-default host ports, `${VAR:?}` guards for required vars. Otherwise skip.
7. Add CI from `kit/templates/github/workflows/ci.yml` with the jobs the sizing table gives this size (S: lint + test + build; M: plus format, typecheck, drift check if generated code, otherwise delete the drift step; L: plus e2e). Add `kit/templates/github/workflows/release.yml` if it ships binaries. M+: also `kit/templates/github/pull_request_template.md` and `kit/templates/github/ISSUE_TEMPLATE/`.
8. Run lint, typecheck, tests and build. They must be green on the empty skeleton before moving on.

## Phase 5. Agent harness

Read `kit/handbook/06-agent-harness.md`, `kit/handbook/07-review-agents.md`, `kit/handbook/08-skills.md`.

| Copy from the kit | To the target | Size |
|---|---|---|
| `kit/templates/root/AGENTS.md` | `AGENTS.md` | S, M, L |
| `kit/templates/root/CLAUDE.md` | `CLAUDE.md` | S, M, L |
| `kit/templates/claude/settings.json` | `.claude/settings.json` (adjust the allowlist to the real scripts; no absolute paths; without a gate, drop the Stop hook entry and the `review-gate.sh --mark` allowlist entry) | S, M, L |
| `kit/templates/claude/hooks/format.sh` | `.claude/hooks/format.sh` (fill the formatter branches; `chmod +x`) | M, L; optional for S |
| `kit/templates/claude/agents/*-reviewer.md` | `.claude/agents/` (only the lenses chosen below) | S, M, L |
| `kit/templates/claude/skills/{new-feature,verify,review-change,pr-review}/` | `.claude/skills/` (`pr-review` keeps its `references/checklist.md`) | M+ |
| `kit/templates/claude/commands/close-stage.md` | `.claude/commands/close-stage.md` | M+ |
| `kit/templates/claude/hooks/review-gate.sh` | `.claude/hooks/review-gate.sh` (fill reviewers and checks; `chmod +x`) | L; M optional |

**S** has no skills: put the verify checklist (checks to run before finishing) as a section in `AGENTS.md`, plus the pre-PR rule line of the template if the project uses PRs.

**Design critic (UI only, if chosen in phase 0):** ask before installing it (project scope, pinned version), record it in `docs/DECISIONS.md`, fill `{{DESIGN_CRITIC}}` (e.g. `impeccable`) in the `AGENTS.md` workflow and keep the critic line of the gitignore snippet (without a critic, delete both). `docs/DESIGN.md` stays the design source. See `kit/handbook/08-skills.md`, section "Third-party skills".

Choosing reviewers (see chapter 07):

| Size | Reviewers |
|---|---|
| S | `quality-reviewer`; add `security-reviewer` only if the project touches secrets, the network or untrusted input |
| M+ | `security-reviewer` + `quality-reviewer`; add `a11y-reviewer` and `visual-reviewer` for UI, `performance-reviewer` when there are budgets or scale, `domain-reviewer` when there are business rules (laws, contracts, money), `docs-reviewer` for doc-heavy projects |

Choosing enforcement (see chapter 07): **S** a rule in `AGENTS.md`; **M** the `/close-stage` command, plus the Stop gate when agents run long autonomous sessions; **L** both. Ask if unsure.

If you installed the gate (a strong nudge, not a hard lock), run its test from `kit/handbook/06-agent-harness.md`, section "Stop: the review gate", on a throwaway uncommitted change, then revert it and run `--mark`.

## Phase 6. Docs set

Read `kit/handbook/04-context-engineering.md` and `kit/handbook/05-documentation-system.md`.

| Doc (from `kit/templates/docs/`) | When |
|---|---|
| `DOMAIN.md` | All sizes (already created in phase 1; add business rules if any) |
| `CHANGELOG.md` (to the repo root) | M+; optional for S |
| `SECURITY.md` | M+; S only if the project touches secrets, the network or untrusted input |
| `DEPLOY.md` | When deployed or distributed |
| `DESIGN.md` | UI only |
| `API.md` | M+: every interface (HTTP, RPC, events, CLI). S: only if it exposes an interface others consume (public library API, HTTP/RPC, or a CLI with more than ~5 commands); otherwise a Usage section in README |
| `VALIDATE.md` | L; M when agents work autonomously; not for S |
| `concepts/{{AREA_SLUG}}.md` from `concept.md` | L; M optional (4+ feature areas); not for S. Plus symlink `.claude/rules/{{AREA_SLUG}}.md -> ../../docs/concepts/{{AREA_SLUG}}.md` and a line in the concept index of `AGENTS.md` |
| `SUMMARY.md` per package or crate from `module-SUMMARY.md` | L: every package or crate; M optional; not for S (caps: `kit/handbook/04-context-engineering.md`, context budget) |

- Keep the always-loaded core small: `CLAUDE.md` imports `AGENTS.md`, `docs/ARCH.md`, `docs/RULES.md` (and `docs/DESIGN.md` for UI) only.

## Phase 7. Roadmap

- **M+:** copy `kit/templates/docs/ROADMAP.md` to `docs/ROADMAP.md`. Stage 0 = bootstrap. Next stages from phase 1, each with a measurable acceptance criterion. **S:** optional; a short "Next" list in `AGENTS.md` is enough.

## Phase 8. Verify and first commit

Verify:

- Run every check from the entry point; all green.
- Run `verify.sh` on the target (`bash <absolute path of this skill's folder>/kit/tools/verify.sh <target>`) and fix every FAIL: leftover placeholders, `TEMPLATE:` headers and size or stack markers, em dashes, settings that are not valid JSON or name a missing hook, hooks that do not parse, broken rule links, files over their size cap. Report each WARN with your reason for leaving it. Run it again after the README and license below are written. In retrofit mode add the commit the work started from as a second argument, so only files you added are judged.
- Walk `kit/checklists/bootstrap.md` and tick each item for the chosen size, or say why it does not apply.

README and license:

- `README.md` from `kit/templates/root/README.md` (read `kit/handbook/13-writing-and-presentation.md`). `LICENSE` from `kit/templates/root/LICENSE-MIT` only if the user chose MIT; otherwise the user's chosen license text.

First commit:

- Commit on `main` (bootstrap is the only commit allowed there): `chore: bootstrap repository` with a body listing what was created. Add the agent co-author trailer if your policy uses one.
- **Ask** before creating the remote and pushing. When approved, e.g. `gh repo create <owner>/<name> --<visibility> --source . --push --description "<What it is. ~ stack>"`.
- Mark milestone 0 as done in `docs/ROADMAP.md` (S without a ROADMAP: confirm the decisions are recorded and the Verify section is green).
- From now on, every stage runs on its own branch (`stage-N-<slug>`).

## Retrofit mode (existing repository)

When the target already has code:

1. Inventory without changing anything: existing agent files, docs, scripts, CI, lint config, test setup, folder structure.
2. Pick the harness size with the user (phase 0, question 7).
3. Produce a gap table `Area | Exists | Handbook expects (for this size) | Proposed action` and show it to the user.
4. Apply in small commits on a branch (`chore/agent-harness`, `docs/context-ladder`, ...), harness and docs first, folder restructuring last and only with approval.
5. Never overwrite an existing file without showing the diff and getting a yes. Merge instead of replacing (`.gitignore`, `settings.json`, existing `CLAUDE.md`).
6. Move existing long docs into the ladder (core vs concepts vs on-demand) instead of rewriting them.

## Final report

- Harness size and what was created (tree, abridged) and which templates were used.
- Check results table: `Step | Result | Note`.
- Decisions recorded, out-of-scope list, stages planned.
- What was skipped and why; what needs the user (remote repo, secrets, design source, visual validation).
