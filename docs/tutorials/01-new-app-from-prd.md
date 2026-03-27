# Tutorial 01: Building a New C# App from a PRD

This tutorial walks you through building a complete internal application from a Product
Requirements Document using the agentic workflow system. We use a concrete example --
an **Employee Time Tracking App** -- so every step has real output to compare against.

Estimated time: 90 minutes for the full walkthrough on a real project. Reading through
this tutorial takes about 20 minutes.

---

## The Example App: Employee Time Tracking

Streck's QA and R&D teams need a simple internal tool to log hours spent on projects.
HR currently collects this via email, which is error-prone and hard to report on.

The stakeholder has written a two-page PRD. That PRD is included below exactly as you
would receive it -- unpolished, with some gaps. That is intentional: the workflow is
designed to catch those gaps before any code is written.

---

## The Starting PRD

```
PRODUCT REQUIREMENTS DOCUMENT
Time Tracking Internal Tool
Author: Sarah Chen, HR Business Partner
Date: 2026-03-01
Status: Draft

1. OVERVIEW
We need a simple web app where employees can log hours worked on specific projects
each day. Currently this is done via email which is slow and hard to roll up.

2. USERS
- Employees (all ~200 Streck staff) - log their own time
- Managers - view reports for their direct reports
- HR Admin - view all time entries, export data

3. CORE FEATURES
3.1 Time Entry
  - Employee selects a date, project, and enters hours (decimal, e.g. 7.5)
  - Employee adds an optional note
  - Can edit or delete own entries within 7 days
  - Cannot enter more than 24 hours in a day (across all projects)

3.2 Project Management
  - Admin can create/archive projects
  - Projects have a name, code (e.g. "RD-2024"), and optional budget hours

3.3 Reporting
  - Manager sees weekly summary for each direct report
  - HR can export all time entries to Excel for a date range
  - Simple bar chart showing hours per project this week

3.4 Notifications
  - Reminder email Friday at 3pm if employee has logged < 40 hours this week

4. NON-FUNCTIONAL
  - Integrate with existing Active Directory for authentication (SSO)
  - Must work in Chrome and Edge
  - Data retained for 7 years (compliance)

5. WHAT WE DON'T NEED
  - Mobile app
  - Invoicing or billing
  - Integration with payroll (for now)

6. OPEN QUESTIONS
  - What happens to time entries when an employee leaves?
  - Do contractors log time the same way?
  - Is overtime tracked separately?
```

---

## Step 1: Start Claude Code in Your Project Directory

```bash
cd C:/Projects/StreckTimeTracker
claude
```

If the directory does not exist yet, create it first:

```bash
mkdir C:/Projects/StreckTimeTracker
cd C:/Projects/StreckTimeTracker
git init
claude
```

Run `/status` to confirm your environment:

```
> /status
```

Expected output:

```
Git: clean working tree, no commits yet
Docker: not running
Tests: no test project detected
Agent memory: empty
```

---

## Step 2: Save the PRD and Run `/gather-requirements`

First, save the PRD to a file Claude Code can reference:

```
> Save this PRD to docs/requirements/time-tracking-prd.md
[paste the PRD text above]
```

Now run the requirements gathering skill to validate and expand it:

```
> /gather-requirements time tracking internal app -- see docs/requirements/time-tracking-prd.md
```

The `requirements-analyst` agent will read the PRD and run up to three rounds of
clarifying questions. Here is what a real first round looks like:

```
Requirements Analyst - Round 1 of 3

I've reviewed the PRD. Before we proceed, I need to clarify several gaps
that would affect architecture and implementation:

AUTHENTICATION & AUTHORIZATION
Q1: "Integrate with Active Directory" -- does this mean:
    a) LDAP bind for authentication only
    b) Azure AD / Entra ID with OIDC/OAuth2 (recommended for modern .NET)
    c) On-prem AD with Windows Authentication (Kerberos/NTLM)

Q2: How are manager relationships defined? Is there an AD group,
    an HR system attribute, or does an admin assign them in the app?

DATA MODEL
Q3: Can one time entry span multiple projects, or is each entry
    exactly one project + one day + hours?

Q4: The PRD mentions "projects have a budget hours" -- should the
    app warn when a project is approaching budget, or hard-block entries?

BUSINESS RULES
Q5: "Cannot enter more than 24 hours in a day" -- is this across all
    entries for that calendar day, or per project per day?

Q6: "Edit within 7 days" -- is this 7 calendar days or 7 business days?
    What happens to edits submitted by a manager after 7 days?

Please answer these before I produce the structured requirements document.
```

