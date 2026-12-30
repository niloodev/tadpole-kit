#!/usr/bin/env bash
# Tests tools/make-settings.sh, tools/stamp.sh, tools/upgrade-plan.sh and scripts/check-manifest.sh.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
failed=0
ok() { echo "ok    $1"; }
no() { echo "FAIL  $1"; failed=1; }
t() { name="$1"; shift; if "$@" >/dev/null 2>&1; then ok "$name"; else no "$name"; fi; }
tn() { name="$1"; shift; if "$@" >/dev/null 2>&1; then no "$name"; else ok "$name"; fi; }

valid_json() { # file
  if command -v python3 >/dev/null 2>&1 && python3 -c 'import json' >/dev/null 2>&1; then
    python3 -c 'import json,sys; json.load(open(sys.argv[1]))' "$1"
  elif command -v jq >/dev/null 2>&1; then jq empty "$1"
  elif command -v node >/dev/null 2>&1; then node -e 'JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"))' "$1"
  else grep -q '^}$' "$1"; fi
}

MS="$ROOT/tools/make-settings.sh"
i=0
for opts in "" "--format-hook" "--gate" "--services" "--format-hook --gate" "--format-hook --gate --services"; do
  i=$((i + 1))
  # shellcheck disable=SC2086
  bash "$MS" --allow "./scripts/dev.sh lint" --allow 'npm run "quoted"' $opts > "$WORK/s$i.json" 2>/dev/null
  t "settings are valid JSON with [$opts]" valid_json "$WORK/s$i.json"
done
bash "$MS" --allow "cargo test" > "$WORK/plain.json"
t "an allowed command is an exact rule" grep -qF '"Bash(cargo test)"' "$WORK/plain.json"
tn "an allowed command takes no free arguments" grep -qF '"Bash(cargo test:*)"' "$WORK/plain.json"
bash "$MS" --allow-args "cargo test" > "$WORK/args.json"
t "allow-args makes a prefix rule" grep -qF '"Bash(cargo test:*)"' "$WORK/args.json"
bash "$MS" --services > "$WORK/services.json"
t "services allow read-only docker" grep -qF '"Bash(docker compose logs:*)"' "$WORK/services.json"
bash "$MS" --gate > "$WORK/gateonly.json"
tn "the gate alone does not wire the format hook" grep -q 'format.sh' "$WORK/gateonly.json"
t "read-only git is always allowed" grep -qF '"Bash(git diff:*)"' "$WORK/plain.json"
tn "no hooks unless asked" grep -q '"hooks"' "$WORK/plain.json"
tn "no docker unless asked" grep -q 'docker' "$WORK/plain.json"
tn "gate mark not allowed unless the gate is installed" grep -q 'review-gate' "$WORK/plain.json"
t "env file is denied" grep -qF '"Read(./.env)"' "$WORK/plain.json"
bash "$MS" --format-hook --gate > "$WORK/hooks.json"
t "format hook runs through bash" grep -qF 'bash \"$CLAUDE_PROJECT_DIR/.claude/hooks/format.sh\"' "$WORK/hooks.json"
t "gate runs through bash" grep -qF 'bash \"$CLAUDE_PROJECT_DIR/.claude/hooks/review-gate.sh\"' "$WORK/hooks.json"
t "gate mark is allowed with the gate" grep -qF 'review-gate.sh --mark' "$WORK/hooks.json"
t "the gate takes its baseline at session start" grep -qF 'review-gate.sh\" --baseline' "$WORK/hooks.json"
t "and only on startup, not on resume or compaction" sh -c "grep -A2 '\"SessionStart\"' '$WORK/hooks.json' | grep -qF '\"matcher\": \"startup\"'"
tn "no session hook without the gate" grep -q 'SessionStart' "$WORK/plain.json"
for danger in "./scripts/dev.sh deploy" "./scripts/dev.sh Deploy" "npm publish" "npm run release" "./scripts/dev.sh migrate" \
  "make reset" "./scripts/dev.sh prod:up" "npm run db:drop" "git push" "git commit" "rm -rf build" "sudo make" "bash run.sh" \
  "terraform apply" "kubectl delete pod" "--gate"; do
  tn "refuses to allow: $danger" bash "$MS" --allow "$danger"
