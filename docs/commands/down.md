---
title: homenv down
parent: Commands
nav_order: 11
---

# homenv down

Stop an environment and remove its containers.

## Synopsis

```text
homenv down [ENV] [--all]
```

## Description

Stops and removes the containers and the private network. Data under `.homenv/data/<env>/` is kept, and so are the built images.

## Arguments and options

| Name | Meaning |
|---|---|
| `ENV` | Environment name. Defaults to `dev` |
| `--all` | Run in every homenv project at or below the current folder (useful in monorepos) |

## Examples



```bash
homenv down dev
```

Everything in a monorepo:

```bash
homenv down dev --all
```

## See also

- [`homenv destroy`](destroy.md) to remove images and data too

---

[← homenv stop](stop.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv restart →](restart.md)
