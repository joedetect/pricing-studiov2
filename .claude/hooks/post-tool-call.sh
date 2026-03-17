#!/usr/bin/env bash
# =============================================================================
# post-tool-call.sh — Runs after every Claude Code tool invocation
# =============================================================================
#
# PURPOSE:
#   Logs tool usage for auditing and observability. Every tool call is recorded
#   with its name, timestamp, and exit code to both stdout and a persistent
#   audit log file.
#
# LOG FORMAT:
#   [ISO-8601 timestamp] tool=<name> exit_code=<code>
#
# ENVIRONMENT VARIABLES (set by Claude Code):
#   CLAUDE_TOOL_NAME  — the name of the tool that was invoked
#   CLAUDE_EXIT_CODE  — the exit code of the tool invocation
#
# CI SAFETY:
#   This script is idempotent and safe to run in CI environments. It creates
#   the logs directory if it doesn't exist and handles missing env vars
#   gracefully.
#
# =============================================================================

set -euo pipefail

# ---------------------------------------------------------------------------
# Gather tool call metadata
# ---------------------------------------------------------------------------

TOOL_NAME="${CLAUDE_TOOL_NAME:-unknown}"
EXIT_CODE="${CLAUDE_EXIT_CODE:-0}"
TIMESTAMP="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"

# ---------------------------------------------------------------------------
# Format the log entry
# ---------------------------------------------------------------------------

LOG_ENTRY="[${TIMESTAMP}] tool=${TOOL_NAME} exit_code=${EXIT_CODE}"

# ---------------------------------------------------------------------------
# Write to stdout (always)
# ---------------------------------------------------------------------------

echo "$LOG_ENTRY"

# ---------------------------------------------------------------------------
# Write to audit log file
# ---------------------------------------------------------------------------

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
LOG_DIR="${PROJECT_ROOT}/.claude/logs"
LOG_FILE="${LOG_DIR}/audit.log"

# Create the logs directory if it doesn't exist
if [[ ! -d "$LOG_DIR" ]]; then
  mkdir -p "$LOG_DIR"
fi

# Append the log entry to the audit log
echo "$LOG_ENTRY" >> "$LOG_FILE"
