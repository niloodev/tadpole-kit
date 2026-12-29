# Decisions

Append-only. A new entry supersedes an old one; old entries are not rewritten. The questions behind entries 6 to 17 are in the [audit](AUDIT.md#open-decisions-for-the-owner) as O1 to O12.

| # | Date | Decision | Reason |
|---|---|---|---|
| 1 | 2026-12-29 | The repository stays a handbook and also ships as an installable skill package | The skill only worked from a local clone; install, pin and update need a package |
| 2 | 2026-12-29 | Two channels: a Claude Code plugin with this repository as its own marketplace, and the open Agent Skills installers. No upload package for the Claude apps for now | Covers Claude Code and the other agents that load `SKILL.md` folders; a third channel can be added later |
| 3 | 2026-12-29 | Three skills: bootstrap a project, look up the handbook, upgrade a project that was bootstrapped with an older version | Upgrade is what makes version numbers useful to a project already using the kit |
| 4 | 2026-12-29 | Releases are cut from Conventional Commits by a release tool; the owner approves the release pull request | Version files, tag and changelog do not drift when one tool writes them all |
| 5 | 2026-12-29 | The plan lives in `docs/ROADMAP.md`, findings in `docs/AUDIT.md`, decisions here | The kit applies its own documentation system to itself |
| 6 | 2026-12-29 | Names: plugin `tadpole-kit`, marketplace `niloodev`, skills `bootstrap-project`, `tadpole-handbook`, `upgrade-project`. A published name never changes | The plugin matches the repository; the marketplace can list later plugins; only the lookup skill needs a prefix to avoid collisions in open installs |
| 7 | 2026-12-29 | The agent co-author trailer is an interview question, recorded per project, default off | The chapters disagreed; attribution is the project owner's policy |
| 8 | 2026-12-29 | Business rules live in the service layer; controllers and handlers stay thin | Four chapters and the feature skill already said so; only chapter 03 changes |
| 9 | 2026-12-29 | The root agent file is capped at 60 lines for every size | The 15 to 30 line target for size S could not hold what S puts in it |
| 10 | 2026-12-29 | `review-change` and `close-stage` both stay: the first for a single change, the second to close a roadmap stage | Different moments of the loop; the boundary only needed to be written down |
| 11 | 2026-12-29 | The eval suite runs locally only, at each stage close and before a release. Never in CI | No model credential in repository secrets and no cost per pull request |
| 12 | 2026-12-29 | No release before stage 12. The first published version is `1.0.0` | One clean first version; the pipeline is rehearsed without publishing until then |
| 13 | 2026-12-29 | The kit gets its own tadpole symbol, in the pixel language of the owner's brand | A project identity of its own for the README and the social preview |
| 14 | 2026-12-29 | Positioning stays "how I work with AI agents, written down"; the install line is added to it | The method is the point; being installable is a new fact about it |
| 15 | 2026-12-29 | The template count is the number of files under `templates/`, computed by script at release and always quoted with the version | One method, so public numbers stop drifting |
| 16 | 2026-12-29 | Skill caps stay at 400 characters of description and 150 lines of body, stated as house style next to the documented limits. The kit's own skills are rewritten to meet them | Smaller skills cost less context; the kit follows its own rule |
| 17 | 2026-12-29 | Releases are prepared on the owner's machine: a script computes the version from Conventional Commits and writes the changelog, version files and skill copies; the owner commits and signs; CI only tags and publishes. Supersedes the pull request part of #4 | Every commit keeps the owner's authorship and signature |
| 18 | 2026-12-29 | Stages 1 to 12 run without a stop for owner validation: each stage is committed on its own branch, gets the pre-PR pass, and is merged into local `main`. Nothing is pushed or published. The owner validates everything once, with `v1.0.0` ready | The owner is away for the run and asked for one validation at the end |
| 19 | 2026-12-29 | Package layout: root is plugin and marketplace; `skills/<name>/` each with a generated `kit/` copy, `LICENSE` and `VERSION`; skills use paths relative to their `SKILL.md`. Details and rejected options in [ADR 0001](adr/0001-package-layout.md) | Symlinks break on a default Windows checkout; open installers copy only the skill folder |
| 20 | 2026-12-29 | Skill copies are refreshed by the release script only (and at each stage close until `v1.0.0`) | Both channels then deliver released content; settles audit K14 |
| 21 | 2026-12-29 | The root `CLAUDE.md` is removed; `AGENTS.md` is the only root agent file here. Working in a clone of this repository needs Claude Code 2.1.277 or later | Strict plugin validation rejects a `CLAUDE.md` at the plugin root, and it only imported `AGENTS.md` |
| 22 | 2026-12-29 | Release tool: `commit-and-tag-version`, pinned, run by a local script with commit and tag skipped. Names the tool left open in #4 and #17 | `release-please` has no local mode ([ADR 0001](adr/0001-package-layout.md)) |
