---
title: Several repositories in detail
parent: Reference
nav_order: 5
---

# Several repositories in detail

Each repository is its own homenv project. Four settings make them one system:

| Setting | What it gives |
|---|---|
| `group:` | One base name for all their addresses |
| `links:` | The addresses of the projects this one calls, and, inside the group, a network path to each one that lets it in |
| `allow:` | A list of the projects that may call this one |
| `private:` | A service that the allowed projects call and that has no address for browsers |

A group is for separate repositories what a monorepo is for one. The repositories can be
anywhere on your machine. They need no common parent folder.

## The example

Three repositories form a shop:

| Repository | What it is | Reached by |
|---|---|---|
| `web` | A browser front end | The browser |
| `api` | The API, with its own database | The browser, and the containers of `web` |
| `upload` | An upload service | The containers of `api` only. No browser, and not `web` |

## 1. Create the projects

```bash
homenv new web --template react
```

```bash
homenv new api --template express --with postgres
```

```bash
homenv new upload --template express
```

Each project has one route, `app:3000`, so its main service is `app`. Existing repositories
work the same way: run [`homenv init`](../commands/init.md) in each.

## 2. Name the group, the links and who is let in

```yaml
# web/homenv.yaml
project: web
group: shop
routes:
  - app:3000
links:
  - api
```

```yaml
# api/homenv.yaml
project: api
group: shop
routes:
  - app:3000
links:
  - upload
```

```yaml
# upload/homenv.yaml
project: upload
group: shop
private:
  - app:3000
allow:
  - api
```

| Line | Meaning |
|---|---|
| `group: shop` | The same word in all three |
| `links:` | Each entry is the `project:` name of another project on this machine. It is a name, not a path |
| `private:` in `upload` | Replaces `routes:`. Remove the `routes:` entry: a service cannot be in both lists |
| `allow:` in `upload` | Only `api` may call it. Without this list, every project of the group that links to `upload` could |

`api` has no `allow:` list, so `web` is let in because it links to `api`.

## 3. Approve

The group line says who may call this project, whom it calls and what it offers privately. It
is one of the settings that needs your approval. Run this in each of the three folders, in
your own terminal:

```bash
homenv trust
```

In `upload`:

```text
The compose files of 'dev' ask for more than a normal container gets:
    homenv.yaml joins the group 'shop' as the project 'upload'. Who may call this project's services from their containers: only api. Projects it links to, and calls when they are in that group and let it in: none. Services offered to the group only, with no address for browsers: app:3000
Allow these for 'dev'? [y/N]:
```

It asks for each environment of the project. Until you approve, `homenv up` asks the same
question at a terminal, and refuses for a script or a coding agent:

```text
error: these settings are not approved. A person reads them and approves in their own terminal with:  homenv trust
```

A later change to `group`, `links`, `allow` or `private` needs a new `homenv trust`.

## 4. Start them

```bash
cd upload && homenv up dev
```

```text
upload-dev is up (memory limits: 512m of 4.0g).
Inside the group 'shop', containers of api reach it at:
  app  ->  http://upload.shop.internal:3000   (private: no address for browsers)
```

```bash
cd ../api && homenv up dev
```

```text
api-dev is up (memory limits: 896m of 4.0g).
  app  ->  http://localhost:3000   and   http://api-dev.shop.localhost
Inside the group 'shop', containers of the projects that link to this one reach it at:
  app  ->  http://api.shop.internal:3000
```

```bash
cd ../web && homenv up dev
```

Starting the called project first is the short way. Any order works for the network: either
project's `homenv up` sets up both sides. The variables are different, because a container
reads them when it starts. A project that started before the one it calls prints:

```text
warning: 'api' has no 'dev' environment running on this machine, so its services and ports are not known. Start it ('homenv up dev' in that project), then run 'homenv up dev' here again. Until then this project gets the public addresses 'api' had at its last start, and no address for calls between containers.
```

Do what it says: one more `homenv up dev` in that project fills in the rest.

## 5. The addresses

Public addresses, for a browser or a tool on your machine:

| Project | `dev` | `prod` | `staging`, if you add it |
|---|---|---|---|
| `web` | `http://web-dev.shop.localhost` | `http://web.shop.localhost` | `http://web-staging.shop.localhost` |
| `api` | `http://api-dev.shop.localhost` | `http://api.shop.localhost` | `http://api-staging.shop.localhost` |
| `upload` | none | none | none |

