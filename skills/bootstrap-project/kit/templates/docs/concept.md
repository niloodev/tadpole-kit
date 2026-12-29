---
paths:
  - "{{API_DIR}}/**/{{AREA_SLUG}}/**"
  - "{{WEB_DIR}}/modules/{{AREA_SLUG}}/**"
  - "{{SHARED_DIR}}/**/{{AREA_SLUG}}*"
  - "{{E2E_DIR}}/**/{{AREA_SLUG}}*.spec.*"
---
<!-- TEMPLATE: one doc per feature area (rules + implementation + design together). Target: /docs/concepts/{{AREA_SLUG}}.md, plus symlink .claude/rules/{{AREA_SLUG}}.md -> ../../docs/concepts/{{AREA_SLUG}}.md so it loads only when matching files are read. Never use @import here. Add one line to the concept index in AGENTS.md. Delete this comment. -->
# {{AREA_TITLE}}

Concept: {{ONE_SENTENCE}}. Code: `{{CODE_PATHS}}`.

## Rules

- {{RULE}}

## Implementation

- Entry: `{{ENTRY_FILE}}` -> controller `{{CONTROLLER}}` -> model `{{MODEL}}`.
- Events / messages: `{{EVENT}}`.
- Edge cases: {{EDGE_CASES}}.

## Design

- Screens: {{SCREENS}} (design node {{NODE_ID}}).
- States: empty, loading (skeleton), error, offline.

## Decisions

- {{LOCAL_DECISION}} (see decision #{{N}}).
