# Repository layouts

The rule: a homenv project is a folder with `homenv.yaml`. Commands use the nearest one above
the current folder. Each project has its own containers, private network, hostnames and data.

## Standalone repo

One `homenv.yaml` at the repo root. Services live anywhere inside the repo.

## Monorepo, one product

One `homenv.yaml` at the root; each app is a service.

```
repo/
├── homenv.yaml         project: shop, routes: web:3000 and api:4000
├── compose.yaml
├── apps/web  apps/api
└── packages/ui
```

If apps import shared packages, the build context must be the repo root:

```yaml
services:
  web:
    build:
      context: .
      dockerfile: apps/web/Dockerfile
```

Keep a root `.dockerignore` that excludes `.homenv`, `.git` and `node_modules`.

## Monorepo, several independent products

One `homenv.yaml` per product folder. Each product is a separate project.

```
repo/
├── products/billing/homenv.yaml    project: billing
├── products/portal/homenv.yaml     project: portal
└── packages/shared
```

- From `repo/`, `homenv up dev --all` starts every product; `homenv validate --all` checks them.
- From inside `products/billing/`, commands affect billing only.
- To use shared packages, point the build context upward: `context: ../..` with
  `dockerfile: products/billing/Dockerfile`. Prod builds export the whole repo from `main`, so
  upward contexts keep working.
- Project names must be unique on the machine, not just in the repo.
- `homenv new NAME products/NAME` inside an existing repo creates files without touching git.

## Several repos forming one system

Each repo is its own project, and projects are isolated from each other:

- From a browser, or a tool on the machine: `http://api.billing-dev.localhost` (or `https://`
  when HTTPS is on). Code that runs in the browser can call another project's API this way.
  Pass the URL in through the env file (`BILLING_API_URL=http://api.billing-dev.localhost`)
  rather than hardcoding it.
- From a container in another project: no network is shared, and the shared proxy answers only
  the machine's own `127.0.0.1` port, so a request to the proxy from inside a container gets
  `403 Forbidden`. (On Docker Desktop a container can still reach ports the machine publishes
  through `host.docker.internal`. That is a gap in isolation, not a feature to build on.) Do not work around this with `extra_hosts`, an external network or
  `network_mode: host`. If services must call each other from inside containers, tell the user
  they belong in one project, where they use service names (`http://api:4000`).

Databases are never routed, so one project cannot read another's database.
