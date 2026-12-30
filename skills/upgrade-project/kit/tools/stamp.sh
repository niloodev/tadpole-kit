#!/usr/bin/env bash
# The stamp records which kit version and choices produced a project, and what each generated file
# looked like when it was written. Upgrading reads it to tell a file you edited from one it can refresh.
#   bash stamp.sh seal   <target>   complete the draft at <target>/.tadpole-kit.stamp (version, date, hashes)
#   bash stamp.sh update <target>   after an upgrade: hash only the file lines whose hash is "-", keep the rest
#   bash stamp.sh check  <target>   validate it and print each file as same, edited or missing
#
# The file is plain lines, written by the agent as a draft and completed by "seal":
#   schema 1
#   kit 1.2.0                         (seal writes it, from the version of the kit this script belongs to)
#   date 2027-01-31                   (seal writes it, in local time like the project's docs)
#   size M                            S, M or L, once
#   when ui                           one line per condition of templates/manifest.tsv that holds
#   set MAIN_BRANCH main              optional: a value an upgrade could not read back from the project's
#                                     own files; the value is the rest of the line
#   file root/AGENTS.template.md - AGENTS.md   template, hash ("-" in the draft), then the target path to the end
#   base 3f2a... AGENTS.md            (seal and update write it: the hash the template had in the kit that wrote
#                                     the file, so an upgrade knows whether the template changed since)
# One line each; a value never spans lines. Hashes are git blob hashes (git hash-object): inside a
# repository whose attributes normalise line endings they are the same on every platform.
set -u

cmd="${1:-}"; target="${2:-.}"
SELF="$(cd "$(dirname "$0")" && pwd)"
CDPATH= cd -- "$target" 2>/dev/null || { echo "stamp: cannot open $target"; exit 2; }
STAMP=".tadpole-kit.stamp"
[ -f "$STAMP" ] || { echo "stamp: no $STAMP in $(pwd)"; exit 2; }
command -v git >/dev/null 2>&1 || { echo "stamp: git is needed for hashes"; exit 2; }
CR="$(printf '\r')"

kit_version() { # the version of the kit this script was shipped in
  v=""
  if [ -f "$SELF/../../SKILL.md" ] && [ -f "$SELF/../../VERSION" ]; then
    v="$(tr -d '[:space:]' < "$SELF/../../VERSION")"
  elif [ -f "$SELF/../.claude-plugin/plugin.json" ]; then
    v="$(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' "$SELF/../.claude-plugin/plugin.json" | head -1)"
  fi
  [ -n "$v" ] || v="unknown"
  printf '%s' "$v"
}

template_path() { # the kit file a stamp line names, or nothing when this kit does not have it
  case "$1" in
    tools/*) [ -f "$SELF/../$1" ] && printf '%s' "$SELF/../$1" ;;
    *) [ -f "$SELF/../templates/$1" ] && printf '%s' "$SELF/../templates/$1" ;;
  esac
  return 0
}
tpl_of() { # the template of the file line whose target is $1
  while IFS= read -r l || [ -n "$l" ]; do
    l="${l%"$CR"}"
    case "$l" in "file "*) r="${l#file }"; t="${r%% *}"; r="${r#* }"; [ "${r#* }" = "$1" ] && { printf '%s' "$t"; return 0; } ;; esac
  done < "$STAMP"
  return 0
}

errors=0
err() { echo "stamp: line $n: $1"; errors=$((errors + 1)); }

validate() { # mode: draft or sealed. Reports grammar errors.
  n=0; schemas=0; sizes=0; files=0; seen=""
  while IFS= read -r line || [ -n "$line" ]; do
    n=$((n + 1))
    line="${line%"$CR"}"
    case "$line" in
      ""|"#"*) ;;
      *" ") err "trailing space" ;;
      "schema 1") schemas=$((schemas + 1)) ;;
      "schema "*) err "unknown schema: ${line#schema }" ;;
      "kit "?*|"date "?*) ;;
      "size S"|"size M"|"size L") sizes=$((sizes + 1)) ;;
      "size "*) err "size must be S, M or L" ;;
      "when "?*) case "${line#when }" in *[!a-z0-9-]*) err "condition must be one lowercase word" ;; esac ;;
      "set "?*)
        name="${line#set }"; name="${name%% *}"
        case "$name" in *[!A-Z0-9_]*|"") err "placeholder name must be UPPER_SNAKE" ;; esac
        [ "$name" != "${line#set }" ] || err "set needs a value" ;;
      "base "?*)
        rest="${line#base }"; hash="${rest%% *}"
        case "$hash" in *[!0-9a-f]*) err "base needs a hash and a target" ;; esac
        [ "${#hash}" -eq 40 ] && [ "${rest#* }" != "$rest" ] || err "base needs a hash and a target" ;;
      "file "?*)
        rest="${line#file }"; tpl="${rest%% *}"; rest="${rest#* }"; hash="${rest%% *}"; path="${rest#* }"
        if [ -z "$tpl" ] || [ -z "$hash" ] || [ "$path" = "$rest" ] || [ -z "$path" ]; then
          err "file needs: template, hash and target"
        else
          files=$((files + 1))
          case "$path" in /*|../*|*/../*|*/..|..) err "target must be a path inside the project" ;; esac
          case "