Type your answers directly in the session. For example:

```
> A2: Azure AD with OIDC. A2: Manager field is in AD (manager attribute).
  A3: One entry = one project + one date + decimal hours. A4: Warn at 90%,
  no hard block. A5: 24h across all projects for that calendar day.
  A6: 7 calendar days. Managers can always edit.
```

After your answers, the agent runs a second round if gaps remain, then produces a
structured requirements document and saves it to `docs/requirements/`.

---

## Step 3: Generate the Tech Spec

With requirements gathered, generate a technical specification:

```
> /spec-writer tech-spec time-tracking
```

Claude Code checks for the requirements document in `docs/requirements/`, then
delegates to the `spec-writer` skill. The output is saved to `docs/tech-spec-time-tracking.md`
and covers:

- System architecture (ASP.NET Core Minimal API + EF Core + SQL Server)
- Database schema with table names, columns, indexes, foreign keys
- API endpoint list with request/response shapes
- Authentication flow (Azure AD OIDC with ASP.NET Core cookie middleware)
- Notification design (background service using `IHostedService` + SendGrid)
- Non-functional requirements mapped to implementation decisions

You will see a summary like:

```
Tech Spec generated: docs/tech-spec-time-tracking.md

Key decisions:
  - Runtime: .NET 9, ASP.NET Core Minimal APIs (< 15 endpoints)
  - ORM: Entity Framework Core 9 with SQL Server 2022
  - Auth: Azure AD OIDC via Microsoft.Identity.Web
  - Export: ClosedXML for Excel generation
  - Notifications: IHostedService + SendGrid
  - Testing: xUnit + WebApplicationFactory

Database tables: Employees, Projects, TimeEntries
Estimated endpoints: 12
```

Review the tech spec before proceeding. If something looks wrong, tell Claude Code:

```
> In the tech spec, change the notification approach to use Hangfire instead
  of IHostedService -- we want retries and a dashboard
```

Claude Code will update the spec accordingly.

---

## Step 4: Generate the Execution Plan with `/meta-plan`

Now generate a detailed, agent-orchestrated implementation plan:

```
> /meta-plan implement the time tracking app per the tech spec at docs/tech-spec-time-tracking.md
```

The `meta-prompter` agent (running on Claude Opus for its reasoning depth) reads the
tech spec and produces a phased plan with agent assignments. Example output:

```
Execution Plan: Time Tracking App

Phase 1: Project Scaffold (15 min)
  Agent: dotnet-developer
  Tasks:
    1. Create solution structure: src/StreckTimeTracker.Api + src/StreckTimeTracker.Api.Tests
    2. Install NuGet packages: EF Core, Microsoft.Identity.Web, ClosedXML, Serilog, FluentValidation
    3. Configure Program.cs: middleware pipeline, Serilog, DI registration
    4. Create AppDbContext with IAuditable and ISoftDeletable base interfaces

Phase 2: Data Model (20 min)
  Agent: dotnet-developer (using /scaffold-dotnet-feature)
  Tasks:
    5. Scaffold Employee entity (EmployeeId:Guid, DisplayName:string, Email:string, ManagerId:Guid?)
    6. Scaffold Project entity (ProjectId:int, Name:string, Code:string, BudgetHours:decimal?)
    7. Scaffold TimeEntry entity (TimeEntryId:int, EmployeeId:Guid, ProjectId:int, EntryDate:DateOnly, Hours:decimal, Note:string?)
    8. Create EF Core migration: InitialCreate

Phase 3: Business Logic (30 min)
  Agent: dotnet-developer
  Tasks:
    9.  TimeEntry validation: 24h/day cap, 7-day edit window, employee owns entry
    10. Project budget warning service (>90% triggers warning response header)
    11. Weekly hours summary query (GROUP BY EmployeeId, ProjectId, week)

Phase 4: API Endpoints (20 min)
  Agent: dotnet-developer
  Tasks:
    12. GET/POST/PUT/DELETE /time-entries
    13. GET /projects, POST /projects (admin only)
    14. GET /reports/weekly?employeeId=&week=
    15. GET /reports/export?from=&to= (streams Excel file)

Phase 5: Auth + Notifications (20 min)
  Agent: dotnet-developer
  Tasks:
    16. Configure Azure AD OIDC middleware
    17. Add [Authorize] with role policies (Employee, Manager, HRAdmin)
    18. Implement FridayReminderService : IHostedService

Phase 6: QA (15 min)
  Agent: qa-orchestrator -> code-reviewer + security-scanner + test-runner
  Tasks:
    19. Run full validate-code pipeline
    20. Fix any critical issues

Approve this plan? [yes/no/modify]
```

