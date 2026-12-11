---
name: cml-lab-management-connectivity
description: Use whenever creating, building or deploying a new CML lab, or adding nodes to one. Adds out-of-band management connectivity (external connector on bridge1, unmanaged switch, management IPs in 198.18.1.0/24) unless the user says otherwise.
---

# CML lab management connectivity

Apply this to every new lab deployment unless the user explicitly says to skip
it or to use a different management design.

## Management network

| Item | Value |
| --- | --- |
| External connector | bridge1 (NAT/bridge mode set to `bridge1`) |
| Subnet | 198.18.1.0/24 |
| Gateway | 198.18.1.1 |
| Device address pool | 198.18.1.151 - 198.18.1.200 |

## Topology steps

1. Add an `external_connector` node configured for `bridge1`. Name it
   `mgmt-ext`.
2. Add an `unmanaged_switch` node. Name it `mgmt-sw` and link it to the
   external connector.
3. For each device in the lab, link one interface to `mgmt-sw`:
   - Use the device's defined management interface if its node definition has
     one (for example `MgmtEth0/RP0/CPU0/0` on IOS XR, `mgmt0` on NX-OS).
     Check the interfaces with the node definition detail or the node's
     interfaces.
   - Otherwise use the first interface (for example `GigabitEthernet0/0`).
4. Do not add management links to the external connector or switch nodes
   themselves, and skip nodes that cannot run IP (other unmanaged switches).

## Addressing

- Assign each device a unique address from 198.18.1.151 - 198.18.1.200 with a
  /24 mask and gateway 198.18.1.1.
- Allocate sequentially in node creation order, starting at .151. Keep the
  mapping (node, interface, IP) and show it to the user at the end.
- Before allocating, check the other labs on the server and the existing
  nodes so no address is reused. The pool holds 50 addresses; tell the user
  if a lab would exceed it.
- Put the configuration in the node config (day-0) or push it with the CML
  MCP configure and CLI tools. Use the platform's own syntax, and where the
  platform supports it put the management interface in a management VRF.
  Add a default route to 198.18.1.1 through the management interface.

## Verify

1. Start the lab and confirm all links, including the management links, are up.
2. From a node, ping 198.18.1.1.
3. Report the final table of node, management interface and IP.

## Rules

- Destructive actions (wipe, delete) still need user confirmation and a
  title and ID check.
- If the user gives different management details, follow the user and say
  which part of this skill you skipped.
