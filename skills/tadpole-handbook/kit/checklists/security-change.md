# Checklist: security-sensitive change

Use when touching auth, sessions, permissions, routes, uploads, exports, env vars or containers, and in a tool without a server: input parsing, paths or child processes. Skip the groups for what the project does not have. Rationale: [handbook/11-security-baseline.md](../handbook/11-security-baseline.md).

## Routes and permissions (with roles or owned resources)

- [ ] Route / command / tool declares public or a min role (fail-closed default)
- [ ] Role read from the database in the service layer, never trusted from the token or client
- [ ] Ownership checked for every id coming from the request (no IDOR)
- [ ] Same rules on every channel exposing the capability (parity test)
- [ ] Added to `docs/API.md`, the only permission table

## Input and output

- [ ] Schema with limits for every external input (size, length, enum, range)
- [ ] No string-built SQL or shell, and no command built from user input; external processes with argv arrays and absolute paths, a timeout and the exit code checked
- [ ] Paths from arguments or files are resolved before use; nothing is written outside the folder the tool works in, or overwritten without the user asking
- [ ] No raw HTML injection; CSV cells escaped
- [ ] Error messages from the catalog; no stack traces or internals to the client

## Secrets and data

- [ ] New env var: schema + `.env.example` (with how to generate it) + `docs/DEPLOY.md`
- [ ] No secrets in code, logs, build args or images
- [ ] Personal data minimized; never logged; never in shared caches

## Infrastructure (with containers; the audit applies with dependencies)

- [ ] Containers run as non-root; services bound to 127.0.0.1 unless public
- [ ] Build secrets via `--mount=type=secret`
- [ ] Dependency audit run if the manifest changed

## Tests and review

- [ ] With roles: allowed-role and role-below tests; denied path asserted
- [ ] Invalid input tested: rejected with the catalog message (a tool: on stderr, with a non-zero exit code)
- [ ] `security-reviewer` run; confirmed findings fixed
