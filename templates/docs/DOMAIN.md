<!-- TEMPLATE: scope, domain rules and vocabulary. Target: /docs/DOMAIN.md. Delete the lines whose marker does not apply (on a heading, the whole section), then the markers. A project with one user and no roles has no Roles subsection. Delete this comment. -->
# Domain

## Scope

The single home for scope. Building anything listed under "Out of scope" needs a recorded decision in `docs/DECISIONS.md`.

- **In scope (v1):** {{IN_SCOPE_LIST}}
- **Out of scope:** {{OUT_OF_SCOPE_LIST}}

### Roles

(if roles)

| Role | Can |
|---|---|
| {{ROLE}} | {{CAPABILITIES}} |

(if roles nest) Hierarchy: `{{ROLE_LOW}} < {{ROLE_MID}} < {{ROLE_HIGH}}`; higher roles inherit lower permissions.

## Glossary

(if the domain has its own vocabulary)

Terms the code, the docs and any text shown to users must use.

| Term | Meaning | Code name |
|---|---|---|
| {{TERM}} | {{MEANING}} | `{{IDENTIFIER}}` |

## Sources of truth

(if laws or contracts apply)

| Rule source | What it defines | Where enforced |
|---|---|---|
| {{LAW_OR_POLICY}} | {{WHAT}} | `{{CODE_PATH}}` |

## Entities and invariants

(if the domain has entities with invariants)

What must always hold for each entity.

- `{{ENTITY}}`: {{INVARIANT}} (e.g. `authorized >= released >= paid`).

## State machine

(if the domain has states)

| From | To | Requirement | Who |
|---|---|---|---|
| {{STATE_A}} | {{STATE_B}} | {{REQUIREMENT}} | {{ROLE}} |

Transitions are pure functions in `{{CODE_PATH}}` and are enforced where `docs/ARCH.md` says the rules live.
