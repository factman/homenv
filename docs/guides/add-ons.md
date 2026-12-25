---
title: Adding services
parent: Guides
nav_order: 9
---

# Adding services

[`homenv add`](../commands/add.md) drops a ready-made service into a project: a database, a
cache, storage buckets, a mail catcher, a queue, a search engine. Each one works as
added, keeps its data in the project folder and stays private to the project.

```bash
homenv add postgres
```

```bash
homenv up dev
```

Your app's service now has `DATABASE_URL` in its environment and starts after the database is
ready.

## What is on offer

| Name | Kind | What it is | Your app receives | Optional settings |
|---|---|---|---|---|
| `postgres` | database | PostgreSQL 17 | `DATABASE_URL` | `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB`, `POSTGRES_MEM` |
| `mysql` | database | MySQL 8.4 | `DATABASE_URL` | `MYSQL_USER`, `MYSQL_PASSWORD`, `MYSQL_DATABASE`, `MYSQL_MEM` |
| `mariadb` | database | MariaDB 11 | `DATABASE_URL` | `MARIADB_USER`, `MARIADB_PASSWORD`, `MARIADB_DATABASE`, `MARIADB_MEM` |
| `mongo` | database | MongoDB 8 | `MONGODB_URL` | `MONGO_USER`, `MONGO_PASSWORD`, `MONGO_DATABASE`, `MONGO_MEM` |
| `redis` | cache | Redis 7, saved to disk | `REDIS_URL` | `REDIS_MEM` |
| `valkey` | cache | Valkey 8, the open-source Redis-compatible store | `REDIS_URL` | `VALKEY_MEM` |
| `memcached` | cache | Memcached, memory only | `MEMCACHED_URL` | `MEMCACHED_MEM` |
| `storage` | storage | S3-compatible buckets. Each bucket is a folder in the project's data | `S3_ENDPOINT`, `S3_ACCESS_KEY`, `S3_SECRET_KEY`, `S3_REGION` | `S3_ACCESS_KEY`, `S3_SECRET_KEY`, `STORAGE_MEM` |
| `mailpit` | email | Catches every email your app sends and shows it on a web page | `SMTP_HOST`, `SMTP_PORT`, `SMTP_URL` | `MAILPIT_MEM` |
| `rabbitmq` | queue | RabbitMQ 4 with its management page | `AMQP_URL` | `RABBITMQ_USER`, `RABBITMQ_PASSWORD`, `RABBITMQ_MEM` |
| `nats` | queue | NATS messaging with JetStream persistence | `NATS_URL` | `NATS_MEM` |
| `meilisearch` | search | Meilisearch full-text search | `MEILI_URL`, `MEILI_MASTER_KEY` | `MEILI_MASTER_KEY`, `MEILI_MEM` |
| `adminer` | tool | A web page for browsing a SQL database | none | `ADMINER_SERVER`, `ADMINER_MEM` |

Run `homenv add` with no name for the same list from the command itself.

### Image versions

The images are named in homenv itself and change only with a homenv release.

| Pinned to an exact version | Image |
|---|---|
| `adminer` | `adminer:6.3.2` |
| `mailpit` | `axllent/mailpit:v1.35.1` |
| `meilisearch` | `getmeili/meilisearch:v1.60.2` |
| `storage` | `versity/versitygw:v1.12.0` |

| Follows a major or minor line | Image |
|---|---|
| `postgres` | `postgres:17-alpine` |
| `mysql` | `mysql:8.4` |
| `mariadb` | `mariadb:11` |
| `mongo` | `mongo:8` |
| `redis` | `redis:7-alpine` |
| `valkey` | `valkey/valkey:8-alpine` |
| `memcached` | `memcached:1.6-alpine` |
| `rabbitmq` | `rabbitmq:4-management-alpine` |
| `nats` | `nats:2-alpine` |

An image on a line receives that line's patch releases when Docker pulls it again, so two
machines can run slightly different patch versions. To fix one exactly, edit the `image:` line
in `compose.d/NAME.yaml`: the file is yours.

## How it works

`homenv add NAME` writes one file, `compose.d/NAME.yaml`. Every environment loads the files in
`compose.d/`, so dev and prod each get their own copy of the service with their own data in
`.homenv/data/<env>/NAME/`.

The file has two parts: the service itself, and a few lines for each service it is connected
to (the connection variable and a `depends_on`). It is an ordinary compose file and yours to
edit.

## Connecting to the right service

By default the new service is connected to the project's main service. In a project with
several services, name the ones that need it:

```bash
homenv add postgres --to api
```

```bash
homenv add redis --to api,worker
```

## Settings and credentials

Every add-on has working defaults, including credentials (`app` / `localdev`). These defaults
are the same on every machine that runs homenv, so they are for local use only. That is safe
here because an added service publishes no port: only the containers of the same environment
reach it. In the bundle from [`homenv package`](../commands/package.md) the passwords and keys
have no default and must be set before the bundle starts.
Sizes go in `homenv.yaml`, credentials in a `.env` file:

```yaml
# homenv.yaml
config:
  dev:
    POSTGRES_MEM: 512m
```

```bash
# .env.local
POSTGRES_PASSWORD=something-else
```

### Added services do not see your app's variables

homenv passes the variables from your `.env` files into your own services. Added services are
left out: a database has no use for your Stripe key. Each add-on carries this label, which is
what opts it out:

```yaml
labels:
  homenv.inject_env: "false"
```

The add-on's own settings still work, because they are `${NAME}` references in its compose
file, and those see every variable. So `POSTGRES_PASSWORD` in `.env.local` still sets the
database's password. Put the same label on a service of your own to opt it out as well. See
[Settings and variables](../configuration/environment-variables.md).

A database keeps the password it was first started with. To change it later, change it inside
the database too, or delete that service's folder in `.homenv/data/<env>/` and start again.

## Web pages

Add-ons with a web page get an address automatically, because `homenv add` lists them under
`routes`:

| Add-on | Page |
|---|---|
| `mailpit` | The inbox of caught emails |
| `rabbitmq` | The management page (sign in with the RabbitMQ user and password) |
| `meilisearch` | The search preview |
| `adminer` | The database browser |

[`homenv url`](../commands/url.md) prints them and `homenv open dev mailpit` opens one.
Pass `--no-route` to keep a page private.

On your machine these pages listen on `127.0.0.1` like every route. In a bundle they are bound
to `127.0.0.1` on the server too, so they are not open to the internet. Reach them through an
SSH tunnel. See [Deploying](deploying.md).

## Starting data

A fresh database is empty. List the commands that fill it under `seed` in `homenv.yaml`, and
homenv runs them once on each environment's first start:

```yaml
seed:
  - homenv exec app npm run db:migrate
  - homenv exec app npm run db:seed
```

See [`homenv seed`](../commands/seed.md). To save and restore everything the added services
hold, see [`homenv snapshot`](../commands/snapshot.md).

## More than one of a kind

```bash
homenv add redis --as sessions
```

The second copy is named `sessions`, with its own data and its own address
(`redis://sessions:6379`). Rename the variable it sets in `compose.d/sessions.yaml` so the two
do not both arrive as `REDIS_URL`.

## Removing one

```bash
homenv remove mailpit
```

The data folder is kept until you delete it.

## Something that is not on the list

Write the service in `compose.yaml` yourself. See
[Editing compose files](compose-files.md) for the rules and common recipes.

---

[← Editing compose files](compose-files.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Deploying →](deploying.md)
