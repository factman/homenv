---
title: homenv restart
parent: Commands
nav_order: 12
---

# homenv restart

Restart the services of a running environment.

## Synopsis

```text
homenv restart [ENV] [SERVICE...]
```

## Description

Restarts the containers without rebuilding them. Use it after a change the dev server does
not pick up by itself. To apply changes to compose files, env files or `homenv.yaml`, run
[`homenv up`](up.md) instead.

## Arguments and options

| Name | Meaning |
|---|---|
| `ENV` | Environment name. Defaults to `dev` |
| `SERVICE...` | Restart only these services. Give `ENV` first when naming services |

## Examples



```bash
homenv restart dev
```

One service:

```bash
homenv restart dev api
```

---

[← homenv down](down.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv status →](status.md)
