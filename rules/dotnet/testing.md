# .NET Testing Patterns (xUnit)

## Test Naming
- Format: `MethodName_Scenario_ExpectedResult`
- Example: `GetUser_WithInvalidId_ReturnsNotFound`

## Test Structure (AAA Pattern)
```csharp
[Fact]
public async Task GetUser_WithValidId_ReturnsUser()
{
    // Arrange
    var userId = Guid.NewGuid();
    var expectedUser = new User { Id = userId, Name = "Test" };
    _mockRepo.Setup(r => r.GetByIdAsync(userId)).ReturnsAsync(expectedUser);

    // Act
    var result = await _service.GetUserAsync(userId);

    // Assert
    Assert.NotNull(result);
    Assert.Equal("Test", result.Name);
}
```

## Integration Testing
- Use `WebApplicationFactory<Program>` for API tests
- Use Testcontainers for SQL Server integration tests
- Seed test data in test setup, clean in teardown
- Use separate test database

## What to Test
- Service layer business logic (primary target)
- API endpoint integration (happy path + errors)
- Data access with real database (integration)
- Skip: trivial property accessors, framework code

## What Not to Test
- Don't test private methods directly
- Don't test EF Core itself
- Don't mock what you don't own (wrap external services)
