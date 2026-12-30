<!-- TEMPLATE: interface catalog. Target: /docs/API.md. One table per kind of interface: keep only the ones this project exposes. RPC methods and MCP tools go in the routes table, by name. Delete the lines whose marker does not apply (on a heading, the whole section), then the markers. Delete this comment. -->
# API

Keep these tables in sync with the code, in the same commit.
(if roles) Every row has a test for the allowed role and for the role below.

## Routes

(if an HTTP API)

| Method | Path / name | Min role | Purpose |
|---|---|---|---|
| GET | `/health` | public | liveness |
| {{METHOD}} | `{{PATH}}` | {{ROLE}} | {{PURPOSE}} |

## Commands

(if a CLI)

| Command | Flags | Effect | Exit codes |
|---|---|---|---|
| `{{COMMAND}}` | `{{FLAGS}}` | {{EFFECT}} | `0` ok, `{{CODE}}` {{MEANING}} |

## Public API

(if a library)

What the package exports. Anything not listed here is private and may change in any version.

| Item | Signature | Purpose |
|---|---|---|
| `{{NAME}}` | `{{SIGNATURE}}` | {{PURPOSE}} |

## Events

(if events)

| Event | Direction | Payload contract | Who may emit |
|---|---|---|---|
| `{{EVENT}}` | client -> server | `{{SCHEMA}}` | {{ROLE}} |

## Errors

Error codes and messages come from each service's catalog.
(if an HTTP API) Responses use the envelope `{ message, payload } | { error }`.
(if a CLI) Errors go to stderr with a non-zero exit code from the table above.
(if a library) Failures are typed errors (`Result<T, E>`, `(T, error)`, exception types) that are part of the public API.