Type `yes` to proceed, `no` to cancel, or `modify` followed by your changes.

---

## Step 5: Scaffold the First Entity -- Employee

With the plan approved, start Phase 2:

```
> /scaffold-dotnet-feature Employee "EmployeeId:Guid, DisplayName:string, Email:string, ManagerId:Guid?, Department:string, IsActive:bool" --id-type Guid --namespace StreckTimeTracker
```

Claude Code will:
1. Read the coding standards from `rules/dotnet/`
2. Detect that no `Features/` directory exists yet, so create it
3. Generate all files in order

You will see progress like:

```
Scaffolding Employee feature...

Reading rules: coding-standards.md, entity-framework.md, aspnet-core.md
Detecting project structure: no Features/ dir found, creating feature-folder layout

[new] src/StreckTimeTracker.Api/Features/Employee/EmployeeEntity.cs
[new] src/StreckTimeTracker.Api/Features/Employee/EmployeeEntityConfiguration.cs
[new] src/StreckTimeTracker.Api/Features/Employee/EmployeeRepository.cs
[new] src/StreckTimeTracker.Api/Features/Employee/EmployeeService.cs
[new] src/StreckTimeTracker.Api/Features/Employee/EmployeeEndpoints.cs
[new] src/StreckTimeTracker.Api/Features/Employee/EmployeeDtos.cs
[new] src/StreckTimeTracker.Api/Features/Employee/EmployeeMappingExtensions.cs
[new] src/StreckTimeTracker.Api/Features/Employee/EmployeeValidator.cs
[mod] src/StreckTimeTracker.Api/Data/AppDbContext.cs  (added DbSet<EmployeeEntity>)
[mod] src/StreckTimeTracker.Api/Extensions/ServiceExtensions.cs  (added DI registration)
[new] src/StreckTimeTracker.Api.Tests/Unit/EmployeeServiceTests.cs
[new] src/StreckTimeTracker.Api.Tests/Integration/EmployeeApiTests.cs

Running: dotnet ef migrations add AddEmployeeEntity
Migration created: 20260301_AddEmployeeEntity

Feature scaffold complete.
Next: run dotnet build to verify, then scaffold TimeEntry
```

Verify it builds:

```
> !dotnet build src/StreckTimeTracker.Api
```

---

## Step 6: Scaffold the TimeEntry Entity

```
> /scaffold-dotnet-feature TimeEntry "TimeEntryId:int, EmployeeId:Guid, ProjectId:int, EntryDate:DateOnly, Hours:decimal, Note:string?" --namespace StreckTimeTracker
```

Same process as Employee. After completion, run:

```
> !dotnet build src/StreckTimeTracker.Api
```

If the build succeeds, scaffold Project:

```
> /scaffold-dotnet-feature Project "ProjectId:int, Name:string, Code:string, BudgetHours:decimal?, IsArchived:bool" --namespace StreckTimeTracker
```

---

## Step 7: Implement Business Logic with the dotnet-developer Agent

Now invoke the `dotnet-developer` agent to implement the non-trivial business rules.
Use a precise prompt so the agent has all context:

```
> @dotnet-developer implement the following business rules in TimeEntryService.cs:

  1. DAILY CAP: Before creating or updating a TimeEntry, query total hours already
     logged by this EmployeeId on this EntryDate (across all projects). If adding
     the new Hours would exceed 24.0, throw a ValidationException("Daily hours
     cannot exceed 24.").

  2. EDIT WINDOW: On any PUT or DELETE for a TimeEntry, check that EntryDate >=
     DateTime.UtcNow.Date.AddDays(-7). If outside the window, throw
     ValidationException("Time entries older than 7 days cannot be modified.")
     UNLESS the current user has the HRAdmin role.

  3. OWNERSHIP: On PUT/DELETE, verify the TimeEntry.EmployeeId matches the current
     user's employee ID, OR the current user has Manager/HRAdmin role.

  Read the existing TimeEntryService.cs and TimeEntryRepository.cs before writing
  anything. Follow the patterns already established in EmployeeService.cs.
```

The agent reads the relevant files first, then edits `TimeEntryService.cs` with the
correct implementation -- using `IHttpContextAccessor` to get the current user,
parameterized EF Core LINQ queries, and `CancellationToken` on all async calls.

---

## Step 8: Implement the Excel Export

