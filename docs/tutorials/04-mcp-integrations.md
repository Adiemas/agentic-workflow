# Tutorial 04: MCP Integrations in Daily Development

MCP (Model Context Protocol) servers give Claude Code live access to external systems.
Instead of copying work item descriptions into the chat, Claude Code reads them
directly from ADO. Instead of describing your Obsidian notes, Claude Code searches
and reads them itself.

This tutorial covers each MCP server available to Streck developers: what it does,
how to set it up, real usage examples, and how to troubleshoot connection problems.

---

## How MCP Servers Work

An MCP server is a small process that runs alongside Claude Code and exposes a set
of "tools" Claude Code can call -- just like it calls Read, Edit, and Bash. When you
say "show me my active work items", Claude Code calls the ADO MCP server's
`list_work_items` tool rather than trying to scrape a web page.

MCP servers run locally (as child processes) or connect to remote endpoints. They are
registered with `claude mcp add` and persist across sessions.

To see all configured servers:
```bash
claude mcp list
```

To check a server's status in a session:
```
> What MCP servers are available?
```

---

## Azure DevOps MCP

### What It Enables

- Query work items by ID, assignee, sprint, or WIQL
- Create and update work items
- Read PR details, comments, and check statuses
- Trigger pipeline runs
- Query repositories and branches
- Read wiki pages

### Setup

**Prerequisites:**

```bash
# Install Azure CLI if not already installed
winget install Microsoft.AzureCLI

# Add the Azure DevOps extension
az extension add --name azure-devops

# Log in (opens browser for SSO)
az login

# Configure defaults so you do not repeat them every command
az devops configure --defaults \
  organization=https://dev.azure.com/Streck \
  project=InternalApps
```

**Register the MCP server:**

```bash
claude mcp add azure-devops -- \
  npx -y @azure-devops/mcp Streck \
  -d core work-items repositories pipelines wiki
```

The `-d` flag lists the capability domains to enable. Start with all four.

**Verify:**
```bash
claude mcp list
# Should show: azure-devops  connected
```

### Daily Usage Examples

**Start your morning by checking your assignments:**
```
> What work items are assigned to me and active in the current sprint?
```

Claude Code queries ADO and shows a formatted list with IDs, titles, and states.

**Get full details on a work item:**
```
> Show me everything about WI-5103 -- description, acceptance criteria, comments,
  and any linked work items
```

**Create a child task under an existing story:**
```
> Create a new task under WI-5103 titled "Write integration tests for export endpoint"
  and assign it to me
```

**Check the status of a PR before your standup:**
```
> What is the status of PR #441? Has it been reviewed? Are there any failing checks?
```

**Trigger the CI pipeline after a hotfix:**
```
> Run the "StreckReporting-CI" pipeline on branch hotfix/fix-export-timeout
```

**Update a work item state:**
```
> Mark WI-5103 as Resolved -- it was merged this morning
```

**Query with WIQL for a custom report:**
```
> Using WIQL, find all bugs in the current sprint that are not yet assigned to anyone
```

### The `/ado-workflow` Skill Integration

When you run `/ado-workflow 5103`, it uses the ADO MCP server under the hood to:
1. Fetch work item details to build the PR description
2. Create the PR linked to the work item
3. Update the work item state

If the MCP server is not connected, the skill falls back to the `az` CLI -- both
paths work, but the MCP path is faster and does not require az CLI to be configured.

### Troubleshooting

**"azure-devops: disconnected" in `claude mcp list`**

Check that `az` is authenticated:
```bash
az account show
```
If it says "Please run az login", re-authenticate:
```bash
az login
```
Then restart Claude Code to reload the MCP server.

**"Resource not found" when querying work items**

Your defaults may point to the wrong organization or project:
```bash
az devops configure --list
# Verify organization and project are correct
az devops configure --defaults organization=https://dev.azure.com/Streck project=InternalApps
```

**MCP server times out on large WIQL queries**

Break large queries into smaller date-bounded ranges. WIQL queries returning more
than ~200 items can timeout in the MCP transport layer.

---

## Obsidian MCP

### What It Enables

- Full-text search across your entire Obsidian vault
- Read any note by path
- Create new notes or append to existing ones
- Read and write frontmatter (YAML metadata)
- Navigate links between notes

This is useful for Streck developers who keep PRDs, meeting notes, architecture
decisions, or research in Obsidian. Claude Code can read a PRD directly from your
vault instead of you having to paste it in.

### Setup

**Prerequisites:**

1. Install Obsidian (if not already installed)
2. In Obsidian: Settings > Community Plugins > Browse
3. Search for "Local REST API" and install it
4. Enable the plugin
5. Open its settings and copy the API key shown there

