---
title: homenv exec
parent: Commands
nav_order: 18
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
| `--env ENV` | Environment to use. Default `dev`. Must come before `SERVICE` |
| `SERVICE` | Service whose container to use |
| `COMMAND...` | Command and arguments |

## Examples

Open a shell:

```bash
homenv exec app sh
```

Query the database of the Postgres add-on:

```bash
homenv exec db psql -U app app
```

## See also

- [`homenv run`](run.md) for a fresh container

---

[← homenv run](run.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv build →](build.md)
