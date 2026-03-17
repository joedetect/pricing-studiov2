# Permissions Model

This document explains how Claude Code's permissions work in projects based on the `claude-code-starter` template, and how to modify them safely.

## Why a Strict Allowlist?

This template uses a **default-deny** permissions model. Claude Code can only run commands that are explicitly approved. Everything else is blocked.

We chose this approach because:

- **Explicit is safer than implicit.** Knowing exactly what Claude can run is easier to audit than trying to block every dangerous command.
- **Blast radius is contained.** If Claude misinterprets a request, the allowlist limits what damage is possible.
- **Compliance is simpler.** Security reviews can examine a short allowlist instead of reasoning about an infinite space of possible commands.
- **Teams stay aligned.** Everyone uses the same base policy, with controlled exceptions.

## How `settings.json` Works

The `.claude/settings.json` file is Claude Code's built-in permissions mechanism. It has two lists:

```json
{
  "permissions": {
    "allow": ["git *", "npm *", "python *"],
    "deny": ["curl *", "rm -rf *", "sudo *"]
  }
}
```

- **`allow`** — Glob patterns for commands Claude can execute without prompting
- **`deny`** — Glob patterns for commands that are always blocked

### Permission Hierarchy

Claude Code settings follow a hierarchy (highest priority first):

1. **Enterprise settings** — Set by organization admins, cannot be overridden
2. **User settings** — In `~/.claude/settings.json`, personal to each developer
3. **Project settings** — In `.claude/settings.json` (this template), shared via git

The most restrictive rule wins. If the enterprise policy denies `curl *`, the project settings cannot override it.

### How Patterns Match

- `git *` matches `git status`, `git commit -m "msg"`, etc.
- `*` is a glob wildcard matching any characters
- Patterns are matched against the full command string
- Deny rules take precedence over allow rules at the same level

## How Hooks Differ from Settings

Settings and hooks serve different purposes:

| Aspect | `settings.json` | Hooks |
|--------|-----------------|-------|
| Mechanism | Built-in to Claude Code | Custom scripts you write |
| Matching | Glob patterns | Any logic you want (regex, API calls, etc.) |
| Scope | Command allowlist/denylist | Pre-call validation, post-call logging, anything |
| Override | Follows hierarchy (enterprise > user > project) | Runs regardless of hierarchy |
| Auditability | Static file, easy to review | Executable code, needs code review |

**In this template, both are used together:**

- `settings.json` provides the baseline allow/deny rules
- `pre-tool-call.sh` adds a second layer of validation with more expressive matching
- `post-tool-call.sh` adds audit logging that settings alone can't provide

## Requesting a New Command

To add a new command to the allowlist:

### 1. Determine Where to Add It

- If it's a simple binary name (e.g., `make`, `cargo`), add it to **both**:
  - `.claude/settings.json` in the `allow` array
  - `.claude/hooks/pre-tool-call.sh` in the `ALLOWED_COMMANDS` array
- If it needs conditional logic (e.g., "allow `docker build` but not `docker rm`"), add a pattern to `ALLOWED_PATTERNS` in `pre-tool-call.sh`

### 2. Submit a PR

Create a PR with:

- The specific change to settings.json and/or pre-tool-call.sh
- **Why** the command is needed (link to a ticket or describe the use case)
- **What risks** the command introduces (e.g., "docker build can access the network")
- **Who reviewed** the security implications

### 3. Get Approval

PRs that modify permissions files require approval from:

- [PLACEHOLDER — your security team or platform engineering team]

## Auditing Claude Code Activity

### Viewing the Audit Log

Every tool invocation is logged to `.claude/logs/audit.log`:

```
[2026-03-13T14:30:22Z] tool=Bash exit_code=0
[2026-03-13T14:30:25Z] tool=Edit exit_code=0
[2026-03-13T14:30:28Z] tool=Bash exit_code=1
```

### What's Logged

- **Tool name** — Which Claude Code tool was invoked (Bash, Edit, Write, Read, etc.)
- **Timestamp** — UTC ISO-8601 timestamp
- **Exit code** — Whether the tool succeeded (0) or failed (nonzero)

### What's NOT Logged by Default

- The actual command that was run (add this to `post-tool-call.sh` if needed)
- The output of the command
- File contents that were read or written

If your compliance requirements need more detailed logging, extend `post-tool-call.sh` to capture additional environment variables.

### Log Retention

The audit log is gitignored (`.claude/logs/` is in `.gitignore`). Logs exist only on the developer's local machine. If you need centralized log collection:

1. Extend `post-tool-call.sh` to send entries to your logging infrastructure
2. Or configure a log shipper to watch `.claude/logs/audit.log`
