---
title: Project layouts in detail
parent: Reference
nav_order: 3
---

# Project layouts in detail

A project is a folder with a `homenv.yaml`. That one rule covers every repository shape.

## Standalone repository

One `homenv.yaml` at the root.

| | `dev` | `prod` |
|---|---|---|
| Address | `myapp-dev.localhost` | `myapp.localhost` |

## Monorepo, one product

One `homenv.yaml` at the root; each app is a service.

```text
shop/
├── homenv.yaml       routes: web:3000 and api:4000
├── compose.yaml
├── apps/web
└── apps/api
```

| | `dev` | `prod` |
|---|---|---|
| `web` | `web.shop-dev.localhost` | `web.shop.localhost` |
| `api` | `api.shop-dev.localhost` | `api.shop.localhost` |

The services call each other by service name, for example `http://api:4000`. See
[A monorepo](monorepo.md).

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

See [A monorepo](monorepo.md#several-products-each-its-own-project).

## Several repositories

Each repository is its own project. Start the ones you need.

When the repositories form one system, name one group in each `homenv.yaml`, and under
`links:` the projects whose services this one calls:

```yaml
project: web
group: shop
links:
  - api
```

| | `dev` | `prod` |
|---|---|---|
| `web` | `web-dev.shop.localhost` | `web.shop.localhost` |
| `api` | `api-dev.shop.localhost` | `api.shop.localhost` |
| From a container of `web`, which links to `api` | `http://api.shop.internal:4000` | `http://api.shop.internal:4000` |

A service that browsers must not reach goes under `private:` in place of `routes:`, and
`allow:` names the projects that may call it.

A group is for separate repositories what a monorepo is for one. See
[Several repositories, one system](polyrepo.md).

## Calling another project

Projects are isolated. A container has no network of its own to another project's containers
(the one exception, a routed service's localhost port, is under
[Limits](security-model.md#limits)), and the
shared proxy answers only your machine's own `127.0.0.1` port: a request from a container that
reaches the proxy directly, over a project network, gets `403 Forbidden`.

Four settings connect projects on purpose:

| Setting | Gives | Needs approval |
|---|---|---|
| `links:` | The other project's addresses as variables, such as `HOMENV_LINK_API_URL`. Inside a group also a network path to each linked project that lets this one in | Only inside a group |
| `group:` | A shared base name, such as `web.shop.localhost`. No network path by itself | Yes, with [`homenv trust`](../commands/trust.md) |
| `allow:` | The list of projects that may call this one. Without it, every project of the group that links to this one may | Yes |
| `private:` | A service offered to the projects that are let in, with no address for browsers | Yes |

| Caller | Reaches another project |
|---|---|
| Your browser, or a tool on your machine | Yes, at that project's public address, for example `http://api.billing-dev.localhost`. Never a `private:` service |
| A container, same group, whose project links to the other and is let in | Yes, a service the other project offers, at `<project>.<group>.internal` or `<service>.<project>.<group>.internal`, on its container port |
| A container, same group, no link or not let in | No |
| A container, no shared group | No |
| Any container | Never another project's database or other added service |

So choose by who makes the call:

| Need | Form |
|---|---|
| Services that call each other from inside containers | One project, or one group with `links:` in the project that calls |
| A service only one other project may call, with no address for browsers | Its own project with `private:` and `allow:` |
| Only the browser calls the other project | `links:` alone, without a group |
| A shared database | One project |

On Docker Desktop (macOS and Windows) a container can also call the machine itself at
`host.docker.internal`, and there it finds every port the machine publishes on `127.0.0.1`,
homenv's included. Docker Desktop provides that route and homenv cannot close it for a project
with open egress. It is a side effect, not a way to connect projects: do not build on it. A
group is the supported way. See [Security](security-model.md).

The rules, the variables and a troubleshooting table are in
[Groups and links](groups-and-links.md).

### A front end in one project, an API in another

A browser front end in project `portal` calls an API in project `billing`:

| Step | What to do |
|---|---|
| Link | `billing` under `links:` in `portal`, and `portal` under `links:` in `billing` |
| Address | The browser calls the API project's public address, `HOMENV_LINK_BILLING_URL`, for example `http://billing-dev.localhost` (`https://` when HTTPS is on). A service name does not work in a browser |
| CORS | The API must allow the front end's origin: `HOMENV_LINK_PORTAL_URL`. In dev, a Vite or SvelteKit dev server answers any `*.localhost` origin by itself, so another local project's page can read it. A production build sends no such header |
| Front end | It reads the API address when its container starts. A static production build cannot read a variable at run time. Serve a small run-time config instead, for example a `/config.js` written from the variable when the container starts. Do not bake the address into the image |
| Environments | One pair of addresses per environment: dev talks to dev, prod to prod |
| Start order | Start both once, then run `homenv up` once more in the first, so each has read the other's addresses |

---

[← Routing in detail](routing.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [A monorepo in detail →](monorepo.md)
