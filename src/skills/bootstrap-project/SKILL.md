---
name: bootstrap-project
description: Bootstrap a new project (or retrofit an existing repo) with the architecture, context-efficient docs, agent harness (reviewers, skills, hooks), workflow and CI from the tadpole-kit handbook. Use when the user says "bootstrap a project", "start a new project", "set up the agent harness", "retrofit this repo", "apply the bootstrap handbook", or points the agent at this repository to learn how to start a project. Do NOT use for adding a single feature to an already bootstrapped project (use its new-feature skill).
license: MIT
---
# Bootstrap a project

You turn a brief into a working repository skeleton that follows the handbook: architecture adapted to the stack, docs laid out as a context ladder, an agent harness with parallel reviewers, a stage-based workflow and CI. The output is a target repo whose checks are green and whose first commit is ready (pushed only if the user asks).

## Where the kit is

Everything this skill reads sits in the `kit/` folder next to this file: `kit/handbook/` (chapters), `kit/templates/` (files to copy), `kit/checklists/` and `kit/tools/` (`verify.sh`, `make-settings.sh`, `stamp.sh`). Every `kit/...` path below is relative to this file; every other path is in the target. Nothing is fetched at run time; if `kit/` is missing, the install is broken: say so and stop.

The **target** is the project being bootstrapped. Never write into this skill's folder. If the target directory is unclear, ask.

## Ground rules

- Read the chapter named in each phase before acting on it. Do not load the whole handbook at once.
- **`kit/templates/manifest.tsv` says which files this project gets**: one row per template with its target and, per size, `yes`, `no`, `optional` or a condition (the conditions are defined at the top of that file). Settle the conditions as early as you can (most in phase 0, `areas` in phase 1, `measured` in phase 2). Copy exactly the rows that hold, no more.
- **`kit/templates/placeholders.tsv` says where each `{{PLACEHOLDER}}` value comes from.** A value used in several files is the same in all of them. Fill every one and delete the `TEMPLATE:` comment.
- Templates carry markers such as `(M+)`, `(S only)`, `(UI only)`, `(if services)`. Delete the lines whose marker does not apply, then delete the markers themselves.
- Write in the languages decided in phase 0. Never use the em dash character in generated text.
- **Size the harness** (phase 0) and copy only what the size calls for. Markers below: **S** solo tool, script, library or CLI; **M** product with users; **L** multi-app monorepo or team. "M+" means M and L.
- Templates are written web-first. Where a line does not fit the stack and has no marker, replace it with the language-native equivalent or delete it.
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
6. Repo name, host (GitHub is the default), whether changes land through pull requests, visibility, license, author handle, name and URL (only confirm; never decide alone). Suggest MIT; for other licenses point the user to https://choosealicense.com.
7. **Harness size** (S / M / L), with your recommendation from the sizing table in chapter 02, and whether agents will work on their own for long stretches.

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
- **S:** keep both short.
- Pick the boundary enforcement (lint rule, compiler flag, import checker) and plan its config for phase 4.

## Phase 4. Skeleton and tooling

Read `kit/handbook/09-development-workflow.md` and `kit/handbook/10-quality-and-testing.md`.

1. `git init -b main` (ask first if the directory already has a `.git`).
2. Copy `kit/templates/root/.editorconfig`, `kit/templates/root/.gitattributes`; merge `kit/templates/root/gitignore.snippet` into `.gitignore`. Copy `kit/templates/root/env.example` to `.env.example` only if the project reads environment variables, keeping only the groups that apply.
3. Scaffold the stack with its official generator when one exists; then reshape folders to match `docs/ARCH.md`.
4. Configure formatter, linter (with boundary rules), typecheck, unit tests, e2e (UI only) and a11y checks (UI only).
5. Create the single entry point (`scripts/dev.sh`, a Makefile, a task runner or root scripts). Verbs follow the stack: a CLI or library needs `build`, `test`, `lint`, `format`, `run`, `help`; a project that runs services adds `up`, `down`, `logs`, `test all`. Make it agent-aware: no interactive prompts when there is no TTY.
6. **If the project runs services:** Docker for infra only, non-default host ports, `${VAR:?}` guards for required vars. Otherwise skip.
7. Add the `github/` rows of the manifest that hold. CI jobs by size: S lint, test and build; M plus format check, typecheck and, if there is generated code, the drift check; L plus e2e when there are user flows. Delete the jobs and steps this project does not run.
8. Run lint, format check, typecheck, tests and build. They must be green on the empty skeleton before moving on.

## Phase 5. Agent harness

Read `kit/handbook/06-agent-harness.md`, `kit/handbook/07-review-agents.md`, `kit/handbook/08-skills.md`.

Copy the `root/` agent files and every `claude/` row of the manifest that holds for this size and these conditions.

