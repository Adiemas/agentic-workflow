---
name: scaffold-dotnet-feature
description: Scaffold a complete vertical slice for a .NET feature including entity, repository, service, controller, DTOs, mapping extensions, FluentValidation validator, EF Core configuration, and integration tests.
---

# Scaffold .NET Feature

Generate all files for a complete vertical feature slice in an ASP.NET Core application. This produces a working, testable feature from a single entity name.

## Instructions

### 1. Gather Parameters

Ask the user for the following if not provided in the command arguments:

| Parameter | Required | Default | Example |
|-----------|----------|---------|---------|
| **Entity name** (PascalCase singular) | Yes | -- | `Product`, `WorkOrder`, `Employee` |
| **Namespace** | No | Detect from `.csproj` | `Streck.Inventory` |
| **Project path** | No | Current directory | `src/Streck.Inventory.Api` |
| **Properties** | No | `Name (string)` only | `Name:string, Price:decimal, CategoryId:int` |
| **ID type** | No | `int` | `int`, `Guid`, `long` |

If properties are not specified, generate only an `Id` and `Name` property and tell the user to extend the entity.

### 2. Read Rules and Templates

Before generating ANY code, read:
- `rules/dotnet/coding-standards.md`
- `rules/dotnet/entity-framework.md`
- `rules/dotnet/aspnet-core.md`
- `rules/dotnet/program-cs-patterns.md`
- `rules/dotnet/testing.md`

Use as base patterns:
- `templates/dotnet/entity.cs.template`
- `templates/dotnet/repository.cs.template`
- `templates/dotnet/service.cs.template`
- `templates/dotnet/controller.cs.template`
- `templates/dotnet/test.cs.template`
- `templates/dotnet/dbcontext.cs.template`
- `templates/dotnet/integration-test.cs.template`

### 3. Detect Project Structure

Determine the project layout:
- If `Features/` directory exists, use feature-folder structure
- If `Controllers/`, `Services/`, `Repositories/` exist, use layer-based structure
- If neither exists, default to feature-folder structure and create it

**Feature-folder structure (preferred):**
```
Features/
  {Name}/
    {Name}Entity.cs
    {Name}EntityConfiguration.cs
    {Name}Repository.cs
    {Name}Service.cs
    {Name}Controller.cs       (or {Name}Endpoints.cs for Minimal API)
    {Name}Dtos.cs
    {Name}MappingExtensions.cs
    {Name}Validator.cs
```

**Layer-based structure (legacy):**
```
Entities/{Name}Entity.cs
Data/Configurations/{Name}EntityConfiguration.cs
Repositories/{Name}Repository.cs
Services/{Name}Service.cs
Controllers/{Name}Controller.cs
Dtos/{Name}Dtos.cs
Extensions/{Name}MappingExtensions.cs
Validators/{Name}Validator.cs
```

### 4. Generate Files (In This Order)

#### 4a. Entity (from entity.cs.template)
- Include all user-specified properties
- Implement `IAuditable` and `ISoftDeletable` interfaces
- Use `required` keyword for mandatory properties
- Add XML doc comment

#### 4b. DTOs (new file)
Generate records for request/response objects:
```csharp
namespace {Namespace}.Features.{Name};

public record {Name}Response(int Id, string Name, DateTime CreatedAt);
public record Create{Name}Request(string Name);
public record Update{Name}Request(string Name);
```

#### 4c. Mapping Extensions (new file)
Generate explicit mapping extension methods (NOT AutoMapper):
```csharp
namespace {Namespace}.Features.{Name};

public static class {Name}MappingExtensions
{
    public static {Name}Response ToResponse(this {Name}Entity entity) =>
        new(entity.Id, entity.Name, entity.CreatedAt);

    public static {Name}Entity ToEntity(this Create{Name}Request request) =>
        new() { Name = request.Name };
}
```

