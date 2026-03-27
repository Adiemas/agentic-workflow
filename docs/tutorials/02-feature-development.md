# Tutorial 02: Adding a Feature to an Existing C# App

This tutorial covers the day-to-day workflow for adding a feature to an app that
already exists and is in production. We use a concrete example: **adding Export-to-Excel
to an existing reporting dashboard**.

This is the workflow you will use most often as a Streck developer. You start from an
ADO work item, not a blank slate.

---

## The Scenario

**App:** `StreckReporting.Api` -- an ASP.NET Core 9 app with a SQL Server backend.
It has a `/reports/quality-metrics` endpoint that returns JSON. A manager wants to
download that data as an Excel file from a simple web UI.

**Work Item:** WI-5103 "Export quality metrics report to Excel"

**What the work item says:**
```
As a QA manager, I want to export the quality metrics report to an Excel file
so that I can share it with leadership in a format they can work with in Office.

Acceptance Criteria:
  - Export button on the Quality Metrics report page
  - Downloads a .xlsx file with the same data as the on-screen table
  - File name includes the date range selected
  - Works for date ranges up to 12 months
```

That is the entirety of the ticket. It is intentionally vague -- typical of real work
items. The agentic workflow helps you fill in the gaps before writing a line of code.

---

## Step 1: Open the Existing App

```bash
cd C:/Projects/StreckReporting
claude
```

Run `/status` first to orient yourself:

```
> /status
```

Expected output:

```
Branch: main (clean)
Last commits:
  a3f91c2 fix(reports): correct date range filter for fiscal quarters
  b7e2041 feat(metrics): add defect rate calculation
  c1d4e88 chore: upgrade EF Core to 9.0.3

Docker: sql-server running on port 1433
Tests: 89 passed, 0 failed (last run 2 days ago)
Active work items (your assignments): WI-5103, WI-5107
```

This tells you the app is healthy, Docker is running, and your two assigned items.

---

## Step 2: Use `/gather-requirements` to Clarify the Work Item

The ticket says "Export button" and "Excel file" but leaves many technical questions
unanswered. Run requirements gathering before touching any code:

```
> /gather-requirements Export-to-Excel for quality metrics report -- work item WI-5103
```

The `requirements-analyst` agent reads the work item description (you can paste it
in, or it can query ADO if the MCP server is configured) and asks:

```
Requirements Analyst - Round 1

I have the work item. Before planning the implementation, I need to clarify:

DATA SCOPE
Q1: The /reports/quality-metrics endpoint accepts from, to, and departmentId
    parameters. Should the Excel export respect the same filters currently
    applied on screen, or always export all departments?

Q2: The on-screen table has 8 columns. Are all 8 included in the export,
    or a different set? Should totals/subtotals rows be included?

Q3: The ticket says "up to 12 months". Is there a hard limit (reject requests
    over 12 months) or a soft warning? What is the expected row count at max range?

FORMAT
Q4: Any formatting requirements? (Streck logo, column widths, freeze header row,
    alternating row colors, specific date format)

Q5: Should the file name be time-tracking-export-{from}-{to}.xlsx or is there
    a naming convention I should follow?

TRIGGER
Q6: Is there an existing "Export" button in the UI, or does this need a new
    button added? If new, where exactly on the page?
```

Answer each question:

```
> A1: Same filters as on screen -- pass through from/to/departmentId.
  A2: All 8 columns plus a totals row at the bottom. No subtotals.
  A3: Hard limit -- return HTTP 400 if range > 366 days. Max ~5000 rows.
  A4: Freeze header row, auto-fit column widths, no logo needed.
      Dates as YYYY-MM-DD. Header row bold with light gray background.
  A5: quality-metrics-{from}-{to}.xlsx
  A6: New button next to the existing "Refresh" button in the report toolbar.
```

The analyst produces a structured requirements document and saves it to
`docs/requirements/WI-5103-excel-export.md`.

---

## Step 3: Create the Feature Branch with `/branch-develop`

```
> /branch-develop export-to-excel
```

Claude Code:
1. Checks that your working tree is clean (warns if not)
2. Creates branch `feature/export-to-excel` from `main`
3. Detects the tech stack (finds `*.csproj` -- .NET project)
4. Injects the dotnet coding rules into context
5. Reports status

Output:

```
Branch created: feature/export-to-excel (from main)
Tech stack detected: .NET 9, ASP.NET Core, SQL Server
Coding rules loaded: rules/dotnet/ (coding-standards, entity-framework, aspnet-core)
Docker: sql-server already running

Ready. You are now on feature/export-to-excel.
```

---

## Step 4: Use the Architect Agent to Plan the Implementation

Before writing code, get the architect to design the approach. This is especially
valuable when adding a feature to an existing app where you need to understand what
already exists:

```
> @architect I need to add Excel export to the quality metrics report.
  Requirements are in docs/requirements/WI-5103-excel-export.md.
  The existing endpoint is GET /reports/quality-metrics in
  src/StreckReporting.Api/Features/Reports/QualityMetricsEndpoints.cs.
  Plan the implementation -- do NOT write any code yet.
```

