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

## Official Codex plugin for Claude Code (recommended interface)

The repo enables OpenAI's official plugin
([openai/codex-plugin-cc](https://github.com/openai/codex-plugin-cc)) via
`.claude/settings.json` (`extraKnownMarketplaces` + `enabledPlugins`), so it
installs automatically when a session starts, locally and in the cloud. It
layers richer workflows on top of the Codex CLI:

- `/codex:review` and `/codex:adversarial-review` — Codex code reviews
- `/codex:rescue` and `/codex:transfer` — delegate tasks / persistent threads
- `/codex:status`, `/codex:result`, `/codex:cancel` — background job control
- `/codex:setup` — readiness check

To install it manually instead (e.g. user-wide rather than per-repo):

```
/plugin marketplace add openai/codex-plugin-cc
/plugin install codex@openai-codex
```

The plugin drives the Codex CLI, so it has the same prerequisites as the MCP
bridge below: `codex` on PATH and an authenticated session (ChatGPT login or
API key). The raw MCP server in `.mcp.json` coexists with the plugin and
exposes the low-level `codex` / `codex-reply` tools.

## Direction 1 — Claude Code calls Codex (already configured)

The repo-root [`.mcp.json`](../.mcp.json) registers Codex as a project-scoped
stdio MCP server:

```json
{
  "mcpServers": {
    "codex": {
      "type": "stdio",
      "command": "codex",
      "args": ["mcp-server"],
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

> The server subcommand is `codex mcp-server` (verified on codex-cli 0.145.0).
> `codex mcp` (without `-server`) is a different command that manages Codex's
> own external MCP servers — `codex mcp serve` is not valid. If the server
> fails to start, run `codex --version` and `codex --help` to check.

Alternatively, register it user-wide instead of per-project:

```bash
claude mcp add --scope user codex -- codex mcp-server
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

## Remote sessions (Claude Code on the web)

Cloud sessions start from a fresh container, so three things are needed there:

1. **Codex CLI install** — handled automatically: the SessionStart hook in
   `.claude/hooks/session-start.sh` installs `@openai/codex` when a remote
   session boots (once this branch is merged to the default branch).
2. **Auth** — `codex login` is interactive and unavailable remotely. Add an
   `OPENAI_API_KEY` environment variable (as a secret) to the Claude Code
   environment settings; MCP subprocesses inherit the session environment.
3. **Network policy** — the environment's network policy must allow OpenAI
   endpoints (`api.openai.com`, `auth.openai.com`, `chatgpt.com`). With the
   default restricted policy these are blocked and Codex cannot make model
   calls even when installed and authenticated.

Items 2 and 3 are configured in the environment settings at
[code.claude.com](https://code.claude.com/docs/en/claude-code-on-the-web),
not in this repo.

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