#### 4d. FluentValidation Validator (new file)
```csharp
using FluentValidation;

namespace {Namespace}.Features.{Name};

public class Create{Name}RequestValidator : AbstractValidator<Create{Name}Request>
{
    public Create{Name}RequestValidator()
    {
        RuleFor(x => x.Name)
            .NotEmpty().WithMessage("Name is required")
            .MaximumLength(200).WithMessage("Name must not exceed 200 characters");
    }
}
```

#### 4e. EF Core Entity Configuration (new file)
Use Fluent API, never Data Annotations for configuration:
```csharp
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace {Namespace}.Features.{Name};

public class {Name}EntityConfiguration : IEntityTypeConfiguration<{Name}Entity>
{
    public void Configure(EntityTypeBuilder<{Name}Entity> builder)
    {
        builder.ToTable("{Name}s");
        builder.HasKey(e => e.Id);
        builder.Property(e => e.Name).IsRequired().HasMaxLength(200);
        builder.Property(e => e.CreatedAt).HasDefaultValueSql("GETUTCDATE()");
        builder.HasIndex(e => e.Name).HasDatabaseName("IX_{Name}s_Name");
    }
}
```

#### 4f. Repository (from repository.cs.template)

#### 4g. Service (from service.cs.template)

#### 4h. Controller (from controller.cs.template)
Or generate Minimal API endpoints if the project uses that pattern.

#### 4i. Unit Test (from test.cs.template)

#### 4j. Integration Test (from integration-test.cs.template)

### 5. Register in DI Container

Check for an existing DI extension method file (e.g., `ApplicationServiceExtensions.cs`).
- If found, append the new registrations.
- If not found, create it.

Required registrations:
```csharp
services.AddScoped<I{Name}Repository, {Name}Repository>();
services.AddScoped<I{Name}Service, {Name}Service>();
services.AddValidatorsFromAssemblyContaining<Create{Name}RequestValidator>();
```

### 6. Register DbSet in AppDbContext

Find the existing `AppDbContext.cs` and add the new DbSet property:
```csharp
public DbSet<{Name}Entity> {Name}s => Set<{Name}Entity>();
```

If no AppDbContext exists, generate one from `templates/dotnet/dbcontext.cs.template`.

### 7. Generate EF Core Migration

Run:
```bash
dotnet ef migrations add Add{Name}Entity --project {ProjectPath}
```

If the command fails (e.g., EF tools not installed), inform the user and provide the command to run manually.

### 8. Output Summary

Print a summary table:

```
Feature: {Name}
Files created:
  [new] Features/{Name}/{Name}Entity.cs
  [new] Features/{Name}/{Name}EntityConfiguration.cs
  [new] Features/{Name}/{Name}Repository.cs
  [new] Features/{Name}/{Name}Service.cs
  [new] Features/{Name}/{Name}Controller.cs
  [new] Features/{Name}/{Name}Dtos.cs
  [new] Features/{Name}/{Name}MappingExtensions.cs
  [new] Features/{Name}/{Name}Validator.cs
  [new] Tests/Integration/{Name}ApiTests.cs
  [new] Tests/Unit/{Name}ServiceTests.cs
  [mod] Data/AppDbContext.cs              (added DbSet)
  [mod] Extensions/ServiceExtensions.cs   (added DI registration)
  [new] Migrations/yyyyMMdd_Add{Name}.cs  (EF migration)

Next steps:
  1. Review generated entity properties and add relationships
  2. Review and extend the validator rules
  3. Run: dotnet build
  4. Run: dotnet test
  5. Run: dotnet ef database update
```

## Usage

```
/scaffold-dotnet-feature Product
/scaffold-dotnet-feature WorkOrder "Name:string, Priority:int, AssignedTo:string, DueDate:DateTime?"
/scaffold-dotnet-feature Employee --id-type Guid --namespace Streck.HR
```

## Conventions

- All generated code follows `rules/dotnet/coding-standards.md`
- Entities implement `IAuditable` and `ISoftDeletable` from the DbContext template
- DTOs are records (immutable by default)
- Mapping is done via explicit extension methods (no AutoMapper)
- Validation uses FluentValidation
- Repository uses `AsNoTracking()` for read operations
- All async methods accept `CancellationToken`
- All public APIs have XML documentation comments
