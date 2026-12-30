# 04. Context engineering

How to arrange docs and agent files so an agent loads only what the task needs. The result is fewer tokens per turn, better answers and docs that stay current.

## Contents

- [Why this matters](#why-this-matters)
- [The context ladder](#the-context-ladder)
- [The router file](#the-router-file)
- [Always-loaded core vs on-demand docs](#always-loaded-core-vs-on-demand-docs)
- [Path-scoped concept docs](#path-scoped-concept-docs)
- [Concept index](#concept-index)
- [Per-module summaries](#per-module-summaries)
- [Nested agent files](#nested-agent-files)
- [Where `@import` is allowed](#where-import-is-allowed)
- ["This is NOT the framework you know"](#this-is-not-the-framework-you-know)
- [Vendored and patched code](#vendored-and-patched-code)
- [Writing for tokens](#writing-for-tokens)
- [Briefing subagents](#briefing-subagents)
- [Context budget](#context-budget)
- [Measuring context size](#measuring-context-size)
- [Anti-example: everything always loaded](#anti-example-everything-always-loaded)
- [Checklist](#checklist)

## Why this matters

| Cost of loose context | Effect |
|---|---|
| Every always-loaded line is paid on every turn | Long sessions get expensive fast |
| Irrelevant rules compete for attention | The agent follows the wrong rule or misses the right one |
| Big docs get skimmed | Details in the middle are lost |
| Duplicated facts drift apart | The agent reads two versions and picks one at random |

Done well, the payoff is large. magista-rpg cut its always-loaded context from **~170 KB to ~30 KB** by splitting docs by concept and loading them on demand. Commit message: "Claude Code only loads them when reading code of the area... Reviewers read only the concepts touched."

## The context ladder

```
Rung 0  AGENTS.md / CLAUDE.md         rules + pointers          always loaded
Rung 1  ARCH.md, RULES.md             the always-loaded core    always loaded (via @import); DESIGN.md too, with a UI
Rung 2  concept index, module index   what exists, where        1 line per area: concepts in the router, modules in ARCH
Rung 3  concept docs / SUMMARY.md     one area in depth         loaded on demand
Rung 4  code                          truth                     read last
```

Sizes of every rung: the [context budget](#context-budget).

Rule for agents, written in the router: **read the docs for an area before its code.** frog-devland: "Context: read `ARCHITECTURE.md`, `MODULES.md` and the crate's `SUMMARY.md` before the code."

## The router file

The root file points; it does not explain. Typical sections, in order:

| Section | Content | Size |
|---|---|---|
| Pitch and status | What it is, current stage, pointer to the roadmap | 2 lines |
| Where things are | Table: topic, then doc | 1 line per doc |
| Layout | One line per top-level folder | 5-10 lines |
| Commands | All through one entry point, joined with `·` | 3-8 lines |
| Workflow | The stage loop in 3-5 numbered steps | 5 lines |
| Hard rules | Bold lead-ins, one line each | 8-15 lines |
| Out of scope | List plus "do not build without a recorded decision" | 3-6 lines |

Example "Where things are" table:

```markdown
| Topic | Doc |
|---|---|
| Scope, roles, out of scope | `docs/DOMAIN.md` (`## Scope`) |
| Architecture and layers | `docs/ARCH.md` |
| Routes and minimum roles | `docs/API.md` |
| Decisions (why things are this way) | `docs/DECISIONS.md` |
| Stages and history | `docs/ROADMAP.md` |
| Security controls and change checklist | `docs/SECURITY.md` |

Read the document for a topic before changing anything in it.
```

Origin: a gym-management monorepo (~60 lines), frog-devland (16 lines).

Template: [templates/root/AGENTS.template.md](../templates/root/AGENTS.template.md).

## Always-loaded core vs on-demand docs

Split docs into two tiers:

| Tier | What qualifies | How it loads |
|---|---|---|
| Always-loaded core | Rules that apply to every change: ARCH and RULES, plus DESIGN with a UI | `@docs/ARCH.md` in CLAUDE.md |
| On demand, by trigger | Docs needed only when touching an area | A trigger line in the router |
| On demand, by path | Feature docs tied to code folders | `paths:` frontmatter (next section) |

`docs/DOMAIN.md` is not in the core: it is read on demand, like every other doc.

Trigger lines, adapted from a public-transparency portal (whose older setup also imported DOMAIN):

```markdown
Always loaded: @docs/ARCH.md @docs/RULES.md @docs/DESIGN.md

Read on demand:
- `docs/DOMAIN.md` when touching scope, roles or a domain rule.
- `docs/SECURITY.md` when touching session, permissions, routes, actions or exports.
- `docs/DEPLOY.md` when touching Docker, environment variables or cache.
- `docs/ROADMAP.md` when starting or closing a stage.
```

**Why:** a security doc read only when touching auth gets full attention when it matters, and costs nothing the rest of the time.

## Path-scoped concept docs

The mechanism that cut magista-rpg's context by 80%. Each feature area has **one** doc holding its rules, implementation and design together. The doc declares which files belong to it. When the agent reads one of those files, the doc enters context by itself.

Claude Code loads `.claude/rules/*.md` files whose `paths:` frontmatter matches a file being worked on. Keep the real doc in `docs/concepts/` (where humans look) and symlink it into `.claude/rules/`.

**Step 1. Write the concept doc with `paths:` frontmatter.**

```markdown
---
paths:
  - "apps/api/src/core/services/character/**"
  - "apps/web/src/modules/sheet/**"
  - "packages/shared/src/sheet/**"
  - "e2e/tests/sheet-*.spec.ts"
---

# Sheet

Concept: character sheet with autosave and conflict handling. Code: `modules/sheet`, `services/character`.

## Rules
- ...

## Implementation
- ...

## Design
- ...
```

**Step 2. Symlink it into `.claude/rules/`.**

```bash
mkdir -p .claude/rules
ln -s ../../docs/concepts/SHEET.md .claude/rules/sheet.md
```

**Step 3. Add one line to the concept index** in the root agent file (see below).

**Step 4. Keep it current.** The rule from magista-rpg, in its CLAUDE.md:

> Changed an area's behavior: update its doc in the same delivery. New files outside the `paths`: widen the globs. New area: doc in `docs/concepts/`, a line in the index and the symlink. Never use `@import` inside these docs nor in `.claude/rules` (the import is loaded in every session).

Notes:

- A doc that should load only when explicitly needed (a large catalog) gets **no** `paths:` and a line like "Read only when creating or adjusting the effect in question."
- A rule loads when the agent reads, writes or edits a matching file (reading it with a shell command such as `cat` also counts). It does not load when a shell command edits the file (`sed`), nor on a search over the folder.
- Invalid YAML in the frontmatter makes the rule load **always**: check it after every edit of `paths:`.
- Keep the symlink's target inside the repository. A target outside the working directory needs an approval, and a rule with `paths:` behind such a link does not load even then.
- On Windows, symlinks need **both** `core.symlinks=true` and Developer Mode; otherwise git writes a text file holding the path. If symlinks are not an option, copy the file and add a CI check that the copies match.
- Template: [templates/docs/concept.md](../templates/docs/concept.md).

## Concept index

One line per concept, in the root agent file, with keywords and code paths, so an agent can plan before opening code:

```markdown
## Concept index (read on demand)
- `docs/concepts/SHEET.md`: sheet, autosave, conflicts (`modules/{sheet,profile}`, `services/character`)
- `docs/concepts/ARENA.md`: battle map, tokens, fog (`modules/arena`, `realtime/arena`)
- `docs/concepts/LIBRARY.md`: folders, drag and drop, sharing (`modules/library`)
```

The keywords matter: they are what the agent matches a user's request against.

## Per-module summaries

For workspaces with packages or crates, each one gets a `SUMMARY.md`:

| Section | Content |
|---|---|
| Role | One line |
| Public API | Table: item, kind, note |
| State and messages | What it owns, what it emits |
| Threads / async | What runs where, what it waits on |
| Invariants | Bullets |
| Unsafe / FFI | Where, and why it is sound |

**Cap: 40 lines.** A docs reviewer flags anything longer. Origin: frog-devland (14-40 lines per crate, "public API, state, messages, invariants, `unsafe`").

Template: [templates/docs/module-SUMMARY.md](../templates/docs/module-SUMMARY.md).

## Nested agent files

In a monorepo, each app folder has its own short `AGENTS.md`, and beside it a one-line `CLAUDE.md` that contains `@AGENTS.md`. Tools that read `AGENTS.md` follow the nearest one; Claude Code loads the `CLAUDE.md` when working in that folder.

```markdown
- Project-wide rules are in the root `AGENTS.md`. This app is UI only: no business rules.
- Pages live in `src/pages/`; use `AppLink` for navigation.
- Never edit `src/lib/api/generated.ts` (run `./scripts/dev.sh gen-api`).
```

3-6 bullets. Only what is specific to that folder: framework quirks, generated files, local conventions. Origin: a gym-management monorepo (`web/CLAUDE.md`), magista-rpg (`apps/api/CLAUDE.md`).

## Where `@import` is allowed

| Place | `@import` allowed? | Why |
|---|---|---|
| Root `CLAUDE.md` | Yes, for `AGENTS.md` and the core | These are meant to load every session |
| Nested `CLAUDE.md` | Yes, for the `AGENTS.md` beside it; nothing else | Loads only in that folder |
| Concept docs, `.claude/rules/*` | **Never** | An import pulls the target into every session that loads the doc and breaks on-demand loading |
| Agent and skill files | No; tell them which file to read | They should read what their task needs |

## "This is NOT the framework you know"

Frameworks change faster than model training data. When the installed version ships its own docs, point the agent at them:

```markdown
<!-- BEGIN:framework-agent-rules -->
This is NOT the {{FRAMEWORK}} you know. Version {{VERSION}} has breaking changes.
Read the relevant guide in `{{PATH_TO_INSTALLED_DOCS}}` before writing code.
<!-- END:framework-agent-rules -->
```

Some frameworks generate this block themselves (Next.js writes one into `AGENTS.md`). Keep it, exclude it from the formatter, and import it from the nearest `CLAUDE.md`. Origin: my-portfolio, vee, magista-rpg and a public-transparency portal.

## Vendored and patched code

Agents should never need to read vendored code. Give them a short note instead:

```markdown
# PATCH.md (vendor/{{LIB}})

Search for `{{PROJECT}} PATCH` to find every change.

| File | Change | Why |
|---|---|---|
| src/surface.rs | Present with DirectComposition | Transparent windows |

Reapply on every upgrade of {{LIB}}.
```

Reference it from the router ("reapply the vendored patch when upgrading {{LIB}}"). Origin: frog-devland (`vendor/iced_wgpu/DEVLAND_PATCH.md`, 12 lines). blocari-cms used `patch-package` for the same purpose.

## Writing for tokens

This section owns the token-cost view. The rules a doc must follow are in [05, rules for every doc](05-documentation-system.md#rules-for-every-doc); comment rules in [13](13-writing-and-presentation.md#3-code-comments).

| Do | Instead of |
|---|---|
| Tables (`Item \| Form \| Note`) | Paragraphs describing items |
| Arrows for flows: `sensor -> Msg::Measured -> wanted_height -> resize` | A paragraph narrating the flow |
| "See `nilo/SUMMARY.md`" | Copying the summary, or the same fact in README, ARCH and a concept doc |
| Lists converted from wide tables when cells get long | Tables with 8 columns that wrap |
| Concrete paths and commands | "the relevant file" |

frog-devland's root rule: "Short docs, in bullets or tables; doc comments in 1-3 lines." Its docs reviewer flags "verbose prose, stale docs and duplication between docs".

## Briefing subagents

Subagents start with **none** of the conversation's context. Every launch prompt must include:

- The goal of the change, in one or two lines.
- The changed files (`git diff <main>...HEAD --stat`, plus what is not committed and new files) and the flows or roles involved.
- Which docs to read (only the concepts the diff touches).
- What deserves attention.

From a reviewer template: "The core usually already comes in your context; read only what is missing. Do not read whole docs the diff doesn't touch: through the concept index, read only the docs of the areas of changed files." See [07](07-review-agents.md).

## Context budget

**This table is the single source for size caps.** Other chapters and templates link here. The always-loaded figure counts the router plus everything it imports.

Claude Code's own documentation targets about 200 lines per `CLAUDE.md`, imports included. The caps below allow more than that in total, so treat each cap as a ceiling, not a goal.

| Item | Budget | Enforced by |
|---|---|---|
| Root router file (`AGENTS.md`) | 60 lines or less, every size | `tools/verify.sh` |
| Nested agent file | 3-6 bullets | Docs reviewer |
| Always-loaded core (router + imports) | about 30 KB or less | `wc -c` check |
| `RULES.md` | 40 lines or less (the rules that apply; 8 is fine) | Docs reviewer |
| `DESIGN.md` | 150 lines or less | Docs reviewer |
| `ARCH.md` | about 150 lines or less | Docs reviewer |
| `DOMAIN.md` | about 200 lines or less | Docs reviewer |
| `SECURITY.md` | about 100 lines or less | Docs reviewer |
| `DEPLOY.md` | about 100 lines or less | Docs reviewer |
| `ROADMAP.md` | about 60 lines or less (archive old history rows) | Docs reviewer |
| ADR file | about 80 lines or less | Docs reviewer |
| `## Modules index` / `MODULES.md` | about 30 lines or less | Docs reviewer |
| `API.md` | one line per route, command or event | Docs reviewer |
| `README.md` | 1-3 screens | Docs reviewer |
| `DECISIONS.md`, `CHANGELOG.md`, `VALIDATE.md` | Grow; one line per entry, archive old rounds | Docs reviewer |
| Concept doc | about 150 lines or less; split when larger | Docs reviewer |
| Module `SUMMARY.md` | 40 lines or less | Docs reviewer |
| Reviewer report | under about 800 words | Reviewer prompt |
| Agent file (`.claude/agents/`) | 15-150 lines. Skill caps: [08, section 4](08-skills.md#4-frontmatter) | Review |

Which files exist at all depends on the harness size: see the [sizing table in 02](02-bootstrap-playbook.md#sizing-minimal-vs-full-harness).

## Measuring context size

Measure the always-loaded set: the router, every file it `@imports`, and every file those import.

```bash
# bytes and lines of the always-loaded set
wc -c -l CLAUDE.md AGENTS.md docs/ARCH.md docs/RULES.md docs/DESIGN.md

# list what CLAUDE.md imports
grep -oE '@[^ ]+\.md' CLAUDE.md

# concept docs (loaded on demand), largest first
wc -l docs/concepts/*.md | sort -rn | head
```

Rough conversion: 1 token is about 4 bytes of English prose (code and tables vary). 30 KB is about 7,500 tokens per turn. Record the number in the commit that changes it, as magista-rpg did, so regressions are visible.

## Anti-example: everything always loaded

One project's `CLAUDE.md` was four `@imports`. One of them, the architecture doc, was 1,568 lines and already contained an appendix that a second imported file (1,084 lines) repeated in full. About **2,650 lines load every session, roughly 1,000 of them duplicated**. The architecture doc also contained a long run of padding characters that made `file` report it as binary data.

| Problem | Fix |
|---|---|
| Large stack-agnostic guide always loaded | Keep a short project ARCH in the core; link to the full guide (this handbook) on demand |
| Appendix duplicated in two files | One copy; the other links to it |
| Case study (another project's tree) always loaded | Move to an on-demand doc with a trigger line |
| No size check | Add the `wc -c` check to the docs reviewer |

Origin: vee. The same architecture later shipped in a public-transparency portal with a two-tier split, and in magista-rpg with path-scoped concepts.

## Checklist

- [ ] Router file is 60 lines or less and has a "Where things are" table.
- [ ] The core is ARCH and RULES (plus DESIGN with a UI), and the router plus its imports stay within the budget.
- [ ] Every other doc loads by trigger or by `paths:`.
- [ ] No `@import` inside concept docs or `.claude/rules/`.
- [ ] Concept index lists each area with keywords and code paths.
- [ ] Each package or crate has a `SUMMARY.md` of 40 lines or less (workspaces).
- [ ] Nested agent files are 3-6 bullets.
- [ ] No fact is written in two places.
- [ ] Vendored code has a patch note.
- [ ] The always-loaded size was measured and recorded.

## Related

- [01. Principles](01-principles.md#1-docs-are-a-context-ladder)
- [05. Documentation system](05-documentation-system.md)
- [06. Agent harness](06-agent-harness.md)
- [07. Review agents](07-review-agents.md)
- [templates/root/AGENTS.template.md](../templates/root/AGENTS.template.md)
- [templates/root/CLAUDE.template.md](../templates/root/CLAUDE.template.md)
- [templates/docs/concept.md](../templates/docs/concept.md)
- [templates/docs/module-SUMMARY.md](../templates/docs/module-SUMMARY.md)
