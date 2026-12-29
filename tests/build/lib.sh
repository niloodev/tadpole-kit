# Helpers for expect.sh files. Source it: . "$(dirname "$0")/../../lib.sh"
bad=0
KIT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
need() { [ -e "$1" ] || { echo "FAIL missing $1"; bad=1; }; }
absent() { [ ! -e "$1" ] || { echo "FAIL should not exist: $1"; bad=1; }; }
check() { # description, then a command
  d="$1"; shift
  "$@" >/dev/null 2>&1 || { echo "FAIL $d"; bad=1; }
}
watch() { echo "WATCH $1 $2"; }          # a number tracked across stages; never fails the run
count_in() { # extended regex, then paths that may not exist -> number of matching lines
  p="$1"; shift
  n=0
  for f in "$@"; do
    [ -e "$f" ] && n=$((n + $(grep -rIiE -- "$p" "$f" 2>/dev/null | wc -l)))
  done
  echo "$n"
}
lines() { [ -f "$1" ] && wc -l < "$1" | tr -d ' ' || echo 0; }
