# Developer Onboarding Guide

This guide walks you through using Claude Code on a project based on the `claude-code-starter` template.

## Prerequisites

Before you begin, make sure you have:

- **Claude Code installed** — Install via `npm install -g @anthropic-ai/claude-code`
- **Authentication configured** — Run `claude` once and follow the prompts to authenticate, or set the `ANTHROPIC_API_KEY` environment variable
- **Git configured** — You need a working git setup with SSH or HTTPS credentials for your repositories
- **Node.js** (v18+) — For the React frontend
- **Python** (3.11+) — For the FastAPI backend
- **Docker and Docker Compose** — For running PostgreSQL locally (and optionally the full stack)

## Cloning and Initializing Your Project

If your project was created from the `claude-code-starter` template, all the Claude Code configuration files are already in place.

```bash
# Clone the repository
git clone git@github.com:your-org/your-project.git
cd your-project

# Verify the Claude Code configuration exists
ls -la .claude/
# You should see: settings.json, hooks/

# Make sure hook scripts are executable
chmod +x .claude/hooks/*.sh
```

If the `.claude/` directory or `CLAUDE.md` is missing, your project may not have been set up from the template. Contact your team lead.

## Setting Up the Development Environment

### 1. Start PostgreSQL

```bash
docker compose up -d db
```

This starts a PostgreSQL 16 instance on `localhost:5432` with default dev credentials (`postgres`/`postgres`, database `app_dev`).

### 2. Set Up the Backend

```bash
cd backend
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt

# Copy the example env file and fill in values
cp .env.example .env

# Run the dev server
uvicorn app.main:app --reload --port 8000
```

The API docs will be available at `http://localhost:8000/docs`.

### 3. Set Up the Frontend

```bash
cd frontend
npm install

# Run the dev server
npm run dev
```

The frontend will be available at `http://localhost:5173` (Vite) or `http://localhost:3000` (Next.js).

## What the `.claude/` Directory Does

The `.claude/` directory contains all configuration that controls how Claude Code behaves in your project:

| File | Purpose |
|------|---------|
| `settings.json` | Defines which CLI commands Claude is allowed and denied to run |
| `hooks/pre-tool-call.sh` | Validates every command before execution against an allowlist |
| `hooks/post-tool-call.sh` | Logs every tool call for auditing |
| `logs/audit.log` | Auto-generated log of all Claude Code tool invocations (gitignored) |

**Do not delete the `.claude/` directory.** It contains your project's security guardrails. Without it, Claude Code operates without the organizational policies your team has configured.

## Running Claude Code

### Starting a Session

```bash
cd your-project
claude
```

Claude Code reads `CLAUDE.md` automatically when it starts. This file tells Claude about your project — its structure, tech stack (React + FastAPI + PostgreSQL), coding conventions, and what it should and shouldn't do.

### What to Expect

- **Claude knows your stack.** It understands the React/FastAPI/PostgreSQL architecture and will follow the conventions defined in `CLAUDE.md` — TypeScript for frontend, Pydantic schemas for API contracts, SQLAlchemy for database models.
- **Some commands will be blocked.** If Claude tries to run a command that's not on the allowlist (e.g., `curl`, `rm -rf`, `alembic upgrade`), the pre-tool-call hook will block it and explain why.
- **Migrations are generate-only.** Claude can create Alembic migration files but cannot execute them. You must review and run migrations yourself.
- **Everything is logged.** Every tool invocation is recorded in `.claude/logs/audit.log` with a timestamp and exit code.
- **Claude will ask when unsure.** The rules tell Claude to ask rather than guess when something is ambiguous.

### Common Workflows

```bash
# Ask Claude to create a new API endpoint
claude "Create a GET /api/users endpoint that returns paginated users"

# Ask Claude to add a React component
claude "Create a UserProfile component that fetches and displays user data from /api/users/:id"

# Ask Claude to add a database model
claude "Add a Project model with name, description, and owner_id fields, and generate the Alembic migration"

# Ask Claude to fix a bug
claude "Fix the 422 error when creating a user without an optional email field"

# Ask Claude to write tests
claude "Write pytest tests for the /api/users CRUD endpoints"
```

## Using the Setup and Planning Commands

This template includes two slash commands that automate project configuration and scaffolding:

### `/setup` — Configure the template (run first)

The `/setup` command is an interactive wizard that replaces all `[PLACEHOLDER]` tags across the project. Start Claude Code and type `/setup` to begin.

The first thing it asks is your experience level:

