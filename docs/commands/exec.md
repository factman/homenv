---
title: homenv exec
parent: Commands
nav_order: 23
---

# homenv exec

Run a command in a running container.

## Synopsis

```text
homenv exec [--env ENV] SERVICE COMMAND...
```

## Description

Runs the command inside the already running container of a service. The environment must be up.

## Arguments and options

| Name | Meaning |
|---|---|
| `--env ENV` | Environment to use. Default `dev`; inside a [`seed`](seed.md) command, the environment being seeded. Must come before `SERVICE` |
| `SERVICE` | Service whose container to use |
| `COMMAND...` | Command and arguments |

## Examples

Open a shell:

```bash
homenv exec app sh
```

Query the database of the Postgres add-on:

```bash
homenv exec postgres psql -U app app
```

## How it works

1. It reads `homenv.yaml` only to work out the Compose project name: `<project>-<env>`, plus a
   suffix in a linked git worktree.
2. It runs `docker compose -p <name> exec` with everything you typed after the `--env` option.

No compose file is read and nothing is rebuilt. The command runs in the container as
[`homenv up`](up.md) created it, with the variables and mounts it already has.

## See also

- [`homenv run`](run.md) for a fresh container

---

[← homenv run](run.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv build →](build.md)
