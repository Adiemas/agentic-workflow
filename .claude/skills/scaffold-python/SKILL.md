---
name: scaffold-python
description: Scaffold a complete Python/FastAPI feature module with model, schema, service, router, and tests
---

# Scaffold Python Feature

Generate a complete vertical-slice feature for a Python/FastAPI application.

## Instructions

1. Ask for: entity name, project path, fields/properties
2. Read rules from `rules/python/` before generating code
3. Use templates from `templates/python/` for each file
4. Generate these files in order:
   - `app/models/{name}.py` - SQLAlchemy model (from `model.py.template`)
   - `app/schemas/{name}.py` - Pydantic schemas (from `schema.py.template`)
   - `app/services/{name}.py` - Service layer (from `service.py.template`)
   - `app/api/v1/endpoints/{name}.py` - FastAPI router (from `router.py.template`)
   - `tests/test_{name}.py` - pytest tests (from `test.py.template`)
5. Register the router in `app/api/v1/__init__.py`
6. Create Alembic migration: `alembic revision --autogenerate -m "add {name}"`
7. Run tests: `python -m pytest tests/test_{name}.py -v`

## Usage
```
/scaffold-python {entity-name}
```

Example: `/scaffold-python employee`
