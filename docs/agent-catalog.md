# Agent Catalog

All agents are defined in `.claude/agents/` as Markdown files with YAML frontmatter.
Agents are invoked automatically by skills/orchestration or explicitly via `Agent` tool calls.

## Core Agents

| Agent | Model | Tools | Purpose |
|-------|-------|-------|---------|
| researcher | haiku | Read, Glob, Grep, Bash, WebSearch, WebFetch | Deep topic research — documentation, APIs, GitHub repos, best practices |
| code-reviewer | sonnet | Read, Grep, Glob, Bash | Code quality review — standards adherence, performance, maintainability |
| test-runner | sonnet | Bash, Read, Grep, Glob | Test execution and failure analysis |
| architect | opus | Read, Grep, Glob, Bash, WebSearch, WebFetch | System design decisions, architecture reviews, implementation planning |
| debugger | sonnet | Read, Edit, Bash, Grep, Glob | Bug diagnosis and fix — errors, test failures, unexpected behavior |
| security-scanner | sonnet | Read, Grep, Glob, Bash | Vulnerability scanning — OWASP Top 10, secrets exposure, injection risks |
| meta-prompter | opus | Read, Grep, Glob, Bash | Prompt generation and multi-agent workflow orchestration |
| qa-orchestrator | sonnet | Read, Grep, Glob, Bash, Agent | QA pipeline coordination — delegates to reviewer, scanner, test-runner |
| requirements-analyst | sonnet | Read, Grep, Glob, Bash, WebSearch | Recursive requirements gathering, PRD/tech spec generation |

## Tech-Stack Agents

| Agent | Model | Stack | Tools | Purpose |
|-------|-------|-------|-------|---------|
| dotnet-developer | sonnet | C#/.NET | Read, Edit, Write, Bash, Grep, Glob | ASP.NET Core, Entity Framework, SQL Server code generation |
| python-developer | sonnet | Python | Read, Edit, Write, Bash, Grep, Glob | FastAPI, SQLAlchemy, PostgreSQL code generation |
| react-developer | sonnet | React/TS | Read, Edit, Write, Bash, Grep, Glob | React component development, state management, frontend implementation |
| sql-specialist | sonnet | SQL | Read, Edit, Write, Bash, Grep, Glob | Schema design, migrations, query optimization for SQL Server and PostgreSQL |
| docker-ops | sonnet | Docker | Bash, Read, Edit, Write, Grep, Glob | Container builds, Docker Compose environments, container management |
| git-ops | haiku | Git | Bash, Read, Grep | Feature branches, rebasing, merging, PR preparation |
| doc-writer | haiku | All | Read, Write, Edit, Grep, Glob | Technical documentation, API docs, and guides |

## Hobby Agents

| Agent | Model | Tools | Purpose |
|-------|-------|-------|---------|
| blender-designer | sonnet | Read, Write, Edit, Bash, Grep, Glob | 3D miniature design — writes Blender Python scripts, exports STL files |
| stl-validator | haiku | Bash, Read | Mesh validation for 3D printing — checks manifold geometry, wall thickness |

## Model Tier Rationale

| Tier | Model | When to Use |
|------|-------|-------------|
| High reasoning | opus | Complex planning, architecture decisions, multi-step orchestration |
| Standard | sonnet | Implementation, review, debugging, security scanning |
| Fast/cheap | haiku | Research, git ops, documentation, simple validation |

## Agent Configuration Reference

Each agent file follows this frontmatter schema:

```yaml
---
name: agent-name          # Identifier used in Agent tool calls
description: ...          # When to invoke this agent (used by auto-selection)
tools: Read, Edit, ...    # Permitted tools (comma-separated)
model: haiku|sonnet|opus  # Claude model tier
memory: project           # Optional: enables persistent project memory
maxTurns: 20              # Optional: maximum agentic loop iterations
skills:                   # Optional: skills available to this agent
  - skill-name
---
```

## Invocation Patterns

### Direct invocation (from orchestration)
```typescript
await runAgent({
  name: 'researcher',
  prompt: 'Research FastAPI authentication patterns',
  tools: ['WebSearch', 'WebFetch', 'Read'],
  model: 'haiku',
});
```

### Via skill workflow
```
/research "JWT authentication in ASP.NET Core"
# Internally invokes: researcher -> architect -> code-reviewer
```

### Via qa-orchestrator
```
/qa
# Internally invokes: code-reviewer, security-scanner, test-runner in parallel
```
