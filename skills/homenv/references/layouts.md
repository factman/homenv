# Repository layouts

The rule: a homenv project is a folder with `.homenv/config`. Commands use the nearest one above
the current folder. Each project has its own containers, private network, hostnames and data.

## Standalone repo

One `.homenv/config` at the repo root. Services live anywhere inside the repo.

## Monorepo, one product

One `.homenv/config` at the root; each app is a service.

```
repo/
├── .homenv/config      PROJECT=shop  ROUTES="web:3000 api:4000"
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

One `.homenv/config` per product folder. Each product is a separate project.

```
repo/
├── products/billing/.homenv/config    PROJECT=billing
├── products/portal/.homenv/config     PROJECT=portal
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

Each repo is its own project. They talk through the proxy hostnames:

- From a browser: `http://api.billing-dev.localhost` (or `https://` when HTTPS is on).
- From a container in another project: the same hostname does **not** resolve inside containers
  by default. Add this to the calling service so the name reaches the proxy:

```yaml
services:
  web:
    extra_hosts:
      - "api.billing-dev.localhost:host-gateway"
```

Pass the URL in through the env file (`BILLING_API_URL=http://api.billing-dev.localhost`) rather
than hardcoding it. Databases are never routed, so one project cannot read another's database.
