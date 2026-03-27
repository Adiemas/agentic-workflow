# Agentic Workflow System - Architecture

## Overview

Multi-layered agent orchestration system for Streck's internal app development,
inspired by Stripe's Minions blueprint pattern.

## Architecture Layers

```
+---------------------------------------------------+
|                  User Interface                     |
|  Claude Code CLI  |  Skills  |  Slash Commands     |
+---------------------------------------------------+
|              Hook System (24 events)                |
|  PreToolUse | PostToolUse | SessionStart | Stop     |
+---------------------------------------------------+
|           Agent Orchestration Layer                  |
|  Meta-Prompter -> Plan -> Execute -> Validate       |
+---------------------------------------------------+
|              Subagent Pool                           |
|  researcher | code-reviewer | test-runner | ...     |
|  dotnet-dev | python-dev | react-dev | sql | docker |
|  blender-designer | stl-validator | security        |
+---------------------------------------------------+
|              MCP Integration Layer                   |
|  GitHub | PostgreSQL | Filesystem | Memory          |
+---------------------------------------------------+
|           Docker Development Environments            |
|  .NET + SQL Server | Python + PostgreSQL | Blender  |
+---------------------------------------------------+
|              Rules & Templates                       |
|  Coding Standards | Security Rules | Code Templates |
+---------------------------------------------------+
```

## Blueprint Pattern (from Stripe's Minions)

The system uses a hybrid workflow combining deterministic nodes with agentic
decision-making:

- **Deterministic nodes**: Linting, branch creation, CI execution
- **Agentic nodes**: Architecture, implementation, debugging, review
- **Maximum 2 CI rounds**: Prevent infinite agent loops (diminishing returns)
- **Shift left**: Validate early (hooks, linters) before expensive operations

## Component Details

### User Interface Layer

| Component | Description |
|-----------|-------------|
| Claude Code CLI | Primary interface for developer interaction |
| Skills | Reusable multi-step workflows (research, validate, QA) |
| Slash Commands | Quick one-shot operations (/status, /lint, /test) |

### Hook System

Hooks intercept Claude Code lifecycle events to enforce quality gates automatically:

| Hook | Trigger | Purpose |
|------|---------|---------|
| `pre-tool-use/validate-bash.sh` | Before any Bash execution | Syntax check shell commands |
| `pre-tool-use/enforce-rules.sh` | Before file writes | Enforce coding rules per stack |
| `post-tool-use/log-tool-use.sh` | After every tool call | Structured agent activity logging |
| `session-start/detect-stack.sh` | Session initialization | Auto-detect tech stack |
| `stop/qa-gate.sh` | Before session ends | Run QA pipeline if code was written |

### Agent Orchestration Layer

The `meta-prompter` agent generates optimized prompts and coordinates multi-agent
workflows. Standard execution flow:

```
User Request
    |
    v
meta-prompter (opus)
    |-- generates structured plan
    |-- selects appropriate agents
    v
Parallel/Sequential Agent Execution
    |-- researcher (haiku) - background research
    |-- architect (opus) - design decisions
    |-- [stack agent] (sonnet) - implementation
    v
QA Pipeline (qa-orchestrator)
    |-- code-reviewer
    |-- security-scanner
    |-- test-runner
    v
Result
```

### Subagent Pool

Agents are defined in `.claude/agents/` as Markdown files with YAML frontmatter.
Each agent has a focused role, specific tool set, and appropriate model tier:

- **opus**: High-complexity reasoning (architect, meta-prompter)
- **sonnet**: Standard development tasks (all tech-stack and QA agents)
- **haiku**: Fast, lightweight tasks (researcher, git-ops, doc-writer)

### MCP Integration Layer

Model Context Protocol servers extend agent capabilities with external data access:

| MCP Server | Purpose |
|------------|---------|
| `github` | Repository operations, PR management, issue tracking |
| `postgres` | Direct database queries for schema inspection |
| `filesystem` | Structured file access outside the project root |
| `memory` | Persistent cross-session knowledge storage |

### Docker Environments

Isolated, reproducible development environments for each tech stack:

| Environment | Services | Use Case |
|-------------|----------|----------|
| `docker/dotnet/` | .NET 8 + SQL Server 2022 | C# ASP.NET Core apps |
| `docker/python/` | Python 3.12 + PostgreSQL 15 | FastAPI/SQLAlchemy apps |
| `docker/blender/` | Blender headless | STL generation, mesh validation |

### Rules & Templates

- **`rules/global.md`** — Universal coding standards (security, logging, git)
- **`rules/dotnet.md`** — C# style, EF Core, ASP.NET Core conventions
- **`rules/python.md`** — Python style, FastAPI, SQLAlchemy conventions
- **`rules/react.md`** — React/TypeScript, component patterns, state management
- **`templates/`** — Scaffold templates for controllers, services, models, tests

## Data Flow: Feature Development

```
Developer: "Add user authentication endpoint"
    |
    v
[Session Start Hook] detect-stack.sh identifies .NET project
    |
    v
meta-prompter: generates plan
  1. researcher -> find ASP.NET Core JWT auth patterns
  2. architect -> design auth middleware
  3. dotnet-developer -> implement endpoint
  4. test-runner -> write and run tests
  5. security-scanner -> check for vulnerabilities
    |
    v
[Pre-Tool-Use Hook] enforce-rules.sh validates .NET conventions
    |
    v
[Post-Tool-Use Hook] log-tool-use.sh records activity to logging/
    |
    v
[Stop Hook] qa-gate.sh triggers QA pipeline
    |
    v
qa-orchestrator: coordinates review
  - code-reviewer -> quality check
  - security-scanner -> OWASP scan
  - test-runner -> execute tests
    |
    v
Result delivered to developer
```

## Architecture Decision Records

### ADR-001: Model Tier Assignment
**Decision**: Use opus for planning/architecture, sonnet for implementation, haiku for speed tasks.
**Rationale**: Cost/capability tradeoff — expensive models only where reasoning depth matters.

### ADR-002: Hook-Based Quality Gates
**Decision**: Enforce rules via hooks rather than agent prompts.
**Rationale**: Deterministic enforcement cannot be overridden by agent hallucination.

### ADR-003: Maximum 2 CI Rounds
**Decision**: Limit agent retry loops to 2 rounds of CI feedback.
**Rationale**: Diminishing returns after 2 rounds; prevents runaway costs and infinite loops.

### ADR-004: Python (not python3) on Windows
**Decision**: Use `python` command in all scripts.
**Rationale**: Windows does not alias `python3`; `python` works cross-platform in this environment.
