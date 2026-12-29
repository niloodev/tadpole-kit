#!/usr/bin/env bash
# TEMPLATE: PostToolUse auto-format hook. Target: .claude/hooks/format.sh.
# Formats the file the agent just edited with the SAME formatter and version CI uses.
# Never blocks the edit: every path ends in exit 0. Needs no jq and no python.
# Keep one branch per language the project uses, put its command in place of the ":" line, and delete
# the other branches. Delete this header (keep the shebang).
set -u

INPUT="$(cat 2>/dev/null || true)"

# The edited path, read from the hook JSON. Backslashes become slashes, so Windows paths work.
FILE="$(printf '%s' "$INPUT" | tr -d '\n' \
  | sed -En 's/.*"file_path"[[:space:]]*:[[:space:]]*"(([^"\\]|\\.)*)".*/\1/p' \
  | sed 's/\\\\/\//g; s/\\"/"/g; s/\\\//\//g' | tr '\\' '/')"
[ -n "$FILE" ] || exit 0

ROOT="${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
ROOT="$(printf '%s' "$ROOT" | tr '\\' '/')"
ROOT="${ROOT%/}"
cd "$ROOT" 2>/dev/null || exit 0

# Only files inside the project.
REAL="$(pwd -P 2>/dev/null || pwd)"
case "$FILE" in
  *"/../"*) exit 0 ;;
  "$ROOT"/*) REL="${FILE#"$ROOT"/}" ;;
  "$REAL"/*) REL="${FILE#"$REAL"/}" ;;
  /*|?:/*) exit 0 ;;
  *) REL="$FILE" ;;
esac
[ -f "$REL" ] || exit 0

# Skip generated, vendored and build output.
case "/$REL" in
  */node_modules/*|*/dist/*|*/build/*|*/.next/*|*/target/*|*/vendor/*|*/generated/*|*.generated.*|*.lock) exit 0 ;;
esac

# Docs are not formatted here: a formatter that reflows Markdown can push a doc over its line cap.
case "$REL" in
  *.ts|*.tsx|*.js|*.jsx|*.mjs|*.cjs|*.json|*.css|*.yml|*.yaml)
    # {{FORMAT_CMD_WEB}}  e.g. npx prettier --write "$REL"
    #                     or inside the dev container so versions match CI:
    #                     docker compose exec -T app npx prettier --write "/app/$REL"
    : ;;
  *.rs)
    # {{FORMAT_CMD_RUST}}  e.g. rustfmt --edition 2024 "$REL"
    : ;;
  *.py)
    # {{FORMAT_CMD_PY}}    e.g. ruff format "$REL"
    : ;;
  *.go)
    # {{FORMAT_CMD_GO}}    e.g. gofmt -w "$REL"
    : ;;
  *.dart)
    # {{FORMAT_CMD_DART}}  e.g. dart format "$REL"
    : ;;
esac >/dev/null 2>&1

exit 0
