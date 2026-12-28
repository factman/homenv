---
title: Data, volumes and snapshots
parent: Reference
nav_order: 8
---

# Data, volumes and snapshots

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

One name is special: `${HOMENV_DATA}/cache`. The Go, Rust and Deno templates keep module and
build caches there, and [snapshots](#snapshots) leave that folder out. Put only things that can
be rebuilt under `${HOMENV_DATA}/cache`. Anything else under the data folder is saved.

## Named volumes

Refused by default. To allow them:

```yaml
named_volumes: true
```

The setting needs your approval, because data can then live outside the project folder.
[`homenv validate`](../commands/validate.md) prints
`needs approval: homenv.yaml sets named_volumes: true`, and `homenv up` stops until you approved
it with [`homenv trust`](../commands/trust.md). A volume with a `name` that is not the
project's own, an `external` volume, a driver other than `local`, or `driver_opts` such as a
`device` path needs approval too.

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

They run in every environment, `prod` included. A seed script that adds demo data must skip
`prod` itself. `HOMENV_ENV` holds the name of the environment being seeded:

```bash
if [ "$HOMENV_ENV" != "prod" ]; then
  homenv exec app npm run db:demo-data
fi
```

Seeding belongs to an environment's first start. When you add a `seed` list to a project whose
environments already exist, they are not seeded on their next start: `homenv up` says so once.
Run `homenv seed dev` for each one that should get the data. Environments created afterwards
are seeded on their first start.

Seed commands run on your machine, so homenv runs them only after you approved them. In a
project you cloned, the first `homenv up` starts the environment and skips seeding until you
have run [`homenv trust`](../commands/trust.md).

## Snapshots

A snapshot is a compressed copy of an environment's whole data folder: every database, uploaded
files, search indexes and queues. The build cache in `.homenv/data/<env>/cache` is left out.

```bash
homenv snapshot save before-migration
```

```bash
homenv snapshot restore dev before-migration
```

| | |
|---|---|
| Stored in | `.homenv/snapshots/<env>/<name>.tar.gz` |
| While saving | The environment is stopped for the copy, then started again, so database files are consistent. The command returns when the routed services answer again; `--no-wait` skips that wait |
| Restore | Replaces all current data of the environment, except the `cache` folder. It asks first. A running environment is started again in the same way |
| Left out | `.homenv/data/<env>/cache`, the build cache. It is made again when needed |
| List and delete | `homenv snapshot list`, `homenv snapshot delete ENV NAME` |
| `homenv destroy` | Keeps snapshots, with or without `--data` |
| Named volumes | Not covered. A snapshot copies `.homenv/data/<env>` only |
| Names | Letters, digits, dots, dashes and underscores. Checked on `save`, `restore` and `delete` |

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

## What is not protected

- **Nothing here is encrypted.** The data folder, snapshots and database dumps hold your data
  as plain files. Snapshots and dumps are created readable by their owner only, but anyone who
  can read as you can read them. Treat a snapshot or a dump like the database itself, and do
  not put real customer data on a machine you would not trust with it.
- **Nothing leaves the project folder.** homenv creates and deletes folders under `.homenv`.
  If `.homenv` or one of its folders (`data`, `data/<env>`, `build`, `build/<env>`, `run`,
  `package`, `snapshots`, `snapshots/<env>`, `backups`) is a symbolic link, every project
  command stops with `... is a symbolic link` instead of following it. The same goes for
  `compose.d`, `homenv.yaml`, `.gitignore`, `.dockerignore`, the compose files, the `.env*`
  files at the project root, and any file under `.homenv` or `compose.d`. `.claude` and
  `AGENTS.md` may be links (`homenv init` alone refuses them). To keep data on another disk, move the whole project folder there.
- **A dump goes inside the project.** `homenv db dump --out FILE` writes only to a new file
  inside the project folder, and never over an existing one. Copy it elsewhere yourself.

See [Security](security-model.md).

---

[← Branches and environments in detail](branching.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Add-on settings →](add-ons.md)
