# 10. Quality and testing

What to test at each layer, which tests must always exist, how accessibility and robustness are checked automatically, how budgets are measured, and how linters and compilers enforce the architecture.

## Contents

- [1. Test strategy by layer](#1-test-strategy-by-layer)
  - [Command-line tools](#command-line-tools)
  - [Libraries](#libraries)
- [2. Tests that must always exist](#2-tests-that-must-always-exist)
- [3. Real dependencies, no mocks at the edges](#3-real-dependencies-no-mocks-at-the-edges)
- [4. End-to-end tests](#4-end-to-end-tests)
- [5. Accessibility](#5-accessibility)
- [6. Robust data](#6-robust-data)
- [7. Measured budgets](#7-measured-budgets)
- [8. Boundaries enforced by tools](#8-boundaries-enforced-by-tools)
- [9. Exceptions registry](#9-exceptions-registry)
- [10. Where the checks run](#10-where-the-checks-run)
- [Related](#related)

---

## 1. Test strategy by layer

Keep the rows the project has. Examples name tools; the test type is what matters.

| Layer | Test type | Location | Example |
|---|---|---|---|
| Pure domain rules (shared) | Unit | Where the stack's convention puts unit tests (`x.test.ts` beside the file, `x_test.go`, `#[cfg(test)]` in the module, `tests/test_x.py`) | Stage transitions, dice math, value invariants |
| Services (business rules) | Unit with fake dependencies | Same | Services built as factories `createXService(deps)` so tests pass fakes |
| Entries of a server (HTTP, actions, MCP) | Integration through the real entry; with a database, against a real one | `test/integration/` | Supertest, httptest, reqwest against the running handler |
| Entry of a command-line tool | Run the built tool as a child process | The stack's integration folder (`tests/` in Rust and Python) | See [command-line tools](#command-line-tools) |
| Public API of a library | Tests that import only what a user can import | The stack's integration folder | See [libraries](#libraries) |
| Generated contracts | Drift check | CI | Regenerate spec and clients, `git diff --exit-code` |
| UI components | Component tests, queried by role and accessible name | Beside the component | Testing Library, widget tests |
| User flows (with a UI) | E2E, one spec per flow | `e2e/` | Playwright, integration tests on a device or emulator |
| Accessibility (with a UI) | Automated axe checks + manual | `e2e/a11y.spec.*` | Every route, several modes |
| Robustness (with a UI) | Overflow and extreme-data checks | `e2e/robustness.spec.*` | 320/768/1280 px, 125% font |
| Performance (with budgets) | Measurement script against budgets | `scripts/measure-*` | Idle memory, CPU, longtasks |

**Where tests live: where the stack's convention puts them.** Beside the unit in TypeScript and Go, inside the module for Rust unit tests, in a `tests/` folder for Rust integration tests and for Python. Following the convention means the test runner finds them with no configuration, and agents find them without searching. Write the location once in `docs/ARCH.md`.

One trivial test per layer that has code proves each runner works before the first real test.

### Command-line tools

Test the tool the way a user and a script meet it: run the built binary or the entry module as a child process.

| Test | Asserts |
|---|---|
| Exit codes | `0` on success; one documented non-zero code per kind of failure (usage error, not found, I/O); never `0` after an error |
| stdout versus stderr | Data on stdout only, so a pipe gets clean output; messages, progress and errors on stderr |
| Golden output | The exact text of `--help` and of each output format (`--json`) against a committed file. Updating the file is a reviewed change |
| No terminal | With stdin and stdout not a TTY: no prompt, no color codes, no progress animation; a missing answer is an error, not a hang |
| Invalid arguments | Unknown flag, missing value, bad path, a file that is not what was expected: catalog message on stderr and the usage exit code |
| Files | Work in a temporary folder; never touch the user's home or the repository |

### Libraries

| Test | Asserts |
|---|---|
| Public API | Tests import only the public surface, as a user would. A test that reaches into internals does not count here |
| Doc examples that run | Every example in the docs compiles and passes: Rust doc tests, Python `doctest`, Go `Example` functions, a README example run in CI |
| Errors | Each public error is produced by a test; no panic or uncaught exception on invalid input |
| Compatibility | The oldest supported runtime version is in the CI matrix when the library claims one |

## 2. Tests that must always exist

This section owns the list: other chapters and the checklists link here instead of naming a subset. Write the rows whose condition holds into the project rules lines of the root agent file, and into the quality reviewer checklist.

| Test | Rule | Required when | Why |
|---|---|---|---|
| **Happy path** | The main success case end to end at the integration level | Always | Baseline |
| **Validation error** | Invalid input is rejected with the catalog message | Always, for every entry that takes input | Edges are where bad data enters |
| **Regression test per bug** | Every fixed bug gets a test that failed before the fix | Always | The bug does not return |
| **Allowed role** | Each protected entry is called by its minimum role and succeeds | The project has roles | Proves the feature works for who it is for |
| **Role below denied** | The role just below the minimum gets 403 (or equivalent) | The project has roles | Most authorization bugs are missing checks, not wrong ones |
| **Ownership** | A user cannot act on another user's or tenant's resource | Resources belong to a user or a tenant | Catches IDOR |
| **Interface parity** | Same input through two interfaces (REST and MCP, API and CLI) gives the same result | A capability is exposed twice | Rules live in one service; parity proves no interface bypasses it |

> Origin: "allowed role and role below" plus "REST and MCP parity" are listed as "Always test" in a gym-management monorepo.

## 3. Real dependencies, no mocks at the edges

With a database or another service the project runs. Without one, the rule is the same in small: real files in a temporary folder, a real child process, and fakes only for what the project does not own.

| Rule | How | Why |
|---|---|---|
| Integration tests hit a real database | A `db-test` service on tmpfs, recreated per run | Mocks drift from real SQL, constraints and migrations |
| Use seed accounts, never real data | A seed script with one account per role | Repeatable and safe |
| Separate test app and DB for e2e | Different port (e.g. app on 3002), deterministic fictional data | e2e never corrupts dev data |
| Mock only what you do not own and cannot run | External paid APIs, payment providers | Keep the rest real |
| Deterministic randomness in tests | Intercept the socket or inject a seeded RNG | Dice, shuffles and IDs become assertable |

## 4. End-to-end tests

With a UI. For a command-line tool, the child-process tests of [section 1](#command-line-tools) play this part.

| Rule | Why |
|---|---|
| **One spec per user flow** (login, create sheet, export CSV) | Failures point to a flow; specs stay short |
| **e2e covers functionality; visual fidelity is validated by a human** | Pixel and layout assertions are brittle and expensive; humans judge visuals better |
| Flag e2e tests that measure layout as excess | The quality reviewer should call them out |
| `workers: 1` when specs share seed state | Avoid flaky ordering |
| Global setup resets the seed | Each run starts clean |
| Helpers for intermediate states | A `hold` helper that pauses API responses so loading skeletons can be asserted |
| Close extra browser contexts in a shared fixture | Avoid leaks across tests |
| WebGL in CI via a software renderer | Canvas or GPU features still testable |
| Dump service logs on failure in CI | Debug without rerunning |
| Demo or acceptance script guarded by a spec | The script used to demo the product never breaks (`demo.spec`) |

## 5. Accessibility

Applies with a UI; skip this section without one. Target **WCAG 2.2 AA** for every user-facing UI. Treat it as a requirement, not a polish item.

Where the automated checks run: locally at every size, as part of [the checks](09-development-workflow.md#the-checks) when a user flow changed. In CI at L, inside the e2e job. At M, where the full e2e job is usually off, give them a small CI job of their own (build, serve, run `a11y.spec`): otherwise nothing runs them and they rot.

Automated checks:

```ts
// e2e/a11y.spec.ts (example, Playwright + axe)
for (const route of ROUTES) {
  for (const mode of ["default", "high-contrast", "large-font"]) {
    test(`${route} has no a11y violations (${mode})`, async ({ page }) => {
      await applyMode(page, mode);
      await page.goto(route);
      const results = await new AxeBuilder({ page }).analyze();
      const blocking = results.violations.filter(v =>
        ["moderate", "serious", "critical"].includes(v.impact ?? ""));
      expect(blocking).toEqual([]);
    });
  }
}
```

| Check | Tool / method |
|---|---|
| Violations on every route in several modes | axe in e2e, block on moderate and above |
| Contrast 4.5:1 text, 3:1 graphics and UI | axe + token table with measured ratios in DESIGN.md |
| Touch targets at the size set in the project's DESIGN doc (default 48 px / 48 dp) | Mobile: tap target guideline matcher; web: CSS audit |
| 200% text scale | Mobile: text scaler at 2.0 in widget tests; web: zoom test |
| 320 px width | Robustness spec |
| Keyboard and focus | Manual + reviewer checklist (skip link, focus visible, order) |
| Reduced motion | Respect `prefers-reduced-motion`; a performance mode |
| Charts | Never color alone, table alternative, tooltip not the only access |
| Skeletons | Marked `aria-hidden`, real status announced |

Queries in component tests use **role and accessible name**, so a test fails when a control loses its label.

> Origin: a public-transparency portal (axe in three modes, robustness spec), a gym-management monorepo (tap target and text scale checks), magista-rpg (`a11y.spec`).

## 6. Robust data

With a UI: it must survive real data, not only the happy fixture. Without one, the same cases are inputs for the unit and child-process tests.

| Case | Example |
|---|---|
| Long text | A 120-character name, an unbroken URL |
| Extremes | Very large and very small numbers, many decimal places |
| Zero and negatives | Empty totals, refunds |
| Empty lists | First-run screens |
| Many items | The reference scale (see below) |
| Larger font | 125% and 200% |

Techniques:

- With a component lab: a **lab page** (for example `/lab`) with stress fixtures for every component, excluded from production builds. The a11y reviewer checks new components against it.
- A robustness e2e spec that checks for horizontal overflow at 320, 768 and 1280 px with 125% font.

## 7. Measured budgets

A budget that is not measured is a wish. Put targets and measurements in one table in the architecture doc.

```markdown
| Goal | Target | Measured (v0.1.1) |
|---|---|---|
| Idle RAM | <= 200 MB | 142 MB |
| Idle CPU | ~0% | 0.1% |
| Cold start | < 1 s | 0.6 s |
```

| Practice | Why |
|---|---|
| A measurement script in `scripts/` | Same method every time; output feeds the table |
| Re-measure at every stage that could move them | Regressions are caught when they are small |
| Benchmark tables in ADRs when a decision depends on numbers | The decision stays justified |
| A **reference scale** for performance review | "150 sheets, 100 scenes, 150 tokens, maps up to 16384 px, 10 people connected." Reviewers judge against it |
| Do not measure the dev server | Measure production builds |

> Origin: frog-devland (Goal / Target / Measured, `measure-idle` script), magista-rpg (reference scale in the performance reviewer).

## 8. Boundaries enforced by tools

Architecture rules that a tool can check should be checked by a tool.

| Rule | Mechanism (examples) |
|---|---|
| Layer dependency direction | ESLint `no-restricted-imports` per folder; `depguard` in Go; Cargo crate graph, or the library and binary targets of one crate; import-linter in Python; a test that scans imports |
| No printing or exiting in the core of a command-line tool | Clippy `print_stdout`, `print_stderr` and `exit` denied in the library; Ruff `T20` |
| Unsafe code only in one module | Rust: `unsafe_code = "forbid"` at workspace level, opt-out in one crate with `deny(unsafe_op_in_unsafe_fn, clippy::undocumented_unsafe_blocks)` |
| Type-only imports from shared (TypeScript) | `consistent-type-imports: error` |
| No untyped escape hatch | TypeScript: `no-explicit-any: error`. Rust: no `unwrap` outside tests (`clippy::unwrap_used`). Python: a strict type checker setting |
| No floating promises (TypeScript) | `no-floating-promises: error` |
| Design tokens only | Adherence lint warns on raw hex and raw px (see [12](12-design-system.md)) |
| Generated files not hand-edited | Drift check in CI; nested agent file "never edit generated.ts" |

The full ESLint `no-restricted-imports` example for layer rules, and what to do at bootstrap when there is no code to check yet, live in [03. Enforcement](03-architecture.md#enforcement).

## 9. Exceptions registry

Some patterns are banned (polling, shell strings, I/O on the UI thread). When one is truly needed:

1. Write it in an ADR **exception table**: what, where, why, how it is bounded.
2. Reference the ADR in the root agent file next to the ban ("Forbidden: polling loops, except the 1 s tick in ADR 0002").
3. The relevant reviewer treats anything not in the table as a finding.

```markdown
### Timer exception (documented polling)
| Where | Interval | Why no event exists | Bound |
|---|---|---|---|
| dev island | 1 s | no OS notification for this metric | only while visible |
```

Why: a ban with no exit gets ignored quietly. A ban with a documented exit stays visible.

## 10. Where the checks run

The set, and the rule that the agent runs it and reads each output, are defined once, as "the checks", in [09](09-development-workflow.md#the-checks). This section owns only where each one runs.

| Check | Where it runs |
|---|---|
| Formatter (when the stack has one) | Editor hook after every agent edit (never blocks); format check in CI at every size |
| Linter with warnings as errors | Local command, CI, release |
| Type check, where the stack has a separate one (strict; in TypeScript, `noUncheckedIndexedAccess` on) | Local command, CI |
| Tests | Local command, CI |
| Build (when there is something to build) | Local command, CI, release |
| End-to-end (UI, when a user flow changed) | Local command with the app up; CI at L |
| Accessibility checks (UI) | Local command; CI at L in the e2e job, at M in a job of their own ([5](#5-accessibility)) |
| Pre-commit hook (optional) | A fast subset: lint and type check. Keep the README in sync with what it really runs |

---

## Related

- [03. Architecture](03-architecture.md): the layers the linter enforces
- [07. Review agents](07-review-agents.md): quality, performance and a11y lenses
- [09. Development workflow](09-development-workflow.md): the definition of "the checks" and their step in the loop
- [11. Security baseline](11-security-baseline.md): security tests
- [12. Design system](12-design-system.md): token adherence
- Templates: [quality reviewer](../templates/claude/agents/quality-reviewer.md), [a11y reviewer](../templates/claude/agents/a11y-reviewer.md), [performance reviewer](../templates/claude/agents/performance-reviewer.md), [verify skill](../templates/claude/skills/verify/SKILL.md), [ci.yml](../templates/github/workflows/ci.yml)
- Checklist: [definition of done](../checklists/definition-of-done.md)
