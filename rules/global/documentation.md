# Documentation Standards

## Code Documentation
- Public APIs: include docstrings/XML comments with examples
- Complex logic: inline comments explaining WHY, not WHAT
- No commented-out code (use version control instead)

## File Documentation
- Each module/package: brief README or docstring explaining purpose
- Configuration files: comment non-obvious settings

## API Documentation
- All endpoints: method, path, parameters, request/response schemas
- Include example requests and responses
- Document error codes and their meanings
- Version your APIs

## Architecture Documentation
- Keep `docs/architecture.md` updated with system diagrams
- Document significant architecture decisions (ADRs)
- Include data flow diagrams for complex features