done
for fine in "./scripts/dev.sh lint" "./scripts/dev.sh preset" "npm run reproduce" "pnpm product-test" "cargo test --release" "make lint"; do
  t "accepts: $fine" bash "$MS" --allow "$fine"
done
for loose in "make test" "just test" "npm run test" "./scripts/dev.sh test"; do
  tn "refuses free arguments for: $loose" bash "$MS" --allow-args "$loose"
done
tn "allow with no command is an error" bash "$MS" --allow
tn "a control character in a command is refused" bash "$MS" --allow "$(printf 'make\tlint')"
tn "unknown option is an error" bash "$MS" --everything

ST="$ROOT/tools/stamp.sh"
P="$WORK/p"
project() {
  rm -rf "$P"; mkdir -p "$P/docs" "$P/my docs"
  printf '# Demo\n' > "$P/AGENTS.md"; printf '# Rules\n' > "$P/docs/RULES.md"; printf '# Notes\n' > "$P/my docs/NOTES.md"
  printf 'schema 1\nsize M\nwhen ui\nwhen docs-heavy\nset MAIN_BRANCH main\nset ENTRY_POINT npm run\nfile root/AGENTS.template.md - AGENTS.md\nfile docs/RULES.md - docs/RULES.md\nfile docs/concept.md - my docs/NOTES.md\n' > "$P/.tadpole-kit.stamp"
}
project
t "seal completes a draft" bash "$ST" seal "$P"
t "sealed stamp has a kit line" grep -q '^kit ' "$P/.tadpole-kit.stamp"
t "sealed stamp has a date line" grep -qE '^date [0-9]{4}-[0-9]{2}-[0-9]{2}$' "$P/.tadpole-kit.stamp"
t "every file line has a hash" test "$(grep -cE '^file [^ ]+ [0-9a-f]{40} ' "$P/.tadpole-kit.stamp")" = "3"
t "a target with a space keeps its path" grep -q ' my docs/NOTES.md$' "$P/.tadpole-kit.stamp"
t "values with spaces survive" grep -qx 'set ENTRY_POINT npm run' "$P/.tadpole-kit.stamp"
t "check passes on a sealed stamp" bash "$ST" check "$P"
t "sealing twice is stable" sh -c "cp '$P/.tadpole-kit.stamp' '$WORK/a' && bash '$ST' seal '$P' && grep -v '^date ' '$WORK/a' > '$WORK/a1' && grep -v '^date ' '$P/.tadpole-kit.stamp' > '$WORK/b1' && cmp -s '$WORK/a1' '$WORK/b1'"
out="$(bash "$ST" check "$P")"
t "untouched files are reported as same" sh -c "printf '%s' \"\$1\" | grep -q '^same     AGENTS.md'" _ "$out"
echo "edited by hand" >> "$P/docs/RULES.md"; rm "$P/my docs/NOTES.md"
out="$(bash "$ST" check "$P")"
t "an edited file is reported" sh -c "printf '%s' \"\$1\" | grep -q '^edited   docs/RULES.md'" _ "$out"
t "a deleted file is reported" sh -c "printf '%s' \"\$1\" | grep -q '^missing  my docs/NOTES.md'" _ "$out"
project; tn "check refuses a draft" bash "$ST" check "$P"
project; echo "file docs/API.md - docs/API.md" >> "$P/.tadpole-kit.stamp"
tn "seal fails when a listed file does not exist" bash "$ST" seal "$P"
project; echo "size XL" >> "$P/.tadpole-kit.stamp"; tn "bad size is rejected" bash "$ST" seal "$P"
project; echo "anything else" >> "$P/.tadpole-kit.stamp"; tn "unknown line is rejected" bash "$ST" seal "$P"
project; echo "outside" > "$WORK/outside.md"; echo "file root/README.md - ../outside.md" >> "$P/.tadpole-kit.stamp"; tn "target outside the project is rejected" bash "$ST" seal "$P"
project; echo "file root/README.md - $WORK/outside.md" >> "$P/.tadpole-kit.stamp"; tn "absolute target is rejected" bash "$ST" seal "$P"
project; printf '# v\n' > "$P/docs/v1..2.md"; echo "file docs/API.md - docs/v1..2.md" >> "$P/.tadpole-kit.stamp"; t "two dots inside a file name are fine" bash "$ST" seal "$P"
project; echo "schema 1" >> "$P/.tadpole-kit.stamp"; tn "schema twice is rejected" bash "$ST" seal "$P"
project; echo "size L" >> "$P/.tadpole-kit.stamp"; tn "size twice is rejected" bash "$ST" seal "$P"
project; echo "file root/AGENTS.template.md - AGENTS.md" >> "$P/.tadpole-kit.stamp"; tn "a target listed twice is rejected" bash "$ST" seal "$P"
project; echo "schema 2" > "$P/.tadpole-kit.stamp"; tn "unknown schema is rejected" bash "$ST" seal "$P"
project; echo "when Not-Lower" >> "$P/.tadpole-kit.stamp"; tn "bad condition is rejected" bash "$ST" seal "$P"
project; echo "set lower value" >> "$P/.tadpole-kit.stamp"; tn "bad placeholder name is rejected" bash "$ST" seal "$P"
project; echo "set EMPTY" >> "$P/.tadpole-kit.stamp"; tn "set without a value is rejected" bash "$ST" seal "$P"
project; printf 'schema 1\nsize S\n' > "$P/.tadpole-kit.stamp"; tn "a stamp with no file line is rejected" bash "$ST" seal "$P"
project; bash "$ST" seal "$P" >/dev/null; sed -i.bak 's/^\(file [^ ]* \)[0-9a-f]*/\1abc/' "$P/.tadpole-kit.stamp"; tn "a short hash is not a seal" bash "$ST" check "$P"
project; sed -i.bak 's/$/\r/' "$P/.tadpole-kit.stamp"; t "a draft with Windows line endings seals" bash "$ST" seal "$P"
t "and then checks" bash "$ST" check "$P"
project; printf 'file docs/RULES.md - docs/RULES.md' > "$WORK/tail"; grep -v 'docs/RULES.md' "$P/.tadpole-kit.stamp" > "$WORK/head"; cat "$WORK/head" "$WORK/tail" > "$P/.tadpole-kit.stamp"; bash "$ST" seal "$P" >/dev/null
printf '%s' "$(cat "$P/.tadpole-kit.stamp")" > "$P/.tadpole-kit.stamp"; out="$(bash "$ST" check "$P")"
t "a last line without a newline is still reported" sh -c "printf '%s' \"\$1\" | grep -q '^same     docs/RULES.md'" _ "$out"
project; bash "$ST" seal "$P" >/dev/null
t "the kit version comes from this kit, not from a stray file" sh -c "grep -qx \"kit \$(sed -n 's/.*\"version\": *\"\([^\"]*\)\".*/\1/p' '$ROOT/.claude-plugin/plugin.json')\" '$P/.tadpole-kit.stamp'"
if [ "$(id -u)" != "0" ]; then
  project; chmod a-w "$P"; chmod a-w "$P/.tadpole-kit.stamp"
  if ( : > "$P/probe" ) 2>/dev/null; then
    rm -f "$P/probe"; echo "skip  unwritable stamp (this system does not enforce the permission)"
  else
    tn "a stamp that cannot be written is an error" bash "$ST" seal "$P"
  fi
  chmod u+w "$P" "$P/.tadpole-kit.stamp"
