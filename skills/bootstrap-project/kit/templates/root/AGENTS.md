<!-- TEMPLATE: root agent instructions (source of truth for every coding agent). Target: /AGENTS.md. Fill every {{PLACEHOLDER}}, keep it within the router cap (handbook/04-context-engineering.md, context budget), delete this comment. Markers: (M+) = sizes M and L only; (S only); (if services); (UI only); (if contracts/generated code); (if the project uses PRs); (if a design critic). Delete lines whose marker does not apply, then delete the markers. -->
# {{PROJECT_NAME}}

{{ONE_LINE_PITCH}} Status: {{STATUS_LINE}}. (M+) Plan in `docs/ROADMAP.md`.

Stack: {{STACK_ONE_LINE}}

## Where things are

| Topic | Read |
|---|---|
| Architecture, layers, unit anatomy, Definition of Done | `docs/ARCH.md` (always loaded) |
| Code rules and writing style | `docs/RULES.md` (always loaded) |
| Scope, roles, domain rules and vocabulary | `docs/DOMAIN.md` |
| Decisions (append-only) | `docs/DECISIONS.md` |
| (UI only) Design system and accessibility | `docs/DESIGN.md` |
| (M+, or S with secrets, network or untrusted input) Security controls and change checklist | `docs/SECURITY.md` |
| (if it exposes an interface) Routes, commands or events and who can use them | `docs/API.md` |
| (if deployed or distributed) Deploy, env vars, backups | `docs/DEPLOY.md` |
| (M+) Milestones and history | `docs/ROADMAP.md` |
| (L, or M with 4+ areas) Feature concepts (loaded by path) | `docs/concepts/*.md` |

Read the document for a topic before changing anything in it.

## Read on demand

- (M+) `docs/SECURITY.md` when touching auth, sessions, permissions, routes, uploads or exports.
- (if deployed or distributed) `docs/DEPLOY.md` when touching Docker, env vars, CI or caching.
- (M+) `docs/ROADMAP.md` when starting or closing a stage.
- (L, or M with 4+ areas) `docs/concepts/{{AREA_SLUG}}.md` before changing code of that area (index below).

## Concept index (L, or M with 4+ areas)

- `docs/concepts/{{AREA_SLUG}}.md`: {{KEYWORDS}} (`{{CODE_PATHS}}`)

## Layout

- `{{DIR_1}}/`: {{ROLE_1}}
- `{{DIR_2}}/`: {{ROLE_2}}

## Commands

Everything goes through `{{ENTRY_POINT}}` (e.g. `./scripts/dev.sh`, `make`, `just`, root package scripts): `{{BUILD_VERB}}` · `{{TEST_VERB}}` · `{{LINT_VERB}}` · `{{FORMAT_VERB}}` · `{{RUN_VERB}}` · `help`.
(if services) Also `up` · `down` · `logs` · `migrate <name>`.
Before finishing any task: {{LINT_CMD}}, {{TYPECHECK_CMD}} (if typed) and {{TEST_CMD}} green. (UI only) If a user flow changed, also {{E2E_CMD}}.

## Verify (S only)

Before saying a change is done, run and report each step (never claim a step you did not run): {{LINT_CMD}} · {{TEST_CMD}} · {{BUILD_CMD}}.

## Review rule (S only)

After each change, run the `quality-reviewer` agent on the diff, plus `security-reviewer` if the change touches secrets, the network or untrusted input. Fix confirmed findings, re-run Verify, then report each verdict.
(UI only, if a design critic) Before showing a UI change to the user, run `/{{DESIGN_CRITIC}} critique` and `audit`; fix clear findings.
(if the project uses PRs) Before any push that opens or updates a PR, re-read the whole branch diff against `{{MAIN_BRANCH}}` as a strict reviewer would (names, casts, duplicated rules, untested branches), show the findings and fix only the approved ones. Docs-only PR: may skip, say so.

## Workflow per stage (M+)

1. Implement the stage scope with lint, typecheck, tests and build green.
2. (UI only, if a design critic) `/{{DESIGN_CRITIC}} critique` and `audit` on the changed screens; fix clear findings, list the rest. `docs/DESIGN.md` wins.
3. Stop and ask the user to validate it (browser, device or CLI). Do not run reviewers before the ok.
4. With the ok, run `/close-stage`: e2e (UI only) + reviewers in parallel, fixes, ROADMAP and DECISIONS updated, your approval, commit on the stage branch.
5. Before every push that opens or updates a PR: `pr-review` on the whole branch, findings to the user, fix the approved ones (docs-only PR: may skip, say so). Push or open the PR only when asked.

## Project rules

- **Docs change in the same commit** as the behavior they describe.
- **Tests are mandatory** for every behavior, including the denied path of every permission.
- **Business rules live only in {{RULES_HOME}}.** Clients never reimplement them.
- (if contracts/generated code) **Contracts first**: {{CONTRACT_SOURCE}} is the source of truth; generated code is never edited by hand.
- **Conventional Commits** on a branch, never directly on `{{MAIN_BRANCH}}`. No push or merge unless the user asks.
- **Out of scope**: see `docs/DOMAIN.md#scope`. Do not build anything listed there without a recorded decision.
- If a request contradicts `docs/DECISIONS.md`, stop and ask.
