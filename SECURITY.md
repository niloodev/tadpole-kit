# Security

tadpole-kit is a set of instructions and files that an AI coding agent follows with **your** permissions. Treat it like any dependency that runs on your machine.

## What the skills do

| Action | Detail |
|---|---|
| Read | From the kit: only the `kit/` folder shipped inside each skill, nothing fetched at run time. From the target: whatever the inventory of an existing project needs |
| Run | In the target: the stack's official generator, its package manager, lint, tests and build, and local git (`init`, commit). Generators and package managers download and run third-party code, as they would if you ran them yourself |
| Write | Only in the target project you point them at |
| Install in the target | Agent settings, a formatter hook that runs after edits and, for larger projects, a review gate that runs when the agent stops. All are plain files you can read: `templates/claude/` |
| Ask first | Creating a remote repository, pushing, choosing a license or visibility, overwriting or deleting existing files, installing tools, spending money |

## Before you install

- Read `skills/*/SKILL.md` (their sources are in `src/skills/`) and `templates/claude/hooks/`. They are short.
- Pin a version: `npx skills add niloodev/tadpole-kit#vX.Y.Z` with the open installers (the ref goes after `#`); a plugin stays on its installed version until you update it.

## Reporting a problem

Open a private report at https://github.com/niloodev/tadpole-kit/security/advisories/new. Please do not open a public issue for something that could harm people who already installed the kit.
