---
title: homenv restart
parent: Commands
nav_order: 15
---

# homenv restart

Restart the services of a running environment.

## Synopsis

```text
homenv restart [ENV] [SERVICE...] [--all]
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
| `--all` | Run in every homenv project at or below the current folder |

## Examples



```bash
homenv restart dev
```

One service:

```bash
homenv restart dev api
```

## How it works

1. It reads `homenv.yaml` only to work out the Compose project name: `<project>-<env>`, plus a
   suffix in a linked git worktree.
2. It runs `docker compose -p <name> restart`, followed by any service names you gave.
3. If the environment has a route file, `~/.config/homenv/dynamic/routes-<name>.yaml`, it
   writes the file again. A restarted container can come back with another IP address, and the
   proxy routes by address.

No compose file is read and `.homenv/run/<name>.yaml` is not written again. The containers
restart exactly as they were created, which is why a change to the compose files, the `.env`
files or `homenv.yaml` needs [`homenv up`](up.md).

---

[← homenv down](down.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv status →](status.md)