With `routing: both`, each routed service also has a localhost port. With HTTPS on, the names
answer on `https://`.

Internal addresses, for a container of a project that links to it and is let in:

| Project | Address, in every environment | Who can use it |
|---|---|---|
| `api` | `http://api.shop.internal:3000` | The containers of `web` |
| `upload` | `http://upload.shop.internal:3000` | The containers of `api` |
| `web` | `http://web.shop.internal:3000` | Nobody yet: no project links to `web` |

The internal name has no environment in it. Each pair of projects has its own network for each
environment, so a dev container only meets dev containers, and a prod container only meets
prod containers. The port is the container port from `routes` or `private`, and the call is
plain HTTP.

A second routed service has its own names. If `api` also routed `admin:4001`:

| | `dev` | `prod` |
|---|---|---|
| Public | `http://admin.api-dev.shop.localhost` | `http://admin.api.shop.localhost` |
| Internal | `http://admin.api.shop.internal:4001` | `http://admin.api.shop.internal:4001` |

## 6. The variables each project gets

homenv passes the addresses into the containers of each project's own services. For `dev`:

| Project | Variable | Value |
|---|---|---|
| `web` | `HOMENV_GROUP` | `shop` |
| `web` | `HOMENV_LINK_API_URL` | `http://api-dev.shop.localhost` |
| `web` | `HOMENV_LINK_API_INTERNAL_URL` | `http://api.shop.internal:3000` |
| `api` | `HOMENV_GROUP` | `shop` |
| `api` | `HOMENV_LINK_UPLOAD_INTERNAL_URL` | `http://upload.shop.internal:3000` |
| `api` | `HOMENV_LINK_UPLOAD_URL` | Not set. A private service has no public address |

Each offered service of a linked project also has its own variables, named after the service:
`HOMENV_LINK_API_APP_URL` and `HOMENV_LINK_API_APP_INTERNAL_URL` in `web`. See them all with:

```bash
homenv env dev
```

The same names work as `${...}` in the compose files. Never write the addresses by hand: in
`prod` the same variables hold the prod addresses.

## 7. The browser calls the API

Code that runs in the browser needs the public address: `HOMENV_LINK_API_URL`. A service name
or an internal address does not work in a browser.

| Step | What to do |
|---|---|
| Address | The front end reads `HOMENV_LINK_API_URL` when its container starts |
| Dev | A dev server reads the variable at start. Hand it over under the name your tool expects, for example `VITE_API_URL: ${HOMENV_LINK_API_URL}` under `environment:` in `compose.dev.yaml` |
| Prod | A static production build cannot read a variable at run time. Serve a small run-time config instead, for example a `/config.js` written from the variable when the container starts. Do not bake the address into the image |
| Environments | One set of addresses per environment: dev talks to dev, prod to prod |

## 8. CORS in the API

The browser page comes from `web`, so `api` must allow that origin. Give `api` the address of
`web` by adding it to the links:

```yaml
# api/homenv.yaml
links:
  - upload
  - web
```

```yaml
# api/compose.yaml
services:
  app:
    environment:
      CORS_ORIGIN: ${HOMENV_LINK_WEB_URL}
```

`HOMENV_LINK_WEB_URL` is the web project's domain name. Open the front end by that name, not by
its localhost port, or the origin will not match.

The link changes the group line of `api`, so run `homenv trust` there again. It adds no new
network: `web` and `api` already share one, because `web` links to `api`.

## 9. A call from server to server

`api` stores a file with `upload` from its server code. That call stays on the network the two
projects share:

```js
// api/src/files.js
const res = await fetch(`${process.env.HOMENV_LINK_UPLOAD_INTERNAL_URL}/files`, {
  method: "POST",
  headers: { authorization: `Bearer ${process.env.UPLOAD_TOKEN}` },
  body,
});
```

It is plain HTTP on the container port. It does not go through the proxy, so it needs no
certificate, and it works with `egress: none`.

The token matters. A link is a network path, not a login: any process in the containers of
`api` can open any port the `upload` container listens on. Put the same `UPLOAD_TOKEN` in the
`.env.local` of both projects and let `upload` check it.

## 10. What web cannot do

