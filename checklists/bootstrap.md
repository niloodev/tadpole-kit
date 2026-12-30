# Checklist: bootstrap a project

The one-page check at the end of a bootstrap. The procedure is [handbook/02-bootstrap-playbook.md](../handbook/02-bootstrap-playbook.md); which files a project gets is [templates/manifest.tsv](../templates/manifest.tsv). This page only asks whether it was done.

Sizes: **S** solo tool, script, library or CLI; **M** product with users; **L** multi-app monorepo or team. Untagged items apply to every size. In **retrofit**, skip the items marked (new) and read "created" as "added where missing".

## Phases 0 to 2. Brief and interview, scope, decision log

- [ ] Every interview question is answered, or has a default recorded as "default, not confirmed"
- [ ] `docs/DOMAIN.md` has the scope: roles (if any), features, and an out-of-scope list guarded by "needs a recorded decision"
- [ ] `docs/DECISIONS.md` holds the size, the conditions that hold, each stack slot, the change flow and every unconfirmed default

## Phase 3. Adapt the architecture

- [ ] `docs/ARCH.md` and `docs/RULES.md` describe this project in its own stack's terms; nothing in them is false for it
- [ ] One boundary is enforced by a tool, or recorded in `docs/ARCH.md` as planned where the stack needs code to exist first

## Phase 4. Repository skeleton and tooling

- [ ] (new) One git repository on `main`
- [ ] `.editorconfig`, `.gitattributes` and `.gitignore` in place (retrofit: the missing ones added, the ignore lines merged)
- [ ] Formatter and type check (where the stack has them), linter and test runner run from one entry point (the stack's own tool counts); the runtime version is pinned
- [ ] One trivial test per layer that has code
- [ ] With env vars: `.env.example` commented and the env checked at start
- [ ] With services: Docker for infrastructure only, non-default ports
- [ ] Hosted on GitHub: CI with the jobs for the size

## Phase 5. Agent harness

- [ ] `AGENTS.md` is a router of 60 lines or fewer; `CLAUDE.md` imports it and the core
- [ ] `.claude/settings.json` was generated with `tools/make-settings.sh`
- [ ] Every `claude/` row of the manifest that holds is installed, and no other
- [ ] **S:** the Verify section, the review rule and a Next list are in `AGENTS.md`
- [ ] With a design critic: installed after a yes, recorded, named in the workflow
- [ ] With the review gate: its test was run

## Phases 6 and 7. Documentation set and roadmap

- [ ] Every `docs/` row of the manifest that holds is written, and no other; every doc is linked from `AGENTS.md`
- [ ] **M and L:** `docs/ROADMAP.md` has stage 0 and the next stages, each with a measurable criterion
- [ ] **L:** a nested `AGENTS.md` per app, with a one-line `CLAUDE.md` beside it

## Phase 8. Verify, first commit, publish

- [ ] Every check is green; `tools/verify.sh` reports no FAIL
- [ ] README and license reflect what the user chose and what exists today
- [ ] `.tadpole-kit.stamp` is sealed and committed
- [ ] (new) One commit on `main`: `chore: bootstrap repository`
- [ ] Retrofit: small commits on one branch, none on the main branch; no existing file changed without a yes
- [ ] After the commit: the checks pass on a clean clone of it
- [ ] Nothing was pushed and no remote was created without a yes; if published, CI is green
- [ ] The final report lists what needs the user
