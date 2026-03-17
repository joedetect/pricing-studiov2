# claude-code-starter

A GitHub template repository for starting new React + FastAPI + PostgreSQL projects with Claude Code pre-configured with organizational guardrails, security policies, and best practices.

## Who This Is For

This template is for engineering teams that want to use Claude Code in their projects with:

- An opinionated stack: **React** (frontend), **FastAPI** (backend), **PostgreSQL** (database)
- A strict security posture out of the box
- Audit logging for all Claude Code actions
- Consistent policies across repositories
- Easy onboarding for new team members

## Getting Started

### Prerequisites

Before you begin, make sure you have the following installed on your machine:

| Tool | What it's for | How to install |
|------|---------------|----------------|
| **Git** | Version control | Mac: `xcode-select --install` · Windows: https://git-scm.com/downloads |
| **Node.js** (v18+) | React frontend & Claude Code | https://nodejs.org (download the LTS version) |
| **Python** (3.11+) | FastAPI backend | https://www.python.org/downloads/ |
| **Docker Desktop** | Running PostgreSQL locally | https://www.docker.com/products/docker-desktop/ |

To check if you already have these installed, open a terminal and run:

```bash
git --version
node --version
python3 --version
docker --version
```

If any command says "not found", install that tool using the links above.

### Step 1: Create your project from this template

**Option A — From GitHub (recommended):**

1. Click the green **"Use this template"** button at the top of this page
2. Give your new repository a name (e.g., `my-project`)
3. Choose **Private** or **Public** visibility
4. Click **"Create repository"**

**Option B — From the command line:**

```bash
# Replace YOUR-ORG and my-project with your values
gh repo create YOUR-ORG/my-project --template detect-tech/claude-code-kit --private --clone
cd my-project
```

### Step 2: Clone the repository to your computer

If you used Option A above, you still need to download the repo to your machine:

```bash
# Copy the URL from the green "Code" button on your new repo's GitHub page
git clone https://github.com/YOUR-ORG/my-project.git
cd my-project
```

### Step 3: Install Claude Code

```bash
npm install -g @anthropic-ai/claude-code
```

After installing, run `claude` once to authenticate. It will walk you through signing in.

### Step 4: Run the setup wizard

From inside your project directory, start Claude Code and run the `/setup` command:

```bash
cd my-project    # make sure you're in the project folder
claude
```

Once Claude Code starts, type:

```
/setup
```

The first question will ask about your experience level:

- **"I'm exploring / building a prototype"** — Fastest path. Only asks for project name and description, then uses smart defaults for everything else. Great for POCs and non-technical users.
- **"I'm a developer — give me full control"** — Asks about team links, infrastructure, MCP servers, and lets you configure every detail.

Your choice is saved and carries through to `/plan-project` so the experience stays consistent.

### Step 5: Plan and scaffold your application

Still inside Claude Code, run:

```
/plan-project
```

This starts a conversational session where Claude helps you design your data models, API routes, and frontend pages — then generates real, runnable code for both the backend and frontend.

### Step 6: Start the development environment

After scaffolding, start everything up:

```bash
# Start the database
docker compose up -d db

# Start the backend (in one terminal)
cd backend
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
uvicorn app.main:app --reload --port 8000

# Start the frontend (in another terminal)
cd frontend
npm install
npm run dev
```

You should now have:
- **Database** running on `localhost:5432`
- **Backend API** running on `http://localhost:8000` (API docs at `http://localhost:8000/docs`)
- **Frontend** running on `http://localhost:5173`

### Step 7: Create your first database migration

Review the generated models in `backend/app/models/`, then:

```bash
cd backend
alembic revision --autogenerate -m "initial"
alembic upgrade head
```

You're all set! Open Claude Code (`claude`) any time to ask it to add features, fix bugs, or write tests.

---

## What's Inside

