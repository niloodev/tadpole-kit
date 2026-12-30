# 13. Writing and presentation

Rules for text written by people and agents (code, docs, commits, UI) and how a project presents itself publicly: README template, GitHub description pattern, profile conventions.

## Contents

- [1. Language policy](#1-language-policy)
- [2. Writing rules for generated text](#2-writing-rules-for-generated-text)
- [3. Code comments](#3-code-comments)
- [4. Docs style](#4-docs-style)
- [5. Commit and PR text](#5-commit-and-pr-text)
- [6. Agent reports](#6-agent-reports)
- [7. The README template](#7-the-readme-template)
- [8. The GitHub description pattern](#8-the-github-description-pattern)
- [9. Self-documenting maintenance comments](#9-self-documenting-maintenance-comments)
- [Related](#related)

---

## 1. Language policy

Decide on day one, write it in the root agent file, and never leave it implicit.

| Text | Typical choice | Why |
|---|---|---|
| Identifiers (code) | English | Ecosystem, libraries and search all use English |
| UI text | The users' language | It is for them |
| Error catalogs | The users' language | Shown in the UI |
| Agent docs (ARCH, RULES, concepts) | The team's working language | Read most often by the team and its agents |
| README | English for public repos | Widest audience |
| Commits | One language for the whole repo | Consistent `git log` |
| Agent responses | The team's language ("Answer in {{LANGUAGE}}") | Comfort and speed |

Example line for the root agent file:

```markdown
- Language: identifiers in English; UI and error messages in {{UI_LANGUAGE}};
  docs in {{DOCS_LANGUAGE}}; commits in {{COMMIT_LANGUAGE}}. Answer in {{CHAT_LANGUAGE}}.
```

## 2. Writing rules for generated text

These go into `docs/RULES.md` and apply to UI copy, docs, commits and agent reports.

| Rule | Why |
|---|---|
| **Never use the em dash** (the long dash). Use commas, colons, parentheses or periods | It is the most visible marker of AI-written prose |
| Avoid AI patterns: no "delve", no "it is important to note", no closing summaries that repeat the text, no triplet lists for rhythm | Text should read like a person wrote it |
| Short sentences, concrete nouns, active voice | Faster to read, harder to misread |
| Numbers and paths over adjectives | "Under 200 MB idle" beats "lightweight" |
| No marketing words in docs | Docs describe; README may pitch, briefly |
| Never mention competitors in product copy (when that is a business rule) | Write it in RULES if it applies |
| No promises the system cannot keep | The domain reviewer checks wording |

> Origin: "Never use em dashes in generated text (UI, docs, commit messages)" appears in the rules of vee, magista-rpg and a public-transparency portal.

## 3. Code comments

| Rule | Why |
|---|---|
| **No comments in code**, except doc comments (JSDoc, TSDoc, rustdoc `///`, docstrings) | Names and structure should explain the code; comments drift |
| Doc comments are 1 to 3 lines on public items | Enough for hover help, not an essay |
| Prefer self-explanatory names over a comment | `isEligibleForRefund` instead of `// check refund` |
| Required exception comments are allowed and enforced | `// SAFETY:` above every unsafe block |
| Tool or helper modules may carry fuller doc comments | They are used from many places |
| A comment that lies is a finding | The quality reviewer flags it |

## 4. Docs style

| Rule | Why |
|---|---|
| Bullets and tables, not paragraphs | Scannable by humans, cheap for agents |
| One topic per file, one home per fact | No duplication (see [04](04-context-engineering.md)) |
| Point, do not repeat ("details in `x/SUMMARY.md`") | Changes happen in one place |
| Size caps, listed in the [context budget](04-context-engineering.md#context-budget) | Caps force editing |
| Wide tables become lists when they get hard to read | Readability beats format purity |
| Updated in the same change as the code | Stale docs are worse than none |

## 5. Commit and PR text

- Conventional Commits subject, imperative, no period.
- Body as bullets by layer.
- A `Docs:` line listing docs touched.
- An agent co-author trailer only when the project's commit rule asks for one. It is the project's policy, default off.
- No em dashes.

Full examples in [09. Development workflow](09-development-workflow.md#5-commits).

## 6. Agent reports

Reviewer and skill outputs follow the same writing rules, plus:

| Rule | Example |
|---|---|
| Fixed shape | Severity, `file:line`, problem, fix |
| Explicit "no findings" string | "No findings. Checked: route guards, schemas, env." |
| Machine-greppable last line | `VERDICT: approved` |
| Separate confirmed from suspected | So triage is fast |
| Word cap | Around 800 words |

## 7. The README template

A README is for humans. It is consistent across projects so readers know where to look. Template file: [`../templates/root/README.md`](../templates/root/README.md).

Structure:

| Section | Content |
|---|---|
| Header (centered) | Logo or banner image (`<picture>` with dark and light variants if you have them), or an `<h1>` with the name |
| Pitch (centered `<h4>`) | One sentence on what it is, ending with the core tech as links ("built with X and Y") |
| Nav (centered) | Anchor links separated by `•` |
| About | Feature bullets, each with a **bold key phrase** |
| Setup | Prerequisites, then "Run (`cmd`) to ...", a URL table if several services |
| Production | Build and deploy steps |
| Environment | Variable table (Variable, Default, Purpose) when relevant |
| Testing | Commands per test type |
| Architecture | Short tree plus 3 to 5 rules, link to ARCH |
| Tools | Grouped by `#####` headings, each item `- [Name](url) (role)` |
| Author | Signature, license line, feedback line |

Skeleton (swap `{{AUTHOR_HANDLE}}` and `{{AUTHOR_NAME}}` for your own):

````markdown
<h1 align="center">
  <img src="./public/logo.png" alt="{{PROJECT_NAME}}" width="120" /><br/>
  {{PROJECT_NAME}}
</h1>

<h4 align="center">{{ONE_SENTENCE_PITCH}}, built with <a href="{{TECH_1_URL}}">{{TECH_1}}</a> and <a href="{{TECH_2_URL}}">{{TECH_2}}</a>.</h4>

<p align="center">
  <a href="#about">About</a> •
  <a href="#setup">Setup</a> •
  <a href="#production">Production</a> •
  <a href="#architecture">Architecture</a> •
  <a href="#tools">Tools</a> •
  <a href="#author">Author</a>
</p>

## About

- **{{KEY_PHRASE_1}}**: {{FEATURE_1}}.
- **{{KEY_PHRASE_2}}**: {{FEATURE_2}}.

## Setup

Requires {{PREREQUISITES}}.

- Run (`{{SETUP_CMD}}`) to install dependencies and create `.env` from `.env.example`.
- Run (`{{DEV_CMD}}`) to start the app at http://localhost:{{PORT}}.

## Production

- Run (`{{BUILD_CMD}}`) to build.
- {{DEPLOY_NOTES}}

## Architecture

```text
{{SHORT_TREE}}
```

- {{RULE_1}}
- More in [`docs/ARCH.md`](./docs/ARCH.md).

## Tools

##### Core ones.

- [{{TOOL}}]({{URL}}) ({{ROLE}})

##### Data.

- [{{TOOL}}]({{URL}}) ({{ROLE}})

##### Testing.

- [{{TOOL}}]({{URL}}) ({{ROLE}})

##### Code formatter, and other environment development tools.

- [{{TOOL}}]({{URL}}) ({{ROLE}})

## Author

- **made by {{AUTHOR_HANDLE}} | {{AUTHOR_NAME}}**
- Distributed under the **MIT** license. See `LICENSE` for more information.
- **ANY TIPS OR FEEDBACK IS HIGHLY APPRECIATED! 🐸**

---
````

Notes:

- No badges by default. Add them only if they carry information (CI status for a library).
- First person is fine for personal projects.
- The README lists the agent setup as a dev tool ("Claude Code review agents") when it is part of how the project is built.
- The README must match reality: if it says a hook runs tests, the hook must run tests. The docs reviewer checks this.

> Origin: the same template appears in frog-devland, magista-rpg, vee, blocari-cms, my-portfolio and both private projects.

## 8. The GitHub description pattern

```text
<What it is, one sentence.> ~ <stack joined with &, + and commas>
```

| Part | Rule |
|---|---|
| Before `~` | What it is and for whom, one sentence, ends with a period |
| After `~` | The stack and notable traits. Pair related tech with `&` ("Next 16 & React 19"), add test or infra with `+` ("Docker + Vitest & Playwright"), separate groups with commas |
| Traits | Measurable claims fit well ("event-driven (no polling), under 200 MB idle") |
| Architecture tag | Name it when it is a selling point ("Atomic Design") |

Examples:

```text
Floating desktop islands for Windows 11 developers: system, WSL, Docker, Android emulators, projects and PC cleanup. ~ Rust 2024 & iced 0.14 (wgpu on DX12 + DirectComposition), Win32/WinRT via windows-rs, Fluent design tokens following the system theme and accent, event-driven (no polling), under 200 MB idle.

Self-hosted real-time tabletop app with character sheets, server-side dice rolls and a WebGL battle map. ~ Next 16 & React 19 with Tailwind v4 and Zustand, Express 5 & Socket.IO with Prisma and PostgreSQL, PixiJS, shared Zod contracts, Docker + Vitest & Playwright with axe.

Local-first desktop app to track and journal your media & games library, with a retro CRT aesthetic. ~ Tauri v2 & Next.js static export with React 19, Tailwind v4 token-driven design system, Atomic Design architecture, TypeScript strict.
```

## 9. Self-documenting maintenance comments

Files that are not code but get edited by hand (profile READMEs, example configs, compose files) carry short instructions for the next editor, person or agent.

```html
<!-- HOW TO ADD A STACK: copy one <img> line below, change the icon id and alt text. -->
```

```toml
# Hot-reload: save this file and the app applies it.
# Copy to config.toml on first run. Values here are examples, not defaults.
```

Why: the next edit is safe without reading the whole repo.

> Origin: the niloodev profile README (HTML comments as maintainer instructions), frog-devland example configs.

---

## Related

- [04. Context engineering](04-context-engineering.md): terse docs as token economy
- [05. Documentation system](05-documentation-system.md): which docs exist
- [09. Development workflow](09-development-workflow.md): commit format
- [14. Case studies](14-case-studies.md): how the README template evolved
- Templates: [README](../templates/root/README.md), [docs reviewer](../templates/claude/agents/docs-reviewer.md)
