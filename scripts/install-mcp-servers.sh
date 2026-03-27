#!/bin/bash
# scripts/install-mcp-servers.sh
# Installs and configures MCP servers for the agentic workflow system

set -euo pipefail

echo "Installing MCP servers..."

# Core MCP servers (npm-based, installed on demand via npx)
echo "MCP servers use npx for on-demand installation."
echo "The following will be available:"
echo "  - @modelcontextprotocol/server-github"
echo "  - @modelcontextprotocol/server-filesystem"
echo "  - @modelcontextprotocol/server-postgres"
echo "  - @modelcontextprotocol/server-memory"
echo "  - @playwright/mcp"

# Configure Claude Code MCP servers
echo ""
echo "To add MCP servers to Claude Code, run:"
echo ""
echo "  claude mcp add github -- npx -y @modelcontextprotocol/server-github"
echo "  claude mcp add filesystem -- npx -y @modelcontextprotocol/server-filesystem ."
echo "  claude mcp add postgres -- npx -y @modelcontextprotocol/server-postgres"
echo "  claude mcp add memory -- npx -y @modelcontextprotocol/server-memory"
echo "  claude mcp add playwright -- npx -y @playwright/mcp@latest"
echo ""

# Check for Obsidian vault
if [ -d "$HOME/Documents/Obsidian" ] || [ -d "$HOME/Obsidian" ]; then
  VAULT_PATH=$(find "$HOME" -maxdepth 3 -name ".obsidian" -type d 2>/dev/null | head -1 | xargs dirname)
  if [ -n "$VAULT_PATH" ]; then
    echo "Obsidian vault detected at: $VAULT_PATH"
    echo "  claude mcp add obsidian -- npx -y @modelcontextprotocol/server-filesystem \"$VAULT_PATH\""
  fi
fi

echo ""
echo "MCP server setup complete. Restart Claude Code to load new servers."
