# Tutorial 03: Claude Code Capabilities Reference

This is the reference guide for everything Claude Code can do that is relevant to
Streck developers. Use this when you know what you want to accomplish but need to
know which tool or skill to reach for.

---

## Subagents

Subagents are specialized Claude instances defined in `.claude/agents/`. Each agent
has a focused role, a specific set of permitted tools, and a model tier matched to
its task complexity.

### How to Invoke an Agent

**Natural language (Claude routes automatically):**
```
> Review the code I just wrote for security issues
```
Claude Code selects the `security-scanner` agent automatically based on the request.

**Explicit @mention (direct invocation):**
```
> @dotnet-developer add a GetByDepartment method to EmployeeRepository.cs
> @architect design the caching strategy for the reporting dashboard
> @code-reviewer review Features/TimeEntry/ for standards compliance
```

**Via skill (orchestrated invocation):**
```
> /validate-code
```
This skill invokes `qa-orchestrator`, which in turn invokes `code-reviewer`,
`security-scanner`, and `test-runner` in the right order.

### Agent Roster

| Agent | Model | Best For |
|-------|-------|----------|
| `dotnet-developer` | Sonnet | C# code generation, EF Core, ASP.NET Core, SQL Server |
| `architect` | Opus | System design, architecture decisions, implementation planning |
| `code-reviewer` | Sonnet | Code quality, standards adherence, security review |
| `test-runner` | Sonnet | Running tests, analyzing failures, suggesting fixes |
| `debugger` | Sonnet | Diagnosing errors, tracing unexpected behavior |
| `security-scanner` | Sonnet | OWASP Top 10, secrets exposure, injection risks |
| `qa-orchestrator` | Sonnet | Coordinating the full QA pipeline |
| `meta-prompter` | Opus | Generating multi-agent execution plans |
| `requirements-analyst` | Sonnet | Extracting and structuring requirements |
| `researcher` | Haiku | Web research, documentation lookup, API exploration |
| `sql-specialist` | Sonnet | Schema design, query optimization, migrations |
| `git-ops` | Haiku | Branch management, rebasing, PR preparation |
| `doc-writer` | Haiku | Technical documentation, API docs, changelogs |

**Model tier rationale:**
- **Opus** (most capable, most expensive): Only for planning and architecture where
  deep multi-step reasoning matters
- **Sonnet** (balanced): Implementation, review, debugging -- the default for most work
- **Haiku** (fastest, cheapest): Research, documentation, simple git operations

### Agents Remember Things

Agents with `memory: project` in their frontmatter (architect, code-reviewer)
maintain a persistent memory across sessions. If the architect decides "we use
Minimal APIs, not controllers" it remembers that decision in the next session.

To see what an agent remembers:
```
> What architecture decisions has @architect recorded?
```

---

## Skills (Slash Commands)

Skills are multi-step workflows defined in `.claude/skills/`. They are invoked with
a `/` prefix and often orchestrate multiple agents.

### Complete Skill Reference

#### `/gather-requirements [description]`
Delegates to `requirements-analyst` to run structured questioning rounds and produce
a requirements document. Saves output to `docs/requirements/`.

```
> /gather-requirements new approval workflow for purchase orders
> /gather-requirements add two-factor authentication to the employee portal
```

#### `/spec-writer [type] [name]`
Generates a structured planning document from gathered requirements.
Types: `prd`, `tech-spec`, `prp`, `adr`

```
> /spec-writer tech-spec purchase-order-approval
> /spec-writer adr choosing-redis-for-session-cache
```

#### `/meta-plan [task description]`
Delegates to `meta-prompter` (Opus) to decompose a complex task into a phased
multi-agent execution plan. Presents the plan for approval before executing.

```
> /meta-plan add role-based access control to the inventory app
> /meta-plan migrate the reporting database from SQL Server 2017 to 2022
```

