---
name: meta-plan
description: Generate an optimized multi-agent execution plan for a complex task
---

# Meta-Plan Skill

Generate a structured execution plan that orchestrates multiple agents.

## Instructions
1. Delegate to the `meta-prompter` agent with the user's task
2. The meta-prompter will:
   - Decompose the task into subtasks
   - Assign each subtask to the optimal agent
   - Generate specific prompts for each agent
   - Define execution order and dependencies
3. Present the plan for user approval before execution
4. If approved, execute the plan step by step

## Usage
```
/meta-plan [complex task description]
```

Example: `/meta-plan Add a new user management module with CRUD API, database migrations, and React UI`
