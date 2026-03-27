# Test Command

Run the test suite for the detected tech stack.

## Instructions
1. Detect tech stack from project files
2. Run appropriate test runner:
   - C#: `dotnet test --verbosity normal`
   - Python: `python -m pytest -v --tb=short`
   - React: `npx vitest run`
3. Report results summary with any failures
