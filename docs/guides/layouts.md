---
title: Project layouts
parent: Guides
nav_order: 7
---

# Project layouts

A project is a folder with a `homenv.yaml`. That one rule covers every repository shape.

## In short

| Shape | homenv form | Dev addresses | Quick start |
|---|---|---|---|
| Standalone repository | One `homenv.yaml` at the root | `myapp-dev.localhost` | [Standalone](../quick-start/standalone.md) |
| Monorepo, one product | One project, each app a service | `web.shop-dev.localhost`, `api.shop-dev.localhost` | [Monorepo](../quick-start/monorepo.md) |
| Monorepo, several products | One `homenv.yaml` per product | `billing-dev.localhost`, `portal-dev.localhost` | [Monorepo](../quick-start/monorepo.md) |
| Several repositories | One project per repository | `web-dev.localhost`, `api-dev.localhost` | [Polyrepo](../quick-start/polyrepo.md) |
| Several repositories, one system | The same, all in one `group:` | `web-dev.shop.localhost`, `api-dev.shop.localhost` | [Microservices](../quick-start/microservices.md) |

Prod drops the environment from the name: `myapp.localhost`, `web.shop.localhost`.

## Monorepo, one product

```text
shop/
├── homenv.yaml       routes: web:3000 and api:4000
├── compose.yaml
├── apps/web
└── apps/api
```

The services call each other by service name, for example `http://api:4000`.

## Monorepo, several products

```text
company/
├── products/billing/homenv.yaml
└── products/portal/homenv.yaml
```

Each product is a separate project. From the repository root, `--all` runs a command in each:

```bash
homenv up dev --all
```

## Several repositories, one system

```yaml
project: web
group: shop
links:
  - api
```

A container of `web` then calls `api` at `http://api.shop.internal:4000`. See
[Groups and links](groups-and-links.md).

## Choose by who makes the call

| Need | Form |
|---|---|
| Services that call each other from inside containers | One project, or one group with `links:` in the project that calls |
| A service only one other project may call, with no address for browsers | Its own project with `private:` and `allow:` |
| Only the browser calls the other project | `links:` alone, without a group |
| A shared database | One project |

## Good to know

- Projects are isolated. A container has no network path to another project's containers
  unless a group and a link that you approved open one.
- No container ever reaches another project's database or other added service.
- A browser calls another project at its public address, never at a service name. The API must
  allow the front end's origin (CORS).
- On Docker Desktop, `host.docker.internal` reaches published ports as a side effect. Do not
  build on it.

## More detail

- [Project layouts in detail](../reference/layouts.md): calls between projects, a front end
  and an API in two projects.
- [A monorepo in detail](../reference/monorepo.md) and
  [Several repositories in detail](../reference/polyrepo.md): addresses, limits, cookies, CORS.
- [How addresses are named](../reference/address-names.md).

---

[← Branches and environments](branching.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Groups and links →](groups-and-links.md)
