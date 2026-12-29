#!/usr/bin/env bash
# Grades one finished run: verify.sh, the case's expect.sh, the file list and the transcript measurements.
#   bash tests/build/grade.sh <case> <run-number> <workspace> <out-dir>
# <out-dir> must already hold transcript.jsonl (and may hold a "seconds" file).
# Set TADPOLE_AGENT_RUN=1 when the transcript is not a headless run with a final result event.
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
[ $# -eq 4 ] || { echo "usage: grade.sh <case> <run-number> <workspace> <out-dir>"; exit 2; }
name="$1"; run="$2"; out="$4"
work="$(CDPATH= cd -- "$3" 2>/dev/null && pwd)" || { echo "no such workspace: $3"; exit 2; }
dir="$ROOT/tests/build/cases/$name"
[ -f "$dir/expect.sh" ] || { echo "no such case: $name"; exit 2; }
mkdir -p "$out"
bash "$ROOT/tools/verify.sh" "$work" > "$out/verify.txt" 2>&1; echo $? > "$out/verify.rc"
( cd "$work" && bash "$dir/expect.sh" ) > "$out/expect.txt" 2>&1; echo $? > "$out/expect.rc"
( cd "$work" && find . -type f -not -path './.git/*' -not -path '*/node_modules/*' -not -path '*/target/*' \
    -not -path '*/dist/*' | sort ) > "$out/files.txt"
python3 -I "$ROOT/tests/build/measure.py" "$out" "$work" "$name" "$run"
