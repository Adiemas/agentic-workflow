# ASP.NET Core Patterns

## Controller Design
- Use `[ApiController]` attribute
- Return `ActionResult<T>` for typed responses
- Use `[ProducesResponseType]` attributes
- Keep controllers thin - delegate to services
- Use `[FromBody]`, `[FromQuery]`, `[FromRoute]` explicitly

## Middleware Pipeline
- Order matters: Auth before Authorization before Endpoints
- Use custom middleware for cross-cutting concerns
- Use `IMiddleware` interface for scoped middleware

## Configuration
- Use `appsettings.json` + `appsettings.{Environment}.json`
- Map config sections to strongly-typed options classes
- Validate options at startup with `ValidateOnStart()`
- Use `IOptionsMonitor<T>` for hot-reload scenarios

## Validation
- Use FluentValidation for complex validation
- Use Data Annotations for simple cases
- Always validate in the service layer (not just controller)

## API Versioning
- Use URL versioning: `/api/v1/users`
- Support at least current and previous version
- Document deprecation timeline
