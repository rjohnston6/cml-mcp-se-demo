# Demo Procedure: Building a Routed Lab in CML with Claude

This document records the demo end to end: Claude Code uses the Cisco Modeling
Labs (CML) MCP server to build, configure, verify, export and remove a
four-router IS-IS and iBGP lab, using natural-language prompts.

## Overview

| Step | What happens                            | Main MCP tools              |
| ---- | --------------------------------------- | --------------------------- |
| 1    | Verify the MCP connection               | `get_cml_status`            |
| 2    | Review the reference diagram            | none (Claude reads the PDF) |
| 3    | Build the topology with startup configs | `create_full_lab_topology`  |
| 4    | Start the lab and verify the routing    | `start_cml_lab`             |
| 5    | Add 20 dual-stack loopbacks             | `send_cli_command`          |
| 6    | Verify BGP and reachability             | `send_cli_command`          |
| 7    | Export the configurations to YAML       | `download_lab_topology`     |
| 8    | Delete the lab                          | `delete_cml_lab`            |

## Prerequisites

- Claude Code with this repository open (see [README.md](https://github.com/rjohnston6/cml-mcp-se-demo/blob/main/README.md)).
- A reachable CML server with the MCP server enabled, and credentials in
  `.env` (copy `.env.example`).
- `.mcp.json` starts `scripts/cml-mcp.sh`, which loads `.env`, builds the
  `X-Authorization` header and starts the `mcp-remote` proxy.
- The `iol-xe` image and the `external_connector` and `unmanaged_switch` node
  types on the CML server.
- Run `claude mcp get cml` to confirm the status shows Connected.

## Network design

The reference diagram, `network.pdf`, shows four routers in a full mesh. The
lab built from it looks like this:

```mermaid
flowchart TB
    EXT["bridge1<br/>external connector"]
    GW(["198.18.1.1<br/>default gateway"])
    SW["MGMT-SW<br/>unmanaged switch"]

    subgraph CORE["IS-IS L2 area 49.0001 and iBGP AS 65000"]
        R1["RTR1<br/>Lo0 10.0.0.1<br/>mgmt .201"]
        R2["RTR2<br/>Lo0 10.0.0.2<br/>mgmt .202"]
        R3["RTR3<br/>Lo0 10.0.0.3<br/>mgmt .203"]
        R4["RTR4<br/>Lo0 10.0.0.4<br/>mgmt .204"]
    end

    R1 ---|"Et0/1 - Et0/1<br/>10.1.12.0/30"| R2
    R1 ---|"Et0/2 - Et0/1<br/>10.1.13.0/30"| R3
    R1 ---|"Et0/3 - Et0/1<br/>10.1.14.0/30"| R4
    R2 ---|"Et0/2 - Et0/2<br/>10.1.23.0/30"| R3
    R2 ---|"Et0/3 - Et0/2<br/>10.1.24.0/30"| R4
    R3 ---|"Et0/3 - Et0/3<br/>10.1.34.0/30"| R4

    R1 -.-|"Et0/0 VRF management"| SW
    R2 -.-|"Et0/0 VRF management"| SW
    R3 -.-|"Et0/0 VRF management"| SW
    R4 -.-|"Et0/0 VRF management"| SW
    SW --- EXT
    EXT -.- GW
```

Solid lines are the six routed mesh links. Dashed lines are the management
network, 198.18.1.0/24, reached through the `bridge1` external connector.

| Item                | Design                                            |
| ------------------- | ------------------------------------------------- |
| Router image        | `iol-xe` (IOL XE, Docker)                         |
| Management          | Ethernet0/0 in VRF `management`, 198.18.1.201-204 |
| Management route    | `ip route vrf management 0.0.0.0/0 198.18.1.1`    |
| Mesh links          | Ethernet0/1 to 0/3, /30 IPv4 and /64 IPv6         |
| IPv4 loopback       | Loopback0 = `10.0.0.N/32`                         |
| IPv6 loopback       | Loopback0 = `2001:db8:ffff::N/128`                |
| IGP                 | IS-IS `CORE`, level-2 only, area 49.0001          |
| IS-IS settings      | Wide metrics, point-to-point, passive loopbacks   |
| BGP                 | AS 65000, iBGP full mesh over loopbacks           |
| BGP address-family  | Separate IPv4 and IPv6 sessions                   |

## Procedure

### 1. Verify the MCP connection

/// prompt | Prompt

```text
Connect to CML and show me the server status and the labs.
```

///

Claude calls `get_cml_status` and `get_cml_labs`. Expect every compute node in
`READY` state and a list of the existing labs.

### 2. Review the reference diagram and ask follow-up questions

/// prompt | Prompt

```text
I want to deploy a new lab topology in CML. Review network.pdf for an
example network. Configure IS-IS, then iBGP between all routers in ASN
65000. Deploy an external connection on bridge1 with an unmanaged
switch. Connect the first interface on each router to the switch, put it
in VRF management, use 198.18.1.201-210/24 and a default route to
198.18.1.1. Ask any follow-up questions needed to deploy the network
correctly.
```

///

Claude reads the PDF, lists the available node definitions with
`get_cml_node_definitions`, and asks about the platform, management
addressing, IPv4 or dual-stack design, and what to do after the build.

The decisions taken in the demo were `iol-xe`, routers numbered `.201` to
`.204`, dual-stack IPv4 and IPv6, and build, start and verify.

### 3. Build the topology

Claude creates the whole lab in one call to `create_full_lab_topology`. The
call carries the nodes, the links and a full startup configuration for each
router, so no manual configuration is needed.

Result: a lab called "ISIS iBGP Full Mesh" with four routers, `MGMT-SW` and
`bridge1`.

### 4. Start the lab and verify the routing

Claude starts the lab with `start_cml_lab` and waits for convergence, then
checks each router with `send_cli_command`:

- `show isis neighbors` shows three level-2 neighbors on every router.
- `show bgp ipv4 unicast summary` and `show bgp ipv6 unicast summary` show
  three established iBGP sessions in each address family.
- `show ip route vrf management` shows the default route through 198.18.1.1.
- `ping vrf management 198.18.1.1` succeeds from the management VRF.
- A loopback to loopback ping succeeds over IPv4 and IPv6.

### 5. Add 20 dual-stack loopbacks

/// prompt | Prompt

```text
Configure a number of loopbacks on each device and advertise them into
BGP. Randomly deploy as many loopbacks as needed for a total of 40
addresses.
```

///

Claude read "40 addresses" as 20 loopbacks with one IPv4 and one IPv6 address
each. It spread them at random across the routers:

| Router | Loopbacks | Test loopback numbers |
| ------ | --------- | --------------------- |
| RTR1   | 3         | 5, 6, 15              |
| RTR2   | 5         | 4, 10, 11, 14, 17     |
| RTR3   | 6         | 3, 7, 9, 12, 16, 19   |
| RTR4   | 6         | 1, 2, 8, 13, 18, 20   |

For test loopback `n`, the addresses are `172.16.n.1/32` and
`2001:db8:100:n::1/128`. Each address is advertised with a BGP `network`
statement. The loopbacks are not in IS-IS, so they exist only in BGP.

### 6. Verify BGP and reachability

/// prompt | Prompt

```text
Confirm they are advertised into BGP and reachable from all the routers.
```

///

Claude checks:

- Every router holds 24 prefixes per address family, which is the 4
  `Loopback0` addresses plus the 20 test loopbacks.
- The per-neighbor prefix counts match what each peer should advertise.
- Every router can ping all 40 addresses, sourced from `Loopback0`. That is
  160 pings in total, all at 100 percent.

### 7. Export the configurations

/// prompt | Prompt

```text
Extract the configurations and save them to a YAML file in a directory
called labs.
```

///

The CML export contains only the original startup configs. Claude therefore
also runs `show running-config` on each router and writes the running
configs into the exported topology. The result is
[labs/isis-ibgp-full-mesh.yaml](https://github.com/rjohnston6/cml-mcp-se-demo/blob/main/labs/isis-ibgp-full-mesh.yaml)
and it can be imported back into CML.

### 8. Clean up

/// prompt | Prompt

```text
Clean up and remove the lab.
```

///

Claude deletes only the lab it created, using `delete_cml_lab`, then lists
the labs to confirm.

## Safety rules

- The lab named `x-arch` is never deleted, wiped or stopped. This rule is in
  [AGENTS.md](https://github.com/rjohnston6/cml-mcp-se-demo/blob/main/AGENTS.md).
  The CML MCP tools take only a lab ID, so this is enforced by instruction.
  Use CML lab permissions for a hard guarantee.
- Claude asks for confirmation before destructive actions.
- Credentials stay in `.env`, which is gitignored and denied in
  `.claude/settings.json`.

## Notes and lessons learned

- The configs are loaded as CML startup configurations, but changes made
  later with `send_cli_command` live only in the running config. Run
  `write memory` on a router, or re-export the lab, to keep them.
- IOS XE does not accept `show ip interface brief vrf management`. Use
  `show ip interface brief`, which lists VRF interfaces too.
- `ping ... repeat N` does not accept a `| include` filter.
- A CLI command that fails discards the output of the commands before it in
  the same call, so split up or check commands when in doubt.
- Node ignores the macOS keychain for a locally trusted self-signed
  certificate. `scripts/cml-mcp.sh` therefore passes the CML certificate to
  Node through `NODE_EXTRA_CA_CERTS`.
- A CML MCP call can return an error with no detail while the action still
  worked. Check the lab state before retrying.
- BGP shows `r` (RIB-failure) for the remote `Loopback0` prefixes because
  IS-IS has a lower administrative distance than iBGP. This is expected.
