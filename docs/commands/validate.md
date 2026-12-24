---
title: homenv validate
parent: Commands
nav_order: 20
---

# homenv validate

Check the compose files and homenv.yaml against the rules.

## Synopsis

```text
homenv validate [ENV] [--all]
```

## Description

Resolves the compose files exactly as `homenv up` would and reports every broken rule with
its fix. It checks the files on disk, for every environment unless you name one. `homenv up`
runs the same checks before starting anything.

## Arguments and options

| Name | Meaning |
|---|---|
| `ENV` | Check only this environment. Default: all of them |
| `--all` | Run in every homenv project at or below the current folder (useful in monorepos) |

## Examples



```bash
homenv validate
```

A whole monorepo:

```bash
homenv validate --all
```

## See also

- [Rules](../configuration/rules.md)

---

[← homenv build](build.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv check →](check.md)
