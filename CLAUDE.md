# CLAUDE.md

@AGENTS.md

The file above is the single source of truth for agent instructions in this
repo, shared between Claude Code and OpenAI Codex. Add new project guidance
there rather than here, unless it is Claude Code–specific.

## Claude Code specifics

- `.mcp.json` in the repo root connects Codex to Claude Code as an MCP server.
  On first use, approve the `codex` server when prompted, then delegate work
  with the `codex` tool (new conversation) and `codex-reply` (follow-ups).
- Requires the Codex CLI on PATH (`npm i -g @openai/codex`) and an
  authenticated Codex session (`codex login`).
