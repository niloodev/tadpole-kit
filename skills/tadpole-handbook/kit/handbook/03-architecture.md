# 03. Architecture

An architecture that does not depend on any stack: layers, units, contracts and naming that carry from a server web app to a single-page app, a command-line tool, a library or a small script. Technologies are slots filled per project. Examples are web and TypeScript unless labeled; each other shape has its own part in [Adapting to other shapes](#adapting-to-other-shapes).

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
- [The data edge: entry, service, model](#the-data-edge-entry-service-model)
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
- The sections from [the unit](#the-unit-one-folder-a-suffix-grammar) to [per-instance store](#per-instance-store) describe a project with a UI, in TypeScript and React terms. Without a UI, skip them and read the matching part of [Adapting to other shapes](#adapting-to-other-shapes).
- A condition such as "with roles", "with a UI" or "with a database" means the rule applies only to a project that has it. A project with one user has no roles.
- A project's own `docs/ARCH.md` is an adaptation of this chapter: real folder names, real enforcement, real slots. Start from [templates/docs/ARCH.md](../templates/docs/ARCH.md).

Origin: vee (`docs/ARCH.md`, "Software Architecture: a stack-agnostic guide", MVC + Atomic Design). It was then adapted by magista-rpg and a public-transparency portal, and both cite it as their parent. The goal stated there: "An agent should be able to build a whole project following only this guide, choosing tools freely." That guide named the rules layer a controller; this handbook names it a **service**, and an entry (which some frameworks call a controller) stays thin.

## Glossary of roles

| Role | What it is | Example (TS/React) | Example (other UI stacks) | CLI / backend (Go, Rust, Python) |
|---|---|---|---|---|
| View | Pure presentation of data it receives | `Button.tsx` | Flutter `Widget.build`, iced `view()` | Output formatter (`text`, `--json`) |
| Logic unit | State, derived data and handlers for one view | `useButton()` in `Button.hook.ts` | Riverpod provider, ViewModel | The function a command calls |
| Type contract | The unit's input and output types | `Button.types.ts` | Dart class, Rust struct | Go struct, Rust struct, Pydantic model |
| Barrel | The single public entry of a unit | `index.ts` | `mod.rs`, Dart library export | The package's exported API (Go exported identifiers, Rust `pub use` in `lib.rs`, Python `__init__.py`) |
| Entry | Route, command, handler or event. Thin: parses input, delegates to a service, maps the result | `route.ts`, `page.tsx` | Screen route, message handler | `main` or one function per command (`cmd/<command>/` with several), HTTP handler |
| Service | Business rules and use cases: validates input, checks permission (with roles or ownership), calls models through interfaces, returns a uniform result | `userService.update()` | Use case handler | Function returning `(T, error)` or `Result<T, E>` |
| Model | Persistence and other infrastructure adapters (db, storage, mail, external APIs) behind an interface; returns DTOs | `userModel.findById()`, `storageModel.put()` | Repository, DAO, adapter | Repository, store or client package (S3, HTTP, filesystem) |
| Envelope | Normalized result of a service, where a transport or a caller needs one | `{ message, payload } \| { error }` | Sealed `Result` class | `(T, error)` in Go, `Result<T, E>` in Rust |
| Feature module | A vertical slice: UI, state and services for one feature | `modules/library/` | `lib/features/library/` | `internal/<feature>/`, a crate per feature |
| Context provider | Supplies scoped state or dependencies to a subtree | `LibraryProvider` | `ProviderScope`, DI container | Constructor injection (`New(deps)`) |
| Registry | A list of descriptors the shell iterates over | `MODULES: ModuleDescriptor[]` | Plugin table | Command table (`cobra` commands, `clap` subcommands) |
| Composition levels (Atomic) | atoms, molecules, organisms, pages | `shared/components/atoms/` | Widget folders | Not applicable without a UI |

## The 12 invariants

| # | Invariant | In one line |
|---|---|---|
| 1 | Readable without comments | Names and structure explain the code. Comment rules: [13](13-writing-and-presentation.md#3-code-comments). |
| 2 | One responsibility per file | A file has one role, and its suffix says which. |
| 3 | Presentation never holds behavior | Views render; logic units decide. |
| 4 | Co-location | Everything about a unit lives with it: types, styles, constants, and tests where the stack's convention puts them. |
| 5 | Reuse locality | Code lives at the narrowest scope that uses it. Promote only on real reuse. |
| 6 | Composition in levels | Small parts compose into larger ones (atoms, molecules, organisms, pages). |
| 7 | Slice by feature | Top-level folders are features, not technical kinds. |
| 8 | One-way dependencies | Layers depend downward only. Single documented exception: the global providers root. |
| 9 | Three roles at the data edge | Entry (thin), service (business rules and validation), model (persistence and infrastructure). |
| 10 | Normalized edges | Every boundary has a schema, a uniform result and an error catalog. |
| 11 | Depend on interfaces | Services use model interfaces. Multiple implementations plus a selector are optional. |
| 12 | Thin edges, fat core | Entries parse and delegate; services hold the rules. |

## Layers and the dependency rule

```
ENTRY         routes, pages, CLI commands, socket handlers, main()   (thin: parse, delegate, map the result)
  |
FEATURES      modules/<feature>/   vertical slices (UI, state, feature use cases)
  |
DOMAIN        core/services (business rules)  ->  core/models (persistence, infrastructure adapters)
  |
INFRA         db clients, storage, external APIs (behind models)

SHARED        shared/   types, schemas, pure rules, design-system components   (leaf: imports nothing above)
DESIGN SYSTEM tokens, atoms                                                    (leaf)
```

**Dependency rule:** an arrow only points down. `shared` is a leaf and imports nothing from the project. ENTRY never touches a model or INFRA directly ("routes and handlers never touch the database"): it calls a service.

**Why:** one-way dependencies make each layer testable in isolation and stop cycles before they start. An agent can tell where code belongs from what it imports.

Example (web app, a public-transparency portal):

```
app/ (ENTRY, thin)  ->  modules/<feature>/  ->  core/  ->  shared/ (leaf)
cli/<cmd>/ (second ENTRY)
```

Example (API, adapted from magista-rpg):

```
routes | cli | realtime (ENTRY) -> core/services -> core/models
```

## The unit: one folder, a suffix grammar

Every unit is a folder, accessed only through its barrel. "Each role has a suffix; each suffix has a role." This is the web and TypeScript form. In a stack where a file is already a module (Rust, Go, Python), a file is a valid unit and the role is the file or module name: see [Adapting to other shapes](#adapting-to-other-shapes).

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
| `.errors` | Error catalog (services) | For services |
| `.schemas` | Validation schemas (models, services) | At data edges |
| `.test` | Tests | Yes for logic, models, services |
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

**A UI unit starts as a folder**, even with one file. Growing it then never breaks imports.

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
  services/             feature use cases (call core services)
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

## The data edge: entry, service, model

| Part | Does | Never does |
|---|---|---|
| Schema | Single source of truth; types are inferred from it | Duplicated by hand-written types |
| Entry | Parses input, calls one service, maps the envelope to a response or an exit code | Hold a business rule; touch a model |
| Service | Validates input with the schema, checks permission (with roles or ownership), applies the business rules, calls models through interfaces, returns a uniform result, translates exceptions to catalog errors | Touch the DB driver directly; return raw strings |
| Model | Persistence and other infrastructure (db, storage, mail, queue) behind an interface; returns DTOs (row to DTO mapping in `.utils`) | Hold business rules; leak raw rows |

**Business rules live in the service layer.** Services are factories for testability: `createUserService({ userModel, mailModel })`. Tests pass fakes; production passes real implementations.

In a project with roles: a declared minimum role may be enforced by a guard at the entry; ownership and permission that depends on state are checked in the service. A project with one user declares no roles.

Model anatomy (example): `user.table.ts`, `user.schemas.ts`, `user.types.ts` (with `IUserModel`), `user.utils.ts` (row to DTO), `user.test.ts`.

## Envelope and error catalog

| Project | Result shape |
|---|---|
| A transport, or a caller that needs one uniform result (HTTP, RPC, sockets, a UI calling services) | The envelope below, or the language's own (`Result<T, E>`, `(T, error)`) |
| Command-line tool | No envelope type is required: the service returns the language's result, and the entry maps it to an exit code, the data on stdout and the catalog message on stderr |
| Library | The language's own error type, part of the public API |

```ts
type ServiceResult<T, E extends string> =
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
- Entries map error keys to transport status codes, or to exit codes, in one place (e.g. `user.constants.ts`: `NOT_FOUND -> 404`).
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

- **Thin entries:** a route or command parses input, calls a service, maps the envelope to a response. Example: `page.tsx` only renders a module page; `route.ts` only delegates.
- **Execution-context split:** when code runs in different contexts (server/client, main thread/worker, UI thread/background), split by suffix (`.server`, `.client`) or by folder, and never import runtime code from the wrong side.
- **No I/O on the UI thread.** Background work runs on named threads or tasks that exist only while needed.

## shared vs tools

| Folder | Holds | Docs |
|---|---|---|
| `shared/` | Types, schemas, pure rules, design-system components used by the app | Names explain themselves |
| `tools/` | Generic helpers with no project knowledge (date math, retry, formatting) | The only place where doc comments are expected on every export |

No global `utils/` or `helpers/` folders. A helper lives in its unit's `.utils` until a second unit needs it.

## Naming

The rule is generic; the form is the stack's own. Where the stack's formatter and linter already fix a casing (Rust, Go, Python), theirs wins.

| Thing | Rule (any stack) | Web / TypeScript form | Example |
|---|---|---|---|
| Unit folder and file | The stack's casing, the same everywhere | PascalCase for components | `ResultsTable/ResultsTable.tsx`, `results_table.rs` |
| Functions, services, models | The stack's casing; the name says the role | camelCase | `useResults`, `userService`, `userModel` |
| Interfaces to infrastructure | One recognizable convention | `I` prefix | `IUserModel`; a Rust trait `UserStore` |
| Input types of a unit | Named after the unit | `XProps`, `XLogicProps`, `XCommonProps` | `ButtonProps` |
| Type parameters | The stack's convention | `T` prefix | `TPayload` |
| Constants | The stack's constant casing | UPPER_SNAKE | `BUTTON_VARIANTS` |
| Error catalogs | One per service, named after it | `xErrors` | `userErrors`; a Rust `enum UserError` |
| Store factories (UI) | Named after the store | `createXSlice`, `defaultXState` | `createLibrarySlice` |
| Public surface | Explicit: only what the unit means to expose | Named exports in source code, never default. A config file whose tool requires a default export is fine | Rust `pub`, Go exported identifiers, Python `__all__` |
| Identifiers | English, regardless of UI language | Same | |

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

**Text search in CI.** The idea works in any stack: search the lower layer for an import of the upper one and fail on a match. Only the pattern changes. JavaScript example:

```bash
! grep -rnE "from ['\"]@/(modules|app)/" src/core src/shared
```

The same in Python would search `core/` for `^(from|import) app`; in Rust, a library crate that does not depend on the binary cannot import it at all.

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

Other levers: Go `internal/` packages, Python `import-linter` contracts, Dart `analysis_options` with `depend_on_referenced_packages`, ArchUnit-style tests in Java/Kotlin, a test that scans imports where nothing may be installed. Levers per shape: [Adapting to other shapes](#adapting-to-other-shapes).

**At bootstrap**, with no code yet: configure the enforcement where the stack allows it (a lint rule, a crate split, a compiler setting). Where it needs code to exist, record it in `docs/ARCH.md` as planned, with the tool that will do it. Never fake it with a placeholder file.

## Recipes

**Create a UI unit**
1. Decide the level with the [subcomponents tree](#subcomponents).
2. Create the folder with the view and `index`.
3. Add `.types`; add `.hook` if there is behavior; add `.skeleton` if it loads data.
4. Export from the barrel. Add a test for the hook.

**Add a data entity**
1. Schema in the shared package (or `.schemas` in the model).
2. Model with interface `IXModel` and row to DTO mapping.
3. Service factory with the business rules, the envelope and the `xErrors` catalog.
4. Thin entry (route, command, tool) that declares its minimum role (in a project with roles).
5. Tests: the [tests that must always exist](10-quality-and-testing.md#2-tests-that-must-always-exist) that apply.
6. Docs: API table row, decision if a rule was chosen; in a project that uses concept docs, the area's concept doc.

**Create a feature**
1. `modules/<feature>/` with the [anatomy](#feature-anatomy).
2. Descriptor in `<feature>.config` and one line in the registry.
3. Entry file renders the feature page.
4. In a project that uses concept docs (size L, or M with 4 or more feature areas): a concept doc with `paths:` frontmatter, a symlink in `.claude/rules/` and a line in the concept index ([04](04-context-engineering.md#path-scoped-concept-docs)).

**Swap a technology**
1. Change one row in the slot table and record a decision ("Supersedes #N").
2. Replace the implementation behind the interface (a model).
3. Callers do not change. If they must, the abstraction leaked: fix that first.

## Definition of Done

The left column holds for any stack and is what a project's `docs/ARCH.md` starts from. The right column is its web and TypeScript form: write your stack's own form, or leave the row out when it does not apply.

| Done when (any stack) | Web / TypeScript form |
|---|---|
| Each unit is reached only through its public surface | A folder per unit, imported through its barrel with the alias; no deep imports |
| Presentation holds no behavior (with a UI or an output format) | Views are stateless; logic is in `.hook` / `.logic` |
| Types and constants sit where the stack's convention puts them | Their own files: `.types`, `.constants` |
| Services hold the business rules and validate input | Validation with the shared schema; the service returns the envelope |
| Entries are thin | Same |
| The dependency rule holds, checked by a tool | Linter green |
| With a UI: async views have a loading state shaped like the final layout | A `.skeleton` per async view |
| In a project with roles: every new entry declares its minimum role | Same |
| The [tests that must always exist](10-quality-and-testing.md#2-tests-that-must-always-exist) that apply are written | Same |
| [The checks](09-development-workflow.md#the-checks) are green | Same |
| Docs touched by the change are updated in the same commit | Same |

The full checklist is [checklists/definition-of-done.md](../checklists/definition-of-done.md).

## Anti-patterns

| ❌ Anti-pattern | ✅ Fix |
|---|---|
| Global `utils/` or `helpers/` folder | Unit-local `.utils`; promote to `tools/` on real reuse |
| View or route accessing the database | Route calls a service; service calls a model |
| Business rule in the client or in an entry | Rule in a service or a shared pure function |
| Types written separately from validation | Infer types from the schema |
| With roles: permission checked only in the UI | Check in the service; UI hides as a courtesy |
| Global singleton store | Per-instance store seeded by a provider |
| Default exports in source code (TypeScript) | Named exports |
| Deep imports into another unit's files | Import from the barrel or the public API |
| Subcomponent imported from outside its parent | Promote it to a shared level |
| Same logic duplicated in web and api | Move it to the shared package |
| Feature-flagging old scope off | Delete it and record the decision |
| Comments explaining what code does | Rename until the code says it ([13](13-writing-and-presentation.md#3-code-comments)) |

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

The layers are roles, not folders. In a small project several roles share one file, and that is correct.

| Shape | The layers collapse to | Unit | Rules live in | Boundary enforcement (examples) |
|---|---|---|---|---|
| Server web app or API | All of them, as in [layers](#layers-and-the-dependency-rule) | A folder per unit | Services | Lint rule on imports per folder |
| Single-page app, no backend | ENTRY (routes, pages), FEATURES, services as plain modules, models as storage adapters (browser storage, a remote API) | A folder per UI unit; a file per service or adapter | Services and pure functions, never views or hooks | Lint rule: views and hooks do not import storage adapters |
| Command-line tool, one package or crate | ENTRY (`main`, argument parsing, printing) and a core (rules, plus I/O behind functions or traits) | A file or module; a folder when it grows | The core: functions that take data and return a result, with no printing and no exit | Library versus binary target; a lint that forbids printing and exiting in the library; a test that scans imports |
| Library on a registry | Public API (the entry), internal modules, adapters for I/O if any | A file or module | Internal modules behind the public API | The public surface (`pub`, `internal/`, `__all__`), an API-diff or semver check in CI |
| Small script, no dependencies | One file or a few: `main` parses and prints, functions hold the rules | A function, then a file | Pure functions that `main` calls | A test that imports the functions without running `main`; a rule in `RULES.md` when no tool exists |

At bootstrap there is no code yet: configure the enforcement the stack allows now, and record the rest in `docs/ARCH.md` as planned ([Enforcement](#enforcement)). No placeholder file for a layer with no code.

### Backend-only API

- ENTRY is `routes/` (HTTP), `tools/` (MCP), `cli/`, `jobs/`. All thin.
- No Atomic levels. Units still use the suffix grammar: `user.service.ts`, `user.dto.ts`, `user.spec.ts`. Where the framework calls its HTTP entry a controller (`user.controller.ts`), that file is an entry: thin.
- With roles: one global fail-closed auth guard, and every route declares `@Public()` or `@MinRole(...)`. Origin: a gym-management monorepo.
- REST and MCP (or GraphQL) are thin layers over the **same** services, with a parity test.
- The route table lives in `docs/API.md` ([05](05-documentation-system.md#api)).

### Single-page app without a backend

- The UI sections of this chapter apply as written.
- `core/services` are plain modules the features call; `core/models` are adapters over browser storage or a third-party API, behind an interface so tests pass a fake.
- With roles: the service checks them so the UI stays consistent, but nothing in the browser is a security boundary ([11](11-security-baseline.md#1-authorization)). Say so in `docs/SECURITY.md`.

### CLI

- **One command:** ENTRY is `main` (parse arguments, call the core, print, exit). **Several commands:** one function or file per command, listed in a command table; `cmd/<command>/` only when the stack's convention asks for it.
- **Single package or crate:** a library target (the core) and a binary target (the entry) where the stack has both (`src/lib.rs` and `src/main.rs`; a package and its `__main__.py`).
- The entry may open what the user named (files, standard input) and pass it in; rules never open anything themselves.
- The entry maps the core's errors to exit codes and to catalog messages on stderr ([envelope](#envelope-and-error-catalog)).
- Output formatting is the "view": keep it separate from logic so `--json` is trivial.
- Agent-aware: detect a missing TTY and take a non-interactive path instead of prompting.
- A unit is a file. It becomes a folder when it grows a second file (fixtures, a sub-module).

### Library

- The public API is the entry: thin functions and types that validate arguments and delegate to internal modules, private by the stack's own means (`pub(crate)`, `internal/`, a leading underscore, an `exports` map).
- The contract is the public API itself: doc comments on every public item, examples that run as tests, SemVer on every change to it.

### Small script

- One file is a valid architecture. Keep two roles apart inside it: `main` (arguments, files, printing) and pure functions (the rules).
- `docs/ARCH.md` is a few lines: the files, which functions are pure, how to run the tests. Delete every template section that does not apply.
- A second file appears when a function is reused or tested on its own; a folder when there are several.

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
- Each app has a [nested agent file](04-context-engineering.md#nested-agent-files): an `AGENTS.md` of 3-6 bullets with a one-line `CLAUDE.md` beside it.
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
