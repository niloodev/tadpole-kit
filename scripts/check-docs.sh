#!/usr/bin/env bash
# Checks the docs of this repo:
#   1. relative Markdown links resolve (templates/ is skipped: its links are relative to the target project;
#      skills/ and build/ are skipped: they are built copies of folders checked at the root)
#   2. no em dash character anywhere (eval result folders are skipped: they are run output, not committed)
#   3. no private terms leak (optional: terms come from $PRIVATE_TERMS or a gitignored .private-terms file, one per line)
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT" || exit 1
fail=0

# 1. Relative links
while IFS= read -r file; do
  dir="$(dirname "$file")"
  # Drop fenced code blocks and inline code spans, then extract ](target)
  awk 'BEGIN{f=0} /^[[:space:]]*```/{f=!f; next} !f' "$file" \
    | sed -E 's/`[^`]*`//g' \
    | grep -oE '\]\([^)[:space:]]+\)' \
    | sed -E 's/^\]\(//; s/\)$//' \
    | while IFS= read -r target; do
        case "$target" in
          http://*|https://*|mailto:*|\#*|*'{{'*) continue ;;
        esac
        path="${target%%#*}"
        [ -z "$path" ] && continue
        if [ ! -e "$dir/$path" ]; then
          echo "BROKEN LINK  $file -> $target"
          echo x >> "$ROOT/.check-docs-fail"
        fi
      done
done < <(find . -name '*.md' -not -path './.git/*' -not -path './templates/*' -not -path './skills/*' -not -path './build/*' | sort)

if [ -f .check-docs-fail ]; then fail=1; rm -f .check-docs-fail; fi

# 1b. Cross-file anchors (#section) resolve to a heading (GitHub slug rules, simplified)
if command -v python3 >/dev/null 2>&1; then
  python3 -I - <<'PY' || fail=1
import re, os, glob, sys
def slug(h):
    return re.sub(r'[^\w\- ]', '', h.strip().lower()).replace(' ', '-')
def nofence(t):
    return re.sub(r'^\s*```.*?^\s*```', '', t, flags=re.S | re.M)
def strip(t):
    return re.sub(r'`[^`\n]*`', '', nofence(t))
files = [os.path.normpath(f) for f in glob.glob('**/*.md', recursive=True) if not f.startswith(('templates/', 'skills/', 'build/'))]
heads = {f: {slug(h) for h in re.findall(r'^#+\s+(.*)$', nofence(open(f).read()), flags=re.M)} for f in files}
bad = 0
for f in files:
    for t in re.findall(r'\]\(([^)\s]+)\)', strip(open(f).read())):
        if t.startswith(('http', 'mailto')) or '#' not in t or '{{' in t:
            continue
        p, a = t.split('#', 1)
        tgt = os.path.normpath(os.path.join(os.path.dirname(f), p)) if p else f
        if tgt in heads and a not in heads[tgt]:
            print(f"BROKEN ANCHOR  {f} -> {t}")
            bad = 1
sys.exit(bad)
PY
fi

# 2. Em dash (U+2014)
EM=$'\xe2\x80\x94'
if grep -rnI --exclude-dir=.git -- "$EM" . | grep -vE '^\./((evals|tests/build)/results|build)/' ; then
  echo "EM DASH found (rule: never use it in generated text)"
  fail=1
fi

# 3. Private terms (optional)
terms="${PRIVATE_TERMS:-}"
[ -z "$terms" ] && [ -f .private-terms ] && terms="$(cat .private-terms)"
if [ -n "$terms" ]; then
  while IFS= read -r term; do
    [ -z "$term" ] && continue
    if grep -rnIi --exclude-dir=.git --exclude=.private-terms -- "$term" . | grep -vE '^\./((evals|tests/build)/results|build)/' ; then
      echo "PRIVATE TERM leaked: $term"
      fail=1
    fi
  done <<< "$terms"
fi

if [ "$fail" -eq 0 ]; then echo "check-docs: OK"; fi
exit "$fail"