| Attempt from a container of `web` | Result |
|---|---|
| `http://upload.shop.internal:3000` | Does not resolve. `web` and `upload` share no network |
| A public address of `upload` | There is none. `upload` is not in the proxy |
| `web` adds `upload` under `links:` | `homenv up` warns, and nothing changes |

```text
warning: 'upload' does not let this project call it ('allow:' in its homenv.yaml does not name 'web'), so this project gets only the public addresses of its routed services, if it has any. A private service has none.
```

Only a change in `upload/homenv.yaml`, approved by you with `homenv trust`, lets `web` in.

## 11. One base name for cookies and sign-in

Every public address of the system ends in `.shop.localhost`.

| Use | Value |
|---|---|
| A cookie that `web` and `api` both read | `Domain=.shop.localhost` |
| An OAuth callback, with HTTPS on | `https://api.shop.localhost/callback` for prod, `https://api-dev.shop.localhost/callback` for dev |
| A cookie for one service only | Leave `Domain` out |

A cookie on `.shop.localhost` reaches dev and prod alike, because both live under that name.
Give the cookie a different name per environment, for example with `HOMENV_ENV` in it, when
both run at once.

## 12. Promote each repository on its own

Each repository keeps its own branches and environments. Promote one without touching the
others:

```bash
cd api && homenv promote dev prod
```

Prod of `api` answers at `http://api.shop.localhost` and calls `http://upload.shop.internal:3000` on the
prod network of the pair, where it meets the prod `upload`. Start prod in the other projects
when you want the whole system in prod.

## What crosses and what does not

| Thing | In a group |
|---|---|
| A routed service of a project's own, or a `private:` service | Offered to the projects that link to this one and are let in |
| A database, cache or queue, and any other service from `homenv add` (a mail catcher, a database browser) | Never offered. It stays private to its project |
| A short service name, such as `app` or `postgres` | Always means the project's own service. It never resolves to another project |
| Two projects that call the same third one | Do not meet each other. Each pair has its own network |
| A project of the group without a link, or one that is not let in | Cannot resolve the names |
| A project outside the group | Cannot resolve the names |
| The direction | A Docker network has none. The offered containers of `upload` can also open connections to the containers of `api` |
| The internet | The pair networks are closed to the outside. A container reaches the internet through its own project network, unless `egress: none` is set |

If `web` needs data from the `api` database, it asks `api` over HTTP. The full list is in
[What a group opens and what it does not](groups-and-links.md#what-a-group-opens-and-what-it-does-not).

## Without a group: links alone

Independent projects that only need each other's browser address use `links:` and no `group:`.
They get `HOMENV_LINK_<PROJECT>_URL`, keep their own names (`web-dev.localhost`,
`api-dev.localhost`), and stay isolated. That needs no approval.

## What to check when it does not work

| Symptom | Check |
|---|---|
| `these settings are not approved` | Run `homenv trust` in that project, in your own terminal. It is needed again after a change to `group`, `links`, `allow` or `private` |
| `'api' has no 'dev' environment running on this machine` | Start `api`, then run `homenv up dev` here again |
| `'upload' does not let this project call it` | The `allow:` list of `upload` does not name this project. That is the intended result for `web` |
| `HOMENV_LINK_API_INTERNAL_URL` is empty | `api` was not running at this project's last `homenv up`, the two are not in the same group, or `api` does not let this project in. Run `homenv env dev` to see what is set |
| `http://api.shop.internal:3000` does not resolve | This project must name `api` under `links:`, `api` must let it in, and both must be up in the same environment and group. Run `homenv up` again |
| The name resolves and the call is refused | The port must be the container port from `routes` or `private`, and the process must listen on `0.0.0.0` |
| It worked, then stopped after `docker compose up` by hand | Containers are joined at `homenv up`. Run `homenv up` again |
| A `homenv run` command cannot reach `api.shop.internal` | A one-off container is not joined. Use `homenv exec` in the running service |
| The browser gets a CORS error | The page was opened by its localhost port, not by its name. With `routing: ports`, also when `api` was started before `web` and has not been started again |
| `the address ... overlaps ...` | A project on the machine is named like the group. See [How addresses are named](address-names.md#names-must-not-overlap) |

The full rules are in [Groups and links](groups-and-links.md).

---

[← A monorepo in detail](monorepo.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Groups and links in detail →](groups-and-links.md)
