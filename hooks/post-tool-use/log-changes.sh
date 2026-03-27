#!/bin/bash
# hooks/post-tool-use/log-changes.sh
# PostToolUse hook: logs all file modifications to agent run log

set -euo pipefail

INPUT=$(cat)
TOOL_NAME=$(echo "$INPUT" | python -c "import sys,json; print(json.load(sys.stdin).get('tool_name',''))" 2>/dev/null || echo "")
FILE_PATH=$(echo "$INPUT" | python -c "import sys,json; print(json.load(sys.stdin).get('tool_input',{}).get('file_path',''))" 2>/dev/null || echo "")
SESSION_ID=$(echo "$INPUT" | python -c "import sys,json; print(json.load(sys.stdin).get('session_id','unknown'))" 2>/dev/null || echo "unknown")
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

LOG_DIR="logging/agent-runs"
LOG_FILE="$LOG_DIR/session-${SESSION_ID}.jsonl"

mkdir -p "$LOG_DIR"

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
