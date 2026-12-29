#!/usr/bin/env bash
# Keeps templates/manifest.tsv and templates/placeholders.tsv true:
#   1. every file under templates/ is a row of the manifest, and every row points at a file that exists
#   2. size cells hold yes, no, optional or conditions declared in the manifest header
#   3. every {{PLACEHOLDER}} used in templates/ has a row in the placeholder map, and every row is used
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT" || exit 1
M=templates/manifest.tsv; P=templates/placeholders.tsv
fail=0
TAB="$(printf '\t')"

rows="$(grep -v '^#' "$M" | sed 1d)"
listed="$(printf '%s\n' "$rows" | cut -f1 | sort)"
actual="$(find templates -type f -not -name '*.tsv' | sed 's|^templates/||' | sort)"
for f in $actual; do
  printf '%s\n' "$listed" | grep -qxF -- "$f" || { echo "NOT IN MANIFEST  templates/$f"; fail=1; }
done
for f in $listed; do
  case "$f" in
    tools/*) [ -f "$f" ] || { echo "MANIFEST ROW WITHOUT FILE  $f"; fail=1; } ;;
    *) [ -f "templates/$f" ] || { echo "MANIFEST ROW WITHOUT FILE  templates/$f"; fail=1; } ;;
  esac
done
dups="$(printf '%s\n' "$listed" | uniq -d)"
[ -z "$dups" ] || { echo "DUPLICATE MANIFEST ROW  $dups"; fail=1; }

conditions="$(sed -n 's/^#   \([a-z][a-z-]*\)  .*/\1/p' "$M")"
printf '%s\n' "$rows" | while IFS="$TAB" read -r tpl target s m l note; do
  [ -n "$target" ] || { echo "ROW WITHOUT TARGET  $tpl"; echo x >> .check-manifest-fail; }
  for cell in "$s" "$m" "$l"; do
    for word in $(printf '%s' "$cell" | tr '+' ' '); do
      case "$word" in yes|no|optional) continue ;; esac
      printf '%s\n' "$conditions" | grep -qxF -- "$word" || {
        echo "UNKNOWN CONDITION  $tpl: $word"; echo x >> .check-manifest-fail; }
    done
    [ -n "$cell" ] || { echo "EMPTY SIZE CELL  $tpl"; echo x >> .check-manifest-fail; }
  done
done
if [ -f .check-manifest-fail ]; then fail=1; rm -f .check-manifest-fail; fi

used="$(find templates -type f -not -name '*.tsv' -exec grep -hoE '\{\{[A-Z][A-Z0-9_]*\}\}' {} + | tr -d '{}' | sort -u)"
mapped="$(grep -v '^#' "$P" | sed 1d | cut -f1 | sort)"
for n in $used; do
  printf '%s\n' "$mapped" | grep -qxF -- "$n" || { echo "PLACEHOLDER NOT IN MAP  $n"; fail=1; }
done
for n in $mapped; do
  printf '%s\n' "$used" | grep -qxF -- "$n" || { echo "MAP ROW NOT USED  $n"; fail=1; }
done
bad="$(grep -v '^#' "$P" | sed 1d | awk -F'\t' 'NF != 3 || $2 !~ /^(answer|decision|command|derived|local)$/ || $3 == "" {print $1}')"
[ -z "$bad" ] || { echo "BAD MAP ROW  $bad"; fail=1; }

if [ "$fail" -eq 0 ]; then
  echo "check-manifest: OK ($(printf '%s\n' "$rows" | wc -l | tr -d ' ') files, $(printf '%s\n' "$mapped" | wc -l | tr -d ' ') placeholders)"
fi
exit "$fail"
