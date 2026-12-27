---
title: How addresses are named
parent: Reference
nav_order: 1
---

# How addresses are named

Every routed service gets a domain name. This page gives the rule for that name, every form it
can take, and what changes when you rename something.

## The rule

| Environment | Name | Example |
|---|---|---|
| `prod` | The project's plain name | `myapp.localhost` |
| Every other environment | The project's name, a dash, the environment | `myapp-dev.localhost`, `myapp-staging.localhost` |

`prod` is the address you would give to someone else, so it carries nothing extra. Every other
environment says which one it is.

Only the address follows this rule. The Compose project, the containers, the data folder and
the commands still name the environment in full:

| Thing | `dev` | `prod` |
|---|---|---|
| Address | `myapp-dev.localhost` | `myapp.localhost` |
| Compose project, and `HOMENV_NAME` | `myapp-dev` | `myapp-prod` |
| A container | `myapp-dev-app-1` | `myapp-prod-app-1` |
| Data folder | `.homenv/data/dev` | `.homenv/data/prod` |
| Command | `homenv up dev` | `homenv up prod` |
| `HOMENV_HOST` | `myapp-dev.localhost` | `myapp.localhost` |

## A worked example

From an empty folder:

```bash
homenv new myapp --template express
```

```bash
cd myapp
```

```bash
homenv up dev
```

```text
myapp-dev is up (memory limits: 512m of 4.0g).
  app  ->  http://localhost:3000   and   http://myapp-dev.localhost
```

Commit, merge into `main`, and start the local prod:

```bash
git add -A && git commit -m "First change" && git checkout main && git merge dev && git checkout dev
```

```bash
homenv up prod
```

```text
myapp-prod is up (memory limits: 256m of 4.0g).
  app  ->  http://localhost:3001   and   http://myapp.localhost
```

Add a staging environment:

```bash
homenv env add staging --commit
```

```bash
homenv up staging
```

| Environment | Domain name | Localhost port |
|---|---|---|
| `dev` | `http://myapp-dev.localhost` | `http://localhost:3000` |
| `prod` | `http://myapp.localhost` | `http://localhost:3001` |
| `staging` | `http://myapp-staging.localhost` | `http://localhost:3002` |

The ports are examples: each environment takes the next free one. [`homenv url`](../commands/url.md)
and [`homenv env list`](../commands/env.md) print the real addresses.

## The main service and the other services

A project can route several services:

```yaml
project: myapp
routes:
  - web:3000
  - api:4000
main: web
```

| Service | `dev` | `prod` |
|---|---|---|
| `web` (the main service) | `myapp-dev.localhost`, and also `web.myapp-dev.localhost` | `myapp.localhost`, and also `web.myapp.localhost` |
| `api` | `api.myapp-dev.localhost` | `api.myapp.localhost` |

The main service is the one named by `main:`. A project with a single route needs no `main:`:
that route is the main service. With several routes and no `main:`, no service answers at the
base name, and each one answers at `<service>.<base name>` only.

## Every form

`<domain>` is `localhost` unless you set another one.

| Case | `prod` | Any other environment, here `dev` |
|---|---|---|
| A project, main service | `myapp.localhost` | `myapp-dev.localhost` |
| A project, another routed service | `api.myapp.localhost` | `api.myapp-dev.localhost` |
| A project in the group `shop`, main service | `web.shop.localhost` | `web-dev.shop.localhost` |
| A project in the group `shop`, another routed service | `admin.api.shop.localhost` | `admin.api-dev.shop.localhost` |
| A git worktree `fix-login` | `myapp-prod-fix-login.localhost` | `myapp-dev-fix-login.localhost` |
| A git worktree `fix-login` in the group `shop` | `web-prod-fix-login.shop.localhost` | `web-dev-fix-login.shop.localhost` |
| Another domain, `domain: test` | `myapp.test` | `myapp-dev.test` |

As a pattern:

| Name | Reaches |
|---|---|
| `<project>.<domain>` | The main service of `prod` |
| `<project>-<env>.<domain>` | The main service of any other environment |
| `<service>.<project>.<domain>`, `<service>.<project>-<env>.<domain>` | Any routed service |
| `<project>.<group>.<domain>`, `<project>-<env>.<group>.<domain>` | The same, for a project in a group |
| `<project>-<env>-<worktree>.<domain>` | A git worktree, `prod` included |

## Git worktrees