The `architect` agent (running on Claude Opus) reads the existing endpoint, the
requirements doc, and the rules, then produces:

```
Architecture Decision: Excel Export for Quality Metrics

CONTEXT
The existing endpoint returns IEnumerable<QualityMetricDto> as JSON.
The service layer (QualityMetricsService.cs) does the data fetching.
ClosedXML is not yet installed. The project uses Minimal APIs.

DECISION
Add a new endpoint GET /reports/quality-metrics/export that:
1. Accepts the same from/to/departmentId query params
2. Validates date range <= 366 days (return 400 otherwise)
3. Reuses QualityMetricsService.GetMetricsAsync() -- no duplicate query logic
4. Passes the IEnumerable<QualityMetricDto> to a new ExcelExportService
5. Streams the .xlsx file directly to the response

NEW FILES
  Features/Reports/ExcelExportService.cs    -- ClosedXML workbook builder
  Features/Reports/ExcelExportService.Tests -- unit tests for formatting logic

MODIFIED FILES
  Features/Reports/QualityMetricsEndpoints.cs  -- add /export route
  Extensions/ServiceExtensions.cs              -- register ExcelExportService
  StreckReporting.Api.csproj                   -- add ClosedXML NuGet package

ALTERNATIVES REJECTED
  - Separate ExcelController: unnecessary for one endpoint, breaks Minimal API pattern
  - Client-side export (SheetJS): adds JS dependency, can't handle 5000+ rows reliably
  - NPOI instead of ClosedXML: ClosedXML is already the team standard (per coding-standards.md)

IMPLEMENTATION ORDER
  1. Install ClosedXML
  2. Write ExcelExportService with unit-testable formatting logic
  3. Write unit tests first (TDD)
  4. Add /export endpoint
  5. Run validate-code
```

Review this plan. If you agree, move to implementation. If not, tell the architect
what to change.

---

## Step 5: Implement with the dotnet-developer Agent

With a clear plan, delegate implementation to the `dotnet-developer` agent:

```
> @dotnet-developer implement the Excel export feature per the architect's plan.
  Start by installing ClosedXML, then write ExcelExportService.cs following
  the pattern in docs/requirements/WI-5103-excel-export.md.
  Write the unit tests before the implementation (TDD).
```

The agent works through the implementation in order. You will see it:

1. Run `dotnet add package ClosedXML`
2. Create `ExcelExportService.cs` with a `BuildWorkbook` method
3. Write `ExcelExportServiceTests.cs` with tests for header formatting, totals row,
   date format, and the 366-day validation
4. Run `dotnet test` to confirm tests pass
5. Add the `/reports/quality-metrics/export` endpoint to `QualityMetricsEndpoints.cs`
6. Register `ExcelExportService` in `ServiceExtensions.cs`

At each file write, the `enforce-rules.sh` pre-hook validates that the code follows
Streck's dotnet coding standards before allowing the write.

Sample of what the generated endpoint looks like:

```csharp
// GET /reports/quality-metrics/export
app.MapGet("/reports/quality-metrics/export", async (
    [AsParameters] QualityMetricsQuery query,
    QualityMetricsService metricsService,
    ExcelExportService excelService,
    CancellationToken ct) =>
{
    if ((query.To - query.From).TotalDays > 366)
        return Results.BadRequest("Date range cannot exceed 366 days.");

    var metrics = await metricsService.GetMetricsAsync(query, ct);
    var workbook = excelService.BuildWorkbook(metrics, query.From, query.To);

    var stream = new MemoryStream();
    workbook.SaveAs(stream);
    stream.Position = 0;

    var fileName = $"quality-metrics-{query.From:yyyy-MM-dd}-{query.To:yyyy-MM-dd}.xlsx";
    return Results.File(stream,
        contentType: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
        fileDownloadName: fileName);
})
.WithName("ExportQualityMetrics")
.RequireAuthorization()
.WithTags("Reports");
```

---

## Step 6: Run Tests with the test-runner Agent

```
> @test-runner run the tests and analyze any failures
```

The `test-runner` agent runs `dotnet test --verbosity normal` and reports:

```
Test Results: StreckReporting.Api.Tests

Summary
  Total: 102 | Passed: 101 | Failed: 1 | Skipped: 0
  Duration: 8.3s

Failures
  ExcelExportServiceTests.BuildWorkbook_ThrowsArgumentException_WhenRangeExceeds366Days
    Error: Expected ArgumentException but got no exception
    Location: ExcelExportServiceTests.cs:47
    Root Cause: The 366-day validation was added to the endpoint but not to
                ExcelExportService.BuildWorkbook() itself. The test is testing
                the service directly, bypassing the endpoint.
    Suggested Fix: Move the validation into ExcelExportService.BuildWorkbook() and
                   remove it from the endpoint, OR remove the test assertion and
                   add an integration test that hits the endpoint.
```

Decide on the fix:

```
> Move the 366-day validation into ExcelExportService.BuildWorkbook() and
  remove it from the endpoint. The service should be self-validating.
```

The agent applies the fix and re-runs the affected tests:

```
Re-running: ExcelExportServiceTests (5 tests)
  5 passed, 0 failed
All 102 tests passing.
```

