---
name: prd-to-dev
description: Take a PRD document and professionally break it into an agentic development workflow with work items, branches, and implementation tasks
---

# PRD to Development Pipeline

Transform a Product Requirements Document into a structured agentic development workflow.

## Instructions

### Phase 1: PRD Analysis
1. Read the PRD document (from file path, Obsidian, or NotebookLM)
2. Delegate to the `requirements-analyst` agent to:
   - Validate completeness against the requirements checklist
   - Identify any gaps or ambiguities
   - Ask clarifying questions if needed
3. If using NotebookLM, query the notebook for requirement clarifications

### Phase 2: Work Item Decomposition
1. Delegate to the `architect` agent to:
   - Design the technical architecture
   - Break PRD into implementation tasks
   - Define task dependencies and ordering
2. Create ADO work items for each task:
   ```bash
   az boards work-item create --title "{task}" --type "Task" --assigned-to "{dev}" --description "{details}"
   ```
3. Organize into sprints/iterations

### Phase 3: Generate Technical Specs
1. Use `/spec-writer tech-spec {feature}` for each major component
2. Use `/spec-writer prp {feature}` to create agent-consumable requirements
3. Save specs to `docs/requirements/` and optionally to Obsidian vault

### Phase 4: Agentic Implementation
For each work item, in dependency order:
1. `/ado-workflow {work-item-id}` - creates branch
2. `/scaffold-dotnet-feature {entity}` or `/scaffold-react-feature {entity}` - generate code
3. Implement business logic using the appropriate developer agent
4. `/validate-code` - run QA pipeline
5. Create PR via ADO workflow

### Phase 5: Integration & Review
1. `/qa-check` - comprehensive quality assessment
2. Trigger CI pipeline via ADO
3. Human reviews and approves PRs

## Usage
```
/prd-to-dev [path-to-prd-document]
```

Examples:
- `/prd-to-dev docs/requirements/inventory-management-prd.md`
- `/prd-to-dev "Search the Obsidian vault for the Inventory Management PRD"`
