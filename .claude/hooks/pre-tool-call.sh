#!/usr/bin/env bash
# =============================================================================
# pre-tool-call.sh — Runs before every Claude Code tool invocation
# =============================================================================
#
# PURPOSE:
#   Validates that the command Claude is about to execute is on an approved
#   allowlist. If the command is not allowed, the script exits with a nonzero
#   status, blocking the tool call.
#
# HOW IT WORKS:
#   Claude Code passes tool call information via environment variables:
#     CLAUDE_TOOL_NAME  — the name of the tool (e.g., "Bash", "Edit", "Write")
#     CLAUDE_COMMAND    — the shell command being executed (for Bash tool calls)
#
# HOW TO EXTEND:
#   To allow additional commands, add patterns to the ALLOWED_COMMANDS array
#   below. Patterns are matched against the first token (binary name) of the
#   command. For more complex matching, add entries to ALLOWED_PATTERNS as
#   extended grep patterns matched against the full command string.
#
# =============================================================================

set -euo pipefail

# ---------------------------------------------------------------------------
# Configuration: Approved command allowlist
# ---------------------------------------------------------------------------

# Simple binary names — the first word of the command is checked against these.
# Add new entries here when your team needs access to additional CLI tools.
ALLOWED_COMMANDS=(
  # Version control
  git

  # React / Node.js frontend
  npm
  npx
  node

  # FastAPI / Python backend
  python
  python3
  pip
  pip3
  uv
  uvicorn
  pytest
  ruff
  mypy
  alembic

  # Docker (local development)
  docker

  # PostgreSQL client
  psql

  # File inspection (read-only)
  cat
  ls
  head
  tail
  less
  find
  grep
  rg
  wc
  diff
  file
  stat
  tree

  # File manipulation (within project)
  mkdir
  touch
  cp
  mv
  echo
  printf
  tee

  # Shell utilities
  test
  sort
  uniq
  basename
  dirname
  pwd
  date
  which
  env
  true
  false
  chmod
  sed
  awk
  tr
  cut
  xargs
)

# Extended patterns — full command is matched against these (egrep syntax).
# Use these for more nuanced rules, e.g., allowing rm only for specific paths.
ALLOWED_PATTERNS=(
  # Allow rm for individual files (not recursive force-delete)
  "^rm [^-]"
  "^rm -f [^/]"
  # Allow docker compose subcommands (but not raw docker rm/rmi — blocked below)
  "^docker compose "
)

# ---------------------------------------------------------------------------
# Blocked patterns — commands that are NEVER allowed, even if the binary
# name is in the allowlist. These are checked first and take priority.
# ---------------------------------------------------------------------------
BLOCKED_PATTERNS=(
  "rm -rf"
  "rm -fr"
  "rm -r /"
  "rm -rf /"
  "sudo "
  "curl "
  "wget "
  "> /etc/"
  "> /usr/"
  "> /bin/"
  "> /sbin/"
  ">> /etc/"
  ">> /usr/"
  ">> /bin/"
  "chmod 777"
  "git push --force"
  "git push -f "
  "git reset --hard"
  "shutdown"
  "reboot"
  "mkfs"
  "dd if="
  # Database migration execution is blocked — generation is allowed
  "alembic upgrade"
  "alembic downgrade"
  # Destructive Docker commands
  "docker rm "
  "docker rmi "
  "docker compose down -v"
)

# ---------------------------------------------------------------------------
# Main logic
# ---------------------------------------------------------------------------

# Only validate Bash tool calls — other tools (Edit, Write, Read) are handled
# by Claude Code's built-in permissions and don't execute arbitrary commands.
TOOL_NAME="${CLAUDE_TOOL_NAME:-}"
COMMAND="${CLAUDE_COMMAND:-}"

if [[ "$TOOL_NAME" != "Bash" ]]; then
  exit 0
fi

if [[ -z "$COMMAND" ]]; then
  exit 0
fi

# Extract the first token (binary name) from the command
BINARY="$(echo "$COMMAND" | awk '{print $1}')"

# Check blocked patterns first — these always reject
for pattern in "${BLOCKED_PATTERNS[@]}"; do
  if echo "$COMMAND" | grep -qE "$pattern"; then
    echo "BLOCKED by pre-tool-call hook"
    echo "  Command: $COMMAND"
    echo "  Matched blocked pattern: $pattern"
    echo ""
    echo "This command is not permitted by your organization's Claude Code policy."
    echo "If you believe this command should be allowed, submit a PR to update"
    echo ".claude/hooks/pre-tool-call.sh with your use case."
    exit 1
  fi
done

# Check if the binary is in the allowlist
for allowed in "${ALLOWED_COMMANDS[@]}"; do
  if [[ "$BINARY" == "$allowed" ]]; then
    exit 0
  fi
done

# Check extended patterns
for pattern in "${ALLOWED_PATTERNS[@]}"; do
  if echo "$COMMAND" | grep -qE "$pattern"; then
    exit 0
  fi
done

# If we reach here, the command is not on any allowlist
echo "BLOCKED by pre-tool-call hook"
echo "  Command: $COMMAND"
echo "  Binary:  $BINARY"
echo ""
echo "This command is not on the approved allowlist."
echo "Allowed binaries: ${ALLOWED_COMMANDS[*]}"
echo ""
echo "To request access to a new command:"
echo "  1. Add it to ALLOWED_COMMANDS in .claude/hooks/pre-tool-call.sh"
echo "  2. Submit a PR with justification for the change"
exit 1
