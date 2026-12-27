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
shared proxy answers only your machine's own `127.0.0.1` port: a request from a container that
reaches the proxy directly, over a project network, gets `403 Forbidden`. A request for a name
the proxy does not serve gets `404`.

| Caller | Reaches another project |
|---|---|
| Your browser, or a tool on your machine | Yes, at that project's address, for example `http://api.billing-dev.localhost` |
| A container | Not over a project network, and not through the proxy's own address |

On Docker Desktop (macOS and Windows) one route remains: a container can call the machine itself at `host.docker.internal`, and there it finds every port the machine publishes on `127.0.0.1`, homenv's included. Docker Desktop provides that route and homenv cannot close it. That includes the proxy's own port: a request sent there with another project's name is answered like one from your browser. A project with `egress: none` has no such route. A service that names
`host.docker.internal` in its compose file (`extra_hosts`) can therefore reach another project's
published address. Treat that as a deliberate choice in a project you trust, not as isolation
you can rely on against code you do not trust.

So a page in the browser can call the API of another project by its address. Services that must
call each other from inside containers belong in one project, where they use service names
(`http://api:4000`). A database is never shared across projects.

### A front end in one project, an API in another

A browser front end in project `portal` calls an API in project `billing`:

| Step | What to do |
|---|---|
| Address | The browser calls the API project's public address, its domain name, for example `http://api.billing-dev.localhost` (`https://` when HTTPS is on). A service name does not work in a browser |
| CORS | The API must allow the front end's origin. Pass the allowed origin in through the API project's git-ignored `.env.<env>` file |
| Front end | It reads the API address from its own `.env.<env>` at start. A static production build cannot read a variable at run time. Serve a small run-time config instead, for example a `/config.js` written from the variable when the container starts. Do not bake the address into the image |
| Environments | One pair of addresses per environment: dev talks to dev, prod to prod |
| Where the addresses come from | [`homenv url`](../commands/url.md) of the other project. Prefer the domain name: it is known before the first start and never shifts. Read a localhost port only after that environment has started once |

---

[← Branches and environments](branching.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Editing compose files →](compose-files.md)
