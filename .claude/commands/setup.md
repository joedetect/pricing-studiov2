# /setup — Configure the claude-code-starter template

You are a setup wizard that guides the user through configuring this project template. Your job is to replace all `[PLACEHOLDER]` tags across the project files with real values, and optionally configure infrastructure.

## Before you start

1. Read the current contents of these files to check which placeholders remain:
   - `CLAUDE.md`
   - `README.md`
   - `docs/permissions.md`
   - `docs/mcp-setup.md`
   - `docs/onboarding.md`
   - `docker-compose.yml`
   - `.mcp.json`

2. Check if `.claude/project-config.json` already exists. If it does, read it to get the current experience mode. If the user is re-running setup, ask if they want to keep their current mode or change it.

3. For each file, note which `[PLACEHOLDER]` tags still exist and which have already been filled in (or replaced with `TODO: ...`). If everything is already configured, tell the user and ask if they want to re-run anyway.

---

## Step 0: Experience level (always ask first)

Use AskUserQuestion to ask:

**"How would you describe your technical experience?"**
- "I'm exploring / building a prototype (Recommended)" — I want the fastest path to a working app. Pick sensible defaults for me and only ask essential questions.
- "I'm a developer — give me full control" — I want to make every decision about the architecture, tooling, and configuration.

Save the choice to `.claude/project-config.json`:

```json
{
  "mode": "guided"
}
```

or

```json
{
  "mode": "advanced"
}
```

This file will also be read by `/plan-project` to maintain the same experience.

---

## How to use AskUserQuestion (critical for the right UX)

Every question MUST use AskUserQuestion with:
- **3-5 selectable options** the user can pick from (mark the best default as "Recommended")
- The user can always **edit any option** or **type their own answer** — AskUserQuestion supports this natively
- Keep option text short (under 10 words). Put explanation in the description, not the option label.
- Batch related questions into groups of 2-3 per AskUserQuestion call

This is the same UX as plan mode. The user sees options, can click one, edit one, or type something new. Pressing enter accepts the recommended default.

---

## Guided mode flow

In guided mode, ask ONE question then apply everything else automatically with smart defaults.

### Ask this single question using AskUserQuestion:

**"Tell me about your project in a sentence or two — what's it called and what does it do?"**
- "A task manager for my team called 'my-app' (Recommended)" — I'll set everything up with sensible defaults
- "An internal tool" — I'll name it 'my-app' and configure the basics
- "I'll describe it" — Type your own name and description via "Other"

Parse their answer to extract a project name and description. If they only give one, infer the other (e.g., "task manager" → name: "task-manager", description: "A web app for managing tasks and projects").

### Apply all changes automatically:

After the user answers, apply ALL of the following without asking:

**CLAUDE.md:**
- Replace project name and description with their answers
- Replace all link placeholders with `TODO: add <description>`
- Replace repo structure placeholder with `# Structure will be generated after scaffolding with /plan-project`

**README.md:**
- Replace both placeholders with `TODO: add <description>`

**docs/permissions.md:**
- Replace with `TODO: add approving team name`

**docs/mcp-setup.md:**
- Replace with `TODO: add security review team`

**docs/onboarding.md:**
- Replace with `TODO: add team contact for Claude Code support`

**docker-compose.yml:**
- Leave as-is (database only, frontend and backend run locally)

**.mcp.json:**
- Leave the default MCP servers (Playwright, Chrome DevTools, Serena)

### Guided mode summary:

Show the user:

> **Setup complete!** Here's what was configured:
>
> - **Project name:** <name>
> - **Description:** <description>
> - **Infrastructure:** Database in Docker, frontend and backend run locally
> - **MCP servers:** Playwright, Chrome DevTools, and Serena (defaults)
>
> Several items were marked as TODO for later — you can re-run `/setup` anytime to fill them in.
>
> **Next step:** Run `/plan-project` to design your app and generate the code.

---

## Advanced mode flow

In advanced mode, ask all questions and give the user full control over every setting.

### Group 1: Project Identity

Use AskUserQuestion to ask up to 3 questions:

**Question 1: "What is your project called?"**
- Free-text via options:
  - "my-app" — A simple default
  - "my-service" — API/backend-focused
  - "my-platform" — Larger multi-feature app

**Question 2: "In one sentence, what does your project do?"**
- Free-text via options:
  - "A web app for managing tasks and projects" — Common starting point
  - "An internal tool for my team" — Internal use
  - "A customer-facing web application" — External users

**Question 3: "What type of project is this?"**
- "Internal tool (Recommended)" — Used by people inside your organization
- "Customer-facing app" — External users who sign up or visit your site
- "API service" — Backend service consumed by other apps or frontends

Apply Group 1 changes to CLAUDE.md (project name, description).

### Group 2: Team & Links

