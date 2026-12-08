<!-- TEMPLATE: design system. Target: /docs/DESIGN.md (always loaded for UI projects). Delete sections that do not apply; delete this comment. See handbook/12-design-system.md. -->
# Design system

Source: {{DESIGN_SOURCE}} (Figma file, prototype package or written brief).

## Tokens

Layers: raw palette -> semantic aliases -> theme/domain swap -> utilities. Components use semantic tokens only; raw values are a review finding.

| Token | Value (light / dark) | Use | Contrast note |
|---|---|---|---|
| `--surface-card` | {{VALUE}} | card background | |
| `--text-body` | {{VALUE}} | body text | {{RATIO}}:1 on `--surface-card` |

Motion: `--ease-standard`, `--dur-fast | med | slow`. Respect reduced motion.

## Screen map

| Design node | Screen / component | Stage |
|---|---|---|
| {{NODE_ID}} | {{SCREEN}} | {{STAGE}} |

## Accessibility (mandatory)

- WCAG 2.2 AA: text 4.5:1, graphics and focus 3:1, in every theme.
- Keyboard reachable, visible focus, landmarks, one h1, skip link.
- Targets at least {{MIN_TARGET}} (48 px / 48 dp for touch); text scales to 200% without loss.
- Never color alone; charts have a table alternative.

## Robust data

Layouts survive long text, zero, negatives, extremes and empty lists. Fixtures live in `{{LAB_ROUTE}}` (excluded from production).

## Skeletons

Every async unit has `X.skeleton` matching the final layout, marked `aria-hidden`.