#### `/scaffold-dotnet-feature [EntityName] [properties] [options]`
Generates a complete vertical feature slice: entity, EF config, repository, service,
controller/endpoints, DTOs, mapping extensions, FluentValidation validator, DI
registration, unit tests, and integration tests.

```
> /scaffold-dotnet-feature WorkOrder
> /scaffold-dotnet-feature Employee "Name:string, EmployeeId:string, DepartmentId:int"
> /scaffold-dotnet-feature Shipment "TrackingNumber:string, Weight:decimal" --id-type Guid
```

#### `/branch-develop [feature-name]`
Creates a feature branch from `main` (or `develop`), detects the tech stack, and
injects relevant coding rules into context.

```
> /branch-develop purchase-order-approval
> /branch-develop WI-5200-fix-report-timezone
```

#### `/validate-code`
Runs the full QA pipeline on changed files: code review, security scan, test
execution. Blocks the session with a summary if critical issues are found.

```
> /validate-code
```

#### `/ado-workflow [work-item-id]`
Full ADO lifecycle: commits staged changes, pushes branch, creates PR linked to
the work item, updates work item state.

```
> /ado-workflow 5103
```

#### `/prd-to-dev [path-to-prd]`
Takes a PRD document and runs the full pipeline: requirements analysis, work item
creation in ADO, tech spec generation, agentic implementation per work item.

```
> /prd-to-dev docs/requirements/inventory-management-prd.md
> /prd-to-dev "Search Obsidian vault for the Purchase Order PRD"
```

#### `/status`
Shows git status, last 5 commits, running Docker containers, and agent memory.
Run at the start of every session.

#### `/lint`
Runs the stack-appropriate linter (`dotnet format`, `ruff`, or `eslint`).

#### `/test`
Runs the stack-appropriate test suite and summarizes results.

#### `/qa-check`
Alias for `/validate-code` -- runs the comprehensive QA pipeline.

---

## Hooks

Hooks are shell scripts that the Claude Code hook system runs automatically at
specific lifecycle events. They enforce standards without requiring you to remember
to run them.

### How Hooks Work

Every time Claude Code performs a tool call, the hook system intercepts it. Hooks
can inspect the input, run validation, inject context back into Claude's awareness,
or block the operation entirely.

Our hooks are configured in `.claude/settings.json` and implemented in `hooks/`.

### Hook Inventory

| Hook | Trigger | What It Does |
|------|---------|-------------|
| `pre-tool-use/validate-bash.sh` | Before any `Bash` call | Syntax-checks the shell command; blocks obviously dangerous patterns |
| `pre-tool-use/enforce-rules.sh` | Before any `Edit` or `Write` call | Reads the target file extension, injects the matching coding rules (dotnet, python, react) into Claude's context |
| `post-tool-use/log-changes.sh` | After any `Edit` or `Write` | Appends a structured log entry to `logging/agent-runs/` (async, non-blocking) |
| `post-tool-use/validate-output.sh` | After any `Edit` or `Write` | Scans the written file for hardcoded secrets, SQL string concatenation, and stack-specific anti-patterns |
| `subagent-start/inject-context.sh` | When any subagent starts | Injects project-wide context (CLAUDE.md, active branch, recent decisions) into the subagent's system prompt |
| `session-start/setup-env.sh` | On session startup or resume | Detects tech stack, sets environment variables, checks Docker status |
| `stop/qa-gate.sh` | Before Claude Code stops | If any code was written this session, runs the QA pipeline. Warns if issues found. |
| `user-prompt-submit/inject-stack-rules.sh` | On every user prompt | Detects keywords in the prompt and injects relevant rules (e.g., "SQL query" injects `rules/dotnet/sql-server.md`) |

### What This Means Practically

When you write this prompt:

```
> Add a new SQL query to get employees by department
```

Here is what happens invisibly:
1. `inject-stack-rules.sh` detects "SQL query" and injects `rules/dotnet/sql-server.md`
   into Claude's context -- so it knows to use parameterized queries, `AsNoTracking()`,
   and avoid `ToList()` before `Where()`
