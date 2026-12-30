#!/usr/bin/env bash
# Checks the docs of this repo:
#   1. relative Markdown links resolve (templates/ is skipped: its links are relative to the target project;
#      skills/ and build/ are skipped: they are built copies of folders checked at the root)
#   1c. YAML frontmatter (real and in examples) has no plain value containing a colon and a space
#   1d. links in the kit stay inside the kit; every kit/ path a skill names exists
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

# 1d. The kit is shipped without the rest of the repository: a link in handbook/, checklists/ or tools/
#     must not leave those folders and templates/, and every `kit/...` path a skill names must exist
#     (with its #section) at the repository root, which is what the build copies into kit/.
if command -v python3 >/dev/null 2>&1; then
  python3 -I - <<'PY' || fail=1
import glob, os, re, sys
bad = 0
KIT = ('handbook', 'templates', 'checklists', 'tools')
def slug(h):
    return re.sub(r'[^\w\- ]', '', h.strip().lower()).replace(' ', '-')
def nofence(t):
    return re.sub(r'^\s*```.*?^\s*```', '', t, flags=re.S | re.M)
for f in [x for part in ('handbook', 'checklists', 'tools') for x in glob.glob(part + '/**/*.md', recursive=True)]:
    text = re.sub(r'`[^`\n]*`', '', nofence(open(f, encoding='utf-8').read()))
    for t in re.findall(r'\]\(([^)\s]+)\)', text):
        if t.startswith(('http', 'mailto', '#')) or '{{' in t:
            continue
        tgt = os.path.normpath(os.path.join(os.path.dirname(f), t.split('#')[0]))
        if tgt.split(os.sep)[0] not in KIT:
            print(f"LINK LEAVES THE KIT  {f} -> {t}")
            bad = 1
for f in glob.glob('src/skills/*/SKILL.md'):
    spans = re.findall(r'`([^`\n]+)`', open(f, encoding='utf-8').read())
    for t in sorted({m.rstrip('.,;:') for span in spans for m in re.findall(r'(?<![\w.-])kit/[^\s`)]*', span)}):
        path, _, anchor = t[4:].partition('#')
        if path in ('...', '') or '<' in path or '{' in path:
            continue
        if not os.path.exists(path):
            print(f"MISSING KIT PATH  {f} -> {t}")
            bad = 1
        elif anchor:
            heads = {slug(h) for h in re.findall(r'^#+\s+(.*)$', nofence(open(path, encoding='utf-8').read()), flags=re.M)}
            if anchor not in heads:
                print(f"MISSING KIT SECTION  {f} -> {t}")
                bad = 1
sys.exit(bad)
PY
fi

# 1c. YAML frontmatter, real (skills and agents) and in fenced examples: a plain value must not contain
#     ": ", or the whole frontmatter fails to parse and the file loads with no name and no description.
if command -v python3 >/dev/null 2>&1; then
  python3 -I - <<'PY' || fail=1
import glob, re, sys
bad = 0
def check(path, start, lines):
    global bad
    for offset, line in enumerate(lines):
        m = re.match(r'^([A-Za-z][\w-]*):\s+(.*)$', line)
        if not m:
            continue
        value = m.group(2).strip()
        if not value or value[0] in '>|"\'[{&*!#':
            continue
        if re.search(r':(\s|$)', value) or ' #' in value:
            print(f"BAD FRONTMATTER  {path}:{start + offset}: quote or fold the value of '{m.group(1)}'")
            bad = 1
files = [f for f in glob.glob('**/*.md', recursive=True) + glob.glob('.claude/**/*.md', recursive=True)
         if not f.startswith(('skills/', 'build/'))]
for f in files:
    lines = open(f, encoding='utf-8').read().split('\n')
    if lines and lines[0] == '---' and '---' in lines[1:]:
        end = lines.index('---', 1)
        check(f, 2, lines[1:end])
    i = 0
    fenced = False
    while i < len(lines):
        if re.match(r'^\s*```', lines[i]):
            fenced = not fenced
        if fenced and re.match(r'^\s*```', lines[i]) and i + 1 < len(lines) and lines[i + 1].strip() == '---':
            j = i + 2
            while j < len(lines) and lines[j].strip() != '---' and not re.match(r'^\s*```', lines[j]):
                j += 1
            check(f, i + 3, lines[i + 2:j])
            if j < len(lines) and re.match(r'^\s*```', lines[j]):
                fenced = False
            i = j
        i += 1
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
