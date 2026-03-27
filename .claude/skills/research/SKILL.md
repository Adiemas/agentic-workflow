---
name: research
description: Deep research on any technical topic with structured output and source evaluation
---

# Research Skill

Perform deep, structured research on any technical topic.

## Instructions
1. Delegate to the `researcher` agent with the user's query
2. The researcher should follow the methodology in `references/research-methodology.md`
3. Evaluate sources using criteria from `references/source-evaluation.md`
4. Return findings using the appropriate template from `templates/`
5. Save key findings to agent memory for future reference

## Output Templates
- **Research Brief** (`templates/research-brief.md.template`) - Standard research findings
- **Comparison Matrix** (`templates/comparison-matrix.md.template`) - For comparing technologies/approaches

## Usage
```
/research [topic or question]
```

Examples:
- `/research FastAPI dependency injection best practices`
- `/research Compare SQLAlchemy vs SQLModel for FastAPI projects`
- `/research Blender Python API for procedural mesh generation`