**Register the MCP server:**

```bash
# Set the key from the Obsidian Local REST API plugin settings
export OBSIDIAN_API_KEY=<paste-key-from-obsidian-plugin>

# Add to your shell profile so it persists across terminal sessions
# Then register the MCP server
claude mcp add obsidian -- npx -y obsidian-mcp-server
```

The MCP server connects to Obsidian's Local REST API (which must be running --
Obsidian must be open). If Obsidian is closed, the server shows as disconnected.

**Verify:**
```bash
claude mcp list
# Should show: obsidian  connected  (only when Obsidian is open)
```

### Daily Usage Examples

**Read a PRD directly from your vault:**
```
> Read the PRD at "Projects/TimeTracker/PRD Draft.md" from my Obsidian vault
```

**Search for relevant notes before starting a task:**
```
> Search my Obsidian vault for everything related to "purchase order approval workflow"
```

**Save architecture decisions back to Obsidian:**
```
> Save a note to my Obsidian vault at "Dev/ADRs/ADR-012-redis-session-cache.md"
  with the architecture decision we just made about using Redis for session caching
```

**Keep a daily dev log:**
```
> Append to my Obsidian note "Dev/Daily/2026-03-27.md":
  Completed export feature for WI-5103. PR #441 up for review.
  Discovered that ClosedXML AutoFit() is slow for >1000 rows -- filed as tech debt.
```

**Pull context before starting a feature:**
```
> Search my Obsidian vault for notes about the StreckReporting app -- architecture,
  decisions, known issues. Give me a summary before I start working.
```

**Link knowledge base notes to code:**
```
> I'm looking at the QualityMetricsService. Search Obsidian for any notes about
  how quality metrics are defined or calculated at Streck.
```

### Troubleshooting

**"obsidian: disconnected"**

Obsidian must be open and the Local REST API plugin must be enabled. The plugin
serves on `http://localhost:27123` by default. Check:
```bash
curl http://localhost:27123/
```
If that returns a response, the plugin is running. If connection refused, open
Obsidian and verify the plugin is enabled.

**"Unauthorized" errors**

The API key in your environment variable does not match the one in the plugin.
Open Obsidian > Settings > Local REST API and regenerate or copy the current key.

**Notes not found despite correct path**

Obsidian paths are case-sensitive and use `/` separators. The path `Projects/PRD.md`
and `projects/prd.md` are different. Use the search tool first to find the exact path,
then read by path.

---

## NotebookLM MCP

### What It Enables

NotebookLM is Google's AI-powered research tool. You upload source documents
(PDFs, Google Docs, web pages) and it builds a grounded question-answering system
over them -- all answers are cited to specific sources.

The NotebookLM MCP server lets Claude Code query your notebooks. This is useful for:
- Compliance documents and regulatory specs that need exact citations
- Large technical specifications you have uploaded
- Meeting transcripts and interview notes
- Research papers and vendor documentation

### Setup

```bash
claude mcp add notebooklm -- npx -y notebooklm-mcp@latest
```

On first use, Claude Code will prompt you to authenticate with your Google account
via browser OAuth. Follow the prompt.

**Verify:**
```
> What NotebookLM notebooks do I have access to?
```

### Daily Usage Examples

**Query compliance requirements with citations:**
```
> Query my "Streck Compliance Docs" NotebookLM notebook:
  What are the data retention requirements for employee records?
  I need the exact policy text and which document it comes from.
```

**Cross-reference a spec before implementing:**
```
> Query the "StreckTimeTracker Spec" notebook:
  Does the spec say anything about what happens to time entries when
  an employee's account is deactivated?
```

**Research a technical topic from uploaded vendor docs:**
```
> Query my "SQL Server 2022 Docs" notebook:
  What are the performance implications of using DateOnly vs DateTime
  columns for date-only data?
```

**Upload a new document:**
```
> Add the file at docs/tech-spec-time-tracking.md to my "StreckTimeTracker Spec"
  NotebookLM notebook
```

### Troubleshooting

**"No notebooks found"**

You need at least one notebook created at notebooklm.google.com before the MCP
server can list or query them. Create a notebook there and upload at least one source
document.

**"Authentication expired"**

Google OAuth tokens expire. Re-authenticate:
```bash
claude mcp remove notebooklm
claude mcp add notebooklm -- npx -y notebooklm-mcp@latest
```
Then re-open Claude Code and follow the OAuth prompt again.

**Answers seem incorrect or missing information**

NotebookLM only answers from documents you have uploaded to that specific notebook.
If a document was not added as a source, NotebookLM does not have it. Add the
relevant document to the notebook and retry.

---

## GitHub MCP

### What It Enables

