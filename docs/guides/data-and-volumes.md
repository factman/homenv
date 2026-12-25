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

Then delete `.homenv/data/dev` and start again. The next `homenv up dev` counts as a first start,
so the `seed` commands run again.

## Starting data

An empty database is not much use. List the commands that fill a new environment under `seed`
in `homenv.yaml`:

```yaml
seed:
  - homenv exec app npm run db:migrate
  - homenv exec app npm run db:seed
```

homenv runs them once per environment, after its first successful start, and records that in
`.homenv/data/<env>/.seeded`. [`homenv seed`](../commands/seed.md) runs them again on demand.
Seed commands are for schema migrations, demo users, sample content, a search index or a storage
bucket. They hold no secrets, because `homenv.yaml` is committed.

## Snapshots

A snapshot is a compressed copy of an environment's whole data folder: every database, uploaded
files, search indexes and queues.

```bash
homenv snapshot save before-migration
```

```bash
homenv snapshot restore dev before-migration
```

| | |
|---|---|
| Stored in | `.homenv/snapshots/<env>/<name>.tar.gz` |
| While saving | The environment is stopped for the copy, then started again, so database files are consistent |
| Restore | Replaces all current data of the environment. It asks first |
| List and delete | `homenv snapshot list`, `homenv snapshot delete ENV NAME` |
| `homenv destroy` | Keeps snapshots, with or without `--data` |
| Named volumes | Not covered. A snapshot copies `.homenv/data/<env>` only |

A snapshot restores into the same service versions only. See
[`homenv snapshot`](../commands/snapshot.md).

## Backups

[`homenv db dump`](../commands/db.md) saves an environment's database to a file in
`.homenv/backups/`, `homenv db restore` loads one, and `homenv db copy prod dev` brings one
environment's data into another.

| Use | For |
|---|---|
| A snapshot | An undo point on this machine: everything, fast, same versions |
| A database dump | Moving one database elsewhere: portable SQL, works across versions |

---

[← Memory](memory.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Branches and environments →](branching.md)
