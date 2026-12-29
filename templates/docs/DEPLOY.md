<!-- TEMPLATE: deploy and operations. Target: /docs/DEPLOY.md (read on demand). Delete this comment. -->
# Deploy

## Environments

| Env | How it runs | URL |
|---|---|---|
| dev | `{{RUN_CMD}}` | {{DEV_URL}} |
| (if services) dev services | `{{SERVICES_UP_CMD}}` (Docker for infra only) | |
| prod | {{PROD_HOW}} | {{PROD_URL}} |

## First publication

1. {{STEP_1}}
2. {{STEP_2}}

## Environment variables

| Variable | Default | Required in prod | Purpose |
|---|---|---|---|
| `{{VAR}}` | {{DEFAULT}} | yes | {{PURPOSE}} |

Required vars use `${VAR:?define VAR}` in compose so a missing value fails loudly.

## Backup and restore

- Backup: `{{BACKUP_CMD}}`
- Restore: `{{RESTORE_CMD}}`

## Release

Tag `vX.Y.Z` on `{{MAIN_BRANCH}}`; CI builds, writes `SHA256SUMS.txt` and publishes the release with generated notes.
