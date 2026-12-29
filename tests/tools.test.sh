#!/usr/bin/env bash
# Tests tools/make-settings.sh, tools/stamp.sh and scripts/check-manifest.sh.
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
t "allowed command is in the list" grep -qF '"Bash(cargo test:*)"' "$WORK/plain.json"
t "read-only git is always allowed" grep -qF '"Bash(git diff:*)"' "$WORK/plain.json"
tn "no hooks unless asked" grep -q '"hooks"' "$WORK/plain.json"
tn "no docker unless asked" grep -q 'docker' "$WORK/plain.json"
tn "gate mark not allowed unless the gate is installed" grep -q 'review-gate' "$WORK/plain.json"
t "env file is denied" grep -qF '"Read(./.env)"' "$WORK/plain.json"
bash "$MS" --format-hook --gate > "$WORK/hooks.json"
t "format hook runs through bash" grep -qF 'bash \"$CLAUDE_PROJECT_DIR/.claude/hooks/format.sh\"' "$WORK/hooks.json"
t "gate runs through bash" grep -qF 'bash \"$CLAUDE_PROJECT_DIR/.claude/hooks/review-gate.sh\"' "$WORK/hooks.json"
t "gate mark is allowed with the gate" grep -qF 'review-gate.sh --mark' "$WORK/hooks.json"
for danger in "./scripts/dev.sh deploy" "npm publish" "./scripts/dev.sh migrate" "make reset" "./scripts/dev.sh prod:up" "git push"; do
  tn "refuses to allow: $danger" bash "$MS" --allow "$danger"
done
tn "unknown option is an error" bash "$MS" --everything

ST="$ROOT/tools/stamp.sh"
P="$WORK/p"
project() {
  rm -rf "$P"; mkdir -p "$P/docs" "$P/my docs"
  printf '# Demo\n' > "$P/AGENTS.md"; printf '# Rules\n' > "$P/docs/RULES.md"; printf '# Notes\n' > "$P/my docs/NOTES.md"
  printf 'schema 1\nsize M\nwhen ui\nwhen docs-heavy\nset MAIN_BRANCH main\nset ENTRY_POINT npm run\nfile root/AGENTS.md - AGENTS.md\nfile docs/RULES.md - docs/RULES.md\nfile docs/concept.md - my docs/NOTES.md\n' > "$P/.tadpole-kit.stamp"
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
project; echo "file root/README.md - ../outside.md" >> "$P/.tadpole-kit.stamp"; tn "target outside the project is rejected" bash "$ST" seal "$P"
project; sed -i.bak '/^size /d' "$P/.tadpole-kit.stamp"; tn "missing size is rejected" bash "$ST" seal "$P"
rm -rf "$P"; mkdir -p "$P"; tn "no stamp is an error" bash "$ST" check "$P"

CM="$ROOT/scripts/check-manifest.sh"
t "manifest and placeholder map match the templates" bash "$CM"
COPY="$WORK/repo"; mkdir -p "$COPY/scripts"; cp -R "$ROOT/templates" "$COPY/templates"; mkdir -p "$COPY/tools"; cp "$ROOT/tools/"*.sh "$COPY/tools/"; cp "$CM" "$COPY/scripts/"
t "check passes on a copy" bash "$COPY/scripts/check-manifest.sh"
echo "x" > "$COPY/templates/docs/EXTRA.md"; tn "a template outside the manifest fails" bash "$COPY/scripts/check-manifest.sh"; rm "$COPY/templates/docs/EXTRA.md"
echo "{{BRAND_NEW_NAME}}" >> "$COPY/templates/docs/API.md"; tn "a placeholder outside the map fails" bash "$COPY/scripts/check-manifest.sh"
cp "$ROOT/templates/docs/API.md" "$COPY/templates/docs/API.md"
rm "$COPY/templates/docs/VALIDATE.md"; tn "a manifest row without its file fails" bash "$COPY/scripts/check-manifest.sh"

if [ "$failed" -eq 0 ]; then echo "tools.test: OK"; fi
exit "$failed"
