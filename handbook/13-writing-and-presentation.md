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

This section owns the comment rules; other chapters link here.

| Rule | Why |
|---|---|
| **No comments in code**, except doc comments (JSDoc, TSDoc, rustdoc `///`, docstrings) | Names and structure should explain the code; comments drift |
| Doc comments are 1 to 3 lines on public items | Enough for hover help, not an essay |
| Prefer self-explanatory names over a comment | `isEligibleForRefund` instead of `// check refund` |
| Required exception comments are allowed and enforced | `// SAFETY:` above every unsafe block |
| Tool or helper modules, and the public API of a library, may carry fuller doc comments | They are used from many places |
| A comment that lies is a finding | The quality reviewer flags it |

## 4. Docs style

The rules for docs (one fact in one place, tables over prose, caps, same commit as the code) are owned by [05, rules for every doc](05-documentation-system.md#rules-for-every-doc); the do and do-not pairs that save tokens by [04, writing for tokens](04-context-engineering.md#writing-for-tokens). The [writing rules](#2-writing-rules-for-generated-text) above apply to docs as to any other text.

## 5. Commit and PR text

Format, types, body and trailer rules are owned by [09, commits](09-development-workflow.md#5-commits) and [09, pull requests](09-development-workflow.md#7-pull-requests). The writing style on top of them:

- Say what changed for the user or the caller, then how. "Duplicate a plan for another member", not "update PlanService".
- Imperative subject, concrete nouns, no adjectives ("improve", "better", "various").
- The [writing rules](#2-writing-rules-for-generated-text) apply: no em dashes, no AI patterns, no closing summary.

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

A README is for humans. It is consistent across projects so readers know where to look. The template file is the source: [`../templates/root/README.md`](../templates/root/README.md). Copy it, fill it, and delete the sections and lines whose marker does not apply.

| Section | What it is for | Deleted when |
|---|---|---|
| Logo (centered) | Image above the name | There is no logo |
| Name and pitch (centered) | One sentence on what it is, ending with the core tech as links ("built with X and Y") | Never |
| Nav (centered) | Anchor links separated by `•` | Never; drop the links of deleted sections |
| About | Feature bullets, each with a **bold key phrase** | Never |
| Setup | Requirements, the install command when users install it, the commands to work on the code, how to run the tests and list the commands; a Services URL table | Never. The install line goes when nobody installs it; the help line when the entry point has no help command; Services without the `services` condition (no local database or service) |
| Usage | How its users run it themselves: a command, an import, a first call | People open it in a browser (a hosted product, a single-page app, a static site) |
| Production | One or two lines on how it reaches its users (hosting, a registry, release binaries); the rest lives in `docs/DEPLOY.md` | The `deployed` condition does not hold |
| Architecture | Short tree plus 2 to 5 rules, link to ARCH | Never; two lines are enough at size S |
| Tools | Grouped by `#####` headings, each item `- [Name](url) (role)` | A group with no tool (no "Data" group when it stores no data) |
| Author | Signature and license line | With the handle unknown the author line is the name alone; the license line goes with no license chosen; the whole section, and its nav link, without an author and a license |

**At bootstrap** little works yet. The README says so:

| Part | At bootstrap |
|---|---|
| About | What exists today (the skeleton, the checks, the docs) and, under a "Planned" lead-in, what the roadmap or Next list promises. Never a planned feature in the present tense |
| Setup | Only commands that run today |
| Usage | The command or call that works today, even if it only prints help; what is only planned is said as planned |
| Install and Production | An install or publish command that does not exist yet (the repository or the registry entry is not there): write the command the project will have and say it is not published yet. This is the one statement of the rule; the templates and `placeholders.tsv` repeat it word for word |

Notes:

- No badges by default. Add them only if they carry information (CI status for a library).
- First person is fine for personal projects.
- At sizes M and L the README lists the agent setup as a dev tool ("Claude Code review agents"). At S it does not.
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
