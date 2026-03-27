# Claude Agent SDK & Anthropic API: Comprehensive Research

## Table of Contents

1. [Claude Agent SDK (claude-agent-sdk)](#1-claude-agent-sdk)
2. [Anthropic API Capabilities](#2-anthropic-api-capabilities)
3. [Meta-Prompting & Agent-to-Agent Patterns](#3-meta-prompting--agent-to-agent-patterns)
4. [Claude Code Specific Features](#4-claude-code-specific-features)
5. [Production Patterns](#5-production-patterns)

---

## 1. Claude Agent SDK

The Claude Agent SDK provides a higher-level interface for building AI agents with built-in tools, safety features, and agentic capabilities. It wraps Claude Code's capabilities for programmatic use.

### Installation

**Python:**
```bash
pip install claude-agent-sdk
```
Requires Python 3.10+. The Claude Code CLI is automatically bundled -- no separate installation required.

**TypeScript:**
```bash
npm install @anthropic-ai/claude-agent-sdk
```

### 1.1 Core API: `query()` -- Simple One-Shot Usage

The simplest way to run an agent. Returns an async iterator of messages.

**Python:**
```python
import anyio
from claude_agent_sdk import query, ClaudeAgentOptions, ResultMessage

async def main():
    async for message in query(
        prompt="Explain this codebase",
        options=ClaudeAgentOptions(
            cwd="/path/to/project",
            allowed_tools=["Read", "Glob", "Grep"],
            max_turns=20,
            max_budget_usd=1.0
        )
    ):
        if isinstance(message, ResultMessage):
            print(message.result)

anyio.run(main)
```

**TypeScript:**
```typescript
import { query } from "@anthropic-ai/claude-agent-sdk";

for await (const message of query({
  prompt: "Explain this codebase",
  options: {
    cwd: "/path/to/project",
    allowedTools: ["Read", "Glob", "Grep"],
    maxTurns: 20,
    maxBudgetUsd: 1.0,
  },
})) {
  if ("result" in message) {
    console.log(message.result);
  }
}
```

### 1.2 `ClaudeSDKClient` -- Full Control (Python)

Provides full control over the agent lifecycle. Required for custom tools via SDK MCP servers.

```python
import anyio
from claude_agent_sdk import ClaudeSDKClient, ClaudeAgentOptions, AssistantMessage, TextBlock

async def main():
    options = ClaudeAgentOptions(allowed_tools=["Read", "Glob", "Grep"])
    async with ClaudeSDKClient(options=options) as client:
        await client.query("Explain this codebase")
        async for message in client.receive_response():
            if isinstance(message, AssistantMessage):
                for block in message.content:
                    if isinstance(block, TextBlock):
                        print(block.text)

anyio.run(main)
```

Supports:
- Context manager (`async with`) for automatic resource cleanup
- `client.query(prompt)` to send prompts
- `receive_response()` for streaming messages
- `interrupt()` to stop execution mid-task
- Required for custom tools (via SDK MCP servers)

### 1.3 Configuration Options

```python
ClaudeAgentOptions(
    cwd="/path/to/project",            # Working directory
    allowed_tools=["Read", "Edit"],    # Auto-approved tools
    disallowed_tools=["Bash"],         # Blocked tools
    permission_mode="acceptEdits",     # Permission handling
    system_prompt="You are a ...",     # Custom system prompt
    max_turns=20,                      # Max agent turns
    max_budget_usd=2.0,               # Cost cap in USD
    model="claude-opus-4-6",           # Model selection
    mcp_servers={...},                 # MCP server configs
    hooks={...},                       # Event hooks
    agents={...},                      # Subagent definitions
    output_format={...},               # Structured output schema
    thinking={"type": "adaptive"},     # Thinking control
    betas=["context-1m-2025-08-07"],   # Beta features
    setting_sources=["project"],       # Load CLAUDE.md files
    env={"KEY": "value"},             # Environment variables
    cli_path="/path/to/claude",        # Custom CLI path
)
```

### 1.4 Built-in Tools

| Tool            | Description                           |
|-----------------|---------------------------------------|
| Read            | Read files in the workspace           |
| Write           | Create new files                      |
| Edit            | Make precise edits to existing files  |
| Bash            | Execute shell commands                |
| Glob            | Find files by pattern                 |
| Grep            | Search files by content               |
| WebSearch       | Search the web                        |
| WebFetch        | Fetch and analyze web pages           |
| AskUserQuestion | Ask user clarifying questions         |
| Agent           | Spawn subagents                       |

### 1.5 Custom Tools via MCP Servers

Custom tools require an MCP server. Use `ClaudeSDKClient` for in-process tools.

**Python:**
```python
from claude_agent_sdk import (
    tool, create_sdk_mcp_server, ClaudeSDKClient, ClaudeAgentOptions,
    AssistantMessage, TextBlock,
)

@tool("get_weather", "Get weather for a location", {"location": str})
async def get_weather(args):
    location = args["location"]
    return {"content": [{"type": "text", "text": f"72F and sunny in {location}"}]}

server = create_sdk_mcp_server("weather-tools", tools=[get_weather])

async def main():
    options = ClaudeAgentOptions(mcp_servers={"weather": server})
    async with ClaudeSDKClient(options=options) as client:
        await client.query("What's the weather in Paris?")
        async for message in client.receive_response():
            if isinstance(message, AssistantMessage):
                for block in message.content:
                    if isinstance(block, TextBlock):
                        print(block.text)
```

**TypeScript:**
```typescript
import { query, tool, createSdkMcpServer } from "@anthropic-ai/claude-agent-sdk";
import { z } from "zod";

const myTool = tool("get_weather", "Get weather", { location: z.string() }, async (args) => {
  return { content: [{ type: "text", text: `72F in ${args.location}` }] };
});

const server = createSdkMcpServer({ name: "weather", tools: [myTool] });

for await (const message of query({
  prompt: "Weather in Paris?",
  options: { mcpServers: { weather: server } },
})) {
  if ("result" in message) console.log(message.result);
}
```

### 1.6 Hooks System

Hooks provide deterministic processing and automated feedback at specific agent loop points.

```python
from claude_agent_sdk import query, ClaudeAgentOptions, HookMatcher, ResultMessage

async def log_file_change(input_data, tool_use_id, context):
    file_path = input_data.get('tool_input', {}).get('file_path', 'unknown')
    print(f"Modified: {file_path}")
    return {}

async for message in query(
    prompt="Refactor utils.py",
    options=ClaudeAgentOptions(
        permission_mode="acceptEdits",
        hooks={
            "PostToolUse": [HookMatcher(matcher="Edit|Write", hooks=[log_file_change])]
        }
    )
):
    if isinstance(message, ResultMessage):
        print(message.result)
```

**Available Hook Events:**
- `PreToolUse` -- Before tool execution (can deny/modify)
- `PostToolUse` -- After successful tool execution
- `PostToolUseFailure` -- After failed tool execution
- `UserPromptSubmit` -- When user submits a prompt
- `Stop` / `SubagentStop` -- When agent/subagent stops
- `SubagentStart` -- When subagent spawns
- `PreCompact` -- Before context compaction
- `Notification` -- General notifications
- `PermissionRequest` -- Permission checks

Hook callbacks for tool-lifecycle events include `agent_id` and `agent_type` fields for identifying which agent triggered the call.

### 1.7 Subagents

Define specialized agents that the main agent can spawn:

```python
from claude_agent_sdk import query, ClaudeAgentOptions, AgentDefinition, ResultMessage

async for message in query(
    prompt="Use code-reviewer to review this codebase",
    options=ClaudeAgentOptions(
        allowed_tools=["Read", "Glob", "Grep", "Agent"],
        agents={
            "code-reviewer": AgentDefinition(
                description="Expert code reviewer for quality and security.",
                prompt="Analyze code quality and suggest improvements.",
                tools=["Read", "Glob", "Grep"]
            )
        }
    )
):
    if isinstance(message, ResultMessage):
        print(message.result)
```

### 1.8 Session Management

**Session Resumption:**
```python
from claude_agent_sdk import query, ClaudeAgentOptions, ResultMessage, SystemMessage

session_id = None

# First query: capture session ID
async for message in query(
    prompt="Read the auth module",
    options=ClaudeAgentOptions(allowed_tools=["Read", "Glob"])
):
    if isinstance(message, SystemMessage) and message.subtype == "init":
        session_id = message.data.get("session_id")

# Resume with full context
async for message in query(
    prompt="Now find all places that call it",
    options=ClaudeAgentOptions(resume=session_id)
):
    if isinstance(message, ResultMessage):
        print(message.result)
```

**Session History:**
```python
from claude_agent_sdk import list_sessions, get_session_messages, rename_session, tag_session

# List sessions (sync)
sessions = list_sessions()

# Get messages (sync)
messages = get_session_messages(session_id="...")

# Mutations (sync)
rename_session(session_id="...", title="My session")
tag_session(session_id="...", tag="experiment")
```

**TypeScript also supports `forkSession()`** for branching conversations.

### 1.9 Message Types

```python
from claude_agent_sdk import (
    ResultMessage,      # Final agent output (.result, .stop_reason)
    AssistantMessage,   # Claude's response (.content, .usage)
    SystemMessage,      # System events (.subtype, .data)
    UserMessage,        # User input
    RateLimitEvent,     # Rate limit transitions
    TaskStartedMessage,    # Subagent task registered
    TaskProgressMessage,   # Real-time progress with usage metrics
    TaskNotificationMessage # Task completion
)
```

### 1.10 Error Handling

```python
from claude_agent_sdk import (
    query, ClaudeAgentOptions,
    CLINotFoundError,      # Claude Code CLI not found
    CLIConnectionError,    # Connection failure
    ProcessError,          # Process execution failed (has .exit_code)
    CLIJSONDecodeError,    # JSON parsing failure
    ResultMessage,
)

try:
    async for message in query(prompt="...", options=ClaudeAgentOptions()):
        if isinstance(message, ResultMessage):
            print(message.result)
except CLINotFoundError:
    print("Claude Code CLI not found")
except CLIConnectionError as e:
    print(f"Connection error: {e}")
except ProcessError as e:
    print(f"Process error (exit {e.exit_code}): {e}")
```

### 1.11 MCP Server Management at Runtime

```python
async with ClaudeSDKClient(options=options) as client:
    await client.reconnect_mcp_server("my-server")
    await client.toggle_mcp_server("my-server", enabled=False)
    status = await client.get_mcp_status()
```

---

## 2. Anthropic API Capabilities

The core Claude API is accessed via `POST /v1/messages`. All features -- tools, structured outputs, thinking -- are parameters of this single endpoint.

### 2.1 Tool Use / Function Calling

**Defining tools:**
```python
import anthropic

client = anthropic.Anthropic()

tools = [{
    "name": "get_weather",
    "description": "Get current weather for a location",
    "input_schema": {
        "type": "object",
        "properties": {
            "location": {"type": "string", "description": "City name"},
            "unit": {"type": "string", "enum": ["celsius", "fahrenheit"]}
        },
        "required": ["location"]
    }
}]
```

**Tool Runner (recommended, beta) -- automatic agentic loop:**
```python
from anthropic import beta_tool

@beta_tool
def get_weather(location: str, unit: str = "celsius") -> str:
    """Get current weather for a location.

    Args:
        location: City and state, e.g., San Francisco, CA.
        unit: Temperature unit.
    """
    return f"72F and sunny in {location}"

runner = client.beta.messages.tool_runner(
    model="claude-opus-4-6",
    max_tokens=16000,
    tools=[get_weather],
    messages=[{"role": "user", "content": "Weather in Paris?"}],
)

for message in runner:
    print(message)
```

**TypeScript Tool Runner:**
```typescript
import Anthropic from "@anthropic-ai/sdk";
import { betaZodTool } from "@anthropic-ai/sdk/helpers/beta/zod";
import { z } from "zod";

const client = new Anthropic();

const getWeather = betaZodTool({
  name: "get_weather",
  description: "Get current weather for a location",
  inputSchema: z.object({
    location: z.string().describe("City and state"),
  }),
  run: async ({ location }) => `72F and sunny in ${location}`,
});

const finalMessage = await client.beta.messages.toolRunner({
  model: "claude-opus-4-6",
  max_tokens: 16000,
  tools: [getWeather],
  messages: [{ role: "user", content: "Weather in Paris?" }],
});
```

**Manual Agentic Loop (for fine-grained control):**
```python
messages = [{"role": "user", "content": user_input}]

while True:
    response = client.messages.create(
        model="claude-opus-4-6",
        max_tokens=16000,
        tools=tools,
        messages=messages
    )

    if response.stop_reason == "end_turn":
        break

    if response.stop_reason == "pause_turn":
        # Server-side tool hit iteration limit; re-send to continue
        messages = [
            {"role": "user", "content": user_input},
            {"role": "assistant", "content": response.content},
        ]
        continue

    tool_use_blocks = [b for b in response.content if b.type == "tool_use"]
    messages.append({"role": "assistant", "content": response.content})

    tool_results = []
    for tool in tool_use_blocks:
        result = execute_tool(tool.name, tool.input)
        tool_results.append({
            "type": "tool_result",
            "tool_use_id": tool.id,
            "content": result
        })
    messages.append({"role": "user", "content": tool_results})

final_text = next(b.text for b in response.content if b.type == "text")
```

**Tool Choice:**
```python
tool_choice={"type": "auto"}                             # Claude decides (default)
tool_choice={"type": "any"}                              # Must use at least one tool
tool_choice={"type": "tool", "name": "get_weather"}      # Must use specific tool
tool_choice={"type": "none"}                             # Cannot use tools
# Add "disable_parallel_tool_use": true to force single tool per response
```

### 2.2 Server-Side Tools

Anthropic-hosted tools that run on Anthropic's infrastructure:

```python
response = client.messages.create(
    model="claude-opus-4-6",
    max_tokens=16000,
    tools=[
        {"type": "web_search_20260209", "name": "web_search"},
        {"type": "web_fetch_20260209", "name": "web_fetch"},
        {"type": "code_execution_20260120", "name": "code_execution"},
        {"type": "bash_20250124", "name": "bash"},
        {"type": "text_editor_20250728", "name": "str_replace_based_edit_tool"},
        {"type": "memory_20250818", "name": "memory"},
    ],
    messages=[{"role": "user", "content": "Analyze this data..."}]
)
```

### 2.3 Structured Outputs

**With Pydantic (Python, recommended):**
```python
from pydantic import BaseModel
from typing import List

class ContactInfo(BaseModel):
    name: str
    email: str
    plan: str
    interests: List[str]

response = client.messages.parse(
    model="claude-opus-4-6",
    max_tokens=16000,
    messages=[{"role": "user", "content": "Extract: Jane (jane@co.com), Enterprise, APIs"}],
    output_format=ContactInfo,
)
contact = response.parsed_output  # Validated ContactInfo instance
```

**With Zod (TypeScript, recommended):**
```typescript
import { z } from "zod";
import { zodOutputFormat } from "@anthropic-ai/sdk/helpers/zod";

const Schema = z.object({ name: z.string(), email: z.string() });

const response = await client.messages.parse({
  model: "claude-opus-4-6",
  max_tokens: 16000,
  messages: [{ role: "user", content: "Extract: Jane (jane@co.com)" }],
  output_config: { format: zodOutputFormat(Schema) },
});
console.log(response.parsed_output!.name);
```

**Raw JSON Schema:**
```python
response = client.messages.create(
    model="claude-opus-4-6",
    max_tokens=16000,
    messages=[...],
    output_config={
        "format": {
            "type": "json_schema",
            "schema": {
                "type": "object",
                "properties": {"name": {"type": "string"}},
                "required": ["name"],
                "additionalProperties": False
            }
        }
    }
)
```

**Strict Tool Use** (guarantees parameter conformance):
```python
tools=[{
    "name": "book_flight",
    "description": "Book a flight",
    "strict": True,  # Guarantees schema conformance
    "input_schema": {
        "type": "object",
        "properties": {"destination": {"type": "string"}},
        "required": ["destination"],
        "additionalProperties": False
    }
}]
```

### 2.4 System Prompts Best Practices

```python
response = client.messages.create(
    model="claude-opus-4-6",
    max_tokens=16000,
    system="You are a helpful coding assistant. Always provide Python examples.",
    messages=[{"role": "user", "content": "How do I read JSON?"}]
)
```

**Best practices (from Anthropic's context engineering guide):**
- Find the "right altitude" -- specific enough to guide, flexible enough for heuristics
- Organize into sections with XML tags or Markdown headers
- Keep system prompts frozen for prompt caching (no timestamps, UUIDs, etc.)
- Put volatile content in messages, not system prompt
- Use deterministic serialization (`sort_keys=True`)

### 2.5 Extended Thinking / Chain of Thought

**Adaptive thinking (recommended for Claude 4.6):**
```python
response = client.messages.create(
    model="claude-opus-4-6",
    max_tokens=16000,
    thinking={"type": "adaptive"},              # Claude decides when/how much to think
    output_config={"effort": "high"},           # low | medium | high | max
    messages=[{"role": "user", "content": "Solve this step by step..."}]
)

for block in response.content:
    if block.type == "thinking":
        print(f"Thinking: {block.thinking}")
    elif block.type == "text":
        print(f"Response: {block.text}")
```

**Effort levels** (nested under `output_config`):
- `low` -- Minimal thinking, good for subagents and simple tasks
- `medium` -- Moderate thinking
- `high` -- Default, deep reasoning
- `max` -- Deepest reasoning (Opus 4.6 only)

**Note:** `budget_tokens` is deprecated on Opus 4.6 and Sonnet 4.6. Use adaptive thinking instead.

### 2.6 Computer Use

Beta feature enabling Claude to interact with desktop environments (screenshots + mouse/keyboard).

```python
response = client.beta.messages.create(
    model="claude-opus-4-6",
    max_tokens=1024,
    tools=[
        {
            "type": "computer_20251124",
            "name": "computer",
            "display_width_px": 1024,
            "display_height_px": 768,
            "display_number": 1,
        },
        {"type": "text_editor_20250728", "name": "str_replace_based_edit_tool"},
        {"type": "bash_20250124", "name": "bash"},
    ],
    messages=[{"role": "user", "content": "Save a picture of a cat to my desktop."}],
    betas=["computer-use-2025-11-24"],
)
```

**Available actions:**
- `screenshot` -- Capture the display
- `left_click`, `right_click`, `middle_click`, `double_click`, `triple_click` -- Mouse clicks
- `type` -- Type text
- `key` -- Press key combos (e.g., "ctrl+s")
- `mouse_move` -- Move cursor
- `scroll` -- Scroll with direction and amount
- `left_click_drag` -- Drag between coordinates
- `zoom` -- View a region at full resolution (Opus 4.6/Sonnet 4.6)
- `wait` -- Pause between actions
- `hold_key` -- Hold a key for a duration

### 2.7 Multi-Turn Conversation Management

The API is stateless -- send full conversation history each time:

```python
class ConversationManager:
    def __init__(self, client, model, system=None):
        self.client = client
        self.model = model
        self.system = system
        self.messages = []

    def send(self, user_message, **kwargs):
        self.messages.append({"role": "user", "content": user_message})
        response = self.client.messages.create(
            model=self.model,
            max_tokens=kwargs.get("max_tokens", 16000),
            system=self.system,
            messages=self.messages,
            **kwargs
        )
        text = next((b.text for b in response.content if b.type == "text"), "")
        self.messages.append({"role": "assistant", "content": text})
        return text
```

**Compaction (beta)** for long conversations approaching 200K window:
```python
response = client.beta.messages.create(
    betas=["compact-2026-01-12"],
    model="claude-opus-4-6",
    max_tokens=16000,
    messages=messages,
    context_management={
        "edits": [{"type": "compact_20260112"}]
    }
)
# CRITICAL: Append response.content (not just text) to preserve compaction blocks
messages.append({"role": "assistant", "content": response.content})
```

### 2.8 Token Management and Context Windows

| Model             | Context Window       | Max Output |
|-------------------|---------------------|------------|
| Claude Opus 4.6   | 200K (1M beta)      | 128K       |
| Claude Sonnet 4.6 | 200K (1M beta)      | 64K        |
| Claude Haiku 4.5  | 200K                | 64K        |

**Token Counting:**
```python
count = client.messages.count_tokens(
    model="claude-opus-4-6",
    messages=messages,
    system=system
)
print(f"Input tokens: {count.input_tokens}")
```

**Prompt Caching** (up to 90% cost reduction):
```python
response = client.messages.create(
    model="claude-opus-4-6",
    max_tokens=16000,
    cache_control={"type": "ephemeral"},      # Auto-cache last cacheable block
    system="Large shared context...",
    messages=[{"role": "user", "content": "Question"}]
)
# Verify: response.usage.cache_read_input_tokens > 0
```

**1M Context Window (beta):**
```python
response = client.messages.create(
    model="claude-opus-4-6",
    max_tokens=16000,
    extra_headers={"anthropic-beta": "context-1m-2025-08-07"},
    messages=[...]
)
```

### 2.9 Streaming

```python
with client.messages.stream(
    model="claude-opus-4-6",
    max_tokens=64000,
    messages=[{"role": "user", "content": "Write a story"}]
) as stream:
    for text in stream.text_stream:
        print(text, end="", flush=True)

    final_message = stream.get_final_message()
    print(f"\nTokens: {final_message.usage.output_tokens}")
```

### 2.10 Batch Processing (50% cost reduction)

```python
from anthropic.types.message_create_params import MessageCreateParamsNonStreaming
from anthropic.types.messages.batch_create_params import Request

batch = client.messages.batches.create(
    requests=[
        Request(
            custom_id=f"item-{i}",
            params=MessageCreateParamsNonStreaming(
                model="claude-opus-4-6",
                max_tokens=16000,
                messages=[{"role": "user", "content": question}]
            )
        )
        for i, question in enumerate(questions)
    ]
)
```

### 2.11 Files API (Beta)

```python
uploaded = client.beta.files.upload(
    file=("report.pdf", open("report.pdf", "rb"), "application/pdf"),
)

response = client.beta.messages.create(
    model="claude-opus-4-6",
    max_tokens=16000,
    messages=[{
        "role": "user",
        "content": [
            {"type": "text", "text": "Summarize this."},
            {"type": "document", "source": {"type": "file", "file_id": uploaded.id}}
        ]
    }],
    betas=["files-api-2025-04-14"],
)
```

### 2.12 Programmatic Model Discovery

```python
model = client.models.retrieve("claude-opus-4-6")
print(model.display_name)         # "Claude Opus 4.6"
print(model.max_input_tokens)     # context window
print(model.max_tokens)           # max output

# Filter by capability
capable_models = [
    m for m in client.models.list()
    if m.capabilities["thinking"]["types"]["adaptive"]["supported"]
    and m.max_input_tokens >= 200_000
]
```

---

## 3. Meta-Prompting & Agent-to-Agent Patterns

### 3.1 Anthropic's Composable Agent Patterns

From Anthropic's "Building Effective Agents" research, the most successful implementations use simple, composable patterns:

#### Pattern 1: Prompt Chaining
Sequential steps where each LLM call processes prior output.
- When to use: Tasks cleanly separable into fixed subtasks
- Example: Generate marketing copy -> translate -> validate

#### Pattern 2: Routing
Classify inputs and direct to specialized processes.
- When to use: Complex tasks with distinct categories
- Example: Route simple questions to Haiku, complex to Opus

#### Pattern 3: Parallelization
Run multiple LLM operations simultaneously.
- **Sectioning**: Break independent subtasks (guardrails + processing)
- **Voting**: Same task multiple times for diverse outputs

#### Pattern 4: Orchestrator-Workers
Central LLM dynamically decomposes tasks and delegates.
- When to use: Subtasks cannot be predicted in advance
- Example: Multi-file code changes, multi-source research

#### Pattern 5: Evaluator-Optimizer
One LLM generates; another evaluates in iterative loops.
- When to use: Clear evaluation criteria and iterative refinement adds value

### 3.2 Meta-Prompting: Claude Generating Prompts for Claude

Meta-prompting involves having one Claude instance generate optimized prompts for other instances. Implementation pattern:

```python
# Orchestrator generates a specialized prompt
orchestrator_response = client.messages.create(
    model="claude-opus-4-6",
    max_tokens=16000,
    system="""You are a prompt engineer. Generate optimized system prompts
for specialist agents. Return JSON with: system_prompt, tools_needed, and
expected_output_format.""",
    messages=[{
        "role": "user",
        "content": "Create a prompt for an agent that reviews Python code for security vulnerabilities."
    }]
)

# Parse the generated prompt
import json
spec = json.loads(orchestrator_response.content[0].text)

# Use the generated prompt for the specialist agent
specialist_response = client.messages.create(
    model="claude-sonnet-4-6",
    max_tokens=16000,
    system=spec["system_prompt"],
    messages=[{"role": "user", "content": code_to_review}]
)
```

### 3.3 Agent-to-Agent Communication via Agent SDK

```python
from claude_agent_sdk import query, ClaudeAgentOptions, AgentDefinition, ResultMessage

async for message in query(
    prompt="Coordinate the following: 1) Have the researcher find security issues, 2) Have the fixer propose patches",
    options=ClaudeAgentOptions(
        allowed_tools=["Read", "Glob", "Grep", "Edit", "Agent"],
        agents={
            "researcher": AgentDefinition(
                description="Security researcher that finds vulnerabilities.",
                prompt="Find security vulnerabilities in the codebase. Report each with file, line, severity, and description.",
                tools=["Read", "Glob", "Grep"]
            ),
            "fixer": AgentDefinition(
                description="Security fixer that patches vulnerabilities.",
                prompt="Given a vulnerability report, implement fixes. Be conservative and maintain functionality.",
                tools=["Read", "Edit", "Glob", "Grep"]
            )
        }
    )
):
    if isinstance(message, ResultMessage):
        print(message.result)
```

### 3.4 Hierarchical Agent Architecture

The sub-agent pattern from Anthropic's context engineering guide:

```
Lead Agent (Opus 4.6, high effort)
  |
  +-- Sub-Agent A: Code Analysis (Sonnet 4.6, low effort)
  |     Returns 1,000-2,000 token summary
  |
  +-- Sub-Agent B: Test Writing (Sonnet 4.6, medium effort)
  |     Returns test file contents
  |
  +-- Sub-Agent C: Documentation (Haiku 4.5, low effort)
        Returns doc updates
```

Key principles:
- Sub-agents get clean context windows focused on their task
- They return condensed summaries (not full exploration data)
- Lead agent focuses on synthesis and coordination
- Use lower-cost models for sub-agents (`effort: "low"`)

### 3.5 Progressive Disclosure Pattern

Rather than pre-loading all context, agents incrementally discover relevant information:

```python
# Main agent has lightweight tools for discovery
options = ClaudeAgentOptions(
    system_prompt="""You are a lead engineer. Use sub-agents for deep analysis.
    Start by understanding the project structure, then delegate specific analysis
    tasks to specialists. Each specialist should return a concise summary.""",
    allowed_tools=["Read", "Glob", "Grep", "Agent"],
    agents={
        "deep-analyzer": AgentDefinition(
            description="Deep code analyzer for specific files/modules.",
            prompt="Analyze the given code in detail. Return a structured summary.",
            tools=["Read", "Grep"]
        )
    }
)
```

---

## 4. Claude Code Specific Features

### 4.1 The Agent Tool (Subagent Spawning)

The `Agent` tool in Claude Code spawns subagents with isolated context. Each subagent:
- Gets its own clean context window
- Has its own set of allowed tools
- Returns a condensed result to the parent agent
- Can be configured with a custom prompt and model

### 4.2 Permission Modes

| Mode                  | Behavior                                                   |
|-----------------------|------------------------------------------------------------|
| `default`             | Prompts for dangerous operations                           |
| `plan`                | Planning only, no execution                                |
| `acceptEdits`         | Auto-accepts file edits, prompts for other dangerous ops   |
| `dontAsk`             | Does not prompt -- denies anything not pre-approved        |
| `bypassPermissions`   | Skips all prompts (requires `allowDangerouslySkipPermissions: true`) |

The `allowed_tools` list acts as a permission allowlist: listed tools are auto-approved, unlisted tools fall through to the `permission_mode` for handling.

### 4.3 Model Selection for Subagents

Different models for different roles:

```python
# Main orchestrator: most capable model
options = ClaudeAgentOptions(
    model="claude-opus-4-6",
    thinking={"type": "adaptive"},
    agents={
        # Sub-agent: fast, cost-effective
        "classifier": AgentDefinition(
            description="Quick classification agent.",
            prompt="Classify the input.",
            tools=["Read"],
            # Model inherited from parent or can be overridden
        ),
    }
)
```

| Model             | Cost (input/output per 1M) | Best For                        |
|-------------------|----------------------------|---------------------------------|
| claude-opus-4-6   | $5.00 / $25.00             | Lead agent, complex reasoning   |
| claude-sonnet-4-6 | $3.00 / $15.00             | Balanced speed + intelligence   |
| claude-haiku-4-5  | $1.00 / $5.00              | Simple tasks, classification    |

### 4.4 Structured Output from Agents

```python
options = ClaudeAgentOptions(
    output_format={
        "type": "json_schema",
        "schema": {
            "type": "object",
            "properties": {
                "summary": {"type": "string"},
                "files_changed": {"type": "array", "items": {"type": "string"}},
                "risk_level": {"type": "string", "enum": ["low", "medium", "high"]}
            },
            "required": ["summary", "files_changed", "risk_level"]
        }
    }
)
```

### 4.5 MCP Server Integration

External MCP servers for extending capabilities:

```python
options = ClaudeAgentOptions(
    mcp_servers={
        # Stdio-based MCP server
        "playwright": {
            "command": "npx",
            "args": ["@playwright/mcp@latest"]
        },
        # Database access
        "postgres": {
            "command": "npx",
            "args": ["-y", "@modelcontextprotocol/server-postgres"],
            "env": {"DATABASE_URL": os.environ["DATABASE_URL"]}
        },
        # In-process SDK MCP server (custom tools)
        "custom": create_sdk_mcp_server("custom", tools=[my_tool])
    }
)
```

### 4.6 Usage Tracking

```python
from claude_agent_sdk import query, ClaudeAgentOptions, AssistantMessage

async for message in query(prompt="...", options=ClaudeAgentOptions()):
    if isinstance(message, AssistantMessage) and message.usage:
        print(f"Input: {message.usage['input_tokens']}")
        print(f"Output: {message.usage['output_tokens']}")
```

---

## 5. Production Patterns

### 5.1 Building Reliable Agentic Loops

**From Anthropic's research, three foundational principles:**

1. **Simplicity** -- Start with the simplest pattern that works. Single API calls handle most use cases. Only add agents when genuinely needed.

2. **Transparency** -- Show planning steps explicitly. Use thinking for reasoning visibility.

3. **Tool Documentation** -- Craft the agent-computer interface (ACI) thoroughly. Anthropic reports spending more time optimizing tools than the overall prompt for SWE-bench.

**The Decision Framework:**
```
Does Claude need to discover and access files/web/shell itself?
  Yes -> Agent SDK (built-in tools)
  No -> Does it need multiple steps with your own tools?
    Yes -> Claude API with tool use (manual or tool runner)
    No -> Single API call
```

### 5.2 Error Handling and Retry Strategies

**SDK built-in retries:**
```python
# The Anthropic SDK automatically retries 429 and 5xx errors
# Default: max_retries=2 with exponential backoff
client = anthropic.Anthropic(max_retries=5)
```

**Custom retry with exponential backoff:**
```python
import time, random, anthropic

def call_with_retry(client, max_retries=5, base_delay=1.0, max_delay=60.0, **kwargs):
    last_exception = None
    for attempt in range(max_retries):
        try:
            return client.messages.create(**kwargs)
        except anthropic.RateLimitError as e:
            last_exception = e
        except anthropic.APIStatusError as e:
            if e.status_code >= 500:
                last_exception = e
            else:
                raise  # Client errors should not be retried
        delay = min(base_delay * (2 ** attempt) + random.uniform(0, 1), max_delay)
        time.sleep(delay)
    raise last_exception
```

**Agent SDK error recovery:**
```python
try:
    async for message in query(
        prompt="Fix the failing tests",
        options=ClaudeAgentOptions(
            allowed_tools=["Read", "Edit", "Bash"],
            max_turns=10,
            max_budget_usd=2.0
        )
    ):
        if isinstance(message, ResultMessage):
            print(message.result)
except CLINotFoundError:
    print("CLI not found")
except CLIConnectionError as e:
    print(f"Connection: {e}")
except ProcessError as e:
    print(f"Process (exit {e.exit_code}): {e}")
```

**Error codes reference:**

| Code | Type                    | Retryable | Cause                           |
|------|-------------------------|-----------|----------------------------------|
| 400  | `invalid_request_error` | No        | Bad request format               |
| 401  | `authentication_error`  | No        | Invalid API key                  |
| 403  | `permission_error`      | No        | Lacks permission                 |
| 404  | `not_found_error`       | No        | Invalid model/endpoint           |
| 429  | `rate_limit_error`      | Yes       | Rate limited (auto-retried)      |
| 500  | `api_error`             | Yes       | Server issue (auto-retried)      |
| 529  | `overloaded_error`      | Yes       | Temporarily overloaded           |

### 5.3 Logging and Observability

**Track costs per turn:**
```python
total_input = 0
total_output = 0
total_cache_read = 0

async for message in query(prompt="...", options=options):
    if isinstance(message, AssistantMessage) and message.usage:
        total_input += message.usage.get("input_tokens", 0)
        total_output += message.usage.get("output_tokens", 0)
        total_cache_read += message.usage.get("cache_read_input_tokens", 0)

cost = (total_input * 5.0 / 1_000_000) + (total_output * 25.0 / 1_000_000)
print(f"Total cost: ${cost:.4f}")
```

**Rate limit monitoring:**
```python
from claude_agent_sdk import RateLimitEvent

async for message in query(prompt="...", options=options):
    if isinstance(message, RateLimitEvent):
        print(f"Rate limit: {message.rate_limit_info.status}")
        if message.rate_limit_info.resets_at:
            print(f"Resets at: {message.rate_limit_info.resets_at}")
```

**Hook-based audit logging:**
```python
from datetime import datetime

async def audit_tool_use(input_data, tool_use_id, context):
    tool_name = input_data.get("tool_name", "unknown")
    agent_id = input_data.get("agent_id", "main")
    with open("./agent-audit.log", "a") as f:
        f.write(f"{datetime.now().isoformat()} | agent={agent_id} | tool={tool_name} | id={tool_use_id}\n")
    return {}

options = ClaudeAgentOptions(
    hooks={
        "PostToolUse": [HookMatcher(matcher=".*", hooks=[audit_tool_use])],
        "PostToolUseFailure": [HookMatcher(matcher=".*", hooks=[audit_tool_use])],
    }
)
```

### 5.4 Cost Management

**Strategy 1: Budget caps**
```python
options = ClaudeAgentOptions(
    max_budget_usd=5.0,   # Hard cap per query
    max_turns=30,          # Prevent runaway agents
)
```

**Strategy 2: Model tiering**
```python
# Expensive operations: Opus for orchestration
# Cheap operations: Haiku for classification, Sonnet for implementation
# Use effort parameter for cost-quality tradeoffs:
#   effort: "low"  -> fast, cheap subagent work
#   effort: "high" -> deep reasoning for lead agent
```

**Strategy 3: Prompt caching (up to 90% savings)**
```python
# Cache large system prompts and tool definitions
# Writes cost 1.25x, reads cost 0.1x
# Break-even after 2 requests within TTL (5min default, 1h optional)
response = client.messages.create(
    model="claude-opus-4-6",
    max_tokens=16000,
    cache_control={"type": "ephemeral", "ttl": "1h"},
    system=large_system_prompt,
    messages=[...]
)
```

**Strategy 4: Batch processing (50% off)**
```python
# Non-latency-sensitive work at half price
batch = client.messages.batches.create(requests=[...])
```

**Strategy 5: Token counting before expensive calls**
```python
count = client.messages.count_tokens(
    model="claude-opus-4-6",
    messages=messages,
    system=system
)
estimated_cost = count.input_tokens * 5.0 / 1_000_000
if estimated_cost > threshold:
    # Truncate, summarize, or warn user
    pass
```

### 5.5 The Two-Agent Pattern for Long-Running Tasks

From Anthropic's harness guide for multi-session work:

1. **Initializer Agent** (runs once):
   - Creates setup scripts, progress logs, feature definitions
   - Establishes structured JSON feature list with pass/fail status

2. **Coding Agent** (runs repeatedly):
   - Reads progress log and git history at start
   - Implements one feature per session
   - Commits with descriptive messages
   - Runs end-to-end verification before declaring completion

**Session startup sequence:**
1. Verify working directory
2. Review progress logs and git history
3. Read feature requirements
4. Start development environment
5. Run baseline tests
6. Begin feature implementation

### 5.6 Context Engineering for Production

**Key principles from Anthropic's context engineering guide:**

1. **Minimal high-signal tokens** -- Find the smallest set that maximizes desired outcomes
2. **Progressive disclosure** -- Use lightweight identifiers; retrieve details just-in-time
3. **Hybrid approach** -- Upfront retrieval for speed + autonomous exploration at agent's discretion
4. **Compaction** for long-running conversations
5. **Structured note-taking** -- Agents write persistent notes outside the context window
6. **Sub-agent architectures** -- Isolated context windows returning condensed summaries

**The attention budget problem:** As token count increases, model recall accuracy decreases. Every token competes for attention. Stuffing too much history degrades reasoning about what matters.

---

## Appendix: Current Model Reference

| Model             | ID                  | Context        | Max Output | Input $/1M | Output $/1M |
|-------------------|---------------------|----------------|------------|------------|-------------|
| Claude Opus 4.6   | `claude-opus-4-6`   | 200K (1M beta) | 128K       | $5.00      | $25.00      |
| Claude Sonnet 4.6 | `claude-sonnet-4-6` | 200K (1M beta) | 64K        | $3.00      | $15.00      |
| Claude Haiku 4.5  | `claude-haiku-4-5`  | 200K           | 64K        | $1.00      | $5.00       |

## Appendix: Key Package References

| Package | Language | Install |
|---------|----------|---------|
| `claude-agent-sdk` | Python | `pip install claude-agent-sdk` |
| `@anthropic-ai/claude-agent-sdk` | TypeScript | `npm install @anthropic-ai/claude-agent-sdk` |
| `anthropic` | Python | `pip install anthropic` |
| `@anthropic-ai/sdk` | TypeScript | `npm install @anthropic-ai/sdk` |

## Sources

- [Anthropic: Building Effective Agents](https://www.anthropic.com/research/building-effective-agents)
- [Anthropic: Effective Context Engineering for AI Agents](https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents)
- [Anthropic: Effective Harnesses for Long-Running Agents](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)
- [Claude Agent SDK Python](https://github.com/anthropics/claude-agent-sdk-python)
- [Claude Agent SDK TypeScript](https://github.com/anthropics/claude-agent-sdk-typescript)
- [Claude API Documentation](https://platform.claude.com/docs)
- [Anthropic Cookbook: Agent Patterns](https://github.com/anthropics/anthropic-cookbook/tree/main/patterns/agents)
