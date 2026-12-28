---
title: A monorepo in detail
parent: Reference
nav_order: 4
---

# A monorepo in detail

One repository can hold one product or several. homenv has a form for each:

| Repository | homenv form | Addresses |
|---|---|---|
| One product made of several apps | One project, each app a service | `web.shop.localhost`, `api.shop.localhost` |
| Several products | One project per product, each with its own `homenv.yaml` | `billing.localhost`, `portal.localhost` |
| Several products that form one system | One project per product, all in one [group](groups-and-links.md) | `billing.company.localhost`, `portal.company.localhost` |

## One product, several services

The example is a shop: a web front end, an API, a background worker and a database. It is one
project named `shop`.

### 1. Create the project

```bash
homenv new shop --template blank
```

```bash
cd shop
```

```text
shop/
├── homenv.yaml
├── compose.yaml
├── compose.dev.yaml
├── compose.prod.yaml
└── apps/
    ├── web/        its own Dockerfile and package.json
    ├── api/
    └── worker/
```

Put each app in its own folder with its own Dockerfile. Each Dockerfile has a `dev` and a
`prod` target, as in the [templates](../guides/templates.md).

### 2. Name the routes

```yaml
# homenv.yaml
version: 1
project: shop

routes:
  - web:3000
  - api:4000
main: web

branches:
  prod: main
```

`web` and `api` get addresses. `worker` and the database are not listed, so they stay private.

### 3. Describe the services

```yaml
# compose.yaml
services:
  web:
    build:
      context: ./apps/web
    environment:
      PORT: "3000"
      API_URL: ${HOMENV_URL_API}
    mem_limit: ${WEB_MEM:-512m}
  api:
    build:
      context: ./apps/api
    environment:
      PORT: "4000"
      CORS_ORIGINS: ${HOMENV_ORIGINS_WEB}
    mem_limit: ${API_MEM:-512m}
  worker:
    build:
      context: ./apps/worker
    environment:
      API_INTERNAL_URL: http://api:4000
    mem_limit: ${WORKER_MEM:-256m}
```

```yaml
# compose.dev.yaml
services:
  web:
    build:
      target: dev
    volumes:
      - ./apps/web:/app
  api:
    build:
      target: dev
    volumes:
      - ./apps/api:/app
  worker:
    build:
      target: dev
    volumes:
      - ./apps/worker:/app
```

```yaml
# compose.prod.yaml
services:
  web:
    build:
      target: prod
  api:
    build:
      target: prod
  worker:
    build:
      target: prod
```

Write no `ports:`. homenv adds them from `routes`. See [Editing compose files](../guides/compose-files.md).

### 4. Add the database

```bash
homenv add postgres --to api,worker
```

The `api` and `worker` services now have `DATABASE_URL`. The database publishes no port. See
[Adding services](add-ons.md).

### 5. Start it

```bash
homenv validate
```

```bash
homenv up dev
```

```text
shop-dev is up (memory limits: 1.5g of 4.0g).
  web  ->  http://localhost:3000   and   http://shop-dev.localhost
  api  ->  http://localhost:4000   and   http://api.shop-dev.localhost
```

Merge into `main`, then start the local prod next to it:

```bash
homenv up prod
```

### The addresses

| Service | `dev` | `prod` | `staging`, if you add it |
|---|---|---|---|
| `web` (main) | `http://shop-dev.localhost` and `http://web.shop-dev.localhost` | `http://shop.localhost` and `http://web.shop.localhost` | `http://shop-staging.localhost` |
| `api` | `http://api.shop-dev.localhost` | `http://api.shop.localhost` | `http://api.shop-staging.localhost` |
| `worker` | none | none | none |
| `postgres` | none | none | none |

With `routing: both`, each routed service also has a localhost port, for example
`http://localhost:3000` and `http://localhost:4000` for dev. Prod takes the next free ones. With
HTTPS on, the names answer on `https://`. See [How addresses are named](address-names.md).

### Calls between the services

| Caller | Address | Example |
|---|---|---|
| The browser, calling the API | The API's public address, `HOMENV_URL_API` | `http://api.shop-dev.localhost` |
| `web`, `api` or `worker` in a container, calling another service | The service name and the container port, over plain HTTP | `http://api:4000` |
| `api` or `worker`, calling the database | `DATABASE_URL`, which names the service | `postgres:5432` |

The services of one project share one private network, so a service name is all a container
needs. The name is the same in every environment: in `dev` it reaches the dev API, in `prod`
the prod API. A project like this needs no `group:` and no `links:`.

For CORS, the API allows `HOMENV_ORIGINS_WEB`. That variable holds every address the web
service answers on, the name and the localhost port.

### A service with no address

A service that is not listed under `routes:` has no address. No browser reaches it and it is
not in the proxy. The other services of the project reach it by its compose service name.

Say the shop gets an upload service that only the API may call:

```yaml
# homenv.yaml
routes:
  - web:3000
  - api:4000
main: web
```

```yaml
# compose.yaml
services:
  upload:
    build:
      context: apps/upload
```

