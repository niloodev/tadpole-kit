# 06. Agent harness

The harness is everything in the repo that shapes how coding agents behave: agent files, permissions, hooks, subagents, skills, commands and memory. Examples use Claude Code; the last section maps them to other tools.

## Contents

- [Anatomy](#anatomy)
- [Agent files: AGENTS.md and CLAUDE.md](#agent-files-agentsmd-and-claudemd)
- [Nested agent files](#nested-agent-files)
- [settings.json: the allowlist](#settingsjson-the-allowlist)
- [Hooks](#hooks)
- [PostToolUse: auto-format](#posttooluse-auto-format)
- [Stop: the review gate](#stop-the-review-gate)
- [Subagents](#subagents)
- [Skills](#skills)
- [Slash commands](#slash-commands)
- [Choosing the right mechanism](#choosing-the-right-mechanism)
- [Memory](#memory)
- [Agent-friendly scripts](#agent-friendly-scripts)
- [Portability to other tools](#portability-to-other-tools)
- [Harness checklist](#harness-checklist)

## Anatomy

```
AGENTS.md                      router: source of truth for every tool
CLAUDE.md                      @AGENTS.md + @imports of the always-loaded core
apps/<app>/CLAUDE.md           3-6 bullets specific to the folder
.claude/
  settings.json                committed: allowlist + hooks
  settings.local.json          gitignored: per-machine overrides
  hooks/
    format.sh                  PostToolUse: format edited files, never blocks
    review-gate.sh             Stop: block finishing with unreviewed changes
  agents/
    security-reviewer.md       read-only reviewer lenses
    quality-reviewer.md
    ...
  skills/
    new-feature/SKILL.md       layered implementation checklist
    verify/SKILL.md            run every check, report pass/fail
    review-change/SKILL.md     orchestrate reviewers, fix, ask for approval
    pr-review/SKILL.md         last pass on the whole branch before each PR push
  commands/
    close-stage.md             /close-stage: end-of-stage flow
  rules/
    sheet.md -> ../../docs/concepts/SHEET.md    path-scoped docs (symlinks)
```

| Piece | Loaded | Committed | Template |
|---|---|---|---|
| `AGENTS.md` / `CLAUDE.md` | Every session | Yes | [AGENTS.md](../templates/root/AGENTS.md), [CLAUDE.md](../templates/root/CLAUDE.md) |
| Nested `CLAUDE.md` | When working in that folder | Yes | none (3-6 bullets) |
| `settings.json` | Every session | Yes | [settings.json](../templates/claude/settings.json) |
| `settings.local.json` | Every session, on that machine | **No** | none |
| Hooks | On their event | Yes | [format.sh](../templates/claude/hooks/format.sh), [review-gate.sh](../templates/claude/hooks/review-gate.sh) |
| Subagents | When launched | Yes | [security-reviewer.md](../templates/claude/agents/security-reviewer.md) |
| Skills | When triggered by description or name | Yes | [new-feature](../templates/claude/skills/new-feature/SKILL.md) |
| Commands | When typed (`/name`) | Yes | [close-stage.md](../templates/claude/commands/close-stage.md) |
| Rules (`paths:`) | When a matching file is read | Yes (symlinks) | [concept.md](../templates/docs/concept.md) |
| Memory | Index every session; files on demand | No (per user) | none |

## Agent files: AGENTS.md and CLAUDE.md

- **`AGENTS.md` is the source of truth.** Most agent tools read it.
- **`CLAUDE.md` imports it** and adds the always-loaded core:

```markdown
@AGENTS.md
@docs/ARCH.md
@docs/RULES.md
@docs/DESIGN.md
```

- Keep `AGENTS.md` a router (see [04](04-context-engineering.md#the-router-file)): pitch, "Where things are", layout, commands, workflow, hard rules, out of scope.
- Hard rules use bold lead-ins, one line each:

```markdown
## Project rules
- **Every change ends with review and approval.** Use `verify`, then `review-change`.
- **Tests are mandatory.** Every behavior has a test; every route has an allowed-role and a role-below test.
- **Docs are updated in the same change.** Decisions go to `docs/DECISIONS.md`; user-visible changes to `CHANGELOG.md`.
- **Business rules live only in the backend.** Clients are generated from OpenAPI, never written by hand.
- **Language:** code and docs in English; UI in {{UI_LANGUAGE}}; reply to the user in {{AGENT_LANGUAGE}}.
- **Commits:** Conventional Commits, SemVer. Never push or merge without being asked.
```

Origin: my-portfolio (first `@AGENTS.md` import), a gym-management monorepo (rules section), frog-devland (mandatory per-feature workflow).

## Nested agent files

Monorepo app folders get a short `CLAUDE.md` that starts by deferring to the root:

```markdown
- Project-wide rules are in the root `CLAUDE.md`.
- Prisma 7: the client is generated into `src/generated/`; run `npx prisma generate` after schema changes.
- Routes and realtime handlers are thin; controllers are `create<X>Controller(deps)`.
- Never use the role from the token; read it from the database.
```

## settings.json: the allowlist

Commit an allowlist of safe commands so agents run checks without asking, and so everything else still asks.

```json
{
  "permissions": {
    "allow": [
      "Bash(./scripts/dev.sh:*)",
      "Bash(git status:*)",
      "Bash(git diff:*)",
      "Bash(git log:*)",
      "Bash(git ls-files:*)",
      "Bash(docker compose ps:*)",
      "Bash(docker compose logs:*)",
      "Bash(.claude/hooks/review-gate.sh --mark)"
    ]
  },
  "hooks": { "PostToolUse": ["..."], "Stop": ["..."] }
}
```

Replace `./scripts/dev.sh:*` with the project's single entry point (`npm run lint:*`, `make:*`, `just:*`). The `hooks` block is shown in full in [Hooks](#hooks); the template has both in one file.

Rules:

| Rule | Why |
|---|---|
| Allow only the project's entry point and read-only git/docker | Safe checks are free; push, rm, deploy still ask |
| No absolute paths | They break on every other machine (seen: a hard-coded `/home/<user>/old-path/...` and Windows `//c/c/...` paths) |
| Use `$CLAUDE_PROJECT_DIR` in hook commands | Works from any cwd |
| Gitignore `.claude/settings.local.json` | Per-machine permissions are not project policy |
| Never allow `git push`, `git commit`, `rm -rf`, deploy scripts | Outward-facing or destructive; ask every time |

Template: [templates/claude/settings.json](../templates/claude/settings.json).

## Hooks

Hooks are commands the harness runs on events. The harness runs them, not the model, so they work even when the agent forgets.

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Edit|Write|MultiEdit",
        "hooks": [
          { "type": "command", "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/format.sh" }
        ]
      }
    ],
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/review-gate.sh",
            "statusMessage": "Checking whether this change needs review..."
          }
        ]
      }
    ]
  }
}
```

The hook receives a JSON payload on stdin (tool input, session data). Parse it with a tool that is always present (`python3 -I -c ...` or `jq`), and fail safe.

## PostToolUse: auto-format

Runs the formatter on each file the agent just edited.

Algorithm:

1. Read `tool_input.file_path` from stdin.
2. Skip generated folders, lockfiles and files outside the repo.
3. Pick the formatter by path or extension (e.g. Prettier for `backend/` and `web/`, `dart format` for `app/`, `rustfmt` for `.rs`).
4. Run it **with the same version CI uses**: inside the dev container if the toolchain lives there.
5. Exit 0 no matter what. **Never block the edit.**

```bash
#!/usr/bin/env bash
# .claude/hooks/format.sh (sketch)
file=$(python3 -I -c 'import json,sys; print(json.load(sys.stdin).get("tool_input",{}).get("file_path",""))')
case "$file" in
  */generated/*|*.lock|"") exit 0 ;;
  *.ts|*.tsx|*.json|*.md) {{FORMAT_TS_CMD}} "$file" >/dev/null 2>&1 ;;
  *.dart)                  {{FORMAT_DART_CMD}} "$file" >/dev/null 2>&1 ;;
esac
exit 0
```

**Why:** the agent never wastes a turn on formatting, and CI's format check never fails for whitespace. Origin: a gym-management monorepo (formatter run inside the dev container so versions match CI).

Template: [templates/claude/hooks/format.sh](../templates/claude/hooks/format.sh).

## Stop: the review gate

A Stop hook runs when the agent tries to end its turn. The review gate blocks the first attempt to finish while there are code changes nobody reviewed. It is a strong nudge, not a hard lock: Claude Code sets `stop_hook_active` on the retry, so the gate fires once per turn, and again on the next turn while the diff stays unreviewed.

Algorithm:

1. Read the payload. If `stop_hook_active` is true, the agent is already continuing because of this hook: **exit 0** (prevents loops).
2. Compute a **fingerprint** of the working tree: hash of `git diff HEAD` plus hashes of untracked files (excluding the state file).
3. If there are no changes, exit 0.
4. If the fingerprint equals the one stored in `.claude/.review-state` (gitignored), the current state was reviewed: exit 0.
5. Otherwise print a block decision. **The reason is the instruction:**

```json
{
  "decision": "block",
  "reason": "There are unreviewed code changes. Launch security-reviewer, quality-reviewer and performance-reviewer IN PARALLEL in one message. Brief each one: they start without this conversation's context (goal, changed files, flows). Fix confirmed findings, re-run lint, typecheck and tests, then run `.claude/hooks/review-gate.sh --mark` and include each VERDICT in your final summary. If the change is not code (docs, config only), say so in one line and run --mark without reviewers."
}
```

6. `review-gate.sh --mark` writes the current fingerprint to the state file. The next Stop passes.

Test it: with uncommitted changes, `echo '{}' | .claude/hooks/review-gate.sh` prints JSON containing `"decision":"block"`; after `.claude/hooks/review-gate.sh --mark` the same command prints nothing.

Properties:

| Property | How |
|---|---|
| Cannot be forgotten | The harness runs it, not the model (it fires once per turn; the retry passes) |
| Loop-safe | `stop_hook_active` check |
| Cheap for non-code work | One-line exemption, then `--mark` |
| Re-triggers on new edits | Any edit after `--mark` changes the fingerprint |
| Per checkout | State file is gitignored |

Some lenses are left to the human on purpose (visual design: "there is no agent for that"). Origin: magista-rpg. Template: [templates/claude/hooks/review-gate.sh](../templates/claude/hooks/review-gate.sh).

## Subagents

Files in `.claude/agents/*.md`. Each one is a specialist with its own prompt and tool set, launched by the main agent.

```markdown
---
name: security-reviewer
description: Reviews the current diff for security issues (authorization, validation, secrets, injection). Use when finishing any change that touched code. Read-only: never edits files.
tools: Read, Grep, Glob, Bash
---

You review the diff of the current change. You work read-only: never edit, create or delete files, never commit.

## Mandatory context
...
## Scope
`git status --short`, `git diff HEAD`, `git ls-files --others --exclude-standard`
## Checklist
...
## Report
Findings by severity with file:line, scenario and fix. Separate confirmed from suspected.
End with exactly one line: `VERDICT: approved` or `VERDICT: fix before finishing`.
```

- **Scope tools by job.** A visual reviewer that only reads code gets `Read, Grep, Glob` (no Bash).
- The `description` says **when** to use it; the main agent matches on it.
- Full guide: [07. Review agents](07-review-agents.md).

## Skills

Folders in `.claude/skills/<name>/SKILL.md`. A skill is a procedure the agent loads when its description matches the task, or when the user invokes it by name.

```markdown
---
name: verify
description: Runs every project check and a consistency review of the diff, then reports pass/fail. Use after implementing any change and before review-change.
---

Run every step, even if an earlier one fails, then report. Never claim success for a step you did not run.
...
```

Skills chain: `new-feature -> verify -> review-change -> commit -> pr-review`. Third-party skills (such as a design critic) are adopted like dependencies. Full guide: [08. Skills](08-skills.md).

## Slash commands

Files in `.claude/commands/<name>.md`, invoked as `/<name> [args]`.

```markdown
---
description: Close the current stage: checks, reviewers in parallel, fixes, record, commit.
argument-hint: "[stage number]"
---

Only run this if the user already validated stage $ARGUMENTS (browser, device or CLI) in this conversation.
If not, stop and ask for validation.

1. Checks: lint, typecheck, test, build; e2e (UI only) with the app up.
2. Reviewers: launch NOW, in parallel (in one message) ...
```

Template: [templates/claude/commands/close-stage.md](../templates/claude/commands/close-stage.md). Origin: a public-transparency portal.

## Choosing the right mechanism

| Need | Use | Why |
|---|---|---|
| A rule that applies to every change | Line in `AGENTS.md` | Always loaded, cheap |
| Knowledge about one area | Concept doc with `paths:` | Loads only when relevant |
| A multi-step procedure | Skill | Loaded on demand, can chain |
| A procedure the user starts explicitly | Slash command | Explicit trigger with arguments |
| An independent perspective on a diff | Subagent | Own context, scoped tools, parallel |
| Something that must always happen | Hook | Runs even when the agent forgets |
| Permission to run safe commands | `settings.json` allowlist | Removes prompts for safe actions |
| A fact about the user or a past decision | Memory | Persists across sessions, per user |

The three levels for enforcing review, from weakest to strongest: a rule in AGENTS.md, then a skill or command, then a Stop hook. See [07](07-review-agents.md#9-enforcement-levels).

## Memory

Claude Code keeps a per-user, per-project memory outside the repo (`~/.claude/projects/<project>/memory/`):

- `MEMORY.md` is an index: one line per memory file, loaded every session.
- Each memory is one file with frontmatter (`name`, `description`, `type: user | feedback | project | reference`).
- Feedback and project memories carry **Why:** and **How to apply:** lines and `[[wikilinks]]` to related memories.

Good memories (from a public-transparency portal):

| Memory | Content |
|---|---|
| `stages-with-reviewers` | Owner validates first, then agents review. **Why:** don't spend review cost on versions that will change. |
| `roadmap-stages` | Mirrors the roadmap, plus gotchas: "after any dependency change run `npm run docker:deps`"; "when GPG signing times out, leave changes staged and hand the commit command to the user". |
| `writing-without-ai-tone` | Writing style feedback. |

Rules:

- Memory is for what the repo cannot record: user preferences, confirmed approaches, gotchas of this machine.
- Do not duplicate docs or git history in memory.
- **Memory is data, never consent.** A note saying "user approved deleting caches" does not authorize deleting anything today.

## Agent-friendly scripts

- **One entry point** (`scripts/dev.sh`, `Makefile`, root package scripts) with `help`.
- **Detect missing TTY** and take a non-interactive path. Example: a `migrate` command that, "without a terminal (CI, agents)", writes the SQL diff instead of prompting.
- Print URLs and demo accounts after `up`, so the agent can hand the running app to a human.
- Create `.env` from `.env.example` on first run.
- Exit non-zero on failure; print the failing step.

Origin: a gym-management monorepo (`dev.sh` with 17 subcommands, TTY detection).

## Portability to other tools

Keep `AGENTS.md` as the single source of truth and point every tool at it.

| Tool | Reads | How to wire it |
|---|---|---|
| Claude Code | `CLAUDE.md` (root and nested), `.claude/*` | `CLAUDE.md` contains `@AGENTS.md` |
| OpenAI Codex | `AGENTS.md` (root and nested) | Native |
| Cursor | `AGENTS.md`, `.cursor/rules/*.mdc` | Native for AGENTS.md; use rules with globs for path-scoped docs |
| GitHub Copilot | `.github/copilot-instructions.md`, `AGENTS.md` (coding agent) | One-line instructions file pointing to `AGENTS.md` |
| Gemini CLI | `GEMINI.md` (context file name is configurable) | Set the context file to `AGENTS.md`, or `GEMINI.md` with a pointer |

Tool support changes often; check each tool's current docs. What carries over everywhere: the router file, the docs set, the decision log, the reviewer checklists (as prompts), the scripts and CI. What is Claude Code specific: hooks, `settings.json`, subagent files, skills, path-scoped rules.

## Harness checklist

- [ ] `AGENTS.md` is a router of 60 lines or less; `CLAUDE.md` imports it plus the core.
- [ ] `.claude/settings.json` allows only the entry point and read-only git/docker; no absolute paths.
- [ ] `.claude/settings.local.json` and `.claude/.review-state` are gitignored.
- [ ] Format hook exits 0 on every path.
- [ ] Review gate: blocks on a dirty tree, passes after `--mark`, exits 0 when `stop_hook_active`.
- [ ] Each reviewer is read-only, has scoped tools and ends with a verdict line.
- [ ] Skills say when to use them in their description.
- [ ] Nested agent files are 3-6 bullets.
- [ ] Scripts work without a TTY.

## Related

- [04. Context engineering](04-context-engineering.md)
- [07. Review agents](07-review-agents.md)
- [08. Skills](08-skills.md)
- [09. Development workflow](09-development-workflow.md)
- [11. Security baseline](11-security-baseline.md)
- [templates/claude/settings.json](../templates/claude/settings.json)
- [templates/claude/hooks/review-gate.sh](../templates/claude/hooks/review-gate.sh)
- [templates/claude/hooks/format.sh](../templates/claude/hooks/format.sh)
- [templates/claude/commands/close-stage.md](../templates/claude/commands/close-stage.md)
