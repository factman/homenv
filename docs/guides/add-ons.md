---
title: Adding services
parent: Guides
nav_order: 9
---

# Adding services

[`homenv add`](../commands/add.md) drops a ready-made service into a project. It works as
added, keeps its data in the project folder and stays private to the project.

## In short

| Kind | Names |
|---|---|
| Database | `postgres`, `mysql`, `mariadb`, `mongo` |
| Cache | `redis`, `valkey`, `memcached` |
| Storage | `storage` (S3-compatible buckets) |
| Email | `mailpit` |
| Queue | `rabbitmq`, `nats` |
| Search | `meilisearch` |
| Tool | `adminer` |

Run `homenv add` with no name for the list.

## Add one

```bash
homenv add postgres
```

```bash
homenv up dev
```

Your app's service now has `DATABASE_URL` and starts after the database is ready.

| Want | Command |
|---|---|
| Connect it to chosen services | `homenv add redis --to api,worker` |
| A second copy under another name | `homenv add redis --as sessions` |
| Keep a web page private | `homenv add mailpit --no-route` |
| Remove it (the data folder is kept) | `homenv remove mailpit` |

## User names and passwords

Every add-on starts with a default user and password, such as `app` and `localdev`. To see
what a project uses:

```bash
homenv env dev
```

It shows each setting with its default, and for a value you set only the file it is set in.
It never prints a value you set.

Set your own in `.env.local` (this machine only, never committed) or `.env.<env>`:

```bash
# .env.local
POSTGRES_PASSWORD=something-else
```

Sizes such as `POSTGRES_MEM` go under `config:` in `homenv.yaml`.

## Good to know

- The defaults are public placeholders, the same on every machine, not secrets. That is safe
  here because a database, cache or queue publishes no port: only the containers of the same
  environment reach it, and it never joins a [group](groups-and-links.md). The pages of
  Adminer, Mailpit, Meilisearch and RabbitMQ are routed like your app, so they have a
  localhost port unless routing is `domains`. See [Security](security.md).
- Never put a password in `homenv.yaml`, which is in git.
- Set every password yourself before anything is reachable from outside. A bundle from
  [`homenv package`](../commands/package.md) has no default passwords and does not start
  until each is set.
- A database keeps the password it was first started with. To change it later, change it
  inside the database too, or start with fresh data.
- Added services do not see your app's `.env` variables.

## More detail

- [Add-on settings](../reference/add-ons.md): every variable and default, image versions, web
  pages, how the compose file works.
- [`homenv add`](../commands/add.md), [`homenv env`](../commands/env.md#service-settings),
  [`homenv seed`](../commands/seed.md).
- Something that is not on the list: [Editing compose files](compose-files.md).

---

[← Editing compose files](compose-files.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Deploying →](deploying.md)
