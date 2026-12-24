---
title: Data and volumes
parent: Guides
nav_order: 5
---

# Data and volumes

## Bind mounts under `HOMENV_DATA`

By default, anything a service must keep is mounted from the project folder:

```yaml
services:
  db:
    image: postgres:17-alpine
    volumes:
      - ${HOMENV_DATA}/db:/var/lib/postgresql/data
```

`HOMENV_DATA` is `.homenv/data/<env>/`, so dev and prod never share data. You can see the
files, back them up by copying, and remove them by deleting the folder.

## Named volumes

Refused by default. To allow them:

```yaml
named_volumes: true
```

| | Bind mounts (default) | Named volumes |
|---|---|---|
| Cleanup | Delete the folder | Needs `homenv destroy --data` |
| Visibility | Plain files in the project | Inside Docker; needs Docker commands |
| Speed on macOS | Slower for databases and large dependency folders | Faster |
| Behaviour | Mac filesystem quirks can show | Behaves like Linux |

With named volumes on, run [`homenv destroy --data`](../commands/destroy.md) before deleting a
project folder, or the volumes stay behind inside Docker.

## Resetting an environment's data

```bash
homenv down dev
```

Then delete `.homenv/data/dev` and start again.

## Backups

[`homenv db dump`](../commands/db.md) saves an environment's database to a file in
`.homenv/backups/`, `homenv db restore` loads one, and `homenv db copy prod dev` brings one
environment's data into another.

---

[← Memory](memory.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Branches and environments →](branching.md)
