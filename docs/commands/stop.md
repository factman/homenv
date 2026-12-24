---
title: homenv stop
parent: Commands
nav_order: 10
---

# homenv stop

Stop an environment and keep its containers.

## Synopsis

```text
homenv stop [ENV] [--all]
```

## Description

Stops the containers. Memory is released, the containers and data stay, and the next `homenv up` is quick. The environment keeps its localhost ports reserved.

## Arguments and options

| Name | Meaning |
|---|---|
| `ENV` | Environment name. Defaults to `dev` |
| `--all` | Run in every homenv project at or below the current folder (useful in monorepos) |

## Examples



```bash
homenv stop dev
```

Everything in a monorepo:

```bash
homenv stop dev --all
```

## See also

- [`homenv destroy`](destroy.md) to remove images and data too

---

[← homenv up](up.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv down →](down.md)
