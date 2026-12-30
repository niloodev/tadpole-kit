<!-- TEMPLATE: root agent instructions (source of truth for every coding agent). Target: /AGENTS.md. Fill every placeholder (sources: templates/placeholders.tsv), keep it within the router cap (handbook/04-context-engineering.md, context budget), delete this comment. Markers are the parenthesised conditions at the start of a line, list item (also right after a checkbox) or table row, or alone on the line under a heading (then they cover the whole section). Delete what a marker that does not apply covers, then delete the markers. At size L, when the file passes 60 lines, drop the Layout section first (the concept index already carries the paths). -->
# {{PROJECT_NAME}}

{{ONE_LINE_PITCH}}.

Status: {{STATUS_LINE}}.

Stack: {{STACK_ONE_LINE}}

## Where things are
| Topic | Read |
|---|---|
| Architecture, layers, Definition of Done | `docs/ARCH.md` (always loaded) |
| Code rules and writing style | `docs/RULES.md` (always loaded) |
| Scope, roles, domain rules and vocabulary | `docs/DOMAIN.md` |
| Decisions (append-only) | `docs/DECISIONS.md` |
| (UI only) Design system and accessibility | `docs/DESIGN.md` |
| (M+, or S when sensitive) Security controls; read before touching auth, sessions, permissions, uploads, exports or secrets | `docs/SECURITY.md` |
| (if it exposes an interface) Routes, commands or events and who can use them | `docs/API.md` |
| (if deployed) How it is deployed or installed; read before touching packaging, env vars or CI | `docs/DEPLOY.md` |
| (M+) Stages and history; read when starting or closing a stage | `docs/ROADMAP.md` |
| (L, or M with 4+ areas) Feature concepts, loaded by path; read before changing code of that area | `docs/concepts/*.md` |

Read the document for a topic before changing anything in it.

## Concept index
(L, or M with 4+ areas)
- `docs/concepts/{{AREA_SLUG}}.md`: {{KEYWORDS}} (`{{CODE_PATHS}}`)

## Layout
- `{{DIR_1}}/`: {{ROLE_1}}
- `{{DIR_2}}/`: {{ROLE_2}}

## Commands
Everything goes through `{{ENTRY_POINT}}`: `{{TEST_CMD}}` · `{{LINT_CMD}}` · `{{RUN_CMD}}`.
(if the entry point has a help command) List them all: `{{HELP_CMD}}`.
(if a formatter) Also `{{FORMAT_CMD}}`.
(if services) Also `{{SERVICES_UP_CMD}}` and `{{SERVICES_DOWN_CMD}}`.
Before finishing any task, these are green:
- `{{LINT_CMD}}`
- `{{TEST_CMD}}`
- (if there is something to build) `{{BUILD_CMD}}`
- (if a formatter) `{{FORMAT_CHECK_CMD}}`
- (if a separate type check) `{{TYPECHECK_CMD}}`
- (UI only) `{{E2E_CMD}}`, when a user flow changed

## Verify
(S only)
Before saying a change is done, run every check above and report each one. Never claim a step you did not run.

## Review rule
(S only)
After each change, run the `quality-reviewer` agent on the diff. Fix confirmed findings, re-run Verify, then report each verdict.
(if the security reviewer is installed) Also run `security-reviewer` when the change touches secrets, the network or untrusted input.
(if a design critic) Before showing a UI change to the user, run `/{{DESIGN_CRITIC}} critique` and `audit`; fix clear findings.
(if the project uses PRs) Before any push that opens or updates a PR, re-read the whole branch diff against `{{MAIN_BRANCH}}` as a strict reviewer would (names, casts, duplicated rules, untested branches), show the findings and fix only the approved ones. Docs-only PR: may skip, say so.

## Next
(S only)
- {{NEXT_STEP}}

## Workflow per stage
(M+)
1. Implement the stage scope with the `new-feature` skill, checks green. A change outside a stage ends in `review-change` instead of steps 3 and 4.
2. (if a design critic) `/{{DESIGN_CRITIC}} critique` and `audit` on the changed screens; fix clear findings, list the rest. `docs/DESIGN.md` wins.
3. Stop and ask the user to validate it (browser, device, CLI or API). Do not run reviewers before the ok.
4. With the ok, ask the user to run `/close-stage N` (only the user can start it): checks, reviewers in parallel, fixes, roadmap, decisions and changelog updated, approval, commit on the stage branch.
5. (if the project uses PRs) Before every push that opens or updates a PR: `pr-review` on the whole branch, findings to the user, fix the approved ones (docs-only PR: may skip, say so). Push or open the PR only when asked.

## Project rules
- **Docs change in the same commit** as the behavior they describe.
- **Tests are mandatory** for every behavior.
- (if roles) Every permission has a test for the denied path.
- **Business rules live only in {{RULES_HOME}}.** No other layer reimplements them.
- (if generated code) **Contracts first**: {{CONTRACT_SOURCE}} is the source of truth; generated code is never edited by hand.
- **Conventional Commits** on a branch, never directly on `{{MAIN_BRANCH}}`. No push or merge unless the user asks. {{COMMIT_RULE}}
- **Out of scope**: see `docs/DOMAIN.md#scope`. Do not build anything listed there without a recorded decision.
- If a request contradicts `docs/DECISIONS.md`, stop and ask.
