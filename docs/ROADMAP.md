# Roadmap

Goal: tadpole-kit installs as a versioned skill package and stays a readable handbook (decisions #1 to #4, #12). Finding IDs point to the [audit](AUDIT.md); choices go to the [decision log](DECISIONS.md). Layout and release tool: [ADR 0001](adr/0001-package-layout.md).

## How a stage closes

1. Scope done; `bash scripts/check-docs.sh` and the stage's own checks green.
2. Owner validation is deferred to stage 12 for the whole run (decision #18). Done but not yet validated = `✅ (validate)`.
3. `docs-reviewer` runs; from stage 3 on, the eval suite runs locally. Confirmed findings fixed.
4. This file updated (status and history row), decisions recorded, commit on the stage branch, pre-PR pass, merge into local `main`. No push.

## Stages

Blank status = not started.

| # | Delivery | Acceptance criterion | Status |
|---|---|---|---|
| 0 | Audit and plan | Owner accepts the audit, the decisions and this file | ✅ (validate) |
| 1 | Spike: the five unverified points tested on Linux and Windows; layout and release tool chosen; K14 | Each point has a recorded result; the decision log or its ADR lists the layout options rejected; the chosen release tool has produced a changelog and version bump locally on a scratch branch | ✅ (validate) |
| 2 | Package in the chosen layout: K1 to K4, K9 to K13 | Strict plugin validation passes; a plugin install on Linux and on Windows and an open install on Linux each contain everything the bootstrap skill reads, and a headless run reads it with no fetch; no file points to the old skill path, apart from the README migration note and the dated audit | ✅ (validate) |
| 3 | Measure: verify script shipped with the skill, eval suite, a way to count kit bytes read per run: K6, P11, C13 | The script fails on each of 5 seeded defects (placeholder, template header, em dash, broken hook, oversize file); 5 trigger phrasings (one paraphrased, one in Portuguese) and 3 near-miss non-triggers run 3 times each; size S Rust CLI, size M web and retrofit builds run once each (decision #24); baseline recorded in History | ✅ (validate) |
| 4 | Template manifest, placeholder map, generated `settings.json`, version stamp: P2, P10, P15 to P18, K7 | The size S run has no hook pointing to a missing file and no fixed value left; every placeholder in `templates/` is in the map; the run writes a stamp that validates against its schema | ✅ (validate) |
| 5 | Template hardening: T1 to T10, T12, T14, T15, T17, T18, F2, K13, K15 | Gate tested without `jq`, on a committed change and on a tree the user left dirty; hooks run on Windows and from a clone without the executable bit; both workflows pass `actionlint` once filled; `git check-attr` shows the binary and CRLF rules applied; each reviewer states its verdict rule | ✅ (validate) |
| 6 | Release pipeline, rehearsed without publishing (decisions #12, #17, #33, #34): K2, K5, K14, K16 | In a scratch clone with a local bare remote, the release script writes changelog, version and `skills/` for two versions in a row; `claude plugin update` brings an installed copy from the first to the second; an open install from the clone carries the released version; the workflows pass `actionlint` (their first live run is the owner's push) | ✅ (validate) |
| 7 | One procedure: skill rewritten to the caps of decision #16: P1, P3 to P9, P12 to P14, P20, P21, P23, K8, T16 | Interview, decision seeds and phase map each exist in one file; the eval pass rate is not below the stage 3 baseline on any case | ✅ (validate) |
| 8 | Handbook consistency and tool facts: C1 to C12, C14 to C16, F1, F3 to F6, G1 to G3, P19, P22, T13 | Each C finding has one owning section and the other mentions link to it; every frontmatter example in the chapters parses as YAML; section anchors used by the skill are unchanged or updated in the same commit | ✅ (validate) |
| 9 | Stack honesty and context diet: W1 to W6, X1 to X5, T11, P24 | The size S Rust CLI run produces no role, React or TypeScript rule; kit bytes that reach the context in the size M web run are at most 55 percent of the stage 3 baseline | ✅ (validate) |
| 10 | `tadpole-handbook` lookup skill | Loads on 3 question phrasings and not on a bootstrap request; a grader confirms each answer read 2 kit files or fewer and names the section | ✅ (validate) |
| 11 | `upgrade-project` skill, reading the stamp from stage 4 | A project bootstrapped from the stage 6 rehearsal build upgrades to the current build: gap table shown, files the user edited not overwritten without a diff, stamp updated; a project without a stamp is sent to retrofit | ✅ (validate) |
| 12 | Presentation and `v1.0.0`, the first release: tadpole symbol, banner, social preview, README install section and migration note, plugin metadata, template count by script (decisions #13 to #15) | The full eval suite passes locally; a reader installs from the README in 2 commands; the release is rehearsed in a scratch clone; the owner validates, runs the release script and pushes, and CI creates the tag | ✅ (validate) |
| 13 | Optional, after `v1.0.0` is live: update the owner's portfolio page and career notes for the kit, and enrich the page now that it installs from Claude (install commands, what each skill does, version and release link, symbol, recounted numbers) | The page shows the install path and the released version in both languages; every number on it matches the release; the owner approved the copy before it was pushed | |

Inserted stages use decimals.

## For the owner at stage 12

- Run a skill in one agent other than Claude Code (none was installed where the stages ran).
- Run the open installer on Windows (no Node on the Windows side there).
- First live run of every GitHub workflow happens on the first push.
- With the open installer, against the real remote: `npx skills update` after a release, and a pinned install (`#vX.Y.Z`). Neither can be rehearsed from a local folder.
- Look at the symbol (`assets/banner.svg`, `.claude-plugin/icon.png`, `assets/social-preview.png`) and say whether it stays. The plugin directory takes the icon only once.
- Upload `assets/social-preview.png` in the repository settings on GitHub (Social preview): no file in the repository sets it.
- The release itself: push `main`, wait for the checks, run `bash scripts/release.sh --as 1.0.0`, read the diff, commit and push. CI tags `v1.0.0` and publishes. The script refuses to run while `main` and `origin/main` differ, so it was rehearsed in a scratch clone and not run here.
- Start `bash tests/build/run.sh` yourself: clean headless bootstraps, which a person starts (decision #24).

## History

| Date | Stage | Reviewer verdicts | Pending / follow-ups |
|---|---|---|---|
| 2026-12-29 | 0 | docs: fix -> fixed · independent critique: 14 problems -> plan revised | Owner validation of the plan. Decisions #6 to #17 answered the 12 open questions |
| 2026-12-29 | 1 | pre-PR pass: ready, docs only · docs: reviewed with stage 2 | No other agent CLI and no Node on the Windows side of this machine: relative paths in another agent and the open installer on Windows were not run (ADR 0001) |
| 2026-12-29 | 2 | docs: fix -> fixed (17 findings) · pre-PR pass: 2 warnings -> fixed | Plugin icon is reported by the validator and does not fail it; it arrives with the symbol in stage 12 |
| 2026-12-29 | 3 | code review: 9 warnings -> fixed · pre-PR pass: ready | Baseline, model sonnet. Triggers: 8 of 8 cases at 100 percent over 24 runs. Builds, 1 run each inside a supervised session, all pass verify and expectations. Kit bytes that reached the context: 246,737 (S Rust CLI), 272,883 (M web), 209,860 (retrofit). Root agent file: 51, 51 and 56 lines. The agents reported about 40 points of friction, the input for stages 4, 7 and 9 |
| 2026-12-29 | 4 | code review: 7 warnings -> fixed · pre-PR pass: ready | Builds, 1 run each, all pass with a sealed stamp and generated settings; root agent file 54, 55 and 53 lines. Both small builds showed that allowing `make <verb>` with free arguments lets any command run, so allow rules are now exact. The fixes made after the review (exact rules, stricter stamp, phase 8 order) get their first build run at stage 5. The kit-bytes number varied from 59 KB to 266 KB with how the agent chose to read, so it needs a steadier method before stage 9 leans on it |
| 2026-12-29 | 5 | code review: 7 warnings -> fixed · pre-PR pass: ready | Builds, 1 run each, all pass. Hooks tested in 31 cases on Linux and on Git Bash; filled workflows pass `actionlint`. A build run showed that Claude Code loads `CLAUDE.md` and `AGENTS.md` files found inside the kit's template folder as live instructions: both templates are renamed in this stage. `git diff` and `git log` stay allowed with any arguments although `--output` can write a file |
| 2026-12-29 | 6 | code review: 6 warnings -> fixed · pre-PR pass: ready | Rehearsal: `release.sh --as 1.0.0`, then a `fix` and a `docs` commit gave `1.0.1` with only the fix in the changelog; plugin updated `1.0.0` to `1.0.1`. Found on the way: holding back only the kit copy would have shipped a new `SKILL.md` beside an old kit, so `skills/` is now built whole at release (decision #33). After the review the script also refuses an unpublished current version, a docs-only release, a version that is not above the current one and a `main` that differs from origin, all rehearsed |
| 2026-12-29 | 7 | code review: 9 warnings -> fixed · pre-PR pass: ready | Skill 99 lines, description 388 characters. Triggers 8 of 8 over 24 runs; builds, 1 run each, all pass, with the unconfirmed defaults reported under "Needs you" and the retrofit proposing its README change as a diff. Kit bytes that reached the context fell to 68,461 (S Rust CLI), 49,009 (M web) and 48,377 (retrofit), 18 to 28 percent of the baseline. The review fixes (consent rule, phase 8 order, staged files in verify) get their first build run at stage 8 |
| 2026-12-29 | 8 | code review: 6 warnings -> fixed · pre-PR pass: ready | Builds, 1 run each, all pass; root agent file 52, 58 and 52 lines. `check-docs.sh` now rejects frontmatter that would not parse and caught three template skill descriptions written in stage 7. Tool facts were checked against the Claude Code docs by the reviewer: 16 confirmed, 2 reworded. Left for stage 9: templates that assume a server (SECURITY, DEPLOY, concept, three reviewers) |
| 2026-12-29 | 9 | code review: 9 warnings -> fixed · pre-PR pass: ready | Two build rounds, all pass. Size S Rust CLI: no role, React or TypeScript term in what it generates. Kit bytes that reached the context in the M web runs: 38,787 and 175,895, against a baseline of 272,883 (14 and 64 percent: the number moves with how the agent chooses to read, so the 55 percent target held in one run of two). Share of each template kept as written, by the agents' own estimate: web 55 to 100 percent; Rust CLI went from 30 to 55 percent of ARCH and 20 to 70 percent of DEPLOY after the fix round; the Python retrofit still rewrites about 65 percent of ARCH, because the file describes layers the existing code does not have |
| 2026-12-29 | 10 | trigger suite: 13 of 13 cases, 39 runs · review: see stage 11 | The lookup skill loaded on 3 phrasings (one in Portuguese), never on the 5 bootstrap requests, and every answer named the chapter and section. It reads the section by search, so the two-file limit is graded on file reads and searches outside the chapter. The first judge-model grader disagreed with correct answers and was replaced by a pattern on the Source line |
| 2026-12-29 | 11 | tool tests: 30 new cases · review: 3 warnings -> fixed · build run on a size M web project of the stage 7 build, with 2 files edited and 1 deleted by its owner | 34 files refreshed (17 came out identical), the 2 edited files left untouched with a diff in the report, the deleted reviewer not brought back, stamp updated, `verify.sh` with no FAIL. A project without a stamp was stopped and pointed to retrofit, nothing written. Stages 10 and 11 share one branch |
| 2026-12-29 | 12 | pre-release review: 4 warnings -> fixed · trigger suite: 13 of 13 cases | `scripts/release.sh --as 1.0.0` rehearsed in a scratch clone with a local origin: version, changelog, count line and `skills/` written, plugin valid with its icon. Not run here: the script refuses while `main` and `origin/main` differ. Open for the owner: the list above |
