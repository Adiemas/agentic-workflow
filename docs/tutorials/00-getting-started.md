# Getting Started with Claude Code and the Agentic Workflow System

This guide gets you from zero to your first productive session in about 30 minutes.
It is written for Streck developers who are comfortable with Visual Studio, SQL Server
Management Studio, and Azure DevOps -- but have not used AI coding tools before.

---

## What Is Claude Code?

Claude Code is Anthropic's official CLI for Claude. It runs in your terminal and acts
as a senior developer who can read your entire codebase, write and edit files, run
shell commands, execute tests, and manage git -- all through a conversational interface.

The key difference from a chat bot: Claude Code has **tool use**. It does not just
suggest code -- it opens the actual files, edits them, runs `dotnet build`, and tells
you what broke. It works on real files on your machine.

---

## Step 1: Install Claude Code

You need Node.js 18+ installed. Open a terminal and run:

```bash
npm i -g @anthropic-ai/claude-code
```

Verify the installation:

```bash
claude --version
```

You should see something like `claude 1.x.x`.

---

## Step 2: Set Your API Key

Get your API key from [console.anthropic.com](https://console.anthropic.com). Then
set it as an environment variable. On Windows, add it to your user environment
variables via System Properties, or set it in your terminal profile:

```bash
# In your ~/.bashrc or ~/.zshrc (Git Bash / WSL)
export ANTHROPIC_API_KEY="<your-key-from-console.anthropic.com>"
```

If you are using the Streck team API key, your manager will provide it. Store it in
your password manager -- treat it like a password. Never commit it to source control.

Claude Code will also prompt you on first launch if the key is missing.

---

## Step 3: Your First Session

Navigate to a project directory and launch Claude Code:

```bash
cd C:/Projects/StreckInventory
claude
```

Claude Code opens an interactive session. You will see a prompt like:

```
>
```

Try these introductory prompts to get a feel for it:

```
> What does this project do? Give me a summary.
```

Claude Code will read `CLAUDE.md`, scan the project structure, and give you an overview.

```
> Show me the database schema
```

It will find your EF Core DbContext and entity configuration files and explain the schema.

```
> What tests do we have and what is the current pass/fail status?
```

It will run `dotnet test` and summarize the results.

---

## Step 4: Key Keyboard Shortcuts

These work inside the Claude Code interactive session:

| Shortcut | What It Does |
|----------|-------------|
| `Tab` | Accept the current AI suggestion (inline auto-complete) |
| `Esc` | Cancel the current operation before it finishes |
| `Ctrl+C` | Interrupt Claude Code mid-response (hard stop) |
| `Ctrl+L` | Clear the screen (keeps conversation context) |
| `Shift+Tab` | Toggle Plan Mode -- Claude shows a plan before doing anything |
| `Ctrl+B` | Send current task to background, return to prompt |
| Up/Down arrows | Navigate command history |

**Plan Mode (`Shift+Tab`) is your best friend when starting out.** Enable it before
asking Claude to make code changes. Claude will show you exactly what files it intends
to edit and why -- you can review and approve before anything is touched. This is
equivalent to reviewing a diff before applying a patch.

---

## Step 5: Understanding the Permission System

Claude Code asks permission before taking actions that could be destructive or have
side effects. You will see prompts like:

```
Claude wants to run: dotnet ef migrations add AddEmployeeTable
[Allow] [Deny] [Always Allow] [Always Deny]
```

The four options:

- **Allow** -- run this command once, ask again next time
- **Deny** -- refuse this command, Claude will try another approach
- **Always Allow** -- add this to `settings.json`, never ask again for this pattern
- **Always Deny** -- block this command pattern permanently

Our `settings.json` already pre-approves common safe commands (`dotnet *`, `git *`,
`docker *`, etc.) so you will not be prompted for routine work. You will be asked
about anything that writes outside the project directory or uses elevated privileges.

To see what is pre-approved:

```bash
cat .claude/settings.json
```

The `allow` array lists patterns Claude can run without asking. The `deny` array is
a hard block -- for example, `Bash(rm -rf *)` and `Bash(sudo *)` are always blocked.

---

## Step 6: Install the Superpowers Plugin

The Superpowers plugin adds a structured workflow methodology on top of Claude Code.
It provides skills for brainstorming, planning, TDD, code review, and more.

Inside a Claude Code session:

```
> /plugins install superpowers@superpowers-marketplace
```

This adds skills like `superpowers:brainstorming`, `superpowers:writing-plans`, and
`superpowers:executing-plans` to your session. These are covered in depth in
Tutorial 03.

---

## Step 7: Set Up the Agentic Workflow System

The agentic workflow system (this repository) extends Claude Code with Streck-specific
agents, skills, rules, and templates.

### Clone and Set Up

```bash
git clone https://dev.azure.com/streck/tooling/_git/agentic-workflow
cd agentic-workflow
bash scripts/setup.sh
```

The setup script checks prerequisites and configures everything automatically.
Expected output at the end:

```
=========================================
  Setup Complete!
=========================================

Next steps:
  1. Install Vercel CLI: npm i -g vercel
  2. Configure MCP servers: bash scripts/install-mcp-servers.sh
  3. Start a Claude Code session in this directory
  4. Try: /status to see project status
```

If you see `ERROR: N required tools are missing`, install the listed tools and re-run.
Required tools: `git`, `node`, `npm`, `python`, `docker`. Optional: `dotnet`, `blender`.

---

## Step 8: Configure MCP Servers

MCP (Model Context Protocol) servers extend Claude Code with access to external
systems. Run the guided installation script to see the commands:

```bash
bash scripts/install-mcp-servers.sh
```

Then add each server to Claude Code. Run these from the agentic-workflow directory:

### Azure DevOps MCP

Gives Claude Code the ability to query work items, create PRs, and trigger pipelines.

```bash
# Prerequisites: Azure CLI with devops extension
az extension add --name azure-devops
az login
az devops configure --defaults organization=https://dev.azure.com/Streck project=InternalApps

# Add the MCP server
claude mcp add azure-devops -- npx -y @azure-devops/mcp Streck -d core work-items repositories pipelines wiki
```

Test it in a Claude Code session:

```
> List my active work items in ADO
```

### Obsidian MCP

Lets Claude Code read and write your Obsidian vault -- useful for PRDs, research
notes, and project knowledge.

```bash
# In Obsidian: Settings > Community Plugins > Local REST API
# Copy the API key shown there, then:
# Set this to the key shown in Obsidian > Settings > Community Plugins > Local REST API
export OBSIDIAN_API_KEY=<paste-key-from-obsidian-plugin>
claude mcp add obsidian -- npx -y obsidian-mcp-server
```

Test it:

```
> Search my Obsidian vault for notes about the Inventory project
```

### NotebookLM MCP

Gives Claude Code access to your Google NotebookLM notebooks for grounded,
citation-backed answers from uploaded documents.

```bash
claude mcp add notebooklm -- npx -y notebooklm-mcp@latest
```

Test it:

```
> Query the NotebookLM notebook "Streck API Specs" for the authentication requirements
```

### GitHub MCP (for open-source or GitHub-hosted work)

```bash
export GITHUB_TOKEN="<your-github-pat>"
claude mcp add github -- npx -y @modelcontextprotocol/server-github
```

### Verify All MCP Servers

```bash
claude mcp list
```

You should see all configured servers listed. Any server showing as "disconnected"
needs troubleshooting -- see Tutorial 04 for common fixes.

---

## Step 9: Quick Wins -- Try These First

Once you are in a Claude Code session inside a .NET project:

### `/status` -- See what is going on

```
> /status
```

Shows git status, last 5 commits, running Docker containers, and any failing tests.
Run this at the start of every session to orient yourself quickly.

### `/lint` -- Check code style

```
> /lint
```

Detects your tech stack and runs the right linter automatically:
- C# projects: `dotnet format --verify-no-changes`
- Python projects: `ruff check . && ruff format --check .`
- React projects: `npx eslint . && npx prettier --check .`

### `/test` -- Run the test suite

```
> /test
```

Runs your tests and summarizes results. If tests fail, Claude Code analyzes the
failures and suggests specific fixes with file paths and line numbers.

---

## Understanding What Happens Behind the Scenes

When you type a prompt, Claude Code:

1. **Reads context** -- `CLAUDE.md`, recent git log, relevant files in scope
2. **Plans** -- decides which tools to call (Read, Edit, Bash, Write, etc.)
3. **Executes** -- the Hook System intercepts tool calls:
   - `PreToolUse` hooks validate bash commands and enforce coding rules before execution
   - `PostToolUse` hooks log changes and validate output after execution
   - `Stop` hook runs the QA gate before ending the session
4. **Reports** -- summarizes what it did and what changed

The hook system in `hooks/` runs silently in the background. You do not need to think
about it -- it enforces Streck's coding standards automatically on every file write.

---

## Common First-Day Questions

**"How do I tell Claude Code to stop doing something?"**
Press `Ctrl+C` to interrupt. This is a hard stop. Use `Esc` to cancel more
gracefully if Claude is still thinking but has not started acting yet.

**"Claude Code edited the wrong file. How do I undo?"**
Run `git diff` to see what changed, then `git checkout -- <filename>` to revert a
specific file. Or just tell Claude Code: "That was wrong, please revert those changes."

**"How do I work on two things at once?"**
Use `Ctrl+B` to background the current task and start a new one. Claude Code will
notify you when the background task finishes.

**"The context is getting large and Claude Code seems confused."**
Type `/compact` to summarize the conversation so far and reduce context size. Or
`/clear` to start completely fresh (Claude Code forgets the conversation but the
files on disk are unchanged).

**"How do I reference a specific file in my question?"**
Use `@filename` syntax:

```
> @src/Features/Employee/EmployeeService.cs what does the GetByDepartment method do?
```

**"How do I run a shell command directly without asking Claude?"**
Use the `!` prefix inside the Claude Code prompt:

```
> !git log --oneline -10
```

---

## Next Steps

- **Tutorial 01**: Building a new C# app end-to-end from a PRD document
- **Tutorial 02**: Adding a feature to an existing app using the agentic workflow
- **Tutorial 03**: Complete reference of all Claude Code capabilities
- **Tutorial 04**: Using MCP integrations (ADO, Obsidian, NotebookLM) in daily development
