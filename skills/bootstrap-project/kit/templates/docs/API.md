<!-- TEMPLATE: interface catalog (HTTP, RPC, MCP tools, CLI or events). Target: /docs/API.md. Keep the table in sync in the same commit. Delete this comment. -->
# API

Keep this table in sync with the code. Every row has a test for the allowed role and for the role below.

| Method | Path / name | Min role | Purpose |
|---|---|---|---|
| GET | `/health` | public | liveness |
| {{METHOD}} | `{{PATH}}` | {{ROLE}} | {{PURPOSE}} |

## CLI variant

For a CLI, replace the table above with commands and flags:

| Command | Flags | Effect | Exit codes |
|---|---|---|---|
| `{{COMMAND}}` | `{{FLAGS}}` | {{EFFECT}} | `0` ok, `{{CODE}}` {{MEANING}} |

## Realtime events (optional: delete if there are none)

| Event | Direction | Payload contract | Who may emit |
|---|---|---|---|
| `{{EVENT}}` | client -> server | `{{SCHEMA}}` | {{ROLE}} |

## Errors

Responses use the envelope `{ message, payload } | { error }` (or the language-native `(T, error)` / `Result<T, E>`). Error codes come from each controller's catalog.
