# Audit 2026-12-29

A dated snapshot: findings from a full read of the repository before turning it into a versioned skill. Each finding has an ID, a severity and the [roadmap](ROADMAP.md) stage that fixes it. Line numbers refer to commit `0a25296`. This file is not updated as stages close; progress is tracked in the roadmap. Read it on demand, never import it.

Severity: **H** an agent following the kit produces a wrong, broken or unsafe result. **M** ambiguity, drift or wasted context. **L** polish.

Short names: `SKILL` = `.claude/skills/bootstrap-project/SKILL.md`, `h/NN` = `handbook/NN-*.md`, `c/` = `checklists/`, `t/` = `templates/`.

## Contents

- [Root causes](#root-causes)
- [K. Packaging](#k-packaging)
- [P. Bootstrap procedure](#p-bootstrap-procedure)
- [T. Templates](#t-templates)
- [C. Contradictions between chapters](#c-contradictions-between-chapters)
- [F. Tool facts](#f-tool-facts)
- [W. Stack bias](#w-stack-bias)
- [X. Context cost and duplication](#x-context-cost-and-duplication)
- [G. Terms](#g-terms)
- [Verified as correct](#verified-as-correct)
- [Open decisions for the owner](#open-decisions-for-the-owner)
- [Proposals](#proposals)
- [Not verified yet](#not-verified-yet)

## Root causes

| # | Cause | Shows up as |
|---|---|---|
| 1 | The bootstrap procedure is written three times (`SKILL`, `h/02`, `c/bootstrap.md`) and only the sizing table has a declared owner | Every P finding |
| 2 | Chapters paste whole templates as examples, so each template has two or three copies | X3, P24, C10 |
| 3 | Two source vocabularies (MVC from one project, service layers from another) were merged without picking one | C3, W1, W2 |
| 4 | Nothing mechanical checks the output: verification is prose, and the kit has no test run of its own skill | P9, P10, P11, K6 |
| 5 | The skill cannot leave the repository: it needs sibling folders that no installer carries | K1 |

## K. Packaging

| ID | Sev | Finding | Fix | Stage |
|---|---|---|---|---|
| K1 | H | The skill reads `handbook/` and `templates/` through `../../..` (`SKILL`:16). The README install step ("copy the folder to `~/.claude/skills/`", `README.md`:28) leaves them behind, so the installed skill has to clone the repo at run time | Each skill folder carries what it reads, addressed by paths relative to its `SKILL.md`. `${CLAUDE_SKILL_DIR}` is Claude Code only and would stay a literal string in other agents | 2 |
| K2 | H | No plugin manifest, no marketplace file, no version anywhere. A user cannot install, pin or update | `.claude-plugin/plugin.json` and `marketplace.json` with `source: "./"`; the version never set in both | 2, 6 |
| K3 | M | `user-invocable: true` in frontmatter is the default in Claude Code and is not a field of the open Agent Skills spec | Remove it. Keep to `name`, `description`, `license`, `compatibility`, `metadata`, `allowed-tools` | 2 |
| K4 | M | The skill lives in `.claude/skills/`. Open installers scan both `skills/` and `.claude/skills/`, and a plugin install would show a second copy | Move to root `skills/`; no copy under `.claude/` | 2 |
| K5 | M | Commit types do not match what a release tool reads. Content changes are committed as `docs:`, which cuts no release, yet for this repo the docs are the product | Convention: a change in what the skill does or generates is `feat:` or `fix:`; `docs:` is for README and meta | 6 |
| K6 | M | No evaluation of triggering or output. Chapter 08 section 16 asks for it and the kit does not do it for its own skill | `evals/` suite plus a deterministic verify script | 3 |
| K7 | M | A bootstrapped project keeps no record of which kit version and size produced it, so there is nothing to upgrade from | Stamp file written in phase 8 | 4 |
| K9 | M | A skill folder installed on its own carries no license notice; the MIT text stays at the repository root | `LICENSE` copy and `license: MIT` in each skill | 2 |
| K10 | M | `SKILL`:17-18 shallow-clones whatever URL the user gives and then follows the instructions found there, unpinned. The repository has no security policy for a skill that runs with the user's permissions and installs hooks | Remove the run-time clone once the skill is self-contained; add `SECURITY.md` | 2 |
| K11 | M | `scripts/check-docs.sh` skips only `./templates/*`, so copied templates inside skill folders will fail the link check; `.claude/agents/docs-reviewer.md` does not cover `docs/` or `skills/` | Update both with the layout | 2 |
| K12 | M | People who copied the skill to `~/.claude/skills/` clone `main` at run time and read `handbook/`, `templates/` and `checklists/` at the root | Those three folders never move; migration note in the README | 2 |
| K13 | M | The owner works on Windows and WSL, the audit found three Windows-only defects (T4, T5, F5), and nothing is ever run on Windows | Windows run in the stage checks for packaging and hooks | 2, 5 |
| K14 | M | The two channels disagree on what a version is. A plugin stays on its pinned version until a bump; the open installers follow the default branch unless the user adds `@vX.Y.Z` | Decide in stage 1 (see proposals) | 1, 6 |
| K15 | L | The repository's own workflow (`.github/workflows/docs.yml`) has the defects T8 finds in the templates: action on a moving tag, no `permissions` block | Fix with T8 | 5 |
| K16 | L | No contributor guide, no commit-title check, no pull request template, although releases will be derived from commit titles | Add with the release pipeline | 6 |
| K8 | L | `SKILL` breaks chapter 08's own rules: description 516 characters (cap 400), body 167 lines (cap 150), no `Never` and no `Next` section | Rewrite to the rules, or change the rules to the documented limits (see F3) | 7 |

## P. Bootstrap procedure

| ID | Sev | Finding | Fix | Stage |
|---|---|---|---|---|
| P1 | H | Interview: 7 questions in `SKILL`:38-44, 14 in `h/02`:87-100. The skill never asks about data sensitivity, accessibility target, integrations, out of scope or review process, then picks the security and domain reviewers (`SKILL`:106-107) and seeds a "review process" decision (`SKILL`:59) from answers it does not have. `h/02` in turn lacks four the skill asks (services, reference scale, repo and author names, size). `c/bootstrap.md`:9-13 has 5 | One interview table, owned by one file, grouped into blocks | 7 |
| P2 | H | Size S without the format hook: `t/claude/settings.json`:15-25 always wires `PostToolUse` to `format.sh`, and `SKILL`:91 and `h/02`:207 only say to remove the gate entries. Result: a hook error on every edit | Say which block to drop for each missing hook; better, generate `settings.json` from the manifest | 4 |
| P3 | H | Chapter 11 (security) is never read by the skill (`SKILL`:72), although it creates `.env.example`, Docker and `SECURITY.md`. `h/02`:192 and `h/00`:76 list it | Add to phase 4 | 7 |
| P4 | H | Chapter 12 (design) is never read by the skill (`SKILL`:115), although it creates `DESIGN.md` and installs the design critic | Add to phase 6, UI only | 7 |
| P5 | H | Fail-fast env schema is in `h/02`:184 and `c/bootstrap.md`:33 but not in the skill; `t/docs/SECURITY.md`:12 assumes it exists | Add to phase 4 | 7 |
| P6 | H | "One trivial test per layer" (`h/02`:186, listed as a common mistake at :307) is not in the skill. `SKILL`:81 accepts green with zero tests | Add to phase 4 and to the checklist | 7 |
| P7 | H | Runtime version pin (`h/02`:181) is not in the skill; `t/github/workflows/ci.yml`:26-37 depends on those files | Add to phase 4 | 7 |
| P8 | H | Nested agent file per app for size L (`h/02`:46, :213) is not in the skill | Add a row to the phase 5 table | 7 |
| P9 | H | Placeholder check runs before README and LICENSE are written (`SKILL`:137-147, same order in `h/02`:260-262) | Write them first | 7 |
| P10 | H | Fixed values that no check catches: `./scripts/dev.sh` in five templates although the entry point is a choice (`SKILL`:78), "MIT" in `t/root/README.md`:78, the critic's config path in `t/root/gitignore.snippet`:13 | Turn into placeholders | 4 |
| P11 | H | No check for leftover `TEMPLATE:` headers or stack markers. `t/root/AGENTS.md` uses five markers its own header does not list. The grep at `SKILL`:140 matches legitimate `{{` (JSX, Vue, Go templates) and scans `.git` | Verify script with `\{\{[A-Z0-9_]+\}\}`, header and marker checks | 3 |
| P12 | M | Chapters to read per phase differ in `SKILL`, `h/02`, `h/00`:72-80 and root `AGENTS.md`. Chapter 13 (writing rules) is not listed for phase 3, where `RULES.md` is written | One map, with section anchors | 7 |
| P13 | M | Decision-log seeds: three different lists (`SKILL`:59, `h/02`:134-139, `c/bootstrap.md`:21). The design critic is in none | One list | 7 |
| P14 | M | Retrofit: 6 steps in `SKILL`:160-165, 10 in `h/02`:279-288. The skill drops: confirm a summary, remove committed local settings, backfill decisions, audit run recorded as a stage, describe the architecture as it is, enforce one boundary, measure before and after, never mix migration with features, keep the commit convention. It does not say whether the interview and the verify phase apply | Skill keeps inventory, gap table and never-overwrite, then follows one ordered table | 7 |
| P15 | M | Sizing table is declared the single source (`h/02`:36) but is restated in `c/bootstrap.md`, `SKILL`:87-127, `h/07`:59 and :297, `h/09`:256, `h/04`:267, and has drifted: CI for S (build optional or required), Docker for L, e2e for L without UI, ADR by size | Table lives in one machine-readable manifest; text is generated or links to it | 4 |
| P16 | M | Pieces missing from the sizing table: `release.yml`, PR and issue templates (only in `SKILL`:80), `docs/integrations/` (promised at `h/02`:98, no template), budgets table (promised at `h/02`:91, no home in `t/docs/ARCH.md`), domain skills for L and `_skill-template` (never copied) | Add rows or drop the promise | 4 |
| P17 | M | About 230 distinct placeholders, no map of where each value comes from. Risky ones: `MAIN_BRANCH` (21 uses, skill hard-codes `main`), `HANDBOOK_URL`, `AUTHOR_URL` and `LOGO_PATH` (never asked), `SHARED_DIR` (6 files, must agree), `HEALTH_URL`, `ENV_UP_CMD`, `DEMO_ACCOUNTS`, `BUDGETS`, `REFERENCE_SCALE` | Placeholder map: name, source answer or phase, files | 4 |
| P18 | M | Same value under two or three names: `AREA` and `AREA_SLUG` (`t/docs/concept.md`:8); `AGENT_LANGUAGE`, `OWNER_LANGUAGE`, and `CHAT_LANGUAGE` in `h/13`:37; `*_VERB` and `*_CMD`. `t/docs/RULES.md`:4 has no slot for docs in a different language although the skill asks for one | Four language placeholders, one name per value | 4 |
| P19 | M | First commit: on `main` for every size (`SKILL`:151) against "never commit directly to `main`" (`h/09`:156, exception only for solo projects at :169) | State the bootstrap exception in chapter 09 | 8 |
| P20 | M | "Mark milestone 0 as done" runs after commit and push (`SKILL`:153), leaving a dirty tree; the template already ships it marked | Remove the step | 7 |
| P21 | M | Items on one side only: CI green on the remote and checks on a clean clone (checklist, not skill); `bash -n` and JSON validity (skill, not checklist); fill "Where things are", measure the always-loaded size, fill each reviewer's mandatory context (`h/02`, not skill) | Follows from one procedure | 7 |
| P22 | L | Phase names differ in four files; "stage 0" and "milestone 0" both used | See G1 | 8 |
| P23 | L | `.gitignore` snippet is merged in phase 4 but the critic line is decided in phase 5 | Reorder | 7 |
| P24 | L | Example placeholders in `h/06`:187 and `h/13`:129-163 use different names from the templates they describe | Chapters stop pasting templates (X3) | 9 |

## T. Templates

| ID | Sev | Finding | Fix | Stage |
|---|---|---|---|---|
| T1 | H | `t/claude/hooks/review-gate.sh`:54-58, :81-82: without `jq`, if `python3` exists but fails, the hook prints nothing and exits 0. The gate is off and nobody is told. Reproduced with a failing `python3` | Do not trust `command -v`; fall back to the grep and `printf` path, or use only that | 5 |
| T2 | M | The gate fingerprints uncommitted changes only (:29-40). Committing unreviewed work passes it, and a tree left dirty by the user blocks every turn, including a question | Fingerprint against the merge base, or a per-session baseline | 5 |
| T3 | M | No skill or command ever runs `review-gate.sh --mark`. With gate plus `close-stage`, the turn ends asking for approval and the gate demands the reviewers that just ran | Add the mark step to `review-change`, `close-stage`, `pr-review`; add a third exit to the block reason | 5 |
| T4 | M | Hooks are called directly in `t/claude/settings.json`:21, :31, so they need the executable bit, which a commit from Windows drops. Failure is non-blocking and silent | Call through `bash`, in hooks and allowlist | 5 |
| T5 | M | `t/claude/hooks/format.sh`: on Windows the file path arrives with backslashes, so the ignore patterns do not match (:24-26) and the prefix strip shown in the example at :32 would not either; files outside the repo are not skipped (:19-21) although `h/06` says they are | Normalize slashes; add the inside-repo guard | 5 |
| T6 | M | `t/claude/settings.json`:4 allows every subcommand of the entry script, including `reset`, `migrate` and any `prod:*`, against `h/06`:133 and `h/01`:163 | Allow named safe verbs | 5 |
| T7 | M | `t/github/workflows/release.yml`: no install step (:37-40); on a Windows runner a multi-line `run` reports only the last exit code, so a failed lint can pass; third-party release action with write permission on a moving tag (:53) | Install step, `shell: bash` default, pin by commit or use `gh release create` | 5 |
| T8 | M | `t/github/workflows/ci.yml`: actions on moving tags several majors behind; `run: "{{CMD}}"` breaks YAML when the command has double quotes | Pin; use block scalars | 5 |
| T9 | M | `t/root/.gitattributes`:3-4 uses brace expansion, which git does not support. The `binary` and `eol=crlf` rules apply to nothing (checked with `git check-attr`) | One line per extension | 5 |
| T10 | M | Reviewers do not define when the verdict is "fix before finishing", and neither does `h/07` | Any confirmed finding of medium or above in scope | 5 |
| T11 | M | Reviewers present web rules as universal: `security-reviewer` items 3, 5, 6, 8 and "role read from the database, never from the token"; `a11y-reviewer` is entirely DOM; `quality-reviewer`:30; `new-feature` steps 3-7. The stack markers the skill says to delete (`SKILL`:28) do not exist in any reviewer or skill | Mark lines by stack; add the non-web items `h/07`:59 promises | 9 |
| T12 | M | Reviewers' mandatory context names docs that size S does not create (`ARCH.md`, `RULES.md`, concept index, `API.md`, `SECURITY.md`) and a command that may not be installed | "If it exists", or filled by the skill | 5 |
| T13 | M | `h/06`:239 and :282: frontmatter examples with `: ` inside a plain scalar are invalid YAML. A skill or agent copied from them loads with no description | Quote or fold | 8 |
| T14 | L | Read-only promise is uneven: `quality-reviewer`:24 runs lint and tests (writes caches, snapshots) and repeats checks just run; `performance-reviewer`:40 allows temp scripts; "do not start servers" is in three of seven | One read-only clause, shared | 5 |
| T15 | L | `visual-reviewer`: "always finish by asking the user" conflicts with the fixed verdict line, and a subagent cannot ask the user; it gets a file list and no shell, so "only the diff" is impossible | Ask the parent to relay; say it reviews whole files | 5 |
| T16 | L | Template skills against chapter 08: `pr-review` description 569 characters; none has "Do not use for" although neighbors exist; `_skill-template` itself lacks Stop conditions and Next | Align with K8 | 7 |
| T17 | L | `review-gate.sh`:32 misses untracked files with non-ASCII names; no hook timeout; `settings.json` has no `$schema` and no deny rule for `.env`; `MultiEdit` in the matcher is legacy | Small fixes | 5 |
| T18 | L | Reviewer overlap produces duplicate findings (quality 2 and 7 with docs 1, 3, 6; performance 7 with a11y 6 and visual 5; domain 4 with security 1); severity scales differ | Assign each item to one lens | 5 |

## C. Contradictions between chapters

| ID | Sev | Finding | Fix | Stage |
|---|---|---|---|---|
| C1 | H | Human validation: UI only (`h/09`:54, `h/07`:197, :259) or always (`h/06`:286, `c/definition-of-done.md`:30). On a CLI or API project the agent either skips it or stalls at `close-stage` | One rule in chapter 09 section 1: every stage with observable behavior; UI adds a visual check | 8 |
| C2 | M | Agent co-author trailer: stated as the rule in `h/09`:210 and `h/13`:84, as policy in `h/02`:263, absent from `t/claude/commands/close-stage.md`:37 | Owner decision (see open decisions), then one sentence everywhere | 8 |
| C3 | H | Where business rules live: controller (`h/03`:49, :69) or service (`h/08`:153, `h/09`:144, `h/11`:34, `h/03`:448). "Model" is persistence at `h/03`:48 and schema plus migration at `h/08`:152. Generated `ARCH.md` and `new-feature` come out with different layers | Pick one vocabulary in chapter 03 and align 08, 09, 10, 11 | 8 |
| C4 | H | Route permission table lives in `API.md` (`h/05`:110) and in `ARCH.md` (`h/02`:161, `h/05`:68, two checklists). Breaks "one fact, one place" and grows inside an always-loaded doc capped at 150 lines | `API.md` only | 8 |
| C5 | H | "The checks" is a different set at each mention: with format and build (`h/09`:45, `h/02`:175), without both (`h/10`:201, `h/03`:400), mixed in the checklists | Define once in chapter 09 step 3 and refer by name | 8 |
| C6 | M | Always-loaded core: ARCH, RULES, DESIGN (`h/00`:102) or also DOMAIN (`h/04`:94); budget with or without the router (`h/04`:40, :269) | ARCH and RULES, plus DESIGN for UI; DOMAIN on demand | 8 |
| C7 | M | Size S root file "aim for 15-30 lines" (`h/02`:46) cannot hold what S puts in it (ARCH and RULES sections, verify checklist, review rule, next list). `t/root/AGENTS.md` is 73 lines against the cap of 60 | Decide the S cap; trim the template | 8 |
| C8 | M | Owner approval before commit is not a step of the stage loop (`h/09`:28-83), is explicit in `c/stage-close.md`:7, optional in the interview (`h/02`:100) and fixed in `h/08`:164 | Add the step; say whether it is configurable | 8 |
| C9 | M | `review-change` and `close-stage` do the same work and size M gets both; nothing says when to use which | One sentence, or merge | 8 |
| C10 | M | Chapter 08 section 9 describes `review-change` without its validation gate, against `h/01`:73-77 and the template itself | Update the row | 8 |
| C11 | M | Reviewer diff scope: `git diff HEAD` (`h/06`:248), `git diff main` (`h/07`:104), `main...HEAD` plus `git diff HEAD` (templates); the gate uses the first | Use what the templates use | 8 |
| C12 | M | Concept docs required without a size condition (`h/03`:376, :382, `c/definition-of-done.md`:21, `c/new-module.md`:10-12) although S has none and M may not | Prefix with the condition | 8 |
| C13 | M | Size caps are "enforced by the docs reviewer" (`h/04`:267-283), which S never has and M has only when docs-heavy | Line-count check in the verify script | 3 |
| C14 | M | Tests that must always exist: 7 in `h/10`:43-49, 2 in `c/definition-of-done.md`:15 and `h/06`:81, 4 in `h/03`:375 and `h/09`:145 | Chapter 10 owns the list | 8 |
| C15 | M | `ARCH.md` or `ARCHITECTURE.md` ("two styles, pick one", `h/05`:64-69); only one has a template and every other file fixes `docs/ARCH.md` | One name, two section sets | 8 |
| C16 | L | `RULES.md` cap 40 lines (`h/04`:270) or about 20 (`h/13`:75); `SKILL.md` limit 150 or 200 (`h/08`:191, :342); lenses for M "3 to 4" (`h/07`:51) against up to 7; decision log "never edited" against "superseded by" appended (`h/05`:144); touch target 48 px or 44 px; two ROADMAP header formats; concept index location; gate reason names fixed lenses | Link to the owning table | 8 |

## F. Tool facts

Checked against the Claude Code docs and agents.md on 2026-12-29.

| ID | Sev | Finding | Fix | Stage |
|---|---|---|---|---|
| F1 | M | `h/06`:348 says Claude Code reads only `CLAUDE.md`. It reads `AGENTS.md` directly when there is no `CLAUDE.md`. The `@AGENTS.md` pattern still works; its reason is now the core imports | Update; for size S the `CLAUDE.md` is optional | 8 |
| F2 | M | Custom commands were merged into skills and the model can invoke them (`h/06`:59, `h/08`:47, :54). `close-stage` can now fire on its own | Ship it as a skill with `disable-model-invocation: true` and `argument-hint` | 5 |
| F3 | M | `h/08`:98-99 treats `user-invocable` as opt-in and `allowed-tools`, `model` as uncertain. Documented limits are description up to 1,024 characters (listing truncates description plus `when_to_use` at 1,536) and body under 500 lines | Update section 4; keep stricter house caps only if stated as house style | 8 |
| F4 | M | Nested agent files are generated only as `CLAUDE.md` (`h/02`:213, `h/03`:497). Other tools follow the nearest `AGENTS.md` and get no per-app rules | Nest `AGENTS.md`, with a `CLAUDE.md` importing it | 8 |
| F5 | L | Path-scoped rules: three caveats missing from `h/04`:104-152. They do not load on shell edits or search; invalid YAML makes the rule load always; a symlink target outside the working directory needs approval. On Windows both `core.symlinks` and Developer Mode are needed | Add | 8 |
| F6 | L | Not in the chapters: subagent `model` and `effort` (cheaper reviewers), the Stop hook's cap of 8 consecutive blocks, permission rules matching literal text, the documented target of 200 lines per `CLAUDE.md` | Add where relevant | 8 |

## W. Stack bias

The handbook says it does not depend on any technology (`h/00`:16, `h/03`:3). The escape hatch for other shapes is 4 to 6 bullets each (`h/03`:441-498).

| ID | Sev | Finding | Fix | Stage |
|---|---|---|---|---|
| W1 | H | Roles assumed everywhere: "every route or tool will later declare a minimum role" (`h/02`:115), in the definition of done (`h/03`:399), in the tests that must always exist (`h/10`:39-49). A CLI, library or single-user app has no alternative and no "skip" | Condition: more than one role, or other people's data | 9 |
| W2 | H | Definition of done and naming in chapter 03 are TypeScript and React without a label (`h/03`:392-398, :307-316). An `ARCH.md` for Rust, Go or Python comes out non-idiomatic | Mark by stack and give the equivalent row, as `h/03`:42-55 already does | 9 |
| W3 | M | Layer order is API-first only (`h/09`:141-150, `h/08`:151-164); CI lists backend, web, mobile, e2e (`h/09`:350-356); release has no registry publish (npm, crates.io, PyPI), which is the size S case | Variants per shape | 9 |
| W4 | M | README structure and template have Setup, Production and a localhost URL, no Install or Usage, although S is told to put a Usage section there (`h/02`:55). `API.md` has no format for a library API or a CLI | Add both | 9 |
| W5 | M | Chapter 10 has no CLI testing (exit codes, golden output, stdout and stderr, no TTY) and treats tests beside the code as universal | Add | 9 |
| W6 | L | "Any stack" grep check uses a JavaScript import pattern (`h/03`:341-345); typical rules, Docker and security sections are web-only; mobile gets 5 lines | Label or extend | 9 |

## X. Context cost and duplication

| ID | Sev | Finding | Fix | Stage |
|---|---|---|---|---|
| X1 | M | The handbook is about 240 KB, near 59,000 tokens. A size M web bootstrap reads every chapter but 14, near 55,000 tokens, and reads 04, 05 and 09 twice. "On demand" loads almost everything | Skill points at sections by anchor; chapters open with a rules digest | 9 |
| X2 | M | Chapters that need a rules digest first: 03 (509 lines, about 60 percent UI), 07 (bootstrap needs sections 3 and 9 only), 06, 08 (bootstrap needs sections 9 and 15), 04 | Digest and split | 9 |
| X3 | M | Chapters paste whole templates: reviewer anatomy (`h/06`:236-254, `h/07`:82-126), README (`h/13`:123-191), ROADMAP (`h/05`:169-185, `h/09`:110-126), settings (`h/06`:105-165), `new-feature` (`h/08`:137-170), prototype package (`h/08`:293-302, `h/12`:39-51) | Template is the source; chapter keeps the "what each part does" table | 9 |
| X4 | M | Same content twice: Stop gate (`h/06`:197-230, `h/07`:278-297); "which mechanism to use" table (`h/06`:297-306, `h/08`:42-50); principles restated in 07 and 10; commit, comment and doc-writing rules across 03, 04, 05, 09, 13 | One owner each | 9 |
| X5 | L | Chapter 14 and the 54 `Origin:` notes are background for people | Keep out of what the skill reads | 9 |

## G. Terms

| ID | Sev | Finding | Fix | Stage |
|---|---|---|---|---|
| G1 | M | Stage, milestone, step and phase overlap (`h/00`:107, `h/09`:26, `h/02`:97, :245) | Stage is the unit of delivery; phase is bootstrap only; step is inside the loop; drop milestone | 8 |
| G2 | M | "Gate" has five meanings and "harness" three scopes; neither is in the glossary | Define | 8 |
| G3 | L | Controller, service, model, reference scale, entry point and concept index are used without a glossary entry | Add after C3 | 8 |

## Verified as correct

- `t/claude/settings.json` is valid; permission syntax, hook events and fields match the current docs; the Stop hook contract (`decision: block`, `stop_hook_active`) is current.
- Both hooks pass `bash -n`; the gate exits 0 outside a git repository and handles paths with spaces.
- Both workflows are valid YAML with placeholders in place; CI has read-only permissions.
- Reviewer and command frontmatter is valid.
- Reviewers by size, enforcement by size, docs by size and skills for M and L agree across `h/02`, the skill and the checklist, apart from the items above.
- Every file the skill tells the agent to copy exists, and every chapter section it cites exists.
- Verdict line wording, the 60-line router cap, the 40-line summary cap and the 800-word report cap are consistent.
- `scripts/check-docs.sh` passes, including its private-terms check when the list is supplied.

## Open decisions for the owner

All twelve were answered on 2026-12-29: see entries 6 to 17 of the [decision log](DECISIONS.md), which is what counts where it differs from the recommendation below (O6, O7, O8 and O12 were answered differently). The last column is the first stage that needed the answer.

| # | Question | Recommendation | Blocks |
|---|---|---|---|
| O1 | Names: plugin, marketplace and the two new skills. Outside a plugin namespace, generic skill names can collide with other people's skills | Plugin `tadpole-kit`; marketplace named after the owner's handle so later plugins share it; skills `bootstrap-project`, `tadpole-handbook`, `upgrade-project`. A published name never changes afterwards | 2 |
| O2 | Agent co-author trailer (C2). The chapters present it as the rule; the owner's own commits carry no agent attribution | An interview question recorded as a decision, default off | 7 |
| O3 | Controller or service as the home of business rules (C3) | Service: four chapters and the feature skill already use it | 7 |
| O4 | Size S root file cap (C7) | Cap 60 for every size; S keeps ARCH and RULES inline | 7 |
| O5 | `review-change` and `close-stage` (C9) | Keep both: one for a single change, one for a roadmap stage, stated in one sentence | 5 |
| O6 | The eval suite costs model calls and, in CI, needs a credential in repository secrets | Local run at each stage close; in CI only on the release pull request, with a cost ceiling | 3 |
| O7 | First public version and what it promises | `0.1.0` marked as a pre-release at stage 6, `1.0.0` at stage 12 | 6 |
| O8 | Brand in an MIT repository: the owner's symbol, a tadpole symbol, the frog emoji in the README title | Banner and social preview from the owner's brand tokens, with a "brand is not covered by the license" note; no new mascot | 12 |
| O9 | Positioning line once it installs as a plugin | Keep the current line and add the install line | 12 |
| O10 | Template count: the owner's site says 42, the repository has 44 files under `templates/` | Recount with one stated method at release time | 12 |
| O11 | House caps for skills (K8, F3): chapter 08 says 400 characters and 150 lines, the documented limits are 1,024 and 500 | Keep the house caps as house style and say so; rewrite the kit's skills to meet them | 7 |
| O12 | Release commits and the release pull request are authored by the release bot; the owner's rule is sole authorship | Accept the bot for release commits only, or run the tool locally and commit as the owner | 6 |

## Proposals

Not decisions yet. Stage 1 tests them and records the outcome.

### Layout

```
.claude-plugin/plugin.json        name and version
.claude-plugin/marketplace.json   this repository as its own marketplace, source "./"
skills/<name>/SKILL.md            the three skills
skills/<name>/kit/                copy of what that skill reads; generated, never edited by hand
skills/<name>/LICENSE             so a folder installed alone keeps the notice
handbook/ templates/ checklists/  the source, where they are today
templates/manifest.json           per file: target, sizes, condition, placeholders
evals/                            trigger and output cases
CHANGELOG.md                      written by the release tool
```

How each skill reaches the handbook and templates:

| Option | Gain | Cost |
|---|---|---|
| Generated copies in each skill, refreshed only by the release script (recommended) | Works in both channels; `main` between releases still holds the last released content, which also settles K14 | Duplicated files in the repository, to be marked as generated; between releases the copies lag the source on purpose |
| Generated copies refreshed on every commit | Simple check: copy equals source | Every pull request shows the diff two to four times; open-installer users receive unreleased content |
| Symlinks from each skill to the root folders | No duplication | A Windows checkout without symlink support gets text files; what the open installers do with symlinks is not documented |
| One skill with three modes | One copy | Broad description, worse triggering; the owner asked for three skills |

### Versions

- The release script (decision #17) writes every version field (plugin manifest, its own manifest file, and a version file inside each skill folder, since an open install does not carry `.claude-plugin/`). Nobody edits a version by hand.
- Tags are `vX.Y.Z`, which is what `owner/repo@vX.Y.Z` pins in the open installers.
- The stamp written into a bootstrapped project has its own schema number and records: kit version, size, interview answers, and for each generated file the template it came from and a hash of the content as generated. Upgrade can then tell a file the user edited from one the kit can refresh, without fetching the old version.
- A skill is never renamed. If one has to go, a stub stays and points to its replacement.

| Bump | Commit | When |
|---|---|---|
| Major | `feat!`, `fix!` | A project bootstrapped earlier needs manual steps to upgrade: renamed or removed template or placeholder, changed manifest or stamp schema, removed skill |
| Minor | `feat` | New template, chapter, reviewer lens, skill or interview question with a default; a handbook rule that changes what a new bootstrap generates; a changed skill description |
| Patch | `fix` | A correction to the content of a template, hook, skill or chapter that upgrade can apply without a question |
| None | `docs`, `chore`, `ci` | README, this folder, repository tooling |

## Not verified yet

Each is a test in stage 1, run on Linux and on Windows, before the layout is final.

- Whether a plugin whose root is the repository copies `.git`, `docs/`, `evals/` and `.github/` into the cache.
- `claude plugin validate . --strict` fails when the plugin root has a `CLAUDE.md` (reproduced by a reviewer on a draft). Options: drop `--strict` and list the accepted warnings, remove the root `CLAUDE.md`, or move the plugin to a subfolder.
- Whether relative paths in a `SKILL.md` resolve from the skill folder in Claude Code and in at least one other agent.
- Whether the open installers copy symlinks, and whether they dereference them.
- Whether the release tool can run locally without opening a pull request (compute the version, write the changelog and every version file). If it cannot, pick another tool that reads Conventional Commits and does.
