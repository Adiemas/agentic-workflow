---
name: spec-writer
description: Generate technical specifications, PRDs, PRPs, or ADRs from gathered requirements
---

# Spec Writer

Generate structured planning documents from requirements.

## Instructions
1. Check if requirements have been gathered (look for docs in `docs/requirements/`)
2. If no requirements exist, suggest running `/gather-requirements` first
3. Ask which document type to generate: PRD, Tech Spec, PRP, or ADR
4. Use templates from `.claude/skills/gather-requirements/templates/`
5. Fill in the template based on gathered requirements and codebase analysis
6. Save output to `docs/` with descriptive filename

## Document Types
| Type | Audience | Purpose |
|------|----------|---------|
| **PRD** | Stakeholders | What to build and why |
| **Tech Spec** | Developers | How to build it |
| **PRP** | AI Agents | Structured requirements for meta-prompter |
| **ADR** | Team | Document a specific architecture decision |

## Usage
```
/spec-writer [document-type] [feature-name]
```

Examples:
- `/spec-writer prd user-management`
- `/spec-writer tech-spec authentication-module`
- `/spec-writer prp reporting-dashboard`
- `/spec-writer adr choosing-postgresql-over-sqlserver`
