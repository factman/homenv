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

Each repo is its own project. Projects are isolated from each other unless they are connected
on purpose with two settings in `homenv.yaml`. The address names used here follow the rule in
`routing.md` ("Address names").

| Setting | Gives | Approval |
|---|---|---|
| `group: shop` | One base name for the projects' addresses. By itself no network path | The user's, with `homenv trust` |
| `links:` (a list of project names) | The linked projects' addresses as `HOMENV_LINK_*` variables. Inside one group, when the linked project lets this one in, also a network path between the two | None without a group. In a group, part of the group's approval |
| `allow:` (a list of project names; needs `group`) | Who may call this project. Without it: every project of the group that links to it | Part of the group's approval |
| `private:` (a list of `service:port`; needs `group`) | Services offered to the projects let in, with no address for browsers | Part of the group's approval |

Which form to set up:

| The system is | Set up |
|---|---|
| One repo, one product, several apps | One project, each app a service. They call each other by service name (`http://api:4000`). No group, no links |
| Several repos (or product folders) whose containers call each other, or that need one base name for cookies or OAuth | `group:` in each project, and `links:` in each project to the ones it calls |
| A service that only one other project may call, and no browser | Its own project with `private:` and `allow:` |
| Independent projects where only the browser calls the other one | `links:` alone |

Services that must call each other from inside containers belong in one project or in one
group. A shared database means one project: a database never crosses a project boundary.

### A group

The worked example: three repos `web`, `api` and `upload` in the group `shop`.

```yaml
# upload/homenv.yaml
project: upload
group: shop
private:
  - app:3000
allow:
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
# web/homenv.yaml
project: web
group: shop
routes:
  - app:3000
links:
  - api
```

| Who | Reaches |
|---|---|
| The browser | `web` and `api` at their public addresses. Not `upload`: it has none |
| Containers of `api` | `http://upload.shop.internal:3000` |
| Containers of `web` | `http://api.shop.internal:4000`. Not `upload`: no public address, no shared network |

If `web` adds `links: - upload`, `homenv up` tells it:
`'upload' does not let this project call it ('allow:' in its homenv.yaml does not name 'web'), so this project gets only the public addresses of its routed services, if it has any. A private service has none.`

- `group` is one name (lowercase letters, digits, dashes; not `homenv`, not `docker`), the same in every
  member. The folders can be anywhere on the machine. Alone it gives the address base only.
- Public addresses: `web.shop.localhost`, `api.shop.localhost` (prod);
  `web-dev.shop.localhost`, `api-dev.shop.localhost` (dev); another routed service of `api` is
  `admin.api.shop.localhost` / `admin.api-dev.shop.localhost`.
- A network path exists between two projects only when one names the other under `links:` and
  the other lets it in. Each such pair has its own network per environment, closed to the
  outside: `homenv-group-<group>.<a>.<b>.<env>`, the two project names in alphabetical order.
  Two projects that both call a third do not meet each other.
- What a project offers: its routed services that are not added services, and its `private:`
  services. On the pair's network an offered service answers as `<service>.<project>.<group>.internal`,
  and the main one also as `<project>.<group>.internal`, on its container port over plain HTTP:
  `http://api.shop.internal:4000`, `http://admin.api.shop.internal:4001`. A project with no `routes` or `main`
  and exactly one offered service answers as `<project>.<group>.internal` with that one. No environment
  in the name: dev only meets dev, prod only meets prod.
- The names end in `.internal`, which never exists on the internet, so a name with no network
  path fails to resolve instead of going out. Never write `http://api.shop:4000` (no ending):
  `shop` is a real internet ending. Read the address from `HOMENV_LINK_<PROJECT>_INTERNAL_URL`.
  The group cannot be named `homenv` or `docker`.
- The calling project's own services (built or offered) are on that network with no name.
- A service added with `homenv add` (a database, a cache, a queue, a mail catcher, a database
  browser) is never offered and never on such a network, routed or not.
