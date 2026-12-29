#!/usr/bin/env bash
# TEMPLATE: PostToolUse auto-format hook. Target: .claude/hooks/format.sh (chmod +x).
# Formats the file the agent just edited with the SAME formatter and version CI uses.
# Never blocks the edit: every path ends in exit 0. Fill the case branches; delete this header (keep the shebang).
set -u

INPUT="$(cat 2>/dev/null || true)"

if command -v jq >/dev/null 2>&1; then
  FILE="$(printf '%s' "$INPUT" | jq -r '.tool_input.file_path // empty' 2>/dev/null)"
elif command -v python3 >/dev/null 2>&1; then
  FILE="$(printf '%s' "$INPUT" | python3 -I -c 'import json,sys
try: print(json.load(sys.stdin).get("tool_input",{}).get("file_path",""))
except Exception: print("")' 2>/dev/null)"
else
  exit 0
fi

[ -n "${FILE:-}" ] && [ -f "$FILE" ] || exit 0
ROOT="${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
cd "$ROOT" 2>/dev/null || exit 0

# Skip generated, vendored and build output.
case "$FILE" in
  */node_modules/*|*/dist/*|*/build/*|*/.next/*|*/target/*|*/vendor/*|*/generated/*|*.generated.*|*.lock) exit 0 ;;
esac

case "$FILE" in
  *.ts|*.tsx|*.js|*.jsx|*.mjs|*.cjs|*.json|*.css|*.md|*.yml|*.yaml)
    # {{FORMAT_CMD_WEB}}  e.g. npx prettier --write "$FILE"
    #                     or run inside the dev container so versions match CI:
    #                     docker compose exec -T app npx prettier --write "/app/${FILE#$ROOT/}"
    : ;;
  *.rs)
    # {{FORMAT_CMD_RUST}}  e.g. rustfmt --edition 2024 "$FILE"
    : ;;
  *.py)
    # {{FORMAT_CMD_PY}}    e.g. ruff format "$FILE"
    : ;;
  *.go)
    # {{FORMAT_CMD_GO}}    e.g. gofmt -w "$FILE"
    : ;;
  *.dart)
    # {{FORMAT_CMD_DART}}  e.g. dart format "$FILE"
    : ;;
esac >/dev/null 2>&1

exit 0
