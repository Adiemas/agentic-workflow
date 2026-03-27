#!/bin/bash
# hooks/pre-tool-use/enforce-rules.sh
# PreToolUse hook for Edit|Write: injects coding rules based on file extension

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
