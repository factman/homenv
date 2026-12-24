---
title: homenv proxy
parent: Commands
nav_order: 6
---

# homenv proxy

Control the shared proxy that serves domain names.

## Synopsis

```text
homenv proxy up|down|status|logs
```

## Description

The proxy is one Traefik container shared by every project. It starts by itself when a
project that uses domain names comes up, so you rarely need this command.

## Arguments and options

| Name | Meaning |
|---|---|
| `up` | Start the proxy, or apply changed ports and HTTPS settings |
| `down` | Stop it. Domain names stop answering; localhost ports keep working |
| `status` | Say whether it is running and on which port. This is the default |
| `logs` | Show its last 100 log lines |

## Examples

Free the memory when nothing needs names:

```bash
homenv proxy down
```

## See also

- [Routing](../guides/routing.md)

---

[← homenv list](list.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv skill →](skill.md)
