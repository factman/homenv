---
title: homenv add
parent: Commands
nav_order: 25
---

# homenv add

Add a ready-made service to the project: a database, cache, storage, mail catcher and more.

## Synopsis

```text
homenv add [NAME] [--to SERVICE[,SERVICE]] [--as SERVICE_NAME] [--no-route]
```

`homenv add --list` is the same as `homenv add` with no name.

## Description

Without a name it lists the services on offer. With one, it writes `compose.d/<name>.yaml`,
which every environment of the project loads. The service starts on the next
[`homenv up`](up.md).

A service that your app talks to is **connected**: the app's service gets the address as an
environment variable (for example `DATABASE_URL`) and waits for it to be ready. By default the
connected service is the project's main service; `--to` picks others.

A service with a web page (the mail catcher, the queue's management page) also gets a line under
`routes` in `homenv.yaml`, so it has an address like any other.

Each service works as added, with local-only default credentials. See
[Adding services](../guides/add-ons.md) for the list and the settings of each.

## Arguments and options

| Name | Meaning |
|---|---|
| `NAME` | The add-on to add. Leave out to list them |
| `--to SERVICE` | Service or services (comma-separated) that receive the connection variables. Defaults to the main service |
| `--as SERVICE_NAME` | Name the new service differently, for example to add a second Redis |
| `--no-route` | Do not add the service's web page to `routes` |

## Examples

See what is on offer:

```bash
homenv add
```

Add PostgreSQL to the main service:

```bash
homenv add postgres
```

Add Redis for the API of a two-service project:

```bash
homenv add redis --to api
```

Add a second Redis under another name:

```bash
homenv add redis --as sessions
```

## How it works

1. With no name, it reads `addons/services/*/addon.conf` in the homenv install and prints the
   table. Nothing else happens.
2. With a name, it finds the add-on folder. An add-on is three files: `addon.conf` (description
   and settings), `service.yaml` (the service itself) and, for a service that others connect to,
   `connect.yaml` (what a connected service receives).
3. It stops if `compose.d/<name>.yaml` already exists. `--as` gives the new service another name.
4. It writes `compose.d/<name>.yaml`: the contents of `service.yaml`, then one block per
   connected service holding `connect.yaml`. The placeholder `__NAME__` in those files becomes
   the service name.
5. If `addon.conf` names a web page port and you did not pass `--no-route`, it appends
   `<name>:<port>` to the `routes` list in `homenv.yaml`. When the project had exactly one route
   and no `main`, it also writes `main:` for that service, so your app keeps the root name.

No Docker command runs. On the next `homenv up`, every `compose.d/*.yaml` file is passed to
Compose after `compose.yaml` and `compose.<env>.yaml`.

## Notes

Added services do not receive your app's `.env` variables: each carries the label
`homenv.inject_env: "false"`. Their own settings, such as `POSTGRES_PASSWORD`, still come from
`${NAME}` references, so a value in `.env.local` still applies. See
[Settings and variables](../configuration/environment-variables.md).

The file in `compose.d/` is yours to edit. Data is kept in `.homenv/data/<env>/<name>/`, so each
environment has its own.

## See also

- [homenv remove](remove.md)
- [Adding services](../guides/add-ons.md)

---

[← homenv build](build.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv remove →](remove.md)
