#!/bin/bash
# hooks/stop/qa-gate.sh
# Stop hook: runs QA validation before Claude finishes

set -euo pipefail

INPUT=$(cat)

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
    # Check for hardcoded secrets patterns
    if grep -qiE "(password|secret|api_key|token)\s*=\s*[\"'][^\"']+[\"']" "$file" 2>/dev/null; then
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
