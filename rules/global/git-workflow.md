# Git Workflow Rules

## Branch Naming
- `feature/{ticket-id}-{short-description}` - new features
- `bugfix/{ticket-id}-{short-description}` - bug fixes
- `hotfix/{short-description}` - urgent production fixes
- `chore/{description}` - maintenance tasks

## Commit Messages
Follow Conventional Commits:
- `feat:` new feature
- `fix:` bug fix
- `refactor:` code restructuring
- `test:` adding/updating tests
- `docs:` documentation changes
- `chore:` maintenance/tooling
- `perf:` performance improvement

Format: `type(scope): short description`
Example: `feat(auth): add JWT token refresh endpoint`

## Branch Rules
1. Never commit directly to `main`
2. Feature branches from `develop`
3. Rebase before PR (keep history clean)
4. Delete branches after merge
5. Maximum 1 week for feature branches

## PR Requirements
- Descriptive title and body
- Link to ticket/issue
- All tests passing
- Code review approval
- No merge conflicts
