<!-- TEMPLATE: per-module/package/crate summary. Target: /<module>/SUMMARY.md. Hard cap: 40 lines, tables only. Agents read this before the code. Delete this comment. -->
# {{MODULE}}

{{ONE_LINE_ROLE}}. Lints: {{LINT_POLICY}}.

## Public API

| Item | Shape | Note |
|---|---|---|
| `{{ITEM}}` | {{SIGNATURE}} | {{NOTE}} |

## State

| Field | Owner | Lifetime |
|---|---|---|
| `{{FIELD}}` | {{OWNER}} | {{LIFETIME}} |

## Messages / events

| Message | From | Effect |
|---|---|---|
| `{{MSG}}` | {{SOURCE}} | {{EFFECT}} |

## Threads / async

| Thread / task | Waits on | Exists when |
|---|---|---|
| `{{NAME}}` | {{WAIT}} | {{CONDITION}} |

## Invariants

- {{INVARIANT}}

## Unsafe / FFI / external processes

- {{NONE_OR_LIST}} (each with a `SAFETY:` justification at the call site)
