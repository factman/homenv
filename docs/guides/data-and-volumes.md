---
title: Data and volumes
parent: Guides
nav_order: 5
---

# Data and volumes

Where an environment keeps its data, and how to fill, save and reset it.

## In short

| Need | Use |
|---|---|
| Keep data | Mount it under `${HOMENV_DATA}`, which is `.homenv/data/<env>/` |
| Fill a new environment | A `seed` list in `homenv.yaml` |
| An undo point | [`homenv snapshot`](../commands/snapshot.md) |
| Move one database | [`homenv db dump`](../commands/db.md), `db restore`, `db copy` |
| Start over | `homenv down dev`, then delete `.homenv/data/dev` |

Dev and prod never share data.

## Keep data in the project folder

```yaml
services:
  db:
    image: postgres:17-alpine
    volumes:
      - ${HOMENV_DATA}/db:/var/lib/postgresql/data
```

Put only things that can be rebuilt under `${HOMENV_DATA}/cache`: snapshots leave that folder
out.

## Starting data

```yaml
seed:
  - homenv exec app npm run db:migrate
  - homenv exec app npm run db:seed
```

homenv runs the list once, after an environment's first successful start.
[`homenv seed`](../commands/seed.md) runs it again on demand.

## Snapshots and backups

```bash
homenv snapshot save before-migration
```

```bash
homenv snapshot restore dev before-migration
```

| Use | For |
|---|---|
| A snapshot | An undo point on this machine: everything, fast, same versions |
| A database dump | Moving one database elsewhere: portable SQL, works across versions |

## Good to know

- Seed commands run on your machine, in every environment, `prod` included. They run only
  after you approved them with [`homenv trust`](../commands/trust.md). A script with demo data
  must skip `prod` itself (`HOMENV_ENV` holds the name).
- Named volumes are refused by default. `named_volumes: true` needs your approval, and
  snapshots do not cover them.
- A restore replaces all current data of the environment. It asks first.
- Nothing here is encrypted. Treat a snapshot or a dump like the database itself.
- homenv stops when `.homenv` or one of its folders is a symbolic link.

## More detail

- [Data, volumes and snapshots](../reference/data-and-snapshots.md): named volumes, seeding
  rules, the snapshot table, what is not protected.
- [`homenv snapshot`](../commands/snapshot.md), [`homenv db`](../commands/db.md),
  [`homenv seed`](../commands/seed.md), [`homenv destroy`](../commands/destroy.md).

---

[← Memory](memory.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Branches and environments →](branching.md)