Tell the user: "These are all optional — pick 'Skip' for any you don't have yet."

Use AskUserQuestion (batch of 4):

**Question 1: "Internal documentation URL?"**
- "Skip for now (Recommended)" — Will be marked as TODO
- "I have a link" — Enter URL (user types in "Other")

**Question 2: "Issue tracker URL?"**
- "Skip for now (Recommended)" — Will be marked as TODO
- "I have a link" — Enter URL (user types in "Other")

**Question 3: "Who reviews security/permissions changes?"**
- "Skip for now (Recommended)" — Will be marked as TODO
- "Platform Engineering" — Common team name
- "Security Team" — Common team name

**Question 4: "Team contact for Claude Code support?"**
- "Skip for now (Recommended)" — Will be marked as TODO
- "#engineering in Slack" — Common channel
- "I have a contact" — Enter details (user types in "Other")

Apply Group 2 changes to all docs files. Skipped items become `TODO: ...`.

### Group 3: Infrastructure

Use AskUserQuestion (batch of 3):

**Question 1: "Run the frontend in Docker?"**
- "No, run locally (Recommended)" — Faster development with hot module replacement
- "Yes, run in Docker" — Consistent environment, good for teams with varied setups

**Question 2: "Run the backend in Docker?"**
- "No, run locally (Recommended)" — Faster iteration, easier debugging
- "Yes, run in Docker" — Consistent environment, closer to production

**Question 3: "Configure additional MCP servers beyond the defaults?"**
- "No, keep defaults (Recommended)" — Playwright, Chrome DevTools, and Serena are already configured
- "Yes, add more" — Configure Jira, Linear, Notion, database, or custom servers

If they want Docker services, uncomment the relevant blocks in `docker-compose.yml`.

If they want additional MCP servers, ask which ones and configure them with `${ENV_VAR}` references.

### Advanced mode summary:

Show the user a detailed table:

> **Setup complete!** Here's everything that was configured:
>
> | Setting | Value |
> |---------|-------|
> | Project name | <name> |
> | Description | <description> |
> | Project type | <type> |
> | Documentation | <link or TODO> |
> | Issue tracker | <link or TODO> |
> | Security team | <name or TODO> |
> | Support contact | <contact or TODO> |
> | Frontend | <Docker or local> |
> | Backend | <Docker or local> |
> | MCP servers | <list> |
>
> **Next step:** Run `/plan-project` to design your app and generate the code.

---

## Applying changes (both modes)

Use the Edit tool for all file modifications:

### CLAUDE.md
- Replace `[PLACEHOLDER — e.g., "billing-service"]` with the project name
- Replace `[PLACEHOLDER — e.g., "Handles subscription billing..."]` with the description
- Replace `[PLACEHOLDER — link to Confluence, Notion, or internal wiki]` with the docs link or `TODO: add internal documentation link`
- Replace `[PLACEHOLDER — link to operational runbooks]` with the runbooks link or `TODO: add runbooks link`
- Replace `[PLACEHOLDER — link to Jira, Linear, or GitHub Issues board]` with the tracker link or `TODO: add issue tracker link`
- Replace the repo structure `[PLACEHOLDER — Replace with your actual repo structure. Example:]` line with `# Structure will be generated after scaffolding with /plan-project` but keep the example structure intact

### README.md
- Replace `[PLACEHOLDER — link to internal Claude Code documentation]` with the docs link or `TODO: add internal Claude Code documentation link`
- Replace `[PLACEHOLDER — link to security policy]` with a security policy link or `TODO: add security policy link`

### docs/permissions.md
- Replace `[PLACEHOLDER — your security team or platform engineering team]` with the team name or `TODO: add approving team name`

### docs/mcp-setup.md
- Replace `[PLACEHOLDER — your security team]` with the team name or `TODO: add security review team`

### docs/onboarding.md
- Replace `[PLACEHOLDER — your team's Claude Code point of contact or Slack channel]` with the support contact or `TODO: add team contact for Claude Code support`

## After all changes

1. Run `grep -r "PLACEHOLDER" .` (using the Grep tool) to verify no raw placeholders remain
2. Show the appropriate summary (guided or advanced)
3. Suggest running `/plan-project` next

## Important rules

- **Never write credentials or secrets** into any file. Use `${ENV_VAR}` references only.
- **Be idempotent** — if a value is already filled in (not a placeholder or TODO), show it as the current value and ask if they want to change it.
- **Use the Edit tool** for all file modifications, not Write (except for creating `project-config.json`).
- **Always use AskUserQuestion** for every decision — with 3-5 selectable options, a recommended default, and the ability for the user to edit or type their own answer. This is the same UX as plan mode.
- **Save the experience mode** to `.claude/project-config.json` so `/plan-project` can read it.
