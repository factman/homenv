---
title: Project layouts
parent: Guides
nav_order: 7
---

# Project layouts

A project is a folder with a `homenv.yaml`. That one rule covers every repository shape.

## Standalone repository

One `homenv.yaml` at the root.

## Monorepo, one product

One `homenv.yaml` at the root; each app is a service.

```text
shop/
├── homenv.yaml       routes: web:3000 and api:4000
├── compose.yaml
├── apps/web
└── apps/api
```

## Monorepo, several products

One `homenv.yaml` per product. Each is a separate project with its own environments.

```text
company/
├── products/billing/homenv.yaml
└── products/portal/homenv.yaml
```

From the repository root, `--all` runs a command in each:

```bash
homenv up dev --all
```

## Several repositories

Each repository is its own project. Start the ones you need.

## Calling another project

Projects are isolated. A container has no network path to another project's containers, and the
shared proxy answers only your machine's own `127.0.0.1` port: a request from inside a container
gets `403 Forbidden`.

| Caller | Reaches another project |
|---|---|
| Your browser, or a tool on your machine | Yes, at that project's address, for example `http://api.billing-dev.localhost` |
| A container | Not over a project network, and not through the proxy's own address |

On Docker Desktop (macOS and Windows) one route remains: a container can call the machine itself at `host.docker.internal`, and there it finds every port the machine publishes on `127.0.0.1`, homenv's included. Docker Desktop provides that route and homenv cannot close it. A service that names
`host.docker.internal` in its compose file (`extra_hosts`) can therefore reach another project's
published address. Treat that as a deliberate choice in a project you trust, not as isolation
you can rely on against code you do not trust.

So a page in the browser can call the API of another project by its address. Services that must
call each other from inside containers belong in one project, where they use service names
(`http://api:4000`). A database is never shared across projects.

---

[← Branches and environments](branching.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Editing compose files →](compose-files.md)
