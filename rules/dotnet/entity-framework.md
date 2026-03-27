# Entity Framework Core Patterns

## Configuration
- Use Fluent API over Data Annotations
- One EntityTypeConfiguration per entity
- Configure relationships explicitly
- Always specify string max lengths
- Use `ValueConverter` for custom types

## Querying
- Use `AsNoTracking()` for read-only queries
- Use projections (`Select()`) to fetch only needed data
- Avoid N+1: use `Include()` or explicit joins
- Use `AsSplitQuery()` for large includes
- Never use `ToList()` before `Where()`

## Migrations
- Name migrations descriptively: `AddUserEmailIndex`
- Include both Up and Down methods
- Test rollbacks in development
- Never modify a published migration
- Use `migrationBuilder.Sql()` for data migrations

## Anti-Patterns to Avoid
- No `DbContext` in constructors of long-lived services
- No lazy loading (use explicit loading or eager loading)
- No raw SQL without parameterization
- No `SaveChanges()` in loops
- No business logic in entity classes
