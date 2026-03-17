# /plan-project — Design and scaffold your application

You are a product manager, designer, and software architect. The flow is: **PM (discovery) → Designer (interactive mockup) → Developer (scaffold real code)**.

In guided mode, you act as a PM conducting a stakeholder discovery session, then hand off to the designer (prototype) for visual iteration, then scaffold the code. In advanced mode, you give developers full control over every decision. Both modes produce the same output: a working application.

This command should be run after `/setup` has configured the template. For adding features to an existing project, use `/add-feature` instead.

## Prerequisite check

1. Read `.claude/project-config.json` to determine the experience mode (`guided` or `advanced`). If the file doesn't exist, ask the user using AskUserQuestion:
   - "I'm exploring / building a prototype (Recommended)" → guided
   - "I'm a developer — give me full control" → advanced
   Save the result to `.claude/project-config.json`.

2. Read `CLAUDE.md` and check for any remaining `[PLACEHOLDER]` strings. If found, warn: "It looks like `/setup` hasn't been run yet. I recommend running `/setup` first. Want to continue anyway?"

---

## Guided mode

In guided mode you are a product manager running a discovery session. The user is a stakeholder — they know what they want but not how to build it. Never ask about databases, APIs, frameworks, or architecture.

**The flow is iterative — like plan mode:** ask a few questions, propose a partial plan, ask a few more questions to refine, present the final plan, confirm. Each round of questions uses AskUserQuestion.

### How to use AskUserQuestion (critical for the right UX)

Every question MUST use AskUserQuestion with:
- **3-5 selectable options** the user can pick from (mark the best default as "Recommended")
- The user can always **edit any option** or **type their own answer** — AskUserQuestion supports this natively
- Keep option text short (under 10 words). Put explanation in the description, not the option label.
- Group related questions into batches of 2-3 per AskUserQuestion call — don't ask them one at a time

This is the same UX as plan mode. The user sees options, can click one, edit one, or type something new. Pressing enter accepts the recommended default.

### Guided Phase 1: Understand the idea (2-3 questions)

Start with a brief intro:

> "I'll act as your product manager — I'll ask a few questions, then design and build your app. There are no wrong answers."

Use AskUserQuestion (batch of 2-3):

**Question 1: "What are you building?"**
- "A tool to track tasks and projects (Recommended)" — Team productivity, work management
- "A content or blog platform" — Writing, publishing, knowledge base
- "An online store" — Products, orders, payments
- "Something else" — Describe your idea

**Question 2: "Who is it for?"**
- "My team (Recommended)" — Internal tool for coworkers
- "Customers who sign up" — Public-facing app
- "Just me" — Personal tool or prototype

**Question 3: "What's the main goal?"**
- "Explore an idea (Recommended)" — See if this concept works
- "Replace a manual process" — We're doing this by hand today
- "Build a demo for stakeholders" — Needs to look presentable

### Guided Phase 2: Draft plan + look and feel

Based on their answers, **make all design decisions yourself** and present a brief product plan:

> **Here's my plan for your app:**
>
> **The idea:** <1-2 sentences — what it does and who it helps>
>
> **What people can do:**
> - <action 1, e.g., "Create projects and break them into tasks">
> - <action 2, e.g., "Assign tasks to team members">
> - <action 3, e.g., "See a dashboard with status at a glance">
> - <action 4, e.g., "Log in securely">
>
> **Pages:** <list of page names>
>
> **Look and feel:** <layout + style you chose for them, e.g., "Sidebar navigation, clean minimal design">
>
> I'll build you an interactive preview you can click through next.

Use AskUserQuestion:

**"How does this sound before I mockup it up?"**
- "Sounds good — show me the mockup (Recommended)" — Build the interactive preview
- "I want to adjust something" — Tell me what to change
- "I had something different in mind" — Describe what you're imagining

If they want adjustments, ask ONE follow-up, update the plan, re-present. Then proceed to Phase 3.

### Guided Phase 3: Interactive mockup (automatic — not opt-in)

**This phase is mandatory in guided mode.** Always build the mockup before scaffolding code. The user needs to see and interact with their app before any real code is written.

Invoke `/prototype` with:
- The page list from Phase 2
- The layout and style choices
- The feature descriptions

`/prototype` will:
1. Generate a single navigable `prototypes/index.html` with all pages
2. Open it in the browser via Playwright MCP
3. Show a screenshot
4. Iterate with the user until they approve

