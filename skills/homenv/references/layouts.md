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
  the machine's own `127.0.0.1` port. A request from a container that reaches the proxy
  directly over a project network gets `403 Forbidden`; a request for a name the proxy does not
  serve gets `404`. (On Docker Desktop a container can still reach ports the machine publishes
  through `host.docker.internal`, the proxy's port included, so a request there with another
  project's name is answered. That is a gap in isolation, not a feature to build on, and
  `egress: none` closes it for a project.) Do not work around this with `extra_hosts`, an external network or
  `network_mode: host`. If services must call each other from inside containers, tell the user
  they belong in one project, where they use service names (`http://api:4000`).

A browser front end in one project that calls an API in another:

1. The browser calls the API project's public address, its domain name
   (`https://api.billing-dev.localhost`). Never a service name: that resolves only inside the
   API's own project.
2. The API must allow the front end's origin (CORS). Pass the allowed origin in through the API
   project's git-ignored `.env.<env>`.
3. The front end learns the API address from its own `.env.<env>` at start. A static production
   build cannot read a variable at run time, so serve a small run-time config, for example a
   `/config.js` written from the variable when the container starts. Do not bake the address
   into the image.
4. One pair of addresses per environment: dev talks to dev, prod to prod.
5. Read the addresses from `homenv url` of the other project. Prefer the domain name; a
   localhost port exists only after that environment's first start (see `routing.md`, "Ports").

Databases are never routed, so one project cannot read another's database.
