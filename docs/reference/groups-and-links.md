---
title: Groups and links in detail
parent: Reference
nav_order: 6
---

# Groups and links in detail

Four settings in `homenv.yaml` connect projects that live in separate folders:

| Setting | What it does | Opens a network path | Needs approval |
|---|---|---|---|
| `group:` | Puts the project's addresses under a shared base name (`web.shop.localhost`) | No, not by itself | Yes |
| `links:` | Gives the project the addresses of other projects, as variables. Inside a group it also asks for a path to each of them | Only inside a group, and only when the other project lets this one in | Inside a group |
| `allow:` | Names the projects of the group that may call this one. Without it, every project of the group that links to this one may | It narrows who gets a path | Yes |
| `private:` | Offers a service to the projects that are let in, with no address for browsers | For those projects only | Yes |

A network path between two projects exists only when both of these hold:

1. One project names the other under `links:`.
2. The other one lets it in: it has no `allow:` list, or its `allow:` list names the caller.

Both must be in the same group. For a walk through a whole system, see
[Several repositories, one system](polyrepo.md).

## Which one you need

| Situation | Use |
|---|---|
| One project with several services | None of them. The services call each other by service name (`http://api:4000`). See [A monorepo](monorepo.md) |
| Separate projects that share a base name | `group:` in each |
| Separate projects where only the browser calls the other one | `links:` alone, with or without a group |
| Separate projects where a container of one calls a service of the other | `group:` in both, and `links:` in the one that calls |
| A service that only some projects may call | `allow:` in the project that is called |
| A service that browsers must not reach at all | `private:` in its project, in place of `routes:` |

## The example: web, api and a private upload service

Three repositories form the system `shop`. The browser uses `web` and `api`. Only `api` may
call `upload`.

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
  - app:4000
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

| From | To | Result |
|---|---|---|
| Your browser | `web`, `api` | Yes: `http://web-dev.shop.localhost`, `http://api-dev.shop.localhost` |
| Your browser | `upload` | No. It has no address and is not in the proxy |
| A container of `web` | `api` | Yes: `http://api.shop.internal:4000` |
| A container of `api` | `upload` | Yes: `http://upload.shop.internal:3000` |
| A container of `web` | `upload` | No. They share no network, and `upload` has no public address |
| A container of `web`, after `web` adds `links: - upload` | `upload` | Still no. `upload` does not name `web` under `allow:` |

In the last case `homenv up` in `web` says:

```text
warning: 'upload' does not let this project call it ('allow:' in its homenv.yaml does not name 'web'), so this project gets only the public addresses of its routed services, if it has any. A private service has none.
```

`upload` has no public address, so `web` gets nothing for it.

