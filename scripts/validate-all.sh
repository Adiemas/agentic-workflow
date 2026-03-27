#!/bin/bash
# scripts/validate-all.sh
# Validates the entire agentic workflow setup

set -uo pipefail

PASS=0
FAIL=0
WARN=0

check() {
  local desc="$1"
  local cmd="$2"
  if eval "$cmd" &>/dev/null; then
    echo "  PASS: $desc"
    ((PASS++))
  else
    echo "  FAIL: $desc"
    ((FAIL++))
  fi
}

warn_check() {
  local desc="$1"
  local cmd="$2"
  if eval "$cmd" &>/dev/null; then
    echo "  PASS: $desc"
    ((PASS++))
  else
    echo "  WARN: $desc"
    ((WARN++))
  fi
}

echo "Validating Agentic Workflow Setup..."
echo ""

echo "--- File Structure ---"
check "CLAUDE.md exists" "[ -f CLAUDE.md ]"
check ".claude/settings.json exists" "[ -f .claude/settings.json ]"
check "Agent definitions exist" "[ -d .claude/agents ] && [ -n \"$(ls .claude/agents/*.md 2>/dev/null)\" ]"
check "Skills exist" "[ -d .claude/skills ] && [ -n \"$(ls .claude/skills/*.md 2>/dev/null)\" ]"
check "Commands exist" "[ -d .claude/commands ] && [ -n \"$(ls .claude/commands/*.md 2>/dev/null)\" ]"
check "Hook scripts exist" "[ -d hooks ] && [ -n \"$(find hooks -name '*.sh' 2>/dev/null)\" ]"
check "Rules exist" "[ -d rules ] && [ -n \"$(find rules -name '*.md' 2>/dev/null)\" ]"
check "Templates exist" "[ -d templates ] && [ -n \"$(find templates -name '*.template' 2>/dev/null)\" ]"
check "Docker configs exist" "[ -d docker ] && [ -n \"$(find docker -name 'docker-compose.yml' 2>/dev/null)\" ]"

echo ""
echo "--- Hook Scripts ---"
for hook in hooks/*/*.sh; do
  check "Syntax OK: $hook" "bash -n $hook"
done

echo ""
echo "--- Agent Definitions ---"
for agent in .claude/agents/*.md; do
  check "Has frontmatter: $agent" "head -1 $agent | grep -q -- '---'"
  check "Has name field: $agent" "grep -q '^name:' $agent"
  check "Has description: $agent" "grep -q '^description:' $agent"
done

echo ""
echo "--- Orchestration ---"
check "package.json exists" "[ -f orchestration/package.json ]"
check "node_modules installed" "[ -d orchestration/node_modules ]"
warn_check "TypeScript compiles" "cd orchestration && npx tsc --noEmit 2>/dev/null"

echo ""
echo "--- Optional ---"
warn_check "Blender available" "command -v blender"
warn_check "Docker running" "docker info"
warn_check "Claude Code CLI" "command -v claude"

echo ""
echo "================================="
echo "Results: $PASS passed, $FAIL failed, $WARN warnings"
echo "================================="

[ $FAIL -eq 0 ] && echo "All required checks passed!" || echo "Some checks failed - review above."
exit $FAIL
