# Lint Command

Run linters for the detected tech stack.

## Instructions
1. Detect tech stack from project files
2. Run appropriate linter:
   - C#: `dotnet format --verify-no-changes`
   - Python: `ruff check . && ruff format --check .`
   - TypeScript/React: `npx eslint . && npx prettier --check .`
3. Report any formatting or style issues
