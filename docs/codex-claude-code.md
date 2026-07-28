# Connecting Codex and Claude Code

This repo is wired so OpenAI Codex and Claude Code can work together in both
directions over the Model Context Protocol (MCP). Both CLIs can act as an MCP
*client* (calling tools) and as an MCP *server* (being called by the other).

## Prerequisites

- **Claude Code CLI**: `npm install -g @anthropic-ai/claude-code`, then `claude`
  (log in with your Anthropic account).
- **Codex CLI**: `npm install -g @openai/codex`, then `codex login`
  (ChatGPT account or API key).

Both binaries must be on your `PATH`.

## Direction 1 — Claude Code calls Codex (already configured)

The repo-root [`.mcp.json`](../.mcp.json) registers Codex as a project-scoped
stdio MCP server:

```json
{
  "mcpServers": {
    "codex": {
      "type": "stdio",
      "command": "codex",
      "args": ["mcp", "serve"],
      "env": {}
    }
  }
}
```

Because `.mcp.json` is committed, every teammate who opens this repo in Claude
Code gets the connection automatically:

1. Run `claude` in the repo root.
2. Approve the `codex` MCP server when Claude Code asks (project-scoped
   servers require one-time approval).
3. Check it with `/mcp` — you should see `codex` connected, exposing a
   `codex` tool (start a Codex conversation) and `codex-reply`
   (continue one).
4. Ask Claude Code to delegate, e.g. *"Use the codex tool to get a second
   opinion on this diff."*

> Older Codex builds (< 0.39) named the server subcommand `codex mcp-server`
> instead of `codex mcp serve`. If the server fails to start, check
> `codex --version` and adjust `.mcp.json` accordingly.

Alternatively, register it user-wide instead of per-project:

```bash
claude mcp add --scope user codex -- codex mcp serve
```

## Direction 2 — Codex calls Claude Code (one-time local setup)

Codex reads MCP servers from `~/.codex/config.toml` (global, not per-repo), so
each developer adds this once:

```toml
[mcp_servers.claude_code]
command = "claude"
args = ["mcp", "serve"]
```

Or via the CLI:

```bash
codex mcp add claude_code -- claude mcp serve
```

Then inside a `codex` session, Claude Code's tools (Read, Edit, Bash, Grep,
etc.) are available to Codex, and you can prompt e.g. *"Use the claude_code
tools to refactor the pricing table in index.html."*

Verify with `codex mcp list`.

## Shared instructions

Both agents follow the same project guidance:

- [`AGENTS.md`](../AGENTS.md) — read natively by Codex.
- [`CLAUDE.md`](../CLAUDE.md) — imports `AGENTS.md` (via `@AGENTS.md`) so
  Claude Code sees identical instructions, plus a Claude-specific note.

Keep project conventions in `AGENTS.md` so the two agents never drift.

## Notes and gotchas

- MCP subprocesses inherit your shell auth: run `codex login` / `claude` login
  before expecting the bridge to work.
- Multi-turn `codex-reply` conversations have had conversation-tracking bugs in
  some Codex releases; if replies lose context, start a fresh `codex` call.
- Each server spawns the other CLI as a subprocess per session — expect extra
  token usage on both accounts when delegating.
