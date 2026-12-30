## What changes for a project that uses the kit

<!-- One or two lines in user terms. "Nothing" is a fine answer for docs, tests and tooling. -->

## Checks

- [ ] Title follows Conventional Commits, and its type says what users get (see CONTRIBUTING.md)
- [ ] `bash scripts/check-docs.sh`, `bash scripts/check-manifest.sh` and `bash scripts/count.sh --check` pass
- [ ] `bash tests/verify.test.sh`, `tests/tools.test.sh` and `tests/hooks.test.sh` pass
- [ ] `skills/` is untouched (it is rebuilt at release)
- [ ] A template added, removed or renamed has its manifest row and placeholder rows updated
- [ ] A decision was taken: it is a new row in `docs/DECISIONS.md`
