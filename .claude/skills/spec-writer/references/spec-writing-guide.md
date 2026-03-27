# Spec Writing Guide

## Principles
- **Clarity over completeness** - A clear, partial spec is better than a vague, full one
- **Audience-aware** - Write for the intended reader (stakeholder vs developer vs AI agent)
- **Verifiable** - Every requirement should be testable/measurable
- **Traceable** - Link requirements back to business goals

## PRD vs Tech Spec vs PRP

### PRD (Product Requirements Document)
- Written for: product owners, stakeholders, business leadership
- Focus: WHAT to build and WHY
- Language: business-friendly, minimal jargon
- Avoids: implementation details, code snippets
- Includes: user stories, success metrics, business constraints

### Tech Spec (Technical Specification)
- Written for: developers implementing the feature
- Focus: HOW to build it
- Language: technical, precise
- Includes: data models, API contracts, component design, error codes
- Avoids: business justification (assumed from PRD)

### PRP (Product Requirements Prompt)
- Written for: AI agents (meta-prompter, implementation agents)
- Focus: structured, machine-readable requirements
- Language: imperative, unambiguous
- Includes: explicit file paths, acceptance criteria as assertions
- Avoids: narrative prose, ambiguous language

## Common Mistakes
- Mixing "what" and "how" in the same document
- Requirements that can't be tested ("the system should be fast")
- Missing error cases and edge conditions
- No definition of done / acceptance criteria
- Assuming shared context the reader doesn't have

## Quality Gates
Before finalizing any spec:
- [ ] Every user story has acceptance criteria
- [ ] All acronyms and domain terms are defined
- [ ] Error scenarios are covered
- [ ] Dependencies and integrations are explicit
- [ ] A developer could implement this without asking follow-up questions
