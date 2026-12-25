---
title: homenv db
parent: Commands
nav_order: 27
---

# homenv db

Back up, restore and copy an environment's database.

## Synopsis

```text
homenv db dump [ENV] [--service NAME] [--out FILE]
homenv db restore [ENV] FILE [--service NAME] [--yes]
homenv db copy FROM_ENV TO_ENV [--service NAME] [--yes]
```

## Description

Works with PostgreSQL, MySQL, MariaDB and MongoDB services, whether they came from
[`homenv add`](add.md) or you wrote them yourself. It finds the database service by its image and
uses the credentials the container was started with, so there is nothing to configure.

- `dump` writes the database to a file. Without `--out` the file goes to `.homenv/backups/`,
  named after the environment, the service and the time.
- `restore` loads a dump file. **It replaces what is in the database.**
- `copy` dumps one environment and restores it into another, for example to bring prod data
  into dev. **It replaces the target's database.**

The environment must be running. `restore` and `copy` ask for confirmation; `--yes` skips the
question.

## Arguments and options

| Name | Meaning |
|---|---|
| `ENV` | Environment name. Defaults to `dev` |
| `FILE` | The dump file to load |
| `FROM_ENV, TO_ENV` | Source and target environments for `copy` |
| `--service NAME` | Which database service, when the environment has more than one |
| `--out FILE` | Where `dump` writes. Defaults to a timestamped file in `.homenv/backups/` |
| `--yes` | Do not ask before overwriting |

## Examples

Back up the dev database:

```bash
homenv db dump
```

Back up prod to a file you name:

```bash
homenv db dump prod --out ~/backups/prod.sql
```

Load a backup into dev:

```bash
homenv db restore dev .homenv/backups/dev-postgres-20270102-101500.sql
```

Make dev look like prod:

```bash
homenv db copy prod dev
```

## How it works

1. It lists the running containers of the Compose project `<project>-<env>` and looks at their
   image names. A name containing `postgres`, `postgis`, `timescale` or `pgvector` counts as
   PostgreSQL; `mariadb`, `mysql` and `mongo` match their own. Exactly one service must match,
   or you pick one with `--service`.
2. It runs the database's own tool inside that container with `docker exec`. The user name,
   password and database name are read from the container's environment variables, the same
   ones the image used to create the database.
3. `dump` streams the tool's output to the file on your machine. A failed or empty dump is
   deleted. `restore` streams the file into the container.
4. `copy` dumps the source environment into `.homenv/backups/`, asks, then restores that file
   into the target. The dump file is kept.

| Database | Dump | Restore | Credentials read from |
|---|---|---|---|
| PostgreSQL | `pg_dump --clean --if-exists --no-owner` | `psql` | `POSTGRES_USER`, `POSTGRES_DB` |
| MySQL | `mysqldump` as root | `mysql` | `MYSQL_ROOT_PASSWORD`, `MYSQL_DATABASE` |
| MariaDB | `mariadb-dump` as root | `mariadb` | `MARIADB_ROOT_PASSWORD`, `MARIADB_DATABASE` |
| MongoDB | `mongodump --archive` | `mongorestore --drop --archive` | `MONGO_INITDB_ROOT_USERNAME`, `MONGO_INITDB_ROOT_PASSWORD` |

## Notes

SQL dumps are plain text; MongoDB dumps are an archive file. `.homenv/` is git-ignored, so backups
are not committed. [`homenv destroy`](destroy.md) leaves `.homenv/backups/` in place.

A dump is one database as portable SQL. To save everything an environment holds at once
(every database, uploaded files, search indexes), and go back to it quickly, use
[`homenv snapshot`](snapshot.md). `db copy` moves data between environments;
[`homenv promote`](promote.md) moves code.

## See also

- [homenv snapshot](snapshot.md)
- [Data and volumes](../guides/data-and-volumes.md)
- [homenv add](add.md)

---

[← homenv remove](remove.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv snapshot →](snapshot.md)
