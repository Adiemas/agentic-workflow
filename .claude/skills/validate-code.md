---
name: validate-code
description: Run the full validation pipeline on current changes
---

# Validate Code Skill

Run the complete QA validation pipeline on current code changes.

## Instructions
1. Run `git diff --name-only` to identify changed files
2. Delegate to `qa-orchestrator` agent which will coordinate:
   - Code review (code-reviewer agent)
   - Security scan (security-scanner agent)
   - Test execution (test-runner agent)
3. Present the unified QA report
4. Block if any critical issues found

## Usage
```
/validate-code
```
