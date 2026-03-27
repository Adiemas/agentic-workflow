---
name: research
description: Deep research on any technical topic using the researcher agent
---

# Research Skill

Perform deep research on the topic specified by the user.

## Instructions
1. Delegate to the `researcher` agent with the user's query
2. The researcher should search locally first, then the web
3. Return structured findings with sources
4. Save key findings to agent memory for future reference

## Usage
```
/research [topic or question]
```

Example: `/research FastAPI dependency injection best practices for internal tools`
