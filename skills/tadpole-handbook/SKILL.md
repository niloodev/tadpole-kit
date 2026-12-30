---
name: tadpole-handbook
description: >-
  Answers how tadpole-kit recommends doing one thing, from the handbook section and the template that
  cover it - a reviewer, a skill, a hook, a doc, commits, CI, tests, security, design tokens. Use for
  "how does tadpole-kit say to...", "what does the handbook say about...", "add a reviewer the
  tadpole way". Do not use to bootstrap or retrofit a whole project, or to upgrade one.
license: MIT
---
# Look something up in the handbook

You answer one question about how the kit works on a project, or add one piece to a project the kit's way, by reading the one section that covers it. The result is a short answer that names its source, or one new file in the project.

## Where the kit is

The `kit/` folder next to this file holds `handbook/` (chapters 00 to 14), `templates/` (files to copy, with `manifest.tsv` and `placeholders.tsv`) and `checklists/`. Every `kit/...` path is relative to this file. Nothing is fetched at run time.

## Read first

1. Find the topic in the table below. Two rows fit: take the more specific. No row fits: read the chapter map in `kit/handbook/00-index.md` and pick a chapter from it.
2. Read **only that section** of the chapter: from its heading to the next heading of the same level. Search for the heading; do not read the chapter from the top.
3. Open the template only when the user wants the file itself or its wording.

An answer reads at most **two** kit files. When the question needs more, answer what the two cover and name where the rest is.

| Topic | Section | Template |
|---|---|---|
| Which files a project of a size gets | `kit/handbook/02-bootstrap-playbook.md#sizing-minimal-vs-full-harness` | `kit/templates/manifest.tsv` |
| The interview and its defaults | `kit/handbook/02-bootstrap-playbook.md#phase-0-brief-and-interview` | |
| Layers and what may import what | `kit/handbook/03-architecture.md#layers-and-the-dependency-rule` | `kit/templates/docs/ARCH.md` |
| Entry, service, model | `kit/handbook/03-architecture.md#the-data-edge-entry-service-model` | |
| Folder and file naming | `kit/handbook/03-architecture.md#naming` | |
| Enforcing a boundary with a tool | `kit/handbook/10-quality-and-testing.md#8-boundaries-enforced-by-tools` | |
| A CLI, library, script, mobile app or monorepo | `kit/handbook/03-architecture.md#adapting-to-other-shapes` | |
| The root agent file, what goes in it | `kit/handbook/04-context-engineering.md#the-router-file` | `kit/templates/root/AGENTS.template.md` |
| What is loaded in every session | `kit/handbook/04-context-engineering.md#always-loaded-core-vs-on-demand-docs` | `kit/templates/root/CLAUDE.template.md` |
| A concept doc for a feature area | `kit/handbook/04-context-engineering.md#path-scoped-concept-docs` | `kit/templates/docs/concept.md` |
| A module summary | `kit/handbook/04-context-engineering.md#per-module-summaries` | `kit/templates/docs/module-SUMMARY.md` |
| Size caps of docs and agent files | `kit/handbook/04-context-engineering.md#context-budget` | |
| Briefing a subagent | `kit/handbook/04-context-engineering.md#briefing-subagents` | |
| Which docs exist and what each holds | `kit/handbook/05-documentation-system.md#the-catalog` | `kit/templates/docs/` |
| Recording a decision, superseding one | `kit/handbook/05-documentation-system.md#decision-log` | `kit/templates/docs/DECISIONS.md` |
| An ADR | `kit/handbook/05-documentation-system.md#adr-files` | `kit/templates/docs/adr.md` |
| The roadmap and its rows | `kit/handbook/05-documentation-system.md#roadmap` | `kit/templates/docs/ROADMAP.md` |
| The validate queue | `kit/handbook/05-documentation-system.md#validate-queue` | `kit/templates/docs/VALIDATE.md` |
| Settings and the allowlist | `kit/handbook/06-agent-harness.md#settingsjson-the-allowlist` | |
| A format hook | `kit/handbook/06-agent-harness.md#posttooluse-auto-format` | `kit/templates/claude/hooks/format.sh` |
| The review gate | `kit/handbook/06-agent-harness.md#stop-the-review-gate` | `kit/templates/claude/hooks/review-gate.sh` |
| Rule, skill, subagent, hook or memory | `kit/handbook/08-skills.md#2-skill-vs-rule-vs-subagent-vs-hook-vs-memory` | |
| Memory, what goes in it | `kit/handbook/06-agent-harness.md#memory` | |
| Other agent tools than Claude Code | `kit/handbook/06-agent-harness.md#portability-to-other-tools` | |
| Which reviewers exist | `kit/handbook/07-review-agents.md#3-the-lens-catalog` | `kit/templates/claude/agents/` |
| Adding a reviewer | `kit/handbook/07-review-agents.md#14-designing-a-new-lens` | `kit/templates/claude/agents/quality-reviewer.md` |
| The reviewer report and verdict line | `kit/handbook/07-review-agents.md#5-the-report-contract` | |
| Running reviewers, fixing, re-running | `kit/handbook/07-review-agents.md#6-orchestration-the-review-loop` | `kit/templates/claude/skills/review-change/SKILL.md` |
| Which findings to fix | `kit/handbook/07-review-agents.md#10-triage-rules` | |
| Writing a skill | `kit/handbook/08-skills.md#6-body-structure` | `kit/templates/claude/skills/_skill-template/SKILL.md` |
| Skill frontmatter and size caps | `kit/handbook/08-skills.md#4-frontmatter` | |
| A skill description that triggers | `kit/handbook/08-skills.md#5-writing-descriptions-that-trigger` | |
| Adopting a third-party skill | `kit/handbook/08-skills.md#15-third-party-skills` | |
| The stage loop, who validates and when | `kit/handbook/09-development-workflow.md#1-the-stage-loop` | `kit/templates/claude/skills/close-stage/SKILL.md` |
| Branches | `kit/handbook/09-development-workflow.md#4-branching` | |
| Commit messages | `kit/handbook/09-development-workflow.md#5-commits` | |
| Pull requests and the pre-PR pass | `kit/handbook/09-development-workflow.md#7-pull-requests` | `kit/templates/claude/skills/pr-review/SKILL.md` |
| The one entry point for commands | `kit/handbook/09-development-workflow.md#8-the-single-entry-script` | |
| Environment variables | `kit/handbook/09-development-workflow.md#9-environment-variables` | `kit/templates/root/env.example` |
| CI | `kit/handbook/09-development-workflow.md#11-ci` | `kit/templates/github/workflows/ci.yml` |
| Releases | `kit/handbook/09-development-workflow.md#12-releases` | `kit/templates/github/workflows/release.yml` |
| Versions and the changelog | `kit/handbook/09-development-workflow.md#6-versioning-and-changelog` | `kit/templates/docs/CHANGELOG.md` |
| Which tests each layer gets | `kit/handbook/10-quality-and-testing.md#1-test-strategy-by-layer` | |
| End-to-end tests | `kit/handbook/10-quality-and-testing.md#4-end-to-end-tests` | |
| Accessibility | `kit/handbook/10-quality-and-testing.md#5-accessibility` | `kit/templates/claude/agents/a11y-reviewer.md` |
| Performance budgets | `kit/handbook/10-quality-and-testing.md#7-measured-budgets` | `kit/templates/claude/agents/performance-reviewer.md` |
| Roles and permission checks | `kit/handbook/11-security-baseline.md#1-authorization` | |
| Secrets | `kit/handbook/11-security-baseline.md#5-secrets-and-environment` | |
| Dependencies and supply chain | `kit/handbook/11-security-baseline.md#7-supply-chain` | |
| What an agent may run or touch | `kit/handbook/11-security-baseline.md#11-agent-safety` | |
| The checklist for a security change | `kit/handbook/11-security-baseline.md#12-the-change-checklist` | `kit/checklists/security-change.md` |
| Design tokens | `kit/handbook/12-design-system.md#3-token-layers` | `kit/templates/docs/DESIGN.md` |
| Themes | `kit/handbook/12-design-system.md#4-theme-swaps-with-data-attributes` | |
| Visual review, what agents can judge | `kit/handbook/12-design-system.md#10-visual-review-agents-vs-humans` | `kit/templates/claude/agents/visual-reviewer.md` |
| Language and writing rules | `kit/handbook/13-writing-and-presentation.md#2-writing-rules-for-generated-text` | |
| The README | `kit/handbook/13-writing-and-presentation.md#7-the-readme-template` | `kit/templates/root/README.md` |
| Why a practice exists | `kit/handbook/01-principles.md`: only the numbered principle that fits | |
| Definition of done | `kit/handbook/03-architecture.md#definition-of-done` | `kit/checklists/definition-of-done.md` |
| A new module | `kit/handbook/03-architecture.md#recipes` | `kit/checklists/new-module.md` |
| Mistakes the kit learned from | `kit/handbook/14-case-studies.md#11-mistakes-worth-learning-from` | |

