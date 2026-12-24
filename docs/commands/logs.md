---
title: homenv logs
parent: Commands
nav_order: 21
---

# homenv logs

Follow the logs of an environment.

## Synopsis

```text
homenv logs [ENV] [SERVICE...]
```

## Description

Prints the last 100 lines of each service and keeps following. Press Ctrl-C to stop following; the environment keeps running.

## Arguments and options

| Name | Meaning |
|---|---|
| `ENV` | Environment name. Defaults to `dev` |
| `SERVICE...` | Only these services. Give `ENV` first when naming services |

## Examples



```bash
homenv logs
```

One service:

```bash
homenv logs dev api
```

## How it works

1. It reads `homenv.yaml` only to work out the Compose project name: `<project>-<env>`, plus a
   suffix in a linked git worktree.
2. It runs `docker compose -p <name> logs --tail 100 -f`, followed by any service names you gave.

No compose file is read, so the logs come from the containers as [`homenv up`](up.md) created
them.

---

[← homenv env](env.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv run →](run.md)
