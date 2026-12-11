# Using Other AI Tools

This project was built and tested with Claude Code. It is set up so the same
CML MCP server and instructions can be used from Cursor and GitHub Copilot in
VS Code. Copilot in VS Code has had a basic test and the CML MCP server worked.
The Cursor path follows Cursor's documentation but has not been tested, so
treat it as a starting point.

## Support at a glance

| Tool              | Instructions file         | MCP config         | Tested |
| ----------------- | ------------------------- | ------------------ | ------ |
| Claude Code       | `CLAUDE.md` + `AGENTS.md` | `.mcp.json`        | Yes    |
| Cursor            | `AGENTS.md`               | `.cursor/mcp.json` | No     |
| Copilot (VS Code) | `AGENTS.md`               | `.mcp.json`        | Basic  |

## How the project stays portable

- **One set of instructions.** `AGENTS.md` holds the project instructions.
  Cursor and Copilot read it directly. `CLAUDE.md` imports it with an
  `@AGENTS.md` line and adds only Claude Code specifics.
- **One connection script.** Every MCP config runs `scripts/cml-mcp.sh`. The
  script loads `.env`, builds the `X-Authorization` header, passes the CML
  certificate to Node and starts the `mcp-remote` proxy. A tool only needs to
  know how to launch a command.
- **Plain prompts.** The prompts in the demo procedure are natural language, so
  they work with any assistant that has the CML MCP tools.
- **One set of skills.** Skills live in `.agents/skills/`, with a
  `.claude/skills` symlink for Claude Code. See [shared skills](skills.md).

## Prerequisites for every tool

- Node.js, because `mcp-remote` runs through `npx`.
- `bash`, `openssl` and, on macOS, the `security` command used by the script.
- A `.env` file created from `.env.example`.
- The CML certificate trusted by your operating system.

## Claude Code

Open the project and run `claude`. The `cml` server is defined in `.mcp.json`.
Claude Code asks you to approve it on first run. Check the connection with
`claude mcp get cml`, which shows "Pending approval" until you do.

Claude Code reads `CLAUDE.md`, which imports `AGENTS.md`. Claude Code can also
read `AGENTS.md` on its own when no `CLAUDE.md` exists, but this project keeps
`CLAUDE.md` so that Claude specifics have a home.

## Cursor

The server is defined in `.cursor/mcp.json`:

```json
{
  "mcpServers": {
    "cml": {
      "type": "stdio",
      "command": "bash",
      "args": ["${workspaceFolder}/scripts/cml-mcp.sh"]
    }
  }
}
```

1. Open the project folder in Cursor, so `${workspaceFolder}` resolves.
2. Open the Cursor MCP settings and enable the `cml` server.
3. Ask the agent to list the labs on CML.

Cursor reads `AGENTS.md` from the project root.

## GitHub Copilot in VS Code

Copilot's current MCP format is a workspace-root `.mcp.json` with a top-level
`mcpServers` key, which is the file this project already has. In VS Code this
workspace-root file is offered only when the experimental setting
`chat.mcp.workspaceRootConfig.enabled` is on.

Older VS Code setups use `.vscode/mcp.json` with a `servers` key. VS Code
documents that format as deprecated, so it is not committed here. If you need
it, create the file with this content:

```json
{
  "servers": {
    "cml": {
      "type": "stdio",
      "command": "bash",
      "args": ["${workspaceFolder}/scripts/cml-mcp.sh"]
    }
  }
}
```

Copilot reads `AGENTS.md` and `.github/copilot-instructions.md`. Organizations
can restrict MCP through VS Code policies, such as the `ChatMCP` setting and
the allowed and denied server lists. If the server does not appear, ask your
administrator whether MCP is allowed.

## Secrets and guardrails

The protections differ by tool.

| Tool        | Keeping `.env` away from the agent                       |
| ----------- | -------------------------------------------------------- |
| Claude Code | `.claude/settings.json` denies reading `.env` files      |
| Cursor      | `.cursorignore` blocks the agent, tab and `@` references |
| Copilot     | Content exclusion, set by an organization owner          |

- **Cursor limit.** Cursor's documentation says `.cursorignore` does not block
  access through the terminal or through MCP tools. A command such as `cat .env`
  run by the agent is not stopped by it.
- **Copilot limit.** Repository-level content exclusion is available only for
  repositories owned by an organization with Copilot, and GitHub notes that it
  may not catch indirect file access.
- **The script still reads `.env`.** That is by design. The ignore rules stop
  the assistant from reading the file, not the MCP server process.

If this matters for your environment, keep real credentials outside the
workspace, for example in your shell profile or a keychain, and leave `.env`
empty.

### Protecting labs you care about

`AGENTS.md` tells the assistant to touch only labs created for the demo. That
is an instruction, so an assistant can ignore it. The CML MCP tools take only a
lab ID. If your server holds labs that must never be deleted, enforce that in
CML itself by restricting the permissions of the account that the MCP server
uses. The `set_cml_lab_permissions` tool or the CML interface can be used for
that. You can also keep a personal, uncommitted rule for your own labs, such as
a `CLAUDE.local.md` file in Claude Code.

## Differences to expect

- **Model behavior.** The one-call `create_full_lab_topology` tool takes a large
  JSON payload. Smaller models may do better with the step-by-step tools: create
  an empty lab, add nodes, then connect them.
- **Approvals.** Each tool has its own approval prompts. Claude Code's allowed
  commands come from `.claude/settings.json` and do not carry over.
- **Tool names.** Clients show MCP tool names in their own style, such as
  `mcp__cml__get_cml_labs` in Claude Code.
- **Working directory.** `.mcp.json` uses the relative path
  `scripts/cml-mcp.sh`, which assumes the project root as the working
  directory. Cursor's config uses `${workspaceFolder}` instead.

## What was verified

- The Cursor and Copilot configuration formats and file locations come from
  their current documentation.
- Tested: Claude Code end to end. GitHub Copilot in VS Code had a basic test,
  using the agents view, and the CML MCP server worked.
- Not tested: Cursor, and the full demo flow in Copilot. The exact VS Code
  requirements for agent mode were not confirmed.
- Please report anything that differs in your environment so this page can be
  updated.
