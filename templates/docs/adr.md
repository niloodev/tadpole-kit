<!-- TEMPLATE: Architecture Decision Record for decisions that need measurement or a risk table. Target: /docs/adr/NNNN-slug.md, linked from docs/DECISIONS.md. Delete this comment. -->
# {{NNNN}}. {{TITLE}}

Status: **{{STATUS}}** (proposed, accepted or superseded by NNNN) · {{DATE}}

## Decision

{{WHAT_WE_DECIDED}}

## Measurement

| Metric | Target | Measured ({{MILESTONE}}) |
|---|---|---|
| {{METRIC}} | {{TARGET}} | {{VALUE}} |

Measured with `{{MEASURE_SCRIPT}}`.

## Why

- {{REASON}}

## Risks

| Risk | Mitigation |
|---|---|
| {{RISK}} | {{MITIGATION}} |

## Exceptions

| Banned pattern | Allowed here because | Bound |
|---|---|---|
| {{BANNED_PATTERN}} (e.g. polling) | {{REASON}} | {{BOUND}} (e.g. 1 s tick, only while visible) |

## Before / now (for pivots)

| Before | Now |
|---|---|
| {{OLD}} | {{NEW}} |

Removed (deleted, not disabled): {{LIST}}.
