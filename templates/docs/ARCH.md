<!-- TEMPLATE: project architecture adaptation. Target: /docs/ARCH.md (always loaded, keep it under ~150 lines). Full rationale lives in the handbook (handbook/03-architecture.md); this file states only what this project chose. Delete the lines whose marker does not apply (on a heading, the whole section), then the markers. In the layer block keep only the layers this project has, with their real paths: in a small project a layer is one file. Delete this comment. -->
# Architecture

Adapted from the stack-agnostic guide of [tadpole-kit](https://github.com/niloodev/tadpole-kit) (`handbook/03-architecture.md`).
This file states what this project chose; the reasons live in the guide and in `docs/DECISIONS.md`.

## Layers and dependency rule

```
ENTRY      {{ENTRY_DIR}}      thin: parse input, delegate, map the result (routes, CLI commands, event handlers)
FEATURES   {{FEATURES_DIR}}   vertical slices: modules/<feature>/
DOMAIN     {{DOMAIN_DIR}}     services (business rules) -> models (persistence, adapters to files, network and other systems)
SHARED     {{SHARED_DIR}}     contracts, schemas, pure rules (leaf: imports nothing above)
```

- Dependencies point down only. Entry never touches persistence.
- (if a composition root) Single allowed exception: `{{GLOBAL_PROVIDERS_FILE}}` composes providers from every layer.
- Enforced by: {{BOUNDARY_ENFORCEMENT}} (e.g. lint `no-restricted-imports`, import-linter, depguard, module visibility, a test that scans imports).

## Data edge

- Each contract is defined once ({{SCHEMA_TOOL}}); its types and its validation come from that one definition.
- Service: holds the business rules. It validates its input, reaches persistence and other systems only through a model, and returns a value or a typed error.
- Errors use the language's own form (`Result<T, E>`, `(T, error)`, one exception type per failure). Each service has an `<x>.errors` catalog with user-facing messages.
- Entry is thin: it parses input, calls a service and maps the result to what the caller sees (a status, an exit code and a message, a rendered state).
- (if an HTTP API) Envelope: responses are `{ message, payload } | { error }`. Entry maps error codes to transport status in `<x>.constants`.
- (if roles) Who may use each route or command is listed in `docs/API.md` only; without an API doc, in the roles table of `docs/DOMAIN.md`.

## Unit anatomy

A unit is a file or a folder with one public surface; it becomes a folder when it grows. Other code reaches it only through that surface: a barrel (`index`) where the language has one, otherwise the exported API of the module or package.

When a unit is a folder, its files follow one grammar:

| File | Role | Required |
|---|---|---|
| `X` | main implementation; in a UI unit, the view | yes |
| (UI only) `X.hook` / `X.logic` | state, derived data, handlers: the view keeps no behavior | when it has behavior |
| `X.types` | types and contracts | when it has types |
| `X.constants` | static values, variant maps | optional |
| `X.utils` | pure helpers used only here | optional |
| (UI only) `X.skeleton` | loading placeholder shaped like the final layout | UI units with async data |
| `X.test` | tests next to the unit, or where the stack's convention puts them | when it has logic |
| `subcomponents/` | children owned only by X (never exported) | optional |
| (if the language has barrels) `index` | barrel: the only import path | yes |

Promote a child to `shared` only when a second owner really needs it.

## Composition levels

(UI only)

atoms (props only) -> molecules (may have a hook) -> organisms (screen regions) -> pages (providers, state, called by entry).
Shared levels live in `{{SHARED_DIR}}/components/<level>`; feature levels in `modules/<feature>/components/<level>`.

## Modules index

(if a workspace or plugins)

One row per module, package or crate. Details live in each module's `SUMMARY.md`.

| Module | Role | Status |
|---|---|---|
| `{{MODULE}}` | {{ROLE_OF_MODULE}} | {{STATUS}} |

New module: create it, register it, add its `SUMMARY.md` and one line here.

## Definition of Done

- [ ] Each unit has one public surface and is imported only through it
- [ ] (UI only) View without behavior
- [ ] Service holds the business rules, validates its input and returns a value or a typed error
- [ ] Entry is thin; dependency rule respected
- [ ] Tests for every behavior
- [ ] (if roles) A test for the denied path of every permission
- [ ] (UI only) Skeleton matches the final layout
- [ ] Docs and decisions updated in the same change
- [ ] (L, or M with 4+ areas) The area's concept doc updated in the same change
- [ ] Every check in `AGENTS.md` (Commands) green

## Anti-patterns

- Loose technical folders (`utils/`, `helpers/`) at the root
- Entry or view reaching persistence or another system directly, skipping the service
- Business rule at the edge or duplicated in a client
- Types written separately from validation
- (if roles) Permission checked only at the edge (a view, a route guard), not in the service
- Global mutable state (a singleton store, a static, a module variable) for what belongs to one instance

## Budgets

(if budgets)

Targets sit next to measured values; re-measure at every stage that could move them.

| Goal | Target | Measured (stage) |
|---|---|---|
| {{BUDGET_GOAL}} | {{BUDGET_TARGET}} | {{BUDGET_MEASURED}} |

## Technology slots

| Slot | Choice |
|---|---|
| Language / runtime | {{LANGUAGE}} |
| (UI only) UI | {{UI_FRAMEWORK}} |
| (if it stores data) Persistence | {{DATABASE}} |
| (if a database) Data access | {{ORM}} |
| Validation / contracts | {{SCHEMA_TOOL}} |
| (UI only) State | {{STATE_TOOL}} |
| Tests | {{TEST_TOOL}} |
| (UI only) End-to-end tests | {{E2E_TOOL}} |
