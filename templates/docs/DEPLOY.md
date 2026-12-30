<!-- TEMPLATE: how the project reaches its users and how it is operated. Target: /docs/DEPLOY.md (read on demand, about 100 lines). Each section fits one way of shipping: keep only this project's. Delete the lines whose marker does not apply (on a heading, the whole section), then the markers. USER_INSTALL_CMD and PUBLISH_CMD may name a repository or a registry entry that does not exist yet: write the command the project will have and say in one line that it is not published yet. Delete this comment. -->
# Deploy

## Environments

(if served or a static site)

| Env | How it runs | URL |
|---|---|---|
| dev | `{{RUN_CMD}}` | {{DEV_URL}} |
| (if services) dev services | `{{SERVICES_UP_CMD}}` (Docker for infra only) | |
| prod | {{PROD_HOW}} | {{PROD_URL}} |

## First publication

(if served or a static site)

1. {{STEP_1}}
2. {{STEP_2}}

## Static site

(if a static site)

- `{{BUILD_CMD}}` writes the whole site to `{{OUTPUT_DIR}}`. The host serves that folder and runs no code of this project.
- Published by: {{PUBLISH_HOW}}.
- Nothing in the published files is secret: every visitor can read them.

## Install

(if installed by its users)

| Platform | Install | Update |
|---|---|---|
| {{PLATFORM}} | `{{USER_INSTALL_CMD}}` | `{{UPDATE_CMD}}` |

The rows above are the supported platforms; any other is untested. Requirements: {{REQUIREMENTS}}.

## Publishing a version

(if a registry)

1. Set the new version in `{{MANIFEST}}` and move the `[Unreleased]` notes of `CHANGELOG.md` under it.
2. With every check green on a clean `{{MAIN_BRANCH}}`: `{{PUBLISH_CMD}}`. A published version cannot be taken back: ask first.
3. Tag the commit `vX.Y.Z`.

## Run from a clone

(if cloned and run)

Requirements: {{REQUIREMENTS}}. Nothing is installed or built.

- Get it: clone the repository. Update it: `git pull`.
- Run it: `{{RUN_CMD}}`.

## Environment variables

(if env vars)

| Variable | Default | Required | Purpose |
|---|---|---|---|
| `{{VAR}}` | {{DEFAULT}} | yes | {{PURPOSE}} |

(if services) Required vars use `${VAR:?define VAR}` in compose so a missing value fails loudly.

## Backup and restore

(if a database)

- Backup: `{{BACKUP_CMD}}`
- Restore: `{{RESTORE_CMD}}`

## Release

(if binaries)

Tag `vX.Y.Z` on `{{MAIN_BRANCH}}`; CI builds, writes `SHA256SUMS.txt` and publishes the release with generated notes.
