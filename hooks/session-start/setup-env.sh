#!/bin/bash
# hooks/session-start/setup-env.sh
# SessionStart hook: sets up environment and injects project context

set -uo pipefail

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
Use /scaffold-dotnet-feature or /scaffold-python to create new projects
Use /validate-code to run the full validation pipeline
Use /design-miniature to start a Blender miniature workflow
EOF

exit 0