2. Claude writes the code
3. `enforce-rules.sh` fires before the write, confirming the file is `.cs` and
   injecting the full dotnet coding standards
4. `validate-output.sh` fires after the write, scanning for SQL string concatenation

You get standards enforcement automatically, every time, without thinking about it.

---

## MCP Servers

MCP (Model Context Protocol) servers extend Claude Code with real-time access to
external systems. They are configured once and available in every session.

### Azure DevOps MCP

**What it enables:** Claude Code can query and update ADO without you copying and
pasting between windows.

```
> List my active work items
> Show details for work item 5103
> Create a new task "Write unit tests for ExcelExportService" under WI-5103
> What is the status of PR #441?
> Run the CI pipeline for branch feature/export-to-excel
```

### Obsidian MCP

**What it enables:** Claude Code can read and write your Obsidian knowledge base.
Useful for storing research, reading PRDs that live in your vault, and building
a knowledge base from code sessions.

```
> Search my Obsidian vault for notes about the Reporting API
> Save a summary of today's architecture decisions to my Obsidian vault
> Read the PRD from my vault: "Projects/StreckTimeTracker/PRD.md"
```

### NotebookLM MCP

**What it enables:** Claude Code can query Google NotebookLM notebooks for
grounded answers from documents you have uploaded there (specs, meeting notes,
compliance documents).

```
> Query the "Streck Compliance" notebook: what are the data retention requirements?
> Upload the tech spec to NotebookLM for future reference
```

### GitHub MCP

**What it enables:** For open-source dependencies or GitHub-hosted repos, Claude
Code can read issues, PRs, and code directly.

```
> What are the open issues in ClosedXML/ClosedXML related to memory leaks?
> Show me the changelog for EF Core 9 releases
```

---

## Plan Mode

**Trigger:** `Shift+Tab` to toggle on/off

Plan Mode is the single most important safety feature for new Claude Code users.
When enabled, Claude Code shows you a detailed plan of what it intends to do -- files
to create, files to modify, commands to run -- and waits for your explicit approval
before doing anything.

**When to use Plan Mode:**
- When working in a production codebase for the first time
- When asking Claude to refactor or restructure existing code
- When running any scaffold command on an existing project
- Whenever you are unsure of the blast radius of a request

**What a Plan Mode output looks like:**
```
Plan for: "Add caching to the GetMetrics endpoint"

I will make the following changes:

1. MODIFY src/StreckReporting.Api/Features/Reports/QualityMetricsEndpoints.cs
   - Add IMemoryCache parameter to endpoint handler
   - Wrap GetMetricsAsync call with cache check/set logic
   - Cache key: "metrics:{from}:{to}:{departmentId}"
   - TTL: 5 minutes

2. MODIFY src/StreckReporting.Api/Extensions/ServiceExtensions.cs
   - Add services.AddMemoryCache()

3. MODIFY src/StreckReporting.Api.Tests/Unit/QualityMetricsTests.cs
   - Add test for cache hit behavior
   - Add test for cache miss behavior

No files will be deleted.
No database migrations required.

Approve? [y/n]
```

Type `y` to proceed, `n` to cancel, or describe modifications before approving.

---

## Git Worktrees

Git worktrees let you check out multiple branches simultaneously into separate
directories. This is useful for working on two features in parallel without constant
branch switching.

### Basic Usage

```
> Use the superpowers:using-git-worktrees skill to set up isolated work on WI-5200
```

Or manually:

```bash
# Create a worktree for a new feature branch
git worktree add ../StreckReporting-WI5200 -b feature/WI-5200-fix-timezone

# Open a new terminal, navigate there, and start Claude Code
cd ../StreckReporting-WI5200
claude
```

Each worktree is a fully independent working directory -- changes in one do not
affect the other. When you are done:

```bash
git worktree remove ../StreckReporting-WI5200
```

**Practical scenario:** You are mid-feature on WI-5103 when a P1 bug comes in. Instead
of stashing your work, create a worktree for the hotfix, fix it there, and your
feature branch stays untouched.

