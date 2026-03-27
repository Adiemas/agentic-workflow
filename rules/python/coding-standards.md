# Python Coding Standards

## Style
- Follow PEP 8 (enforced by ruff)
- Line length: 100 characters
- Use ruff for formatting and linting
- Use type hints everywhere (PEP 484/585)

## Naming
- snake_case: functions, variables, modules
- PascalCase: classes
- UPPER_SNAKE_CASE: constants
- _prefix: private/internal

## Type Hints
```python
def get_user(user_id: int) -> User | None:
    """Get user by ID."""
    ...

async def list_users(
    skip: int = 0,
    limit: int = 100,
    filters: dict[str, str] | None = None,
) -> list[User]:
    ...
```

## Imports
- Standard library first, then third-party, then local
- Use absolute imports
- One import per line for `from` imports
- Use `__all__` in `__init__.py`

## Error Handling
- Use specific exceptions
- Create custom exception hierarchy for your domain
- Use `raise ... from ...` for exception chaining
- Log errors with structured context

## Async
- Use `async def` for all I/O-bound functions
- Use `asyncio.gather()` for concurrent operations
- Use `async with` for resource management
- Never use `time.sleep()` in async code (use `asyncio.sleep()`)
