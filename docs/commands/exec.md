---
title: homenv exec
parent: Commands
nav_order: 23
---

# homenv exec

Run a command in a running container.

## Synopsis

```text
homenv exec [--env ENV] [-T] [-e NAME=VALUE] [-w DIR] SERVICE COMMAND...
```

## Description

Runs the command inside the already running container of a service. The environment must be up.

Docker options are not passed through. Only `-T`, `-e NAME=VALUE` and `-w DIR` may come before
the service name. Any other option there, such as `--privileged`, `-u` or `-d`, is refused:

```text
error: homenv exec does not pass '--privileged' on to Docker. Allowed before the service name: -T, -e NAME=VALUE, -w DIR. Anything else belongs in the compose files, where 'homenv validate' sees it.
```

`-e` needs a value: a bare `-e NAME`, which would copy the value from your shell, is refused
with `-e needs NAME=VALUE`.

`exec` checks that the environment's containers were started by homenv from this folder. If
not, it stops with `'myapp-dev' was not started by homenv from this folder`.

What comes after the service name is the command, and is passed on as it is.

In a project that has not been used on this machine before, such as a fresh clone, `homenv exec`
asks once whether you want to work with it here. Without a terminal it refuses with
`nobody has approved this project on this machine yet`. The same happens when the project's
agent files (`.claude/settings.json`, `.mcp.json`, hooks, commands, agents, skills) changed
since you approved them. See [`homenv trust`](trust.md).

## Arguments and options

| Name | Meaning |
|---|---|
| `--env ENV` | Environment to use. Default `dev`; inside a [`seed`](seed.md) command, the environment being seeded. Must be the first argument, before any other option |
| `-T`, `--no-TTY` | Do not allocate a terminal. For scripts and pipes |
| `-e NAME=VALUE`, `--env-var NAME=VALUE` | Set one variable for this command. Can be repeated |
| `-w DIR`, `--workdir DIR` | Folder inside the container to run in |
| `SERVICE` | Service whose container to use. It must be a plain service name with a running container |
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
2. It reads the options before the service name and stops on one that is not allowed. It
   checks that the service name holds only letters, digits, dots, dashes and underscores.
3. It runs `docker compose -p <name> exec`, the allowed options, then `SERVICE COMMAND...`.
   Docker Compose reports a service that does not exist or is not running.

No compose file is read and nothing is rebuilt. The command runs in the container as
[`homenv up`](up.md) created it, with the variables and mounts it already has.

## See also

- [`homenv run`](run.md) for a fresh container

---

[← homenv run](run.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv build →](build.md)
