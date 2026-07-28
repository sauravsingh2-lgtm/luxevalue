#!/bin/bash
set -euo pipefail

# Install the Codex CLI so the codex MCP server in .mcp.json can start.
# Only needed on Claude Code on the web — local machines manage their own install.
if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

if ! command -v codex >/dev/null 2>&1; then
  npm install -g @openai/codex
fi

codex --version
