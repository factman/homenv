---
title: homenv snapshot
parent: Commands
nav_order: 27.3
---

# homenv snapshot

Save all data of an environment, and go back to it later.

## Synopsis

```text
homenv snapshot save [ENV] [NAME] [--no-wait]
homenv snapshot restore ENV NAME [--yes] [--no-wait]
homenv snapshot list
homenv snapshot delete ENV NAME
```

`snapshot ls` and `snapshot rm` are short for `snapshot list` and `snapshot delete`.

## Description

A snapshot is a compressed copy of an environment's whole data folder, `.homenv/data/<env>/`:
every database, uploaded files, search indexes and queues, as they are on disk. It is stored as
`.homenv/snapshots/<env>/<name>.tar.gz`.

One folder is left out: `.homenv/data/<env>/cache`. The Go, Rust and Deno templates keep module
and build caches there (`${HOMENV_DATA}/cache`), and a cache is made again when needed. `save`
prints `Left out: the build cache in .homenv/data/<env>/cache (it is made again when needed).`
A project that has a service named `cache` is the exception: that folder is then the
service's data, and it is saved and restored like the rest.
So put only things that can be rebuilt under `${HOMENV_DATA}/cache`. Everything else under the
data folder is saved.

Take one before a risky change, such as a migration or a bulk delete. If it goes wrong, restore
the snapshot and the environment is back where it was.

| Form | What it does |
|---|---|
| `homenv snapshot save [ENV] [NAME]` | Saves the data of `ENV`. The environment is stopped while its files are copied, then started again. The command returns when its routed services answer |
| `homenv snapshot restore ENV NAME` | **Replaces all current data of `ENV`** with the snapshot, except the `cache` folder. Asks first. A running environment is started again, and the command returns when its routed services answer |
| `homenv snapshot list` | Lists the project's snapshots: environment, name, size and when it was saved |
| `homenv snapshot delete ENV NAME` | Deletes one snapshot file |

### Snapshot or database dump

| | `homenv snapshot` | [`homenv db dump`](db.md) |
|---|---|---|
| Covers | Everything in the data folder, for every service | One database |
| Format | The files byte for byte, compressed | Portable SQL (an archive for MongoDB) |
| Speed | Fast: a file copy | Depends on the database size |
| Restores into | The same service versions only | Another version, another machine, another environment |
| Environment while saving | Stopped for the copy | Keeps running |

Use a snapshot as an undo point on your own machine. Use a dump to move data somewhere else.

When a script or a coding agent starts `homenv snapshot restore` or `homenv snapshot delete` without a terminal, `--yes` is not taken as
your consent. The command stops with `This command waits for a person` and exit status 4 until
you ran [`homenv approve`](approve.md) in your own terminal. Then the same command is run again.
`homenv setup --agent-confirm off` switches this step off for the machine.

## Arguments and options

| Name | Meaning |
|---|---|
| `ENV` | Environment name. For `save` it defaults to `dev`; `restore` and `delete` need it |
| `NAME` | The snapshot's name: letters, digits, dots, dashes and underscores, starting with a letter or digit. Checked by `save`, `restore` and `delete`. For `save` it defaults to a timestamp such as `20270102-101500` |
| `--yes` | `restore` only: do not ask before replacing the data. Required when there is no terminal |
| `--no-wait` | `save` and `restore`: after starting a running environment again, do not wait until its routed services answer |

`homenv snapshot save NAME` with one argument that is not an environment saves `dev` under that
name.

## Examples

Save dev before a migration:

```bash
homenv snapshot save before-migration
```

```text
Pausing myapp-dev while its data is copied...
Starting myapp-dev again...
  app is answering
Ready.
Saved the data of 'dev' as snapshot 'before-migration' (42m).
Go back to it with: homenv snapshot restore dev before-migration
```

Save staging with a timestamp as the name:

```bash
homenv snapshot save staging
```

Save prod under a name:

