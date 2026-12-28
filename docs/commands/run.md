---
title: homenv run
parent: Commands
nav_order: 22
---

# homenv run

Run a one-off command in a fresh container of a service.

## Synopsis

```text
homenv run [--env ENV] [-T] [--no-deps] [-e NAME=VALUE] [-w DIR] SERVICE [COMMAND...]
```

## Description

Starts a new container from the service's definition, runs the command, and removes the
container. The environment does not need to be up. Use it for installs, migrations, generators
and tests.

Docker options are not passed through. Only `-T`, `--no-deps`, `-e NAME=VALUE` and `-w DIR` may
come before the service name. Any other option there, such as `-v`, `--privileged`, `-u`,
`--entrypoint` or `-d`, is refused, because with it a command could mount any folder of your
machine or ask for full privileges:

```text
error: homenv run does not pass '-v' on to Docker. Allowed before the service name: -T, --no-deps, -e NAME=VALUE, -w DIR. Anything else belongs in the compose files, where 'homenv validate' sees it.
```

`-e` needs a value. A bare `-e NAME` would copy the value from your shell into the container,
so it is refused:

```text
error: -e needs NAME=VALUE (a bare name would copy the value from your shell)
```

What comes after the service name is the command, and is passed on as it is. The service must
be one of the project's services.

`run` stops when the compose files have errors, or hold settings that need your approval and do
not have it. See [`homenv trust`](trust.md).

In a project that has not been used on this machine before, such as a fresh clone, `homenv run`
asks once whether you want to work with it here. Without a terminal it refuses with
`nobody has approved this project on this machine yet`. The same happens when the project's
agent files (`.claude/settings.json`, `.mcp.json`, hooks, commands, agents, skills) changed
since you approved them. See [`homenv trust`](trust.md).

## Arguments and options

| Name | Meaning |
|---|---|
| `--env ENV` | Environment to use. Default `dev`; inside a [`seed`](seed.md) command, the environment being seeded. Must be the first argument, before any other option |
| `-T`, `--no-TTY` | Do not allocate a terminal. For scripts and pipes |
| `--no-deps` | Do not start the services this one depends on |
| `-e NAME=VALUE`, `--env-var NAME=VALUE` | Set one variable for this command. Can be repeated |
| `-w DIR`, `--workdir DIR` | Folder inside the container to run in |
| `SERVICE` | Service to run in. Must be a service of the project |
| `COMMAND...` | Command and arguments. Default: the service's own command |

## Examples

Add a dependency inside the container:

```bash
homenv run app npm install zod
```

Run tests:

```bash
homenv run api npm test
```

Run with a variable set, in another folder of the container:

```bash
homenv run -e CI=1 -w /app/packages/core app npm test
```

Run the built CLI of a CLI template:

```bash
homenv run --env prod app --help
```

## How it works

1. It reads `homenv.yaml`. For an environment that has a branch under `branches`, it exports
   that branch again with `git archive` into `.homenv/build/<env>/src`, so the command runs
   against the committed files.
2. It resolves the compose files the same way [`homenv up`](up.md) does and writes
   `.homenv/run/<name>.yaml` again. The fresh container therefore gets the same `.env`
   variables, memory limit and mounts as the service.
3. It checks that `SERVICE` is one of the resolved services, runs the rule checks without
   printing them, and stops on an error (`the compose files have errors: run 'homenv validate dev'`).
4. It stops if the compose files hold a setting that is never started, or settings that need
   approval and are not approved for this environment. On a terminal it asks instead.
5. It runs `docker compose -p <name> run --rm`, the allowed options, then `SERVICE COMMAND...`.

It does not pick new localhost ports or start the proxy.

## Notes

Install dependencies this way, not with `npm install` on the host: native modules differ between macOS and the Linux containers.

---

[← homenv logs](logs.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv exec →](exec.md)