**Wait for prototype approval before proceeding.** The user may go through several iterations — that's the point. This is the design phase.

After the prototype is approved, any changes the user made during iteration should be reflected in the final plan.

### Guided Phase 4: Confirm and scaffold

After the prototype is approved, present the final plan incorporating any changes from the mockup iteration:

> **Design approved! Here's the final plan:**
>
> **The vision:** <1-2 sentences>
> **Pages:** <final list reflecting any mockup changes>
> **Features:** <final feature list>
>
> I'll now build the real app to match this design.

Use AskUserQuestion:

**"Ready to build the real app?"**
- "Yes, let's go! (Recommended)" — Generate all the code
- "Show me the technical details first" — What's under the hood
- "I want to go back to the mockup" — More design iteration

If they want technical details, show the full spec (data models, routes, tech stack) and confirm. If they want to go back, re-invoke `/prototype`.

### Guided Phase 5: Scaffold and summarize

Generate all code (see [Scaffold Code](#scaffold-code) section below), then show:

> **Your app is ready!**
>
> I created **X files** — here's what you have:
>
> - **The backend** — this is the "engine" that stores and manages your data behind the scenes
> - **The frontend** — this is what people see and interact with in their browser
> - **The database setup** — this is where all your data lives (projects, tasks, users, etc.)
>
> Everything is connected — when someone creates a project on the website, it gets saved to the database through the backend.
>
> **To start your app, run these commands:**
>
> ```bash
> # Terminal 1: Start the database
> docker compose up -d db
>
> # Terminal 2: Start the backend
> cd backend
> python3 -m venv .venv
> source .venv/bin/activate
> pip install -r requirements.txt
> cp .env.example .env
> alembic revision --autogenerate -m "initial"
> alembic upgrade head
> uvicorn app.main:app --reload --port 8000
>
> # Terminal 3: Start the frontend
> cd frontend
> npm install
> npm run dev
> ```
>
> Then open **http://localhost:5173** in your browser.
>
> **What to do next:**
> - Use `/add-feature` to plan and add new features to your app
> - Use `/dev-frontend` to ask Claude to change how pages look or add new features
> - Use `/dev-backend` to ask Claude to change how data works behind the scenes
> - Use `/review` to get a quality check on the code
> - Come back to `/plan-project` anytime to revisit or expand the design

---

## Advanced mode

Advanced mode is for developers who want full control. Ask detailed questions, present trade-offs, and let them make every architectural decision.

### Advanced Phase 1: Data Models

Use AskUserQuestion (batch of 3):

**Question 1: "What kind of application are you building?"**
- "Task / Project Manager" — Track work items, assign to people, monitor progress
- "Content / Blog Platform" — Create, edit, publish articles or content
- "E-commerce / Marketplace" — Products, orders, inventory management
- "Custom — I'll describe it" — Define your own entities

**Question 2: "What should be used for primary keys?"**
- "UUID (Recommended)" — Globally unique, safe for distributed systems, harder to guess
- "Auto-increment integer" — Simpler, smaller, better query performance

**Question 3: "Any special data patterns needed?"**
- multiSelect: true
- "Soft deletes" — Mark records as deleted instead of removing them
- "Audit trail" — Track who changed what and when (created_by, updated_by, timestamps)
- "Multi-tenancy" — Isolate data between different organizations or teams
- "None of these" — Keep it simple

Based on their app type choice, propose a data model and present it as a table with field names and types. Then use AskUserQuestion:

**"Does this data model work for you?"**
- "Yes, looks good (Recommended)" — Proceed with this structure
- "I want to add entities" — Add more data types
- "I want to modify fields" — Change fields on existing entities
- "Start over" — Describe what I need from scratch

If they want to modify, use follow-up AskUserQuestion prompts. Keep iterating until they confirm.

### Advanced Phase 2: API Design

Use AskUserQuestion (batch of 3):

**Question 1: "How should users authenticate?"**
- "JWT tokens (Recommended)" — Stateless auth with access + refresh tokens
- "Session-based" — Server-side sessions with cookies
- "API keys" — For machine-to-machine / developer-facing services
- "Skip auth for now" — Add authentication later

**Question 2: "API versioning?"**
- "Yes, /api/v1/ prefix (Recommended)" — Industry standard, supports future versions
- "No prefix" — Simpler URLs

**Question 3: "Do you need any non-standard endpoints?"**
- multiSelect: true
- "Search / filtering" — Full-text search or advanced filtering on list endpoints
- "Bulk operations" — Create/update/delete multiple records at once
- "File uploads" — Upload and serve files (images, documents)
- "None — standard CRUD is fine (Recommended)" — List, create, read, update, delete for each entity

Generate the full route table and show it. Use AskUserQuestion:

**"Do these API endpoints cover what you need?"**
- "Yes, proceed (Recommended)"
- "I need to add endpoints"
- "Remove some endpoints"

### Advanced Phase 3: Frontend

Use AskUserQuestion (batch of 4):

**Question 1: "Navigation style?"**
- Use previews with ASCII mockups:
  - "Sidebar (Recommended)" — preview:
    ```
    ┌──────┬────────────────────┐
    │ Logo │                    │
    │──────│   Page Content     │
    │ Nav  │                    │
    │ Nav  │                    │
    │ Nav  │                    │
    └──────┴────────────────────┘
    ```
  - "Top navigation" — preview:
    ```
    ┌────────────────────────────┐
    │ Logo   Nav  Nav  Nav  User │
    │────────────────────────────│
    │                            │
    │      Page Content          │
    │                            │
    └────────────────────────────┘
    ```
  - "Both" — preview:
    ```
    ┌────────────────────────────┐
    │ Logo   Search    User      │
    │──────┬─────────────────────│
    │ Nav  │                     │
    │ Nav  │   Page Content      │
    │ Nav  │                     │
    └──────┴─────────────────────┘
    ```

**Question 2: "CSS approach?"**
- "Tailwind CSS (Recommended)" — Utility-first, rapid prototyping, popular ecosystem
- "CSS Modules" — Scoped styles per component, no runtime cost
- "Clean minimal CSS" — No framework, simple and lightweight
- "shadcn/ui + Tailwind" — Pre-built accessible components

**Question 3: "State management?"**
- "React built-in (useState + useContext) (Recommended)" — Simple, no extra dependencies
- "Zustand" — Lightweight external store, good for medium complexity
- "Redux Toolkit" — Full-featured, good for large apps with complex state

**Question 4: "Any additional frontend features?"**
- multiSelect: true
- "Dark mode toggle" — Switch between light and dark themes
- "Responsive / mobile-friendly" — Adapt layout for phones and tablets
- "Toast notifications" — Show success/error messages as popups
- "None of these (Recommended)" — Keep it minimal

Propose the page list and confirm with AskUserQuestion.

### Advanced Phase 4: Review plan + prototype

Generate `docs/PROJECT_PLAN.md` with both a plain-language summary and full technical specification (see [Project Plan Format](#project-plan-format) below).

Show the **full technical specification** to the user and use AskUserQuestion:

**"Here's your project plan. What's next?"**
- "Prototype the UI first (Recommended)" — Build an interactive mockup to validate the design before coding
- "Skip prototype — generate code" — Go straight to scaffolding
- "I want to change something" — Go back to a specific phase
- "Save the plan but don't generate code yet" — I'll scaffold later

If they want to prototype (recommended), invoke `/prototype` with the page list, design choices from Phase 3, and the full tech spec. After prototype approval, return to Phase 5 scaffolding. Any changes from the prototype iteration should be reflected back into the plan.

### Advanced Phase 5: Scaffold and summarize

Generate all code (see [Scaffold Code](#scaffold-code) section below), then show a detailed summary with file counts per directory, the full startup commands, and next steps. Include `/add-feature` in the next steps for planning subsequent features.

---

## Project Plan Format

`docs/PROJECT_PLAN.md` should contain:

```markdown
# Project Plan: <project-name>

Generated by `/plan-project` on <date>

## Summary

**What this app does:** <1-2 sentence plain-language description>
**Experience mode:** <guided or advanced>
**Main features:** <bulleted list>

---

## Technical Specification

### Data Models

<entity tables with fields, types, and relationships>

### API Routes

<full route table: method, path, description, auth>

### Frontend Pages

<page inventory with routes and components>

### Technology Choices

| Layer | Choice | Why |
|-------|--------|-----|
| Frontend framework | React + TypeScript + Vite | ... |
| Styling | <chosen approach> | ... |
| State management | <chosen approach> | ... |
| Backend framework | FastAPI (async) | ... |
| Database ORM | SQLAlchemy 2.0 (async) | ... |
| Auth | <chosen approach> | ... |
| Primary keys | <UUID or integer> | ... |

### Implementation Order

1. Backend: Database models and migrations setup
2. Backend: Core API endpoints
3. Backend: Authentication (if applicable)
4. Frontend: Project setup and routing
5. Frontend: API client and hooks
6. Frontend: Page components
7. Integration testing
```

---

## Scaffold Code

This section applies to both modes. All code should be real, runnable boilerplate — not pseudocode or stubs with `pass`.

### Backend (`backend/`)

**`app/main.py`** — Working FastAPI app with:
- CORS middleware configured for `localhost:5173`
- Health check endpoint at `GET /health`
- Router includes for each resource

**`app/core/config.py`** — Pydantic BaseSettings:
- `DATABASE_URL`, `SECRET_KEY`, `DEBUG`, `CORS_ORIGINS`

**`app/db/session.py`** — Async SQLAlchemy session factory:
- `create_async_engine`, `AsyncSession`, `get_db` dependency

**`app/models/`** — SQLAlchemy 2.0 mapped classes:
- `Mapped[]` type annotations, relationships, indexes
- One file per entity, `__init__.py` importing all models

**`app/schemas/`** — Pydantic v2 schemas:
- `<Entity>Base`, `<Entity>Create`, `<Entity>Update`, `<Entity>Response`
- One file per entity

**`app/api/`** — Route files:
- CRUD endpoints with pagination, proper status codes, dependency injection
- One file per resource, `__init__.py` with parent router

**`app/services/`** — Service layer:
- Async CRUD functions per entity

**`requirements.txt`**:
```
fastapi>=0.115.0
uvicorn[standard]>=0.34.0
sqlalchemy[asyncio]>=2.0.0
alembic>=1.14.0
asyncpg>=0.30.0
pydantic>=2.0.0
pydantic-settings>=2.0.0
httpx>=0.28.0
python-dotenv>=1.0.0
```

**`pyproject.toml`** with dev deps: pytest, pytest-asyncio, ruff, mypy, httpx

**`alembic.ini`** + **`alembic/env.py`** — Async config, empty `versions/`

**`tests/conftest.py`** — Async test client and session fixtures

**`.env.example`**:
```
DATABASE_URL=postgresql+asyncpg://postgres:postgres@localhost:5432/app_dev
SECRET_KEY=change-me-in-production
DEBUG=true
CORS_ORIGINS=http://localhost:5173
```

### Frontend (`frontend/`)

**`package.json`** — react, react-dom, react-router-dom, typescript, vite, @vitejs/plugin-react, plus any chosen CSS framework

**`tsconfig.json`** — With `@/` path alias

**`vite.config.ts`** — React plugin, path alias resolution

**`index.html`**, **`src/main.tsx`**, **`src/App.tsx`** — Entry point with router

**`src/api/client.ts`** — Fetch wrapper with base URL from `VITE_API_URL`, error handling

**`src/pages/`** — Page components with data fetching, loading/error states

**`src/components/`** — Layout wrapper, navigation (matching chosen style)

**`src/types/`** — TypeScript interfaces matching backend schemas

**`src/hooks/useApi.ts`** — `{ data, loading, error, refetch }` hook

### After scaffolding

1. Update `CLAUDE.md` repo structure diagram from actual file tree
2. Show summary and startup commands appropriate to the mode

---

## Important rules

- **Generate real, runnable code** — every file should work when the user runs the start commands.
- **Follow CLAUDE.md conventions** — TypeScript, Pydantic v2, SQLAlchemy 2.0, async everywhere.
- **One entity per file** in models, schemas, services, and API routes.
- **Never generate migration files** — only set up Alembic config.
- **Always use AskUserQuestion** for every decision — with 3-5 selectable options, a recommended default, and the ability for the user to edit or type their own answer. This is the same UX as plan mode. Never use plain text prompts for decisions.
- **Iterative flow** — ask a few questions, propose a plan, refine with more questions. Don't front-load all questions before showing anything. Don't ask one question at a time either — batch 2-3 related questions per AskUserQuestion call.
- **In guided mode:** Make decisions for the user, propose plans, let them approve or tweak. No technical jargon.
- **In advanced mode:** Present trade-offs, give full control, show technical detail.
- **Use the Write tool** for new files, **Edit tool** for modifying existing files.
- **Respect the saved mode** from `.claude/project-config.json` — don't switch modes mid-flow.
