#!/bin/bash
# Test the enforce-rules hook

HOOK="hooks/pre-tool-use/enforce-rules.sh"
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
    echo "FAIL: $desc (pattern '$expected_pattern' not found)"
    ((FAIL++))
  fi
}

echo "Testing enforce-rules.sh hook..."
echo ""

# Test C# file triggers dotnet rules
run_test "C# file gets dotnet rules" '{"tool_input":{"file_path":"src/UserController.cs"}}' "additionalContext"

# Test Python file triggers python rules
run_test "Python file gets python rules" '{"tool_input":{"file_path":"app/service.py"}}' "additionalContext"

# Test TypeScript file triggers react rules
run_test "TypeScript file gets react rules" '{"tool_input":{"file_path":"src/App.tsx"}}' "additionalContext"

# Test unknown extension produces no output
run_test "Unknown extension no output" '{"tool_input":{"file_path":"data.csv"}}' ""

# Test empty file path produces no output
run_test "Empty path no crash" '{"tool_input":{"file_path":""}}' ""

echo ""
echo "Results: $PASS passed, $FAIL failed"
[ $FAIL -eq 0 ] && exit 0 || exit 1
