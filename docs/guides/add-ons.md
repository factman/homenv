---
title: Adding services
parent: Guides
nav_order: 9
---

# Adding services

[`homenv add`](../commands/add.md) drops a ready-made service into a project: a database, a
cache, storage buckets, a mail catcher, a queue, a search engine, a firewall. Each one works as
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
| `waf` | security | Web application firewall in front of one of your services | none | `WAF_PARANOIA`, `WAF_MEM` |

Run `homenv add` with no name for the same list from the command itself.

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

Every add-on has working defaults, including local-only credentials (`app` / `localdev`).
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
| `waf` | Your app, seen through the firewall |

[`homenv url`](../commands/url.md) prints them and `homenv open dev mailpit` opens one.
Pass `--no-route` to keep a page private.

## The firewall

`homenv add waf --to web` puts ModSecurity with the OWASP Core Rule Set in front of the `web`
service. Requests to the firewall's address are checked and then passed on; requests that look
like attacks get a `403`. The plain address of `web` stays unfiltered, so you can compare the
two and see what a rule would block before you meet it in production.

`WAF_PARANOIA` sets how strict it is, from `1` (fewest false alarms) to `4`.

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
