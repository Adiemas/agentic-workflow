# Python Testing Patterns (pytest)

## Test Naming
- Files: `test_{module}.py`
- Functions: `test_{scenario}_{expected}` or `test_{function}_{condition}_{result}`

## Fixtures
```python
@pytest.fixture
async def db_session():
    async with async_session() as session:
        yield session
        await session.rollback()

@pytest.fixture
def user_factory(db_session):
    async def create(name="Test User", email="test@example.com"):
        user = User(name=name, email=email)
        db_session.add(user)
        await db_session.flush()
        return user
    return create
```

## Test Categories
- Unit: test individual functions, no I/O
- Integration: test with real database (Testcontainers)
- API: test HTTP endpoints with TestClient/AsyncClient

## Assertions
- Use plain assert (pytest rewrites for good diffs)
- One logical assertion per test
- Use pytest.raises for exceptions
- Use pytest.approx for floating point

## Markers
- `@pytest.mark.asyncio` for async tests
- `@pytest.mark.integration` for integration tests
- `@pytest.mark.slow` for long-running tests
