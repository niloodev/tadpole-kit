#!/usr/bin/env bash
# Checks a project that tadpole-kit bootstrapped or upgraded. Writes nothing.
#   bash verify.sh [target-dir] [base-ref]
# target-dir defaults to the current directory. With base-ref (retrofit of a git repository), only files
# added since that commit (committed, staged or untracked) are judged, so text that was already in the
# project is left alone.
# Prints a table: Step | Result | Note. Exit 1 if any step is FAIL, 0 otherwise (WARN does not fail).
# Runs on bash 3.2 (macOS) and Git Bash. Needs no jq: JSON is parsed with python3, jq or node, whichever
# exists; with none of them the Settings step reports WARN.
set -u

SELF="$(cd "$(dirname "$0")" && pwd)"
TARGET="${1:-.}"
BASE="${2:-}"
CDPATH= cd -- "$TARGET" 2>/dev/null || { echo "verify: cannot open $TARGET"; exit 1; }

EM="$(printf '\xe2\x80\x94')"
fails=0
rows=""

row() { # step result note
  rows="${rows}| $1 | $2 | $3 |
"
  [ "$2" = "FAIL" ] && fails=$((fails + 1))
  return 0
}

in_git=0
git rev-parse --is-inside-work-tree >/dev/null 2>&1 && in_git=1

# Every candidate path, one per line: tracked and untracked files (ignored ones left out), or the files
# added since base-ref, or a plain walk when the target is not a git repository.
candidates() {
  if [ "$in_git" -eq 1 ] && [ -n "$BASE" ]; then
    git -c core.quotePath=false diff --name-only --diff-filter=A --cached "$BASE" 2>/dev/null
    git -c core.quotePath=false ls-files --others --exclude-standard 2>/dev/null
  elif [ "$in_git" -eq 1 ]; then
    git -c core.quotePath=false ls-files --cached --others --exclude-standard 2>/dev/null
  else
    find . \( -name .git -o -name node_modules -o -name target -o -name dist -o -name vendor \
      -o -name .venv -o -name venv \) -prune -o -type f -print 2>/dev/null | sed 's|^\./||'
  fi
}

# Keeps the files the kit writes. Everything else belongs to the project and is not judged here.
kit_files() {
  candidates | while IFS= read -r f; do
    [ -f "$f" ] || continue
    case "$f" in
      .claude/skills/*/kit/*|.claude/settings.local.json|.claude/.review-state|.claude/worktrees/*) continue ;;
      .claude/skills/bootstrap-project/*|.claude/skills/tadpole-handbook/*|.claude/skills/upgrade-project/*) continue ;;
      AGENTS.md|CLAUDE.md|README.md|CHANGELOG.md|LICENSE|.env.example|.editorconfig|.gitattributes|.gitignore) echo "$f" ;;
      docs/*|.claude/*|.github/*) echo "$f" ;;
      SUMMARY.md|*/SUMMARY.md)
        d="$(dirname "$f")"
        # An mdBook table of contents is also called SUMMARY.md; it is not a module summary.
        if [ -f "$d/book.toml" ] || [ -f "$d/../book.toml" ]; then continue; fi
        echo "$f" ;;
    esac
  done
}

FILES="$(kit_files | sort -u)"
if [ -z "$FILES" ]; then
  echo "verify: no kit files found in $(pwd)"
  exit 1
fi

first_hits() { # up to 3 "file:line" hits read from stdin, comma separated
  head -3 | cut -d: -f1,2 | tr '\n' ' ' | sed 's/ $//; s/ /, /g'
}

scan() { # extended regex -> hits in kit files as file:line:text (one grep for the whole list)
  printf '%s\n' "$FILES" | tr '\n' '\0' | xargs -0 grep -nIEH -- "$1" 2>/dev/null
}

# 1. Leftover placeholders. Only names the kit's own templates use are flagged, so a Mustache or
#    Handlebars sample in the project's docs is not mistaken for one.
hits="$(scan '\{\{[A-Z][A-Z0-9_]*\}\}')"
if [ -n "$hits" ] && [ -d "$SELF/../templates" ]; then
  names="$(grep -rhoE '\{\{[A-Z][A-Z0-9_]*\}\}' "$SELF/../templates" 2>/dev/null | sort -u)"
  [ -n "$names" ] && hits="$(printf '%s\n' "$hits" | grep -F -f <(printf '%s\n' "$names"))"
fi
if [ -n "$hits" ]; then
  row "Placeholders" "FAIL" "$(printf '%s\n' "$hits" | wc -l | tr -d ' ') left: $(printf '%s\n' "$hits" | first_hits)"
else
  row "Placeholders" "PASS" "none left"
fi

