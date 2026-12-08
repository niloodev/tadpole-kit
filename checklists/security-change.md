# Checklist: security-sensitive change

Use when touching auth, sessions, permissions, routes, uploads, exports, env vars or containers. Rationale: [handbook/11-security-baseline.md](../handbook/11-security-baseline.md).

## Routes and permissions

- [ ] Route / command / tool declares public or a min role (fail-closed default)
- [ ] Role read from the database in the controller, never trusted from the token or client
- [ ] Ownership checked for every id coming from the request (no IDOR)
- [ ] Same rules on every channel exposing the capability (parity test)
- [ ] Added to `docs/API.md` and the ARCH permission table

## Input and output

- [ ] Schema with limits for every external input (size, length, enum, range)
- [ ] No string-built SQL or shell; external processes with argv arrays and absolute paths
- [ ] No raw HTML injection; CSV cells escaped
- [ ] Error messages from the catalog; no stack traces or internals to the client

## Secrets and data

- [ ] New env var: schema + `.env.example` (with how to generate it) + `docs/DEPLOY.md`
- [ ] No secrets in code, logs, build args or images
- [ ] Personal data minimized; never logged; never in shared caches

## Infrastructure

- [ ] Containers run as non-root; services bound to 127.0.0.1 unless public
- [ ] Build secrets via `--mount=type=secret`
- [ ] Dependency audit run if the manifest changed

## Tests and review

- [ ] Allowed-role and role-below tests; denied path asserted
- [ ] `security-reviewer` run; confirmed findings fixed
