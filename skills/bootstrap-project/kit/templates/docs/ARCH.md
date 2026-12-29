<!-- TEMPLATE: project architecture adaptation. Target: /docs/ARCH.md (always loaded, keep it under ~150 lines). Full rationale lives in the handbook (handbook/03-architecture.md); this file states only what this project chose. Sections marked (UI only) or (if HTTP API) are deleted when they do not apply. Delete this comment. -->
# Architecture

Adapted from the stack-agnostic guide of [tadpole-kit](https://github.com/niloodev/tadpole-kit) (`handbook/03-architecture.md`).
Technology slots are filled in the table at the end; everything above it is stack-independent.

## Layers and dependency rule

```
ENTRY      {{ENTRY_DIR}}      routes, CLI commands, event handlers (thin: parse, delegate, map result)
FEATURES   {{FEATURES_DIR}}   vertical slices: modules/<feature>/
DOMAIN     {{DOMAIN_DIR}}     controllers -> models -> services
SHARED     {{SHARED_DIR}}     contracts, schemas, pure rules, design system (leaf: imports nothing above)
```

- Dependencies point down only. Entry never touches persistence.
- Single allowed exception: `{{GLOBAL_PROVIDERS_FILE}}` composes providers from every layer.
- Enforced by: {{BOUNDARY_ENFORCEMENT}} (e.g. lint `no-restricted-imports`, workspace lint `unsafe_code = "forbid"`, import-linter, depguard).

## Data edge

- Schema is the single source of truth; types are inferred from it ({{SCHEMA_TOOL}}).
- Controller: validate input, call the model through its interface, return the envelope.
- Envelope: `{ message, payload } | { error }`. In languages with multi-return or Result types the envelope is `(T, error)` / `Result<T, E>`. Each controller has an `<x>.errors` catalog with user-facing messages.
- Entry maps error codes to transport status in `<x>.constants`.

## Unit anatomy

Every unit is a folder accessed only through its public surface: a barrel (`index`) where the language has one, otherwise the package or module's exported API.

| File | Role | Required |
|---|---|---|
| `X` | view or main implementation, no behavior | yes |
| `X.hook` / `X.logic` | state, derived data, handlers | when it has behavior |
| `X.types` | props and contracts | when it has types |
| `X.constants` | static values, variant maps | optional |
| `X.utils` | pure helpers used only here | optional |
| `X.skeleton` | (UI only) loading placeholder shaped like the final layout | UI units with async data |
| `X.test` | tests next to the unit | when it has logic |
| `subcomponents/` | children owned only by X (never exported) | optional |
| `index` | barrel: the only import path (if the language has barrels) | yes, where applicable |

Promote a subcomponent to `shared` only when a second owner really needs it.

## Composition levels (UI only)

atoms (props only) -> molecules (may have a hook) -> organisms (screen regions) -> pages (providers, state, called by entry).
Shared levels live in `{{SHARED_DIR}}/components/<level>`; feature levels in `modules/<feature>/components/<level>`.

## Routes and permissions (if HTTP API, RPC or multi-role CLI)

Every new route or command enters this table in the same commit.

| Route / command | Min role | Notes |
|---|---|---|
| `{{ROUTE}}` | {{ROLE}} | {{NOTE}} |

## Modules index (optional: plugin or workspace projects)

One row per module, package or crate. Details live in each module's `SUMMARY.md`.

| Module | Role | Status |
|---|---|---|
| `{{MODULE}}` | {{ROLE_OF_MODULE}} | {{STATUS}} |

New module: create it, register it, add its `SUMMARY.md` and one line here.

## Definition of Done

- [ ] Folder per unit, public-surface import, view without behavior
- [ ] Controller validates with the shared schema and returns the envelope
- [ ] Entry is thin; dependency rule respected
- [ ] Tests for every behavior, including the denied permission path
- [ ] (UI only) Skeleton matches the final layout
- [ ] Docs, concept doc and decisions updated in the same change
- [ ] `{{LINT_CMD}}`, `{{TYPECHECK_CMD}}`, `{{TEST_CMD}}` green (+ `{{E2E_CMD}}` if a user flow changed)

## Anti-patterns

- Loose technical folders (`utils/`, `helpers/`) at the root
- View or route touching the database
- Business rule at the edge or duplicated in a client
- Types written separately from validation
- Permission checked only in the UI
- Global singleton store for per-instance state

## Budgets (if budgets)

Targets sit next to measured values; re-measure at every stage that could move them.

| Goal | Target | Measured (stage) |
|---|---|---|
| {{BUDGET_GOAL}} | {{BUDGET_TARGET}} | {{BUDGET_MEASURED}} |

## Technology slots

| Slot | Choice |
|---|---|
| Language / runtime | {{LANGUAGE}} |
| UI | {{UI_FRAMEWORK}} |
| Persistence | {{DATABASE}} + {{ORM}} |
| Validation / contracts | {{SCHEMA_TOOL}} |
| State | {{STATE_TOOL}} |
| Tests | {{TEST_TOOL}} / {{E2E_TOOL}} |
