# Recursive Questioning Framework

## Round 1: Scope and Context
Focus on the big picture:
- What problem does this solve?
- Who are the users?
- What does success look like?
- What are the hard constraints (deadline, budget, tech stack)?
- What existing systems are affected?

## Round 2: Functional Deep-Dive
Based on Round 1 answers, drill into:
- Detailed user stories with acceptance criteria
- Data model: entities, relationships, constraints
- API contracts: endpoints, request/response shapes
- UI/UX: key screens, interaction flows
- Error handling: what can go wrong, how to recover

## Round 3: Edge Cases and Non-Functional
Based on Round 2 answers:
- Edge cases for each user story
- Performance requirements (latency, throughput)
- Security considerations (auth, data sensitivity)
- Migration plan (if replacing existing system)
- Rollback strategy

## When to Stop
Stop questioning when:
- All user stories have acceptance criteria
- Data model is clear
- Integration points are identified
- No more "it depends" answers from the user
- User confirms requirements are complete
