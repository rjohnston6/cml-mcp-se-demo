# Claude Code instructions

@AGENTS.md

## Claude Code specifics

- The project MCP server `cml` comes from `.mcp.json` and is pre-approved by
  `.claude/settings.json`. Check it with `claude mcp get cml`.
- `.claude/settings.json` denies reading `.env` files and allows the common
  read-only commands, so no prompt appears for them.
