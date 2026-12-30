# 0001. Package layout and release tool

Status: **accepted** · 2026-12-29

## Decision

- The repository root is the plugin and its own marketplace (`.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json` with `source: "./"`).
- A skill's instructions live in `src/skills/<name>/SKILL.md`. A built skill folder carries `SKILL.md`, `kit/` (a copy of `handbook/`, `templates/`, `checklists/` and `tools/`), `LICENSE`, `VERSION` and, once a release wrote one, `CHANGELOG.md` (decision #43), and addresses its files by paths relative to its own `SKILL.md`.
- `skills/` at the root is the released build: `scripts/release.sh` writes it whole, and it changes in release commits only (decision #33, which replaced the first plan of holding back only the `kit/` copy). `scripts/sync-skills.sh --dev` builds the same thing into `build/plugin/` for tests.
- The root `CLAUDE.md` is removed; `AGENTS.md` is read directly.
- Releases are prepared locally with `commit-and-tag-version`, with commit and tag creation skipped so the owner commits and signs.

## Measurement

| Question | Linux (WSL, Claude Code 2.1.358) | Windows (Claude Code 2.1.352, Git for Windows) |
|---|---|---|
| What a plugin install copies into the cache | Everything tracked except `.git`: also `docs/`, `.github/`, `scripts/` (1.3 MB) | Same |
| Plugin install with generated copies | Works | Works |
| Symlinks from a skill folder to the root folders | Kept as relative links in the plugin cache; the open installer (`skills` 1.5.18) copies the target content | Checkout turns each link into a text file holding the path (`core.symlinks=false`), so the skill reads nothing |
| Relative path in a `SKILL.md` body | Resolved from the skill folder (one headless run, model call) | Not run |
| Open installer discovery | Finds `skills/<name>/`, installs to `.agents/skills/` and links `.claude/skills/` to it | Not run: no Node on the Windows side |
| `claude plugin validate . --strict` | Fails with a root `CLAUDE.md` or a marketplace without `metadata.description`; passes once both are fixed. A missing icon is reported and does not change the result | Not run |
| Pinning a version with the open installer | `owner/repo#vX.Y.Z`: the ref goes after `#`; `@name` after the repository selects a skill (read in the installer source, 1.5.18) | Not run |
| Release tool run locally | `release-please`: every command opens or reads a GitHub pull request. `commit-and-tag-version` 13.6.3: bumped a JSON field and a plain-text file and wrote the changelog from three commits, with no commit and no tag | Not run |

Measured on throwaway clones in a temp folder, with an isolated Claude configuration directory.

## Why

- Symlinks avoid duplication but fail on a default Windows checkout, which is the owner's own platform.
- The open installers install only the skill folder, so whatever a skill reads has to be inside it.
- Copies refreshed only at release give both channels the same meaning of "version": an open install from the default branch gets the last released content (audit K14).
- `--strict` is worth keeping in CI, and the root `CLAUDE.md` only imported `AGENTS.md`.

## Rejected

| Option | Reason |
|---|---|
| Symlinks from each skill to the root folders | Broken on Windows without symlink support |
| Copies refreshed on every commit | Duplicated diff in every change; open installs would receive unreleased content |
| One skill with three modes | Broad description, worse triggering; three skills were asked for (decision #3) |
| Plugin in a subfolder | The open installers and human readers expect `skills/` and `handbook/` at the root |
| `release-please` | No local mode; its commits are authored by a bot (decision #17) |

## Risks

| Risk | Mitigation |
|---|---|
| Three copies of about 0.5 MB each in the repository | Marked `linguist-generated`; never edited by hand; CI fails when `skills/` changes outside a release commit or does not match the sources at a release |
| Tests need the current skill, not the released one | `scripts/sync-skills.sh --dev` builds `build/plugin/`, which is gitignored |
| Another agent may resolve relative paths differently | The open Agent Skills spec defines file references as relative to the skill root; not testable here, no other agent CLI is installed |
| Claude Code older than 2.1.277 does not read `AGENTS.md` without a `CLAUDE.md` (per the Claude Code memory docs; not measured here). It only matters when working in a clone of this repository, not for an installed skill | Stated in `AGENTS.md` |
