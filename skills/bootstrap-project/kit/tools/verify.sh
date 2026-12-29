#!/usr/bin/env bash
# Checks a project that tadpole-kit bootstrapped or upgraded. Reads only; changes nothing.
#   bash verify.sh [target-dir]      default target: current directory
# Prints a table: Step | Result | Note. Exit 1 if any step is FAIL, 0 otherwise (WARN does not fail).
# Runs on bash 3.2 (macOS) and Git Bash. Needs no jq: JSON is parsed with python3, jq or node, whichever exists;
# with none of them, only brace balance is checked and the step reports WARN.
set -u

TARGET="${1:-.}"
cd "$TARGET" 2>/dev/null || { echo "verify: cannot open $TARGET"; exit 1; }

EM="$(printf '\xe2\x80\x94')"
fails=0
rows=""

row() { # step result note
  rows="${rows}| $1 | $2 | $3 |
"
  [ "$2" = "FAIL" ] && fails=$((fails + 1))
  return 0
}

# Files the kit writes. Everything else in the target belongs to the project and is not judged here.
kit_files() {
  for f in AGENTS.md CLAUDE.md README.md CHANGELOG.md LICENSE .env.example .editorconfig .gitattributes; do
    [ -f "$f" ] && echo "$f"
  done
  for d in docs .claude .github; do
    [ -d "$d" ] && find "$d" -type f \
      -not -name '.review-state' -not -name 'settings.local.json' -not -path '.claude/worktrees/*' 2>/dev/null
  done
  find . -name SUMMARY.md -not -path './.git/*' -not -path '*/node_modules/*' -not -path '*/target/*' \
    -not -path '*/dist/*' -not -path '*/vendor/*' 2>/dev/null | sed 's|^\./||'
  return 0
}

FILES="$(kit_files | sort -u)"
if [ -z "$FILES" ]; then
  echo "verify: no kit files found in $(pwd)"
  exit 1
fi

first_hits() { # prints up to 3 "file:line" hits read from stdin, comma separated
  head -3 | cut -d: -f1,2 | tr '\n' ' ' | sed 's/ $//; s/ /, /g'
}

scan() { # pattern (extended regex) -> hits in kit files as file:line:text
  printf '%s\n' "$FILES" | while IFS= read -r f; do
    grep -nIE -- "$1" "$f" 2>/dev/null | sed "s|^|$f:|"
  done
}

# 1. Leftover placeholders. ${{ ... }} in workflows is GitHub syntax, not ours.
hits="$(scan '\{\{[A-Z0-9_]+\}\}' | grep -v '\${{')"
if [ -n "$hits" ]; then
  row "Placeholders" "FAIL" "$(printf '%s\n' "$hits" | wc -l | tr -d ' ') left: $(printf '%s\n' "$hits" | first_hits)"
else
  row "Placeholders" "PASS" "none left"
fi

# 2. Leftover template header comments.
hits="$(scan 'TEMPLATE:')"
if [ -n "$hits" ]; then
  row "Template headers" "FAIL" "$(printf '%s\n' "$hits" | first_hits)"
else
  row "Template headers" "PASS" "none left"
fi

# 3. Leftover size and stack markers: delete the line, or keep it and delete the marker.
hits="$(scan '\((M\+[,)]|S only\)|UI only\)|TS\)|L, or )')"
if [ -n "$hits" ]; then
  row "Markers" "FAIL" "$(printf '%s\n' "$hits" | first_hits)"
else
  soft="$(scan '^([-*] |[0-9]+\. |\| |[-*] \[ \] |#+ .*)?\(if [a-z]')"
  if [ -n "$soft" ]; then
    row "Markers" "WARN" "condition markers may be left: $(printf '%s\n' "$soft" | first_hits)"
  else
    row "Markers" "PASS" "none left"
  fi
fi

# 4. Em dash.
hits="$(scan "$EM")"
if [ -n "$hits" ]; then
  row "Em dash" "FAIL" "$(printf '%s\n' "$hits" | first_hits)"
else
  row "Em dash" "PASS" "none"
fi

