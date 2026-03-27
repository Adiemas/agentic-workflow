---
name: qa-check
description: Run a comprehensive QA assessment on the current codebase
---

# QA Check Skill

Run a comprehensive quality assessment on recent code changes.

## Instructions
1. Delegate to the `qa-orchestrator` agent
2. The orchestrator will coordinate:
   - Code review across all modified files
   - Security vulnerability scan
   - Test suite execution
   - Architecture compliance check
3. Present unified QA report with pass/fail verdict
4. List all blocking issues that must be resolved

## Usage
```
/qa-check
```
