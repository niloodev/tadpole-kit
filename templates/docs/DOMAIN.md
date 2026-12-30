<!-- TEMPLATE: scope, domain rules and vocabulary. Target: /docs/DOMAIN.md. Sections marked (optional), or opening with an (if ...) line, exist only when the project has them: delete the whole section otherwise. Delete this comment. -->
# Domain

## Scope

The single home for scope. Building anything listed under "Out of scope" needs a recorded decision in `docs/DECISIONS.md`.

| Role | Can |
|---|---|
| {{ROLE}} | {{CAPABILITIES}} |

Hierarchy (if roles nest): `{{ROLE_LOW}} < {{ROLE_MID}} < {{ROLE_HIGH}}`; higher roles inherit lower permissions. A tool with a single user keeps one row.

- **In scope (v1):** {{IN_SCOPE_LIST}}
- **Out of scope:** {{OUT_OF_SCOPE_LIST}}

## Glossary

(if the domain has them) Terms the code and the UI must use.

| Term | Meaning | Code name |
|---|---|---|
| {{TERM}} | {{MEANING}} | `{{IDENTIFIER}}` |

## Sources of truth (optional: laws, policies, external specs)

| Rule source | What it defines | Where enforced |
|---|---|---|
| {{LAW_OR_POLICY}} | {{WHAT}} | `{{CODE_PATH}}` |

## Entities and invariants

(if the domain has them) What must always hold for each entity.

- `{{ENTITY}}`: {{INVARIANT}} (e.g. `authorized >= released >= paid`).

## State machine (optional: entities with a lifecycle)

| From | To | Requirement | Who |
|---|---|---|---|
| {{STATE_A}} | {{STATE_B}} | {{REQUIREMENT}} | {{ROLE}} |

Transitions are pure functions in `{{SHARED_DIR}}/domain` and are enforced in the service layer.

