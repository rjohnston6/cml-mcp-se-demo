# Shared Skills

The project keeps reusable agent skills in one tool-neutral place, so every
AI assistant that supports skills can follow the same procedures. This page
explains where they live, what the management connectivity skill does and how
to add your own.

## Where skills live

| Path                                   | Purpose                          |
| -------------------------------------- | -------------------------------- |
| `.agents/skills/<name>/SKILL.md`       | The skills themselves            |
| `.claude/skills`                       | Symlink to `../.agents/skills`   |
| `AGENTS.md`                            | Always-on rules that name skills |

`.agents/skills/` is the shared location. Claude Code reads skills from
`.claude/skills/`, so that path is a symlink to the shared folder and there is
only one copy to maintain. Other tools that read `.agents/skills/` need no
extra setup. Cursor and GitHub Copilot can also read `.claude/skills/`, so the
symlink covers them as well. Skill discovery paths change quickly, so check
your tool's documentation if a skill does not appear.

A skill is a folder with a `SKILL.md` file. The file starts with YAML
frontmatter holding a `name` and a `description`, followed by Markdown
instructions. The assistant reads the `description` to decide when the skill
applies, so write it as "use whenever ...".

## Skills versus rules

- A **skill** is loaded on demand when the request matches its description.
  It holds the detailed procedure.
- A **rule** in `AGENTS.md` is always in context. Skill triggering is not
  guaranteed, so each skill that must always run has a one-line rule there.

The project uses both: `AGENTS.md` says that every new lab gets management
connectivity, and the skill holds the steps.

## Skill: cml-lab-management-connectivity

This skill gives every new lab out-of-band management connectivity, unless you
ask for something different. It lives in
[SKILL.md](https://github.com/rjohnston6/cml-mcp-se-demo/blob/main/.agents/skills/cml-lab-management-connectivity/SKILL.md).

### Management network

| Item                | Value                         |
| ------------------- | ----------------------------- |
| External connector  | `bridge1`                     |
| Subnet              | 198.18.1.0/24                 |
| Gateway             | 198.18.1.1                    |
| Device address pool | 198.18.1.151 - 198.18.1.200   |

### What the assistant does

1. Adds an external connector named `mgmt-ext`, set to `bridge1`.
2. Adds an unmanaged switch named `mgmt-sw` and links it to the connector.
3. Links each device to `mgmt-sw` through its management interface, or its
   first interface when the platform has none. IOL has no dedicated
   management port, so it uses `Ethernet0/0`.
4. Gives each device a unique address from the pool, in node creation order
   starting at .151, with a default route to 198.18.1.1.
5. Checks the other labs on the server first, so no address is reused.
6. Starts the lab, confirms the links are up, pings the gateway and reports a
   table of node, interface and address.

### Example

/// prompt | Prompt

```text
Create a new lab with 2 IOL routers and interconnect them.
```

///

Without being asked, the assistant also adds `mgmt-ext` and `mgmt-sw` and
gives the routers 198.18.1.151 and .152. The routers are linked to each other
on `Ethernet0/1`.

| Node | Management interface | Address         |
| ---- | -------------------- | --------------- |
| R1   | Ethernet0/0          | 198.18.1.151/24 |
| R2   | Ethernet0/0          | 198.18.1.152/24 |

The same skill applied to the four-router mesh in `network.pdf` gives
198.18.1.151 to .154. From RTR1, pings to the gateway and to the other three
routers succeeded. The first ping to each router is lost to ARP warm-up.

### Overriding the defaults

The skill applies "unless instructed otherwise". When you give your own
details, the assistant follows you and says which part of the skill it
skipped. The [demo procedure](demo-procedure.md) does this: its prompt asks
for 198.18.1.201-210 in VRF `management`, which replaces the skill's pool and
uses the VRF the skill suggests where the platform supports one.

## Skill: cml (upstream)

The `cml` skill comes from the
[xorrkaz/cml-mcp](https://github.com/xorrkaz/cml-mcp/tree/main/examples/skill)
project, the same project that provides the CML MCP server. It teaches the
assistant the CML tool conventions: build labs step by step, connect nodes by
interface UUID, pick the right configuration tool for each node state and lay
out the canvas. It is copied unchanged into `.agents/skills/cml/`, so update
it by copying the folder again. The folder must keep the name `cml`.

It works alongside `cml-lab-management-connectivity`. Where the two differ,
the project skill wins for management ports: it uses the first interface
(`GigabitEthernet0/0` on IOSv) for management, while the upstream skill avoids
that interface for data links.

## Adding a skill

1. Create `.agents/skills/<name>/SKILL.md` with a `name` that matches the
   folder and a `description` that starts with "Use whenever ...".
2. Write steps that are tool-neutral. Say "use the CML MCP tools", not a
   client-specific tool name, so every assistant can follow them.
3. If the skill must always run, add a one-line rule to `AGENTS.md` that
   names it.
4. Run `npx markdownlint-cli2` and check that the assistant picks the skill
   up, for example by asking it to create a small lab.

Keep repeatable configuration in code, such as an Ansible playbook or a script
in `scripts/`, and let the skill say when to run it. Code is the only way to
get a guaranteed result, because the assistant decides whether to follow a
skill.

## What was verified

- Tested with Claude Code only: the two-router lab and the four-router mesh
  both deployed with working management connectivity.
- The `cml` skill built the four-router mesh from `network.pdf` step by step
  with IOSv nodes, the management network, /31 transit links and OSPF. All
  OSPF neighbors reached FULL and the gateway ping succeeded.
- Not tested: whether Cursor and GitHub Copilot discover the skill through
  `.agents/skills/` or the `.claude/skills` symlink.