# 2. Leftover template header comments (they open a comment: "<!-- TEMPLATE:" or "# TEMPLATE:").
hits="$(scan '(<!--|^#) ?TEMPLATE:')"
if [ -n "$hits" ]; then
  row "Template headers" "FAIL" "$(printf '%s\n' "$hits" | first_hits)"
else
  row "Template headers" "PASS" "none left"
fi

# 3. Leftover size and stack markers: delete the line, or keep it and delete the marker.
hits="$(scan '\((M\+[,)]|S only\)|UI only[,)]|L, (or|when) )')"
if [ -n "$hits" ]; then
  row "Markers" "FAIL" "$(printf '%s\n' "$hits" | first_hits)"
else
  soft="$(scan '^[[:space:]]*(#+ |[-*] (\[ \] )?|[0-9]+\. |\| |> )?\((if [a-z]|TS\))')"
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
json_ok() { # file -> 0 valid, 1 invalid, 2 not parsed
  if command -v python3 >/dev/null 2>&1 && python3 -c 'import json' >/dev/null 2>&1; then
    python3 -c 'import json,sys; sys.exit(0 if isinstance(json.load(open(sys.argv[1])), dict) else 1)' "$1" >/dev/null 2>&1
    return $?
  elif command -v jq >/dev/null 2>&1; then
    jq -e 'type == "object"' "$1" >/dev/null 2>&1; return $?
  elif command -v node >/dev/null 2>&1; then
    node -e 'const v=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8")); if (!v || Array.isArray(v) || typeof v !== "object") process.exit(1)' "$1" >/dev/null 2>&1
    return $?
  fi
  # No parser. Only what is certain without one: an empty file or one with no object is not valid.
  grep -q '{' "$1" 2>/dev/null || return 1
  grep -q '}' "$1" 2>/dev/null || return 1
  return 2
}
S=".claude/settings.json"
if [ -f "$S" ]; then
  json_ok "$S"; rc=$?
  if [ "$rc" -eq 1 ]; then
    row "Settings" "FAIL" "$S is not a valid JSON object"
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
  while IFS= read -r l; do
    [ -n "$l" ] && [ ! -e "$l" ] && broken="$broken $l"
  done <<EOF
$(find .claude/rules -type l 2>/dev/null)
EOF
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
while IFS= read -r f; do
  case "$f" in
    AGENTS.md) cap hard "$f" 60 ;;
    docs/RULES.md) cap hard "$f" 40 ;;
    docs/DESIGN.md) cap hard "$f" 150 ;;
    SUMMARY.md|*/SUMMARY.md) cap hard "$f" 40 ;;
    docs/ARCH.md) cap soft "$f" 150 ;;
    docs/DOMAIN.md) cap soft "$f" 200 ;;
    docs/SECURITY.md|docs/DEPLOY.md) cap soft "$f" 100 ;;
    docs/ROADMAP.md) cap soft "$f" 60 ;;
    docs/adr/*.md) cap soft "$f" 80 ;;
    docs/concepts/*.md) cap soft "$f" 150 ;;
    .claude/skills/*/SKILL.md|.claude/agents/*.md) cap soft "$f" 150 ;;
  esac
done <<EOF
$FILES
EOF
if [ -n "$over_hard" ]; then
  row "Size caps" "FAIL" "over:$over_hard"
elif [ -n "$over_soft" ]; then
  row "Size caps" "WARN" "over:$over_soft"
else
  row "Size caps" "PASS" "all within caps"
fi

# 9. The stamp that lets a later kit version upgrade this project.
if [ -f .tadpole-kit.stamp ]; then
  if [ -f "$SELF/stamp.sh" ]; then
    sout="$(bash "$SELF/stamp.sh" check . 2>&1)"; src=$?
  else
    sout=""; src=0
    grep -q '^schema 1' .tadpole-kit.stamp && grep -q '^kit ' .tadpole-kit.stamp || src=1
  fi
  if [ "$src" -eq 0 ]; then
    changed="$(printf '%s\n' "$sout" | grep -cE '^(edited|missing) ')"
    if [ "$changed" -gt 0 ]; then
      row "Stamp" "WARN" "$changed listed file(s) differ from the stamp: seal again if this is still the bootstrap; expected once the project edits its files"
    else
      row "Stamp" "PASS" "sealed, $(grep -c '^file ' .tadpole-kit.stamp) file(s), kit $(sed -n 's/^kit //p' .tadpole-kit.stamp | tr -d '\r')"
    fi
  else
    row "Stamp" "FAIL" "$(printf '%s\n' "$sout" | head -2 | tr '\n' ' ')"
  fi
else
  row "Stamp" "WARN" "no .tadpole-kit.stamp: this project cannot be upgraded by the kit later"
fi

echo "| Step | Result | Note |"
echo "|---|---|---|"
printf '%s' "$rows"
if [ "$fails" -gt 0 ]; then
  echo "verify: $fails step(s) failed"
  exit 1
fi
echo "verify: OK"