---

## Agent Teams (Parallel Execution)

For tasks with multiple independent subtasks, Claude Code can dispatch several
subagents to work in parallel and then merge their results.

### Using the Dispatching Skill

```
> Use the superpowers:dispatching-parallel-agents skill for:
  1. Write unit tests for ExcelExportService
  2. Write integration tests for the /reports/export endpoint
  3. Update the API documentation in docs/api/reports.md
```

The skill analyzes the tasks, confirms they are independent (no shared state), and
dispatches three agents simultaneously. You get results from all three in parallel
rather than waiting for each sequentially.

**When to use:** Tasks that do not depend on each other's output. Writing tests and
writing docs are independent. Writing a migration and then running it are not.

---

## Superpowers Plugin Skills

The Superpowers plugin provides a structured methodology layer. Each skill is invoked
via the `Skill` tool or by asking Claude to use it by name.

### `superpowers:brainstorming`
**When:** Before any creative decision -- choosing a library, designing an API shape,
picking a caching strategy. Use before you have committed to an approach.

```
> Use superpowers:brainstorming to explore approaches for handling large Excel exports
  that could timeout the HTTP request
```

Generates multiple distinct approaches with trade-offs, then helps you select one.

### `superpowers:writing-plans`
**When:** You have requirements or a spec and need a step-by-step implementation plan
before touching code. Creates a saved `.claude/plans/` file.

```
> Use superpowers:writing-plans for the purchase order approval workflow
```

### `superpowers:executing-plans`
**When:** You have a written plan (from `writing-plans` or manually created) and want
to execute it with review checkpoints between phases.

```
> Use superpowers:executing-plans
```

Reads the saved plan, works through each step, and pauses for your review at each
phase boundary.

### `superpowers:test-driven-development`
**When:** Before implementing any new feature or bugfix. Forces the red-green-refactor
cycle: write failing tests first, then implement until they pass.

```
> Use superpowers:test-driven-development to implement the daily hours cap validation
```

### `superpowers:requesting-code-review`
**When:** Implementation is complete and you are about to create a PR.

```
> Use superpowers:requesting-code-review
```

More thorough than `@code-reviewer` alone -- checks against the original requirements,
verifies all acceptance criteria, and produces a PR readiness verdict.

### `superpowers:receiving-code-review`
**When:** You have received PR feedback from a human reviewer and want help
understanding and implementing it correctly.

```
> Use superpowers:receiving-code-review -- the reviewer said "this service violates SRP"
  but I'm not sure what they mean or how to fix it
```

### `superpowers:systematic-debugging`
**When:** You have a bug, test failure, or unexpected behavior and are not sure
where to start.

```
> Use superpowers:systematic-debugging -- the integration tests pass locally but
  fail in CI with a 500 error on the export endpoint
```

Walks through hypothesis formation, evidence gathering, and fix verification
systematically rather than guessing.

### `superpowers:subagent-driven-development`
**When:** You have a plan with multiple independent implementation tasks and want
to drive them in the current session using subagents.

```
> Use superpowers:subagent-driven-development to implement all tasks in the plan
```

### `superpowers:finishing-a-development-branch`
**When:** Implementation is complete, all tests pass, and you need to decide how
to integrate the work (PR, squash, rebase, etc.).

```
> Use superpowers:finishing-a-development-branch
```

Guides the completion: final review, commit cleanup, PR creation, work item update.

### `superpowers:dispatching-parallel-agents`
**When:** Facing 2+ independent tasks that can run without depending on each other.

```
> Use superpowers:dispatching-parallel-agents for writing tests and updating docs
```

### `superpowers:verification-before-completion`
**When:** About to claim work is done, before committing or creating a PR.

```
> Use superpowers:verification-before-completion
```

Forces running the actual verification commands (`dotnet build`, `dotnet test`,
`/lint`) rather than assuming everything is fine.

