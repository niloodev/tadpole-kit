# 07. Review agents

How specialized, read-only reviewer subagents check every change in parallel, what they look for, how to brief them, how to act on their findings, and how to make the process mandatory instead of optional.

## Contents

- [1. What a review agent is](#1-what-a-review-agent-is)
- [2. Why parallel specialists beat one generalist](#2-why-parallel-specialists-beat-one-generalist)
- [3. The lens catalog](#3-the-lens-catalog)
- [4. Anatomy of a reviewer file](#4-anatomy-of-a-reviewer-file)
- [5. The report contract](#5-the-report-contract)
- [6. Orchestration: the review loop](#6-orchestration-the-review-loop)
- [7. Writing a good brief](#7-writing-a-good-brief)
- [8. Timing: when to review](#8-timing-when-to-review)
- [9. Enforcement levels](#9-enforcement-levels)
- [10. Triage rules](#10-triage-rules)
- [11. Recording verdicts](#11-recording-verdicts)
- [12. Cost control](#12-cost-control)
- [13. Failure modes and fixes](#13-failure-modes-and-fixes)
- [14. Designing a new lens](#14-designing-a-new-lens)
- [Related](#related)

---

## 1. What a review agent is

A **subagent** is a second agent session that the main agent starts with its own prompt, its own tool list and its own context window. In Claude Code it is a Markdown file in `.claude/agents/<name>.md`. The main agent launches it with the Agent tool and receives only its final report.

Three properties define a review agent:

| Property | Meaning | Why it matters |
|---|---|---|
| **Starts with no conversation context** | It does not see what the main agent discussed, planned or tried. It sees only the brief and what it reads itself. | It reviews the code, not the intent. It is not anchored on the implementer's assumptions. The flip side: you must brief it. |
| **Read-only** | It may read, search and run checks. It never edits, commits, migrates or changes data. | The implementer stays the single writer. Findings come back as a list the main agent triages. No surprise edits. |
| **Specialized** | One lens per agent: security, performance, accessibility, docs, and so on. | A focused checklist finds more than a generic "review this". Each lens can have its own tools and budget. |

The main agent stays in charge. Reviewers report; the main agent decides, fixes and re-verifies.

> Origin: four reviewers in frog-devland, three in magista-rpg, three in a public-transparency portal, three general-purpose reviewers launched by a skill in a gym-management monorepo.

## 2. Why parallel specialists beat one generalist

| One generalist reviewer | N parallel specialists |
|---|---|
| One long checklist, attention spreads thin. The last items get skimmed. | Each agent has 6 to 12 checks and goes deep. |
| Same tools for every concern. | Tools scoped per lens (the visual reviewer has no shell). |
| Sequential: one long run. | Launched in **one message**, they run at the same time. Wall-clock cost is roughly the slowest one. |
| One context window fills with every doc. | Each reads only the docs for its lens. |
| Findings mixed together. | Findings grouped by domain, each with its own verdict. |

Which lenses a project gets is decided by [`templates/manifest.tsv`](../templates/manifest.tsv), by size and condition. Past 5 lenses, triage becomes the bottleneck: keep reports short and re-review only the lenses with findings ([12](#12-cost-control)).

## 3. The lens catalog

Pick the lenses the project needs. Each row maps to a template in [`../templates/claude/agents/`](../templates/claude/agents/).

| Lens | What it checks | Tools | Include when | Origin |
|---|---|---|---|---|
| **Security** | Authorization on every entry (role read from the DB, not from the token), fail-closed defaults, input validation with limits, injection (SQL, shell, XSS, CSV formulas), secrets and env (new var in schema + example + deploy doc), session and cookie flags, rate limits, error messages that leak, dependency audit when the manifest changed, unsafe/FFI isolation, processes started without a shell | Read, Grep, Glob, Bash | Sizes M and L always; size S only if the project touches secrets, network or untrusted input ([sizing](02-bootstrap-playbook.md#sizing-minimal-vs-full-harness)) | All five projects |
| **Performance** | Work in render/update paths, N+1 queries, missing indexes, unbounded caches and channels, I/O on the UI thread, polling, subscriptions alive while hidden, memory and GPU resource cleanup, bundle size and lazy loading. Measures against a **reference scale** (the realistic worst case). | Read, Grep, Glob, Bash | Projects with budgets or a reference scale (UI, realtime, large data) | frog-devland, magista-rpg |
| **Quality / tests** | Reads the results of [the checks](09-development-workflow.md#the-checks) and runs only what the brief does not cover. Layering and dependency rule, folder-per-unit anatomy, dead code, comments that lie, missing tests ("say exactly what is missing"), races, business rules leaking into clients | Read, Grep, Glob, Bash | Always (can merge with performance in small projects) | magista-rpg, a gym-management monorepo |
| **Accessibility / UX** | WCAG 2.2 AA: landmarks, one h1, keyboard and focus, accessible names, contrast (4.5:1 text, 3:1 graphics), 200% text, 320 px width, reduced motion, tap targets, empty/loading/error/offline states, never color alone, status announcements, robust data (long text, zero, negatives, empty lists) | Read, Grep, Glob, Bash | Any user-facing UI | a public-transparency portal, a gym-management monorepo |
| **Docs** | Every touched module's summary is current and within its size cap, architecture/module index/roadmap status updated, doc comments present on public items, verbose prose, stale docs, duplication between docs | Read, Grep, Glob, Bash | Doc-heavy projects, where docs are agent context (see [04](04-context-engineering.md)) | frog-devland |
| **Visual (static)** | Tokens only, no hardcoded colors or sizes, type ramp, radii, spacing grid, light and dark contrast, DPI scaling, consistent motion curves. **Never captures screenshots.** Must end by asking the human to validate visually with a short checklist. | Read, Grep, Glob (**no Bash**) | Projects with a design system | frog-devland |
| **Domain / business rules** | The diff against the domain rules doc: state machine transitions, value invariants, per-role permissions, wording, cache invalidation after writes. **Checks numbers shown in the UI against the database** with read-only queries. | Read, Grep, Glob, Bash | Projects with real domain rules (finance, legal, health, games) | a public-transparency portal |

Lenses deliberately **not** automated as reviewers: visual fidelity (the human checks it in the browser) and design taste. Say so in the root agent file so nobody expects it. Taste stays the human's call, but in UI projects a design-critic **skill** can make a first pass before the human looks (see below).

### Passes that are skills, not reviewer subagents

Two passes sit next to the lenses but do not follow the reviewer shape (read-only, no servers, report only). The main agent runs them as skills.

| Pass | When | Why it is not a reviewer subagent |
|---|---|---|
| **Design critique** (optional, UI only) | After checks, before human validation | It renders the UI, may start a local server, writes its own files and runs its own sub-agents. Rules in [12](12-design-system.md#10-visual-review-agents-vs-humans) |
| **Pre-PR pass** | After the commit, before each push that opens or updates a PR | It is not a lens on one risk but a last pass on the PR as a whole, and it fixes what the human approves. Rule in [09](09-development-workflow.md#7-pull-requests) |

## 4. Anatomy of a reviewer file

A complete, annotated example. The template lives at [`../templates/claude/agents/security-reviewer.md`](../templates/claude/agents/security-reviewer.md).

```markdown
---
name: security-reviewer
description: >-
  Reviews the current change for security problems (authorization, validation,
  injection, secrets, sessions, dependencies). Use when finishing any task that
  changed code. Read-only: never edits files.
tools: Read, Grep, Glob, Bash
---

You are the security reviewer of {{PROJECT_NAME}} ({{STACK_ONE_LINE}}).
Work **read-only**: never edit, create or delete files, never commit, never run
migrations or change data. Do not start servers.

## Mandatory context
- The core docs (ARCH, RULES) usually already come in your context; read only what is missing.
- Read `docs/SECURITY.md` and `docs/API.md` before the diff.
- Do not read whole docs the diff does not touch. Use the concept index in the
  root agent file to read only the docs for areas of changed files.

## Scope
1. `git status --short`
2. `git diff {{MAIN_BRANCH}}...HEAD` (committed on the branch), plus `git diff HEAD` (not yet committed)
3. `git ls-files --others --exclude-standard` (new files count too)

## Checklist
1. Every new entry (route, action, handler, tool, event) declares who may use it,
   checks it in the service layer, and is listed in `docs/API.md`.
2. Role and ownership come from the database, never from the token or the client.
3. Every external input passes a schema with limits. No `any`.
4. No string-built SQL, no shell strings, no raw HTML injection.
5. New env var: schema + `.env.example` + `docs/DEPLOY.md`.
6. Errors come from the catalog and do not leak internals.
7. If the dependency manifest changed: run `{{AUDIT_CMD}}`.

## Report
Findings from most to least severe. Each: severity (critical, high, medium, low),
`file:line`, the problem, how to exploit it in one sentence, the suggested fix.
Separate **confirmed** (you verified it in the code) from **suspected**.
If nothing relevant: say so and list what you checked.
Under 800 words. No em dashes.
Last line, exactly one of:
VERDICT: approved
VERDICT: fix before finishing
```

What each part does:

| Part | Purpose |
|---|---|
| `name` | How the main agent and skills refer to it. Kebab-case, ends in `-reviewer`. |
| `description` | Read by the main agent to decide when to launch it. Start with the role, then **when** ("Use when finishing any task that changed code"), then the read-only promise. |
| `tools` | The narrowest list that works. Drop Bash for static lenses. Never give Edit or Write. |
| Persona line | Project name and one-line stack so it does not guess the stack. |
| Read-only clause | Repeated in the body because the frontmatter alone does not stop it from trying through Bash. |
| Mandatory context | Which docs first, and the explicit instruction to **not** read everything. |
| Scope via git | One form in every reviewer: `git diff <main>...HEAD` for what is committed on the branch, `git diff HEAD` for what is not, plus new untracked files. |
| Checklist | Numbered, project-specific, 6 to 12 items. Copy budgets and rules into it (for example "budget: 200 MB idle"). |
| Report contract | Fixed shape so the main agent can triage many reports quickly. |
| Verdict line | Machine-greppable final line. |

> Origin: this skeleton is shared by magista-rpg and a public-transparency portal. frog-devland uses a shorter variant with a tabular output (`file:line | severity | problem | fix`).

## 5. The report contract

Every reviewer returns the same shape. Pick one and use it in every lens.

**List form** (richer, good for security and domain):

```text
1. [high] [confirmed] src/modules/orders/orders.service.ts:42
   Problem: role is read from the JWT claim, not from the DB.
   Exploit: a revoked admin keeps admin access until the token expires.
   Fix: load the user with getUserById and check user.role.

2. [low] [suspected] src/core/services/export/csv.ts:18
   Problem: cell values starting with "=" are not escaped.
   Fix: prefix with a single quote when the first char is one of = + - @.

Checked: route guards, input schemas, env schema, error catalog.
VERDICT: fix before finishing
```

**Table form** (compact, good for performance, docs, visual):

```text
| file:line | impact | fix |
|---|---|---|
| ui/island.rs:88 | RAM: clones the full list every frame | borrow, or cache the derived vec |
Estimated idle: ~140 MB, CPU ~0%.
VERDICT: approved
```

Required fields:

| Field | Why |
|---|---|
| Severity | Lets the main agent fix the worst first. Use a fixed scale (critical, high, medium, low) or impact (high, medium, low plus "at what scale"). |
| `file:line` | Forces the reviewer to anchor the claim in real code. A finding without it is a hint, not a finding. |
| Scenario | "How to exploit", "at what scale it appears", "which user is blocked". Proves it is real. |
| Fix | Concrete and small. The main agent may choose another fix. |
| Confirmed vs suspected | Confirmed means verified in the code or by running something. Suspected means plausible, not proven. Triage treats them differently. |
| What was checked | When there are no findings, the list shows the review actually ran. |
| What is already right | Optional (used in a gym-management monorepo). Reduces needless rewrites. |
| Verdict line | `VERDICT: approved` or `VERDICT: fix before finishing`. Easy to grep and to copy into the roadmap. |

## 6. Orchestration: the review loop

```text
 main agent                                 reviewers (read-only, no context)
 ----------                                 ---------------------------------
 implement the change
 run the checks
   all green? no -> fix, rerun
 [UI, optional] design critique skill, fix clear findings
 [observable behavior] ask the human to validate
   human ok? no -> adjust, repeat
 write ONE brief per reviewer
 launch all reviewers in ONE message  ---->  security   performance   a11y   docs
                                              read docs for their lens only
                                              their scope (section 4)
                                              run their checks
                                              verify each finding in code
 collect N reports                    <----  findings + VERDICT
 triage:
   confirmed + in scope  -> fix now
   suspected             -> verify yourself, then fix or drop
   out of scope / old    -> follow-up list
 rerun the checks
 [optional] relaunch only the lenses that had findings
 record verdicts (roadmap history, summary to the user)
 ask for approval -> commit
 pr-review on the whole branch -> human picks fixes -> push / PR when asked
```

"The checks" and the validation rule are defined once, in [09](09-development-workflow.md#the-checks). This loop is packed into two skills, `review-change` for a single change and the user-only `close-stage` for a roadmap stage: [09](09-development-workflow.md#one-change-or-a-whole-stage).

Key points:

- **One message, N tool calls.** If the reviewers are launched one per message they run sequentially. The skill must say "in parallel, in the same message".
- **The main agent fixes.** Reviewers never edit. This keeps one writer and one coherent diff.
- **Re-verify after fixes.** Checks again, always. A second review round only for lenses that reported confirmed findings, and only once.
- **Report to the human.** Each verdict, what was fixed, what became a follow-up.

## 7. Writing a good brief

Reviewers start blank. The brief is the only thing they know about the change. A weak brief produces generic findings.

| Brief element | Example |
|---|---|
| Goal of the change, in user terms | "Professors can now duplicate a workout plan for another student." |
| Files changed | Paste `git diff <main>...HEAD --stat`, plus what is not committed and new files. |
| Flows touched | "Duplicate button on plan page -> POST /plans/:id/duplicate -> PlanService.duplicate." |
| Roles involved | "Only PROFESSOR and above. STUDENT must get 403." |
| What deserves attention | "Ownership check: a professor must not duplicate another gym's plan." |
| Docs to read | "Read docs/concepts/PLANS.md (touched area)." |
| What not to do | "Do not start servers. If e2e is needed and the app is not up, report it was not run." |

Template:

```text
You are reviewing stage {{STAGE_NUMBER}} of {{PROJECT_NAME}}.
Goal: {{GOAL_IN_USER_TERMS}}
Changed files:
{{GIT_DIFF_STAT}}
Flows: {{FLOWS}}
Roles: {{ROLES}}
Pay attention to: {{RISKS}}
Read only: {{DOCS_FOR_THIS_LENS}}
Follow your report contract. End with the VERDICT line.
```

> Origin: "They start without the context of this conversation" is written into the close-stage command of a public-transparency portal and into the Stop hook reason of magista-rpg.

## 8. Timing: when to review

| Situation | Review? | Why |
|---|---|---|
| Change with observable behavior, not yet validated by the human | **Not yet.** With a UI, the optional design critique skill first; then ask the human to validate ([09](09-development-workflow.md#human-validation)). | Review tokens spent on a version that will still change are wasted. |
| Code change, human validated (or nothing to observe) | Yes, all relevant lenses | This is the normal path. |
| Docs-only change | May skip, **must say so** ("skipped review: docs only") | Cheap, but the skip is explicit and visible. |
| Config or dependency bump | Security (audit) + quality (checks) | Supply chain and build breakage are the real risks. |
| Large stage (many features) | Yes, at stage close | Cheaper than per-commit, and reviewers see the whole flow. |
| Hotfix | Security + quality minimum | Speed matters, but auth and tests still do. |
| Before the push that opens or updates a PR | `pr-review` on the whole branch ([09](09-development-workflow.md#7-pull-requests)) | Not a lens; a last pass on the PR as a whole. |

> Origin: "I validate, then the agents review" was chosen explicitly in a public-transparency portal, so review cost is not spent on versions that will change.

## 9. Enforcement levels

How sure do you want to be that review happens? Three levels, each building on the previous one.

| Level | Mechanism | Strength | Cost | Origin |
|---|---|---|---|---|
| **1. Rule** | A "Mandatory workflow per feature" section in the root agent file: checks green, then the N reviewers in parallel, then fix | Weak. The agent may forget in long sessions or when the user rushes it. | Zero setup | frog-devland |
| **2. Skill** | A skill that contains the whole sequence: `review-change` for a single change (the agent runs it after `verify`), the user-only `/close-stage N` to close a roadmap stage; then `pr-review` before a PR | Medium. Runs reliably once invoked, but someone must invoke it. | One file | a public-transparency portal, a gym-management monorepo |
| **3. Stop hook gate** | A `Stop` hook fingerprints the diff. If code changed since the last review, it **blocks the first attempt to end the turn** and returns the review instructions as the reason. | Strong nudge, not a hard lock: Claude Code sets `stop_hook_active` on the retry, so the gate fires once per turn (and again on the next turn while the diff stays unreviewed). | A script plus settings | magista-rpg |

### The Stop hook gate in short

Template: [`../templates/claude/hooks/review-gate.sh`](../templates/claude/hooks/review-gate.sh), wired in [make-settings.sh](../tools/make-settings.sh).

- On `Stop`, the hook fingerprints everything that differs from the branch's base (committed or not, plus new files) and compares it with `.claude/.review-state`.
- Unreviewed changes: it returns `{"decision":"block","reason":"..."}`, and the reason is the review instruction (the project's installed reviewers in parallel, fix, re-run the checks, `review-gate.sh --mark`, verdicts in the summary).
- `--mark` records the reviewed fingerprint; `stop_hook_active` lets the retry through, so it never loops.
- Test: see [06](06-agent-harness.md#stop-the-review-gate).

The full algorithm and the wiring are in [06. Agent harness](06-agent-harness.md).

Tradeoffs:

| Pro | Con |
|---|---|
| Nobody needs to remember the process | Every turn with code changes pays for a review (use the one-line exemption for trivial work) |
| The instruction lives next to the enforcement | Needs `git` and a POSIX shell (write a PowerShell twin on Windows-only projects) |
| Loop-safe by design | A broken hook blocks work: keep it small and tested |

Recommendation, by [harness size](02-bootstrap-playbook.md#sizing-minimal-vs-full-harness): size S stays at level 1; size M uses level 2 and adds level 3 when agents run long autonomous sessions; size L uses level 3.

## 10. Triage rules

| Finding type | Action |
|---|---|
| Confirmed, in scope of this change | Fix now, before commit |
| Suspected | Verify it yourself in the code. Then fix it or drop it, and say which |
| Confirmed, pre-existing (not introduced by this diff) | Follow-up item, unless it is critical security |
| Out of scope (a new feature, a refactor) | Follow-up item in the roadmap or backlog |
| Conflicts with a recorded decision | Do not "fix" it. Point to the decision number. If the decision looks wrong, ask the human |
| Contradicts another reviewer | The main agent decides and writes one sentence why |

After fixes: rerun all checks. A finding is closed only when the code changed and the checks are green. Never report "fixed" for something you did not rerun.

## 11. Recording verdicts

Verdicts are evidence. Keep them where the project tracks progress.

ROADMAP history table (template: [`../templates/docs/ROADMAP.md`](../templates/docs/ROADMAP.md)):

```markdown
| Date | Stage | Reviewer verdicts | Pending / follow-ups |
|---|---|---|---|
| 2026-11-12 | 3 | security: fix -> fixed · a11y: approved · domain: fix -> fixed | CSV export rate limit (follow-up) |
| 2026-11-20 | 4 | security: approved · a11y: fix -> fixed · domain: approved | none |
```

Also:

- The final message to the human lists each verdict, what was fixed and what was deferred.
- Deferred items go to the roadmap backlog, not only to chat.
- Visual checks that need a human go to `docs/VALIDATE.md` (template: [`../templates/docs/VALIDATE.md`](../templates/docs/VALIDATE.md)).

## 12. Cost control

| Technique | Effect |
|---|---|
| Scope to the diff (`git diff`, untracked files) | Reviewers do not wander the whole repo |
| "Core is already in your context; read only what is missing" | Avoids re-reading always-loaded docs |
| Read only concept docs of touched areas (via the index or `paths:`) | Docs cost scales with the change, not the project. See [04](04-context-engineering.md) |
| Word cap (around 800 words) | Short reports, faster triage |
| Narrow tool lists | Static lenses cannot spend time running things |
| `model` and `effort` in a subagent's frontmatter | A checklist lens can run on a cheaper model than the main agent |
| Human validation before review | No review of a version that is about to change |
| Re-review only lenses with confirmed findings | Avoids a full second round |
| Skip with explanation for docs-only work | Zero cost, still visible |

## 13. Failure modes and fixes

| Failure | Symptom | Fix in the reviewer prompt or process |
|---|---|---|
| Hallucinated findings | Plausible issue, wrong file or line, or the code already handles it | Require `file:line` + scenario, and "verify every finding in the code". Split confirmed from suspected. The main agent verifies suspected ones |
| Reviewer starts servers or seeds data | Ports busy, data changed, slow runs | "Do not start servers. If e2e needs the app and it is not up, report that it was not run and why" |
| Reviewer edits files | Unexpected diff | No Edit/Write in `tools`, read-only clause in the body, Stop gate notices the new diff |
| Generic advice | "Consider adding more tests" | Project-specific checklist, and "say exactly what is missing" |
| Endless review loop | Fix, review, new nitpicks, fix again | One re-review round maximum, only for lenses with confirmed findings. Stop hook honors `stop_hook_active` |
| Reviewers re-read everything | Slow and expensive runs | Explicit "do not read whole docs the diff does not touch" |
| Test failure blamed on the app | Flaky or wrong test reported as a bug | "A failure only counts as an app bug after you read the error and confirm it. If the test is wrong, say so" |
| Measurement side effects | Temp scripts left in the repo | "Write measurement scripts only in a temp job dir and clean up" |
| Agents not registered | Session opened from a parent folder does not load project agents | Fallback: launch general-purpose agents and tell them to read `.claude/agents/<name>.md` as their instructions |

## 14. Designing a new lens

1. **Name the risk.** What kind of bug has escaped before, or would hurt most? (Data loss, wrong numbers, broken offline mode.)
2. **Write the checklist from real incidents.** 6 to 12 items, each verifiable in code or by a command.
3. **Copy the relevant rules into the prompt.** Budgets, invariants, the reference scale. The reviewer does not know them otherwise.
4. **Pick the narrowest tools.** If it can judge by reading, drop Bash.
5. **Point to one doc.** Each lens should have a home doc (SECURITY, DESIGN, DOMAIN, a perf ADR).
6. **Reuse the report contract.** Same verdict line as the others.
7. **Run it on a past diff** where you know the bug. If it does not find it, sharpen the checklist.
8. **Add it to the enforcement mechanism** (root agent file rule, the review skills, the gate's reviewer list).

---

## Related

- [04. Context engineering](04-context-engineering.md): why reviewers read only touched docs
- [06. Agent harness](06-agent-harness.md): subagents, hooks and settings in general
- [08. Skills](08-skills.md): the `review-change` and `pr-review` skills, skill chains, third-party skills
- [09. Development workflow](09-development-workflow.md): where review sits in the stage loop, the pre-PR pass
- [10. Quality and testing](10-quality-and-testing.md): checks the quality reviewer runs
- [11. Security baseline](11-security-baseline.md): what the security lens enforces
- [12. Design system](12-design-system.md): the design critique and the visual review split
- Templates: [security](../templates/claude/agents/security-reviewer.md), [performance](../templates/claude/agents/performance-reviewer.md), [quality](../templates/claude/agents/quality-reviewer.md), [a11y](../templates/claude/agents/a11y-reviewer.md), [docs](../templates/claude/agents/docs-reviewer.md), [visual](../templates/claude/agents/visual-reviewer.md), [domain](../templates/claude/agents/domain-reviewer.md)
- [`close-stage` skill](../templates/claude/skills/close-stage/SKILL.md), [`review-change` skill](../templates/claude/skills/review-change/SKILL.md), [`pr-review` skill](../templates/claude/skills/pr-review/SKILL.md), [review gate hook](../templates/claude/hooks/review-gate.sh)
- Checklist: [stage close](../checklists/stage-close.md)
