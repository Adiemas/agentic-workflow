# Agentic Workflow System - Project Rules

## Project Overview
This is an agentic coding workflow system for Streck's internal app development.
It provides Claude Code hooks, skills, agents, and orchestration for:
- C# / ASP.NET Core / SQL Server internal applications
- Python / FastAPI / React / PostgreSQL full-stack internal applications
- 3D miniature design via Blender (hobby project)

## Tech Stack Detection
- If working in a directory containing `*.csproj` or `*.sln` -> apply rules from `rules/dotnet/`
- If working in a directory containing `pyproject.toml` or `requirements.txt` -> apply rules from `rules/python/`
- If working in a directory containing `package.json` with React -> apply rules from `rules/react/`
- If working with `*.py` files in `scripts/blender/` -> apply Blender scripting rules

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
