#!/bin/bash
# DeepCode Setup Script - Configures Anthropic API key
# Usage: source setup_deepcode.sh
#   or:  bash setup_deepcode.sh

set -e

echo "=== DeepCode API Key Setup ==="
echo ""

# Option 1: Set token via claude CLI
if command -v claude &> /dev/null; then
    echo "Claude CLI detected. You can set your API token with:"
    echo "  claude set-token <your-anthropic-api-key>"
    echo ""
fi

# Option 2: Set via environment variable
if [ -z "$ANTHROPIC_API_KEY" ]; then
    echo "ANTHROPIC_API_KEY is not set."
    echo ""
    read -rp "Enter your Anthropic API key (sk-ant-...): " api_key
    if [ -n "$api_key" ]; then
        export ANTHROPIC_API_KEY="$api_key"
        # Update secrets file with the actual key
        sed -i "s|\${ANTHROPIC_API_KEY}|$api_key|g" mcp_agent.secrets.yaml
        sed -i "s|api_key: \"\"$|api_key: \"$api_key\"|" mcp_agent.secrets.yaml
        echo ""
        echo "API key set in environment and mcp_agent.secrets.yaml"
    else
        echo "No key provided. Set ANTHROPIC_API_KEY manually or edit mcp_agent.secrets.yaml"
        exit 1
    fi
else
    echo "ANTHROPIC_API_KEY is already set."
    # Update secrets file with the env var value
    sed -i "s|\${ANTHROPIC_API_KEY}|$ANTHROPIC_API_KEY|g" mcp_agent.secrets.yaml
    echo "Updated mcp_agent.secrets.yaml with existing key."
fi

echo ""
echo "=== Setup Complete ==="
echo "Run 'deepcode' to start DeepCode."
echo "  deepcode          # New UI (http://localhost:5173)"
echo "  deepcode --cli    # CLI mode"
echo "  deepcode --classic # Streamlit UI"
