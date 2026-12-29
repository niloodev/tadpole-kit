# Contributing

tadpole-kit is a handbook that also ships as installable skills. This page says where to edit, how to check a change, how to title a commit and how a release is cut.

## Contents

- [Where to edit](#where-to-edit)
- [Checks](#checks)
- [Commit titles](#commit-titles)
- [Versions](#versions)
- [Releasing](#releasing)

## Where to edit

| You want to change | Edit | Never edit |
|---|---|---|
| What a skill tells the agent to do | `src/skills/<name>/SKILL.md` | `skills/` |
| A practice or its rationale | `handbook/` | `skills/*/kit/` |
| A file that lands in bootstrapped projects | `templates/`, plus its row in `templates/manifest.tsv` and its placeholders in `templates/placeholders.tsv` | |
| A script the skills run in a project | `tools/`, with a test in `tests/` | |
| The plan, a decision | `docs/ROADMAP.md`, `docs/DECISIONS.md` (append-only) | |

`skills/` at the root is the last released build. Only `scripts/release.sh` writes it, so whoever installs from this repository always gets a released state. To try your change as a plugin: `bash scripts/sync-skills.sh --dev`, then `claude --plugin-dir build/plugin`.

## Checks

| Command | Checks | Cost |
|---|---|---|
| `bash scripts/check-docs.sh` | Links, anchors, no em dash, no private terms | Free |
| `bash scripts/check-manifest.sh` | Every template is in the manifest, every placeholder in the map | Free |
| `bash tests/verify.test.sh`, `tests/tools.test.sh`, `tests/hooks.test.sh` | The tools and hook templates | Free |
| `claude plugin eval build/plugin --ablation none --no-publish` | The skill loads for the right requests | Model calls |
| `bash tests/build/run.sh` | Full bootstraps on throwaway folders | Model calls; you start it, not an agent |

The free checks run in CI on every push. The two that make model calls run on your machine only.

## Commit titles

[Conventional Commits](https://www.conventionalcommits.org/). The version and the changelog are derived from the titles, so the type is a statement about users, not about which files changed:

| Type | Use it when | Reaches the changelog |
|---|---|---|
| `feat` | A skill, template, tool or handbook rule gains something a project will see | Yes, minor |
| `fix` | Something a project would get wrong is corrected | Yes, patch |
| `feat!`, `fix!` | A project bootstrapped earlier needs a manual step to upgrade | Yes, major |
| `docs` | README, this file, `docs/`: nothing a bootstrap produces changes | No |
| `test`, `ci`, `chore`, `refactor` | Tests, workflows, repository tooling | No |

A rewording in `handbook/` that changes what an agent would generate is a `fix` or a `feat`, not `docs`. A pull request with a title outside the convention fails `scripts/check-commits.sh`.

## Versions

One version for the whole package, written in `.claude-plugin/plugin.json` and copied to each `skills/<name>/VERSION` by the release.

| Bump | When |
|---|---|
| Major | A project bootstrapped earlier needs manual steps to upgrade: a template, placeholder or condition renamed or removed, the stamp or manifest format changed, a skill removed |
| Minor | New template, chapter, reviewer lens, skill, condition or interview question with a default; a handbook rule that changes what a new bootstrap generates; a changed skill description |
| Patch | A correction to the content of a template, hook, tool, skill or chapter that an upgrade can apply without a question |

A skill is never renamed. If one has to go, a stub stays and points to its replacement. Every major release carries an "Upgrade notes" section in its GitHub release.

How people stay on a version: a plugin keeps its installed version until they update it; with the open installers, `npx skills add niloodev/tadpole-kit#v1.2.3` pins a tag.

## Releasing

Releases are prepared on the owner's machine and committed by the owner. CI only tags and publishes.

1. On `main`, with a clean tree: `bash scripts/release.sh` (first release or a deliberate jump: `--as 1.0.0`; to preview: `--dry-run`). It runs the free checks, bumps the version, writes `CHANGELOG.md`, rebuilds `skills/` and validates the plugin. It does not commit.
2. Run the two eval suites on a `--dev` build if the release changes a skill or a template.
3. Read `git diff --stat`, then commit, signed: `git commit -am "chore: release vX.Y.Z"` after `git add -A`.
4. Push `main`. The `release` workflow sees a version without a tag, checks that `skills/` matches the sources and that the changelog has the section, then creates the tag and the GitHub release.
