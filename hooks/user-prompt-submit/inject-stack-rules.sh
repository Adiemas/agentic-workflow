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