---

## Step 7: Code Review with the code-reviewer Agent

```
> @code-reviewer review everything changed on this branch
```

The agent runs `git diff main...HEAD` to scope its review to only your changes:

```
Code Review: feature/export-to-excel

CRITICAL ISSUES (must fix)
  None

WARNINGS (should fix)
  ExcelExportService.cs:34 - MemoryStream not disposed after workbook.SaveAs().
    The workbook.Dispose() call at line 38 closes the XLWorkbook but the MemoryStream
    created inside BuildWorkbook is returned to the caller. The endpoint should
    dispose it after Results.File() is called, or use a using block with a copy.
    Fix: Return a byte[] instead of MemoryStream to avoid caller disposal concerns.

  QualityMetricsEndpoints.cs:89 - Missing XML doc comment on new endpoint method.
    All public API surface should have /// <summary> per coding-standards.md.

SUGGESTIONS (consider)
  ExcelExportService.cs:67 - Column width auto-fit with AutoFit() can be slow for
    large workbooks. For the 5000-row max case, consider setting explicit widths
    instead. Not a blocker at this scale.

PASSED CHECKS
  No hardcoded secrets or connection strings
  All new methods have CancellationToken parameters
  FluentValidation used for request validation
  No string interpolation in logger calls
  Repository pattern followed correctly
  All tests have descriptive names

Verdict: REQUEST_CHANGES (2 warnings to fix before PR)
```

Fix the warnings:

```
> Fix both warnings: change BuildWorkbook to return byte[] instead of MemoryStream,
  and add XML doc comments to the new export endpoint.
```

---

## Step 8: Create the PR and Link to the Work Item

Run the full QA pipeline one final time to get a clean bill of health:

```
> /validate-code
```

All clear. Now create the PR:

```
> /ado-workflow 5103
```

Output:

```
ADO Workflow: WI-5103

Staged changes:
  M  src/StreckReporting.Api/Features/Reports/QualityMetricsEndpoints.cs
  A  src/StreckReporting.Api/Features/Reports/ExcelExportService.cs
  M  src/StreckReporting.Api/Extensions/ServiceExtensions.cs
  M  src/StreckReporting.Api/StreckReporting.Api.csproj
  A  src/StreckReporting.Api.Tests/Unit/ExcelExportServiceTests.cs

Commit: feat(WI-5103): add Excel export to quality metrics report
Pushed: feature/export-to-excel -> origin

PR created: https://dev.azure.com/Streck/InternalApps/_git/StreckReporting/pullrequests/441
  Title: feat(WI-5103): Add Excel export to quality metrics report
  Description: Implements WI-5103. Adds GET /reports/quality-metrics/export endpoint
               that streams a formatted .xlsx file with the same filters as the
               on-screen table. Date range validated to max 366 days.
               All 102 tests passing.
  Linked to: WI-5103
  Status: Active, awaiting review

Work item #5103 updated: Active -> In Review
```

---

## The Superpowers Workflow: Brainstorm -> Plan -> Execute -> Review

The Superpowers plugin provides a formalized version of this workflow. Here is how
the same feature looks when using Superpowers skills explicitly:

### 1. Brainstorm First

Before even running `/gather-requirements`, use brainstorming to explore the solution
space:

```
> Use the superpowers:brainstorming skill for adding Excel export to a .NET reporting API
```

The brainstorming skill generates multiple approaches with trade-offs before you
commit to one direction. For this feature it might surface: ClosedXML vs NPOI vs
EPPlus licensing, server-side vs client-side export, streaming vs buffering for large
files. This is most useful when you are unsure which approach to take.

### 2. Write the Plan

```
> Use the superpowers:writing-plans skill to create an implementation plan for the Excel export
```

This produces a structured markdown plan file (saved to `.claude/plans/`) that can
be executed in a fresh session, handed to another developer, or used as a checklist.

### 3. Execute from the Plan

In a new session (or after `/compact`):

```
> Use the superpowers:executing-plans skill
```

The skill reads the saved plan and works through each step with review checkpoints,
asking for your approval before each major phase.

### 4. Request Code Review

When implementation is complete:

```
> Use the superpowers:requesting-code-review skill
```

This runs a more thorough review than the basic `@code-reviewer` invocation -- it
checks against the original requirements, verifies all acceptance criteria are met,
and produces a readiness verdict for the PR.

---

## Troubleshooting Common Issues

**"The agent modified a file I didn't want it to touch."**
Use `git diff` to see all changes, then `git checkout -- <file>` to revert specific
files. Tell Claude Code: "Do not touch ServiceExtensions.cs -- I'll update that manually."

**"The test runner can't find the SQL Server database."**
Integration tests need Docker running. Run `!docker compose -f docker/dotnet/compose.yml up -d`
then retry `/test`.

**"The build fails after scaffolding but I can't see why."**
Ask: "Run `dotnet build` and show me the full error output, including the MSBuild
diagnostic messages." The agent will run with `-verbosity:detailed` if needed.

**"I want to undo everything and start the implementation over."**
```
> !git reset --hard main
> !git clean -fd
```
This resets to main and removes all untracked files. Then start from Step 3.
