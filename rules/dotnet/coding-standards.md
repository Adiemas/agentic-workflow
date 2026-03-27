# C# Coding Standards

## Naming Conventions
- PascalCase: classes, methods, properties, events, namespaces
- camelCase: local variables, parameters, private fields (with _prefix for fields)
- UPPER_SNAKE_CASE: constants only
- I prefix: interfaces (IUserService)
- Async suffix: async methods (GetUserAsync)

## File Organization
- One class per file (exceptions: small related classes)
- File name matches class name
- Organize by feature, not by layer:
  ```
  Features/
    Users/
      UserController.cs
      UserService.cs
      UserRepository.cs
      User.cs
      UserDto.cs
      UserTests.cs
  ```

## Modern C# Patterns
- Use `record` for DTOs and value objects
- Use primary constructors for DI
- Use `required` properties for mandatory fields
- Use pattern matching (`is`, `switch` expressions)
- Use `using` declarations (not `using` blocks)
- Use `string.IsNullOrWhiteSpace()` not `== ""`
- Use collection expressions `[1, 2, 3]`
- Use `nameof()` for parameter names in exceptions

## Error Handling
- Use specific exception types (not generic Exception)
- Use Result<T> pattern for expected failures
- Log errors with structured data
- Use `throw;` not `throw ex;` to preserve stack trace

## Dependency Injection
- Register services in `Program.cs` or extension methods
- Use `IServiceCollection` extensions for feature registration
- Prefer constructor injection
- Use `IOptions<T>` for configuration
