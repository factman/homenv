---
title: Several repositories
parent: Quick starts
nav_order: 4
---

# Several repositories

For a system whose parts live in separate repositories. Each repository is its own project.
The folders can be anywhere on your machine.

| Setting in `homenv.yaml` | Gives |
|---|---|
| `group: shop` | One base name for every address of the system |
| `links:` | The addresses of the projects this one calls, as `HOMENV_LINK_*` variables. Inside a group, also a network path to them |

| Project | `dev` | `prod` | From a linked container |
|---|---|---|---|
| `web` | `http://web-dev.shop.localhost` | `http://web.shop.localhost` | |
| `api` | `http://api-dev.shop.localhost` | `http://api.shop.localhost` | `http://api.shop.internal:3000` |

## 1. Create the projects

```bash
homenv new web --template react
```

```bash
homenv new api --template express --with postgres
```

For repositories that exist, run [`homenv init`](../commands/init.md) in each.

## 2. Name the group and the link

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
```

Add the `group:` and `links:` lines to the files you have. An entry under `links:` is the
`project:` name of the other project, not a path.

## 3. Approve

A group opens a path between projects, so a person approves it. Run this in each folder, in
your own terminal:

```bash
homenv trust
```

It shows what the project asks for, asks `Allow these for 'dev'? [y/N]:`, and then asks the same for each other environment, such as `prod`. A later
change to `group` or `links` needs a new `homenv trust`.

## 4. Start the called project first

```bash
cd api && homenv up dev
```

```text
  app  ->  http://localhost:3000   and   http://api-dev.shop.localhost
Inside the group 'shop', containers of the projects that link to this one reach it at:
  app  ->  http://api.shop.internal:3000
```

```bash
cd ../web && homenv up dev
```

If `web` started first, it warns that `api` has no `dev` environment running. Start `api`, then
run `homenv up dev` in `web` again.

## 5. Use the variables

`web` receives these in its containers:

| Variable | Value in `dev` | Use it for |
|---|---|---|
| `HOMENV_LINK_API_URL` | `http://api-dev.shop.localhost` | Calls from the browser |
| `HOMENV_LINK_API_INTERNAL_URL` | `http://api.shop.internal:3000` | Calls from server code, over plain HTTP |
| `HOMENV_GROUP` | `shop` | |

Never write the addresses by hand. In prod the same variables hold the prod addresses.
`homenv env dev` lists them.

## Good to know

| | |
|---|---|
| Databases | Never cross. The Postgres of `api` stays private to `api` |
| Dev and prod | A dev container only meets dev containers, prod only prod |
| Links without a group | `web` still gets `HOMENV_LINK_API_URL`. No network path opens and no approval is needed |

## Next

- [Microservices](microservices.md): add a private service that only one project may call.
- [Security](../guides/security.md): what a group opens.
- [`homenv trust`](../commands/trust.md), [`homenv env`](../commands/env.md)
- [homenv.yaml](../configuration/homenv-yaml.md): `group`, `links`, `allow` and `private`.

---

[← A monorepo](monorepo.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Microservices →](microservices.md)