- `homenv up` prints the offered addresses under
  `Inside the group 'shop', containers of api reach it at:` (with `allow:`), or
  `... containers of the projects that link to this one reach it at:` (without). A private one
  is marked `(private: no address for browsers)`.
- Either project's `homenv up` sets up both sides of the pair, so the start order does not
  matter for the network. Removing a link or an `allow` entry and running `homenv up` takes
  the path away. `homenv down` and `homenv destroy` remove the networks of a project that is
  gone.
- Short service names (`app`, `api`, `postgres`) always mean the project's own services.
- A project named like the group cannot run next to it (`shop.localhost` overlaps
  `web.shop.localhost`): `homenv up` stops with the `overlaps` error. Choose another group name.
- Limits: a git worktree only calls. It joins where its project is let in and offers nothing.
  A `homenv run` container is not on a pair's network. Containers are joined at `homenv up`:
  after a recreate with plain `docker compose`, run `homenv up` again. `egress: none` still
  works.
- The same inside one project (a monorepo): a service that is not under `routes:` has no
  address, and the other services reach it by its compose name (`http://upload:3000`). To also
  keep `web` from reaching it, put them on separate compose networks, or split into projects.

**Approval.** Adding or changing `group:`, `allow:`, `private:` or, in a group, `links:` is
allowed when the user asked for it. `homenv trust` shows one line:

```text
homenv.yaml joins the group 'shop' as the project 'upload'. Who may call this project's services from their containers: only api. Services offered to the group only, with no address for browsers: app:3000
```

Any change to it needs the user's `homenv trust` in that project, per environment, and in a
git worktree again. Until then `homenv up` refuses with
`these settings are not approved. A person reads them and approves in their own terminal with:  homenv trust`.
Tell the user to run `homenv trust`, and stop there. Never connect projects another way: no
`extra_hosts`, no external network, no `network_mode: host`, no `host.docker.internal`, no
`docker network connect` by hand.

**What a group opens and what it does not.** Say these to the user when they ask how safe it is.

| Fact | Meaning |
|---|---|
| A link is a network path, not a login | Any process in the caller's own containers can open any port the offered container listens on, not only the listed one. Services should still check who calls, for example with a shared token in `.env.local` |
| A Docker network has no direction | The called project's offered containers can also open connections to the caller's containers. So a private service that itself links to another project is reachable from that project's offered containers |
| Added services never join | A project's database is reachable only through its own app |
| `allow:` is read from the called project's approved settings | A project cannot let itself in. But everything runs as one user on one machine: this separates projects from each other's mistakes and from an agent inside one project's containers, not from a person or process with the machine user's rights |
| Plain HTTP | Group traffic stays inside Docker on this machine |
| Localhost ports | With `routing: both` (default) or `ports`, a routed service's port can be opened from any other project's container at the container's address, with no link and no group. Databases, private services and unrouted services have no port and stay closed. `routing: domains` in `homenv.yaml` publishes no port; `egress: none` stops a project calling out this way. Never rely on this path: use `links:` |
| Docker Desktop | A container can reach the proxy through `host.docker.internal`, and so any public address of any project. A private service has no public address, so that path does not reach it. `egress: none` closes it for the caller |
| Private is "no address", not "invisible" | The project and service names appear in `homenv up` output and in the record `~/.config/homenv/links/<project>-<env>` (group, allow, links, own services, offered services with port and address; no secret) |
| One Docker network per pair | Many pairs can use up Docker's default address pools. homenv then warns `could not create the network between this project and 'X' ...`, and `docker network prune` frees unused ones |

### Links

For each project under `links:`, for the same environment, the project's own services (and
its compose files, as `${...}`) get:

