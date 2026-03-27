#!/bin/bash
# scripts/setup.sh
# One-time setup for the Agentic Workflow system
# Run this after cloning the repository

set -euo pipefail

echo "========================================="
echo "  Agentic Workflow System Setup"
echo "========================================="
echo ""

# Check prerequisites
echo "[1/8] Checking prerequisites..."

check_command() {
  if command -v "$1" &>/dev/null; then
    echo "  OK: $1 found ($(command -v $1))"
    return 0
  else
    echo "  MISSING: $1 not found"
    return 1
  fi
}

MISSING=0
check_command git || ((MISSING++))
check_command node || ((MISSING++))
check_command npm || ((MISSING++))
check_command python || ((MISSING++))
check_command docker || ((MISSING++))

# Optional
check_command blender || echo "  NOTE: Blender is optional (for miniature pipeline)"
check_command dotnet || echo "  NOTE: .NET SDK is optional (for C# stack)"
check_command claude || echo "  RECOMMENDED: Install Claude Code CLI with 'npm i -g @anthropic-ai/claude-code'"

if [ $MISSING -gt 0 ]; then
  echo ""
  echo "ERROR: $MISSING required tools are missing. Install them and re-run."
  exit 1
fi

# Initialize git if needed
echo ""
echo "[2/8] Checking git repository..."
if [ ! -d ".git" ]; then
  git init
  echo "  Git repository initialized"
else
  echo "  Git repository already initialized"
fi

# Install orchestration dependencies
echo ""
echo "[3/8] Installing orchestration dependencies..."
cd orchestration
npm install
cd ..

# Make all hook scripts executable
echo ""
echo "[4/8] Making hook scripts executable..."
chmod +x hooks/*/*.sh 2>/dev/null || true
chmod +x scripts/*.sh 2>/dev/null || true
chmod +x scripts/blender/*.py 2>/dev/null || true
echo "  Done"

# Create local settings
echo ""
echo "[5/8] Creating local settings..."
if [ ! -f ".claude/settings.local.json" ]; then
  cat > .claude/settings.local.json << 'EOF'
{
  "permissions": {
    "allow": [
      "Bash(python -m json.tool)"
    ]
  }
}
EOF
  echo "  Created .claude/settings.local.json"
else
  echo "  .claude/settings.local.json already exists"
fi

# Create .env files from examples
echo ""
echo "[6/8] Creating environment files..."
for env_example in docker/*/.env.example; do
  env_file="${env_example%.example}"
  if [ ! -f "$env_file" ]; then
    cp "$env_example" "$env_file"
    echo "  Created $env_file"
  fi
done

# Create output directories
echo ""
echo "[7/8] Creating output directories..."
mkdir -p output/stl logging/agent-runs

# Run validation
echo ""
echo "[8/8] Running validation..."
bash scripts/validate-all.sh

echo ""
echo "========================================="
echo "  Setup Complete!"
echo "========================================="
echo ""
echo "Next steps:"
echo "  1. Install Vercel CLI: npm i -g vercel"
echo "  2. Configure MCP servers: bash scripts/install-mcp-servers.sh"
echo "  3. Start a Claude Code session in this directory"
echo "  4. Try: /status to see project status"
echo "  5. Try: /research 'topic' to test research agent"
echo "  6. Try: /meta-plan 'task' to generate an execution plan"
echo ""
