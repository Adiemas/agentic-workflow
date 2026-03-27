# Program.cs and Application Bootstrap Patterns

## Middleware Pipeline Ordering (CRITICAL)

AI agents frequently get middleware ordering wrong. This ordering is non-negotiable:

```csharp
var app = builder.Build();

// 1. Exception handling (outermost - catches everything)
app.UseExceptionHandler("/error");

// 2. HSTS (HTTPS Strict Transport Security, production only)
if (!app.Environment.IsDevelopment())
    app.UseHsts();

// 3. HTTPS redirection
app.UseHttpsRedirection();

// 4. Static files (before routing, serves files without routing overhead)
app.UseStaticFiles();

// 5. Request logging / Serilog request logging
app.UseSerilogRequestLogging();

// 6. Routing (must come before auth)
app.UseRouting();

// 7. CORS (must be between routing and auth)
app.UseCors();

// 8. Authentication (who are you?)
app.UseAuthentication();

// 9. Authorization (what can you do?)
app.UseAuthorization();

// 10. Custom middleware (after auth, before endpoints)
app.UseMiddleware<RequestContextMiddleware>();

// 11. Rate limiting
app.UseRateLimiter();

// 12. Response caching / compression
app.UseResponseCaching();
app.UseResponseCompression();

// 13. Health checks (after auth if protected, before endpoints)
app.MapHealthChecks("/health");
app.MapHealthChecks("/health/ready", new HealthCheckOptions
{
    Predicate = check => check.Tags.Contains("ready")
});

// 14. Endpoints (always last)
app.MapControllers();
```

**Common agent mistakes:**
- Putting `UseAuthentication` after `UseAuthorization`
- Putting `UseCors` after `UseAuthorization`
- Putting `UseRouting` after endpoint middleware
- Forgetting `UseExceptionHandler` entirely
- Adding `UseHttpsRedirection` in development Docker containers

## Dependency Registration Patterns

### Use Extension Methods to Organize Registration

Never dump all registrations directly in Program.cs. Group by feature:

```csharp
// Program.cs
builder.Services.AddApplicationServices();
builder.Services.AddInfrastructureServices(builder.Configuration);
builder.Services.AddApiServices();

// Extensions/ApplicationServiceExtensions.cs
public static class ApplicationServiceExtensions
{
    public static IServiceCollection AddApplicationServices(this IServiceCollection services)
    {
        services.AddScoped<IUserService, UserService>();
        services.AddScoped<IOrderService, OrderService>();
        return services;
    }
}

// Extensions/InfrastructureServiceExtensions.cs
public static class InfrastructureServiceExtensions
{
    public static IServiceCollection AddInfrastructureServices(
        this IServiceCollection services,
        IConfiguration configuration)
    {
        services.AddDbContext<AppDbContext>(options =>
            options.UseSqlServer(configuration.GetConnectionString("Default")));

        services.AddScoped<IUserRepository, UserRepository>();
        services.AddScoped<IOrderRepository, OrderRepository>();

        return services;
    }
}
```

### Service Lifetime Rules

| Lifetime | Use When | Examples |
|-----------|----------|----------|
| `Scoped` | Default for most services | Services, repositories, DbContext, Unit of Work |
| `Transient` | Lightweight, stateless utilities | Validators, mapping helpers, factory instances |
| `Singleton` | Expensive to create, thread-safe, no scoped deps | HttpClient factories, caching, configuration |

**Critical rule:** Never inject Scoped into Singleton. This causes captive dependency bugs. The DI container will throw at startup if `ValidateScopes` is enabled (enable it).

```csharp
builder.Host.UseDefaultServiceProvider(options =>
{
    options.ValidateScopes = true;
    options.ValidateOnBuild = true;
});
```

## Configuration Binding Patterns (IOptions<T>)

### Options Class Pattern

```csharp
// Options class
public class SmtpOptions
{
    public const string SectionName = "Smtp";

    public required string Host { get; init; }
    public required int Port { get; init; }
    public required string Username { get; init; }
    public required string Password { get; init; }
    public bool UseSsl { get; init; } = true;
}

// Registration with validation
builder.Services
    .AddOptions<SmtpOptions>()
    .BindConfiguration(SmtpOptions.SectionName)
    .ValidateDataAnnotations()
    .ValidateOnStart();  // Fail fast at startup, not on first use

// Usage in a service
public class EmailService(IOptions<SmtpOptions> options)
{
    private readonly SmtpOptions _smtp = options.Value;
}
```

### When to Use Which IOptions Variant

| Interface | Lifetime | Reloads | Use When |
|-----------|----------|---------|----------|
| `IOptions<T>` | Singleton | No | Config read once at startup |
| `IOptionsSnapshot<T>` | Scoped | Per request | Config may change, need per-request consistency |
| `IOptionsMonitor<T>` | Singleton | Real-time | Long-running services that need live config updates |

## Minimal API vs Controllers Decision Matrix

| Factor | Minimal API | Controllers |
|--------|-------------|-------------|
| Internal tool with < 10 endpoints | Preferred | Overkill |
| Microservice with single responsibility | Preferred | Overkill |
| App with > 20 endpoints | Possible but group carefully | Preferred |
| Need OpenAPI/Swagger generation | Supported (.NET 9+) | Well-supported |
| Need model binding from [FromBody]/[FromQuery] | Supported | Supported |
| Need filters/action filters | Endpoint filters only | Full filter pipeline |
| Team familiarity | Newer pattern | Widely known |
| Internal CRUD tool for Streck | **Start with Minimal API** | Upgrade if complexity grows |

### Minimal API Pattern for Internal Tools

