---
title: homenv run
parent: Commands
nav_order: 22
---

# homenv run

Run a one-off command in a fresh container of a service.

## Synopsis

```text
homenv run [--env ENV] SERVICE [COMMAND...]
```

## Description

Starts a new container from the service's definition, runs the command, and removes the
container. The environment does not need to be up. Use it for installs, migrations, generators
and tests.

## Arguments and options

| Name | Meaning |
|---|---|
| `--env ENV` | Environment to use. Default `dev`; inside a [`seed`](seed.md) command, the environment being seeded. Must come before `SERVICE` |
| `SERVICE` | Service to run in |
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
3. It runs `docker compose -p <name> run --rm SERVICE COMMAND...`.

It does not run the rule checks, pick new localhost ports or start the proxy.

## Notes

Install dependencies this way, not with `npm install` on the host: native modules differ between macOS and the Linux containers.

---

[← homenv logs](logs.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv exec →](exec.md)
