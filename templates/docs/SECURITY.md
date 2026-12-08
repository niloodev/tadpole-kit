<!-- TEMPLATE: security controls. Target: /docs/SECURITY.md (read on demand). Delete this comment. See handbook/11-security-baseline.md. -->
# Security

## Controls

| Area | Control | Where |
|---|---|---|
| Auth | Fail-closed guard: every route declares public or a min role | `{{AUTH_GUARD_PATH}}` |
| Authorization | Role read from the database, never trusted from the token | controllers |
| Input | Schema with limits on every external input | `{{SHARED_DIR}}/schemas` |
| Session | Cookie `HttpOnly`, `Secure`, `SameSite`; constant-time signature check | `{{SESSION_PATH}}` |
| Secrets | `.env` only; validated at boot, fail fast | `{{ENV_SCHEMA_PATH}}` |
| Containers | Non-root runtime, DB bound to 127.0.0.1, build secrets via `--mount=type=secret` | `Dockerfile` |
| Supply chain | Install scripts allowlisted; audit when dependencies change | `{{MANIFEST}}` |

## Known points (accepted)

| Point | Why accepted | Revisit when |
|---|---|---|
| {{POINT}} | {{REASON}} | {{TRIGGER}} |

## Checklist for changes

1. New route: who can use it, checked in the controller, added to `docs/API.md` and the ARCH permission table.
2. New input: schema in shared, with limits.
3. New realtime event: typed contract, authorized handler, rate limit.
4. New env var: schema + `.env.example` + `docs/DEPLOY.md`.
5. Tests: controller test including the denied path; e2e for user flows.
6. Personal data: collect the minimum, never in logs, never in caches shared between users.