# 5. Agent settings parse, and every hook they name exists.
json_ok() { # file -> 0 valid, 1 invalid, 2 no parser
  if command -v python3 >/dev/null 2>&1 && python3 -c 'import json' >/dev/null 2>&1; then
    python3 -c 'import json,sys; json.load(open(sys.argv[1]))' "$1" >/dev/null 2>&1; return $?
  elif command -v jq >/dev/null 2>&1; then
    jq empty "$1" >/dev/null 2>&1; return $?
  elif command -v node >/dev/null 2>&1; then
    node -e 'JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"))' "$1" >/dev/null 2>&1; return $?
  fi
  # No parser: a rough balance check still catches a truncated or half-edited file.
  o="$(tr -cd '{' < "$1" | wc -c | tr -d ' ')"; c="$(tr -cd '}' < "$1" | wc -c | tr -d ' ')"
  ob="$(tr -cd '[' < "$1" | wc -c | tr -d ' ')"; cb="$(tr -cd ']' < "$1" | wc -c | tr -d ' ')"
  if [ "$o" -eq 0 ] || [ "$o" -ne "$c" ] || [ "$ob" -ne "$cb" ]; then return 1; fi
  return 2
}
S=".claude/settings.json"
if [ -f "$S" ]; then
  json_ok "$S"; rc=$?
  if [ "$rc" -eq 1 ]; then
    row "Settings" "FAIL" "$S is not valid JSON"
  else
    missing=""
    for h in $(grep -oE '\.claude/hooks/[A-Za-z0-9_.-]+' "$S" | sort -u); do
      [ -f "$h" ] || missing="$missing $h"
    done
    if [ -n "$missing" ]; then
      row "Settings" "FAIL" "names a hook that does not exist:$missing"
    elif [ "$rc" -eq 2 ]; then
      row "Settings" "WARN" "hooks exist; JSON not parsed (no python3, jq or node)"
    else
      row "Settings" "PASS" "valid JSON, hooks exist"
    fi
  fi
else
  row "Settings" "WARN" "no $S"
fi

# 6. Hook scripts parse.
bad=""
count=0
if [ -d .claude/hooks ]; then
  for h in .claude/hooks/*.sh; do
    [ -f "$h" ] || continue
    count=$((count + 1))
    bash -n "$h" >/dev/null 2>&1 || bad="$bad $h"
  done
fi
if [ -n "$bad" ]; then
  row "Hooks" "FAIL" "do not parse:$bad"
else
  row "Hooks" "PASS" "$count script(s) parse"
fi

# 7. Path-scoped rule links resolve.
broken=""
if [ -d .claude/rules ]; then
  for l in .claude/rules/*; do
    [ -L "$l" ] && [ ! -e "$l" ] && broken="$broken $l"
  done
fi
if [ -n "$broken" ]; then
  row "Rule links" "FAIL" "broken:$broken"
else
  row "Rule links" "PASS" "none broken"
fi

# 8. Size caps (handbook chapter 04, context budget). Hard caps fail; "about" caps warn.
over_hard=""
over_soft=""
cap() { # kind file cap
  [ -f "$2" ] || return 0
  n="$(wc -l < "$2" | tr -d ' ')"
  if [ "$n" -gt "$3" ]; then
    if [ "$1" = "hard" ]; then over_hard="$over_hard $2 ($n > $3)"; else over_soft="$over_soft $2 ($n > $3)"; fi
  fi
  return 0
}
cap hard AGENTS.md 60
cap hard docs/RULES.md 40
cap hard docs/DESIGN.md 150
cap soft docs/ARCH.md 150
cap soft docs/DOMAIN.md 200
cap soft docs/SECURITY.md 100
cap soft docs/DEPLOY.md 100
cap soft docs/ROADMAP.md 60
printf '%s\n' "$FILES" | while IFS= read -r f; do
  case "$f" in
    */SUMMARY.md|SUMMARY.md) echo "hard $f 40" ;;
    docs/adr/*.md) echo "soft $f 80" ;;
    docs/concepts/*.md) echo "soft $f 150" ;;
    .claude/skills/*/SKILL.md|.claude/agents/*.md) echo "soft $f 150" ;;
  esac
done > "${TMPDIR:-/tmp}/tadpole-verify.$$"
while IFS=' ' read -r kind file limit; do
  [ -n "$kind" ] && cap "$kind" "$file" "$limit"
done < "${TMPDIR:-/tmp}/tadpole-verify.$$"
rm -f "${TMPDIR:-/tmp}/tadpole-verify.$$"
if [ -n "$over_hard" ]; then
  row "Size caps" "FAIL" "over:$over_hard"
elif [ -n "$over_soft" ]; then
  row "Size caps" "WARN" "over:$over_soft"
else
  row "Size caps" "PASS" "all within caps"
fi

echo "| Step | Result | Note |"
echo "|---|---|---|"
printf '%s' "$rows"
if [ "$fails" -gt 0 ]; then
  echo "verify: $fails step(s) failed"
  exit 1
fi
echo "verify: OK"