- **Guided mode ("I'm exploring / building a prototype")** — Only asks for project name and description. Everything else gets smart defaults. Perfect for POCs and non-technical users. Takes about 30 seconds.
- **Advanced mode ("I'm a developer — give me full control")** — Walks through project identity, team links, infrastructure (Docker, MCP servers), and lets you configure every detail.

Your choice is saved to `.claude/project-config.json` and carries through to `/plan-project`. Any questions you skip get replaced with `TODO: ...` markers. The command is safe to re-run.

### `/plan-project` — Design and scaffold the application (run after `/setup`)

The `/plan-project` command designs your application and generates real, runnable code. It adapts to the experience mode you chose in `/setup`:

**Guided mode** — Asks one question ("what kind of app?"), proposes a complete design with pre-built templates (task manager, blog, e-commerce), and generates everything after a single confirmation. Minimal decisions required.

**Advanced mode** — Full architecture session with control over data models (fields, relationships, primary keys, soft deletes), API design (auth method, versioning, custom endpoints), and frontend (navigation style, CSS framework, state management). Generates a detailed `docs/PROJECT_PLAN.md` before scaffolding.

Both modes produce the same output: a working `backend/` and `frontend/` you can run immediately with `uvicorn` and `npm run dev`.

### `/dev-frontend` and `/dev-backend` — Development agents

These are your day-to-day coding agents. Each one is scoped to its part of the stack and enforces **test-driven development** — tests are written before implementation code.

- `/dev-frontend` — Builds React components, pages, hooks, and utilities. Runs linting and type checks when done.
- `/dev-backend` — Builds API endpoints, services, models, and schemas. Runs tests and linting when done.

Both agents check for existing code before creating anything new to prevent duplication.

### `/challenge` — Devil's advocate

Run `/challenge` after making changes to get a critical review focused on simplicity. It looks for:

- Over-engineering (premature abstractions, unused config options, "just in case" code)
- Code duplication (copy-pasted patterns that should be shared utilities)
- Scope creep (changes beyond what was requested)

This agent only reviews — it does not modify code.

### `/qa` — Quality assurance audit

Run `/qa` to get a full quality report covering:

- Documentation accuracy (do docs match the actual code?)
- Test coverage gaps
- Linting and type errors
- Code consistency (do backend schemas match frontend types?)
- TODO/FIXME inventory

This agent only reports — it does not modify code.

### `/review` — Code review

Run `/review` to get a thorough code review of recent changes. It checks:

- Correctness and edge cases
- Security (SQL injection, XSS, auth gaps)
- Best practices and test quality
- Returns a verdict: APPROVE, REQUEST CHANGES, or NEEDS DISCUSSION

This agent only reviews — it does not modify code.

### Manual customization

If you prefer to configure things manually instead of using `/setup`:

1. **Fill in all `[PLACEHOLDER]` tags** — project name, description, documentation links, and repo structure
2. **Update the repo structure diagram** — replace the example with your actual directory layout
3. **Add project-specific rules** — if your project has unique constraints (e.g., "never modify the legacy API routes"), add them to the behavior rules section
4. **Adjust stack conventions** — if your project uses specific patterns (e.g., Redux for state management, Poetry for Python deps), update the relevant sections

### Example: Adding a Project-Specific Rule

```markdown
## Behavior Rules

... (existing rules) ...

11. **Never modify files in `app/api/v1/`.** The v1 API is frozen.
    All new endpoints go in `app/api/v2/`.
```

## Troubleshooting

### "Command blocked by pre-tool-call hook"

This means Claude tried to run a command that's not on the approved allowlist. This is working as intended. If you believe the command should be allowed:

1. Check `.claude/hooks/pre-tool-call.sh` to see the current allowlist
2. Add the command to `ALLOWED_COMMANDS` if appropriate
3. Submit a PR with your change

### Claude tried to run `alembic upgrade`

This is blocked by design. Claude can generate migration files but cannot execute them. Review the generated migration in `backend/alembic/versions/` and run it yourself:

```bash
cd backend
alembic upgrade head
```

### Claude seems to ignore CLAUDE.md rules

Make sure `CLAUDE.md` is in the repository root (not in a subdirectory). Claude Code reads it from the working directory where you invoke `claude`.

### Hooks aren't running

Make sure the hook scripts are executable:

```bash
chmod +x .claude/hooks/*.sh
```

### Something Seems Wrong

If Claude Code does something unexpected or concerning:

1. Check `.claude/logs/audit.log` to see what commands were run
2. Review the git diff to see what changed
3. Contact [PLACEHOLDER — your team's Claude Code point of contact or Slack channel]