$seen
" in *"
$path
"*) err "target listed twice: $path" ;; esac
          seen="$seen
$path"
          if [ "$1" = "sealed" ]; then
            case "$hash" in *[!0-9a-f]*) err "file is not sealed (no hash)" ;; esac
            [ "${#hash}" -eq 40 ] || err "file is not sealed (hash is not 40 hex characters)"
          fi
        fi ;;
      *) err "not a stamp line" ;;
    esac
  done < "$STAMP"
  n=0
  [ "$schemas" -eq 1 ] || err "needs exactly one line: schema 1"
  [ "$sizes" -eq 1 ] || err "needs exactly one size line"
  [ "$files" -gt 0 ] || err "no file lines"
}

case "$cmd" in
  seal|update)
    validate draft
    [ "$errors" -eq 0 ] || exit 1
    version="$(kit_version)"
    out=""; missing=0; written=0
    while IFS= read -r line || [ -n "$line" ]; do
      line="${line%"$CR"}"
      case "$line" in
        "kit "*|"date "*) continue ;;
        "schema 1") out="${out}schema 1
kit $version
date $(date +%Y-%m-%d)
" ;;
        "base "*)
          # kept only for a file line this run leaves alone; one whose file line is gone is dropped
          rest="${line#base }"; path="${rest#* }"
          owner="$(tpl_of "$path")"
          if [ "$cmd" = "update" ] && [ -n "$owner" ] && ! tr -d '\r' < "$STAMP" | grep -qxF "file $owner - $path"; then
            out="${out}${line}
"
          fi ;;
        "file "*)
          rest="${line#file }"; tpl="${rest%% *}"; rest="${rest#* }"; hash="${rest%% *}"; path="${rest#* }"
          if [ "$cmd" = "update" ] && [ "$hash" != "-" ]; then
            out="${out}${line}
"
          elif [ -f "$path" ]; then
            written=$((written + 1))
            out="${out}file $tpl $(git hash-object -- "$path") $path
"
            src="$(template_path "$tpl")"
            [ -z "$src" ] || out="${out}base $(git hash-object -- "$src") $path
"
          else
            echo "stamp: listed but missing: [$path]"; missing=1
          fi ;;
        *) out="${out}${line}
" ;;
      esac
    done < "$STAMP"
    [ "$missing" -eq 0 ] || exit 1
    if printf '%s' "$out" > "$STAMP.tmp" 2>/dev/null && mv "$STAMP.tmp" "$STAMP" 2>/dev/null; then
      if [ "$cmd" = "update" ]; then echo "stamp: updated $written file(s) of $(grep -c '^file ' "$STAMP") at kit $version"
      else echo "stamp: sealed $(grep -c '^file ' "$STAMP") file(s) at kit $version"; fi
    else
      rm -f "$STAMP.tmp" 2>/dev/null
      echo "stamp: cannot write $STAMP"; exit 1
    fi ;;
  check)
    validate sealed
    [ "$errors" -eq 0 ] || exit 1
    grep -q '^kit ' "$STAMP" || { echo "stamp: not sealed (no kit line)"; exit 1; }
    while IFS= read -r line || [ -n "$line" ]; do
      line="${line%"$CR"}"
      case "$line" in
        "file "*)
          rest="${line#file }"; rest="${rest#* }"; hash="${rest%% *}"; path="${rest#* }"
          if [ ! -f "$path" ]; then echo "missing  $path"
          elif [ "$(git hash-object -- "$path")" = "$hash" ]; then echo "same     $path"
          else echo "edited   $path"; fi ;;
      esac
    done < "$STAMP"
    echo "stamp: OK (kit $(sed -n 's/^kit //p' "$STAMP" | tr -d '\r'), size $(sed -n 's/^size //p' "$STAMP" | tr -d '\r'))" ;;
  *) echo "usage: stamp.sh seal|update|check <target>"; exit 2 ;;
esac
