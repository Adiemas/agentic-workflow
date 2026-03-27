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
echo "  - @azure-devops/mcp"
echo "  - obsidian-mcp-server"
echo "  - notebooklm-mcp"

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

# Azure DevOps MCP server
echo "For Azure DevOps integration, set ADO_ORG_NAME and run:"
echo "  claude mcp add azure-devops -- npx -y @azure-devops/mcp \$ADO_ORG_NAME -d core work-items repositories pipelines wiki"
echo ""
echo "Prerequisites:"
echo "  az extension add --name azure-devops"
echo "  az login"
echo "  az devops configure --defaults organization=https://dev.azure.com/YOUR_ORG project=YOUR_PROJECT"
echo ""

# Obsidian MCP server (uses Local REST API plugin, not filesystem)
echo "For Obsidian integration, install the 'Local REST API' community plugin, then set OBSIDIAN_API_KEY and run:"
echo "  claude mcp add obsidian -- npx -y obsidian-mcp-server"
echo ""

# NotebookLM MCP server
echo "For NotebookLM integration, run:"
echo "  claude mcp add notebooklm -- npx -y notebooklm-mcp@latest"
echo ""

# Check for Obsidian vault
if [ -d "$HOME/Documents/Obsidian" ] || [ -d "$HOME/Obsidian" ]; then
  VAULT_PATH=$(find "$HOME" -maxdepth 3 -name ".obsidian" -type d 2>/dev/null | head -1 | xargs dirname)
  if [ -n "$VAULT_PATH" ]; then
    echo "Obsidian vault detected at: $VAULT_PATH"
    echo "  Set OBSIDIAN_API_KEY from the Local REST API plugin settings in Obsidian."
  fi
fi

echo ""
echo "MCP server setup complete. Restart Claude Code to load new servers."