fi
project; sed -i.bak '/^size /d' "$P/.tadpole-kit.stamp"; tn "missing size is rejected" bash "$ST" seal "$P"
rm -rf "$P"; mkdir -p "$P"; tn "no stamp is an error" bash "$ST" check "$P"

# A kit of its own, so a template can change between the bootstrap and the upgrade.
UP="$ROOT/tools/upgrade-plan.sh"
KIT="$WORK/kit"; mkdir -p "$KIT/tools"; cp -R "$ROOT/templates" "$KIT/templates"; cp "$ROOT/tools/"*.sh "$KIT/tools/"
mkdir -p "$KIT/.claude-plugin"; printf '{ "version": "9.9.9" }\n' > "$KIT/.claude-plugin/plugin.json"
upproject() {
  rm -rf "$P"; mkdir -p "$P/docs" "$P/.claude/agents"
  printf '# Demo\n' > "$P/AGENTS.md"; printf '# Rules\n' > "$P/docs/RULES.md"; printf '# Arch\n' > "$P/docs/ARCH.md"; printf '# Q\n' > "$P/.claude/agents/quality-reviewer.md"
  printf 'schema 1\nsize S\nwhen github\nfile root/AGENTS.template.md - AGENTS.md\nfile docs/RULES.md - docs/RULES.md\nfile docs/ARCH.md - docs/ARCH.md\nfile claude/agents/quality-reviewer.md - .claude/agents/quality-reviewer.md\nfile docs/OLD.md - docs/OLD.md\n' > "$P/.tadpole-kit.stamp"
  printf '# Old\n' > "$P/docs/OLD.md"; printf '# old template\n' > "$KIT/templates/docs/OLD.md"
  bash "$KIT/tools/stamp.sh" seal "$P" >/dev/null
  rm "$KIT/templates/docs/OLD.md"
}
upproject
t "seal records the template each file came from" test "$(grep -c '^base [0-9a-f]\{40\} ' "$P/.tadpole-kit.stamp")" = "5"
t "check accepts base lines" bash "$KIT/tools/stamp.sh" check "$P"
plan="$(bash "$KIT/tools/upgrade-plan.sh" "$P")"
t "nothing changed: every file is kept" sh -c "printf '%s' \"\$1\" | grep -q '^keep     AGENTS.md '" _ "$plan"
t "a template this kit dropped is retired" sh -c "printf '%s' \"\$1\" | grep -q '^retired  docs/OLD.md '" _ "$plan"
t "a manifest row the project lacks is added" sh -c "printf '%s' \"\$1\" | grep -q '^add      .github/workflows/ci.yml '" _ "$plan"
t "an optional row is offered" sh -c "printf '%s' \"\$1\" | grep -q '^offer    docs/ROADMAP.md '" _ "$plan"
tn "a row of another size is not added" sh -c "printf '%s' \"\$1\" | grep -q 'new-feature'" _ "$plan"
tn "a row whose condition does not hold is not added" sh -c "printf '%s' \"\$1\" | grep -q 'docs/DESIGN.md'" _ "$plan"
echo "changed" >> "$KIT/templates/docs/RULES.md"; echo "changed" >> "$KIT/templates/docs/ARCH.md"; echo "mine" >> "$P/docs/ARCH.md"; rm "$P/.claude/agents/quality-reviewer.md"
plan="$(bash "$KIT/tools/upgrade-plan.sh" "$P")"
t "a changed template refreshes an untouched file" sh -c "printf '%s' \"\$1\" | grep -q '^refresh  docs/RULES.md '" _ "$plan"
t "a changed template and an edited file is a merge" sh -c "printf '%s' \"\$1\" | grep -q '^merge    docs/ARCH.md '" _ "$plan"
t "an edited file whose template did not change is kept" sh -c "echo mine >> '$P/AGENTS.md'; bash '$KIT/tools/upgrade-plan.sh' '$P' | grep -q '^keep     AGENTS.md '"
t "a file the project deleted is reported, not added back" sh -c "printf '%s' \"\$1\" | grep -q '^deleted  .claude/agents/quality-reviewer.md '" _ "$plan"
t "the plan ends in a summary" sh -c "printf '%s' \"\$1\" | tail -1 | grep -q '^plan: 1 refresh, 1 merge'" _ "$plan"
mkdir -p "$P/.github/workflows"; echo "mine" > "$P/.github/workflows/ci.yml"
t "a file already there and not in the stamp is never an add" sh -c "bash '$KIT/tools/upgrade-plan.sh' '$P' | grep -q '^exists   .github/workflows/ci.yml '"
rm -rf "$P/.github"
sed -i.bak 's/^size S/size L/' "$P/.tadpole-kit.stamp"; rm -f "$P/.tadpole-kit.stamp.bak"
t "a target that is a pattern says so" sh -c "bash '$KIT/tools/upgrade-plan.sh' '$P' | grep 'docs/concepts/AREA_SLUG.md' | grep -q 'pattern'"
sed -i.bak 's/^size L/size S/' "$P/.tadpole-kit.stamp"; rm -f "$P/.tadpole-kit.stamp.bak"
# the upgrade rewrote RULES.md and left the edited ARCH.md alone
printf '# Rules v2\n' > "$P/docs/RULES.md"
sed -i.bak -e 's|^file docs/RULES.md [0-9a-f]* |file docs/RULES.md - |' -e '/docs\/OLD.md$/d' -e '/quality-reviewer.md$/d' "$P/.tadpole-kit.stamp"; rm -f "$P/.tadpole-kit.stamp.bak"
t "update hashes the lines marked with a dash" bash "$KIT/tools/stamp.sh" update "$P"
t "update writes the kit version" grep -qx 'kit 9.9.9' "$P/.tadpole-kit.stamp"
plan="$(bash "$KIT/tools/upgrade-plan.sh" "$P")"
t "after update the rewritten file is kept" sh -c "printf '%s' \"\$1\" | grep -q '^keep     docs/RULES.md '" _ "$plan"
t "after update the file the user kept is still a merge" sh -c "printf '%s' \"\$1\" | grep -q '^merge    docs/ARCH.md '" _ "$plan"
t "update leaves one base line per file" test "$(grep -c '^base ' "$P/.tadpole-kit.stamp")" = "3"
sed -i.bak -e 's|^file docs/RULES.md [0-9a-f]* |file docs/RULES.md - |' -e 's/$/\r/' "$P/.tadpole-kit.stamp"; rm -f "$P/.tadpole-kit.stamp.bak"
t "update on a stamp with Windows line endings" bash "$KIT/tools/stamp.sh" update "$P"
t "and still one base line per file" test "$(grep -c '^base ' "$P/.tadpole-kit.stamp")" = "3"
t "and the file is kept by the next plan" sh -c "bash '$KIT/tools/upgrade-plan.sh' '$P' | grep -q '^keep     docs/RULES.md '"
sed -i.bak '/^file docs\/RULES.md /d' "$P/.tadpole-kit.stamp"; rm -f "$P/.tadpole-kit.stamp.bak"; bash "$KIT/tools/stamp.sh" update "$P" >/dev/null
tn "a base line whose file line is gone is dropped" grep -q '^base .* docs/RULES.md$' "$P/.tadpole-kit.stamp"
sed -i.bak 's/^kit .*/kit 99.0.0/' "$P/.tadpole-kit.stamp"; rm -f "$P/.tadpole-kit.stamp.bak"
tn "a stamp from a newer kit stops the plan" bash "$KIT/tools/upgrade-plan.sh" "$P"
sed -i.bak 's/^kit .*/kit 9.9.9-rc.1/' "$P/.tadpole-kit.stamp"; rm -f "$P/.tadpole-kit.stamp.bak"
t "the same version with a suffix is not newer" bash "$KIT/tools/upgrade-plan.sh" "$P"
old="$WORK/old"; rm -rf "$old"; mkdir -p "$old"; printf '# A\n' > "$old/AGENTS.md"; printf 'schema 1\nkit 0.1.0\ndate 2026-01-01\nsize S\nfile root/AGENTS.template.md %s AGENTS.md\n' "$(git hash-object "$old/AGENTS.md")" > "$old/.tadpole-kit.stamp"
t "a stamp without base lines plans a refresh" sh -c "bash '$KIT/tools/upgrade-plan.sh' '$old' | grep -q '^refresh  AGENTS.md '"
rm -rf "$old/.tadpole-kit.stamp"; tn "no stamp: the plan refuses and names retrofit" bash "$KIT/tools/upgrade-plan.sh" "$old"
t "and says so" sh -c "bash '$KIT/tools/upgrade-plan.sh' '$old' | grep -q retrofit"

