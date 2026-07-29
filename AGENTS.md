# LuxeValue — Agent Instructions

Shared instructions for AI coding agents (OpenAI Codex, Claude Code, and others).
Codex reads this file natively; Claude Code imports it via `CLAUDE.md`.

## Project overview

LuxeValue is a single-page web app that shows used luxury car prices for the
Indian market. The entire application — markup, styles, scripts, and embedded
pricing data — lives in one file: `index.html`. There is no build step, no
package manager, and no test suite.

## Working on this repo

- Edit `index.html` directly. Keep the existing structure: `<style>` and
  `<script>` blocks are inline in that file.
- Preserve the existing dark/gold visual theme (CSS variables in `:root`).
- Pricing data is embedded in the page and refreshed by scheduled commits
  ("Scheduled data refresh" commits on `main`). Do not hand-edit data blobs
  unless the task is explicitly about the data.
- Verify changes by opening `index.html` in a browser (e.g.
  `python3 -m http.server` and load it) — there are no automated tests.

## Git conventions

- Never commit directly to `main`; work on a feature branch.
- Write clear, descriptive commit messages summarizing the user-visible change.

## Agent-to-agent integration

This repo is set up so Claude Code and Codex can call each other over MCP:

- **Claude Code → Codex**: the official plugin
  ([openai/codex-plugin-cc](https://github.com/openai/codex-plugin-cc)) is
  enabled via `.claude/settings.json`, providing `/codex:review`,
  `/codex:rescue`, and related commands. Additionally `.mcp.json` registers
  Codex as a stdio MCP server (`codex mcp-server`), exposing raw
  `codex` / `codex-reply` tools inside Claude Code.
- **Codex → Claude Code**: add Claude Code as an MCP server in
  `~/.codex/config.toml` (see `docs/codex-claude-code.md` for the snippet).
