# 09. Development workflow

The day-to-day loop from a planned stage to a reviewed, approved and recorded commit. Also covers branching, commits, versioning, the single entry script, Docker, CI and releases.

## Contents

- [1. The stage loop](#1-the-stage-loop)
- [2. Roadmap and milestones](#2-roadmap-and-milestones)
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

Work is cut into **stages** (also called milestones or steps). Each stage has a scope and an acceptance criterion in the roadmap, and ends in the same way.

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
  | 2. implement layer by layer (model, service, API, UI, docs) |
  |    each layer's tests green before the next                 |
  +------------------------------+------------------------------+
                                 v
  +-------------------------------------------------------------+
  | 3. checks: lint, format, typecheck, unit, build (+ e2e)     |
  +------------------------------+------------------------------+
                                 v
  +-------------------------------------------------------------+
  | 4. DESIGN CRITIQUE (UI changes, optional): critic skill     |
  |    (e.g. impeccable critique + audit), fix what is clear    |
  +------------------------------+------------------------------+
                                 v
  +-------------------------------------------------------------+
  | 5. HUMAN VALIDATION (UI changes): stop, ask the user to     |
  |    try it. Do not validate visuals alone. Adjust until ok.  |
  +------------------------------+------------------------------+
                                 v
  +-------------------------------------------------------------+
  | 6. review: N read-only reviewers in parallel (chapter 07)   |
  +------------------------------+------------------------------+
                                 v
  +-------------------------------------------------------------+
  | 7. fix confirmed findings, log follow-ups, rerun checks     |
  +------------------------------+------------------------------+
                                 v
  +-------------------------------------------------------------+
  | 8. record: ROADMAP status + history row with verdicts,      |
  |    decision log entries, CHANGELOG [Unreleased], memory     |
  +------------------------------+------------------------------+
                                 v
  +-------------------------------------------------------------+
  | 9. commit (Conventional Commits) on the stage branch        |
  +------------------------------+------------------------------+
                                 v
  +-------------------------------------------------------------+
  | 10. PRE-PR PASS: pr-review on the whole branch vs the base, |
  |     findings to the user, fix the approved ones             |
  +------------------------------+------------------------------+
                                 v
  +-------------------------------------------------------------+
  | 11. push / open PR only when asked; merge is the human's    |
  |     every push that updates the PR repeats step 10          |
  +-------------------------------------------------------------+
```

| Step | Who | Done when |
|---|---|---|
| 1 Plan | Agent, human confirms if a decision is needed | Layers and docs to touch are listed |
| 2 Implement | Agent | Every layer has passing tests |
| 3 Checks | Agent | All commands green, outputs read (not assumed) |
| 4 Design critique | Agent with a critic skill (UI only, optional) | Clear findings fixed, the rest listed for the human |
| 5 Validate | **Human** | Explicit "ok" in this conversation |
| 6 Review | Reviewer subagents | All verdicts collected |
| 7 Fix | Agent | Confirmed findings fixed, checks green again |
| 8 Record | Agent | Roadmap, decisions, changelog updated in the same change |
| 9 Commit | Agent, after approval | One logical commit (or a few) on the stage branch |
| 10 Pre-PR pass | Agent (`pr-review` skill), human picks the fixes | Findings shown, approved ones fixed, "Pre-empt the reviewer" lines ready for the PR |
| 11 PR | Agent opens it when asked; **human merges** | PR open with the template filled |

Step 4 runs before the human on purpose, and the human keeps the final word on how it looks. Rules in [12](12-design-system.md#10-visual-review-agents-vs-humans).

A re-run of the checks (with e2e for UI), steps 6 to 9 and an approval before the commit can be packed into a skill that only the user starts: [`../templates/claude/skills/close-stage/SKILL.md`](../templates/claude/skills/close-stage/SKILL.md). Step 10 is the [`pr-review`](../templates/claude/skills/pr-review/SKILL.md) skill. The command opens with a gate: only run it if the user already validated the stage (browser, device or CLI) in this conversation; otherwise stop and ask for validation.

> Origin: a public-transparency portal (stage loop and `/close-stage`), a gym-management monorepo (skill chain), frog-devland ("every milestone ends with the 4-agent workflow").

## 2. Roadmap and milestones

`docs/ROADMAP.md` is the single source of progress. Template: [`../templates/docs/ROADMAP.md`](../templates/docs/ROADMAP.md).

```markdown
## How a stage closes
Checks green, design critique (UI, optional), human validated, reviewers run, findings fixed, docs updated, commit.

| # | Delivery | Acceptance criterion | Status |
|---|---|---|---|
| 0 | Bootstrap: git, docs, agent harness, CI | `{{CHECK_CMD}}` green on a clean clone | ✅ |
| 1 | Auth and roles | Each role sees only its screens; denied paths tested | ✅ |
| 2 | Catalog | 1k items list in under 200 ms | ✅ (validate) |
| 2.5 | Audit and fixes | All high findings from stage 1-2 closed | ◐ |
| 3 | Export | CSV matches DB totals | |

## History
| Date | Stage | Reviewer verdicts | Pending / follow-ups |
|---|---|---|---|
| 2026-11-20 | 2 | security: approved · quality: fix -> fixed | none |
```

| Convention | Meaning | Why |
|---|---|---|
| Milestone 0 is the bootstrap | Git, docs, harness, CI, first commit | The project is agent-ready before the first feature |
| Acceptance criterion per row | A checkable sentence ("data matches Task Manager") | "Done" is not a feeling |
| Decimal inserted milestones | `7.5 Audit and fixes`, `7.6`, `7.7` | Insert work without renumbering history |
| `✅ (validate)` | Done by the agent, not yet verified by a human | Honest status for autonomous runs |
| `◐` | In progress | |
| History ledger | One row per closed stage with reviewer verdicts | Evidence of what was checked |

## 3. Implementing layer by layer

Build from the inside out. Each layer's tests pass before the next one starts.

| Order | Layer | Tests at this layer |
|---|---|---|
| 1 | Data model / schema / migration | Migration applies on a clean DB |
| 2 | Domain service (rules) | Unit tests incl. role and invariant rules |
| 3 | Entry point (route, action, command, handler) | Integration: happy path, validation error, allowed role, role below denied |
| 4 | Secondary entry (MCP, CLI, events) | Parity with the main entry |
| 5 | Generated clients / contracts | Drift check (regenerate, `git diff --exit-code`) |
| 6 | UI | Component tests; loading, empty and error states; skeletons |
| 7 | E2E for the user flow | One spec per flow |
| 8 | Docs | Updated in the same change |

Why: a bug found at layer 2 costs one unit test. The same bug found in e2e costs a debugging session across every layer.

## 4. Branching

Rule: **never commit directly to `main`**. One branch per stage or feature.

| Prefix | Use | Example |
|---|---|---|
| `stage-N-` | A roadmap stage | `stage-3-export` |
| `feat/` | Feature outside the stage plan | `feat/email-invites-import` |
| `fix/` | Bug fix | `fix/session-expiry` |
| `perf/` | Performance work | `perf/arena-library` |
| `docs/` | Docs-only restructuring | `docs/concept-split` |
| `chore/` | Tooling, versions, deps | `chore/version-0.1.1` |

Merge with a PR (squash or merge commit, pick one and write it in the root agent file). Keep `main` releasable.

Exception: a solo project built locally before publishing can start on `main` with a first commit. Switch to branches as soon as the repo is public.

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

Co-Authored-By: {{AGENT_NAME}} <{{AGENT_EMAIL}}>
```

| Part | Rule | Why |
|---|---|---|
| Subject | Imperative, under ~72 chars, no period | Readable in `git log --oneline` |
| Body | Bullets: what changed, by layer | Reviewers and future agents read history |
| `Docs:` line | Every doc touched | Proves docs moved with the code |
| Trailer | Co-author line when an agent wrote it | Honest attribution |
| One logical change per commit | Split unrelated changes | Easy revert and bisect |
| No em dashes in messages | Writing rule (see [13](13-writing-and-presentation.md)) | Consistency |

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

Sizes: M+ copies the skill (bootstrap phase 5). S projects that use PRs keep the rule as one line in `AGENTS.md`.

## 8. The single entry script

One command for everything: `./scripts/dev.sh <command>`, a `Makefile`, or root package scripts. Agents and humans use the same commands, and the allowlist in `settings.json` names its safe verbs one by one.

| Command | Does |
|---|---|
| `up` / `down` / `reset` | Start, stop, wipe the local stack |
| `logs` / `ps` / `shell` | Inspect |
| `migrate <name>` / `seed` | DB changes and demo data |
| `gen` | Regenerate clients and contracts |
| `test [part\|all]` | Run tests for one part or all |
| `lint` / `format` | Quality |
| `build` / `preview` | Production build locally |
| `help` | List commands |

Anatomy:

```bash
#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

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

| Feature | Why |
|---|---|
| Creates `.env` on first run | Clone, run, works |
| Prints URLs and demo logins after `up` | The human can try things immediately |
| Detects no TTY | Agents and CI never hang on an interactive prompt |
| Runs toolchains in containers | No local SDK install needed (a mobile SDK can run in a container for analyze and test) |
| Non-default host ports | Runs next to other projects without conflicts |

> Origin: a gym-management monorepo (`dev.sh`), magista-rpg and a public-transparency portal (root package scripts with `prod:*` and `docker:*` groups), blocari-cms (`run-dev.sh` with `trap` cleanup).

## 9. Environment variables

**Triple rule**: every new variable goes into

1. the **validation schema** (the app fails fast on boot if it is missing or insecure in production),
2. **`.env.example`**, with a comment and how to generate it (`openssl rand -base64 48`),
3. the **deploy doc** variable table.

```bash
# --- Session -------------------------------------------------------------
# HMAC secret for session cookies. Generate: openssl rand -base64 48
# Development-only value below: never reuse it in production.
SESSION_SECRET=dev-only-change-me
```

The security reviewer checks the triple rule on every diff. Template: see [`../templates/claude/agents/security-reviewer.md`](../templates/claude/agents/security-reviewer.md).

## 10. Docker patterns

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

Template: [`../templates/github/workflows/ci.yml`](../templates/github/workflows/ci.yml).

| Job | Steps | Notes |
|---|---|---|
| `backend` (or `core`) | lint, format check, typecheck, unit, integration (real DB service), build | Integration uses a DB service container, no mocks |
| Drift check | `{{GENERATE_CMD}} && git diff --exit-code` | Generated specs and clients are committed and must be current |
| `web` / `ui` | lint, format check, typecheck, test, build | |
| `mobile` / other clients | analyze, format check, test | Can run inside a container image |
| `e2e` | needs the other jobs; build prod image, `compose up --wait`, run e2e, dump logs on failure | One worker if tests share state |

Settings worth copying:

```yaml
on:
  push: { branches: [main] }
  pull_request:
concurrency:
  group: ci-${{ github.ref }}
  cancel-in-progress: true
```

- **Pin the toolchain** (language version, linter version) and write why next to it ("a new lint must not break a release by surprise").
- Cache dependencies.
- Same formatter version in CI, in the container and in the editor hook.

## 12. Releases

Template: [`../templates/github/workflows/release.yml`](../templates/github/workflows/release.yml).

```text
git tag vX.Y.Z && git push origin vX.Y.Z
   -> workflow on tags v*
   -> pinned toolchain, cache
   -> lint (warnings as errors), test, build --release
   -> package  {{PROJECT_NAME}}-X.Y.Z-{{PLATFORM}}.{{EXT}}
   -> SHA256SUMS.txt
   -> GitHub release with generated notes, assets attached
```

Why checksums: users and package managers can verify downloads. Why generated notes: the Conventional Commits history already says what changed.

For apps distributed through stores, a separate manual pipeline (for example a mobile build service triggered on demand) is fine. For servers, a `deploy.sh` or `prod:*` scripts with `init`, `up`, `update`, `backup`, `restore`, `logs`.

> Origin: frog-devland (`release.yml`, pinned toolchain, checksums), magista-rpg (`prod:*` scripts sharing a `common.sh` with `require_env` and `wait_healthy`).

## 13. Gotchas

| Gotcha | Handling |
|---|---|
| GPG signing times out in an agent session (no pinentry) | Leave changes staged, stop, and give the human the exact commit command to run |
| Agent wants to push or merge | Not without an explicit request. Write it in the root agent file and in commands |
| PR updated without a new pre-PR pass | The rule says "every push that updates it"; the pass always diffs the whole branch against the base |
| Dependency added on host but container still old | A `docker:deps` (or `rebuild-deps`) command and a note in memory |
| Framework version newer than the agent's training | The "this is NOT the framework you know, read the installed docs" block (see [04](04-context-engineering.md)) |
| Settings with absolute paths | Use `$CLAUDE_PROJECT_DIR` or relative paths. See [14](14-case-studies.md) |
| README describes hooks that changed | The docs reviewer checks README claims against reality |
| Interactive CLIs hang the agent | No-TTY fallback in the entry script |
| Session opened from a parent folder | Project agents and commands are not registered; open the session at the repo root |

---

## Related

- [02. Bootstrap playbook](02-bootstrap-playbook.md): milestone 0
- [05. Documentation system](05-documentation-system.md): ROADMAP, DECISIONS, CHANGELOG
- [07. Review agents](07-review-agents.md): step 6 of the loop
- [08. Skills](08-skills.md): the skill chain that implements the loop, and third-party skills (design critic)
- [10. Quality and testing](10-quality-and-testing.md): what the checks run
- [12. Design system](12-design-system.md): step 4 and the visual review split
- Templates: [ROADMAP](../templates/docs/ROADMAP.md), [DECISIONS](../templates/docs/DECISIONS.md), [CHANGELOG](../templates/docs/CHANGELOG.md), [ci.yml](../templates/github/workflows/ci.yml), [release.yml](../templates/github/workflows/release.yml), [PR template](../templates/github/pull_request_template.md), [close-stage](../templates/claude/skills/close-stage/SKILL.md), [pr-review](../templates/claude/skills/pr-review/SKILL.md)
- Checklists: [stage close](../checklists/stage-close.md), [definition of done](../checklists/definition-of-done.md)
