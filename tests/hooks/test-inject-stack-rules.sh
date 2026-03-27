#!/bin/bash
# Test the inject-stack-rules hook

HOOK="hooks/user-prompt-submit/inject-stack-rules.sh"
PASS=0
FAIL=0

run_test() {
  local desc="$1"
  local input="$2"
  local expected_pattern="$3"

  result=$(echo "$input" | bash "$HOOK" 2>/dev/null)

  if echo "$result" | grep -q "$expected_pattern" 2>/dev/null; then
    echo "PASS: $desc"
    ((PASS++))
  else
    echo "FAIL: $desc"
    ((FAIL++))
  fi
}

echo "Testing inject-stack-rules.sh hook..."
echo ""

run_test "C# prompt detected" '{"prompt":"create a c# controller for users"}' "C#/.NET"
run_test "Python prompt detected" '{"prompt":"add a fastapi endpoint for users"}' "Python"
run_test "React prompt detected" '{"prompt":"create a react component for the dashboard"}' "React"
run_test "Blender prompt detected" '{"prompt":"design a warhammer miniature"}' "Blender"
run_test "Docker prompt detected" '{"prompt":"set up a docker compose environment"}' "Docker"
run_test "No stack detected" '{"prompt":"what time is it"}' ""

echo ""
echo "Results: $PASS passed, $FAIL failed"
[ $FAIL -eq 0 ] && exit 0 || exit 1