| Variable | Value |
|---|---|
| `HOMENV_LINK_<PROJECT>_URL` | The public address of the linked project's main service: what a browser uses. `https://api-dev.shop.localhost`. Not set when the main service is private |
| `HOMENV_LINK_<PROJECT>_INTERNAL_URL` | The address a container uses. Only when both projects are in the same group and the linked one lets this one in. `http://api.shop.internal:4000` |
| `HOMENV_LINK_<PROJECT>_<SERVICE>_URL` | The public address of each routed service of the linked project. None for a private service, and none for an added service (Adminer, Meilisearch and the like) |
| `HOMENV_LINK_<PROJECT>_<SERVICE>_INTERNAL_URL` | The container address of each offered service, private ones included. Same condition as above |
| `HOMENV_GROUP` | The project's own group, when it has one |

Names are upper case with dashes as underscores: `my-api` gives `HOMENV_LINK_MY_API_URL`.

- Without a group a link opens no network path and needs no approval.
- The values come from a record that every `homenv up` leaves in homenv's settings folder, and
  that `stop`, `down` and `destroy` remove. They are read at `homenv up`. `stop` and `down`
  also remove the environment's networks with other projects of the group; `homenv up` makes
  them again.
- When the linked project is not running in that environment, the public addresses it had at
  its last start are set (`..._URL`) and no `..._INTERNAL_URL`. When it was never started on
  this machine, no `HOMENV_LINK_<PROJECT>_*` variable is set: homenv never guesses an address.
  `homenv up` warns:
  `'api' has no 'dev' environment running on this machine, so its services and ports are not known. ...`.
  Code must handle a missing link variable. Start the other project, then run `homenv up` here
  again.
- The main offered service, the one that answers as `<project>.<group>.internal` and fills
  `HOMENV_LINK_<PROJECT>_INTERNAL_URL`, is the `main:` service when the project offers it, else
  the only offered service. An added service is never offered. So a project whose app is
  `private:` and whose only route is an added page (a search console, a queue console) still
  answers with its app at the project's name. The per-service variable
  `HOMENV_LINK_<PROJECT>_<SERVICE>_INTERNAL_URL` always exists for an offered service.
- The network does not depend on the start order, the variables do: containers read them at
  start. So start each project once, then run `homenv up ENV` again in the ones that printed
  the warning. Run it again too when the other project's port changes.
- A linked project in another group, in none, or that does not let this one in, gives its
  public address only, with a note.
- `homenv env ENV` prints the group, who may call the project, its private services and the
  link variables with their values.

### A browser front end in one project that calls an API in another

1. Each project names the other under `links:`.
2. The browser calls the API project's public address, `HOMENV_LINK_<API PROJECT>_URL`
   (`https://api-dev.shop.localhost`). Never a service name or an internal address: those
   resolve only inside containers.
3. The API must allow the front end's origin (CORS): `HOMENV_LINK_<WEB PROJECT>_URL`. That is the
   domain name, so the page must be opened by its name, not by its localhost port.
4. The front end reads the API address when its container starts. A static production build
   cannot read a variable at run time, so serve a small run-time config, for example a
   `/config.js` written from the variable when the container starts. Do not bake the address
   into the image.
5. One set of addresses per environment: dev talks to dev, prod to prod. Never write the
   addresses by hand in a `.env` file: the link variables change with the environment.
6. Server code that calls the other project from inside a container uses
   `HOMENV_LINK_<PROJECT>_INTERNAL_URL`, which needs a group, a link, and the other project
   letting this one in.

### Without a group

No network is shared, and the shared proxy answers only the machine's own `127.0.0.1` port. A
request from a container that reaches the proxy directly over a project network gets
`403 Forbidden`; a request for a name the proxy does not serve gets `404`. On Docker Desktop a
container can still reach ports the machine publishes through `host.docker.internal`, the
proxy's port included. That is a side effect of Docker Desktop, not a feature to build on, and
`egress: none` closes it for a project. If the user needs calls between containers of two
projects, propose a group with a link.

Databases are never offered to another project, so one project cannot read another's
database.
