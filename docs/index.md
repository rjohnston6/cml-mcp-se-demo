# CML MCP SE Demo

This project shows Claude Code driving a Cisco Modeling Labs (CML) server
through its MCP server. Claude builds, configures, verifies and removes a
routed lab from natural-language prompts, and Python and Ansible cover the
scripted follow-up work.

## What the demo shows

- Connecting Claude Code to the CML MCP server.
- Building a four-router IS-IS and iBGP lab with a management network from a
  reference diagram.
- Adding loopbacks, advertising them into BGP and verifying reachability.
- Exporting the lab, with its running configurations, to a YAML file.
- A shared skill that adds management connectivity to every new lab.

## Where to go next

- Follow the [demo procedure](demo-procedure.md) for the full walkthrough,
  including a diagram of the network.
- See the [shared skills](skills.md), which give every new lab management
  connectivity automatically.
- Read how to use the project with
  [other AI tools](other-ai-tools.md) such as Cursor and GitHub Copilot.
- Browse the
  [source repository](https://github.com/rjohnston6/cml-mcp-se-demo) for the
  scripts, Ansible content and exported lab.

## Quick start

```bash
git clone git@github.com:rjohnston6/cml-mcp-se-demo.git
cd cml-mcp-se-demo
uv sync
cp .env.example .env   # fill in your CML details
claude                 # approve the project "cml" MCP server when asked
```

## License

Released under the MIT license.
