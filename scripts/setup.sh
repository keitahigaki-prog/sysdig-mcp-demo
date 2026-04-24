#!/bin/bash
set -e

# Load environment variables
if [ ! -f .env ]; then
  echo "Error: .env file not found. Copy .env.example and fill in your values."
  echo "  cp .env.example .env"
  exit 1
fi
source .env

# Validate required vars
if [ -z "$SYSDIG_MCP_API_TOKEN" ] || [ "$SYSDIG_MCP_API_TOKEN" = "<YOUR_SYSDIG_API_TOKEN>" ]; then
  echo "Error: SYSDIG_MCP_API_TOKEN is not set in .env"
  exit 1
fi

# Pull Docker image
echo "Pulling Sysdig MCP Server image..."
docker pull ghcr.io/sysdiglabs/sysdig-mcp-server:latest

# Write Claude Code settings
SETTINGS_PATH="$HOME/.claude/settings.json"
echo "Writing MCP config to $SETTINGS_PATH ..."

cat > "$SETTINGS_PATH" <<EOF
{
  "mcpServers": {
    "sysdig": {
      "command": "docker",
      "args": [
        "run", "--rm", "-i",
        "-e", "SYSDIG_MCP_API_HOST=${SYSDIG_MCP_API_HOST}",
        "-e", "SYSDIG_MCP_API_SECURE_TOKEN=${SYSDIG_MCP_API_TOKEN}",
        "-e", "SYSDIG_MCP_TRANSPORT=stdio",
        "ghcr.io/sysdiglabs/sysdig-mcp-server:latest"
      ]
    }
  }
}
EOF

echo ""
echo "Done! Restart Claude Code to activate the MCP server."
echo "  claude"
