# 03. Architecture

An architecture that does not depend on any stack: layers, units, contracts and naming that work the same in a CMS, a desktop app, a public portal or a mobile client. Technologies are slots filled per project.

## Contents

- [How to read this chapter](#how-to-read-this-chapter)
- [Glossary of roles](#glossary-of-roles)
- [The 12 invariants](#the-12-invariants)
- [Layers and the dependency rule](#layers-and-the-dependency-rule)
- [The unit: one folder, a suffix grammar](#the-unit-one-folder-a-suffix-grammar)
- [View and logic](#view-and-logic)
- [Subcomponents](#subcomponents)
- [Barrels](#barrels)
- [Atomic levels](#atomic-levels)
- [Feature anatomy](#feature-anatomy)
- [Per-instance store](#per-instance-store)
- [The data edge: model, controller, service](#the-data-edge-model-controller-service)
- [Envelope and error catalog](#envelope-and-error-catalog)
- [Contracts first](#contracts-first)
- [Module registry](#module-registry)
- [Thin entries and execution contexts](#thin-entries-and-execution-contexts)
- [shared vs tools](#shared-vs-tools)
- [Naming](#naming)
- [Enforcement](#enforcement)
- [Recipes](#recipes)
- [Definition of Done](#definition-of-done)
- [Anti-patterns](#anti-patterns)
- [Technology slot table](#technology-slot-table)
- [Adapting to other shapes](#adapting-to-other-shapes)

## How to read this chapter

- **Architecture is not technology.** Read the principle first; examples are illustrative.
- Every technology name appears only in examples and in the [slot table](#technology-slot-table). Mentally delete them and the chapter still holds.
- A project's own `docs/ARCH.md` is an adaptation of this chapter: real folder names, real enforcement, real slots. Start from [templates/docs/ARCH.md](../templates/docs/ARCH.md).

Origin: vee (`docs/ARCH.md`, "Software Architecture: a stack-agnostic guide", MVC + Atomic Design). It was then adapted by magista-rpg and a public-transparency portal, and both cite it as their parent. The goal stated there: "An agent should be able to build a whole project following only this guide, choosing tools freely."

## Glossary of roles

| Role | What it is | Example (TS/React) | Example (other UI stacks) | CLI / backend (Go, Rust, Python) |
|---|---|---|---|---|
| View | Pure presentation of data it receives | `Button.tsx` | Flutter `Widget.build`, iced `view()` | Output formatter (`text`, `--json`) |
| Logic unit | State, derived data and handlers for one view | `useButton()` in `Button.hook.ts` | Riverpod provider, ViewModel | Command handler |
| Type contract | The unit's input and output types | `Button.types.ts` | Dart class, Rust struct | Go struct, Rust struct, Pydantic model |
| Barrel | The single public entry of a unit | `index.ts` | `mod.rs`, Dart library export | The package's exported API (Go exported identifiers, Rust `pub use` in `lib.rs`, Python `__init__.py`) |
| Model | Persistence access that returns DTOs | `userModel.findById()` | Repository, DAO | Repository / store package |
| Controller | Validates input, calls models through interfaces, returns an envelope | `userController.update()` | Use case handler | Function returning `(T, error)` or `Result<T, E>` |
| Envelope | Normalized result of a controller | `{ message, payload } \| { error }` | Sealed `Result` class | `(T, error)` in Go, `Result<T, E>` in Rust |
| Service | Infrastructure (db, storage, mail) or a feature use case | `storageService.put()` | Adapter | Client package (S3, HTTP, filesystem) |
| Feature module | A vertical slice: UI, state and services for one feature | `modules/library/` | `lib/features/library/` | `internal/<feature>/`, a crate per feature |
| Context provider | Supplies scoped state or dependencies to a subtree | `LibraryProvider` | `ProviderScope`, DI container | Constructor injection (`New(deps)`) |
| Registry | A list of descriptors the shell iterates over | `MODULES: ModuleDescriptor[]` | Plugin table | Command table (`cobra` commands, `clap` subcommands) |
| Composition levels (Atomic) | atoms, molecules, organisms, pages | `shared/components/atoms/` | Widget folders | Not applicable without a UI |

## The 12 invariants

| # | Invariant | In one line |
|---|---|---|
| 1 | Readable without comments | Names and structure explain the code; comments only as doc comments on public API. |
| 2 | One responsibility per file | A file has one role, and its suffix says which. |
| 3 | Presentation never holds behavior | Views render; logic units decide. |
| 4 | Co-location | Everything about a unit lives in its folder: types, tests, styles, constants. |
| 5 | Reuse locality | Code lives at the narrowest scope that uses it. Promote only on real reuse. |
| 6 | Composition in levels | Small parts compose into larger ones (atoms, molecules, organisms, pages). |
| 7 | Slice by feature | Top-level folders are features, not technical kinds. |
| 8 | One-way dependencies | Layers depend downward only. Single documented exception: the global providers root. |
| 9 | MVC in the data layer | Model (persistence), Controller (rules + validation), View (callers). |
| 10 | Normalized edges | Every boundary has a schema, an envelope and an error catalog. |
| 11 | Depend on interfaces | Controllers use model interfaces. Multiple implementations plus a selector are optional. |
| 12 | Thin edges, fat core | Entries parse and delegate; the core holds rules. |

## Layers and the dependency rule

```
ENTRY         routes, pages, CLI commands, socket handlers, main()
  |
FEATURES      modules/<feature>/   vertical slices (UI, state, feature services)
  |
DOMAIN        core/controllers, core/models, core/services
  |
INFRA         db clients, storage, external APIs (behind services)

SHARED        shared/   types, schemas, pure rules, design-system components   (leaf: imports nothing above)
DESIGN SYSTEM tokens, atoms                                                    (leaf)
```

**Dependency rule:** an arrow only points down. `shared` is a leaf and imports nothing from the project. ENTRY never touches INFRA directly ("routes and handlers never touch the database").

**Why:** one-way dependencies make each layer testable in isolation and stop cycles before they start. An agent can tell where code belongs from what it imports.

Example (web app, a public-transparency portal):

```
app/ (ENTRY, thin)  ->  modules/<feature>/  ->  core/  ->  shared/ (leaf)
cli/<cmd>/ (second ENTRY)
```

Example (API, magista-rpg):

```
routes | cli | realtime (ENTRY) -> core/controllers -> core/models -> core/services
```

## The unit: one folder, a suffix grammar

Every unit is a folder, accessed only through its barrel. "Each role has a suffix; each suffix has a role."

| Suffix | Role | Required |
|---|---|---|
| `X` (no suffix) | View / main implementation | Yes |
| `index` | Barrel: public exports only | Yes |
| `.types` | Props, inputs, outputs, domain interfaces | When there are types |
| `.hook` / `.logic` | Logic unit returning `{ derived, flags, handlers }` | When the view has behavior |
| `.constants` | Static values, variant maps | When there are constants |
| `.utils` | Pure helpers private to the unit | When needed |
| `.styles` | Styles, if not utility classes | Stack dependent |
| `.config` / `.fields` | Declarative configuration | When needed |
| `.client` / `.server` | Split by execution context | When the runtime needs it |
| `.skeleton` / `.loading` / `.error` | Loading and error states shaped like the final layout | For async views |
| `.context` | Scoped provider for the unit's subtree | When state is shared below |
| `.errors` | Error catalog (controllers) | For controllers |
| `.schemas` | Validation schemas (models, controllers) | At data edges |
| `.test` | Tests | Yes for logic, models, controllers |
| `subcomponents/` | Children owned only by this unit | When needed |

```
Button/
  Button.tsx          view (markup only)
  Button.hook.ts      useButton(): derived data, flags, handlers
  Button.types.ts     ButtonProps, ButtonVariant
  Button.constants.ts BUTTON_VARIANTS: Record<ButtonVariant, string>
  Button.test.ts
  index.ts            export * from "./Button"; export type * from "./Button.types"
```

**A unit starts as a folder**, even with one file. Growing it then never breaks imports.

Origin: vee (§3.1 suffix grammar), blocari-cms (`X.ts / X.types.ts / X.errors.ts / X.schemas.ts / X.utils.ts / X.constants.ts / X.test.ts / index.ts`), a public-transparency portal (adds `X.skeleton.tsx`).

## View and logic

"The guiding rule": the logic unit returns an object; the view destructures it and renders.

```ts
// Titlebar.hook.ts
export function useTitlebar() {
  const { isMaximized, toggle, close } = useWindow();
  return { isMaximized, onToggle: toggle, onClose: close };
}

// Titlebar.tsx
export function Titlebar() {
  const { isMaximized, onToggle, onClose } = useTitlebar();
  return (/* markup only */);
}
```

**Why:** the view becomes trivial to read and restyle; the logic becomes testable without rendering. An agent asked to "change the look" touches only the view; asked to "change the behavior", only the hook.

Equivalent in other stacks: Flutter widget plus a Riverpod notifier; iced `view(&State)` plus `update(Msg)`; SwiftUI view plus an `@Observable` model.

## Subcomponents

Decision tree for a new child component:

```
Generic and used in more than one place?    -> shared/components/<level>/  (atom, molecule, organism)
Used only by X, or its logic belongs to X?  -> X/subcomponents/New/
```

- Subcomponents are **never exported** from the parent's barrel.
- To reuse one elsewhere, **promote** it to the right level. Do not import across units through `subcomponents/`.
- Nesting is allowed: `Titlebar/subcomponents/WindowControls/subcomponents/WindowControlButton/`.

## Barrels

- The barrel is the only import path into a unit: `import { Button } from "@/shared/components/atoms/Button"`.
- It exports only the public surface: `export * from "./X"; export type * from "./X.types"`.
- A barrel can also own cross-cutting wrappers: lazy loading, an error boundary, a loading fallback.
- Use a root alias (`@/`) so paths don't change when files move.

## Atomic levels

| Level | Holds | Typical files | Example |
|---|---|---|---|
| Atom | Dumb element, props only | view + types + index (+ constants for variants) | Button, Badge, Icon |
| Molecule | Small composition with some behavior | adds a hook | SearchField, TabBar |
| Organism | A region of the screen | hook, context, subcomponents | Sidebar, Titlebar, ResultsTable |
| Page | A screen: providers, state wiring, layout of organisms | hook, context | LibraryPage |

Shared levels live in `shared/components/<level>/`; feature-only levels in `modules/<feature>/components/<level>/`. Specialized collections (form fields, menus, panels) follow the same anatomy. If there is a design file, mirror the levels there.

## Feature anatomy

```
modules/<feature>/
  components/           atoms/ molecules/ organisms/ pages/  (feature-only)
  providers/            scoped providers for the feature
  services/             feature use cases (call core controllers)
  store/                per-instance store (see below)
  <feature>.config.ts   module descriptor for the registry
  <feature>.constants.ts
  <feature>.types.ts
```

- Entry files only import the feature's page: `export default function Page() { return <LibraryPage />; }`.
- Features do not import each other. Shared needs move down to `core/` or `shared/`.

## Per-instance store

When a feature needs client state, use a store **instantiated per provider**, not a global singleton.

| File | Holds |
|---|---|
| `x.types.ts` | `XState` and `XActions` as separate types |
| `x.slice.ts` | `createXSlice(initial)` returning state + actions; `defaultXState` |
| `x.context.tsx` | Provider that creates the store, seeded from above (props or server data) |
| `index.ts` | `useX(selector)` that **throws** when used outside its provider |

**Why:** global singletons leak state between instances and tests. A store seeded from above makes server data the source of truth. Narrow selectors avoid re-renders.

## The data edge: model, controller, service

| Part | Does | Never does |
|---|---|---|
| Schema | Single source of truth; types are inferred from it | Duplicated by hand-written types |
| Model | Talks to persistence; returns DTOs (row to DTO mapping in `.utils`) | Validate business rules; leak raw rows |
| Controller | Validates input with the schema, checks permission, calls models through interfaces, returns the envelope, translates exceptions to catalog errors | Touch the DB driver directly; return raw strings |
| Service | Infrastructure (db, storage, mail, queue) or a feature use case | Hold UI state |

Controllers are factories for testability: `createUserController({ userModel, mailer })`. Tests pass fakes; production passes real implementations.

Model anatomy (example): `user.table.ts`, `user.schemas.ts`, `user.types.ts` (with `IUserModel`), `user.utils.ts` (row to DTO), `user.test.ts`.

## Envelope and error catalog

```ts
type ControllerResult<T, E extends string> =
  | { message: string; payload: T }
  | { error: E };

// user.errors.ts
export const userErrors = {
  NOT_FOUND: "User not found.",
  EMAIL_TAKEN: "This email is already registered.",
  FORBIDDEN: "You do not have permission to do this.",
} as const;
```

- Messages are user-facing, in the UI language.
- Entries map error keys to transport status codes in one place (e.g. `user.constants.ts`: `NOT_FOUND -> 404`).
- Clients show `userErrors[key]` and never invent text.

**Why:** a uniform result shape means every caller handles success and failure the same way, and every user-visible error is reviewed text, not a stack trace.

## Contracts first

Pick one strategy per boundary and record it as a decision.

| Strategy | When | Mechanics | Drift check |
|---|---|---|---|
| Shared schema package | Same language on both sides | `packages/shared` exports schemas; both sides infer types | Typecheck |
| OpenAPI + generated clients | Clients in other languages (mobile, other services) | Server exports spec; generators produce clients; clients are committed and never edited | CI: export spec, `git diff --exit-code` |
| Typed event map | Realtime (sockets, pub/sub) | `contracts/socket.events.ts`: "every new event is born there" | Typecheck |
| Protocol definition | Service to service | `.proto` / schema registry | Codegen in CI |

Pure domain rules (state machines, calculators) also live in the shared package so they run identically on client and server.

## Module registry

When the shell renders a variable set of features (tabs, islands, plugins), each feature exports a descriptor and the shell iterates a registry.

```ts
interface ModuleDescriptor {
  id: string;
  label: string;
  icon: IconName;
  nav: NavEntry[];
  Page: ComponentType;
}
export const MODULES: ModuleDescriptor[] = [libraryModule, journalModule];
```

Adding a module is then a recipe: create the folder, export the descriptor, add one line to the registry, write its summary, add one line to the module index. Origin: vee (`ModuleDescriptor`), frog-devland (`MODULES.md` recipe: "new module: crate, registered id, view/subscription branch, a SUMMARY.md and one line here").

## Thin entries and execution contexts

- **Thin entries:** a route or command parses input, calls a controller, maps the envelope to a response. Example: `page.tsx` only renders a module page; `route.ts` only delegates.
- **Execution-context split:** when code runs in different contexts (server/client, main thread/worker, UI thread/background), split by suffix (`.server`, `.client`) or by folder, and never import runtime code from the wrong side.
- **No I/O on the UI thread.** Background work runs on named threads or tasks that exist only while needed.

## shared vs tools

| Folder | Holds | Docs |
|---|---|---|
| `shared/` | Types, schemas, pure rules, design-system components used by the app | Names explain themselves |
| `tools/` | Generic helpers with no project knowledge (date math, retry, formatting) | The only place where doc comments are expected on every export |

No global `utils/` or `helpers/` folders. A helper lives in its unit's `.utils` until a second unit needs it.

## Naming

| Thing | Convention | Example |
|---|---|---|
| Component folder and file | PascalCase | `ResultsTable/ResultsTable.tsx` |
| Hooks, services, models, controllers | camelCase | `useResults`, `userModel` |
| Domain interfaces | `I` prefix | `IUserModel` |
| Props | `XProps`, `XLogicProps`, `XCommonProps` | `ButtonProps` |
| Type parameters | `T` prefix | `TPayload` |
| Constants | UPPER_SNAKE | `BUTTON_VARIANTS` |
| Error catalogs | `xErrors` | `userErrors` |
| Store factories | `createXSlice`, `defaultXState` | `createLibrarySlice` |
| Exports | Named only, never default (except where a framework requires it) | |
| Identifiers | English, regardless of UI language | |

The formatter and linter are versioned in the repo, so style is "mechanically guaranteed", not reviewed.

## Enforcement

Write the dependency rule into the tools.

**Linter (example: ESLint flat config):**

```js
{
  files: ["src/core/**"],
  rules: { "no-restricted-imports": ["error", { patterns: [
    { group: ["@/modules/*", "@/app/*"], message: "core does not import layers above." },
  ]}]},
},
{
  files: ["src/shared/**"],
  rules: { "no-restricted-imports": ["error", { patterns: [
    { group: ["@/modules/*", "@/app/*", "@/core/*"], message: "shared is a leaf." },
  ]}]},
},
```

**Grep check (any stack, in CI):**

```bash
! grep -rnE "from ['\"]@/(modules|app)/" src/core src/shared
```

**Compiler (example: Rust workspace):**

```toml
# Cargo.toml (workspace)
[workspace.lints.rust]
unsafe_code = "forbid"
```

```rust
// crates/{{PROJECT}}-win/src/lib.rs, the only crate that opts out
#![deny(unsafe_op_in_unsafe_fn, clippy::undocumented_unsafe_blocks)]
```

Other levers: Go `internal/` packages, Python `import-linter` contracts, Dart `analysis_options` with `depend_on_referenced_packages`, ArchUnit-style tests in Java/Kotlin.

## Recipes

**Create a UI unit**
1. Decide the level with the [subcomponents tree](#subcomponents).
2. Create the folder with the view and `index`.
3. Add `.types`; add `.hook` if there is behavior; add `.skeleton` if it loads data.
4. Export from the barrel. Add a test for the hook.

**Add a data entity**
1. Schema in the shared package (or `.schemas` in the model).
2. Model with interface `IXModel` and row to DTO mapping.
3. Controller factory with the envelope and `xErrors` catalog.
4. Thin entry (route, command, tool) that declares its minimum role.
5. Tests: controller happy path, validation error, allowed role, role below denied.
6. Docs: API table row, concept doc, decision if a rule was chosen.

**Create a feature**
1. `modules/<feature>/` with the [anatomy](#feature-anatomy).
2. Descriptor in `<feature>.config` and one line in the registry.
3. Entry file renders the feature page.
4. Concept doc with `paths:` frontmatter, plus a symlink in `.claude/rules/` ([04](04-context-engineering.md#path-scoped-concept-docs)).

**Swap a technology**
1. Change one row in the slot table and record a decision ("Supersedes #N").
2. Replace the implementation behind the interface (model, service, adapter).
3. Callers do not change. If they must, the abstraction leaked: fix that first.

## Definition of Done

- [ ] Each unit is a folder accessed through its barrel.
- [ ] Views are stateless; logic is in `.hook` / `.logic`.
- [ ] Types and constants are in their own files.
- [ ] Imports use the alias and barrels; no deep imports.
- [ ] Controllers validate with the schema and return the envelope.
- [ ] Entries are thin.
- [ ] The dependency rule holds (linter green).
- [ ] Async views have a skeleton shaped like the final layout.
- [ ] Every new route or tool declares its minimum role and has a denied-path test.
- [ ] Lint, typecheck and tests green (plus e2e if a user flow changed).
- [ ] Docs touched by the change are updated in the same commit.

The full gate is in [checklists/definition-of-done.md](../checklists/definition-of-done.md).

## Anti-patterns

| ❌ Anti-pattern | ✅ Fix |
|---|---|
| Global `utils/` or `helpers/` folder | Unit-local `.utils`; promote to `tools/` on real reuse |
| View or route accessing the database | Route calls a controller; controller calls a model |
| Business rule in the client or at the edge | Rule in a controller or a shared pure function |
| Types written separately from validation | Infer types from the schema |
| Permission checked only in the UI | Check in the controller; UI hides as a courtesy |
| Global singleton store | Per-instance store seeded by a provider |
| Default exports everywhere | Named exports |
| Deep imports into another unit's files | Import from the barrel |
| Subcomponent imported from outside its parent | Promote it to a shared level |
| Same logic duplicated in web and api | Move it to the shared package |
| Feature-flagging old scope off | Delete it and record the decision |
| Comments explaining what code does | Rename until the code says it; doc comments only on public API |

## Technology slot table

This is the only place a project names its technologies. Fill one row per slot in the project's ARCH.md.

| Slot | Example values |
|---|---|
| Language / runtime | TypeScript on Node 24, Dart, Rust 2024, Go, Python |
| UI framework | Next.js, React SPA (Vite), Flutter, iced, Tauri + web |
| Styling / design tokens | Tailwind with CSS variables, Styled Components, Fluent tokens in code |
| Client state | Zustand slices + context, Riverpod, TanStack Query |
| Validation / contracts | Zod, OpenAPI + orval / openapi-generator, serde |
| API framework | NestJS, Express, Server Actions, Axum |
| Persistence | Postgres via Prisma or Drizzle, SQLite, MongoDB via Mongoose |
| Storage | S3-compatible (SeaweedFS, RustFS), local disk |
| Realtime | Socket.IO, WebSocket, SSE |
| Tests | Vitest, Jest, Playwright + axe, flutter_test, cargo test |
| Lint / format | ESLint or oxlint, Prettier, clippy + rustfmt, dart format |
| Packaging / deploy | Docker multi-stage + Compose + Caddy, Cloud Run, app stores, GitHub Releases |

## Adapting to other shapes

### Backend-only API

- ENTRY is `routes/` (HTTP), `tools/` (MCP), `cli/`, `jobs/`. All thin.
- No Atomic levels. Units still use the suffix grammar: `user.controller.ts`, `user.service.ts`, `user.dto.ts`, `user.spec.ts`.
- One global fail-closed auth guard: every route declares `@Public()` or `@MinRole(...)`. Origin: a gym-management monorepo.
- REST and MCP (or GraphQL) are thin layers over the **same** services, with a parity test.
- `docs/API.md`: `| Method | Path | Min role | Purpose |`, with "keep this table in sync".

### CLI

- ENTRY is `cmd/<command>/` (parse flags, call a controller, print).
- Controllers return the envelope; the entry maps errors to exit codes and messages from the catalog.
- Output formatting is the "view": keep it separate from logic so `--json` is trivial.
- Agent-aware: detect a missing TTY and take a non-interactive path instead of prompting.

### Rust workspace (desktop or native)

```
crates/
  {{PROJECT}}-app/      entry: main, window, wiring
  {{PROJECT}}-core/     domain: state, messages, rules
  {{PROJECT}}-ui/       design tokens, widgets (SUMMARY.md lists tokens)
  {{PROJECT}}-win/      ALL unsafe / FFI, every block with // SAFETY:
  modules/<x>/          one crate per feature module
```

- Each crate has a `SUMMARY.md` (40 lines or fewer): public API, state, messages, invariants, `unsafe`.
- `unsafe_code = "forbid"` workspace-wide; only the FFI crate opts out.
- Vendored patches get a `PATCH.md` with a grep marker and a change table.
- Origin: frog-devland.

### Mobile (feature-first)

```
lib/
  features/<feature>/   presentation/ (widgets) application/ (providers) data/ (repositories)
  data/                 generated API client (never edited), shared repositories
  widgets/              shared atoms and molecules
  core/                 theme tokens, routing, env
```

- The generated client is the contract; business rules stay on the server.
- Accessibility checks in widget tests (tap target guideline, text scale 2.0).
- Origin: a gym-management monorepo (Flutter app).

### Monorepo with a shared contracts package

```
apps/web     apps/api     apps/mobile
packages/shared   (schemas, pure rules, typed events)     <- leaf, imported by all apps
e2e/              (one spec per user flow)
```

- Root scripts delegate to workspaces (`--workspaces --if-present`).
- Each app has a nested `CLAUDE.md` (3-6 bullets) starting with "Project-wide rules are in the root file".
- Origin: magista-rpg (npm workspaces), a gym-management monorepo (folders without workspaces, a single `dev.sh` entry point).

## Related

- [02. Bootstrap playbook](02-bootstrap-playbook.md#phase-3-adapt-the-architecture)
- [04. Context engineering](04-context-engineering.md)
- [10. Quality and testing](10-quality-and-testing.md)
- [12. Design system](12-design-system.md)
- [templates/docs/ARCH.md](../templates/docs/ARCH.md)
- [templates/docs/RULES.md](../templates/docs/RULES.md)
- [templates/docs/module-SUMMARY.md](../templates/docs/module-SUMMARY.md)
- [checklists/new-module.md](../checklists/new-module.md)
