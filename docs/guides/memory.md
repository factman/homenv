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
| Memory budget | `memory`, or `BUDGET_MEMORY` per environment | The service limits of one environment must add up to no more than this |
| CPU budget | `cpus`, or `BUDGET_CPUS` per environment | The `cpus` of one environment's services must add up to no more than this |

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

`homenv validate` and `homenv up` refuse an environment whose limits exceed the budget. Docker
has no single cap for a whole Compose project, so the budget is a check on the sum of the
per-service caps, which are what Docker enforces.

| Budget | Project-wide key in `homenv.yaml` | What is added up | No budget |
|---|---|---|---|
| Memory | `memory` (default: the machine-wide project memory, `4g`) | Each service's `mem_limit`. A service without one counts as `default_memory` | `memory: 0` |
| CPU | `cpus`, a number such as `4` or `2.5` | Each service's `cpus`. A service without one counts as zero | Leave `cpus` out, or set `0` |

```yaml
# homenv.yaml
memory: 4g
cpus: 4
```

## A budget per environment

The project-wide keys apply to every environment. To give one environment its own budget, set
`BUDGET_MEMORY` and `BUDGET_CPUS` in that environment's `config:` section. They win over
`memory` and `cpus`. Under `config: default:` they apply to every environment that does not set
its own.

```yaml
# homenv.yaml
memory: 4g
cpus: 4

config:
  dev:
    BUDGET_MEMORY: 6g      # dev runs heavier tools
  prod:
    BUDGET_MEMORY: 2g
    BUDGET_CPUS: 2
```

For services to count towards the CPU budget, give them a limit the same way as for memory:

```yaml
# compose.yaml
cpus: ${APP_CPUS:-1}
```

When a budget is exceeded, the message names the environment and both numbers:

```text
error: service CPU limits add up to 3, over the budget of 2 for 'prod'. Lower the 'cpus' of the services or raise the budget.
```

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
