# FastAPI Patterns

## Router Organization
```python
# app/routers/users.py
from fastapi import APIRouter, Depends, HTTPException, status

router = APIRouter(prefix="/api/v1/users", tags=["users"])

@router.get("/{user_id}", response_model=UserResponse)
async def get_user(
    user_id: int,
    service: UserService = Depends(get_user_service),
) -> UserResponse:
    user = await service.get(user_id)
    if not user:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND)
    return UserResponse.model_validate(user)
```

## Dependency Injection
- Use `Depends()` for all services
- Create provider functions in `app/dependencies.py`
- Use `yield` dependencies for cleanup (DB sessions)

## Pydantic Models
- Use Pydantic v2 with `model_config`
- Separate request and response models
- Use `Field()` for validation and documentation
- Use `model_validate()` not deprecated `from_orm()`

## Error Handling
- Use HTTPException for HTTP errors
- Use custom exception handlers for domain errors
- Return consistent error response format

## Testing
- Use `TestClient` for sync tests, `AsyncClient` for async
- Override dependencies in tests