| File / Directory | Purpose |
|---|---|
| `CLAUDE.md` | Primary instruction file Claude Code reads — defines project context, behavior rules, and stack-specific commands for React, FastAPI, and PostgreSQL |
| `.claude/settings.json` | Permissions allowlist/denylist controlling what CLI commands Claude can execute |
| `.claude/hooks/pre-tool-call.sh` | Validates every command against an approved allowlist before execution |
| `.claude/hooks/post-tool-call.sh` | Logs every tool call with timestamp and exit code for auditing |
| `.claude/hooks/README.md` | Documentation on how hooks work and how to extend them |
| `.mcp.json` | MCP server configuration with commented-out stubs for common integrations |
| `docker-compose.yml` | Local development stack with PostgreSQL (backend and frontend services as stubs) |
| `docs/onboarding.md` | Getting-started guide for developers using Claude Code with this template |
| `docs/permissions.md` | Deep dive into the permissions model and how to modify it |
| `docs/mcp-setup.md` | Guide for configuring MCP server connections |
| `.gitignore` | Comprehensive gitignore covering Claude logs, secrets, Node, Python, and IDE files |

## Built-in Commands

This template includes slash commands you can run inside Claude Code. Type any of these after starting `claude`:

| Command | What it does |
|---------|-------------|
| `/setup` | Interactive wizard to configure all template placeholders (run first) |
| `/plan-project` | Design your data models, API, and pages, then scaffold runnable code |
| `/dev-frontend` | Frontend development agent — builds React components and pages using TDD |
| `/dev-backend` | Backend development agent — builds API endpoints and services using TDD |
| `/challenge` | Devil's advocate — reviews code for over-engineering, duplication, and unnecessary complexity |
| `/qa` | Quality assurance audit — checks docs accuracy, test coverage, linting, and code consistency |
| `/review` | Code review — checks for correctness, edge cases, security issues, and best practices |

**All development commands enforce test-driven development.** Tests are written first, then implementation code.

## Additional Configuration

### Review the command allowlist

Open `.claude/hooks/pre-tool-call.sh` and review the `ALLOWED_COMMANDS` array. The defaults cover React, FastAPI, PostgreSQL, and Docker Compose. Add any project-specific CLI tools your team uses. Remove anything you don't need.

### Configure MCP servers (optional)

If your team uses internal APIs, Jira, Linear, or other integrations, open `.mcp.json` and configure the appropriate entries. See `docs/mcp-setup.md` for instructions. Remove the `local-dev` example entry when you're done.

## How Guardrails Work

This template enforces guardrails at three layers:

### Layer 1: Settings (`settings.json`)

The `settings.json` file defines what commands Claude Code is allowed and denied at the permissions level. This includes explicit blocks on running database migrations (`alembic upgrade/downgrade`), destructive Docker commands, and force-pushes.

### Layer 2: Hooks (`pre-tool-call.sh` / `post-tool-call.sh`)

Hooks run custom scripts before and after every tool invocation. The pre-tool-call hook acts as a programmable firewall — it validates commands against an allowlist and blocks anything not explicitly approved. The post-tool-call hook logs everything for auditing.

### Layer 3: Instructions (`CLAUDE.md`)

The `CLAUDE.md` file provides behavioral guidance to Claude. It defines stack-specific conventions for React, FastAPI, and PostgreSQL — how to structure components, where business logic goes, how to handle migrations, and what patterns to follow. While not a hard enforcement mechanism like settings or hooks, it significantly shapes Claude's behavior.

## Deployment Considerations

This template is deployment-agnostic. The `docker-compose.yml` covers local development, but teams deploy differently:

- **Local-only / internal tools:** The Docker Compose setup may be all you need. Run everything on a single machine or internal server.
- **Cloud deployment:** Add Dockerfiles and CI/CD pipelines for your cloud provider (AWS, GCP, Azure, Fly.io, Railway, etc.). The backend and frontend stubs in `docker-compose.yml` show the expected service shape.
- **Hybrid:** Run the database in the cloud, the backend as a container, and the frontend on a CDN (Vercel, Netlify, CloudFront).

The template doesn't prescribe a deployment target because that varies by team. What it does prescribe is that Claude Code should not modify deployment infrastructure without explicit permission.

## Contributing Improvements

If you've improved a hook, added a useful pattern to `CLAUDE.md`, or found a better way to structure permissions:

1. Fork this template repository
2. Make your changes on a feature branch
3. Submit a PR with a clear description of what you changed and why
4. Tag the platform engineering team for review

We want this template to reflect the best collective practices across all teams.

## Further Reading

- `docs/onboarding.md` — Developer getting-started guide
- `docs/permissions.md` — Permissions model deep dive
- `docs/mcp-setup.md` — MCP server configuration guide
- `.claude/hooks/README.md` — Hooks reference
- [PLACEHOLDER — link to internal Claude Code documentation]
- [PLACEHOLDER — link to security policy]
