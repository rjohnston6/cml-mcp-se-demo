# CML MCP SE Demo

Demonstrates Claude driving Cisco Modeling Labs (CML) through its MCP server,
with Python (`virl2_client`) and Ansible for scripted follow-up.

## Setup

```bash
uv sync
cp .env.example .env   # fill in CML_URL, CML_MCP_URL, CML_USERNAME, CML_PASSWORD
uv run ansible-galaxy collection install cisco.ios ansible.netcommon
claude                 # the project "cml" MCP server is pre-approved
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

Check the connection with `claude mcp get cml`.

Verify with `uv run python scripts/list_labs.py`, then ask Claude:
"List the labs on CML."

## Markdown linting

Markdown is linted with
[markdownlint-cli2](https://github.com/DavidAnson/markdownlint-cli2) using its
default rules, configured in `.markdownlint-cli2.jsonc`:

```bash
npx markdownlint-cli2
```

See [AGENTS.md](AGENTS.md) for conventions and the demo flow. For Cursor and
GitHub Copilot, see [docs/other-ai-tools.md](docs/other-ai-tools.md).
