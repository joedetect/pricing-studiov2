# MCP Server Configuration

This guide covers how to configure Model Context Protocol (MCP) servers for Claude Code in your project.

## What Is MCP?

MCP (Model Context Protocol) is an open protocol that lets Claude Code connect to external tools and data sources. Instead of Claude only being able to run shell commands and edit files, MCP servers give Claude access to:

- Internal APIs and services
- Issue trackers (Jira, Linear, GitHub Issues)
- Knowledge bases (Confluence, Notion)
- Databases
- Custom tooling specific to your organization

Each MCP server runs as a local process that Claude Code communicates with using a standardized protocol. This means Claude can query your Jira board, look up documentation, or check service status — all within a coding session.

## How `.mcp.json` Works

The `.mcp.json` file in the project root defines which MCP servers Claude Code should connect to. Each entry specifies:

```json
{
  "mcpServers": {
    "server-name": {
      "command": "executable-to-run",
      "args": ["arg1", "arg2"],
      "env": {
        "API_KEY": "value"
      }
    }
  }
}
```

| Field | Description |
|-------|-------------|
| `command` | The executable that starts the MCP server |
| `args` | Arguments passed to the command |
| `env` | Environment variables set for the server process |

Claude Code starts each configured MCP server as a subprocess when it launches and communicates with it over stdio.

## Configuring a Server

### Step 1: Choose a Server

This template includes commented-out stubs for common integrations. Here are examples for common setups:

**Internal REST API:**
```json
{
  "mcpServers": {
    "internal-api": {
      "command": "npx",
      "args": ["-y", "@your-org/mcp-internal-api"],
      "env": {
        "API_BASE_URL": "https://api.internal.your-company.com",
        "API_TOKEN": "your-token-here"
      }
    }
  }
}
```

**Atlassian (Jira/Confluence):**
```json
{
  "mcpServers": {
    "atlassian": {
      "command": "npx",
      "args": ["-y", "@anthropic/mcp-atlassian"],
      "env": {
        "JIRA_URL": "https://your-company.atlassian.net",
        "JIRA_EMAIL": "your-email@company.com",
        "JIRA_API_TOKEN": "your-api-token"
      }
    }
  }
}
```

**Database:**
```json
{
  "mcpServers": {
    "database": {
      "command": "npx",
      "args": ["-y", "@your-org/mcp-database", "--read-only"],
      "env": {
        "DATABASE_URL": "postgresql://user:pass@localhost:5432/mydb"
      }
    }
  }
}
```

**Linear:**
```json
{
  "mcpServers": {
    "linear": {
      "command": "npx",
      "args": ["-y", "@anthropic/mcp-linear"],
      "env": {
        "LINEAR_API_KEY": "lin_api_your-key-here"
      }
    }
  }
}
```

**Notion:**
```json
{
  "mcpServers": {
    "notion": {
      "command": "npx",
      "args": ["-y", "@anthropic/mcp-notion"],
      "env": {
        "NOTION_API_KEY": "ntn_your-key-here"
      }
    }
  }
}
```

### Step 2: Add Credentials Securely

**Never commit API tokens or credentials to `.mcp.json`.**

Options for managing credentials:

1. **Environment variables** — Reference env vars that are set in your shell profile:
   ```json
   "env": {
     "API_TOKEN": "${INTERNAL_API_TOKEN}"
   }
   ```

2. **Local override** — Use a `.mcp.local.json` file (add it to `.gitignore`) that overrides the committed configuration with real credentials.

3. **Secret manager** — Have the MCP server itself fetch credentials from your secret manager at startup.

### Step 3: Test the Connection

After configuring a server:

```bash
# Start Claude Code — it will attempt to connect to all configured MCP servers
claude

# Ask Claude to use the MCP server
# For example, if you configured a Jira server:
> List my open Jira tickets

# Check for connection errors in Claude Code's output
# If the server fails to start, you'll see an error message
```

### Step 4: Remove the Example Entry

The template includes a `local-dev` example entry. Remove it once you've configured your actual MCP servers:

```json
{
  "mcpServers": {
    "your-actual-server": {
      "command": "...",
      "args": ["..."],
      "env": {}
    }
  }
}
```

## Security Considerations

MCP servers are powerful — they give Claude Code access to external systems. Treat them with the same caution as any integration that handles credentials and data.

### Before Connecting Any MCP Server

- **Review the server's source code** or documentation. Understand what capabilities it exposes to Claude.
- **Use read-only access where possible.** If you only need Claude to read from Jira, don't give it write access.
- **Scope credentials narrowly.** Use API tokens with the minimum permissions needed. Create service accounts rather than using personal tokens.
- **Never commit credentials.** Use environment variables or secret managers.
- **Test in a non-production environment first.** Connect to staging or dev instances before production.

### What MCP Servers Can Do

An MCP server can expose any capability to Claude, including:

- Reading data from external systems
- Writing or modifying data in external systems
- Executing queries or commands
- Accessing files or resources outside the project

This is why every MCP server must be reviewed before being added to a shared project configuration.

## Approval Process

Before adding a new MCP server to `.mcp.json` in a shared repository:

1. **Open a request** — File a ticket or start a discussion describing which MCP server you want to add, why, and what access level it needs.

2. **Security review** — [PLACEHOLDER — your security team] reviews the MCP server for:
   - What capabilities does it expose?
   - What credentials does it require?
   - Is the server from a trusted source?
   - What data can it access?

3. **Approval and PR** — After approval, submit a PR adding the server configuration (without credentials) to `.mcp.json`. Include:
   - Link to the approval ticket
   - Documentation for how team members should set up their credentials
   - Instructions for verifying the connection works

4. **Team notification** — After merging, notify the team so they can set up their local credentials.
