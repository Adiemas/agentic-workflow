---
name: gather-requirements
description: Recursively gather and structure requirements through guided questioning before planning or implementation
---

# Gather Requirements

Systematically gather, clarify, and document requirements for a feature, codebase update, or new internal application.

## Instructions

1. Delegate to the `requirements-analyst` agent
2. The analyst will:
   - Parse the user's initial request
   - Identify gaps and unstated assumptions
   - Ask clarifying questions in structured rounds (max 3 rounds)
   - Produce a structured requirements document
3. Ask the user which output format they want:
   - **PRD** - Product Requirements Document (for stakeholders)
   - **Tech Spec** - Technical Specification (for developers)
   - **PRP** - Product Requirements Prompt (for AI agents)
   - **ADR** - Architecture Decision Record (for specific decisions)
4. Save the output to `docs/requirements/` with a descriptive filename

## Reference Materials
See `references/questioning-framework.md` for the recursive questioning methodology.
See `references/requirements-checklist.md` for completeness verification.

## Usage
```
/gather-requirements [brief description of feature or app]
```

Examples:
- `/gather-requirements new user management module for the inventory app`
- `/gather-requirements add export-to-PDF feature to the reporting dashboard`
- `/gather-requirements new internal ticketing system for the QA team`
