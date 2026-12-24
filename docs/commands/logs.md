---
title: homenv logs
parent: Commands
nav_order: 16
---

# homenv logs

Follow the logs of an environment.

## Synopsis

```text
homenv logs [ENV] [SERVICE...]
```

## Description

Prints the last 100 lines of each service and keeps following. Press Ctrl-C to stop following; the environment keeps running.

## Arguments and options

| Name | Meaning |
|---|---|
| `ENV` | Environment name. Defaults to `dev` |
| `SERVICE...` | Only these services. Give `ENV` first when naming services |

## Examples



```bash
homenv logs
```

One service:

```bash
homenv logs dev api
```

---

[← homenv env](env.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv run →](run.md)