To do the same inside one project, see
[A service with no address](monorepo.md#a-service-with-no-address).

## group

```yaml
project: api
group: shop
```

| | |
|---|---|
| Form | One name: lowercase letters, digits and dashes, starting with a letter |
| Not allowed | `homenv` and `docker`. A name that a project on the machine already uses, because the addresses would overlap |
| Members | Every project on this machine whose `homenv.yaml` names the same group. There is no list to keep |
| Applies to | Every environment of the project |
| Gives | The shared base name for addresses. It opens no network path by itself |

### The names it gives

The group's name sits between the project and the domain:

| | `prod` | `dev` | `staging` |
|---|---|---|---|
| Main service of `web` | `web.shop.localhost` | `web-dev.shop.localhost` | `web-staging.shop.localhost` |
| Main service of `api` | `api.shop.localhost` | `api-dev.shop.localhost` | `api-staging.shop.localhost` |
| The routed service `admin` of `api` | `admin.api.shop.localhost` | `admin.api-dev.shop.localhost` | `admin.api-staging.shop.localhost` |

So every address of the system ends in `.shop.localhost`: one base for cookies and OAuth
callbacks. See [How addresses are named](address-names.md).

## Calls between containers

### What a project offers

| Offered to the projects that are let in | Never offered |
|---|---|
| Each service under `routes:` that is the project's own | A service added with `homenv add`: a database, a cache, a queue, and also the ones with a web page, such as a mail catcher or a database browser |
| Each service under `private:` | A service that is in neither list |

An added service keeps its address in your browser, and it is never offered to the group:
other projects get no name, no link variable and no network path for it. An added service
with a page of its own (Adminer, Mailpit, Meilisearch, RabbitMQ) is a routed service, so with
localhost ports published another project's container can open that page's port, as it can for
any routed service. See [Limits](security-model.md#limits). A database has no route and no
port: it is reachable only through the project's own app.

An offered service has these names for the projects that are let in:

| Service | Name | Example, for the project `api` with `routes: app:4000, admin:4001` |
|---|---|---|
| Any offered service | `<service>.<project>.<group>.internal` | `http://app.api.shop.internal:4000`, `http://admin.api.shop.internal:4001` |
| The main service | Also `<project>.<group>.internal` | `http://api.shop.internal:4000` |

Every such name ends in `.internal`. That ending is reserved for private use and never exists
on the internet. So a name that no network carries (the link is missing, the project is not let
in, the other project is stopped, the name is mistyped) fails to resolve inside the container.
Without the ending, the lookup would go out to the internet, where `shop` and many other words
are real endings that somebody else owns. Only these names between containers have the ending.
The address in your browser stays `api.shop.localhost`.

The main service is the one under `main:`, or the only route, when the project offers it. An
added service is never offered. So in a project whose app is private and whose only route is
an added page, such as a search console, the app is the one that answers at the project's
name between containers, and `HOMENV_LINK_<PROJECT>_INTERNAL_URL` points at it. In the browser
the project's plain address is still that added page, because it is the only routed service. A project with no `routes` and
no `main` that offers exactly one service answers with that one, as `upload` does at
`http://upload.shop.internal:3000`.

| Rule | |
|---|---|
| Port | The container port from `routes` or `private`, not the localhost port |
| Scheme | Plain HTTP. The call does not go through the proxy and never leaves this machine |
| Environment | Not in the name. The network decides which environment answers: dev meets dev, prod meets prod |
| Short service names | `app`, `api` or `postgres` always mean the project's own service. They never resolve to another project |

`homenv up` prints the names. For `api`, which has no `allow:` list:

```text
api-dev is up (memory limits: 768m of 4.0g).
  app  ->  http://localhost:4000   and   http://api-dev.shop.localhost
Inside the group 'shop', containers of the projects that link to this one reach it at:
  app  ->  http://api.shop.internal:4000
```

For `upload`:

```text
upload-dev is up (memory limits: 512m of 4.0g).
Inside the group 'shop', containers of api reach it at:
  app  ->  http://upload.shop.internal:3000   (private: no address for browsers)
```

### One network for each pair

Each pair of projects with a path gets a Docker network of its own, for each environment.

| | |
|---|---|
| Name | `homenv-group-<group>.<a>.<b>.<env>`, the two project names in alphabetical order. For example `homenv-group-shop.api.upload.dev` |
| Made by | `homenv up` of either project, with Docker's `--internal` option: closed to the outside |
| On it, from the project that is called | The services it offers, under the names above |
| On it, from the project that calls | Its own services, those it builds or offers. They get no name there |
| Never on it | An added service, a third project, a project that did not link or was not let in |
| Two projects that call the same third one | Do not meet. `web` and `billing` can both call `api`, on two networks |
| Start order | Does not matter for the network. Either project's `homenv up` sets up both sides |
| Taken away | Remove the link or the `allow` entry and run `homenv up`. `homenv down` and `homenv destroy` remove the networks of a project that is gone |

The variables are a separate matter: a container reads them when it starts. If the project
that is called was not running, run `homenv up` once more in the one that calls. See
[How they are filled](#how-they-are-filled).

### allow

```yaml
project: upload
group: shop
allow:
  - api
```

| | |
|---|---|
| Form | A list of project names |
| Needs | `group:`. Without it homenv stops with `'allow' in ... needs a 'group'` |
| Without `allow:` | Every project of the same group that links to this one is let in |
| With `allow:` | Only the projects it names, and only when they are in the group and link to this one |
| Decided by | The project that is called. A project cannot let itself in |

### private

```yaml
project: upload
group: shop
private:
  - app:3000
```

| | |
|---|---|
| Form | A list of `service:port`. The port is the one inside the container |
| Needs | `group:`. Without it homenv stops with `'private' in ... needs a 'group'` |
| Not allowed | A service that is also under `routes:`. homenv stops with `'app' is under both 'routes' and 'private'` |
| Address for browsers | None. The service is not in the proxy |
| Address for the projects that are let in | `http://<service>.<project>.<group>.internal:<port>`, and `http://<project>.<group>.internal:<port>` when it is the main one |
| Variables in a project that links to it | `HOMENV_LINK_<PROJECT>_<SERVICE>_INTERNAL_URL`, and `HOMENV_LINK_<PROJECT>_INTERNAL_URL` for the main one. No `..._URL`, because there is no public address |

Private means "no address", not "invisible". The project and service names show in
`homenv up` and in the record file described under [How they are filled](#how-they-are-filled).

### Approval

A group decides who may call this project's services, so it needs your approval, like a
compose setting that reaches outside the project. [`homenv trust`](../commands/trust.md) and
[`homenv validate`](../commands/validate.md) list it in one line. For `upload`:

```text
homenv.yaml joins the group 'shop' as the project 'upload'. Who may call this project's services from their containers: only api. Projects it links to, and calls when they are in that group and let it in: none. Services offered to the group only, with no address for browsers: app:3000
```

For `api`:

```text
homenv.yaml joins the group 'shop' as the project 'api'. Who may call this project's services from their containers: every project of that group that links to it. Projects it links to, and calls when they are in that group and let it in: upload
```

| | |
|---|---|
| Approve | `homenv trust` in the project folder, in your own terminal. It asks for each environment |
| At a terminal without approval | `homenv up` shows the line and asks `Start 'dev' with them?` |
| A script or a coding agent without approval | `homenv up` refuses with `these settings are not approved. A person reads them and approves in their own terminal with:  homenv trust` |
| Asked again | When `group`, `allow` or `private` changes, when `links` changes in a project that has a group, or when another setting in that environment's list changes |
| `links:` in a project without a group | Needs no approval. It passes addresses and opens no path |
| A git worktree | Does not take the approval over from the main checkout. Run `homenv trust` in the worktree folder |
| Each project | Approves for itself. A project that names the group and is not approved does not start |

A coding agent may edit these settings when you ask for it. It then tells you to run
`homenv trust`. It cannot approve for you.

### Limits

| Limit | What it means |
|---|---|
| A git worktree only calls | Its containers join where the project itself is let in. It offers nothing, so the main checkout keeps the names |
| A one-off container is not joined | `homenv run` cannot reach `api.shop.internal`. Use `homenv exec` in a running service |
| Containers are joined at `homenv up` | After `docker compose up` or a recreate by hand, the new containers have no path. Run `homenv up` again, in either project of the pair |
| Same machine only | A group connects projects on this machine |
| Same environment only | `dev` of one project cannot call `prod` of another |
| Docker's address pools | Each pair uses one Docker network. Many pairs can use up Docker's default pools. homenv then warns, and `docker network prune` frees unused networks |

## links

```yaml
project: web
group: shop
links:
  - api
```

| | |
|---|---|
| Form | A list of project names. Each is the `project:` of another homenv project on this machine, not a path |
| Not allowed | The project's own name |
| Gives | Variables with the linked project's addresses, for the same environment |
| Inside a group | Also asks for a network path to each linked project. The path exists when that project is in the same group and lets this one in |
| Where the variables go | Into the containers of the project's own services, like `HOMENV_URL_<SERVICE>`, and into compose files as `${...}`. Added services such as a database do not get them |
| Approval | None without a group. With a group, the links are part of the group's approval line |

### The variables

For a link to `api`, where `api` routes `app:4000` (main) and `admin:4001`, in `dev`:

| Variable | Example | Meaning | Set when |
|---|---|---|---|
| `HOMENV_LINK_API_URL` | `http://api-dev.shop.localhost` | The public address of the linked project's main service. What a browser uses | `api` is running, or was started on this machine before (then with the address of its last start). Never for a private main service |
| `HOMENV_LINK_API_INTERNAL_URL` | `http://api.shop.internal:4000` | The address a container of this project uses | Same group, `api` lets this project in, and `api` is running |
| `HOMENV_LINK_API_APP_URL`, `HOMENV_LINK_API_ADMIN_URL` | `http://admin.api-dev.shop.localhost` | The public address of each routed service of the project's own. An added service (a database console, a search console) is not passed on | The same |
| `HOMENV_LINK_API_APP_INTERNAL_URL`, `HOMENV_LINK_API_ADMIN_INTERNAL_URL` | `http://admin.api.shop.internal:4001` | The container address of each offered service, routed or private | Same group, let in, and `api` is running |
| `HOMENV_GROUP` | `shop` | The project's group | The project is in a group |

For the link from `api` to `upload`, whose only service is private:

| Variable | Value |
|---|---|
| `HOMENV_LINK_UPLOAD_INTERNAL_URL` | `http://upload.shop.internal:3000` |
| `HOMENV_LINK_UPLOAD_APP_INTERNAL_URL` | `http://app.upload.shop.internal:3000` |
| `HOMENV_LINK_UPLOAD_URL`, `HOMENV_LINK_UPLOAD_APP_URL` | Not set. A private service has no public address |

In the names, letters are upper case and a dash becomes an underscore: the project `my-api`
gives `HOMENV_LINK_MY_API_URL`.

Without a group, the public addresses are the linked project's own:
`HOMENV_LINK_API_URL=http://api-dev.localhost`. With HTTPS on they start with `https://`.

### How they are filled

Every `homenv up` leaves a record of the environment in homenv's own settings folder,
`~/.config/homenv/links/<project>-<env>`.

| The record holds | |
|---|---|
| `group` | The project's group |
| `allow` | Who may call it |
| `links` | Whom it calls |
| `own` | The names of its own services |
| `svc` | Each offered service with its container port, its public address (none for a private one) and whether it is the main one |

It holds no secret. `homenv stop`, `homenv down` and `homenv destroy` remove it. A project
reads the records of its links at its own `homenv up`.

| The linked project's environment | What this project gets |
|---|---|
| Running, same group, lets this project in | Every variable in the table above |
| Running, same group, does not let this project in | The public addresses only. `homenv up` prints a warning |
| Running, in another group or in none | The public addresses only. When this project is in a group, `homenv up` prints a warning |
| Not running, started on this machine before | The public addresses it had at its last start (`..._URL`), and no `..._INTERNAL_URL`. `homenv up` prints a warning |
| Not running, never started on this machine | Nothing. homenv does not guess an address: the other project may be in another group, or have no public address at all. `homenv up` prints a warning |

The warnings:

```text
warning: 'api' has no 'dev' environment running on this machine, so its services and ports are not known. Start it ('homenv up dev' in that project), then run 'homenv up dev' here again. Until then this project gets the public addresses 'api' had at its last start, and no address for calls between containers.
```

```text
warning: 'api' is not in the group 'shop', so this project gets only the public addresses of its routed services, if it has any (no address for calls between containers).
```

```text
warning: 'upload' does not let this project call it ('allow:' in its homenv.yaml does not name 'web'), so this project gets only the public addresses of its routed services, if it has any. A private service has none.
```

Three things follow:

- **Start order.** The network does not depend on it. The variables do: when the linked
  project was not running, start it, then run `homenv up` once more in the project that calls.
- **Values are read at `homenv up`.** When the other project's port or services change, run
  `homenv up` here again.
- **A git worktree leaves no record.** Links always point at the main checkout of the linked
  project.

### Seeing them

```bash
homenv env dev
```

In `api`:

```text
Group: shop  (address api-dev.shop.localhost)
  May call this project from their containers: every project of the group that links to it
Links (addresses of other projects, passed in like the variables above):
  HOMENV_LINK_UPLOAD_APP_INTERNAL_URL = http://app.upload.shop.internal:3000
  HOMENV_LINK_UPLOAD_INTERNAL_URL = http://upload.shop.internal:3000
```

In `upload`:

```text
Group: shop
  May call this project from their containers: only api
  Private services (no address for browsers): app:3000
```

A project with routes also shows its address in the `Group:` line.

## Calls between projects, in short

| Caller | Target | Address |
|---|---|---|
| Your browser, or a tool on your machine | A routed service of any project | Its public address: `HOMENV_LINK_<PROJECT>_URL`, or [`homenv url`](../commands/url.md) in that project |
| Your browser | A private service | No address |
| A container | A service of its own project | The service name: `http://api:4000` |
| A container | An offered service of a project it links to, in the same group, that lets it in | `HOMENV_LINK_<PROJECT>_INTERNAL_URL`, for example `http://api.shop.internal:4000` |
| A container | A project of the same group it does not link to, or that does not let it in | No path |
| A container | A project outside its group | No path. The proxy answers `403 Forbidden` to a container |
| A container | Another project's database, or another added service without a page | No path, in a group or not |
| A container | A routed service of any project that publishes localhost ports (routing `ports` or `both`), added pages included | Its port can be opened at the container's address. Not a group path, and `routing: domains` closes it. See [Limits](security-model.md#limits) |

## Security

### What a group opens and what it does not

| Point | What is true |
|---|---|
| A group alone | Opens nothing. It only shapes the addresses |
| A link is a network path, not a login | Any process in the calling project's own containers can open any port the offered container listens on, not only the listed port. A service should still check who calls, for example with a shared token that both projects read from `.env.local` |
| A Docker network has no direction | The offered containers of the project that is called can also open connections to the containers of the project that calls |
| A private service that links onward | A private service that itself links to another project shares a network with that project's offered containers, so those can reach it |
| Added services | Never join. A project's database, cache or queue is reachable only through its own app. A database browser or mail catcher is not offered either |
| Who decides | `allow:` is read from the approved settings of the project that is called. A project cannot let itself in |
| What this separates | Projects from each other's mistakes, and from a coding agent working inside one project's containers. Everything runs as one user on one machine: it does not protect against a person or process with that user's rights |
| The traffic | Plain HTTP inside Docker on this machine. It never leaves the machine |
| The pair networks | Closed (`--internal`): no route to the internet or to your machine. A project with `egress: none` stays closed |
| Docker Desktop and `host.docker.internal` | A container can reach the local proxy through `host.docker.internal`, and so any public address of any project. A private service has no public address, so that way does not reach it. `egress: none` closes it for the caller |
| Private is "no address", not "invisible" | The project and service names appear in the output of `homenv up` and in the record file `~/.config/homenv/links/<project>-<env>`, with the group, `allow`, `links`, the service names, ports and addresses. No secret is in it |
| Many pairs | Each pair uses one Docker network. Many pairs can exhaust Docker's default address pools. homenv then warns, and `docker network prune` frees unused ones |

### Advice

- **Use `allow:` on anything that is not for the whole group.** Without it, any project of
  the group that you approved and that links to this one is let in.
- **Read the group line before you approve a project you did not write.** It says who may call
  it, whom it calls and what it offers privately.
- **Keep a check in the service.** A path is not a login. Use a token for calls that matter.
- **Do not build other paths.** `extra_hosts`, an external network, `host.docker.internal` or
  `docker network connect` by hand are not ways to connect projects. See [Security](security-model.md).

## Troubleshooting

| Symptom | Cause | What to do |
|---|---|---|
| `http://api.shop.internal:4000` does not resolve in a container | This project does not name the other under `links:`, the other does not let it in, the other is not up in this environment, or the two name different groups | Check `links:` here and `allow:` there. Run `homenv up ENV` in both projects. Read `homenv env ENV` |
| The name resolves, the connection is refused | Wrong port, or the process listens on `127.0.0.1` | Use the container port from `routes` or `private`. Listen on `0.0.0.0` |
| `'upload' does not let this project call it` | The other project's `allow:` list does not name this one | Add this project under `allow:` in the other one, approve there with `homenv trust`, and run `homenv up` in both |
| A `HOMENV_LINK_*` variable is empty or missing | The linked project was not running at this project's last `homenv up`, or the name under `links:` is not that project's `project:` | Start the other project, run `homenv up` here again, and read `homenv env ENV` |
| `HOMENV_LINK_<PROJECT>_INTERNAL_URL` is missing, the public one is set | The two projects are not in the same group, the other one does not let this one in, or it was not running | Name the same `group:` in both, check `allow:`, approve, and run `homenv up` in both |
| `HOMENV_LINK_<PROJECT>_URL` is missing, the internal one is set | The service is private. It has no public address | Nothing. Use the internal address from a container |
| `these settings are not approved` | The group line has not been approved for this environment, or `group`, `allow`, `links` or `private` changed | Run `homenv trust` in your own terminal |
| `'private' in ... needs a 'group'`, `'allow' in ... needs a 'group'` | The setting only has a meaning inside a group | Add `group:` |
| `'app' is under both 'routes' and 'private'` | A routed service has an address for browsers. A private one has none | Keep the service in one list |
| `the address ... overlaps ...` | A project on the machine has the group's name, so its prod address contains the group's addresses | Rename the group or the project |
| `'group' in ... cannot be 'homenv'` | The name is homenv's own | Pick another name |
| `'group' in ... cannot be 'docker'` | Names under `docker.internal`, such as `host.docker.internal`, are Docker's own | Pick another name |
| Code calls `http://api.shop:4000` and gets no answer, or an answer from the internet | Up to 0.9.0-beta.2 the names had no `.internal` ending | Read the address from `HOMENV_LINK_*_INTERNAL_URL`, or add `.internal` to the name. Then run `homenv up` in both projects |
| `'links' in ... names this project itself` | A project cannot link to itself | Remove the entry. Use `HOMENV_URL_<SERVICE>` for the project's own addresses |
| Calls stopped after `docker compose up` or a recreate by hand | Containers are joined at `homenv up` | Run `homenv up` again |
| `homenv run` cannot reach the group | One-off containers are not joined | Use `homenv exec` in a running service |
| A worktree's service is not reachable as `api.shop.internal` | A worktree only calls | Call the main checkout's environment, or test through the worktree's public address from your machine |
| `could not create the network between this project and 'api'` from `homenv up` | Docker is out of network addresses, or refused for another reason | Run `docker network prune` to free unused networks, then `homenv up` again |

---

[← Several repositories in detail](polyrepo.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Branches and environments in detail →](branching.md)