### `superpowers:using-git-worktrees`
**When:** Starting feature work that needs isolation from your current workspace.

```
> Use superpowers:using-git-worktrees to set up for WI-5200
```

---

## Programmatic Usage (CI/CD)

Claude Code can run non-interactively using the `-p` flag. This is useful for
automated pipelines -- for example, generating a changelog, reviewing a PR, or
running a nightly code quality scan.

### Basic Non-Interactive Mode

```bash
# Run a single prompt and exit
claude -p "Review the changed files for security issues and output a JSON report"

# Pipe output to a file
claude -p "Generate a changelog from the last 10 commits" > CHANGELOG.md

# Use in a CI script
claude -p "Run dotnet test and report any failures as GitHub annotations" \
  --output-format json
```

### Example: Automated PR Review in ADO Pipeline

Add this to your `azure-pipelines.yml`:

```yaml
- task: Bash@3
  displayName: 'Claude Code PR Review'
  inputs:
    targetType: inline
    script: |
      claude -p "Review the PR diff for security issues and coding standards violations.
                 Output a markdown report. Exit code 1 if critical issues found." \
        --dangerously-skip-permissions
  env:
    ANTHROPIC_API_KEY: $(ANTHROPIC_API_KEY)
```

**Note:** `--dangerously-skip-permissions` bypasses interactive permission prompts
for CI use. Only use this in controlled CI environments where the prompt is known
and trusted. The deny list in `settings.json` (`rm -rf`, `sudo`, etc.) still applies.

### Example: Nightly Documentation Update

```bash
# Run every night via Windows Task Scheduler or cron
claude -p "Read all new public methods added since yesterday and update docs/api/ accordingly" \
  --cwd C:/Projects/StreckInventory
```

---

## Tips and Tricks

### Use `/compact` When Context Gets Large

Claude Code's context window is large but not infinite. After 30-40 back-and-forth
exchanges, or after generating many files, the context fills up and Claude Code can
start losing track of earlier decisions.

```
> /compact
```

This summarizes the entire conversation into a compact representation and continues
from there. You lose verbatim history but keep the essential decisions and state.
Use it proactively rather than waiting for degraded responses.

### Use `@file` to Reference Specific Files

Instead of describing a file, reference it directly so Claude Code reads the exact
current contents:

```
> @src/Features/Employee/EmployeeService.cs the GetByDepartment method is N+1 -- fix it
> @docs/tech-spec-time-tracking.md does this spec cover the Friday reminder requirement?
```

### Use `!command` to Run Shell Commands Inline

Without leaving the Claude Code session, run a shell command and see the output:

```
> !git log --oneline -5
> !dotnet build 2>&1 | tail -20
> !docker ps
```

The output appears in the session and Claude Code can reference it in its next response.

### Use `/clear` to Start Fresh

`/clear` resets the conversation context completely. Claude Code forgets the conversation
but your files on disk are unchanged. Use this when:
- You finished one task and are starting an unrelated one
- The conversation has gone off track and you want a clean slate
- You want to test whether Claude Code reaches the same conclusion from scratch

### Use `Ctrl+B` to Background a Task

If Claude Code is running a long operation (e.g., running tests, generating many files),
press `Ctrl+B` to send it to the background and return to the prompt. You can start
a new task or ask a question while it finishes. Claude Code notifies you when the
background task completes.

### Enable Plan Mode by Default for Safety

If you want Plan Mode on by default for all sessions in this project, add to
`.claude/settings.local.json` (your personal overrides, not committed to git):

```json
{
  "permissions": {
    "defaultMode": "plan"
  }
}
```

### Check Token Usage

If you are on a usage-limited plan, check where you are:

```
> /cost
```

Shows tokens used this session and an estimated cost.

### Use `@` to Reference Multiple Files

You can reference several files in one prompt:

```
> @src/Features/Reports/QualityMetricsService.cs
  @src/Features/Reports/QualityMetricsEndpoints.cs
  These two files are tightly coupled. Propose a refactoring that separates concerns.
```
