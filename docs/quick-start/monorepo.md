---
title: A monorepo
parent: Quick starts
nav_order: 3
---

# A monorepo

For one repository that holds several services of one product. It is one project with one
`homenv.yaml`.

```text
shop/
├── homenv.yaml          project: shop
├── compose.yaml
├── compose.dev.yaml
├── compose.prod.yaml
└── apps/
    ├── web/             its own Dockerfile
    ├── api/
    └── worker/
```

| Service | `dev` | `prod` |
|---|---|---|
| `web` (main) | `http://shop-dev.localhost` | `http://shop.localhost` |
| `api` | `http://api.shop-dev.localhost` | `http://api.shop.localhost` |
| `worker` | none | none |

## 1. Create the project

```bash
homenv new shop --template blank
cd shop
```

In a repository that exists already, run `homenv init` at its root instead. Put each app in
its own folder under `apps/`, with a Dockerfile that has a `dev` and a `prod` stage.

## 2. Name the routes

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

`main` is the service that answers at the project's plain name. `worker` is not under
`routes:`, so it is private: it has no address and no port.

## 3. Describe the services

```yaml
# compose.yaml
services:
  web:
    build:
      context: ./apps/web
    environment:
      PORT: "3000"
      API_URL: ${HOMENV_URL_API}
  api:
    build:
      context: ./apps/api
    environment:
      PORT: "4000"
      CORS_ORIGINS: ${HOMENV_ORIGINS_WEB}
  worker:
    build:
      context: ./apps/worker
    environment:
      API_INTERNAL_URL: http://api:4000
```

In `compose.dev.yaml`, give each service `build: target: dev` and a mount of its folder, such
as `./apps/web:/app`. In `compose.prod.yaml`, give each `build: target: prod`. Write no
`ports:`.

## 4. Add a database for the services that need it

```bash
homenv add postgres --to api,worker
```

`api` and `worker` now have `DATABASE_URL`. `web` does not.

## 5. Check and start

```bash
homenv validate
homenv up dev
```

```text
shop-dev is up (memory limits: 1.5g of 4.0g).
  web  ->  http://localhost:3000   and   http://shop-dev.localhost
  api  ->  http://localhost:4000   and   http://api.shop-dev.localhost
```

## How the services call each other

| Caller | Uses | Example |
|---|---|---|
| The browser | The public address, `HOMENV_URL_API` | `http://api.shop-dev.localhost` |
| A container of the project | The compose service name and the container port | `http://api:4000` |
| `api` or `worker`, for the database | `DATABASE_URL` | `postgres:5432` |

All services of one project share one private network. The service name is the same in every
environment: in dev it reaches the dev API, in prod the prod API. No `group:` and no `links:`
are needed.

## Next

- [Microservices](microservices.md): keep one service away from another.
- [Several repositories](polyrepo.md): the same system when each service has its own repository.
- [Routing](../guides/routing.md) and [Adding services](../guides/add-ons.md)
- [homenv.yaml](../configuration/homenv-yaml.md), [`homenv up`](../commands/up.md), [`homenv validate`](../commands/validate.md)

---

[← A project you already have](existing-project.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Several repositories →](polyrepo.md)
