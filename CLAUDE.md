# CML MCP SE Demo

Demo showing Claude driving a Cisco Modeling Labs (CML) server through its MCP
server, complemented by Python (`virl2_client`) and Ansible for device-level
work.

## Layout

- `.mcp.json` - project-scoped CML MCP server (values come from env vars; see
  `.env.example`)
- `scripts/` - Python scripts using `virl2_client` (e.g. `list_labs.py`)
- `ansible/` - inventory and playbooks for configuring CML lab nodes
- `.claude/settings.json` - shared permissions (secrets are denied)
- `.markdownlint-cli2.jsonc` - Markdown lint configuration

## Commands (uv only, never use pip directly)

- `uv sync` - install deps
- `uv run python scripts/list_labs.py` - verify CML API connectivity
- `uv run ruff check . && uv run ruff format .` - lint and format Python
- `uv run ansible-playbook -i ansible/inventory/ ansible/playbooks/<name>.yml --check`
  - dry-run a playbook
- `npx markdownlint-cli2` - lint Markdown
- `uv add <pkg>` / `uv add --dev <pkg>` - add dependencies

## Conventions

- Load credentials from environment or `.env` (python-dotenv). Never hardcode
  or print secrets, and never read `.env`.
- Prefer the CML MCP tools for lab lifecycle actions (create, start, stop,
  inspect) when asked in natural language.
- Use Python and Ansible for repeatable, scripted configuration. Run Ansible
  with `--check` first.
- Python 3.12, type hints, ruff formatting. Keep scripts small and
  demo-readable.
- Destructive lab actions (wipe or delete lab or nodes) require user
  confirmation.
- NEVER delete, wipe or stop the CML lab titled `x-arch`, no matter what is
  asked. Check the lab title and ID before every destructive call, and skip
  x-arch in any bulk operation.
- Markdown must pass markdownlint-cli2 default rules: lines of 80 characters
  or fewer, blank lines around headings, lists and code fences, a language on
  every fenced code block, one top-level heading, and a trailing newline.

## Demo flow

1. Verify MCP: ask Claude to list labs on CML.
2. Build a small topology via natural language.
3. Start it, inspect node and link state.
4. Configure with Ansible, validate with Python.
