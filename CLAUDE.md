# CLAUDE.md — Project Instructions for Claude Code

## Project Context

- **Project name:** [PLACEHOLDER — e.g., "billing-service"]
- **Description:** [PLACEHOLDER — e.g., "Handles subscription billing, invoicing, and payment processing"]
- **Primary stack:** React (frontend) + FastAPI (backend) + PostgreSQL (database)
- **Internal documentation:** [PLACEHOLDER — link to Confluence, Notion, or internal wiki]
- **Runbooks:** [PLACEHOLDER — link to operational runbooks]
- **Issue tracker:** [PLACEHOLDER — link to Jira, Linear, or GitHub Issues board]

### Repository Structure

```
[PLACEHOLDER — Replace with your actual repo structure. Example:]
├── frontend/           # React application (Vite or Next.js)
│   ├── src/
│   │   ├── components/ # React components
│   │   ├── hooks/      # Custom React hooks
│   │   ├── pages/      # Page components / routes
│   │   ├── api/        # API client and request helpers
│   │   ├── types/      # TypeScript type definitions
│   │   └── utils/      # Utility functions
│   ├── public/         # Static assets
│   ├── package.json
│   └── tsconfig.json
├── backend/            # FastAPI application
│   ├── app/
│   │   ├── api/        # Route handlers
│   │   ├── models/     # SQLAlchemy models
│   │   ├── schemas/    # Pydantic schemas
│   │   ├── services/   # Business logic
│   │   ├── db/         # Database connection and session management
│   │   └── core/       # Config, security, dependencies
│   ├── alembic/        # Database migrations
│   ├── tests/          # Backend test suites
│   ├── pyproject.toml
│   └── requirements.txt
├── docker-compose.yml  # Local development stack
├── docs/               # Documentation
├── .claude/            # Claude Code configuration (hooks, settings, logs)
└── CLAUDE.md           # This file
```

---

## Behavior Rules

These rules are mandatory and apply to all work in this repository. Do not override them.

1. **Never commit secrets, API keys, tokens, or credentials.** If you encounter a secret in the codebase, flag it immediately rather than using or copying it.

2. **Never modify files outside the project root directory.** All file operations must stay within this repository's working tree.

3. **All database migrations require human review.** Generate Alembic migration files if asked, but never execute `alembic upgrade` or `alembic downgrade`. Migrations must be reviewed and run manually by a human operator.

4. **Do not auto-merge pull requests or push directly to main/master.** Always create a feature branch. Let CI and human reviewers approve before merging.

5. **When in doubt, stop and ask.** If a task is ambiguous, the risk is unclear, or you're unsure about the right approach — ask the developer rather than guessing.

6. **Prefer editing existing files over creating new ones** unless the task specifically requires a new file. This prevents file bloat and builds on existing patterns.

7. **Always run the project's linter and tests before considering a task done.** Run both frontend and backend checks as appropriate for the changes made.

8. **Never force-push to any branch.** Use regular pushes only. If there's a conflict, flag it for the developer.

9. **Do not install new dependencies without asking.** If a task would be easier with a new package, suggest it and wait for approval before adding it to `package.json` or `requirements.txt`.

10. **Keep changes minimal and focused.** Do not refactor surrounding code, add comments to code you didn't change, or make "while I'm here" improvements unless explicitly asked.

11. **Follow test-driven development (TDD).** When implementing features or fixing bugs, write tests first, verify they fail, then write the implementation to make them pass. Do not write implementation code without corresponding tests.

12. **Reuse before creating.** Before writing new code, check for existing utilities, components, hooks, services, or helpers that already do what you need. Extract shared logic rather than duplicating it.

---

## Stack: React (Frontend)

### Commands

```bash
cd frontend

# Install dependencies
npm install

# Run development server
npm run dev

# Run tests
npm test

# Run linter
npm run lint

# Type check
npx tsc --noEmit

# Build for production
npm run build
```

### Conventions

- Use **TypeScript** for all new files. Do not create `.js` or `.jsx` files.
- Use **functional components** with hooks. Do not use class components.
- Use `React.FC` sparingly — prefer explicit prop type annotations: `function MyComponent({ name }: Props)`.
- State management: use React's built-in state and context. Only reach for external state management (Zustand, Redux) if the project already uses it.
- API calls should go through a centralized client in `frontend/src/api/`. Do not scatter `fetch()` calls across components.
- Styles: follow whatever pattern the project already uses (CSS modules, Tailwind, styled-components). Do not mix styling approaches.
- File naming: `PascalCase.tsx` for components, `camelCase.ts` for utilities and hooks.
- Always handle loading and error states in components that fetch data.

### Gotchas

- Check for a `.nvmrc` or `engines` field in `package.json` — use the specified Node version.
- If using Vite, the dev server runs on `http://localhost:5173` by default. If using Next.js, it's `http://localhost:3000`.
- Use `npm ci` in CI environments instead of `npm install` for deterministic builds.
- Environment variables in Vite must be prefixed with `VITE_`. In Next.js, use `NEXT_PUBLIC_`.
- If the project uses path aliases (e.g., `@/components`), check `tsconfig.json` for the mapping.

---

## Stack: FastAPI (Backend)

### Commands

