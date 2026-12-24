---
title: homenv run
parent: Commands
nav_order: 17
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
| `--env ENV` | Environment to use. Default `dev`. Must come before `SERVICE` |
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

## Notes

Install dependencies this way, not with `npm install` on the host: native modules differ between macOS and the Linux containers.

---

[← homenv logs](logs.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv exec →](exec.md)
