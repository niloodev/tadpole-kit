<!-- TEMPLATE: terse code and writing rules. Target: /docs/RULES.md (always loaded, keep under 40 lines, see handbook/04 context budget). Rules marked (TS), (UI only) or (if ...) are stack-specific: delete or replace them with the language-native equivalent. Delete this comment. -->
# Rules

1. Language: identifiers and commits in {{CODE_LANGUAGE}}; docs in {{DOCS_LANGUAGE}}; (UI only) UI text in {{UI_LANGUAGE}}; agent replies in {{AGENT_LANGUAGE}}.
2. No code comments. Only doc comments (JSDoc, `///`, docstrings) on public API, 1 to 3 lines.
3. Self-explanatory names over comments. No abbreviations except well-known ones.
4. Never use the em dash character in generated text (UI, docs, commits, reports).
5. No untyped or unchecked escape hatches (TS: `any`; Python: untyped `Any`; Go: bare `interface{}` in APIs; Rust: `unsafe` blocks without a safety comment, `unwrap` outside tests). Types come from the schema.
6. (if the language has module barrels) Named exports only. Imports through aliases and barrels, never deep paths. Otherwise: import only a package's public surface (Go: exported identifiers of the package; Rust: `pub use` in `lib.rs`).
7. Import order: platform, external, internal alias, relative, types.
8. One responsibility per file. A unit starts as a folder.
9. Never log tokens, passwords or personal data. (if env vars) Secrets only in `.env`.
10. (if roles) Every new route or command declares who can use it (see `docs/API.md`; without one, the roles table of `docs/DOMAIN.md`).
11. (UI only) Loading states use skeletons shaped like the final layout. No loose "Loading..." or spinners.
12. Generated files are never edited by hand: regenerate with `{{GENERATE_CMD}}`.