## Steps

1. **Answer from the section.** Give the rule as the handbook states it, then the reason in one line. Do not add practices the section does not have.
2. **Check the project.** In a project with its own `AGENTS.md`, `docs/RULES.md` or decision log, look for what they say on the topic. Where the project decided otherwise, the project wins: give both and say which holds here. When the project says nothing different, do not mention the check.
3. **Adding a piece** (the user asked for the file, not only the answer): copy the template into the project, fill each `{{PLACEHOLDER}}` from the project's own files (search `kit/templates/placeholders.tsv` for the name when its source is unclear), delete the `TEMPLATE:` comment and what each marker that does not apply covers, then the markers. Link the new file from where the section says it is listed (the root agent file, the review skill). Leave `.tadpole-kit.stamp` as it is: an upgrade sees the new file as the project's own and never overwrites it. The two-file limit is for answers, not for this step.

## Stop conditions

- The handbook has no section on the topic: say so in one line, then answer from general knowledge only if the user wants that, marked as not from the kit.
- The request is a whole project ("set up this repo", "apply the kit"): that is `bootstrap-project`. A project that already has `.tadpole-kit.stamp` and wants the newer kit: that is `upgrade-project`.
- Adding the piece would overwrite an existing file: show the diff and ask.

## Never

- Answer from memory when the table names a section.
- Read a whole chapter, or more than two kit files, for an answer.
- Present a kit recommendation as a rule of the user's project.

## Output

In the language of the question:

- The answer: 8 lines or fewer, or a short table. Shorten a long list from the section and say so.
- **Why**, in one line.
- **Source**: the chapter file and the section heading, for example `handbook/07-review-agents.md`, "14. Designing a new lens"; and the template path when one exists.
- For an added piece: the file written, what was filled in, and what the user must still decide.
