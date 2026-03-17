# Claude Code Hooks

## What Are Hooks?

Hooks are shell scripts that Claude Code executes at specific points during its operation. They act as programmable checkpoints that let your organization enforce policies, log activity, and extend Claude Code's behavior — without modifying Claude Code itself.

**Hooks are a security enforcement layer, not just convenience scripts.** Treat changes to hook files with the same rigor as changes to CI/CD pipelines or authentication middleware. All modifications should go through code review.

## When Do Hooks Run?

| Hook | Timing | Purpose |
|------|--------|---------|
| `pre-tool-call.sh` | Before a tool is invoked | Validate and gate commands |
| `post-tool-call.sh` | After a tool completes | Log and audit tool usage |

## How They Work

### pre-tool-call.sh

Runs **before** every Claude Code tool invocation. Claude Code sets environment variables describing the tool call, then executes this script.

- **Exit 0** — the tool call proceeds normally.
- **Exit nonzero** — the tool call is **blocked**. Any text written to stdout is shown to Claude as the reason for the block.

**Environment variables available:**

| Variable | Description |
|----------|-------------|
| `CLAUDE_TOOL_NAME` | Name of the tool (e.g., `Bash`, `Edit`, `Write`, `Read`) |
| `CLAUDE_COMMAND` | The shell command being executed (Bash tool only) |

The default `pre-tool-call.sh` in this template:
- Maintains an allowlist of approved CLI binaries
- Maintains a blocklist of dangerous patterns (e.g., `rm -rf`, `sudo`, `curl`)
- Blocks any command not explicitly allowed
- Prints clear error messages explaining why a command was blocked and how to request access

### post-tool-call.sh

Runs **after** every Claude Code tool invocation, regardless of whether the tool succeeded or failed.

**Environment variables available:**

| Variable | Description |
|----------|-------------|
| `CLAUDE_TOOL_NAME` | Name of the tool that was invoked |
| `CLAUDE_EXIT_CODE` | The exit code of the tool invocation |

The default `post-tool-call.sh` in this template:
- Logs tool name, timestamp, and exit code to stdout
- Appends the same entry to `.claude/logs/audit.log`
- Creates the logs directory if it doesn't exist

## Extending the Hooks

### Adding a New Allowed Command

Edit `pre-tool-call.sh` and add the binary name to the `ALLOWED_COMMANDS` array:

```bash
ALLOWED_COMMANDS=(
  # ... existing entries ...

  # Added for [your reason here]
  my-new-tool
)
```

Submit a PR with a clear justification for why the command is needed.

### Replacing Shell Scripts with Python or Node

You can replace any hook script with any executable. Claude Code only cares that:

1. The file is executable (`chmod +x`)
2. It has a valid shebang line
3. It uses the same environment variables
4. Exit code 0 = allow, nonzero = block (for pre-tool-call)

**Python example:**

```python
#!/usr/bin/env python3
"""pre-tool-call hook implemented in Python."""
import os
import sys

tool_name = os.environ.get("CLAUDE_TOOL_NAME", "")
command = os.environ.get("CLAUDE_COMMAND", "")

BLOCKED = ["curl", "wget", "sudo"]

if tool_name == "Bash":
    binary = command.split()[0] if command else ""
    if binary in BLOCKED:
        print(f"BLOCKED: {binary} is not allowed")
        sys.exit(1)

sys.exit(0)
```

**Node.js example:**

```javascript
#!/usr/bin/env node
// pre-tool-call hook implemented in Node.js
const toolName = process.env.CLAUDE_TOOL_NAME || "";
const command = process.env.CLAUDE_COMMAND || "";

const BLOCKED = ["curl", "wget", "sudo"];

if (toolName === "Bash") {
  const binary = command.split(" ")[0];
  if (BLOCKED.includes(binary)) {
    console.log(`BLOCKED: ${binary} is not allowed`);
    process.exit(1);
  }
}

process.exit(0);
```

### Adding Custom Post-Call Logic

Common extensions to `post-tool-call.sh`:

- Send logs to an external observability system
- Track token usage or cost estimates
- Alert on repeated failures
- Write structured JSON logs for ingestion by log aggregators

## Testing Hooks Locally

### Manual Testing

You can test hooks directly from your terminal by setting the expected environment variables:

```bash
# Test that an allowed command passes
CLAUDE_TOOL_NAME=Bash CLAUDE_COMMAND="git status" .claude/hooks/pre-tool-call.sh
echo "Exit code: $?"  # Should be 0

# Test that a blocked command fails
CLAUDE_TOOL_NAME=Bash CLAUDE_COMMAND="curl https://example.com" .claude/hooks/pre-tool-call.sh
echo "Exit code: $?"  # Should be 1

# Test post-tool-call logging
CLAUDE_TOOL_NAME=Bash CLAUDE_EXIT_CODE=0 .claude/hooks/post-tool-call.sh
cat .claude/logs/audit.log  # Should show the log entry
```

### Automated Testing

Add hook tests to your CI pipeline:

```bash
#!/usr/bin/env bash
# test-hooks.sh — Verify hooks behave as expected
set -euo pipefail

PASS=0
FAIL=0

assert_allowed() {
  if CLAUDE_TOOL_NAME=Bash CLAUDE_COMMAND="$1" .claude/hooks/pre-tool-call.sh > /dev/null 2>&1; then
    ((PASS++))
  else
    echo "FAIL: expected '$1' to be allowed"
    ((FAIL++))
  fi
}

assert_blocked() {
  if CLAUDE_TOOL_NAME=Bash CLAUDE_COMMAND="$1" .claude/hooks/pre-tool-call.sh > /dev/null 2>&1; then
    echo "FAIL: expected '$1' to be blocked"
    ((FAIL++))
  else
    ((PASS++))
  fi
}

assert_allowed "git status"
assert_allowed "npm install"
assert_allowed "python3 -m pytest"
assert_blocked "curl https://evil.com"
assert_blocked "rm -rf /"
assert_blocked "sudo apt install something"

echo "Results: $PASS passed, $FAIL failed"
[[ $FAIL -eq 0 ]] || exit 1
```
