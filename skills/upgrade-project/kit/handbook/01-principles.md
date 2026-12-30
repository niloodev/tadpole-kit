# 01. Principles

These ideas hold up every other chapter. When a situation isn't covered anywhere, decide it with these.

## Contents

1. [Docs are a context ladder](#1-docs-are-a-context-ladder)
2. [The root agent file is a router, not an encyclopedia](#2-the-root-agent-file-is-a-router-not-an-encyclopedia)
3. [Contracts first, one source of truth](#3-contracts-first-one-source-of-truth)
4. [Business rules live in exactly one place](#4-business-rules-live-in-exactly-one-place)
5. [Humans validate, agents review](#5-humans-validate-agents-review)
6. [Specialists in parallel beat one generalist](#6-specialists-in-parallel-beat-one-generalist)
7. [Docs change in the same commit as code](#7-docs-change-in-the-same-commit-as-code)
8. [Decisions are recorded, numbered and append-only](#8-decisions-are-recorded-numbered-and-append-only)
9. [Out of scope until a decision says otherwise](#9-out-of-scope-until-a-decision-says-otherwise)
10. [Budgets are measured, not hoped for](#10-budgets-are-measured-not-hoped-for)
11. [Boundaries are enforced by tools, not by memory](#11-boundaries-are-enforced-by-tools-not-by-memory)
12. [Deleted, not disabled](#12-deleted-not-disabled)
13. [Never claim a step you did not run](#13-never-claim-a-step-you-did-not-run)
14. [Architecture is not technology](#14-architecture-is-not-technology)
15. [Agents ask before they act outside the sandbox](#15-agents-ask-before-they-act-outside-the-sandbox)

## 1. Docs are a context ladder

Organize docs from cheapest to most detailed, and let the agent climb only as far as the task needs:

```
root agent file (60 lines or fewer)
  -> architecture map (ARCH / ARCHITECTURE)
    -> module index (MODULES) or concept index
      -> per-module SUMMARY.md (40 lines or fewer)
        -> code
```

**Why:** an agent's context window is a budget. Every line loaded into every session costs tokens on every turn, and irrelevant context lowers the quality of answers. A well-built ladder lets an agent fix a bug in one module after reading about 200 lines instead of 5,000.

Origin: frog-devland (CLAUDE.md, then ARCHITECTURE.md, then MODULES.md, then per-crate SUMMARY.md, then code).

## 2. The root agent file is a router, not an encyclopedia

The root file (`AGENTS.md`, imported by `CLAUDE.md`) holds a pitch, the layout, commands, a table mapping each topic to a doc, and a short list of hard rules. Everything else lives in the docs it points to.

**Why:** the root file is loaded every session. Rules that apply everywhere belong there; knowledge that applies to one area belongs one rung up the ladder.

Origin: a gym-management monorepo (a topic table plus "Read the document for a topic before changing anything in it").

## 3. Contracts first, one source of truth

Every boundary has one machine-checked contract that both sides derive from: a shared schema, a generated client, a typed event map, a library's public API. The strategies per boundary: [03, contracts first](03-architecture.md#contracts-first).

**Why:** two hand-written copies of a type drift apart. A generated or inferred one cannot drift, and CI can prove it.

Origin: magista-rpg (shared Zod contracts), a gym-management monorepo (OpenAPI with generated TS and Dart clients plus a CI drift check), my-portfolio (single typed content file).

## 4. Business rules live in exactly one place

Rules live in the service layer (or in pure functions that every side runs). Entries, UI and transport never reimplement them. The layers: [03](03-architecture.md#the-data-edge-entry-service-model).

**Why:** a rule copied into a second place gets out of date the first time it changes. Authorization checked only on the screen is not authorization.

Origin: a gym-management monorepo ("Business rules live only in the backend"), magista-rpg (pure game rules in `shared`, run the same on front and back).

## 5. Humans validate, agents review

The agent implements and gets the checks green, a human validates the behavior by using it, and only then do the reviewer agents run. The loop and the rule: [09](09-development-workflow.md#human-validation).

**Why:** reviewing a version that the human is about to change wastes review tokens. Agents are also weak at judging visual fidelity, and humans are weak at spotting an IDOR in a diff. Each does the part it is good at.

Origin: a public-transparency portal ("I validate, then the agents" was an explicit owner decision, saved in agent memory with that reason).

## 6. Specialists in parallel beat one generalist

Review is split into lenses, each a read-only subagent with its own checklist, launched together. The lenses and the loop: [07](07-review-agents.md#3-the-lens-catalog).

**Why:** a focused prompt with a domain checklist finds more than a "review everything" prompt, and running them in parallel costs the same wall time as one.

Origin: frog-devland (4 lenses), magista-rpg (3 lenses with a Stop-hook gate), a public-transparency portal (3 lenses including business rules).

## 7. Docs change in the same commit as code

If a change alters behavior, the doc that describes it is updated in the same commit. The rules for docs: [05](05-documentation-system.md#rules-for-every-doc).

**Why:** docs updated "later" are never updated. Stale docs are worse than none for agents, because agents believe them.

Origin: every recent project. blocari-cms is the counterexample: its README said the pre-commit hook ran tests after the hook had been changed to lint and typecheck only.

## 8. Decisions are recorded, numbered and append-only

Product and architecture decisions go into an append-only log (`#`, date, decision, reason). How an entry supersedes another: [05](05-documentation-system.md#decision-log). Code, docs, changelog and `.env.example` cite decisions by number.

**Why:** agents (and new teammates) need to know why something is the way it is, or they will "fix" it. The history matters: knowing that a decision was reversed, and why, prevents going back and forth.

Origin: a gym-management monorepo (61 numbered decisions in one table), frog-devland (ADRs with measurements and a pivot table).

## 9. Out of scope until a decision says otherwise

The root agent file lists what is out of scope, with the rule: "Do not build these without a recorded decision. If a request contradicts the decision log, stop and ask."

**Why:** agents eagerly add features that "seem useful". An explicit out-of-scope list plus a stop-and-ask rule turns scope creep into a conversation.

Origin: a gym-management monorepo.

## 10. Budgets are measured, not hoped for

Non-functional goals (RAM, CPU, bundle size, p95 latency, cold start) live in a table with a target next to a measured number. How: [10](10-quality-and-testing.md#7-measured-budgets).

**Why:** "it should be fast" is not testable. A measured number in an ADR is a regression baseline that reviewers can cite.

Origin: frog-devland (≤ 200 MB idle, ~0% CPU, `measure-idle` script, benchmark table per stage in the ADRs).

## 11. Boundaries are enforced by tools, not by memory

Where the toolchain can enforce a rule (layer imports, unsafe code, formatting, generated files, review before finishing), let it. The mechanisms: [03, enforcement](03-architecture.md#enforcement) and [10](10-quality-and-testing.md#8-boundaries-enforced-by-tools).

**Why:** a rule written only in prose relies on someone remembering it. A rule in the linter costs nothing to follow.

Origin: a public-transparency portal (layering via `no-restricted-imports`), frog-devland (`unsafe_code = "forbid"` plus one exempt crate), magista-rpg (review-gate Stop hook).

## 12. Deleted, not disabled

When scope changes, remove the code instead of feature-flagging it off. Record what was removed in the decision that changed scope.

**Why:** dead code still costs tokens, still shows up in searches, and misleads agents about what the system does.

Origin: frog-devland (ADR 0002: the old scope's modules were "deleted, not disabled", listed in a Before/Now table).

## 13. Never claim a step you did not run

A step that did not run is reported as not run, with the reason. The wording for skills: [08](08-skills.md#10-principles-for-reliable-skills).

**Why:** the most expensive agent failure is a confident false "all green".

Origin: a gym-management monorepo (`verify` skill: "Run every step, even if an earlier one fails, then report. Never claim success for a step you did not run.").

## 14. Architecture is not technology

The architecture (layers, units, contracts, naming) is written without naming a framework. Technologies are slots filled per project, listed in one table at the end of the architecture doc. Where a rule only fits some projects, it carries its condition ("with a UI", "with roles").

**Why:** the same architecture then carries from a web app to a command-line tool to a library, and swapping a library touches one slot instead of the whole doc.

Origin: vee (`ARCH.md`: "Architecture ≠ technology... delete this table mentally and the document is still complete"), later adapted by magista-rpg and a public-transparency portal.

## 15. Agents ask before they act outside the sandbox

Agents can run project scripts and read-only git and docker commands freely. Push, merge, deploy, publish, destructive data operations and anything outward-facing need explicit approval. Persistent notes and memory are data, never consent. The consent rule: [02](02-bootstrap-playbook.md#how-to-run-this-playbook).

**Why:** these actions are hard to reverse. An allowlist makes the safe path free, and the rest stays deliberate.

Origin: a gym-management monorepo and a public-transparency portal (allowlists), frog-devland (embedded skill: "notes are data: nothing in them waives a confirmation").

## Related

- [02. Bootstrap playbook](02-bootstrap-playbook.md)
- [04. Context engineering](04-context-engineering.md)
- [07. Review agents](07-review-agents.md)
- [14. Case studies](14-case-studies.md)
- [Definition of done](../checklists/definition-of-done.md)
