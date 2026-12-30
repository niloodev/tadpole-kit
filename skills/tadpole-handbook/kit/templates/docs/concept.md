---
paths:
  - "{{AREA_GLOB}}"
  - "{{AREA_TEST_GLOB}}"
---
<!-- TEMPLATE: one doc per feature area (rules + implementation + design together). Target: /docs/concepts/{{AREA_SLUG}}.md, plus symlink .claude/rules/{{AREA_SLUG}}.md -> ../../docs/concepts/{{AREA_SLUG}}.md so it loads only when matching files are read. Never use @import here. Add one line to the concept index in AGENTS.md. The paths list above takes no markers: replace the two example lines with the real globs of this area, one per line, as many as it takes (its code, its contracts, its tests), e.g. "src/billing/**" and "tests/**/billing*". Below, delete the lines whose marker does not apply (on a heading, the whole section), then the markers. Delete this comment. -->
# {{AREA_TITLE}}

Concept: {{ONE_SENTENCE}}. Code: `{{CODE_PATHS}}`.

## Rules

- {{RULE}}

## Implementation

- Entry: `{{ENTRY_FILE}}`, which calls the service `{{SERVICE_FILE}}`.
- (if it stores data) Model: `{{MODEL}}`.
- (if events) Events / messages: `{{EVENT}}`.
- Edge cases: {{EDGE_CASES}}.

## Design

(UI only)

- Screens: {{SCREENS}}.
- (if a design source) Design node: {{NODE_ID}}.
- States: empty, loading (skeleton), error.
- (if networked) Also offline and slow network.

## Decisions

- {{LOCAL_DECISION}} (see decision #{{N}}).