| From | To `upload` | Address |
|---|---|---|
| Your browser | No | It has no address |
| `api`, in a container | Yes | `http://upload:3000` |
| `web`, in a container | Yes, also | `http://upload:3000` |

The last row is the limit of this form: all services of one project share the project's
network. To keep `web` away from `upload` too, do one of these:

| Way | How |
|---|---|
| Separate compose networks | Give `upload` and `api` a network of their own in `compose.yaml`, and leave `web` off it. The networks must be the project's own: plain entries under `networks:`, with no `name:` and not `external` |
| Separate projects | Make `upload` its own project with `private:` and `allow:`. homenv then keeps `web` out. See [Groups and links](groups-and-links.md#the-example-web-api-and-a-private-upload-service) |

```yaml
# compose.yaml: separate networks inside one project
services:
  web:
    networks: [default]
  api:
    networks: [default, uploads]
  upload:
    networks: [uploads]
networks:
  uploads: {}
```

`private:` in `homenv.yaml` is for calls between projects. Inside one project it is not
needed: leaving a service out of `routes:` is enough.

## Several products, each its own project

When the products are independent, give each one its own `homenv.yaml`:

```text
company/
├── products/billing/homenv.yaml     project: billing
└── products/portal/homenv.yaml      project: portal
```

Each is a separate project with its own environments, network, data and addresses:

| Project | `dev` | `prod` |
|---|---|---|
| `billing` | `http://billing-dev.localhost` | `http://billing.localhost` |
| `portal` | `http://portal-dev.localhost` | `http://portal.localhost` |

From the repository root, `--all` runs a command in each project below the current folder:

```bash
homenv up dev --all
```

```bash
homenv status --all
```

Their containers cannot reach each other. A page in the browser can still call the other
product by its public address. To hand that address to a project, name the other project under
`links:`:

```yaml
# products/portal/homenv.yaml
project: portal
links:
  - billing
```

The `portal` services then get `HOMENV_LINK_BILLING_URL`. Without a group that passes an
address only. It opens no network path and needs no approval. See
[Groups and links](groups-and-links.md).

## Several products that form one system

Put the projects in one group when either of these holds:

- A container of one product must call a container of another, for example `portal` checks an
  invoice with `billing` from its server code.
- The products should share one base name, for one cookie domain or one set of OAuth callbacks.

```yaml
# products/billing/homenv.yaml
project: billing
group: company
```

```yaml
# products/portal/homenv.yaml
project: portal
group: company
links:
  - billing
```

| Project | `dev` | `prod` | From a container of `portal` |
|---|---|---|---|
| `billing` | `http://billing-dev.company.localhost` | `http://billing.company.localhost` | `http://billing.company.internal:3000` |
| `portal` | `http://portal-dev.company.localhost` | `http://portal.company.localhost` | Its own services, by service name |

The last column assumes `billing` routes its main service on container port 3000.

The group gives the shared base name. The path between containers comes from the link:
`portal` names `billing` under `links:`, and `billing` lets it in. `billing` lets in every
project of the group that links to it, unless it has an `allow:` list. A product that no
browser should reach lists its service under `private:` in place of `routes:`.

The group line needs your approval with [`homenv trust`](../commands/trust.md), once in each
project, and again when `group`, `links`, `allow` or `private` changes. The rest works exactly
as for separate repositories: see [Several repositories, one system](polyrepo.md).

## Which form to choose

| Situation | Form |
|---|---|
| The apps are released together, from one branch | One project, several services |
| The apps share a database | One project. A database never crosses a project boundary, in a group or not |
| Each product has its own releases, branches and data | One project per product |
| Separate products that share a base name | One project per product, in one group |
| Separate products where a container of one calls the other | One group, and `links:` in the one that calls |
| A service that only one other service may call | In one project: a compose network of its own. Across projects: `private:` and `allow:` |
| Separate products that only need each other's browser address | One project per product, with `links:` |

## What to check when it does not work

| Symptom | Check |
|---|---|
| `homenv up` runs in the wrong project | Commands act on the nearest `homenv.yaml` at or above the current folder. `cd` into the product's folder, or use `--all` from the root |
| `api.shop-dev.localhost` answers `404` | `api` is not under `routes`, or the environment is not running. Run [`homenv url`](../commands/url.md) |
| `shop-dev.localhost` answers `404`, `web.shop-dev.localhost` works | `main:` is missing. With several routes, name the main service |
| A container cannot reach `http://api:4000` | The process must listen on `0.0.0.0`, and the port is the container port from `routes`, not the localhost port |
| A container cannot reach a service of another product | Projects are isolated. Put the products in one group, name the other one under `links:`, and check its `allow:` list. Or make them one project |
| A file exists on your machine and is missing in a running dev container | A `git checkout` replaced a folder that a service mounts by itself. Run `homenv restart dev SERVICE`. See [Branches and environments](branching.md#after-a-checkout-merge-or-rebase) |
| `service memory limits add up to ... over the budget` | The services of one environment share one budget. Lower the limits or raise `memory:`. See [Memory](../guides/memory.md) |

---

[← Project layouts in detail](layouts.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Several repositories in detail →](polyrepo.md)
