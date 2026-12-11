# CML MCP SE Demo

Demonstrates Claude driving Cisco Modeling Labs (CML) through its MCP server,
with Python (`virl2_client`) and Ansible for scripted follow-up.

## Setup

```bash
uv sync
cp .env.example .env   # fill in CML_URL, CML_MCP_URL, CML_USERNAME, CML_PASSWORD
uv run ansible-galaxy collection install cisco.ios ansible.netcommon
claude                 # approve the project "cml" MCP server when asked
```

`.mcp.json` starts `scripts/cml-mcp.sh`, which loads `.env` itself (so it works
from the CLI and the VS Code extension) and runs the `mcp-remote` proxy via
`npx` (requires Node), as in the CML-provided config. The script:

- sends an `X-Authorization: Basic <base64 of username:password>` header, built
  from `CML_USERNAME` and `CML_PASSWORD` unless `CML_AUTH_HEADER` is set
- gives Node the CML certificate through `NODE_EXTRA_CA_CERTS`, because Node
  does not use the macOS keychain for a locally trusted self-signed
  certificate. It uses `CML_CA_BUNDLE` if set, otherwise it exports the
  server's certificate and keeps it only if macOS already trusts it

The first time you run `claude` in the project, it asks you to approve the
`cml` server from `.mcp.json`. Until you do, `claude mcp get cml` shows
"Pending approval". After approving, the same command should show Connected.

Verify with `uv run python scripts/list_labs.py`, then ask Claude:
"List the labs on CML."

Environment variables already set in your shell take priority over `.env` for
the Python scripts, because python-dotenv does not override them.
`scripts/cml-mcp.sh` does the opposite and uses `.env`. If a script reaches an
unexpected server, list the names of your `CML_` variables with
`env | grep -o '^CML_[A-Z_]*'` and unset any stale ones.

## Markdown linting

Markdown is linted with
[markdownlint-cli2](https://github.com/DavidAnson/markdownlint-cli2) using its
default rules, configured in `.markdownlint-cli2.jsonc`:

```bash
npx markdownlint-cli2
```

## Shared skills

Agent skills live in `.agents/skills/`, and `.claude/skills` is a symlink to
that folder so Claude Code finds them. The
`cml-lab-management-connectivity` skill adds an external connector on
`bridge1`, an unmanaged switch and management addresses in
198.18.1.151-200 to every new lab. See [docs/skills.md](docs/skills.md).

See [AGENTS.md](AGENTS.md) for conventions and the demo flow. For Cursor and
GitHub Copilot, see [docs/other-ai-tools.md](docs/other-ai-tools.md).