```csharp
// Program.cs
var builder = WebApplication.CreateBuilder(args);
builder.Services.AddApplicationServices();
builder.Services.AddInfrastructureServices(builder.Configuration);

var app = builder.Build();
app.UseExceptionHandler("/error");

// Group endpoints by feature
app.MapGroup("/api/v1/users")
   .MapUserEndpoints()
   .RequireAuthorization();

app.MapGroup("/api/v1/orders")
   .MapOrderEndpoints()
   .RequireAuthorization();

app.Run();

// Features/Users/UserEndpoints.cs
public static class UserEndpoints
{
    public static RouteGroupBuilder MapUserEndpoints(this RouteGroupBuilder group)
    {
        group.MapGet("/", GetAllUsers);
        group.MapGet("/{id:int}", GetUserById);
        group.MapPost("/", CreateUser);
        group.MapPut("/{id:int}", UpdateUser);
        group.MapDelete("/{id:int}", DeleteUser);
        return group;
    }

    private static async Task<Ok<IEnumerable<UserResponse>>> GetAllUsers(
        IUserService service,
        [AsParameters] PaginationParams pagination,
        CancellationToken ct)
    {
        var users = await service.GetAllAsync(pagination.Skip, pagination.Take, ct);
        return TypedResults.Ok(users);
    }

    // ... other handlers
}
```

## Structured Logging with Serilog

### Setup Pattern

```csharp
// Program.cs
Log.Logger = new LoggerConfiguration()
    .ReadFrom.Configuration(builder.Configuration)
    .Enrich.FromLogContext()
    .Enrich.WithMachineName()
    .Enrich.WithEnvironmentName()
    .WriteTo.Console(outputTemplate:
        "[{Timestamp:HH:mm:ss} {Level:u3}] {SourceContext}: {Message:lj}{NewLine}{Exception}")
    .WriteTo.MSSqlServer(
        connectionString: builder.Configuration.GetConnectionString("Default"),
        sinkOptions: new MSSqlServerSinkOptions { TableName = "Logs", AutoCreateSqlTable = true })
    .CreateLogger();

builder.Host.UseSerilog();
```

### Structured Logging Rules

```csharp
// GOOD: Structured properties (searchable)
logger.LogInformation("User {UserId} created order {OrderId} for {Amount:C}", userId, orderId, amount);

// BAD: String interpolation (not searchable)
logger.LogInformation($"User {userId} created order {orderId} for {amount:C}");

// GOOD: Use LogWarning/LogError with exception parameter
logger.LogError(ex, "Failed to process order {OrderId}", orderId);

// BAD: Exception in message template
logger.LogError($"Failed to process order: {ex.Message}");
```

## Health Check Patterns

```csharp
// Registration
builder.Services.AddHealthChecks()
    .AddSqlServer(
        builder.Configuration.GetConnectionString("Default")!,
        name: "sqlserver",
        tags: ["ready"])
    .AddCheck<DiskSpaceHealthCheck>("disk-space")
    .AddCheck("self", () => HealthCheckResult.Healthy(), tags: ["live"]);

// Mapping
app.MapHealthChecks("/health/live", new HealthCheckOptions
{
    Predicate = check => check.Tags.Contains("live")
});

app.MapHealthChecks("/health/ready", new HealthCheckOptions
{
    Predicate = check => check.Tags.Contains("ready"),
    ResponseWriter = UIResponseWriter.WriteHealthCheckUIResponse
});
```

## Connection String Patterns

### appsettings.json (Development)
```json
{
  "ConnectionStrings": {
    "Default": "Server=localhost;Database=AppDb;Trusted_Connection=true;TrustServerCertificate=true;MultipleActiveResultSets=true"
  }
}
```

### appsettings.Production.json
```json
{
  "ConnectionStrings": {
    "Default": "Server=sql-prod.streck.internal;Database=AppDb;User Id=app_user;Password=FROM_ENVIRONMENT;Encrypt=true;TrustServerCertificate=false;Connection Timeout=30"
  }
}
```

**Rules:**
- Never hardcode passwords in appsettings files
- Use environment variables or Azure Key Vault for secrets in production
- Always set `TrustServerCertificate=false` in production
- Set `Connection Timeout=30` (default 15 is too short for cold starts)
- Use `MultipleActiveResultSets=true` when using lazy loading or multiple open readers
- Use Windows Authentication (`Trusted_Connection=true`) for local development when possible

## Standard NuGet Packages for Internal Tools

| Purpose | Package | Notes |
|---------|---------|-------|
| ORM | `Microsoft.EntityFrameworkCore.SqlServer` | Always use latest 9.x |
| Migrations | `Microsoft.EntityFrameworkCore.Tools` | Dev dependency |
| Validation | `FluentValidation.DependencyInjectionExtensions` | Auto-registers validators |
| Logging | `Serilog.AspNetCore` | Includes all core Serilog packages |
| Logging to SQL | `Serilog.Sinks.MSSqlServer` | For persistent log storage |
| Health Checks | `AspNetCore.HealthChecks.SqlServer` | SQL Server health checks |
| Health Check UI | `AspNetCore.HealthChecks.UI.Client` | JSON response writer |
| Swagger | `Swashbuckle.AspNetCore` | OpenAPI documentation |
| Testing | `Microsoft.AspNetCore.Mvc.Testing` | WebApplicationFactory |
| Testing | `Testcontainers.MsSql` | Real SQL Server in tests |
| HTTP Client | `Microsoft.Extensions.Http.Polly` | Retry/circuit breaker |
| Mapping | Manual extension methods | Do NOT use AutoMapper for new projects |

**Agent rule:** Do not introduce AutoMapper. Use manual mapping extension methods. They are explicit, debuggable, and have zero runtime cost.
