---
title: homenv list
parent: Commands
nav_order: 5
---

# homenv list

Show every homenv environment on the machine, with memory use.

## Synopsis

```text
homenv list [--json]
homenv ls [--json]
```

## Description

One row per service, across all projects: environment, service, state, current memory use
against its limit, and addresses. Use it to see what is running and what to stop.

## Arguments and options

| Name | Meaning |
|---|---|
| `--json` | Print a JSON array instead of the table |

## Examples

```bash
homenv list
```

For a script or a coding agent:

```bash
homenv list --json
```

```json
[{"environment":"myapp-dev","service":"app","state":"running","memory":"61MiB / 768MiB","url":"http://myapp-dev.localhost","local_url":"http://localhost:3000"},
 {"environment":"myapp-dev","service":"postgres","state":"running","memory":"28MiB / 512MiB","url":null,"local_url":null}]
```

`memory`, `url` and `local_url` are `null` when there is nothing to show: a stopped container,
or a service without a route. With no environments at all, the output is `[]`.

## How it works

It reads everything from Docker, not from project folders, so it works from anywhere.

1. `docker ps -a --filter label=homenv.project` returns every container that
   [`homenv up`](up.md) created, running or stopped.
2. Each row is built from the container's labels: the Compose project name (the environment),
   the Compose service name, and the `homenv.localurl` and `homenv.url` labels written at `up`.
3. One `docker stats --no-stream` call gives the memory figures, matched to the rows by
   container ID. A stopped container shows `-`.

Because the addresses come from labels, they are the ones from the last `up`. An environment
whose project folder was moved or deleted still shows here; [`homenv prune`](prune.md) removes
those.

## See also

- [`homenv status`](status.md) for one project
- [Memory](../guides/memory.md)

---

[← homenv templates](templates.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv prune →](prune.md)