```bash
cd backend

# Create and activate virtual environment
python3 -m venv .venv
source .venv/bin/activate

# Install dependencies
pip install -r requirements.txt
# or with dev dependencies:
pip install -e ".[dev]"

# Run development server
uvicorn app.main:app --reload --port 8000

# Run tests
pytest

# Run tests with coverage
pytest --cov=app

# Run linter
ruff check .

# Run formatter
ruff format .

# Type checking
mypy app/

# Generate a new Alembic migration (DO NOT run upgrade)
alembic revision --autogenerate -m "description of change"
```

### Conventions

- Use **Pydantic v2** schemas for all request/response models. Define them in `app/schemas/`.
- Use **SQLAlchemy 2.0** style with mapped classes for database models. Define them in `app/models/`.
- Use **dependency injection** (`Depends()`) for database sessions, auth, and shared logic.
- Route handlers go in `app/api/`. Keep them thin — business logic belongs in `app/services/`.
- Use `async def` for route handlers when doing I/O. Use regular `def` only for CPU-bound or synchronous operations.
- All database queries should use parameterized queries through SQLAlchemy. Never construct SQL strings manually.
- Return appropriate HTTP status codes: 201 for creation, 204 for deletion, 422 for validation errors.
- Use `HTTPException` for error responses. Define reusable error responses in `app/core/`.

### Gotchas

- Always work within the virtual environment. Never install packages globally.
- Check for a `.python-version` file — use the specified Python version.
- If `pyproject.toml` exists, prefer it over `requirements.txt` for dependency management.
- FastAPI auto-generates OpenAPI docs at `/docs` (Swagger) and `/redoc`. Use these to verify API changes.
- Alembic migrations are in `alembic/`. Never run `alembic upgrade head` — that's the developer's job.
- If the project uses `uv` instead of pip, check for a `uv.lock` file and use `uv sync` instead of `pip install`.
- The backend typically expects a `DATABASE_URL` environment variable. Check `.env.example` for required env vars.

---

## Stack: PostgreSQL (Database)

### Local Development

```bash
# Start PostgreSQL via Docker Compose
docker compose up -d db

# Connect to the database (if psql is available)
psql postgresql://postgres:postgres@localhost:5432/app_dev

# View migration history
cd backend && alembic history

# Generate a migration after model changes (DO NOT run upgrade)
cd backend && alembic revision --autogenerate -m "description"
```

### Conventions

- All schema changes go through Alembic migrations. Never modify the database schema directly.
- Use SQLAlchemy models as the source of truth for the schema. Alembic autogenerate detects model changes.
- Name migrations descriptively: `add_users_table`, `add_email_index_to_users`, `remove_legacy_status_column`.
- Always include both `upgrade()` and `downgrade()` functions in migrations.
- Use foreign keys and constraints at the database level. Don't rely solely on application-level validation.
- Index columns that are frequently queried, filtered, or joined on.
- Use `UUID` for primary keys if the project convention calls for it. Otherwise, use `BigInteger` auto-increment.

### Gotchas

- The Docker Compose `db` service stores data in a Docker volume. Removing the volume deletes all local data.
- Default local credentials are in `docker-compose.yml` — these are for development only.
- If you see "relation does not exist" errors, the migrations likely haven't been run. Tell the developer.
- `alembic revision --autogenerate` compares models to the current database state. The database must be running for it to work.

---

## Docker Compose (Local Development)

### Commands

```bash
# Start all services (frontend, backend, database)
docker compose up -d

# Start only the database
docker compose up -d db

# View logs
docker compose logs -f

# Stop all services
docker compose down

# Stop and remove volumes (destroys local database data)
docker compose down -v
```

### Notes

- The `docker-compose.yml` is for local development only. It is not used in production.
- Services: `db` (PostgreSQL), `backend` (FastAPI), `frontend` (React dev server).
- The backend connects to the database using the `DATABASE_URL` env var set in the compose file.
- Hot reload is enabled for both frontend and backend in development.

---

## What NOT to Do

This is an explicit list of actions Claude Code must never take in this repository:

- **Do not run `rm -rf`** or any recursive force-delete command
- **Do not execute `curl`, `wget`, or any HTTP request from the shell** — use the API client in `frontend/src/api/` or Python's `httpx`/`requests` in application code
- **Do not modify CI/CD pipeline files** (`.github/workflows/`, `Jenkinsfile`, `.gitlab-ci.yml`, etc.) without explicit permission
- **Do not access or modify `.env` files** — these contain secrets and environment-specific configuration
- **Do not run database migrations** (`alembic upgrade`, `alembic downgrade`) or destructive database commands (`DROP`, `TRUNCATE`, `DELETE` without `WHERE`)
- **Do not create or modify `Dockerfile` or `docker-compose.yml`** without explicit permission
- **Do not modify infrastructure-as-code files** (Terraform, CloudFormation, Pulumi, etc.) without explicit permission
- **Do not push to any remote** without explicit permission
- **Do not create git tags or releases** without explicit permission
- **Do not bypass linters, tests, or pre-commit hooks** with `--no-verify` or equivalent flags
- **Do not mix frontend and backend concerns** — API types belong in `frontend/src/types/`, database models belong in `backend/app/models/`
- **Do not use `any` in TypeScript** unless there is no reasonable alternative, and document why
- **Do not write raw SQL queries** — use SQLAlchemy's ORM or query builder
