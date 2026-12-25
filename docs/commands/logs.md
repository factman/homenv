---
title: homenv logs
parent: Commands
nav_order: 21
---

# homenv logs

Show the logs of an environment.

## Synopsis

```text
homenv logs [ENV] [SERVICE...] [--tail N] [--follow | --no-follow]
```

## Description

Prints the most recent log lines of the environment's services, each line marked with its
service. On a terminal it then keeps following until you press Ctrl-C. When the output goes to
a file, a pipe or a coding agent, it prints the lines and returns.

## Arguments and options

| Name | Meaning |
|---|---|
| `ENV` | Environment name. Defaults to `dev` |
| `SERVICE...` | Only these services. Defaults to all |
| `--tail N` | How many recent lines to start with. Defaults to 100 |
| `--follow`, `-f` | Keep following, even when the output is not a terminal |
| `--no-follow` | Print and return, even on a terminal |

## Examples

Follow everything in dev:

```bash
homenv logs
```

The last 300 lines of one service, saved to a file:

```bash
homenv logs dev api --tail 300 > api.log
```

Look at prod without staying attached:

```bash
homenv logs prod --no-follow
```

## How it works

1. homenv reads `homenv.yaml` to get the Compose project name, `<project>-<env>`.
2. It runs `docker compose -p <name> logs --tail <N>`, with `-f` when following, followed by
   any service names you gave.
3. Whether to follow is decided by checking if standard output is a terminal, unless
   `--follow` or `--no-follow` says otherwise.

No compose file is read, so the logs come from the containers as [`homenv up`](up.md) created
them. Logs of a container that was removed with [`homenv down`](down.md) are gone.

---

[← homenv promote](promote.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv run →](run.md)
