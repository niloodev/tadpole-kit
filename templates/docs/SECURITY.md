<!-- TEMPLATE: security controls. Target: /docs/SECURITY.md (read on demand, about 100 lines). Delete the lines whose marker does not apply (on a heading, the whole section), then the markers. Delete this comment. See handbook/11-security-baseline.md. -->
# Security

## Controls

| Area | Control | Where |
|---|---|---|
| (if roles) Auth | Fail-closed guard: every route or command declares public or a min role | `{{AUTH_GUARD_PATH}}` |
| (if roles and a backend) Authorization | Checked on the server, in the service layer. Role read from the database, never trusted from the token | services |
| Input | Every external input is validated against a schema or parser with limits before it is used | `{{CODE_PATH}}` |
| (if it reads files or arguments) Paths and arguments | A path from input is resolved and kept inside the allowed root (`..`, absolute paths, symlinks); sizes bounded | `{{CODE_PATH}}` |
| (if it starts processes) Child processes | Started with an argument list, never through a shell with input in the command | `{{CODE_PATH}}` |
| (UI only) Output | Text from users or files is rendered escaped; no raw HTML injection | components |
| (if sessions) Session | Cookie `HttpOnly`, `Secure`, `SameSite`; constant-time signature check | `{{SESSION_PATH}}` |
| (if no backend) Browser data | Data and roles kept only in the browser are not a security boundary: whoever uses the browser can read and change them. Nothing secret ships to the client | `docs/DOMAIN.md` |
| Secrets | None in the repository: no key, token or password in code, fixtures, history or build output | `.gitignore` |
| (if env vars) Config | Secrets come from the environment (`.env` locally); validated at start, fail fast | `{{ENV_SCHEMA_PATH}}` |
| (if services) Containers | Non-root runtime, DB bound to 127.0.0.1, build secrets via `--mount=type=secret` | `Dockerfile` |
| (if dependencies) Supply chain | Lockfile committed; install scripts allowlisted; `{{AUDIT_CMD}}` when dependencies change | `{{MANIFEST}}` |

## Known points (accepted)

| Point | Why accepted | Revisit when |
|---|---|---|
| {{POINT}} | {{REASON}} | {{TRIGGER}} |

## Checklist for changes

1. New input: validated with limits before use.
2. (if roles) New route, command or action: who can use it, checked in the service layer.
3. (if an HTTP API) New route: added to `docs/API.md`.
4. (if it reads files or arguments) New path or file input: kept inside the allowed root, size bounded, never put into a shell command.
5. (if events) New realtime event: typed contract, authorized handler, rate limit.
6. (if env vars) New env var: schema + `.env.example`, and `docs/DEPLOY.md` when the project has one.
7. (if dependencies) New dependency: needed, maintained, and `{{AUDIT_CMD}}` clean.
8. Tests: every control has a test for the rejected input or the denied path.
9. (UI only) User flows that cross a control have an e2e test.
10. (if personal data) Personal data: collect the minimum, never in logs, never in caches shared between users.
