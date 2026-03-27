# SQLAlchemy 2.0 Patterns

## Model Definition
```python
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column, relationship
from sqlalchemy import ForeignKey, String, DateTime
from datetime import datetime

class Base(DeclarativeBase):
    pass

class User(Base):
    __tablename__ = "users"

    id: Mapped[int] = mapped_column(primary_key=True)
    email: Mapped[str] = mapped_column(String(255), unique=True, index=True)
    name: Mapped[str] = mapped_column(String(100))
    created_at: Mapped[datetime] = mapped_column(DateTime, default=datetime.utcnow)

    posts: Mapped[list["Post"]] = relationship(back_populates="author")
```

## Querying (2.0 Style)
- Use `select()` not `session.query()`
- Use `session.execute()` not `session.query()`
- Use `session.scalars()` for single-column results

## Session Management
- Use async sessions with FastAPI `Depends`
- One session per request
- Use `session.flush()` before reading auto-generated values
- Always use context managers for sessions

## Migrations (Alembic)
- Auto-generate migrations: `alembic revision --autogenerate -m "description"`
- Always review auto-generated migrations
- Test rollbacks: `alembic downgrade -1`
- Include data migrations when needed
