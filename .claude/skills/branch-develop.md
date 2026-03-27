---
name: branch-develop
description: Create a feature branch and set up development environment
---

# Branch Development Skill

Create a properly named feature branch and set up the development environment.

## Instructions
1. Ask for the feature/ticket name if not provided
2. Create branch: `feature/{name}` from `develop` (or `main` if no `develop`)
3. Detect tech stack and start appropriate Docker environment
4. Inject relevant coding rules
5. Report branch name and environment status

## Usage
```
/branch-develop [feature-name]
```

Example: `/branch-develop user-authentication`
