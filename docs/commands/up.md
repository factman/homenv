---
title: homenv up
parent: Commands
nav_order: 12
---

# homenv up

Build and start an environment, and wait until the app answers.

## Synopsis

```text
homenv up [ENV] [--open] [--no-wait | --timeout SECONDS] [--attach] [--all]
          [--working-tree | --from REF]
```

## Description

Checks the project against the [rules](../configuration/rules.md), stops if the compose files
hold settings that need your approval and do not have it, assigns localhost ports, creates the HTTPS certificate if needed, starts the proxy if domain names are in use, then
builds and starts every service. It prints the addresses, then waits until every routed service
answers. A service under `private:` has no address on your machine, so `up` asks it from a
small container on the project's own network and prints `app is answering (private, port 3000)`.
It prints one line for each as it does:

```text
  web is answering
  api is answering
Ready.
```

The addresses it prints follow one rule: `prod` answers at the project's plain name, and every
other environment carries its name.

```text
myapp-dev is up (memory limits: 768m of 4.0g).
  app  ->  http://localhost:3000   and   http://myapp-dev.localhost
```

```text
myapp-prod is up (memory limits: 128m of 4.0g).
  app  ->  http://localhost:3001   and   http://myapp.localhost
```

See [How addresses are named](../reference/address-names.md).

With routing `both`, a service must answer on its localhost port and through the proxy at its
name. So a request to the name right after `Ready.` reaches the app, not a `Bad Gateway` page
from a proxy that has not loaded the route yet.

Once they answer, it looks at **every** service, routed or not. A service that exited with an
error, or that Docker reports as `unhealthy`, is named:

```text
warning: these services are not running properly: worker(stopped,exit-1) db(unhealthy). See why with: homenv logs dev SERVICE
```

In that case `up` does not say `Ready.` and counts the start as not ready: it does not seed and
does not open the browser. The environment is left running, and `up` exits with code 1, as
it does when the wait runs out, so a script or an agent does not carry on as if it worked. See
what is wrong with [`homenv status --json`](status.md) and [`homenv logs`](logs.md). A project without
routes gets the same check. A service that exited with code 0, such as a one-off migration job,
is fine.

If a routed service stops while starting, `up` fails and tells you which logs to read. If the
wait runs out, it warns and leaves the environment running: a first start can take minutes while
dependencies install.

On an environment's **first** successful start, `up` then runs the `seed` commands from
`homenv.yaml`, which fill it with starting data. Later starts skip them. This holds for every
environment, `prod` included. See [`homenv seed`](seed.md).

An environment that first started when the project had no `seed` list is not seeded by a list
added later. `up` says so once:

```text
'dev' first started before this project had a seed list, so it was not seeded. To seed it now, run: homenv seed dev
```

Seed commands run on your machine, so they run only when you have approved them. If they are
not approved, the environment still starts and seeding is skipped:

```text
warning: 'dev' was not seeded. Approve the commands, then run: homenv seed dev
```

`up` still exits with success in that case. On a terminal it shows the commands and asks
instead. A project made with `homenv new` from one of homenv's own templates starts approved.
See [`homenv trust`](trust.md).

Compose settings that reach outside the project need approval too: `privileged`, the host
network, `cap_add`, a mounted Docker socket, a mount outside the project folder and the others
listed under [`homenv validate`](validate.md). A few `homenv.yaml` settings count as well, such
as `group:` with its `allow:`, `links:` and `private:` lists. `up` starts nothing until you have approved the
exact list for this environment:

```text
The compose files of 'dev' ask for more than a normal container gets:
    service "web" mounts /srv/shared at /shared, which is outside the project folder
A container with these settings can read or change things outside /home/you/myapp.
error: these settings are not approved. A person reads them and approves in their own terminal with:  homenv trust
```

On a terminal it asks `Start 'dev' with them?` instead, and a yes is remembered until the list
changes. A few settings are never started, approved or not: a mount of your home folder or of
a folder that holds keys, a service with `provider:`, and an external network named `homenv-*`.
`up` then prints `These compose settings are never started by homenv:` and stops.

