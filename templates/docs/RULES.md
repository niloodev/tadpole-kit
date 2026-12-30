<!-- TEMPLATE: terse code and writing rules. Target: /docs/RULES.md (always loaded, keep under 40 lines, see handbook/04 context budget). Keep 10 to 15 rules. Delete the rules whose marker does not apply, then the markers; in rules that list languages, keep only this project's. Delete this comment. -->
# Rules

1. Language: identifiers and commits in {{CODE_LANGUAGE}}; docs in {{DOCS_LANGUAGE}}; agent replies in {{AGENT_LANGUAGE}}.
2. (UI only) UI text in {{UI_LANGUAGE}}.
3. No code comments. Only doc comments (JSDoc, `///`, docstrings) on public API, 1 to 3 lines.
4. Self-explanatory names over comments. No abbreviations except well-known ones.
5. Never use the em dash character in generated text (UI, docs, commits, reports).
6. No untyped or unchecked escape hatches (TS: `any`; Python: untyped `Any`; Go: bare `interface{}` in APIs; Rust: `unsafe` blocks without a safety comment, `unwrap` outside tests). Types come from the schema.
7. In source code, import a unit only through its public surface, never a deep path (TS: named exports, through aliases and barrels; Python: the names in `__all__`; Go: exported identifiers of the package; Rust: `pub use` in `lib.rs`). A file whose shape a tool dictates, such as a config file with a default export, is exempt.
8. Import order: standard library or platform, external, internal, relative, types. Where the formatter orders imports, its order wins.
9. One responsibility per file. A unit starts as a file and becomes a folder when it grows (see `docs/ARCH.md`).
10. Never log tokens, passwords or personal data. No secrets in the repository.
11. (if env vars) Secrets and config come only from the environment (`.env` locally).
12. (if roles) Every new route or command declares who can use it (see `docs/API.md`; without one, the roles table of `docs/DOMAIN.md`).
13. (UI only) Loading states use skeletons shaped like the final layout. No loose "Loading..." or spinners.
14. (if contracts/generated code) Generated files are never edited by hand: regenerate with `{{GENERATE_CMD}}`.
