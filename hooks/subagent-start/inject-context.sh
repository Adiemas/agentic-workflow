#!/bin/bash
# hooks/subagent-start/inject-context.sh
# SubagentStart hook: injects project context when subagents are spawned

set -uo pipefail

INPUT=$(cat)
AGENT_TYPE=$(echo "$INPUT" | python -c "import sys,json; print(json.load(sys.stdin).get('agent_type',''))" 2>/dev/null || echo "")
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

# Log subagent start
LOG_DIR="logging/agent-runs"
mkdir -p "$LOG_DIR"
echo "{\"timestamp\":\"$TIMESTAMP\",\"event\":\"subagent_start\",\"agent\":\"$AGENT_TYPE\"}" >> "$LOG_DIR/subagent-activity.jsonl" 2>/dev/null

# Inject project root context
cat <<EOF
Project root: $(pwd)
Active git branch: $(git branch --show-current 2>/dev/null || echo "unknown")
Recent changes: $(git diff --stat HEAD~1 2>/dev/null | tail -1 || echo "none")
EOF

exit 0
