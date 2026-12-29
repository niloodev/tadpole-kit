# Checklist: bootstrap a project

One page. Details in [handbook/02-bootstrap-playbook.md](../handbook/02-bootstrap-playbook.md); executable version in [skills/bootstrap-project/SKILL.md](../skills/bootstrap-project/SKILL.md).

Items are tagged by harness size: **S** solo tool, script, library or CLI; **M** product with users; **L** multi-app monorepo or team. Untagged items apply to every size. "M+" means M and L.

## 0. Brief and sizing

- [ ] Problem, users and roles written in 3 to 5 lines
- [ ] Stack chosen (or the agent proposes one and the user confirms)
- [ ] Languages decided: code, docs, UI, agent replies
- [ ] Budgets that matter (RAM, latency, bundle, cost) and a reference scale
- [ ] Harness size (S / M / L) chosen from the sizing table in chapter 02

## 1. Scope

- [ ] `docs/DOMAIN.md` `## Scope`: roles, v1 features, **out of scope** list (guarded by "needs a recorded decision")

## 2. Decisions

- [ ] `docs/DECISIONS.md` seeded with harness size, stack, architecture, hosting and license decisions

## 3. Architecture

- [ ] `docs/ARCH.md` and `docs/RULES.md` adapted: layers, dependency rule, unit anatomy, technology slots; non-applicable sections deleted (S: may be sections inside `AGENTS.md`)
- [ ] Boundary enforcement chosen (lint rule, compiler flag, import checker)

## 4. Skeleton and tooling

- [ ] `git init -b main`, `.editorconfig`, `.gitattributes`, `.gitignore` (with `.claude/settings.local.json`)
- [ ] Formatter + linter + typecheck + test runner configured and green on an empty project
- [ ] Single entry point (`./scripts/dev.sh`, Makefile, task runner or root scripts) with `help`; verbs fit the stack
- [ ] `.env.example` commented and env validated at boot (only if the project reads env vars)
- [ ] Docker for infra with non-default ports (only if the project runs services)
- [ ] CI workflow with the jobs for the size (**S** lint + test + build; **M** + format, typecheck, drift step only with generated code; **L** + e2e)

## 5. Agent harness

- [ ] `AGENTS.md` (router, under ~60 lines) + `CLAUDE.md` importing the core
- [ ] `.claude/settings.json` generated with `tools/make-settings.sh` (only safe verbs allowed, only installed hooks wired)
- [ ] **M+** (S optional): format hook (PostToolUse)
- [ ] Reviewers: **S** `quality-reviewer` (+ `security-reviewer` only if secrets, network or untrusted input); **M+** `security-reviewer` + `quality-reviewer`, plus a11y/visual (UI), performance (budgets), domain (business rules), docs (doc-heavy)
- [ ] **S:** verify checklist as a section in `AGENTS.md`, review rule in `AGENTS.md`
- [ ] **M+:** skills `new-feature`, `verify`, `review-change`, `pr-review` and the `/close-stage` command
- [ ] **S** with PRs: pre-PR rule line in `AGENTS.md`
- [ ] UI: design critic (e.g. Impeccable) offered; if chosen, installed after a yes, recorded in DECISIONS, step in the `AGENTS.md` workflow, only its per-machine config ignored (without a critic: step and ignore line deleted)
- [ ] **L** (M optional, for long autonomous sessions): review gate Stop hook, tested ([06](../handbook/06-agent-harness.md#stop-the-review-gate))

## 6. Docs

- [ ] **M+:** `CHANGELOG.md`, `docs/SECURITY.md`; `DEPLOY.md` if deployed or distributed; `DESIGN.md` if UI; `API.md` for every interface (HTTP, RPC, events, CLI)
- [ ] **S:** `docs/SECURITY.md` only if secrets, network or untrusted input; `DEPLOY.md` if deployed or distributed; `API.md` only if it exposes an interface others consume (public library API, HTTP/RPC, CLI with more than ~5 commands), otherwise a Usage section in README
- [ ] **L** (M optional with 4+ feature areas): concept docs with `paths:` + `.claude/rules/` symlinks per feature area
- [ ] **L:** nested `CLAUDE.md` per app; `SUMMARY.md` per package; `VALIDATE.md` (M when agents work autonomously)

## 7. Roadmap

- [ ] **M+:** `docs/ROADMAP.md` with stage 0 (bootstrap) and next stages, each with a measurable acceptance criterion (S: optional "Next" list in `AGENTS.md`)

## 8. Verify and first commit

- [ ] All checks green on a clean clone; `tools/verify.sh` reports no FAIL
- [ ] `.tadpole-kit.stamp` sealed with `tools/stamp.sh` and committed
- [ ] README in the standard template; LICENSE chosen by the user
- [ ] `chore: bootstrap repository` commit with a body listing what was created
- [ ] Milestone 0 checked off in ROADMAP (**S** without a ROADMAP: decisions recorded and Verify green)
- [ ] Remote repo created and pushed **only after the user confirms** name, visibility and license
- [ ] CI passes on the first push (if published)