For open-source libraries and GitHub-hosted repositories:
- Read issues and PRs
- Search code across public repositories
- Read release notes and changelogs
- Browse repository structure and file contents

Most useful for researching how to use a dependency (read real examples from GitHub
rather than relying on documentation alone) or for investigating issues in libraries
you depend on.

### Setup

Create a GitHub Personal Access Token (PAT) at github.com/settings/tokens.
Classic token with `repo` and `read:org` scopes is sufficient for read-only use.

```bash
export GITHUB_TOKEN=<your-github-pat>
claude mcp add github -- npx -y @modelcontextprotocol/server-github
```

### Daily Usage Examples

**Research a library issue before filing a bug report:**
```
> Search GitHub issues in ClosedXML/ClosedXML for problems with AutoFit() performance
  on large datasets
```

**Read the changelog for a package you are upgrading:**
```
> Read the release notes for Entity Framework Core from version 8.0 to 9.0.
  What breaking changes affect SQL Server users?
```

**Find real-world usage examples:**
```
> Search GitHub for examples of using Microsoft.Identity.Web with ASP.NET Core
  Minimal APIs -- I want to see how teams configure it in Program.cs
```

**Check if an issue you hit is known:**
```
> In the dotnet/efcore repository, search for open issues about DateOnly
  columns returning incorrect values with SQL Server
```

### Troubleshooting

**Rate limiting (HTTP 403 or 429)**

Unauthenticated GitHub API requests are rate-limited to 60/hour. With a PAT you get
5000/hour. Verify the token is set:
```bash
echo $GITHUB_TOKEN
```
If empty, set it and restart Claude Code.

---

## Blender MCP

### What It Enables

The Blender MCP server connects Claude Code to a running Blender instance, letting
it create and manipulate 3D scenes programmatically. At Streck this is used for the
miniature 3D printing pipeline: designing custom bases, terrain features, and
accessories for tabletop miniatures.

This is a hobby/side project capability, not core to internal app development.

### Setup

```bash
# Install the Blender MCP server
pip install blender-mcp

# In Blender: Edit > Preferences > Add-ons > Install
# Install the blender_mcp_addon.zip from the blender-mcp package
# Enable the addon, then click "Start MCP Server" in the addon panel

# Register with Claude Code
claude mcp add blender -- python -m blender_mcp
```

### Quick Example: Design a Round Base

```
> Use the Blender MCP to create a 32mm round miniature base with:
  - Cobblestone texture on the top surface
  - 2mm lip around the edge
  - Hollow underside (1.5mm wall thickness)
  Export as STL to output/stl/round-base-32mm.stl
```

Claude Code sends Python commands to Blender via the MCP server, building the mesh,
applying the texture, and exporting the STL. The `stl-validator` agent then checks
the mesh is manifold and printable before you send it to the printer.

See `docs/workflow-guides/blender-mcp-middle-earth.md` for the full miniature
design workflow.

### Troubleshooting

**"blender: disconnected"**

Blender must be open and the MCP addon's server must be running. In Blender, check
the N-panel (press N in the 3D viewport) for the "MCP Server" panel and click
"Start MCP Server" if it shows as stopped.

---

## Using Multiple MCP Servers Together

The real power comes from combining servers. Here are real workflows that use more
than one:

### Full Feature Kickoff (ADO + Obsidian)

```
> I'm starting work on WI-5200. Fetch the full details from ADO, then search
  my Obsidian vault for any existing notes about the reporting timezone issue,
  and give me a combined brief so I can plan my approach.
```

Claude Code pulls the work item from ADO, searches Obsidian, and synthesizes both
into a single context brief before you write a line of code.

### Requirements Verification (NotebookLM + ADO)

```
> Work item WI-5103 says "data retained for 7 years". Query my Compliance notebook
  to find the actual policy text, then update WI-5103's description with the exact
  citation so the requirement is traceable.
```

### Architecture Research (GitHub + Obsidian)

```
> I need to decide between MemoryCache and Redis for the reporting cache.
  Search GitHub for ASP.NET Core MemoryCache vs IDistributedCache discussions,
  then check my Obsidian vault for any existing ADRs about caching decisions,
  then give me a recommendation with the architect agent.
```

---

## MCP Server Management Reference

```bash
# List all configured servers and their status
claude mcp list

# Add a server
claude mcp add <name> -- <command> [args]

# Remove a server
claude mcp remove <name>

# Show details for a specific server
claude mcp get <name>

# Reset all MCP servers (useful after config corruption)
claude mcp reset-project-choice
```

Servers are stored in your user-level Claude Code config. They persist across
projects and sessions. If you switch machines, re-run the `claude mcp add` commands
on the new machine.