Every service is started with Docker's `no-new-privileges` option, so a process in a container
cannot gain more rights than it started with. `no_new_privileges: false` in
[`homenv.yaml`](../configuration/homenv-yaml.md) turns that off.

Inside a container, the files that run or steer tools on your machine are read-only: `.git`,
`.claude`, `.homenv`, `AGENTS.md`, `CLAUDE.md`, `.mcp.json`, editor and hook settings,
`homenv.yaml` and the compose files. Code in a container cannot plant a git hook, change agent
permissions or change what homenv starts. `protect_repo: false` in `homenv.yaml` turns that
off, after your approval. See [`protect_repo`](../configuration/homenv-yaml.md#protect_repo).

Compose runs without your shell's variables, except those the project names under
[`pass_env`](../configuration/homenv-yaml.md#pass_env). With
[`egress: none`](../configuration/homenv-yaml.md#egress) the environment's network is closed
and its apps answer by domain name only.

`up` refuses an environment whose address equals, contains or lies inside the address of
another environment, running or stopped. For a stopped one, remove it with `homenv down` in its
project. A project named like a group is one such case:

```text
error: the address shop.localhost overlaps web.shop.localhost, which belongs to the running environment 'web-prod'. Change 'project:' or 'domain:' in /home/you/code/shop/homenv.yaml.
```

### Groups and links

A `group:` in `homenv.yaml` gives the project's addresses a shared base name. It opens no
network path by itself. A path exists between two projects of a group when one names the other
under `links:` and the other lets it in: it has no `allow:` list, or the list names the caller.

For each such pair, `up` sets up one network for this environment,
`homenv-group-<group>.<a>.<b>.<env>`, closed to the outside. It puts both sides on it, whichever
of the two projects it runs in, so the start order does not matter for the network:

| Side | What joins | Name on the network |
|---|---|---|
| The project that is called | The services it offers: its own routed services, and those under `private:` | `<service>.<project>.<group>.internal`, and `<project>.<group>.internal` for the main one |
| The project that calls | Its own services, those it builds or offers | None |
| Either | A service added with `homenv add` | Never joins |

When a link or an `allow` entry was removed, `up` takes the network away. It then prints the
addresses that the containers of the calling projects use:

```text
api-dev is up (memory limits: 768m of 4.0g).
  app  ->  http://localhost:4000   and   http://api-dev.shop.localhost
Inside the group 'shop', containers of the projects that link to this one reach it at:
  app  ->  http://api.shop.internal:4000
```

With an `allow:` list the line names the projects, and a service under `private:` is marked:

```text
upload-dev is up (memory limits: 512m of 4.0g).
Inside the group 'shop', containers of api reach it at:
  app  ->  http://upload.shop.internal:3000   (private: no address for browsers)
```

The group line is one of the settings that need your approval. It covers `group`, `allow`,
`links` and `private`. Until you approved it, `up` asks at a terminal and refuses elsewhere, as
for the compose settings above.

For each project under `links:`, `up` passes that project's addresses in as
`HOMENV_LINK_<PROJECT>_URL` and, inside one group when that project lets this one in,
`HOMENV_LINK_<PROJECT>_INTERNAL_URL`. A private service has the internal address only. It reads
them from a record that the other project's `up` left. Containers read variables when they
start, so run `up` here once more after the other project started. When the other project is not running in
this environment, `up` warns:

```text
warning: 'api' has no 'dev' environment running on this machine, so its services and ports are not known. Start it ('homenv up dev' in that project), then run 'homenv up dev' here again. Until then this project gets the public addresses 'api' had at its last start, and no address for calls between containers.
```

When the other project was never started on this machine, the warning ends with
`Until then no HOMENV_LINK_API_* variable is set: 'api' was never started on this machine, or was destroyed, so its addresses are not known.`

So for two projects that link to each other, start both, then run `up` once more in the first.
The values are read at `up`: when the other project's port changes, run `up` here again. See
[Groups and links](../guides/groups-and-links.md).

`dev` runs the files in your working tree. An environment listed under `branches` in
`homenv.yaml` (for example `prod: main`) is built from that committed branch, exported to
`.homenv/build/`, so you never have to switch branches.

In a project that has not been used on this machine before, such as a fresh clone, `homenv up`
asks once whether you want to work with it here. Without a terminal it refuses with
`nobody has approved this project on this machine yet`. The same happens when the project's
agent files (`.claude/settings.json`, `.mcp.json`, hooks, commands, agents, skills) changed
since you approved them. See [`homenv trust`](trust.md).

## Arguments and options

| Name | Meaning |
|---|---|
| `ENV` | Environment name. Defaults to `dev` |
| `--open`, `-o` | Open the app in the browser once it answers. Same as running [`homenv open`](open.md) afterwards |
| `--timeout SECONDS` | How long to wait for the app to answer. Defaults to 120 |
| `--no-wait` | Return as soon as the containers are started. No readiness or service check is made |
| `--attach` | Stay attached and stream the logs; Ctrl-C stops the environment |
| `--all` | Run in every homenv project at or below the current folder (useful in monorepos) |
| `--working-tree` | Build a snapshot environment from the current files instead of the committed branch |
| `--from REF` | Build a snapshot environment from another branch, tag or commit |

## Examples

Start dev:

```bash
homenv up
```

Start dev and open it in the browser:

```bash
homenv up --open
```

Start prod from the main branch:

```bash
homenv up prod
```

Try prod with uncommitted changes:

```bash
homenv up prod --working-tree
```

Run prod from a release tag:

```bash
homenv up prod --from v1.2.0
```

Start every project in a monorepo:

```bash
homenv up dev --all
```

## How it works

1. It reads `homenv.yaml` and the machine-wide settings, and works out the Compose project name:
   `<project>-<env>`, plus a suffix in a linked git worktree. The address is the project's plain
   name for `prod` and that same `<project>-<env>` for every other environment and for a
   worktree, then the group's name when `group:` is set, then the domain. It checks the settings it is about
   to use: `domain` must be a plain domain name, `main` a service name, and `memory` and
   `default_memory` sizes, each route `service:port` or `service:port:hostport` in digits, and
   each `branches` value a plain branch name. It stops if the project folder's path holds a
   quote, a backtick, a dollar sign, a backslash or a colon, if `.homenv`, one of its folders
   or one of the files homenv reads or writes is a symbolic link (see
   [Project layout](../configuration/project-layout.md)), or if containers named
   `<project>-<env>` were started from another folder.
2. For an environment that has a branch under `branches`, it empties
   `.homenv/build/<env>/src` and exports the branch into it with `git archive`. That folder is
   the source. Otherwise the source is the project folder. Every git command homenv runs has
   hooks, the file system monitor, pagers and signing switched off, so a hook file in the
   repository does not run. The export is refused when the repository's own settings, or a
   file they include, name a program (a filter, a merge or diff driver, an ssh command, a
   credential helper and the like; git-lfs is allowed), because that program would run on
   your machine. It is also refused in a folder that has no `.git` of its own.
3. It gives each routed service a localhost port and saves the result in
   `.homenv/run/<name>.ports`. A service keeps its saved port when that is still free; otherwise
   it gets the port from the route or the next free one. Ports held by other homenv
   environments are skipped, even while those are stopped.
4. It writes the `config:` settings for this environment to `.homenv/run/<name>.config` and
   collects the `.env` files. Then it runs `docker compose config` on `compose.yaml`,
   `compose.<env>.yaml` and any `compose.d/*.yaml` to get the resolved services.
5. It writes `.homenv/run/<name>.yaml`, a generated override that is passed to Compose last. It
   gives every service a default `mem_limit` where none is set, the `.env` files as `env_file`
   (unless `inject_env: false`, and never for a service labelled `homenv.inject_env: "false"`,
   which every added service is), `HOMENV_ENV`, `HOMENV_PROJECT`, `HOMENV_URL_<SERVICE>`, and
   `HOMENV_GROUP` and the `HOMENV_LINK_*` addresses when the project has a group or links, under
   `environment:` for the same services, a `homenv.project` label on every image it builds, and
   the labels `homenv.project`, `homenv.env` and
   `homenv.root`, and `security_opt: no-new-privileges:true` (unless `no_new_privileges: false`).
   For each mount that contains one of the protected files of the project (`.git`, `.claude`,
   `.homenv`, `AGENTS.md`, `homenv.yaml`, the compose files and the others listed under
   [`protect_repo`](../configuration/homenv-yaml.md#protect_repo)), it adds a read-only mount
   on top (unless `protect_repo: false`). With `egress: none` it marks the network internal.
   Then it renders everything into one resolved config in `~/.config/homenv/run/`. The checks
   read that file and the containers start from it, so a compose file edited in between
   changes nothing.
   A routed service also gets its `127.0.0.1:<port>` mapping. It gets no proxy labels. It stays
   on the environment's own network, `<name>_default`; no network is shared between projects.
6. It runs the rule checks on the resolved services and stops on an error. Then it lists the
   compose settings that reach outside the project. It stops if one of them is never allowed,
   or if the list is not the one you approved for this environment.
7. When domain names are in use, it creates the certificate with mkcert in
   `~/.config/homenv/certs` (HTTPS only) and runs `docker compose up -d` on the proxy.
8. It runs `docker compose -p <name> up -d --build --remove-orphans`. When domain names are in
   use, it then connects the proxy container to the environment's network with
   `docker network connect <name>_default homenv-proxy-traefik-1`, and writes
   `~/.config/homenv/dynamic/routes-<name>.yaml`. That file holds the environment's host names
   and the IP address of each routed container on that network, and it is the only thing the
   proxy routes from. It writes the record of this environment to
   `~/.config/homenv/links/<project>-<env>`: its group, `allow`, `links`, the names of its own
   services, and each service it offers with its port and address. Other projects' `links:`
   read it. It also saves the public addresses to `~/.config/homenv/known/<project>/<env>`.
   That file stays when the project stops, so a project that links to this one still gets
   real addresses. With `group:` set, it then goes through the records of the other projects of the
   group. For each one that it calls or that calls it, with the called side letting the caller
   in, it creates the network `homenv-group-<group>.<a>.<b>.<env>` when it is missing
   (`docker network create --internal`). It connects the offered containers of the called
   project under the names `<service>.<project>.<group>.internal` and, for the main service,
   `<project>.<group>.internal`, and the own containers of the calling project with no name. It
   disconnects any other container from that network, and removes the network of a pair that
   has no link any more. Then it asks each routed
   service for a page with `curl` once a second: on its localhost port when ports are in use,
   and through the proxy at its name when names are in use. With both, both must answer. On
   the port any HTTP answer counts, even an error page from the app. Through the proxy, `502`,
   `503` and `504` do not count, and `404` counts only when the app gives `404` on its port
   too, because the proxy answers `404` for a name it has no route for yet.
9. It runs `docker inspect` on every container of the environment. A container that exited with
   a non-zero code, or whose health check reports `unhealthy`, makes the start count as not
   ready. With no routes, this check runs two seconds after the start.
10. If the start counts as ready and `.homenv/data/<env>/.seeded` does not exist, it checks
    that the `seed` commands are approved (see [`homenv trust`](trust.md)). If they are, it runs
    them and writes that marker file. If they are not, it warns and writes no marker. A failing
    seed command stops `up` with an error; the next `up` tries again. With no `seed` list, it
    writes the marker with the word `none`, so a list added later does not seed this
    environment by itself.

With `--attach`, step 8 creates the containers first, connects the proxy, and then runs
`docker compose up` without `-d`. The route file is written in the background once the
containers have their addresses. There is no wait, no service check and no seeding.

## Notes

Running `up` again is safe: it applies whatever changed.

## See also

- [Routing](../guides/routing.md)
- [How addresses are named](../reference/address-names.md)
- [Groups and links](../guides/groups-and-links.md)
- [homenv seed](seed.md)
- [homenv trust](trust.md)
- [homenv promote](promote.md)
- [Branches and environments](../guides/branching.md)

---

[← homenv audit](audit.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [homenv stop →](stop.md)
