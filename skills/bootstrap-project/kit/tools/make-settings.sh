#!/usr/bin/env bash
# Prints the .claude/settings.json for a project. Deterministic, needs no jq.
#   bash make-settings.sh [--allow "<command>"]... [--services] [--format-hook] [--gate] > .claude/settings.json
#   --allow "<command>"   a command agents may run without asking, with any arguments. Pass one per safe
#                         verb of the entry point ("./scripts/dev.sh lint", "cargo test", "npm run build").
#                         Never pass a verb that deletes data, migrates, deploys or publishes.
#   --services            the project runs services with Docker: allow read-only "docker compose ps|logs"
#   --format-hook         .claude/hooks/format.sh is installed: run it after every edit
#   --gate                .claude/hooks/review-gate.sh is installed: run it when the agent stops
# Read-only git commands are always allowed. Hooks are called through bash, so they work in a checkout
# that lost the executable bit. For an existing settings.json, merge this output by hand.
set -u

allow=""
services=0; format=0; gate=0
esc() { printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'; }
add() { allow="${allow}      \"Bash($(esc "$1"):*)\",
"; }

while [ $# -gt 0 ]; do
  case "$1" in
    --allow)
      [ $# -ge 2 ] && [ -n "$2" ] || { echo "make-settings: --allow needs a command" >&2; exit 2; }
      case "$2" in
        *deploy*|*publish*|*migrate*|*reset*|*prod*|*"rm "*|*" push"*)
          echo "make-settings: refusing to allow \"$2\" without asking (deploys, publishes, migrates or deletes)" >&2; exit 2 ;;
      esac
      add "$2"; shift 2 ;;
    --services) services=1; shift ;;
    --format-hook) format=1; shift ;;
    --gate) gate=1; shift ;;
    *) echo "make-settings: unknown option $1" >&2; exit 2 ;;
  esac
done

add "git status"; add "git diff"; add "git log"; add "git ls-files"
if [ "$services" -eq 1 ]; then add "docker compose ps"; add "docker compose logs"; fi
if [ "$gate" -eq 1 ]; then
  allow="${allow}      \"Bash(bash .claude/hooks/review-gate.sh --mark)\",
"
fi
allow="$(printf '%s' "$allow" | sed '$ s/,$//')"

echo '{'
echo '  "$schema": "https://json.schemastore.org/claude-code-settings.json",'
echo '  "permissions": {'
echo '    "allow": ['
printf '%s\n' "$allow"
echo '    ],'
echo '    "deny": ['
echo '      "Read(./.env)",'
echo '      "Read(./.env.local)"'
echo '    ]'
if [ "$format" -eq 0 ] && [ "$gate" -eq 0 ]; then
  echo '  }'
  echo '}'
  exit 0
fi
echo '  },'
echo '  "hooks": {'
if [ "$format" -eq 1 ]; then
  echo '    "PostToolUse": ['
  echo '      {'
  echo '        "matcher": "Edit|Write",'
  echo '        "hooks": ['
  echo '          {'
  echo '            "type": "command",'
  echo '            "command": "bash \"$CLAUDE_PROJECT_DIR/.claude/hooks/format.sh\"",'
  echo '            "timeout": 60'
  echo '          }'
  echo '        ]'
  echo '      }'
  if [ "$gate" -eq 1 ]; then echo '    ],'; else echo '    ]'; fi
fi
if [ "$gate" -eq 1 ]; then
  echo '    "Stop": ['
  echo '      {'
  echo '        "hooks": ['
  echo '          {'
  echo '            "type": "command",'
  echo '            "command": "bash \"$CLAUDE_PROJECT_DIR/.claude/hooks/review-gate.sh\"",'
  echo '            "statusMessage": "Checking whether this change needs review...",'
  echo '            "timeout": 60'
  echo '          }'
  echo '        ]'
  echo '      }'
  echo '    ]'
fi
echo '  }'
echo '}'
