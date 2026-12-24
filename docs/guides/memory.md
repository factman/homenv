---
title: Memory
parent: Guides
nav_order: 4
---

# Memory

## Three levels

| Level | Where | Effect |
|---|---|---|
| Per service | `mem_limit` in a compose file | Docker stops the container from using more |
| Default | `default_memory` | Applied to a service that sets no `mem_limit` |
| Project budget | `memory` | The service limits of one environment must add up to no more than this |

The templates read each service's limit from the env file, so dev and prod can differ:

```yaml
# compose.yaml
mem_limit: ${APP_MEM:-512m}
```

```yaml
# homenv.yaml
config:
  dev:
    APP_MEM: 768m
```

## The budget

`homenv validate` and `homenv up` refuse an environment whose limits exceed `memory`. Docker
has no single cap for a whole Compose project, so the budget is a check on the sum of the
per-service caps, which are what Docker enforces. Set `memory: 0` for no budget.

## Seeing real use

```bash
homenv list
```

## When a service is killed

Exit code 137 means it hit its limit. Raise the value under `config:` in `homenv.yaml`.

## Docker Desktop on macOS

All containers share one virtual machine. On a 16 GB Mac give it 6 to 8 GB, leave Resource
Saver on so it sleeps when nothing runs, and keep its Kubernetes off. Stopped environments use
no memory.

---

[← Custom domains](custom-domains.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Data and volumes →](data-and-volumes.md)