A="$WORK/attr"; mkdir -p "$A"; ( cd "$A" && git init -q . ) >/dev/null 2>&1; grep -v 'TEMPLATE:' "$ROOT/templates/root/.gitattributes" > "$A/.gitattributes"
attr() { ( cd "$A" && git check-attr "$1" -- "$2" ) | sed 's/.*: //'; }
t "images are binary by the attributes template" test "$(attr binary logo.png)" = "set"
t "PowerShell scripts keep CRLF" test "$(attr eol run.ps1)" = "crlf"
t "shell scripts keep LF" test "$(attr eol run.sh)" = "lf"
t "other text is LF" test "$(attr eol notes.md)" = "lf"

CM="$ROOT/scripts/check-manifest.sh"
t "manifest and placeholder map match the templates" bash "$CM"
COPY="$WORK/repo"; mkdir -p "$COPY/scripts"; cp -R "$ROOT/templates" "$COPY/templates"; mkdir -p "$COPY/tools"; cp "$ROOT/tools/"*.sh "$COPY/tools/"; cp "$CM" "$COPY/scripts/"
t "check passes on a copy" bash "$COPY/scripts/check-manifest.sh"
echo "x" > "$COPY/templates/docs/EXTRA.md"; tn "a template outside the manifest fails" bash "$COPY/scripts/check-manifest.sh"; rm "$COPY/templates/docs/EXTRA.md"
echo "{{BRAND_NEW_NAME}}" >> "$COPY/templates/docs/API.md"; tn "a placeholder outside the map fails" bash "$COPY/scripts/check-manifest.sh"
cp "$ROOT/templates/docs/API.md" "$COPY/templates/docs/API.md"
fresh() { rm -rf "$COPY/templates"; cp -R "$ROOT/templates" "$COPY/templates"; }
fresh; rm "$COPY/templates/docs/VALIDATE.md"; grep -v '^WHAT_CHANGED\|^BACKUP_PATH\|^WHAT_TO_CHECK\|^WHERE\|^OLD_ITEM' "$COPY/templates/placeholders.tsv" > "$WORK/pl" && cp "$WORK/pl" "$COPY/templates/placeholders.tsv"
tn "a manifest row without its file fails" bash "$COPY/scripts/check-manifest.sh"
fresh; sed -i.bak 's/^docs\/API.md\(.*\)interface\tinterface\tinterface/docs\/API.md\1interface\tmaybe\tinterface/' "$COPY/templates/manifest.tsv"; rm -f "$COPY/templates/manifest.tsv.bak"
tn "an undeclared condition fails" bash "$COPY/scripts/check-manifest.sh"
fresh; dup="$(grep '^docs/API.md' "$COPY/templates/manifest.tsv")"; printf '%s\n' "$dup" >> "$COPY/templates/manifest.tsv"
tn "a duplicate manifest row fails" bash "$COPY/scripts/check-manifest.sh"
fresh; printf 'NEVER_USED\tlocal\tnowhere\n' >> "$COPY/templates/placeholders.tsv"
tn "a map row that no template uses fails" bash "$COPY/scripts/check-manifest.sh"
fresh; sed -i.bak 's/^YEAR\tderived/YEAR\tguess/' "$COPY/templates/placeholders.tsv"; rm -f "$COPY/templates/placeholders.tsv.bak"
tn "an unknown kind in the map fails" bash "$COPY/scripts/check-manifest.sh"

if [ "$failed" -eq 0 ]; then echo "tools.test: OK"; fi
exit "$failed"
