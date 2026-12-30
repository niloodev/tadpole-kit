# 12. Design system

**Skip this chapter without a UI.** How to go from a written brief to a token-driven design system that agents can follow, and how to keep the implementation faithful to it: prototype as a skill, token layers, adherence lint, skeletons, design-tool mapping, and the visual review split between agents and humans.

## Contents

- [1. Design first, code second](#1-design-first-code-second)
- [2. The prototype package](#2-the-prototype-package)
- [3. Token layers](#3-token-layers)
- [4. Theme swaps with data attributes](#4-theme-swaps-with-data-attributes)
- [5. Components consume tokens only](#5-components-consume-tokens-only)
- [6. Adherence lint](#6-adherence-lint)
- [7. Skeletons, not spinners](#7-skeletons-not-spinners)
- [8. Mapping the design tool to code](#8-mapping-the-design-tool-to-code)
- [9. Accessibility in the design system](#9-accessibility-in-the-design-system)
- [10. Visual review: agents vs humans](#10-visual-review-agents-vs-humans)
- [11. The DESIGN doc](#11-the-design-doc)
- [12. Non-web stacks](#12-non-web-stacks)
- [Related](#related)

---

## 1. Design first, code second

With a design source (a design file, a prototype, a written brief), the order is the table below. When "the agent designs" with no source, steps 1 and 2 shrink to a short brief and a token table written straight into `docs/DESIGN.md`, and the rest holds.

| Order | Output | Why |
|---|---|---|
| 1. Written brief | Voice, audience, vibe, constraints | Everything else derives from it |
| 2. Prototype package | Tokens, component specs, clickable screens | Decisions made cheaply, before code |
| 3. Production tokens | The same tokens, mapped into the stack | The first real screen already looks right |
| 4. Components | Atoms built only from tokens | Consistency is structural, not reviewed in |
| 5. Screens | Organisms and pages | Composition, not styling |

> Origin: vee had a design prototype folder generated from a written brief (no existing code, no design file) before the app was built. Its production tokens map almost one to one from the prototype.

## 2. The prototype package

With a design source that is a prototype: package it as a **skill**, so any agent can generate on-brand UI from it. This section owns the layout; there is no template file, since the package is generated from the brief.

| Part | What it is for |
|---|---|
| `SKILL.md` | Name, description and the "key facts to anchor on": vibe, accents, fonts, voice (such as "no emoji"), icon set. It says: "If the user invokes this skill without other guidance, ask them what they want to build." |
| `readme.md` | The brief: content fundamentals (voice, casing, example copy), visual foundations (color, type ramp, 4 px spacing grid, borders, hover/press/focus, motion), iconography (one set, sizes, stroke), the domain nouns the UI shows |
| `tokens/*.css` | The token source: colors, type, spacing, motion |
| `guidelines/*.card.html` | Spec cards with do and do not |
| `components/<group>/` | Per component: `X.jsx`, `X.d.ts` and `X.prompt.md`, the usage notes for agents |
| `ui_kits/app/index.html` | Every screen, clickable |
| `templates/app-shell/` | Starting point to fork |
| `_adherence.lintrc.json` | Lint that warns on raw hex, raw px and foreign fonts ([section 6](#6-adherence-lint)) |

Why it is worth copying: the design system exists before the code, so the first screens already use tokens; each component carries its usage notes; the lint turns "use tokens" from a request into a check. Origin: vee (`vee-design/`).

## 3. Token layers

Never let components reference raw values. Layer the tokens:

| Layer | Example | Who uses it |
|---|---|---|
| 1. Raw palette | `--brand-green-500: #4ee98a;` | Only layer 2 |
| 2. Semantic aliases | `--surface-card`, `--text-body`, `--border-default`, `--accent` | Components |
| 3. Theme / domain swap | `[data-domain="games"] { --accent: var(--brand-azure-500); }` | Root or section element |
| 4. Utilities | Tailwind `@theme inline` maps aliases to `bg-surface-card`, `text-accent-on` | Markup |
| 5. Custom utilities | `grid-bg`, `scanlines` | Special effects |
| Motion tokens | `--ease-out`, `--dur-fast`, `--dur-med`, `--dur-slow` | Animations |

```css
/* tokens/colors.css */
:root {
  --raw-green-500: #4ee98a;
  --raw-azure-500: #4ea8e9;
  --raw-gray-900: #0d0f12;

  --accent: var(--raw-green-500);
  --accent-soft: color-mix(in oklab, var(--accent) 20%, transparent);
  --surface-app: var(--raw-gray-900);
}
[data-domain="games"] { --accent: var(--raw-azure-500); }
```

Entry stylesheet only imports layers, in order: tokens, theme, base, utilities, animations.

## 4. Theme swaps with data attributes

A `data-*` attribute on a container swaps a whole set of aliases. Components do not know which theme they are in.

| Use | Attribute |
|---|---|
| Light / dark | `data-theme="dark"` (or follow the OS setting) |
| Product domain | `data-domain="media"` / `"games"` |
| High contrast | `data-contrast="high"` |
| Performance mode | `data-perf="low"` (disables heavy effects) |

Desktop apps can follow the OS theme and accent color at runtime with the same alias approach (frog-devland follows the system light/dark theme and accent).

## 5. Components consume tokens only

```ts
// Button.constants.ts
export const BUTTON_VARIANTS: Record<ButtonVariant, string> = {
  primary:   "bg-accent text-accent-on hover:bg-accent-strong",
  secondary: "bg-surface-card text-body border border-default",
  danger:    "bg-danger text-danger-on",
};
```

| Rule | Why |
|---|---|
| Variant maps live in `.constants`, built from token utilities | One place to change; the view stays markup only |
| No raw hex, px or font names in components | Theme swaps and rebrands work automatically |
| Spacing on the grid (4 or 8 px multiples) | Rhythm without review |
| Radii and elevation from tokens | Consistency |

## 6. Adherence lint

Turn "use tokens" from a request into a check.

| Rule | Warns on |
|---|---|
| Raw color | Hex, rgb or hsl literals outside token files: "use a design-system color token via var()" |
| Raw size | px literals outside token files |
| Foreign fonts | Font families not in the type tokens |
| Deep imports | Importing a component's internals instead of its barrel |

Implement with whatever the stack has: an oxlint or ESLint rule set, stylelint, a grep in CI, a custom clippy lint. The visual reviewer also checks these statically.

## 7. Skeletons, not spinners

| Rule | Why |
|---|---|
| Every async view has a skeleton shaped like the final layout | No layout shift; perceived speed |
| Skeleton is part of the unit anatomy (`X.skeleton.tsx`) | It is not forgotten and it changes with the view |
| No loose "Loading..." text or generic spinner | Explicit rule in RULES |
| Skeletons are `aria-hidden`; real status is announced | Screen readers get meaning, not boxes |
| e2e can hold the API to assert the skeleton exists | Presence is tested; visual fidelity is human-checked |

## 8. Mapping the design tool to code

With a design source that has addressable nodes (a design file), keep a map in DESIGN.md or a reference doc. Without one, delete the node map section of the template.

```markdown
| Design node | Screen / component | Code path | Stage |
|---|---|---|---|
| 12:340 | Dashboard | modules/dashboard/components/pages/Dashboard | 2 |
| 12:512 | Button / primary | shared/components/atoms/Button | 0 |
```

Atomic levels in code mirror the design library (atoms, molecules, organisms, pages). See [03](03-architecture.md).

## 9. Accessibility in the design system

| Rule | Where it lives |
|---|---|
| Contrast ratio measured per token pair, written next to the token | DESIGN.md token table ("#64748B on white: 4.48:1, fails AA for body text") |
| Focus ring token, visible on every interactive element | Tokens + base styles |
| Minimum sizes for broad audiences: 14 px text; touch targets at the size set in the project's DESIGN doc (default 48 px / 48 dp) | DESIGN.md rules |
| Chart palette distinguishable without color (patterns, labels) | Chart rules |
| Reduced motion and a performance mode | Motion tokens + `data-perf` |

## 10. Visual review: agents vs humans

| Check | Who | How |
|---|---|---|
| Tokens used, nothing hardcoded | Visual reviewer (static) | Reads diff; no shell, no screenshots |
| Type ramp, radii, grid, motion curves | Visual reviewer (static) | Compares with DESIGN.md |
| Contrast in light and dark | Visual reviewer + a11y e2e | Token table + axe |
| DPI scaling, layout at sizes | Robustness e2e | 320/768/1280 px |
| New components under stress data | A11y reviewer, with a component lab | The lab page ([10](10-quality-and-testing.md#6-robust-data)); without a lab, the stress cases go into component tests |
| Hierarchy, spacing rhythm, UX heuristics, generic "template" look (first pass on taste) | Design critic skill (optional), e.g. [Impeccable](https://impeccable.style) `critique` + `audit` | Main agent runs it after checks, before the human; renders the page and scores it |
| Does it look right, feel right, match the design | **Human** | Runs the app; checklist in `docs/VALIDATE.md` |

The visual reviewer **must end by asking the human to validate visually**, with a short checklist. During autonomous work, those requests accumulate in `docs/VALIDATE.md` (dated sections, `- [ ]` items, superseded items struck through). Template: [`../templates/docs/VALIDATE.md`](../templates/docs/VALIDATE.md).

Why humans: agents cannot reliably judge visual quality from code, and screenshot loops are expensive. Agents check rules; humans check taste.

This is the visual check a UI adds. Human validation itself is not UI only: every stage with observable behavior gets it ([09](09-development-workflow.md#human-validation)).

Where a design critic fits (step 4 of the [stage loop](09-development-workflow.md#1-the-stage-loop)):

| Rule | Why |
|---|---|
| Run it after checks are green, before asking the human | The human's round goes to taste and fit, not to obvious hierarchy or state problems |
| Fix only clear findings; list the debatable ones for the human | The critic proposes, the human decides |
| Its verdict never replaces human validation | A score is not an "ok" |
| `docs/DESIGN.md` wins over the critic's taste | The brief and tokens were decided; a critic suggesting a new palette is a question, not a fix |
| Do not let it rewrite `docs/DESIGN.md` (or create a competing one) without a recorded decision | Impeccable keeps its own `DESIGN.md` and `PRODUCT.md`; one design source per project |
| Commit the critic's shared settings (for Impeccable: `.impeccable/config.json`, `.impeccable/critique/ignore.md`); ignore only the per-machine file (`.impeccable/config.local.json`, in the [snippet](../templates/root/gitignore.snippet)). No blanket ignore of the folder | Everyone's critique uses the same config and ignore list; Impeccable's runtime folders ignore themselves |
| Stop any local server it started before reporting | Same rule as for reviewers: no leftover processes |

## 11. The DESIGN doc

Template: [`../templates/docs/DESIGN.md`](../templates/docs/DESIGN.md). Always loaded in UI projects (keep it within the [DESIGN cap](04-context-engineering.md#context-budget): 150 lines).

| Section | Content |
|---|---|
| Source | With a design source: the design file link or prototype package path. Without one: "designed by the agent" |
| Screen map | Only with a design source: design node, screen or component, stage. Without one the doc has no screen map |
| Tokens | Table: token, value, use, contrast notes |
| Recipes | Card, list row, form field, empty state |
| Charts | Palette, never color alone, table alternative |
| Status badges | States and their tokens |
| Accessibility | Mandatory rules |
| Performance mode | What it disables |
| Skeletons | Rules |

The template carries Source, Tokens, Screen map, Accessibility, Robust data and Skeletons. Add the other rows as sections when the project has them.

## 12. Non-web stacks

| Stack | Token mechanism |
|---|---|
| Desktop (Rust/iced, WinUI, Qt) | A tokens module with constants or a theme struct, following OS theme and accent |
| Mobile (Flutter, SwiftUI, Compose) | `ThemeData` / asset catalogs / `MaterialTheme` with semantic names |
| Terminal UI | A palette module with semantic roles (accent, muted, danger) |

The principle stays: raw values in one place, semantic names in components, a static visual reviewer, human validation.

---

## Related

- [03. Architecture](03-architecture.md): Atomic levels and unit anatomy
- [07. Review agents](07-review-agents.md): the visual and a11y lenses
- [08. Skills](08-skills.md): prototype packaged as a skill, third-party skills (design critic)
- [09. Development workflow](09-development-workflow.md): where the design critique sits in the stage loop
- [10. Quality and testing](10-quality-and-testing.md): accessibility and robustness checks
- Templates: [DESIGN.md](../templates/docs/DESIGN.md), [VALIDATE.md](../templates/docs/VALIDATE.md), [visual reviewer](../templates/claude/agents/visual-reviewer.md), [a11y reviewer](../templates/claude/agents/a11y-reviewer.md)
