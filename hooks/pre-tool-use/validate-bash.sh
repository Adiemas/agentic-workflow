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
