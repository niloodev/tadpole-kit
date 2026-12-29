# Checklist: add a module, feature or package

Rationale: [handbook/03-architecture.md](../handbook/03-architecture.md) and [handbook/04-context-engineering.md](../handbook/04-context-engineering.md).

- [ ] Folder created in the right layer (`modules/<feature>/`, `crates/modules/<x>/`, `packages/<x>/`)
- [ ] Feature anatomy: `components/`, `services/`, `store/` (only what exists), plus `<feature>.config`, `.constants`, `.types` at the root
- [ ] Registered where modules are discovered (registry, router, workspace members)
- [ ] Public surface only through the barrel / public API
- [ ] `SUMMARY.md` (at most 40 lines) for packages or crates, from [templates/docs/module-SUMMARY.md](../templates/docs/module-SUMMARY.md)
- [ ] Concept doc `docs/concepts/<AREA>.md` with `paths:` globs, from [templates/docs/concept.md](../templates/docs/concept.md)
- [ ] Symlink `.claude/rules/<area>.md -> ../../docs/concepts/<AREA>.md`
- [ ] One line in the concept index of `AGENTS.md` (keywords + code paths)
- [ ] One line in the module index (`MODULES.md` or ARCH) with status
- [ ] Boundary rules updated if the module adds a new allowed dependency
- [ ] Tests next to the units; reviewers run at the end
