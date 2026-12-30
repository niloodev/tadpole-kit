#!/usr/bin/env bash
# Says what an upgrade of a bootstrapped project would do, without changing anything.
#   bash upgrade-plan.sh <target>
# It reads <target>/.tadpole-kit.stamp and this kit's templates and manifest, and prints one line per file:
#   keep      the template did not change since the file was written: nothing to do
#   refresh   the template changed and the project never edited the file: write it again from the template
#   merge     the template changed and the project edited the file: show a diff, the user decides
#   deleted   the project removed the file: leave it out unless the user wants it back
#   retired   this kit no longer has the template: the file stays, the stamp line goes
#   add       the manifest gives this size and these conditions a file the project does not have
#   exists    the same, but a file is already at that path and the stamp does not list it: never overwrite
#   offer     the same, for a row marked optional
# then a summary. Exit 0 with a plan, 2 when there is no usable stamp or the stamp is from a newer kit.
set -u

target="${1:-.}"
SELF="$(cd "$(dirname "$0")" && pwd)"
MANIFEST="$SELF/../templates/manifest.tsv"
[ -f "$MANIFEST" ] || { echo "upgrade-plan: no manifest beside this tool"; exit 2; }
CDPATH= cd -- "$target" 2>/dev/null || { echo "upgrade-plan: cannot open $target"; exit 2; }
STAMP=".tadpole-kit.stamp"
[ -f "$STAMP" ] || { echo "upgrade-plan: no $STAMP: this project was not bootstrapped by the kit (use retrofit)"; exit 2; }
state="$(bash "$SELF/stamp.sh" check . 2>&1)" || { echo "$state"; echo "upgrade-plan: the stamp is not valid"; exit 2; }
CR="$(printf '\r')"
TAB="$(printf '\t')"

template_path() {
  case "$1" in
    tools/*) [ -f "$SELF/../$1" ] && printf '%s' "$SELF/../$1" ;;
    *) [ -f "$SELF/../templates/$1" ] && printf '%s' "$SELF/../templates/$1" ;;
  esac
  return 0
}
kit_now="unknown"
[ -f "$SELF/../../VERSION" ] && kit_now="$(tr -d '[:space:]' < "$SELF/../../VERSION")"
[ "$kit_now" != "unknown" ] || { [ -f "$SELF/../.claude-plugin/plugin.json" ] && kit_now="$(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' "$SELF/../.claude-plugin/plugin.json" | head -1)"; }
kit_was="$(sed -n 's/^kit //p' "$STAMP" | tr -d '\r' | head -1)"
size="$(sed -n 's/^size //p' "$STAMP" | tr -d '\r' | head -1)"
whens=" $(sed -n 's/^when //p' "$STAMP" | tr -d '\r' | tr '\n' ' ')"

newer() { # is version $1 above $2? Compares the three numbers; anything after them is ignored
  a="${1%%[!0-9.]*}"; b="${2%%[!0-9.]*}"
  for i in 1 2 3; do
    x="$(printf '%s' "$a" | cut -d. -f"$i")"; y="$(printf '%s' "$b" | cut -d. -f"$i")"
    x="${x:-0}"; y="${y:-0}"
    [ "$x" -gt "$y" ] 2>/dev/null && return 0
    [ "$x" -lt "$y" ] 2>/dev/null && return 1
  done
  return 1
}
if [ -n "$kit_was" ] && [ "$kit_now" != "unknown" ] && newer "$kit_was" "$kit_now"; then
  echo "upgrade-plan: the stamp is from kit $kit_was, newer than this kit ($kit_now): update the installed kit first"; exit 2
fi
echo "kit $kit_was -> $kit_now, size $size, conditions:${whens% }"
exists=0; keep=0; refresh=0; merge=0; deleted=0; retired=0; add=0; offer=0; used=""
while IFS= read -r line || [ -n "$line" ]; do
  line="${line%"$CR"}"
  case "$line" in "file "*) ;; *) continue ;; esac
  rest="${line#file }"; tpl="${rest%% *}"; rest="${rest#* }"; path="${rest#* }"
  used="$used
$tpl"
  src="$(template_path "$tpl")"
  base="$(grep -F " $path" "$STAMP" | tr -d '\r' | while IFS= read -r b; do case "$b" in "base "*) r="${b#base }"; [ "${r#* }" = "$path" ] && printf '%s' "${r%% *}" ;; esac; done)"
  st="$(printf '%s\n' "$state" | while IFS= read -r s; do [ "${s#* }" != "$s" ] && [ "$(printf '%s' "$s" | sed 's/^[a-z]*  *//')" = "$path" ] && printf '%s' "${s%% *}"; done)"
  if [ "$st" = "missing" ]; then act="deleted"; deleted=$((deleted + 1)); note="in the stamp, not in the project"
  elif [ -z "$src" ]; then act="retired"; retired=$((retired + 1)); note="this kit has no $tpl"
  elif [ -n "$base" ] && [ "$base" = "$(git hash-object -- "$src")" ]; then act="keep"; keep=$((keep + 1)); note="template unchanged"
  else
    why="template changed"; [ -n "$base" ] || why="written by a kit that did not record its templates"
    if [ "$st" = "same" ]; then act="refresh"; refresh=$((refresh + 1)); note="$why, file not edited"
    else act="merge"; merge=$((merge + 1)); note="$why, file edited by the project"; fi
  fi
  printf '%-8s %s  <- %s  (%s)\n' "$act" "$path" "$tpl" "$note"
done < "$STAMP"

col=3; [ "$size" = "M" ] && col=4; [ "$size" = "L" ] && col=5
while IFS="$TAB" read -r tpl tgt s m l note || [ -n "$tpl" ]; do
  case "$tpl" in "#"*|""|template) continue ;; esac
  case "$used
" in *"
$tpl
"*) continue ;; esac
  v="$s"; [ "$col" = 4 ] && v="$m"; [ "$col" = 5 ] && v="$l"
  v="${v%"$CR"}"
  case "$v" in
    no) continue ;;
    yes) act="add" ;;
    optional) act="offer" ;;
    *) act="add"
       for c in $(printf '%s' "$v" | tr '+' ' '); do case "$whens " in *" $c "*) ;; *) act="" ;; esac; done ;;
  esac
  [ -n "$act" ] || continue
  why="size $size: $v"
  case "$tgt" in
    *NNNN*|*AREA_SLUG*|PACKAGE/*|*SKILL_NAME*) why="$why; the path is a pattern, one file per item, never a file with this literal name" ;;
    *) if [ -e "$tgt" ]; then act="exists"; why="$why; in the project, not in the stamp: leave it, never overwrite"; fi ;;
  esac
  case "$act" in add) add=$((add + 1)) ;; offer) offer=$((offer + 1)) ;; exists) exists=$((exists + 1)) ;; esac
  printf '%-8s %s  <- %s  (%s)\n' "$act" "$tgt" "$tpl" "$why"
done < "$MANIFEST"

echo "plan: $refresh refresh, $merge merge, $add add, $exists exists, $offer offer, $deleted deleted, $retired retired, $keep keep"
