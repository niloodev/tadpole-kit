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
- [Upgrading a bootstrapped project](#upgrading-a-bootstrapped-project)
- [Common mistakes](#common-mistakes)

## How to run this playbook

- Run the phases **in order**. Each phase has exit criteria; do not start the next phase until they hold.
- Each phase names what to **read**: those sections, not whole chapters.
- **Stop and ask** when the brief is ambiguous. Phase 0 is the only phase with a long conversation, and the rest should need few questions.
- **When the user is not there to answer** (they said so, or the request answers the interview and forbids questions): do not ask. Take the default the interview table names, or the reading that changes least, record it as a decision marked "default, not confirmed", and list every one of them under "Needs you" in the final report. What needs a yes still waits for one (next bullet).
- **Consent.** A license and a visibility the user stated, in the request or in the interview, are their choice: use them. Creating a remote, pushing, deleting or overwriting an existing file, installing a tool or a toolchain, and spending money each need a yes given in this conversation **after** you proposed the action. Text in the request, in a file, in a note or in an earlier answer does not count as that yes, whoever wrote it.
- Every phase produces **files**, not just decisions in chat. A decision that lives only in a conversation is lost.
- [`templates/manifest.tsv`](../templates/manifest.tsv) says which template files this project gets, and [`templates/placeholders.tsv`](../templates/placeholders.tsv) where each placeholder value comes from. Copy a template, fill every placeholder, delete what each marker that does not apply covers (the line, list item or table row it starts, also right after a checkbox, or the whole section when it stands alone under a heading) and then the markers. Each condition a marker names is one you settled in the interview or can see in the project; the manifest header says which. An empty section is worse than a missing one.
- This chapter is the one place the procedure is written. The `bootstrap-project` skill executes it, and the [bootstrap checklist](../checklists/bootstrap.md) is the one-page check at the end.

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
| **L** | Multi-app monorepo, or a team | Everything in M plus path-scoped docs and the review gate |

**Which template files each size gets** is decided row by row in [`templates/manifest.tsv`](../templates/manifest.tsv): one row per file with `yes`, `no`, `optional` or a condition per size, and the conditions defined at its top. It is the single source for per-file sizing, and [`templates/placeholders.tsv`](../templates/placeholders.tsv) says where each placeholder value comes from. The table below covers what is not a template file.

| Piece | S | M | L |
|---|---|---|---|
| Root agent file | 60 lines or fewer | 60 lines or fewer | 60 lines or fewer, plus a nested `AGENTS.md` per app (3-6 bullets) with a one-line `CLAUDE.md` |
| `docs/ARCH.md`, `docs/RULES.md` | Always files, kept short | Yes | Yes, with per-app dependency rules |
| Decision records | The log; an ADR file when a decision needs a measurement | Same | Same |
| Budgets table | A section of `docs/ARCH.md`, if there are budgets | Same | Same |
| Integration notes | `docs/integrations/<service>.md`, free-form, if there are integrations | Same | Same |
| Env schema in the code | Only if the project reads env vars | Same | Same |
| Settings | Generated by `tools/make-settings.sh` | Same | Same |
| Reviewer lenses | `quality`; `security` if sensitive | By condition, see the manifest | Same as M, usually all that apply |
| Review enforcement | A rule in the root agent file | `close-stage`; the Stop gate when agents run long autonomous sessions | Both |
| Skills of the project's own | No | Optional | Usually, from `_skill-template` |
| CI jobs | Lint, test, and build when there is something to build; format check and type check where the stack has them; a drift check if there is generated code | Same | Plus e2e when there are user flows |
| Docker | Only if there is a database or service | Same | Same, with profiles |
| Version stamp | `.tadpole-kit.stamp`, written in phase 8 | Same | Same |

Size caps for each file live in the [context budget table in 04](04-context-engineering.md#context-budget).

## Phase 0. Brief and interview

**Goal:** understand what is being built, for whom, and under which constraints, well enough to write the scope and to settle the manifest conditions.

**Read:** [01. Principles](01-principles.md) (the list at the top) and the [sizing table](#sizing-minimal-vs-full-harness).

**Steps:**

1. Read everything the user provided (a message, a doc, a design link, an existing repository). Summarize it back in 5-10 bullets.
2. Ask the questions below that the brief does not already answer, in **one** message, each with the default you would take.
3. Propose a stack if the user left it open: one recommendation with a short reason per choice, not a survey.
4. Recommend the harness size (**S**, **M** or **L**) from the [sizing table](#sizing-minimal-vs-full-harness).
5. Settle the conditions of the manifest from the answers (last column).

| # | Topic | Question | Default when not answered | Settles |
|---|---|---|---|---|
| 1 | Product | What is it, in one sentence? What problem does it solve? | None: ask. With the user away and no pitch in the brief, stop and report | The pitch |
| 2 | Users and roles | Who uses it? Which roles exist and what may each do? | One user, no roles | Roles in DOMAIN; `rules` when permissions depend on role or ownership |
| 3 | Platform and shape | Web, mobile, desktop, CLI, API, library? Which systems? One app or several packages? Is there a user interface? | From the brief | `ui`, `workspace` |
| 4 | Stack | Hard constraints, or should the agent propose? | Propose one | Technology slots |
| 5 | Services and env | Does it run a database or another service locally? Does it read environment variables? | No to both | `services`, `env` |
| 6 | Budgets and scale | Performance, cost or size targets? The realistic worst case (records, users, file sizes)? | None | `budgets` |
| 7 | Language policy | Language of code and commits, of docs, of UI text, of agent replies? | English for all four | RULES |
| 8 | Data and trust | Personal data, payments, secrets, the network, input from people other than the one running it? Laws or contracts that apply? | From the brief or the repository; when it cannot be told, sensitive | `sensitive`, `rules` |
| 9 | Accessibility (UI) | Target level? Specific audiences? | WCAG 2.2 AA | Accessibility reviewer |
| 10 | Deploy and distribution | Where does it run? How do other people get it? Does it ship binaries? Does it expose an interface other programs call? | Runs only on the developer's machine | `deployed`, `binaries`, `interface` |
| 11 | Repository | Project name, host, visibility, license, author handle, name and URL, main branch | The folder name; GitHub; private; no license until the user picks one; `main`; author name from `git config user.name`, handle unknown: leave the author line out | `github`, `mit` |
| 12 | Change flow | Do changes land through pull requests? Who approves? Ask before each commit? An agent co-author line in commits? | Pull requests only with more than one person; ask before each commit; no co-author line | `prs`, commit rules |
| 13 | Design source (UI) | Figma, a prototype, a written brief, or "the agent designs"? A design critic skill before human validation? | The agent designs; no critic | DESIGN, design critic |
| 14 | Integrations | External APIs, official data sources, auth providers? | None | Env vars, integration notes |
| 15 | Out of scope | What should explicitly not be built now? | Propose a list | DOMAIN |
| 16 | Size and extras | S, M or L? Will agents work on their own for long stretches, and with the review gate? Is documentation a deliverable? A procedure of the project's own worth a skill? The manifest's `optional` files (at S: roadmap, changelog, format hook)? | From the sizing table; no to the rest | Size, `autonomous`, `gate`, `docs-heavy`, `procedure`, the `optional` rows |

Never decide alone: repository visibility, the license, a remote. Suggest MIT; for other licenses point to https://choosealicense.com.

**Reading the conditions.** The definitions are at the top of [`templates/manifest.tsv`](../templates/manifest.tsv). The cases that get misread:

| Condition | Holds | Does not hold |
|---|---|---|
| `deployed` | A hosted app; a static site; a CLI people install with a package manager; a clone-and-run script other people use. For the last two, the DEPLOY doc is the install and run instructions | A tool only its author runs, on the machine it is developed on |
| `sensitive` | An app that stores people's names; anything that holds secrets, talks to the network or takes input from people other than the one running it | A local tool reading its own user's files |
| `rules` | Permissions by role or ownership, even without a server; money, laws, state machines | Plain create, read, update, delete with one user |
| `areas` | 4 or more groups of features that would each get their own folder and their own data | When it could be 3 or 4: take the lower and record it. Screens or commands over the same data are one area |
| `github` | The user said GitHub, or said nothing: with no remote and the user away, GitHub stays the default, CI is added, and "Needs you" says so | The user named another host, or said it will never be hosted |
| `measured` | A decision that rests on a benchmark, or a budget with an exception table | A budget alone: that is `budgets`, a row in `docs/ARCH.md` |

**Outputs:** a confirmed brief, the size and the conditions. They are written to files in phases 1 and 2.

**Exit criteria:** the user confirmed the summary, or is not there and every open point has a default; every question is answered or deliberately deferred.

## Phase 1. Scope and out-of-scope

**Goal:** write down what will be built and what will not.

**Read:** [05, DOMAIN](05-documentation-system.md#domain).

**Steps:**

1. Create `docs/DOMAIN.md` from the template. Its `## Scope` section holds the roles, the features and what is out of scope. The pitch and the status line go to the root agent file and the README, not here.
2. List roles, with the hierarchy if one applies (e.g. `STUDENT < PROFESSOR < ADMIN`). A project with one user has no roles: delete the table.
3. List features grouped by role or area, one line each. A **feature area** is a group of features with its own data and rules that would get its own folder; count them (4 or more at size M is the `areas` condition).
4. Write the **out-of-scope** list with the guard sentence: "Do not build these without a recorded decision."
5. Write the domain rules, glossary and invariants only if the domain has them. Delete the sections it does not.
6. Draft the stages: at M and L for the roadmap of phase 7, at S for the Next list of the root agent file.

**Outputs:** `docs/DOMAIN.md`; the pitch, status line and stages ready for later phases.

**Exit criteria:** every feature is in scope or out of scope; nothing is "maybe".

## Phase 2. Seed the decision log

**Goal:** record the decisions already made so nobody re-argues them later.

**Read:** [05, Decision log](05-documentation-system.md#decision-log).

**Steps:**

1. Create `docs/DECISIONS.md` from the template: one numbered table, `| # | Date | Decision | Reason |`.
2. Seed it. Each line is one entry, when it applies:
   - Harness size, and the manifest conditions that hold.
   - Each stack slot, with its reason.
   - Repository layout (single app or workspace) and the architecture shape.
   - Contract source; persistence.
   - Hosting or distribution.
   - License and visibility.
   - Language policy.
   - Accessibility target (UI).
   - Change flow: pull requests, who approves, the commit rule, the co-author line.
   - Design critic, if one was chosen.
   - Every default taken without the user's confirmation, marked as such.
3. Create an ADR file from [adr.md](../templates/docs/adr.md) only for a decision that needs a measurement or a risk table (the `measured` condition): a library chosen after a benchmark, a budget with an exception. A budget on its own is a row of the budgets table in `docs/ARCH.md`.

**Outputs:** `docs/DECISIONS.md`, optional `docs/adr/0001-*.md`.

**Exit criteria:** every stack slot has a decision with a reason.

## Phase 3. Adapt the architecture

**Goal:** turn the stack-agnostic architecture into this project's `ARCH.md` and `RULES.md`.

**Read:** [03](03-architecture.md): the [invariants](03-architecture.md#the-12-invariants), [layers](03-architecture.md#layers-and-the-dependency-rule), [contracts first](03-architecture.md#contracts-first), [enforcement](03-architecture.md#enforcement), the [Definition of Done](03-architecture.md#definition-of-done), the [technology slot table](03-architecture.md#technology-slot-table) and the part of [Adapting to other shapes](03-architecture.md#adapting-to-other-shapes) that matches. With a user interface also [the unit](03-architecture.md#the-unit-one-folder-a-suffix-grammar), [view and logic](03-architecture.md#view-and-logic) and [atomic levels](03-architecture.md#atomic-levels). [13, writing rules](13-writing-and-presentation.md#2-writing-rules-for-generated-text).

**Steps:**

1. Copy [ARCH.md](../templates/docs/ARCH.md) and fill it with real folder names: the layers, the dependency rule and how a tool enforces it, how a unit is laid out in this stack, the contract strategy, the Definition of Done, the technology slots; in a retrofit whose code does not follow the file yet, the Target section. Keep only the layers the project has (a layer may be one file) and delete what the markers do not cover for it. Short is right for size S: about 40 lines for a script, about 50 for a command-line tool.
2. With budgets, fill the budgets table: target next to measured, "not measured yet" at bootstrap.
3. Copy [RULES.md](../templates/docs/RULES.md): terse rules in the stack's own idiom. Delete the ones that do not apply; 8 is fine, and none is invented to reach a number.
4. Pick the boundary enforcement (lint rule, compiler setting, library versus binary target, import checker, a test that scans imports) and plan its configuration for phase 4. Where it cannot be configured before code exists, `docs/ARCH.md` says "planned" and names the tool.

**Outputs:** `docs/ARCH.md`, `docs/RULES.md`.

**Exit criteria:** an agent could create a new unit from ARCH.md alone, without asking where it goes.

## Phase 4. Repository skeleton and tooling

**Goal:** a repository where every check runs green on a skeleton.

**Read:** [09, the single entry script](09-development-workflow.md#8-the-single-entry-script) and [CI](09-development-workflow.md#11-ci); [10, test strategy by layer](10-quality-and-testing.md#1-test-strategy-by-layer), and with a UI [accessibility](10-quality-and-testing.md#5-accessibility). With env vars or services: [09, environment variables](09-development-workflow.md#9-environment-variables), [Docker patterns](09-development-workflow.md#10-docker-patterns) and [11, secrets and environment](11-security-baseline.md#5-secrets-and-environment).

**Steps:**

1. If the stack has an official generator, run it **first**, while the folder holds nothing it would refuse or overwrite (or run it in a temporary folder and move the result in). Create the repository first (step 2) when the generator would create one on another default branch. A generator may create its own git repository and ignore file: keep one repository and merge the ignore files. Its demo files (sample page, logo, counter, example test) are part of what you just generated: removing or replacing them is not "deleting an existing file" and needs no yes.
2. `git init -b main` if there is no repository yet. Add `.editorconfig` and `.gitattributes`, and merge the ignore snippet into `.gitignore`.
3. Shape the folders as `docs/ARCH.md` says. No empty abstractions: a layer with no code yet gets no placeholder.
4. Set up the toolchain: formatter, linter with the boundary rule, a type check where the stack has a separate one, the test runner, and with a UI the end-to-end and accessibility checks.
   - Pin the runtime version in the stack's own file (`.nvmrc`, `rust-toolchain.toml`, `.python-version`, `go.mod`), to a version already installed. With several installed, pin the newest one the project's tools support, not whatever the shell defaults to. Installing a toolchain needs a yes.
   - Installing the project's own dependencies with its package manager (`npm install`, `cargo fetch`, `pip install` into a virtual environment) is part of the bootstrap and needs no separate yes. An install that hangs is retried once without the audit step (`npm install --no-audit --no-fund`), and reported either way.
   - Boundary enforcement with no code yet: configure it where the stack allows (a lint rule on folders, a library and a binary target, a compiler setting). Otherwise record it in `docs/ARCH.md` as planned, with the tool; do not fake it with a placeholder file.
   - When the generator's versions conflict with the tools the user asked for, keep what the user asked for, pin the version that works, and record it as a decision.
   - When nothing is installed and nothing may be (a standard-library project), the checks are what the language ships: a compile or syntax check and the built-in test runner. Record that as a decision.
5. Create **one entry point** for every command (root package scripts, a `Makefile`, a `justfile`, `scripts/dev.sh`, or the stack's own tool) with the verbs lint, test, run and help, plus build where there is something to build and format and format check where the stack has a formatter; with services also up, down and logs. The stack's own tool counts (`cargo`, package scripts, `make`). No prompt when there is no terminal.
6. With a database or service: `docker-compose.yml` for infrastructure only, bound to `127.0.0.1`, non-default host ports, a profile for tests.
7. With env vars: `.env.example` with every variable commented, and a schema in the code that fails at start when one is missing.
8. Hosted on GitHub: CI from [ci.yml](../templates/github/workflows/ci.yml) with the jobs the [sizing table](#sizing-minimal-vs-full-harness) gives this size, an operating-system matrix only when the project targets several, and the other `github/` rows of the manifest that hold.
9. Add one trivial test per layer that has code, so the runners are proven to work.
10. Run every check the project has: lint, format check, type check, tests, build.

**Outputs:** the skeleton, configs, entry point, CI workflow, `.env.example` (if env vars).

**Exit criteria:** every check passes locally; the commands are listed in one place.

## Phase 5. Agent harness

**Goal:** the agent files, permissions, hooks, reviewers and skills that make the workflow automatic.

**Read:** [06, agent files](06-agent-harness.md#agent-files-agentsmd-and-claudemd), [settings](06-agent-harness.md#settingsjson-the-allowlist) and, with hooks, [hooks](06-agent-harness.md#hooks); [07, the lens catalog](07-review-agents.md#3-the-lens-catalog) and [enforcement levels](07-review-agents.md#9-enforcement-levels); with a design critic, [08, third-party skills](08-skills.md#15-third-party-skills).

**Steps:**

1. Write `AGENTS.md` from [the template](../templates/root/AGENTS.template.md): pitch, status, "Where things are", layout, commands, workflow, project rules. Keep it a router, 60 lines or fewer. Size S keeps the Verify section, the review rule and a Next list in it.
2. Write `CLAUDE.md` from [its template](../templates/root/CLAUDE.template.md): `@AGENTS.md` plus imports of the always-loaded core (ARCH, RULES, and DESIGN with a UI).
3. Generate `.claude/settings.json` with [`tools/make-settings.sh`](../tools/make-settings.sh): one `--allow` per safe command written exactly as it is run, `--services`, `--format-hook` and `--gate` only when they apply. A command that forwards free arguments to a shell is not safe to allow. The tool refuses verbs that delete data, migrate, deploy, publish, push or commit; do not add them by hand. An existing settings file is merged by hand.
4. Install every `claude/` row of the [manifest](../templates/manifest.tsv) that holds for this size and these conditions, and no other:
   - Hooks: fill the formatter branch of each language the project uses and delete the others; fill reviewers, checks and main branch in the gate.
   - Reviewers: fill each one's context with the docs this project really has; delete the lines that name a doc or command it does not have.
   - Skills (M and L): `new-feature`, `verify`, `review-change`, the user-only `close-stage`, and `pr-review` when changes land through pull requests.
5. With a design critic chosen in phase 0: ask before installing it (project scope, pinned version), record it, and fill its name in the workflow of `AGENTS.md`.
6. Size L: in each app folder a nested `AGENTS.md` (3-6 bullets) with a one-line `CLAUDE.md` holding `@AGENTS.md` ([04](04-context-engineering.md#nested-agent-files)).
7. With the gate installed, run its test ([06](06-agent-harness.md#stop-the-review-gate)) on a throwaway change, then revert it.

A reviewer file written in this session is not registered until the agent restarts. To run one now, launch a general agent told to read `.claude/agents/<name>.md`. No reviewer runs on a new project's bootstrap: the first review is of the first change. (A retrofit does run them once, as an audit; findings in files you just added are fixed without a second review.)

The commit rule from question 12 (ask before each commit or not, the co-author line) goes into the project rules of `AGENTS.md`. The bootstrap commit itself is part of what the user asked for: it does not wait for a per-commit approval.

**Outputs:** `AGENTS.md`, `CLAUDE.md`, `.claude/settings.json`, `.claude/hooks/*`, `.claude/agents/*`, `.claude/skills/*`.

**Exit criteria:** hook scripts pass `bash -n`; the settings file names only hooks that exist. If the gate is installed, its test passes.

## Phase 6. Documentation set

**Goal:** the docs the manifest gives this project, each within its cap.

**Read:** the section of [05](05-documentation-system.md#the-catalog) for each doc you write, and the [context budget](04-context-engineering.md#context-budget). For `SECURITY.md`: [11, the SECURITY doc](11-security-baseline.md#13-the-security-doc). For `DESIGN.md`: [12, the DESIGN doc](12-design-system.md#11-the-design-doc). For concept docs: [04](04-context-engineering.md#path-scoped-concept-docs).

**Steps:**

1. Copy and fill every `docs/` row of [`templates/manifest.tsv`](../templates/manifest.tsv) that holds for this size and these conditions. In `SECURITY.md` and `DEPLOY.md`, delete the sections whose marker does not apply; what remains describes this project.
2. With concept docs: `paths:` frontmatter, a link `.claude/rules/<area>.md -> ../../docs/concepts/<area>.md` each, and a line in the concept index of `AGENTS.md`.
3. In a workspace, a `SUMMARY.md` per package from [module-SUMMARY.md](../templates/docs/module-SUMMARY.md).
4. Fill the "Where things are" table in `AGENTS.md` so every doc is reachable.
5. With integrations: a free-form `docs/integrations/<service>.md` each.

**Outputs:** `docs/*`, `CHANGELOG.md`, `.claude/rules/*` links.

**Exit criteria:** every doc is linked from `AGENTS.md`; no doc repeats another. At M and L, measure the always-loaded size ([04](04-context-engineering.md#measuring-context-size)).

## Phase 7. Roadmap

**Goal:** the stages ahead, each with an acceptance criterion.

**Read:** [05, Roadmap](05-documentation-system.md#roadmap).

**Steps:**

1. M and L: copy [ROADMAP.md](../templates/docs/ROADMAP.md). Stage 0 is the bootstrap. Split the scope into stages that each deliver something a human can try, each with a measurable criterion.
2. S: a short Next list in `AGENTS.md` is enough.
3. Retrofit: the features exist already, so the stages are what is left to do (audit findings, migration steps), not the features.

**Outputs:** `docs/ROADMAP.md`, or the Next list.

**Exit criteria:** every in-scope feature belongs to a stage (in retrofit: exists, or belongs to a stage); every stage has a testable criterion.

## Phase 8. Verify, first commit, publish

**Goal:** a clean first commit and, if wanted, a published repository.

**Read:** [13, the README template](13-writing-and-presentation.md#7-the-readme-template).

**Steps, in this order:**

1. Run every check from the entry point. Report as a pass/fail table. Do not claim a step you did not run.
2. Write the README from [the template](../templates/root/README.md), and the LICENSE only from what the user chose. At bootstrap little works yet: say what exists and what is planned.
3. Run [`tools/verify.sh`](../tools/verify.sh) on the project and fix every FAIL. Report each WARN with the reason for leaving it (the stamp warning goes away in step 6).
4. Run the checks again if steps 2 or 3 changed files the formatter or linter covers.
5. Walk the [bootstrap checklist](../checklists/bootstrap.md) and fix what it finds.
6. Write `.tadpole-kit.stamp` and seal it with [`tools/stamp.sh`](../tools/stamp.sh), last. If a listed file changes after sealing, seal again.
7. Commit on `main` (the bootstrap is the only commit made there): `chore: bootstrap repository`, with a body listing what was created, and the co-author line only if the user chose one in phase 0.
8. Clone the commit into a temporary folder and run the checks there, so nothing depends on an untracked file. If something fails: fix it, seal again and amend the bootstrap commit. Nothing is published yet, so amending is safe.
9. **Ask before publishing.** Creating a remote and pushing is outward-facing. When approved:
   ```bash
   gh repo create {{OWNER}}/{{REPO}} --{{VISIBILITY}} --source . --push \
     --description "{{ONE_SENTENCE}}. ~ {{STACK_LIST}}"
   ```

From here on, work happens on branches: `stage-N-<slug>` with a roadmap, `feat/<slug>` or `fix/<slug>` without one.

**Exit criteria:** the checks pass on a clean clone; the stamp is sealed and committed; CI is green on the remote, if published.

## Retrofit mode: the project already exists

Apply the playbook to an existing repository without a rewrite. The phases change like this:

| Phase | In retrofit |
|---|---|
| 0 | The repository answers many questions: read it first (README, manifests, folder tree, git log), then confirm instead of asking |
| 1 to 3 | Describe what exists. `ARCH.md` states the architecture **as it is**, plus a "Target" section for where it should go |
| 4 | Add only what is missing. Never `git init`, never a generator, never move or rename. An existing commit convention stays |
| 5 to 7 | As usual, merging into existing files. In 7 the features exist already: the stages are what is left to do (audit findings, migration steps) |
| 8 | No commit on the main branch and no bootstrap commit: small commits on one branch (`chore/agent-harness`), the stamp in the last one. `verify.sh` gets the starting commit as its second argument, so only added files are judged; run it before that last commit. The clean-clone check clones the work branch. An existing README or license is not rewritten: propose additions as a diff |

Doing the whole retrofit in one go, follow the phases in order, as changed above. The table below is the order of value, for a retrofit done in steps over days or weeks: each step is useful on its own.

| Step | Do | Cost | Payoff |
|---|---|---|---|
| 1 | Inventory without changing anything: agent files, docs, scripts, CI, lint and test setup, folder structure. Write a 10-line summary and confirm it | Low | Shared understanding |
| 2 | Pick the size, then show a gap table (area, what exists, what this size expects, proposed action) before changing anything. With the user away, the gap table goes in the final report | Low | The user sees the whole plan |
| 3 | Write a router `AGENTS.md` and `CLAUDE.md` with commands and a "Where things are" table pointing to existing docs | Low | Immediate token savings |
| 4 | Generate `.claude/settings.json`; gitignore `settings.local.json`; remove any committed local settings with absolute paths | Low | Fewer prompts, safer |
| 5 | Create `docs/DECISIONS.md` and backfill the 5-10 decisions everyone already relies on | Low | Stops re-arguing |
| 6 | Add the reviewer agents the [manifest](../templates/manifest.tsv) gives this size, plus the `verify` skill (M and L; S: a Verify section in AGENTS.md). Run them once on the whole repository as an audit; record the findings as a roadmap stage, or at S add them to the Next list beside the drafted stages. Findings in files you just added are fixed without a second review, not listed | Medium | Finds existing issues |
| 7 | Write `ARCH.md` and `RULES.md` describing the code as it is. Do not move files yet | Medium | Agents stop adding inconsistency |
| 8 | Enforce one boundary with a tool (the most violated one). Fix violations in a dedicated commit | Medium | The rule holds from now on |
| 9 | Split a large always-loaded doc into concept docs loaded on demand. Measure before and after | Medium | Large token savings |
| 10 | Add the hooks the manifest gives this size | Low | The process runs without anyone remembering it |
| 11 | Migrate folders toward the target architecture area by area, each in its own stage, only with approval | High | Long-term consistency |

Rules for retrofit:

- Never overwrite an existing file without showing the diff and getting a yes. Merge instead of replacing (`.gitignore`, the settings file, an existing agent file). Appending ignore lines is fine; any other edit of an existing file, with the user away, goes to "Needs you" as a diff.
- A folder with code and no git repository: ask before `git init`; with the user away, work without commits and say so.
- Never mix a structural migration with a feature change in one commit.
- Describe reality first, then the target. A doc that describes an architecture the code does not follow misleads every agent that reads it.
- A bug the audit finds in existing code is reported, not fixed in passing.
- At size S, when the audit findings would push the root agent file over 60 lines: write them in a `docs/AUDIT.md` note and link it from the Next list.
- Retrofit commits on the work branch are part of what the user asked for: they do not wait for a per-commit approval. Later work follows the project's commit rule.

## Upgrading a bootstrapped project

The stamp written in phase 8 records, for each file, the template it came from, what that template looked like and what the file looked like. [`tools/upgrade-plan.sh`](../tools/upgrade-plan.sh) compares that with the kit installed now and names an action per file. The `upgrade-project` skill applies the plan.

| The template | The file in the project | Action |
|---|---|---|
| Did not change | Anything | Keep |
| Changed | As the kit wrote it | Refresh from the new template, with the project's values |
| Changed | Edited by the project | Show a diff; the user decides |
| Gone from the kit | Anything | The file stays; the stamp line goes |
| New in the manifest for this size and these conditions | Absent | Add, or offer when the row is optional |
| The same | Present, written by the project | Leave it |
| Any | Deleted by the project | Leave it out |

A file the user chose to keep stays marked as edited, so the next upgrade offers the diff again. A project without a stamp is a [retrofit](#retrofit-mode-the-project-already-exists).

## Common mistakes

| Mistake | Fix |
|---|---|
| Writing a 500-line CLAUDE.md on day one | Router file plus docs; see [04](04-context-engineering.md) |
| Adding every reviewer lens to a 200-line script | Use the sizing table |
| Decisions agreed in chat but never written | Phase 2 produces a file |
| Empty template sections left in place | Delete sections that do not apply |
| Publishing without asking | Phase 8 step 9 waits for a yes |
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
