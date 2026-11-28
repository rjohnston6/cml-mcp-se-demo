# Claude Code instructions

@AGENTS.md

## Claude Code specifics

- The project MCP server `cml` comes from `.mcp.json`. Claude Code asks each
  user to approve it on first run. Check it with `claude mcp get cml`.
- `.claude/settings.json` denies reading `.env` files and allows the common
  read-only commands, so no prompt appears for them.