```
> @dotnet-developer add an Excel export endpoint to the reporting feature.

  - Route: GET /reports/export
  - Query params: from (DateOnly), to (DateOnly) -- required
  - Auth: HRAdmin role only
  - Use ClosedXML to generate a .xlsx file
  - Columns: Employee Name, Project Code, Project Name, Date, Hours, Note
  - Sort by Employee Name ASC, Date ASC
  - Stream the file with Content-Disposition: attachment; filename="time-export-{from}-{to}.xlsx"
  - Add a ReportService.cs in Features/Reports/ following the same pattern as other services
```

---

## Step 9: Run the QA Pipeline with `/validate-code`

```
> /validate-code
```

This runs three agents in sequence:

1. `code-reviewer` -- checks for standards adherence, security, performance
2. `security-scanner` -- OWASP Top 10 checks, secrets exposure, injection risks
3. `test-runner` -- runs `dotnet test` and analyzes any failures

Example output:

```
QA Pipeline: StreckTimeTracker

CODE REVIEW
  Critical: TimeEntryEndpoints.cs:47 - Missing [Authorize] attribute on DELETE endpoint
  Warning:  TimeEntryService.cs:93 - Logger message uses string interpolation (breaks structured logging)
  Passed:   No hardcoded secrets, no commented-out code, XML docs on all public methods

SECURITY SCAN
  Critical: None
  Warning:  AppDbContext.cs:12 - Connection string read from config but not validated for empty string
  Passed:   No SQL string concatenation, no eval(), parameterized queries throughout

TESTS
  Total: 47 | Passed: 44 | Failed: 3 | Skipped: 0
  Failures:
    EmployeeApiTests.GetEmployee_ReturnsNotFound_WhenIdDoesNotExist
      Error: 404 expected but got 500 (AppDbContext not registered in test host)
      Fix: Add services.AddDbContext<AppDbContext>() to WebApplicationFactory setup

Verdict: REQUEST_CHANGES (2 critical issues, fix before PR)
```

Fix the critical issues:

```
> Fix the two critical issues: add [Authorize(Roles = "HRAdmin,Manager,Employee")] to
  the DELETE endpoint in TimeEntryEndpoints.cs, and fix the logger call on line 93
  to use a message template instead of interpolation.
```

Re-run `/validate-code` until you get a clean pass.

---

## Step 10: Create the PR with `/ado-workflow`

```
> /ado-workflow 4821
```

Where `4821` is the ADO work item ID for this task. Claude Code will:

1. Show your active ADO work items to confirm the ID
2. Create branch `feature/WI-4821-employee-time-tracking` from `main`
3. Stage and commit all changes with a conventional commit message
4. Push the branch to ADO
5. Create a PR linked to work item #4821
6. Update the work item state to "In Review"

Expected output:

```
ADO Workflow: WI-4821

Branch created: feature/WI-4821-employee-time-tracking
Committed: feat(WI-4821): add employee time tracking API with Excel export
Pushed to origin

PR created: https://dev.azure.com/Streck/InternalApps/_git/StreckTimeTracker/pullrequests/312
  Title: feat(WI-4821): Employee Time Tracking App
  Linked to: WI-4821 "Build Internal Time Tracking Tool"
  Status: Active, awaiting review

Work item #4821 updated: Active -> In Review
```

---

## Summary: What Just Happened

In roughly 90 minutes of real work (less with practice), you went from a two-page
stakeholder draft to a PR-ready ASP.NET Core application with:

- 3 EF Core entities with full vertical feature slices
- FluentValidation validators with business rule enforcement
- Repository and service layer with async, cancellation-token-aware methods
- Minimal API endpoints with role-based authorization
- Excel export using ClosedXML
- 47 unit and integration tests
- A QA-validated, ADO-linked pull request

The agentic workflow handled the scaffolding, boilerplate, and standards enforcement.
You focused on providing context (the PRD), answering clarifying questions, and
reviewing the generated plan before execution.

---

## Tips for Your Own Projects

**Always answer the requirements analyst's questions before moving to the tech spec.**
Gaps caught at requirements time cost minutes. Gaps caught during code review cost hours.

**Use `Shift+Tab` (Plan Mode) when invoking scaffold commands on existing projects.**
It shows exactly which files will be created or modified before touching anything.

**The scaffold produces a starting point, not finished code.**
Always review entity properties, add real FK relationships, and extend validators
with your actual business rules after scaffolding.

**Keep each agent invocation focused.**
`@dotnet-developer implement the daily cap validation` works much better than
`@dotnet-developer implement all the business logic`.
