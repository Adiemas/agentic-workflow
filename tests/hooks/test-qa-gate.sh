#!/bin/bash
# Test the qa-gate stop hook

HOOK="hooks/stop/qa-gate.sh"

echo "Testing qa-gate.sh hook..."
echo ""

# Test with clean working directory (should produce no output)
result=$(echo '{}' | bash "$HOOK" 2>/dev/null)
if [ -z "$result" ] || echo "$result" | grep -q "systemMessage"; then
  echo "PASS: Produces valid output or no output"
else
  echo "FAIL: Unexpected output format"
fi

# Verify JSON output is valid when there are issues
result=$(echo '{}' | bash "$HOOK" 2>/dev/null)
if [ -n "$result" ]; then
  echo "$result" | python -c "import sys,json; json.load(sys.stdin); print('PASS: Valid JSON output')" 2>/dev/null || echo "FAIL: Invalid JSON"
else
  echo "PASS: No output (clean state)"
fi

echo ""
echo "Done"