A git worktree keeps the full form in every environment, `prod` included. The plain name
belongs to the project's main checkout, so a worktree never takes it over. See
[Parallel work with git worktrees](branching.md#parallel-work-with-git-worktrees).

## Groups

Projects that form one system, each in its own repository, can share a base name. Each one
names the same group in its `homenv.yaml`:

```yaml
project: api
group: shop
```

The group's name then sits between the project and the domain: `api.shop.localhost` for prod,
`api-dev.shop.localhost` for dev. Every service of the system is under `.shop.localhost`, which
is one base for cookies and OAuth callbacks. The group only shapes the names: a path between
the containers of two projects needs `links:`, and a service under `private:` has no address
at all. See
[Several repositories, one system](polyrepo.md) and [Groups and links](groups-and-links.md).

## One project or one group: the same names, two ways

`web.shop.localhost` and `api.shop.localhost` can come from two different setups:

| Setup | What makes the names | Prod | Dev |
|---|---|---|---|
| A monorepo: one project `shop` with the routes `web` and `api` | Service, then project | `web.shop.localhost`, `api.shop.localhost` | `web.shop-dev.localhost`, `api.shop-dev.localhost` |
| Several repositories: the projects `web` and `api` in the group `shop` | Project, then group | `web.shop.localhost`, `api.shop.localhost` | `web-dev.shop.localhost`, `api-dev.shop.localhost` |

The environment is always attached to the project's name. See [A monorepo](monorepo.md) and
[Several repositories, one system](polyrepo.md).

## Another domain

`domain:` in `homenv.yaml`, or `homenv setup --domain`, replaces `localhost`. Nothing else in
the rule changes: `myapp.test`, `myapp-dev.test`, `web.shop.test`. See
[Custom domains](../guides/custom-domains.md).

## Names and ports

| | Domain name | Localhost port |
|---|---|---|
| Example | `http://myapp-dev.localhost` | `http://localhost:3000` |
| Known | Before the first start. It follows from `homenv.yaml` | After the first `homenv up`, which picks a free port |
| Can shift | No | Yes, when another program takes the port while the environment is stopped |
| Needs the proxy | Yes | No |
| Tells dev from prod | By the name | By the port number only |

`routing:` decides which of the two a project uses: `ports`, `domains` or `both`. See
[Routing](routing.md). Where another project, an OAuth provider or a bookmark must store an
address, store the domain name.

## HTTPS

With HTTPS on, the same names answer on `https://`, and `http://` names redirect there.
Localhost ports stay plain `http`. Each environment gets one certificate for its base name and
the names one level below it, for example `myapp.localhost` and `*.myapp.localhost`, or
`api-dev.shop.localhost` and `*.api-dev.shop.localhost`. When the name changes, `homenv up`
makes a new certificate. See [HTTPS](../guides/https.md).

## Names must not overlap

homenv refuses to start an environment whose address equals, contains or lies inside the
address of another environment on the machine, running or stopped. A stopped one counts
because your browser still holds its cookies for that name. Three cases come from the naming
rule:

| Case | Why they overlap |
|---|---|
| A project named `web-dev` in prod, and the `dev` of a project named `web` | Both are `web-dev.localhost` |
| A project named `shop`, and a group named `shop` | `web.shop.localhost` lies inside `shop.localhost`, the project's prod address |
| A project named `api` with `domain: shop.localhost`, and a project `api` in the group `shop` | Both are `api.shop.localhost` |

The second one to start is refused:

```text
error: the address shop.localhost overlaps web.shop.localhost, which belongs to the running environment 'web-prod'. Change 'project:' or 'domain:' in /home/you/code/shop/homenv.yaml.
```

Pick a group name that no project on the machine uses. When the other environment is stopped,
the message says `the environment 'web-dev' (stopped or running)`: rename one project, or
remove the other environment with `homenv down` in its project.

## What changes when you rename

| You change | The addresses | Also changes | To do |
|---|---|---|---|
| `project:` | Every address of the project | The Compose project, the container names and the `HOMENV_LINK_<PROJECT>_*` variable names in projects that link to it | Run `homenv down` for each environment before the change, then `homenv up`. The data folder stays, because it is inside the project folder. Update `links:` in the projects that name it |
| `group:` (add, change or remove) | Every address of the project | The networks it shares with the projects it calls and those that call it | Approve with [`homenv trust`](../commands/trust.md), then `homenv up`. Run `homenv up` again in the projects that link to it |
| `domain:` | The suffix of every address | Nothing else | `homenv up` |
| `main:` | Which service answers at the base name | Nothing else | `homenv up` |
| The name of a routed service | That service's subdomain | The `HOMENV_URL_<SERVICE>` variable name | `homenv up`, and update what reads the variable |
| The name of an environment | Not possible. Add a new one and remove the old one with [`homenv env`](../commands/env.md) | | |

After any of these, update what stored the old address: a `.env` file, an OAuth callback, a
webhook, a bookmark. With HTTPS on, the next `homenv up` makes the new certificate by itself.

## Coming from an older homenv

Before this rule, prod carried its environment too: `myapp-prod.localhost`. It is now
`myapp.localhost`. The change happens at the next `homenv up prod`. The old name then stops
answering. Update anything that stored it: an `.env.prod` file, an OAuth callback, a bookmark.
Container names, the Compose project (`myapp-prod`) and the data folder did not change.

## What to check when it does not work

| Symptom | Check |
|---|---|
| `myapp-prod.localhost` answers `404` | That was the old prod name. Use `myapp.localhost` |
| A name answers `404` | The environment is not running, or the service is not under `routes`. Run [`homenv status`](../commands/status.md) and [`homenv url`](../commands/url.md) |
| The base name answers `404` and `web.myapp-dev.localhost` works | The project has several routes and no `main:`. Set `main:` in `homenv.yaml` |
| `the address ... overlaps ...` | See [Names must not overlap](#names-must-not-overlap) |
| The browser does not find the name at all | `*.localhost` resolves by itself. Another domain needs DNS. See [Custom domains](../guides/custom-domains.md) |
| The dev server says the host is not allowed | Allow `.localhost`, or your domain, in the dev server's settings. See [Routing](routing.md#dev-servers-that-check-the-host) |
| You do not know the address | `homenv url`, or `homenv env list` for every environment |

---

[← Reference](index.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Routing in detail →](routing.md)
