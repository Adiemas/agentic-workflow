#!/bin/bash
# hooks/post-tool-use/validate-output.sh
# PostToolUse hook: validates file content after Edit/Write operations
# Checks for secrets, banned patterns, and basic correctness

set -uo pipefail

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | python -c "import sys,json; print(json.load(sys.stdin).get('tool_input',{}).get('file_path',''))" 2>/dev/null || echo "")

if [ -z "$FILE_PATH" ] || [ ! -f "$FILE_PATH" ]; then
  exit 0
fi

ISSUES=""
EXT="${FILE_PATH##*.}"

# Check 1: Hardcoded secrets
if grep -qiE "(password|secret|api_key|api_secret|token|private_key)\s*[:=]\s*[\"'][A-Za-z0-9+/=_-]{8,}[\"']" "$FILE_PATH" 2>/dev/null; then
  ISSUES+="SECURITY: Possible hardcoded secret detected in $FILE_PATH. "
fi

# Check 2: Stack-specific checks
case "$EXT" in
  cs)
    # Check for string concatenation in SQL
    if grep -qE 'SqlCommand.*\+.*"' "$FILE_PATH" 2>/dev/null || grep -qE '"\s*SELECT.*\+' "$FILE_PATH" 2>/dev/null; then
      ISSUES+="SECURITY: Possible SQL injection via string concatenation in $FILE_PATH. Use parameterized queries. "
    fi
    ;;
  py)
    # Check for eval/exec
    if grep -qE '^\s*(eval|exec)\s*\(' "$FILE_PATH" 2>/dev/null; then
      ISSUES+="SECURITY: Use of eval()/exec() detected in $FILE_PATH. "
    fi
    # Check for f-string SQL
    if grep -qE 'execute\(f["\x27]' "$FILE_PATH" 2>/dev/null; then
      ISSUES+="SECURITY: Possible SQL injection via f-string in $FILE_PATH. Use parameterized queries. "
    fi
    ;;
  tsx|ts|jsx|js)
    # Check for dangerouslySetInnerHTML
    if grep -q 'dangerouslySetInnerHTML' "$FILE_PATH" 2>/dev/null; then
      ISSUES+="SECURITY: dangerouslySetInnerHTML used in $FILE_PATH. Verify input is sanitized. "
    fi
    ;;
esac

# Check 3: Common anti-patterns (skip shell scripts, templates, and test files)
if ! echo "$FILE_PATH" | grep -qiE '\.(sh|bash|template)$'; then
  if grep -qE '(console\.log|System\.out\.print)' "$FILE_PATH" 2>/dev/null; then
    if ! echo "$FILE_PATH" | grep -qiE '(test|spec|_test\.)'; then
      ISSUES+="STYLE: Debug logging detected in $FILE_PATH. Consider using structured logger. "
    fi
  fi
fi

if [ -n "$ISSUES" ]; then
  ESCAPED=$(echo "$ISSUES" | python -c "import sys,json; print(json.dumps(sys.stdin.read()))" 2>/dev/null | sed 's/^"//;s/"$//')
  cat <<EOF
{
  "hookSpecificOutput": {
    "hookEventName": "PostToolUse",
    "additionalContext": "Post-write validation: $ESCAPED"
  }
}
EOF
fi

exit 0
