---
title: homenv env
parent: Commands
nav_order: 15
---

# homenv env

Show which env files an environment loads.

## Synopsis

```text
homenv env [ENV]
```

## Description

Lists the env files found for the environment in the order they are applied, with the
variable names in each. Values are never printed, so it is safe to share the output.

## Arguments and options

| Name | Meaning |
|---|---|
| `ENV` | Environment name. Defaults to `dev` |

## Examples



```bash
homenv env
```



```bash
homenv env prod
```

## See also

- [Environment variables](../configuration/environment-variables.md)

---

[← homenv url](url.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv logs →](logs.md)
