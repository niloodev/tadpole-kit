#!/usr/bin/env bash
# Prints the .claude/settings.json for a project. Deterministic, needs no jq.
#   bash make-settings.sh [--allow "<command>"]... [--allow-args "<command>"]... [--services]
#                         [--format-hook] [--gate] > .claude/settings.json
#   --allow "<command>"        a command agents may run without asking, exactly as written. Pass one per
#                              safe verb of the entry point ("./scripts/dev.sh lint", "make test").
#   --allow-args "<command>"   the same, followed by any arguments. Only for commands whose arguments
#                              cannot start another program. Not for make, just or npm scripts that
#                              forward arguments: `make test SHELL=...` or `make run ARGS=...` runs
#                              anything. Fine for `cargo test`, `go test`, `pytest`.
#   --services                 the project runs services with Docker: allow read-only "docker compose ps|logs"
#   --format-hook              .claude/hooks/format.sh is installed: run it after every edit
#   --gate                     .claude/hooks/review-gate.sh is installed: run it when the agent stops,
#                              and record a baseline when a session starts
# A command is refused when one of its words says it deploys, publishes, pushes, commits, migrates or
# deletes, or when it starts with a shell. Those stay behind a question.
# Read-only git commands are always allowed (note: `git diff --output=<file>` can still write a file). Hooks are called through bash, so they work in a checkout
# that lost the executable bit. For an existing settings.json, merge this output by hand.
set -u

allow=""
services=0; format=0; gate=0
esc() { printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'; }
add() { # rule text, already complete
  allow="${allow}      \"$(esc "$1")\",
"
}
refuse() { echo "make-settings: refusing to allow \"$1\" without asking ($2)" >&2; exit 2; }
check() { # command
  [ -n "$1" ] || { echo "make-settings: an allow option needs a command" >&2; exit 2; }
  case "$1" in --*) echo "make-settings: an allow option needs a command, got $1" >&2; exit 2 ;; esac
  if printf '%s' "$1" | LC_ALL=C grep -q '[[:cntrl:]]'; then refuse "$1" "control character"; fi
  lower="$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]')"
  case "${lower%% *}" in
    sh|bash|zsh|sudo|eval|env|xargs|curl|wget) refuse "$1" "it starts with \"${lower%% *}\"" ;;
  esac
  # Words are split on spaces, ":" and "/", so "db:drop" is caught and "--release" or "dev.sh" are not.
  for word in $(printf '%s' "$lower" | tr ':/' '  '); do
    case "$word" in
      deploy|publish|release|migrate|migration|reset|drop|destroy|wipe|delete|prod|production|push|commit|rm|sudo|apply)
        refuse "$1" "the word \"$word\"" ;;
    esac
  done
}

while [ $# -gt 0 ]; do
  case "$1" in
    --allow) check "${2:-}"; add "Bash($2)"; shift 2 ;;
    --allow-args)
      check "${2:-}"
      case "$2" in
        make|make\ *|just|just\ *|npm\ run*|pnpm\ *|yarn\ *|./*|sh\ *)
          refuse "$2 <any arguments>" "its arguments can start another program; use --allow" ;;
      esac
      add "Bash($2:*)"; shift 2 ;;
    --services) services=1; shift ;;
    --format-hook) format=1; shift ;;
    --gate) gate=1; shift ;;
    *) echo "make-settings: unknown option $1" >&2; exit 2 ;;
  esac
done

add "Bash(git status:*)"; add "Bash(git diff:*)"; add "Bash(git log:*)"; add "Bash(git ls-files:*)"
if [ "$services" -eq 1 ]; then add "Bash(docker compose ps:*)"; add "Bash(docker compose logs:*)"; fi
if [ "$gate" -eq 1 ]; then add "Bash(bash .claude/hooks/review-gate.sh --mark)"; fi
allow="$(printf '%s' "$allow" | sed '$ s/,$//')"

echo '{'
echo '  "$schema": "https://json.schemastore.org/claude-code-settings.json",'
echo '  "permissions": {'
echo '    "allow": ['
printf '%s\n' "$allow"
echo '    ],'
echo '    "deny": ['
echo '      "Read(./.env)",'
echo '      "Read(./.env.local)",'
echo '      "Read(./.env.development)",'
echo '      "Read(./.env.production)"'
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
  echo '    "SessionStart": ['
  echo '      {'
  echo '        "matcher": "startup",'
  echo '        "hooks": ['
  echo '          {'
  echo '            "type": "command",'
  echo '            "command": "bash \"$CLAUDE_PROJECT_DIR/.claude/hooks/review-gate.sh\" --baseline",'
  echo '            "timeout": 60'
  echo '          }'
  echo '        ]'
  echo '      }'
  echo '    ],'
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