- **Settings are generated, not copied:** `bash <absolute path of this skill's folder>/kit/tools/make-settings.sh --allow "<safe command>" ... > .claude/settings.json`, with one `--allow` per safe command, written exactly as it is run (`make lint`, `./scripts/dev.sh test`), `--services` if it runs services, `--format-hook` and `--gate` only for the hooks you installed. A command that forwards free arguments to a shell (`make run ARGS=...`) is not safe to allow. The tool refuses commands that delete data, migrate, deploy, publish, push or commit; do not add them by hand. An existing `settings.json` is merged by hand.
- Hooks: fill the formatter branches of `format.sh` and delete the branches of languages the project does not use; fill `REVIEWERS` and `CHECKS` in `review-gate.sh`.
- Reviewers: fill each one's mandatory context with the docs this project really has; delete the lines that name a doc or command it does not have.
- **S** has no skills: the template `AGENTS.md` carries a Verify section and a review rule for it, plus the pre-PR rule line if the project uses pull requests.

**Design critic (UI only, if chosen in phase 0):** ask before installing it (project scope, pinned version), record it in `docs/DECISIONS.md`, fill `{{DESIGN_CRITIC}}` (e.g. `impeccable`) in the `AGENTS.md` workflow and keep the critic line of the gitignore snippet (without a critic, delete both). `docs/DESIGN.md` stays the design source. See `kit/handbook/08-skills.md`, section "Third-party skills".

Choosing enforcement (see chapter 07): **S** a rule in `AGENTS.md`; **M** the `close-stage` skill, plus the Stop gate when agents run long autonomous sessions; **L** both. Ask if unsure.

If you installed the gate (a strong nudge, not a hard lock), run its test from `kit/handbook/06-agent-harness.md`, section "Stop: the review gate", on a throwaway uncommitted change, then revert it and run `--mark`.

## Phase 6. Docs set

Read `kit/handbook/04-context-engineering.md` and `kit/handbook/05-documentation-system.md`.

Write every `docs/` row of the manifest that holds for this size and these conditions (`docs/DOMAIN.md` exists since phase 1: add the domain rules now). A concept doc also gets its link `.claude/rules/{{AREA_SLUG}}.md -> ../../docs/concepts/{{AREA_SLUG}}.md` and a line in the concept index of `AGENTS.md`.

- Keep the always-loaded core small: `CLAUDE.md` imports `AGENTS.md`, `docs/ARCH.md`, `docs/RULES.md` (and `docs/DESIGN.md` for UI) only.

## Phase 7. Roadmap

- **M+:** copy `kit/templates/docs/ROADMAP.md` to `docs/ROADMAP.md`. Stage 0 = bootstrap. Next stages from phase 1, each with a measurable acceptance criterion. **S:** optional; a short "Next" list in `AGENTS.md` is enough.

## Phase 8. Verify and first commit

Do these in order:

1. Run every check from the entry point; all green.
2. Write `README.md` from `kit/templates/root/README.md` (read `kit/handbook/13-writing-and-presentation.md`) and `LICENSE` from `kit/templates/root/LICENSE-MIT` only if the user chose MIT; otherwise the license text the user chose.
3. Run `verify.sh` on the target (`bash <absolute path of this skill's folder>/kit/tools/verify.sh <target>`) and fix every FAIL: leftover placeholders, `TEMPLATE:` headers and size or stack markers, em dashes, settings that are not valid JSON or name a missing hook, hooks that do not parse, broken rule links, files over their size cap. Report each WARN with your reason for leaving it. In retrofit mode add the commit the work started from as a second argument, so only files you added are judged.
4. Walk `kit/checklists/bootstrap.md` and tick each item for the chosen size, or say why it does not apply.
5. Stamp, last: write `.tadpole-kit.stamp` in the target as a draft, then seal it with `bash <absolute path of this skill's folder>/kit/tools/stamp.sh seal <target>` (it adds the kit version, the date and a hash per file). If you change a listed file after sealing, seal again.

```
schema 1
size M
when ui
when github
set MAIN_BRANCH main
set ENTRY_POINT npm run
file root/AGENTS.template.md - AGENTS.md
file tools/make-settings.sh - .claude/settings.json
```

One `when` line per condition that holds; one `file` line per manifest row you used (template, `-`, target); one `set` line per `answer`, `decision` or `command` placeholder you filled with a single-line value (skip multi-line values, repeated table rows and placeholders you deleted). Commit the stamp with the rest.

First commit:

- Commit on `main` (bootstrap is the only commit allowed there): `chore: bootstrap repository` with a body listing what was created. Add the agent co-author trailer if your policy uses one.
- **Ask** before creating the remote and pushing. When approved, e.g. `gh repo create <owner>/<name> --<visibility> --source . --push --description "<What it is. ~ stack>"`.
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
