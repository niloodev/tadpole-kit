---
name: upgrade-project
description: >-
  Upgrades a project that tadpole-kit bootstrapped to the current kit - reads its stamp, shows what
  changed, refreshes the files nobody edited and proposes a diff for the ones the project changed.
  Use for "upgrade this project to the new tadpole-kit", "atualiza o tadpole-kit neste projeto".
  Do not use on a project without .tadpole-kit.stamp (that is a retrofit, the bootstrap-project
  skill).
license: MIT
---
# Upgrade a bootstrapped project

You bring a project the kit bootstrapped up to the kit installed now, without losing anything the project wrote. The result is one branch with the refreshed files, a diff for every file the project had edited, and an updated stamp.

## Where the kit is

The `kit/` folder next to this file holds the current `templates/` (with `manifest.tsv` and `placeholders.tsv`), `tools/` and `handbook/`. `VERSION` next to this file is the kit's version; `CHANGELOG.md`, when present, lists what each version changed. Every `kit/...` path is relative to this file; call the tools by absolute path. Every other path is in the **target**, the project being upgraded.

## Preconditions

1. The target has `.tadpole-kit.stamp`. Without it the project was not bootstrapped by the kit: stop and offer the retrofit of `bootstrap-project` instead.
2. `git status` is clean. If not, stop and ask the user to commit or stash, so the upgrade is one diff they can read.
3. Run `bash <this skill's folder>/kit/tools/upgrade-plan.sh <target>`. It changes nothing. If it exits with an error, report its message and stop. A plan line that says the file was "written by a kit that did not record its templates" comes from an older stamp: the tool cannot tell whether the template changed, so it plans the file as if it did, and many of those end with no change.
4. With a `CHANGELOG.md` next to this file, read the entries above the stamp's `kit` version: a `BREAKING CHANGE` note is a manual step this upgrade must do or hand to the user.

## Steps

1. **Show the plan** before any change: the summary line and one row per `merge`, `add`, `exists`, `offer`, `deleted` and `retired` line; `refresh` and `keep` as counts. Nothing but `keep`, `exists` and `offer`: say the project is up to date, name the offers in one line and stop. The final gap table (`Action | File | What changed`) comes at the end, when you know which refreshed files really changed.
2. **Ask to go ahead**, unless the user already said to apply or is away. Work on a branch (`chore/kit-upgrade`, or what the project's branching rule says), never on the main branch.
3. **Apply each action:**

| Action | What you do |
|---|---|
| `keep` | Nothing |
| `refresh` | Write the file again from the new template: every value comes from the current file; a marker holds when the stamp's size and conditions say so, or when the current file already has what it covers. Where the current file and the template say the same thing, keep the current wording. A template line the current file lacks: add it when it is new in the kit or clearly applies; when the bootstrap may have dropped it on purpose, leave it out and list it in the report |
| `merge` | Prepare the same result but do **not** write it. Show the diff from the current file to the proposal; the user applies all, part or none of it |
| `add` | Confirm the row's condition still holds, then copy the template as a bootstrap would (`kit/templates/placeholders.tsv` names each value's source) and link it from where its kind is listed in `AGENTS.md`. A path the plan calls a pattern (`AREA_SLUG`, `NNNN`) is one file per item: add none unless the project has the item and lacks its file |
| `exists` | A file is at that path and the stamp does not list it (the project wrote it, or a retrofit kept it): leave it. Offer a diff against the template only when the user asks |
| `offer` | Name these in one line; add one only when the user asks |
| `deleted` | The project removed the file on purpose: leave it out and leave its stamp line, unless the user wants it back. In the files you write, do not name it (a reviewer list, a link) |
| `retired` | The kit no longer has this template: the file stays, its `file` and `base` lines leave the stamp. Say what the changelog names as its replacement |

4. **Settings** (`tools/make-settings.sh` row): generate again with the `--allow` list read from the current `permissions.allow` and the options for the hooks the project has. Never carry over by hand a rule the tool refuses. When the plan calls the settings a `merge`, the generated file is a proposal like any other.
5. **Docs** (`README.md`, `CHANGELOG.md` and everything under `docs/`) hold the project's own content: bring only the structure and the rules the new template adds or rewords. Every line the project wrote stays, and a section the project keeps somewhere else stays there. A control or practice the new template names and the project does not have yet is written as "planned", never as in place.
6. **Record:** one entry in the decision log ("Kit upgraded from X to Y", with what was kept by choice).
7. **Stamp:** for every `refresh` you handled (also one that came out identical), every `merge` the user applied in full and every `add`, set the hash of its `file` line to `-` (for an added file, append `file <template> - <target>`), then run `bash <this skill's folder>/kit/tools/stamp.sh update <target>`. A file the user chose to keep, or applied in part, is not touched in the stamp, so the next upgrade offers its diff again.
8. **Verify:** run the project's checks and `bash <this skill's folder>/kit/tools/verify.sh <target>`. Fix what the upgrade broke; report what was already failing. A stamp warning about files that differ is expected for the files the project edited.
9. **Commit** on the branch following the project's commit rule. Where the rule is to ask and the user is away, leave the changes staged and say so. Never push or merge.

## Stop conditions

- No stamp, a stamp that does not validate, or a working tree with changes: stop as the preconditions say.
- A `merge` is never written without a yes given after you showed its diff. With the user away, leave the file as it is and put the diff in the report. When a refreshed file now disagrees with a file waiting as a merge, say which two and what differs.
- The plan stops because the stamp is from a newer kit: the installed kit is the one to update.
- A breaking note asks for a product or architecture decision: ask, do not decide.

## Never

- Overwrite a file the plan calls `merge` or `exists`, or bring back one it calls `deleted`, without a yes.
- Run `stamp.sh seal` here: it would record every edited file as untouched. Use `update`.
- Drop content the project wrote, in any file.
- Bootstrap again, or change the project's size or conditions without the user saying so.

## Output

In the language of agent replies. When a precondition stopped the run: the reason, what was left untouched and what to ask for instead. Otherwise:

- "Kit X to Y" and the gap table: one row per file that changed or waits for a decision, the unchanged ones as a count.
- What was written (refreshed, added), what waits for a decision (each `merge` with its diff, each `offer`), what was left alone and why.
- Check results: `Step | Result (pass, fail, not run) | Note`, with `verify.sh` and the stamp among them.
- **Needs you**: the diffs to decide, manual steps from breaking notes, and the merge of the upgrade branch.
