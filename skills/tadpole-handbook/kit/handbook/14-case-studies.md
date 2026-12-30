# 14. Case studies

How the practices in this handbook evolved across real projects: what each one contributed, what to copy, and what to avoid. Private projects are described by stack only.

## Contents

- [1. Timeline](#1-timeline)
- [2. Early repos (2022)](#2-early-repos-2022)
- [3. blocari-cms](#3-blocari-cms)
- [4. my-portfolio](#4-my-portfolio)
- [5. niloodev profile](#5-niloodev-profile)
- [6. vee](#6-vee)
- [7. A public-transparency portal](#7-a-public-transparency-portal)
- [8. magista-rpg](#8-magista-rpg)
- [9. A gym-management monorepo](#9-a-gym-management-monorepo)
- [10. frog-devland](#10-frog-devland)
- [11. Mistakes worth learning from](#11-mistakes-worth-learning-from)
- [12. What converged](#12-what-converged)
- [Related](#related)

---

## 1. Timeline

| When | Project | Stack | Agent maturity | Key contribution |
|---|---|---|---|---|
| 2022 | Early repos (challenges, task apps, a game client/server) | React, Electron, Express, Unity | None | README template and "sentence ~ stack" description |
| Jun 2026 | blocari-cms | Next.js, Puck, MongoDB, Docker | Ad hoc permissions only | Atomic Design, suffixed files, adapter pattern, Docker profiles |
| Jun 2026 | my-portfolio | Next.js, Three.js, Tailwind | First committed agent file | `CLAUDE.md` imports `AGENTS.md`; single content source |
| Jun 2026 | niloodev profile | HTML in Markdown | n/a | Maintenance comments for the next editor |
| Jun 2026 | vee | Tauri v2, Next static export | Imports only | Stack-agnostic architecture doc; design prototype as a skill |
| Nov 2026 | A public-transparency portal | Next 16 SSG, Drizzle, Postgres, Docker | Commands + 3 reviewers + memory | Human validates before review; `/close-stage`; domain reviewer; lint-enforced layers |
| Dec 2026 | magista-rpg | Next 16, Express 5, Socket.IO, Prisma, PixiJS | Hook-enforced review + path-scoped docs | Stop hook review gate; concept docs auto-loaded by path |
| Dec 2026 | A gym-management monorepo | NestJS, Prisma, Flutter, React SPA, MCP | Skill chain + hooks | `new-feature -> verify -> review-change`; decision log table; API-first with drift check |
| Dec 2026 | frog-devland | Rust 2024, iced, Win32 | Rules + 4 parallel reviewers | Context ladder with per-crate summaries; measured budgets; VALIDATE queue; tagged releases |

## 2. Early repos (2022)

**Contributed**

- The README structure (centered header, one-line pitch, `•` nav, About, Setup, Tools with roles, Author) already existed.
- The GitHub description pattern "What it is. ~ stack".
- ESLint and Prettier as the only quality checks.

**Avoid**

- No tests, no docs beyond the README. Fine for challenges, not for products.

## 3. blocari-cms

Open-source block-based CMS. Next.js with Server Actions, a visual page editor, MongoDB, Docker standalone/API modes.

**Contributed**

| Practice | Detail |
|---|---|
| Atomic Design in modules | `modules/editor/components/{atoms,molecules,organisms,pages}` |
| Folder per unit with suffixed files | `X.ts`, `X.types.ts`, `X.errors.ts`, `X.schemas.ts`, `X.utils.ts`, `X.constants.ts`, `X.test.ts`, `index.ts` |
| Adapter pattern | A switch picks a database model or an external API model from an env var, behind one interface |
| Docker profiles | `standalone` (DB + web) and `api`, chosen by `TYPE` |
| Dev scripts with cleanup | `run-dev.sh` starts the DB if needed, `trap` cleans up; dump and restore scripts |
| Patched dependency | `patch-package` for a dependency fix (precursor of documented vendored patches) |
| Pre-commit hook | Lint and typecheck |

**Avoid**

| Mistake | Fix |
|---|---|
| The whole `.claude/` folder gitignored, only local permission allowlists | Commit a shared `settings.json`, ignore only `settings.local.json` |
| README said the pre-commit hook runs unit tests; it runs lint and typecheck | README claims are checked by the docs reviewer |
| Commit type `feature:` instead of `feat:` | Follow the spec exactly; tools parse it |

## 4. my-portfolio

Terminal-themed portfolio with a real-time 3D scene, bilingual content.

**Contributed**

- First committed agent file, using the pattern **`CLAUDE.md` contains only `@AGENTS.md`**, so other tools that read `AGENTS.md` share the same source.
- The framework-generated block "This is NOT the framework you know, read the guide in `node_modules/.../docs`", which points agents at the installed version's docs.
- A **single source of truth for content** (`lib/content.ts` with a typed bilingual record).
- README with an annotated **Structure** tree.

**Avoid**

- Agent file was only framework boilerplate: no project rules.
- No LICENSE file despite being open source.

## 5. niloodev profile

**Contributed**

- **HTML comments as maintainer instructions** ("HOW TO ADD A STACK: copy one line..."). Any person or agent can edit safely.
- A strong, consistent brand (frog, terminal metaphor, green palette) reused in READMEs.

## 6. vee

Local-first desktop app (Tauri v2 + Next static export) with a token-driven design system and per-domain theming.

**Contributed**

| Practice | Detail |
|---|---|
| **Stack-agnostic architecture guide** | Abstract roles, 12 invariants, layers, suffix grammar, view vs logic, subcomponents decision tree, recipes, Definition of Done, anti-patterns, and one technology table at the end ("delete this table mentally and the document is still complete"). Basis of [03](03-architecture.md) |
| Module registry | Each feature exports a descriptor (`id`, `label`, `icon`, `nav`, `Page`) from its config file |
| Layered tokens with domain swap | Raw palette, semantic aliases, `[data-domain]` swap, utility mapping |
| **Design prototype as a skill** | Tokens, component prompt files, clickable UI kit, adherence lint, all before production code |
| Writing rules | No comments except doc comments; never use em dashes |

**Avoid**

| Mistake | Fix |
|---|---|
| Root agent file imports ARCH (1,568 lines) **and** a separate appendix (1,084 lines) that ARCH already contains: about 2,650 lines loaded every session, about 1,000 duplicated | Small always-loaded core, on-demand docs, one home per fact ([04](04-context-engineering.md)) |
| `settings.local.json` committed with hard-coded absolute Windows paths | Ignore local settings; use project-relative paths |
| Mixed commit types, no tests, no CI | Adopt the workflow from day one ([09](09-development-workflow.md)) |

## 7. A public-transparency portal

Next 16 with static generation, Drizzle and Postgres, Docker, Vitest, Playwright with axe. Domain rules come from public-sector regulation.

**Contributed**

| Practice | Detail |
|---|---|
| **Human validates, then agents review** | Explicit choice so review tokens are not spent on UI that will still change |
| `/close-stage` command | Gate (only after human validation), checks, 3 reviewers in parallel, fixes, roadmap + memory update, commit, summary |
| Three reviewers | Accessibility, security, **domain/business rules** (checks UI numbers against SQL with read-only queries) |
| Two-tier context | Always import 4 core docs; "read SECURITY when touching sessions, routes, actions, exports" triggers for the rest |
| Lint-enforced layers | `no-restricted-imports`: core does not import upper layers; shared is a leaf |
| Route permission table | "Every new route goes in this table"; checked by the security reviewer |
| Robust-data lab | A stress fixture page excluded from production + overflow e2e |
| axe in three modes | Default, high contrast, large font; blocks on moderate and above |
| Demo script guarded by e2e | The demo never breaks |
| Typed memory | One file per fact with Why / How to apply, plus gotchas (GPG timeout, dependency rebuild) |
| Privacy | Personal identifiers redacted in the browser before upload |

**Avoid**

- No CI and no git hooks: quality depended entirely on the agent process. Add CI as a safety net.

## 8. magista-rpg

npm workspaces monorepo: Next 16 web, Express 5 + Socket.IO + Prisma API, shared Zod contracts, Playwright e2e with axe.

**Contributed**

| Practice | Detail |
|---|---|
| **Path-scoped concept docs** | One doc per feature (Rules, Implementation, Design) with `paths:` frontmatter; `.claude/rules/<concept>.md` symlinks to it; the doc loads only when matching code is read. Always-loaded context dropped from ~170 KB to ~30 KB |
| `@import` only for the 3 core docs | Imports elsewhere would load in every session |
| Concept index in the root file | One line per concept with keywords and code paths, so planning happens before code is opened |
| **Stop hook review gate** | Diff fingerprint; blocks the first attempt to end the turn while the diff is unreviewed; `stop_hook_active` loop guard; `--mark` |
| Reviewer template | Read-only, "core is already in context", git-based scope, confirmed vs suspected, `VERDICT:` line |
| Performance reviewer with a **reference scale** | Realistic worst case written into the prompt; measures only if servers are already up |
| Contracts | Zod as source of truth; socket events typed in one contracts file ("every new event is born there") |
| e2e division of labor | e2e checks functionality; visual fidelity goes to the human |

**Avoid**

| Mistake | Fix |
|---|---|
| A permission in shared settings hard-codes an old absolute path | Use `$CLAUDE_PROJECT_DIR` |
| No CI | Add one ([09](09-development-workflow.md#11-ci)) |
| No changelog or decision log; decisions buried inside concept docs | Keep a decision log table |

## 9. A gym-management monorepo

NestJS + Prisma API with REST and an MCP server (OAuth 2.1), Flutter app, React SPA panel, generated OpenAPI clients, Vitest and Playwright.

**Contributed**

| Practice | Detail |
|---|---|
| Root agent file as a **router** | "Where things are" table (topic to doc), commands, skill pointer, project rules, explicit out-of-scope list ("do not build without a recorded decision") |
| **Skill chain** | `new-feature` (11 layers, each green before the next) -> `verify` (run every step, never claim an unrun step, report don't fix) -> `review-change` (3 parallel reviewers, fix, environment ready, test script, approve/adjust question) |
| **Decision log as one table** | columns #, Date, Decision, Reason; append-only, "supersedes #N", cited from code, changelog and env example |
| API-first | Clients generated from OpenAPI, never hand-written; CI regenerates and runs `git diff --exit-code` |
| Rules in one place | All business rules in backend services; REST and MCP are thin; parity tests |
| Fail-closed auth | Global guard; every route declares public or a minimum role, tested for allowed and denied |
| PostToolUse formatter hook | Runs the formatter inside the dev container with CI's exact version; never blocks |
| Single entry script | `dev.sh` with no-TTY fallback for migrations |
| Roadmap | Numbered stages with decimal inserts for audits; v1 acceptance criteria |

**Avoid**

- No PR or issue templates, no LICENSE: fine for private work, add them for public repos.

## 10. frog-devland

Floating desktop islands for Windows 11 developers. Rust 2024, iced, Win32/WinRT, event-driven, under 200 MB idle. The most recent project.

**Contributed**

| Practice | Detail |
|---|---|
| **16-line root agent file** | Rules and pointers only; read order ARCHITECTURE, MODULES, crate SUMMARY, then code |
| **Context ladder** | Root file -> ARCHITECTURE (57 lines) -> MODULES (17 lines) -> per-crate SUMMARY (40 lines or fewer) -> code. All tables |
| **Four parallel reviewers as Definition of Done** | security, performance, docs, visual. Visual has no shell and must ask the human to validate |
| Measured budgets | Goal / Target / Measured table; measurement script; ADR benchmark tables re-run every stage |
| Exceptions registry | Polling banned except the one timer documented in an ADR table |
| ADRs that record pivots | Before/after table; removed code "deleted, not disabled" |
| VALIDATE queue | Dated human QA checklists, environment changes and backup locations disclosed, superseded items struck through |
| Compiler-enforced boundaries | `unsafe` forbidden workspace-wide, allowed in one crate with mandatory `SAFETY:` comments |
| Vendored patch notes | Grep marker plus change table plus "reapply on upgrade" in the root file |
| Tagged releases | Pinned toolchain, clippy as errors, checksums, generated notes |
| Embedded skill in the product | PC cleanup skill with autonomy tiers, persistent notes, refusal of folders with settings or MCP config |

**Avoid**

- Built on `main` with no PRs or CI on push (only the release workflow). Fine before publishing; switch to branches and CI after.

## 11. Mistakes worth learning from

| Mistake | Seen in | Consequence | Rule now |
|---|---|---|---|
| `settings.local.json` committed with absolute paths | vee | Breaks on every other machine; leaks local layout | Gitignore local settings; relative paths or `$CLAUDE_PROJECT_DIR` |
| Absolute path in shared settings | magista-rpg | Permission silently stops matching after a move | Same |
| Duplicated appendix in always-loaded docs | vee | ~1,000 duplicated lines in every session | One home per fact; docs reviewer flags duplication |
| README out of sync with hooks | blocari-cms | Readers trust a check that does not run | Docs reviewer verifies README claims |
| `feature:` vs `feat:` | blocari-cms, vee | Changelog tools and release notes miss commits | Follow Conventional Commits exactly |
| Whole `.claude/` gitignored | blocari-cms | Team and agents share nothing | Commit shared harness |
| Agent file with only framework boilerplate | my-portfolio | Agent knows nothing project-specific | Router with rules from day one |
| No CI, quality only via agent process | portal, magista-rpg, vee | A skipped process ships broken code | CI as safety net |
| Project agents unavailable when session opened from parent folder | portal | Reviewers not registered | Open sessions at the repo root; fallback to general-purpose agents reading the agent files |

## 12. What converged

Across the last five projects, independently, the same shape emerged:

1. A thin root agent file that routes to docs and states hard rules.
2. A small always-loaded core plus on-demand docs.
3. A layered data edge (thin entry, service, model) and Atomic Design, with folder-per-unit anatomy and a one-way dependency rule.
4. Contracts first; business rules in one place.
5. Parallel, read-only, specialized reviewers with a fixed report contract.
6. Human validation of behavior (and of visuals, with a UI) before agents review the rules.
7. Roadmap with acceptance criteria and a history of verdicts.
8. Docs updated in the same change.
9. Conventional Commits; an agent co-author trailer is each project's policy, default off.
10. The same README and description pattern.

This handbook is that shape, written down so the next project starts there instead of rediscovering it.

---

## Related

- [00. Index](00-index.md)
- [01. Principles](01-principles.md): the ideas behind the converged shape
- [03. Architecture](03-architecture.md): the vee-derived guide
- [04. Context engineering](04-context-engineering.md): context ladder and path-scoped docs
- [07. Review agents](07-review-agents.md): reviewer designs from frog-devland, magista-rpg and the portal
- [08. Skills](08-skills.md): the skill chain and embedded skills
- Checklist: [bootstrap](../checklists/bootstrap.md)
