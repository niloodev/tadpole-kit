<!-- TEMPLATE: design system. Target: /docs/DESIGN.md (always loaded for UI projects). Delete the lines whose marker does not apply (on a heading, the whole section), then the markers. MIN_TARGET is the minimum target size this project sets: this kit suggests 48 px (48 dp on touch screens); WCAG 2.2 AA requires at least 24 by 24 CSS px, so never go below that. Token names are examples: use the form of this project's UI toolkit. Delete this comment. See handbook/12-design-system.md. -->
# Design system

Source: {{DESIGN_SOURCE}}.

## Tokens

Layers: raw palette -> semantic aliases -> theme/domain swap -> utilities. Components use semantic tokens only; raw values are a review finding.

| Token | Value (light / dark) | Use | Contrast note |
|---|---|---|---|
| `--surface-card` | {{VALUE}} | card background | |
| `--text-body` | {{VALUE}} | body text | {{RATIO}}:1 on `--surface-card` |

Motion: `--ease-standard`, `--dur-fast | med | slow`. Respect reduced motion.

## Screen map

(if a design source)

| Design node | Screen / component | Stage |
|---|---|---|
| {{NODE_ID}} | {{SCREEN}} | {{STAGE}} |

## Accessibility (mandatory)

- WCAG 2.2 AA: text 4.5:1, graphics and focus 3:1, in every theme.
- Keyboard reachable, visible focus, logical focus order.
- (if web) Landmarks, one h1, skip link.
- Targets at least {{MIN_TARGET}} (the WCAG 2.2 AA minimum is 24 by 24 CSS px); text scales to 200% without loss.
- Never color alone; charts have a table alternative.

## Robust data

Layouts survive long text, zero, negatives, extremes and empty lists.
(if the project has a component lab) Fixtures live in `{{LAB_ROUTE}}` (excluded from production).

## Skeletons

Every async unit has `X.skeleton` matching the final layout, hidden from assistive technology (on the web, `aria-hidden`).
