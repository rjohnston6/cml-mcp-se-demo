# CML MCP SE Demo

Demo showing an AI coding assistant driving a Cisco Modeling Labs (CML) server
through its MCP server, complemented by Python (`virl2_client`) and Ansible for
device-level work. Tested with Claude Code, and briefly with GitHub Copilot in
VS Code. See `docs/other-ai-tools.md` for Cursor and Copilot setup.

## Layout

- `.mcp.json` - project-scoped CML MCP server for Claude Code and Copilot
- `.cursor/mcp.json` - the same server for Cursor
- `scripts/cml-mcp.sh` - loads `.env`, builds the auth header, trusts the CML
  certificate and starts the `mcp-remote` proxy (used by every MCP config)
- `.agents/skills/` - shared agent skills; `.claude/skills` is a symlink to it
- `scripts/` - Python scripts using `virl2_client` (e.g. `list_labs.py`)
- `ansible/` - inventory and playbooks for configuring CML lab nodes
- `labs/` - exported CML lab topologies with their configurations
- `docs/` - documentation site content (Zensical, published to GitHub Pages)
- `AGENTS.md` - shared instructions; `CLAUDE.md` imports this file
- `.claude/settings.json` - Claude Code permissions (secrets are denied)
- `.cursorignore` - keeps `.env` away from Cursor's agent
- `.markdownlint-cli2.jsonc` - Markdown lint configuration

## Commands (uv only, never use pip directly)

- `uv sync` - install deps
- `uv run python scripts/list_labs.py` - verify CML API connectivity
- `uv run ruff check . && uv run ruff format .` - lint and format Python
- `uv run ansible-playbook -i ansible/inventory/ ansible/playbooks/<name>.yml --check`
  - dry-run a playbook
- `npx markdownlint-cli2` - lint Markdown
- `uv run zensical serve` - preview the docs site at localhost:8000
- `uv add <pkg>` / `uv add --dev <pkg>` - add dependencies

## Conventions

- Load credentials from environment or `.env` (python-dotenv). Never hardcode
  or print secrets, and never read `.env`.
- Prefer the CML MCP tools for lab lifecycle actions (create, start, stop,
  inspect) when asked in natural language.
- Every new lab gets out-of-band management connectivity unless the user says
  otherwise. Follow the `cml-lab-management-connectivity` skill in
  `.agents/skills/` (shared with Claude Code via the `.claude/skills` symlink).
- Use Python and Ansible for repeatable, scripted configuration. Run Ansible
  with `--check` first.
- Python 3.12, type hints, ruff formatting. Keep scripts small and
  demo-readable.
- Destructive lab actions (wipe or delete lab or nodes) require user
  confirmation.
- Only modify, wipe or delete labs created for the demo. List the labs first,
  check the title and ID before every destructive call, and confirm before
  touching any other lab on the server.
- Markdown must pass markdownlint-cli2 default rules: lines of 80 characters
  or fewer, blank lines around headings, lists and code fences, a language on
  every fenced code block, one top-level heading, and a trailing newline.
- In `docs/`, write each prompt as a `/// prompt | Prompt` block containing a
  fenced `text` code block, closed with `///`. This gives a callout with a copy
  button.

## Demo flow

1. Verify MCP: ask the assistant to list labs on CML.
2. Build a small topology via natural language.
3. Start it, inspect node and link state.
4. Configure with Ansible, validate with Python.