```bash
homenv snapshot save prod release-1.4
```

See what exists:

```bash
homenv snapshot list
```

```text
ENVIRONMENT  NAME              SIZE  SAVED
dev          before-migration  42m   2027-01-02 10:15
```

Go back:

```bash
homenv snapshot restore dev before-migration
```

Delete one:

```bash
homenv snapshot delete dev before-migration
```

## How it works

`save`:

1. It checks the name, that `.homenv/data/<env>` exists, and that no snapshot of that name
   exists yet. It never overwrites a snapshot.
2. If the environment is running it runs `docker compose -p <project>-<env> stop`. A database
   must be stopped while its files are copied, or the copy can be unusable.
3. It runs a small helper container (`alpine:3.25.1`) with the data folder mounted read-only and the
   snapshot folder mounted for writing, and runs `tar -czf` in it with `umask 077`, so the
   snapshot file is readable by its owner only. Everything directly under the data folder goes
   in, except a folder named `cache`. A container is used because database files
   belong to other users, which your own user often cannot read.
4. If the environment was running, it runs `docker compose start`, writes the proxy's route
   file again, because the containers have new addresses, and waits until each routed service
   answers. It prints `Starting <name> again...`, `<service> is answering` and `Ready.`
   `--no-wait` skips the wait. If the copy fails, the partial file is deleted and the
   environment is started again.

`restore`:

1. It checks the name and that the snapshot file exists, says what will be lost, and asks. Without a terminal
   it refuses unless `--yes` is given.
2. It stops the environment if it is running.
3. The helper container deletes everything in `.homenv/data/<env>` except the `cache` folder,
   and unpacks the snapshot there with `tar -xzf`.
4. It starts the environment again if it was running, in the same way as `save`: it writes the
   route file again and waits until the routed services answer, unless `--no-wait` is given.

`list` reads `.homenv/snapshots/*/*.tar.gz`. `delete` checks the name and removes one file.
Neither needs Docker.

Every form first checks that `.homenv`, `.homenv/data`, `.homenv/data/<env>`,
`.homenv/snapshots` and `.homenv/snapshots/<env>` are real folders, and that no file under
`.homenv/snapshots` is a link. If one is a symbolic link, homenv stops with
`... is a symbolic link`, so a restore or delete never touches files outside the project. A name with a slash or `..` in it is refused for the same reason.

## Notes

- **Same versions only.** A snapshot holds a database's own files. PostgreSQL 17 files do not
  open in PostgreSQL 16 or 18. To move data across versions, use [`homenv db dump`](db.md).
- **The build cache is not covered.** `.homenv/data/<env>/cache` is left out by `save` and left
  in place by `restore`. Do not keep data you need in a folder of that name.
- **Named volumes are not covered.** A snapshot copies `.homenv/data/<env>` and nothing else.
  In a project with `named_volumes: true`, data kept in Docker volumes is not in the snapshot.
- **Kept on `destroy`.** [`homenv destroy`](destroy.md) keeps `.homenv/snapshots`, with or
  without `--data`, and says so. Snapshots are removed only by `homenv snapshot delete` or by
  deleting the folder. `.homenv/` is git-ignored, so they are never committed.
- **The seed marker travels with the data.** `.homenv/data/<env>/.seeded` is part of a snapshot,
  so a restored environment is not seeded again. See [`homenv seed`](seed.md).
- **Helper image.** Set `HOMENV_HELPER_IMAGE` in your shell to use another image than
  `alpine:3.25.1`. It needs `sh`, `tar` and `find`.
- **Not encrypted.** A snapshot holds the data as it is on disk, passwords and personal data
  included. The file is created readable by its owner only, but treat it like the database
  itself. See [Security](../guides/security.md).
- A snapshot is as large as the compressed data. Old ones are not removed for you.

## See also

- [homenv db](db.md)
- [Data and volumes](../guides/data-and-volumes.md)

---

[← homenv db](db.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv package →](package.md)
