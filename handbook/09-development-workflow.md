# 09. Development workflow

The day-to-day loop from a planned stage to a reviewed, approved and recorded commit. Also covers branching, commits, versioning, the single entry script, Docker, CI and releases.

## Contents

- [1. The stage loop](#1-the-stage-loop)
- [2. Roadmap and stages](#2-roadmap-and-stages)
- [3. Implementing layer by layer](#3-implementing-layer-by-layer)
- [4. Branching](#4-branching)
- [5. Commits](#5-commits)
- [6. Versioning and changelog](#6-versioning-and-changelog)
- [7. Pull requests](#7-pull-requests)
- [8. The single entry script](#8-the-single-entry-script)
- [9. Environment variables](#9-environment-variables)
- [10. Docker patterns](#10-docker-patterns)
- [11. CI](#11-ci)
- [12. Releases](#12-releases)
- [13. Gotchas](#13-gotchas)
- [Related](#related)

---

## 1. The stage loop

Work is cut into **stages**: the unit of delivery in the roadmap. Each stage has a scope and an acceptance criterion there, and ends in the same way. A **step** is one box of this loop.

```text
  +-------------------------------------------------------------+
  | 0. pick the next stage in docs/ROADMAP.md                   |
  |    create branch  stage-N-short-name                        |
  +------------------------------+------------------------------+
                                 v
  +-------------------------------------------------------------+
  | 1. plan: read the stage's docs, list layers, flag decisions |
  |    out of scope or contradicts decisions? -> STOP and ask   |
  +------------------------------+------------------------------+
                                 v
  +-------------------------------------------------------------+
  | 2. implement layer by layer (model, service, entry, UI,     |
  |    docs); each layer's tests green before the next          |
  +------------------------------+------------------------------+
                                 v
  +-------------------------------------------------------------+
  | 3. THE CHECKS, all green (defined below)                    |
  +------------------------------+------------------------------+
                                 v
  +-------------------------------------------------------------+
  | 4. DESIGN CRITIQUE (UI, optional): critic skill             |
  |    (e.g. impeccable critique + audit), fix what is clear    |
  +------------------------------+------------------------------+
                                 v
  +-------------------------------------------------------------+
  | 5. HUMAN VALIDATION (observable behavior): stop, ask the    |
  |    user to try it. UI adds a visual check. Adjust until ok. |
  +------------------------------+------------------------------+
                                 v
  +-------------------------------------------------------------+
  | 6. review: N read-only reviewers in parallel (chapter 07)   |
  +------------------------------+------------------------------+
                                 v
  +-------------------------------------------------------------+
  | 7. fix confirmed findings, log follow-ups, rerun the checks |
  +------------------------------+------------------------------+
                                 v
  +-------------------------------------------------------------+
  | 8. record: ROADMAP status + history row with verdicts,      |
  |    decision log entries, CHANGELOG [Unreleased]             |
  +------------------------------+------------------------------+
                                 v
  +-------------------------------------------------------------+
  | 9. OWNER APPROVAL: show verdicts, fixes and follow-ups;     |
  |    wait for an explicit approve (the project's commit rule) |
  +------------------------------+------------------------------+
                                 v
  +-------------------------------------------------------------+
  | 10. commit (Conventional Commits) on the stage branch       |
  +------------------------------+------------------------------+
                                 v
  +-------------------------------------------------------------+
  | 11. PRE-PR PASS (with pull requests): pr-review on the      |
  |     whole branch vs the base, findings to the user, fix the |
  |     approved ones                                           |
  +------------------------------+------------------------------+
                                 v
  +-------------------------------------------------------------+
  | 12. PR (with pull requests): push / open it only when       |
  |     asked; merge is the human's. Every push that updates    |
  |     the PR repeats step 11                                  |
  +-------------------------------------------------------------+
```

| Step | Who | Done when |
|---|---|---|
| 1 Plan | Agent, human confirms if a decision is needed | Layers and docs to touch are listed |
| 2 Implement | Agent | Every layer has passing tests |
| 3 Checks | Agent | [The checks](#the-checks) green, outputs read (not assumed) |
| 4 Design critique | Agent with a critic skill (UI only, optional) | Clear findings fixed, the rest listed for the human |
| 5 Validate | **Human** | Explicit "ok" in this conversation ([human validation](#human-validation)) |
| 6 Review | Reviewer subagents | All verdicts collected |
| 7 Fix | Agent | Confirmed findings fixed, the checks green again |
| 8 Record | Agent | Roadmap, decisions, changelog updated in the same change |
| 9 Approve | **Human** | Explicit approve after seeing verdicts, fixes and follow-ups ([owner approval](#owner-approval)) |
| 10 Commit | Agent | One logical commit (or a few) on the stage branch |
| 11 Pre-PR pass (with pull requests) | Agent (`pr-review` skill), human picks the fixes | Findings shown, approved ones fixed, "Pre-empt the reviewer" lines ready for the PR |
| 12 PR (with pull requests) | Agent opens it when asked; **human merges** | PR open with the template filled |

After the commit of step 10 the agent gives the user a summary: verdicts, fixes, pending items and the next stage.

Step 4 runs before the human on purpose, and the human keeps the final word on how it looks. Rules in [12](12-design-system.md#10-visual-review-agents-vs-humans). Step 11 is the [`pr-review`](../templates/claude/skills/pr-review/SKILL.md) skill.

### The checks

"The checks" means one set, here and wherever another chapter or checklist says it: **lint, format check, type check (where the stack has a separate one), tests and build**, plus **end-to-end** when a user flow changed in a project with a UI. A check the stack does not have is left out: no format check without a formatter, no build when there is nothing to build. They run from the [entry point](#8-the-single-entry-script), and the agent reads each output. CI runs them at every size, except end-to-end, which joins at L ([CI](#11-ci)). The full set runs locally before a change is called done. Where each one also runs (hook, CI, release): [10](10-quality-and-testing.md#10-where-the-checks-run).

### Human validation

Every stage with observable behavior is validated by the human before the reviewers run: in a browser, on a device, or by running the CLI or the API. A UI change adds a visual check (look, layout, feel), which agents do not judge. A change with nothing to observe (docs only) skips the step and says so.

Why before review: review spent on a version the human is about to change is wasted ([01](01-principles.md#5-humans-validate-agents-review)).

### Owner approval

The validation of step 5 covered the stage, not the reviewer fixes. Before the commit the agent shows the verdicts, what the fixes changed and the follow-ups, and waits for an explicit approve. The step follows the project's commit rule from the [interview](02-bootstrap-playbook.md#phase-0-brief-and-interview) (question 12; default: ask before each commit), written in the project rules of the root agent file.

### One change or a whole stage

Two skills pack the end of the loop, from review to the approval before the commit. Both start by checking step 5: without a validation in this conversation, they stop and ask for it.

| Skill | Use it for | Who starts it |
|---|---|---|
| [`review-change`](../templates/claude/skills/review-change/SKILL.md) | A single change outside a roadmap stage (a feature, a fix) | The agent, after `verify` |
| [`close-stage`](../templates/claude/skills/close-stage/SKILL.md) | Closing a roadmap stage: the checks again, review, fixes, the roadmap record, approval, commit | Only the user: `/close-stage N` (`disable-model-invocation: true`). The agent asks the user to run it |

`new-feature` ends in `/close-stage` inside a roadmap stage and in `review-change` outside one.

> Origin: a public-transparency portal (stage loop and `/close-stage`), a gym-management monorepo (skill chain), frog-devland ("every milestone ends with the 4-agent workflow").

## 2. Roadmap and stages

`docs/ROADMAP.md` is the single source of progress. Its format (the "How a stage closes" header, the stages table, the history table) is shown once, in [05, Roadmap](05-documentation-system.md#roadmap), and ships as [`../templates/docs/ROADMAP.md`](../templates/docs/ROADMAP.md).

| Convention | Meaning | Why |
|---|---|---|
| Stage 0 is the bootstrap | Git, docs, harness, CI, first commit | The project is agent-ready before the first feature |
| Acceptance criterion per row | A checkable sentence ("data matches Task Manager") | "Done" is not a feeling |
| Decimal inserted stages | `7.5 Audit and fixes`, `7.6`, `7.7` | Insert work without renumbering history |
| `✅ (validate)` | Done by the agent, not yet verified by a human | Honest status for autonomous runs |
| `◐` | In progress | |
| History ledger | One row per closed stage with reviewer verdicts | Evidence of what was checked |

## 3. Implementing layer by layer

Build from the inside out. Each layer's tests pass before the next one starts. Layer names are those of [03](03-architecture.md#the-data-edge-entry-service-model). Take the order of the project's shape and skip the rows it does not have.

**Server app or API (with a UI or clients):**

| Order | Layer | Tests at this layer |
|---|---|---|
| 1 | Schema and model (contract, migration, persistence) | Migration applies on a clean DB |
| 2 | Service (business rules; permissions, with roles) | Unit tests of the rules and their edge cases |
| 3 | Entry (route, command, handler, event) | Integration through the real entry |
| 4 | Second entry over the same service (MCP, CLI, events) | Integration through that entry |
| 5 | Generated clients / contracts | Drift check (regenerate, `git diff --exit-code`) |
| 6 | UI | Component tests; loading, empty and error states; skeletons |
| 7 | E2E for the user flow | One spec per flow |
| 8 | Docs | Updated in the same change |

**Command-line tool or library:**

| Order | Layer | Tests at this layer |
|---|---|---|
| 1 | Types and pure functions | Unit tests, edge cases |
| 2 | Service: the rules, with I/O (files, network, clock) behind a function or interface | Unit tests with fakes or temporary files |
| 3 | Command or public function (the entry) | CLI: run the built tool, assert exit code, stdout and stderr. Library: tests through the public API only |
| 4 | Docs and usage: help text, README usage, `docs/API.md`, doc examples | Doc examples run as tests where the stack supports it |

**UI without a backend (single-page app):**

| Order | Layer | Tests at this layer |
|---|---|---|
| 1 | Schema, types and pure rules | Unit tests |
| 2 | Storage adapter (the model: browser storage or a remote API) behind an interface | Unit tests against a fake or an in-memory store |
| 3 | Service (rules; role checks, with roles) | Unit tests with a fake adapter |
| 4 | UI: logic unit, then view | Component tests; loading, empty and error states |
| 5 | E2E for the user flow, with the accessibility check | One spec per flow |
| 6 | Docs | Updated in the same change |

Which tests a layer must always have (and under which condition): [10, tests that must always exist](10-quality-and-testing.md#2-tests-that-must-always-exist).

Why: a bug found at layer 2 costs one unit test. The same bug found in e2e costs a debugging session across every layer.

## 4. Branching

Rule: **never commit directly to `main`**. One branch per stage or feature. One exception: the bootstrap commit of a new project, whatever its size ([02, phase 8](02-bootstrap-playbook.md#phase-8-verify-first-commit-publish)).

| Prefix | Use | Example |
|---|---|---|
| `stage-N-` | A roadmap stage | `stage-3-export` |
| `feat/` | Feature outside the stage plan | `feat/email-invites-import` |
| `fix/` | Bug fix | `fix/session-expiry` |
| `perf/` | Performance work | `perf/arena-library` |
| `docs/` | Docs-only restructuring | `docs/concept-split` |
| `chore/` | Tooling, versions, deps | `chore/version-0.1.1` |

Merge with a PR (squash or merge commit, pick one and write it in the root agent file). Keep `main` releasable.

## 5. Commits

[Conventional Commits](https://www.conventionalcommits.org/) in the language chosen for the repo.

| Type | Use |
|---|---|
| `feat` | User-visible capability (use `feat`, not `feature`) |
| `fix` | Bug fix |
| `perf` | Performance only |
| `refactor` | No behavior change |
| `test` | Tests only |
| `docs` | Docs only |
| `ci` | CI and release pipelines |
| `chore` | Tooling, deps, version bumps |
| `release` | Release commit (`release: v0.1.1`) |
| `feat!` / `BREAKING CHANGE:` | Breaking change |

Scopes name the app or package in a monorepo: `feat(app):`, `fix(panel):`, `perf(web,app):`, `chore(deploy):`, `docs(roadmap):`.

A full message:

```text
feat(api): duplicate a plan for another member

- POST /plans/:id/duplicate, minimum role PROFESSOR, ownership checked
- PlanService.duplicate copies exercises and resets progress
- MCP tool duplicate_plan with REST parity test
- Generated clients updated

Docs: docs/API.md, docs/DECISIONS.md (#62), CHANGELOG.md, docs/ROADMAP.md
```

| Part | Rule | Why |
|---|---|---|
| Subject | Imperative, under ~72 chars, no period | Readable in `git log --oneline` |
| Body | Bullets: what changed, by layer | Reviewers and future agents read history |
| `Docs:` line | Every doc touched | Proves docs moved with the code |
| Agent co-author trailer | The project's policy, default off: added only when the commit rule from the interview (question 12) asks for one | Attribution is the owner's choice, recorded per project |
| One logical change per commit | Split unrelated changes | Easy revert and bisect |
| No em dashes in messages | Writing rule (see [13](13-writing-and-presentation.md#2-writing-rules-for-generated-text)) | Consistency |

This section owns the commit rules; [13](13-writing-and-presentation.md#5-commit-and-pr-text) keeps only the writing style.

## 6. Versioning and changelog

[SemVer](https://semver.org/) and [Keep a Changelog](https://keepachangelog.com/). Template: [`../templates/docs/CHANGELOG.md`](../templates/docs/CHANGELOG.md).

```text
during work:   every user-visible change adds a line under [Unreleased]
at release:    [Unreleased] -> [X.Y.Z] - YYYY-MM-DD, bump version files,
               commit "release: vX.Y.Z", tag vX.Y.Z, push tag -> release workflow
```

```markdown
## [Unreleased]
### Added
- Professors can duplicate a plan for another member (Decision #62).
### Changed
- API: `GET /plans` now paginates (breaking for clients older than 0.4).
```

| Rule | Why |
|---|---|
| Written in user terms | The changelog is for people, not for git |
| API changes called out | Client authors need them |
| Cite decision numbers | Links the why |
| Version bump busts caches where relevant | Example: a web package version used as a static asset cache key |

## 7. Pull requests

Template: [`../templates/github/pull_request_template.md`](../templates/github/pull_request_template.md).

A PR description contains: goal in user terms, stage number, how to test, checks run (with results), reviewer verdicts, docs touched, intentional decisions, follow-ups. The agent may open the PR when asked; **merging is the human's call**.

**Pre-PR pass (rule).** Before the push that opens a PR and before **every** push that updates it, run the [`pr-review`](../templates/claude/skills/pr-review/SKILL.md) skill on the whole branch against the PR base, not only on the last commit.

| Rule | Why |
|---|---|
| Whole branch vs base | An update push can make an earlier commit wrong (a renamed helper, a test that no longer covers the branch) |
| Runs after the reviewer lenses and checks, never instead of them | It looks only at what those skip: misleading names, unexplained casts, duplicated rules, untested branches, fail-open fallbacks, missing limits |
| Findings go to the human first; fix only the approved ones | The human owns the scope of the PR |
| A finding that changes a product rule is a question | Permissions and limits are decisions, recorded in `docs/DECISIONS.md` |
| "Pre-empt the reviewer" lines go into the PR description | An intentional decision written down is a comment the reviewer does not need to make |
| Docs-only PR: may skip, **must say so** | Same rule as the review lenses ([07](07-review-agents.md#8-timing-when-to-review)) |

Sizes M and L get the skill when changes land through pull requests (see the manifest). S projects that use PRs keep the rule as one line in `AGENTS.md`.

## 8. The single entry script

One place for every command. Agents and humans use the same commands, and the allowlist in `settings.json` names its safe verbs one by one.

**The stack's own tool counts as the entry point.** Write a wrapper only when the project needs verbs the tool lacks.

| Project | Entry point | Notes |
|---|---|---|
| Rust | `cargo` (`cargo test`, `cargo clippy`, `cargo fmt --check`, `cargo build`, `cargo run`) | A verb cargo lacks may be an alias in `.cargo/config.toml` |
| Node, with or without a UI | The `scripts` of the root `package.json` | In a workspace, root scripts delegate to the packages |
| Python, Go, mixed stacks | A `Makefile`, a `justfile` or `scripts/dev.sh` | |
| With services (database, storage) | `scripts/dev.sh` or root scripts with `up`, `down`, `logs` | The anatomy below |
| Dependency-free script | A `Makefile` or `scripts/dev.sh` of a few lines, or the commands listed in the root agent file | |

Verbs, by condition:

| Verb | Exists when |
|---|---|
| `lint`, `test`, `run`, `help` | Always. Where the tool has no help verb, the list of commands in the root agent file is the help |
| `format`, `format check` | The stack has a formatter. No formatter (a standard-library project that installs nothing): no format verbs, recorded as a decision |
| `build` | There is something to build. An interpreted script has no build verb; a syntax or compile check takes its place in [the checks](#the-checks) |
| `typecheck` | The stack has a type check separate from the build |
| `up` / `down` / `reset`, `logs` / `ps` / `shell` | With services |
| `migrate <name>` / `seed` | With a database |
| `gen` | With generated clients or contracts |
| `preview` | With a production build to try locally |

Rules for every entry point:

| Rule | Why |
|---|---|
| Detects no TTY and takes a non-interactive path | Agents and CI never hang on an interactive prompt |
| Exits non-zero on failure and prints the failing step | A caller can trust the result without reading everything |
| The `run` verb of a command-line tool keeps the caller's working directory | The tool acts on the folder the user is in: do not `cd` to the repository root before running the user's command |
| With env vars: creates `.env` from `.env.example` on first run | Clone, run, works |
| With services: prints URLs and demo logins after `up`; non-default host ports | The human can try things immediately; runs next to other projects |
| With a toolchain that is heavy to install: runs it in a container | No local SDK install needed (a mobile SDK can run in a container for analyze and test) |

Anatomy of a wrapper script (a project with services and a database):

```bash
#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."              # not before a CLI's run verb: see the table

ensure_env() {                       # first run: create .env from the example
  [ -f .env ] || { cp .env.example .env; echo "Created .env from .env.example"; }
}

cmd_migrate() {
  if [ -t 0 ]; then                  # interactive terminal: normal flow
    {{MIGRATE_INTERACTIVE_CMD}} "$1"
  else                               # no TTY (CI, agents): non-interactive path
    {{MIGRATE_NON_INTERACTIVE_CMD}} "$1"
  fi
}

case "${1:-help}" in
  up)      ensure_env; docker compose up -d --wait; print_urls_and_demo_logins ;;
  test)    shift; run_tests "${1:-all}" ;;
  migrate) shift; cmd_migrate "$1" ;;
  help|*)  usage ;;
esac
```

> Origin: a gym-management monorepo (`dev.sh` with 17 subcommands and TTY detection), magista-rpg and a public-transparency portal (root package scripts with `prod:*` and `docker:*` groups), blocari-cms (`run-dev.sh` with `trap` cleanup).

## 9. Environment variables

Only with env vars. A project that reads none has no `.env.example` and no env schema: skip this section.

**Triple rule**: every new variable goes into

1. the **validation schema** (the program fails fast at start if it is missing or insecure in production),
2. **`.env.example`**, with a comment and how to generate it (`openssl rand -base64 48`),
3. the **deploy doc** variable table (without a deploy doc: the README).

```bash
# --- Session -------------------------------------------------------------
# HMAC secret for session cookies. Generate: openssl rand -base64 48
# Development-only value below: never reuse it in production.
SESSION_SECRET=dev-only-change-me
```

The security reviewer checks the triple rule on every diff. Template: see [`../templates/claude/agents/security-reviewer.md`](../templates/claude/agents/security-reviewer.md).

## 10. Docker patterns

Only with services (a database, storage, a cache, or a server that ships as an image). A tool, a library or a static site with nothing to start has no Docker files.

| Pattern | Snippet / note | Why |
|---|---|---|
| Dev compose runs only infra | DB, object storage, cache | App runs on host with hot reload, or in a dev stage |
| Profiles | `profiles: [test]` for an e2e app and a test DB | One file, several modes |
| Required vars | `${SESSION_SECRET:?Set SESSION_SECRET}` | Compose refuses to start without secrets |
| YAML anchors | `x-app-env: &app-env` reused by app, migrate, worker | No duplicated env blocks |
| Localhost binds | `127.0.0.1:5433:5432` | DB is not exposed on the network |
| Non-default ports | `5433`, `3333` | Coexists with other projects |
| Test DB on tmpfs | `tmpfs: /var/lib/postgresql/data` | Fast, always clean |
| One-shot migrate service | `migrate` runs and exits before `app` | Deterministic startup |
| Multi-stage Dockerfile | `base -> deps -> dev -> build -> prod` | Small, reproducible images |
| Non-root runtime | `USER node` (or equivalent) | Basic hardening |
| Build secrets | `RUN --mount=type=secret,id=db_url ...` | Never in `ARG`/`ENV` layers |
| Healthchecks + `--wait` | `docker compose up -d --wait` | Scripts and e2e start when ready |
| Reverse proxy in prod | Caddy for automatic HTTPS and HSTS | Minimal TLS setup |
| Dependencies in volumes | `node_modules` in a named volume, plus a "rebuild deps" command | Container and host do not fight |

## 11. CI

Template: [`../templates/github/workflows/ci.yml`](../templates/github/workflows/ci.yml). One `checks` job runs [the checks](#the-checks) through the entry point; split it only when the project has parts with different toolchains.

| Project | Jobs | Notes |
|---|---|---|
| Command-line tool, library, script | One job: lint, format check, tests, build (or the syntax check) | No services. A library adds the packaging dry run step the template carries commented out (`npm pack --dry-run`, `cargo publish --dry-run`, `python -m build`) |
| Single-page app, static site | One job: the checks. With user flows, e2e and the accessibility checks against the built site | No service container; serve the build output |
| Server app with a database | `backend` (or `core`): the checks, integration tests against a real DB service container, no mocks | |
| With generated code | Drift check: `{{GENERATE_CMD}} && git diff --exit-code` | Generated specs and clients are committed and must be current |
| Several apps (web, mobile, other clients) | One job per app, each in its own toolchain | Can run inside a container image |
| Full `e2e` (L, or when the project asks for it) | Needs the other jobs; build the production image, `compose up --wait`, run e2e, dump logs on failure | One worker if tests share state |

What runs at which size:

| Step | S | M | L |
|---|---|---|---|
| Lint, tests, and build when there is something to build | Yes | Yes | Yes |
| Format check | Yes, when the project has a formatter | Same | Same |
| Type check | Yes, when the stack has a separate one | Same | Same |
| Drift check | With generated code | Same | Same |
| Accessibility checks (with a UI) | Local only | Worth a small job of their own, even without the full e2e job ([10](10-quality-and-testing.md#5-accessibility)) | Yes, in the e2e job |
| Full e2e | Local only | Local only, unless the project asks for it | With user flows |

**Operating-system matrix.** Add it when the project targets several systems (a tool people install on Linux, macOS and Windows), not by default. The template carries it commented out:

```yaml
jobs:
  checks:
    strategy:
      fail-fast: false
      matrix:
        os: [ubuntu-latest, macos-latest, windows-latest]
    runs-on: ${{ matrix.os }}
```

Keep lint and format check on one system (`if: matrix.os == 'ubuntu-latest'`); run tests and build on all. A shell step on Windows needs `shell: bash` when it uses the entry script.

Settings the template carries:

```yaml
on:
  push: { branches: [main] }
  pull_request:
concurrency:
  group: ci-${{ github.ref }}
  cancel-in-progress: ${{ github.event_name == 'pull_request' }}
```

- **Branch filter.** With pull requests, pushes are checked on the main branch only and every pull request is checked. Without pull requests, delete the `branches` line so every branch is checked.
- **Cancel in progress** only for pull requests: a new push to a pull request replaces the run before it, and a run on the main branch always finishes.
- The build step goes when there is nothing to build.

- **Pin the toolchain** (language version, linter version) and write why next to it ("a new lint must not break a release by surprise").
- Cache dependencies.
- Same formatter version in CI, in the container and in the editor hook.

## 12. Releases

How a release leaves the repository depends on how people get the project.

| Distribution | Release is | Notes |
|---|---|---|
| Binaries or installers | A tag that triggers [`release.yml`](../templates/github/workflows/release.yml): checks, build, package, checksums, GitHub release | The flow below |
| Registry package (npm, crates.io, PyPI) | In this order: the version bump in the manifest (with the changelog notes, if the project keeps a changelog), the tag, then the publish command (`npm publish`, `cargo publish`, `twine upload` or the registry's trusted publishing from CI) | Publishing cannot be undone: it needs a yes each time, and a dry run first. Prefer trusted publishing (OIDC) over a long-lived token in secrets |
| Static site | The build output deployed by the host: GitHub Pages (an Actions workflow that uploads the build folder), Netlify, Cloudflare Pages, Vercel. A deploy workflow of its own, not part of `ci.yml` | GitHub Pages on a **private** repository needs a paid plan: on a free plan make the repository public or pick another host. Set the base path when the site is served from a subfolder |
| Cloned script | A tag and a changelog entry; users pull | Nothing to build or upload |
| Server | A `deploy.sh` or `prod:*` scripts with `init`, `up`, `update`, `backup`, `restore`, `logs` | Steps in `docs/DEPLOY.md` |
| App stores | A separate manual pipeline (for example a mobile build service triggered on demand) | |

Binaries, with the template:

```text
git tag vX.Y.Z && git push origin vX.Y.Z
   -> workflow on tags v*
   -> pinned toolchain, cache
   -> the checks (lint with warnings as errors), build --release
   -> package  {{PROJECT_NAME}}-X.Y.Z-{{PLATFORM}}.{{EXT}}
   -> SHA256SUMS.txt
   -> GitHub release with generated notes, assets attached
```

Why checksums: users and package managers can verify downloads. Why generated notes: the Conventional Commits history already says what changed.

> Origin: frog-devland (`release.yml`, pinned toolchain, checksums), magista-rpg (`prod:*` scripts sharing a `common.sh` with `require_env` and `wait_healthy`).

## 13. Gotchas

| Gotcha | Handling |
|---|---|
| GPG signing times out in an agent session (no pinentry) | Leave changes staged, stop, and give the human the exact commit command to run |
| Agent wants to push or merge | Not without an explicit request. Write it in the root agent file and in the skills that commit |
| PR updated without a new pre-PR pass | The rule says "every push that updates it"; the pass always diffs the whole branch against the base |
| Dependency added on host but container still old | A `docker:deps` (or `rebuild-deps`) command and a note in memory |
| Framework version newer than the agent's training | The "this is NOT the framework you know, read the installed docs" block (see [04](04-context-engineering.md)) |
| Settings with absolute paths | Use `$CLAUDE_PROJECT_DIR` or relative paths. See [14](14-case-studies.md) |
| README describes hooks that changed | The docs reviewer checks README claims against reality |
| Interactive CLIs hang the agent | No-TTY fallback in the [entry point](#8-the-single-entry-script) |
| A dependency install hangs in an agent session | Retry once without the audit step (`npm install --no-audit`), then report it |
| Session opened from a parent folder | Project agents and skills are not registered; open the session at the repo root |

---

## Related

- [02. Bootstrap playbook](02-bootstrap-playbook.md): stage 0
- [05. Documentation system](05-documentation-system.md): ROADMAP, DECISIONS, CHANGELOG
- [07. Review agents](07-review-agents.md): step 6 of the loop
- [08. Skills](08-skills.md): the skill chain that implements the loop, and third-party skills (design critic)
- [10. Quality and testing](10-quality-and-testing.md): where the checks run, tests that must always exist
- [12. Design system](12-design-system.md): step 4 and the visual review split
- Templates: [ROADMAP](../templates/docs/ROADMAP.md), [DECISIONS](../templates/docs/DECISIONS.md), [CHANGELOG](../templates/docs/CHANGELOG.md), [ci.yml](../templates/github/workflows/ci.yml), [release.yml](../templates/github/workflows/release.yml), [PR template](../templates/github/pull_request_template.md), [close-stage](../templates/claude/skills/close-stage/SKILL.md), [pr-review](../templates/claude/skills/pr-review/SKILL.md)
- Checklists: [stage close](../checklists/stage-close.md), [definition of done](../checklists/definition-of-done.md)
