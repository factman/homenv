---
title: homenv.yaml
parent: Configuration
nav_order: 1
---

# homenv.yaml

The project's settings file. It sits at the project root and is tracked in git, so **it holds
no secrets** and no variables for your app: those go in `.env` files. [`homenv validate`](../commands/validate.md)
refuses keys and values that look like secrets. That check is a heuristic, not a scanner.

## Example

```yaml
# yaml-language-server: $schema=.homenv/homenv.schema.json
version: 1
project: myapp

routes:
  - web:3000
  - api:4000:4100
main: web

routing: both
domain: localhost
group: shop
links:
  - upload
allow:
  - web
private:
  - worker:9000
memory: 4g
cpus: 4
default_memory: 1g
named_volumes: false
config:
  default:
    APP_CPUS: 1
  dev:
    APP_MEM: 768m
    APP_CPUS: 2
  prod:
    APP_MEM: 256m
    BUDGET_MEMORY: 2g
    BUDGET_CPUS: 2

branches:
  prod: main
  staging: staging

registry: docker.io/yourname

check:
  - homenv run api npm test
  - homenv build prod --working-tree

seed:
  - homenv exec api npm run db:migrate
  - homenv exec api npm run db:seed
```

Only `project` is required.

## Keys

| Key | Type | Default | Meaning |
|---|---|---|---|
| `version` | number | `1` | Format version of the file |
| `project` | text | required | Project name: lowercase letters, digits, dashes. Part of container names, hostnames and paths. The name `homenv` is reserved. Prod answers at this name alone (`myapp.localhost`); every other environment adds its name (`myapp-dev.localhost`). See [How addresses are named](../reference/address-names.md) |
| `routes` | list | none | Services reachable from your machine, as `service:port`. The port is what the process listens on inside its container. A third part asks for a specific localhost port: `web:3000:8000`. Ports are digits only; anything else is refused |
| `main` | text | the only route | The routed service that also answers on the bare name: `myapp.localhost` for prod, `myapp-dev.localhost` for dev. Must be a service name. It may also name a service under [`private:`](#private): that service then answers at the project's name between containers (`myapp.shop.internal`), and in the browser the only route, if there is just one, takes the bare name |
| `routing` | `ports`, `domains`, `both` | machine setting | How routed services are reached. See [Routing](../guides/routing.md) |
| `domain` | text | machine setting | Domain suffix for hostnames. A plain domain name: lowercase letters, digits, dots and dashes, such as `localhost` or `test`. Anything else is refused |
| `group` | text | none | The group this project belongs to: lowercase letters, digits, dashes, and not `homenv` or `docker`. Projects in separate folders that name the same group share a base name (`web.shop.localhost`, `web-dev.shop.localhost`). It opens no network path by itself. Needs your approval. See [`group`](#group) below |
| `links` | list | none | Names of other homenv projects on this machine. This project gets their addresses as `HOMENV_LINK_<PROJECT>_URL` variables. Inside a group, its containers can also call each linked project that lets it in. See [`links`](#links) below |
| `allow` | list | every project of the group that links to this one | Names of the projects of the group that may call this project's services from their containers. Needs `group`. See [`allow`](#allow) below |
| `private` | list | none | Services offered to the projects that are let in, as `service:port` (the port inside the container), with no address for browsers. Needs `group`. A service cannot be under both `routes` and `private`. See [`private`](#private) below |
| `memory` | size | machine setting | Memory budget: the `mem_limit`s of one environment's services must add up to no more than this. `0` for none. `BUDGET_MEMORY` in an environment's `config:` section overrides it for that environment |
| `cpus` | number | none | CPU budget: the `cpus` of one environment's services must add up to no more than this. `0` or absent for none. `BUDGET_CPUS` in an environment's `config:` section overrides it for that environment |
| `default_memory` | size | machine setting | Limit for a service with no `mem_limit` |
| `named_volumes` | true/false | `false` | Allow Docker named volumes. `true` needs your approval ([`homenv trust`](../commands/trust.md)). See [Data and volumes](../guides/data-and-volumes.md) |
| `no_new_privileges` | true/false | `true` | Start every service with Docker's `no-new-privileges` option, so a process in a container cannot gain more rights than it started with. Set `false` only for an image that needs setuid programs such as `sudo`. `false` needs your approval |
| `protect_repo` | true/false | `true` | Inside containers, make the files that run or steer tools on your machine read-only: `.git`, `.claude`, `.homenv`, `AGENTS.md`, `CLAUDE.md`, `.mcp.json`, editor and hook settings, `homenv.yaml` and the compose files. `false` needs your approval. See the [`protect_repo`](#protect_repo) section below |
| `pass_env` | list | none | Names of variables from your shell that compose files may read. Each name needs your approval. See [`pass_env`](#pass_env) below |
| `egress` | `open`, `none` | `open` | `none` closes the project's network: its containers cannot reach the internet or your machine. See [`egress`](#egress) below |
| `config` | sections | none | Settings for the environments (memory, CPUs, commands), in a `default` section and one per environment. Compose files use them as `${NAME}`; they are not passed into containers. See [Settings and variables](environment-variables.md) |
| `inject_env` | true/false | `true` | Pass the variables from the `.env` files into the containers of your services. A service labelled `homenv.inject_env: "false"` in a compose file is always left out; every service from `homenv add` carries that label |
| `env_files` | true/false | `true` | Read the project's `.env` files |
| `branches` | map | none | Which git branch each environment is built from, as `environment: branch`. New projects are created with `prod: main`. A plain branch name: letters, digits, dots, dashes, underscores and slashes, and it cannot start with `-`. An environment not listed runs the working tree. See [Branches and environments](../guides/branching.md) |
| `registry` | text | none | Where [`homenv package --push`](../commands/package.md) sends images, such as `docker.io/yourname` |
| `publish_via` | `cloudflare`, `ngrok` | `cloudflare` | The tunnel [`homenv publish`](../commands/publish.md) uses |
| `check` | list | none | Commands for [`homenv check`](../commands/check.md), run in order. They run on your machine, after you approved them with [`homenv trust`](../commands/trust.md) |
| `seed` | list | none | Commands that fill a new environment with starting data. Run in order, once per environment, after its first successful `homenv up`, in every environment, `prod` included: a script that adds demo data tests `HOMENV_ENV` and skips `prod`. An environment that first started before the list existed is not seeded by itself. [`homenv seed`](../commands/seed.md) runs them on demand. No secrets in them. They run on your machine, after you approved them with [`homenv trust`](../commands/trust.md) |

Sizes are written like `512m` or `2g`. homenv checks `project`, `routes`, `branches`, `domain`,
`main`, `group`, `links`, `memory` and `default_memory` before it uses them, and stops with an error on a value of
the wrong form. A value that holds a line break never passes.

```text
error: a route in /path/to/myapp/homenv.yaml must look like service:port or service:port:host-port (got 'web:30a0')
```

```text
error: a branch name in 'branches' of /path/to/myapp/homenv.yaml is not usable (got '--upload-pack=x')
```

Two checks concern the folder, not the file. The project folder's path may not contain a quote,
a backtick, a dollar sign, a backslash or a colon. And homenv's own settings folder may not be
inside the project. See [Project layout](project-layout.md).

## Budgets per environment

`memory` and `cpus` apply to every environment. Two reserved names inside `config:` set a budget
for one environment, and win over the project-wide keys:

| Name in `config:` | Overrides | Example |
|---|---|---|
| `BUDGET_MEMORY` | `memory` | `BUDGET_MEMORY: 2g` |
| `BUDGET_CPUS` | `cpus` | `BUDGET_CPUS: 2` |

Under `config: default:` they apply to every environment that does not set its own.
`homenv validate` and `homenv up` fail when the services' limits add up to more than the budget.
A service without `mem_limit` counts as `default_memory`. See [Memory](../guides/memory.md).

## Seed commands

`seed` has the same form as `check`: a list of shell commands, each run from the project root.
Inside them, `homenv exec` and `homenv run` address the environment being seeded, and
`HOMENV_ENV` holds its name. Use them for schema migrations, demo users, sample content, a
search index or a storage bucket. See [`homenv seed`](../commands/seed.md).

They run in every environment, `prod` included. Guard demo data yourself:

```bash
[ "$HOMENV_ENV" = "prod" ] || homenv exec api npm run db:demo-data
```

## Commands that need approval

`seed` and `check` are the two keys whose values run as shell commands on your machine, as you.
homenv runs them only after you approved them, and asks again whenever those lines change.
Each list is approved on its own: a changed `seed` line does not cancel the approval of `check`,
and the other way round.

| | |
|---|---|
| Approve | [`homenv trust`](../commands/trust.md) shows the lines and asks, in your own terminal |
| Stored | Outside the project, in `~/.config/homenv/trust/`, as one hash of the exact lines for each list. A project cannot approve itself |
| Covers | The lines, and the project files they name, as they are now. Not what those start further down |
| New project | One made with `homenv new` from one of homenv's own templates starts approved. One made from your own templates folder does not |
| Not approved | `homenv up` starts the environment and skips seeding with a warning. `homenv seed` and `homenv check` refuse |
| Refused | A line that holds control characters or Unicode text-direction marks |

The approval of a line includes each project file the line names, such as `./scripts/seed.sh`:
when that file changes, homenv asks again. It does not include what runs further down, such as
a package script or a Makefile target.

Compose settings that reach outside the project need the same kind of approval, per
environment. So do these settings of this file:

| Setting | Listed by `homenv trust` as |
|---|---|
| `protect_repo: false` | `homenv.yaml sets protect_repo: false, so containers can write to .git, .claude and the other files that run or steer tools on this machine` |
| `no_new_privileges: false` | `homenv.yaml sets no_new_privileges: false, so a process in a container can gain more rights than it started with` |
| `named_volumes: true` | `homenv.yaml sets named_volumes: true, so data can live outside the project folder` |
| Each name under `pass_env:` | `homenv.yaml passes your shell's variable NAME into this project (pass_env)` |
| `group:`, with `allow:`, `links:` and `private:` | One line: `homenv.yaml joins the group 'shop' as the project 'upload'. Who may call this project's services from their containers: only api. Projects it links to, and calls when they are in that group and let it in: none. Services offered to the group only, with no address for browsers: app:3000` |

A change to `group`, `allow` or `private`, or to `links` in a project that has a group, changes
that line and needs a new `homenv trust` for each environment. `links:` in a project without a
group needs no approval. See [Rules](rules.md).

## no_new_privileges

By default homenv adds this to every service of every environment:

```yaml
security_opt:
  - no-new-privileges:true
```

A process in the container then cannot gain more rights than it started with: setuid programs
such as `sudo` and `su` stop working. Most images never need them. For one that does:

```yaml
no_new_privileges: false
```

The key applies to the whole project. It does not change who the container runs as. A
container still runs as the user its image names, which is often root, and its filesystem is
writable. Running as another user is the Dockerfile's job (`USER`). Setting the key to `false`
needs your approval with [`homenv trust`](../commands/trust.md), like a risky compose setting. The bundle from
[`homenv package`](../commands/package.md) sets the option on every service whatever this key
says.

## protect_repo

A container that has the project mounted can write to it. Some files in a project are run by
tools on your machine, or steer them. By default homenv mounts those read-only inside every
container:

| Read-only in a container | Why |
|---|---|
| `.git` | Git runs hook files from it on your machine, and its config can name programs |
| `.claude`, `AGENTS.md`, `CLAUDE.md`, `CLAUDE.local.md`, `.mcp.json`, `.cursor` | They hold the permissions and instructions of coding agents, and the programs an agent may start |
| `.vscode`, `.idea`, `.devcontainer` | Editors run tasks and extensions from them |
| `.husky`, `.pre-commit-config.yaml`, `lefthook.yml`, `.envrc`, `.github` | Hooks, shell setup and workflows that run later, on your machine or elsewhere |
| `.homenv`, `homenv.yaml`, `compose.yaml`, every `compose.<env>.yaml`, `compose.d`, `.dockerignore` | They decide what homenv starts and builds next |

| Detail | |
|---|---|
| Where it applies | Under any mount that contains one of these, and for a direct mount of one of them. `./.git:/g` is read-only too |
| What stays writable | `.homenv/data` and `.homenv/build`: an environment's own data and source copy |
| Files that do not exist yet | A missing `.claude`, `.mcp.json`, `CLAUDE.md`, `CLAUDE.local.md` or `AGENTS.md` is masked, so a container cannot create it |
| The empty files this leaves | When a service mounts the whole project folder, Docker leaves an empty `.mcp.json`, `CLAUDE.md`, `CLAUDE.local.md` or `AGENTS.md` in the project folder for each one that was missing, while the environment runs. homenv removes them once nothing of the project runs |
| Git | While those empty files exist, homenv lists them in `.git/info/exclude`, between `# homenv: begin` and `# homenv: end`. That file is never committed. So `git status` stays clean and `git add -A` does not pick them up. The block goes with the files |
| Adding a real one | Leave the empty file alone while the environment runs. Create the real file while the environment is stopped, or create it and run `homenv up` again |

Reading still works, so tools that only look at the repository are not affected. A write fails
with `Read-only file system`.

The consequence: a tool inside a container cannot write those files. A formatter that rewrites
`.github/` or `.vscode/`, a generator that updates `compose.yaml`, or a git command does not
work there. Run those on your machine.

To turn the protection off for the whole project:

```yaml
protect_repo: false
```

That needs your approval with [`homenv trust`](../commands/trust.md): `homenv validate` prints
`needs approval: homenv.yaml sets protect_repo: false`, and `homenv up` stops until you
approved. An environment built from a branch mounts an exported copy of the committed files,
not your repository, so there is nothing of yours to protect in it.

## pass_env

homenv runs Docker Compose with a small, known set of variables: `PATH`, `HOME`, a few terminal
and locale variables (`TERM`, `LANG`, `LC_ALL`, `USER`, `LOGNAME`, `TMPDIR`), Docker's own
(`DOCKER_HOST`, `DOCKER_CONTEXT`, `DOCKER_CONFIG` and the like) and homenv's `HOMENV_*`. The
other variables of your shell, such as `GITHUB_TOKEN` or `AWS_SECRET_ACCESS_KEY`, are not
visible to compose files. So a compose file cannot copy one into a container with
`environment: [GITHUB_TOKEN]`.

To let a variable through, name it:

```yaml
pass_env:
  - NPM_TOKEN
```

| | |
|---|---|
| Form | A list of variable names: letters, digits and underscores |
| Not allowed | `PATH`, `HOME` and any `HOMENV_*` name |
| Approval | Each name is listed by [`homenv trust`](../commands/trust.md) as `homenv.yaml passes your shell's variable NPM_TOKEN into this project (pass_env)`. `homenv up` stops until you approved |
| Without it | `${NPM_TOKEN}` in a compose file is empty, unless a `.env` file or the `config:` section sets it |

Variables for your app belong in `.env` files. See
[Settings and variables](environment-variables.md).

## group

```yaml
project: api
group: shop
```

A group is for projects in separate folders what a monorepo is for one: several projects that
form one system.

| | |
|---|---|
| Form | One name: lowercase letters, digits and dashes, starting with a letter. Not `homenv` and not `docker` |
| Members | Every project on this machine that names the same group |
| Addresses | The group's name sits between the project and the domain: `api.shop.localhost` for prod, `api-dev.shop.localhost` for dev, `admin.api-dev.shop.localhost` for another routed service |
| Network | None from `group:` alone. A network exists between two projects of the group when one names the other under [`links:`](#links) and the other lets it in ([`allow:`](#allow)). Each such pair has its own network per environment, `homenv-group-<group>.<a>.<b>.<env>`, closed to the outside |
| On that network | The services the called project offers (its own routed services and those under [`private:`](#private)), and the caller's own services. Never a service added with `homenv add`, such as a database, a cache, a queue, a mail catcher or a database browser |
| Names on that network | An offered service answers as `<service>.<project>.<group>.internal`, the main service also as `<project>.<group>.internal`, on its container port over plain HTTP: `http://api.shop.internal:4000` |
| Approval | Listed by [`homenv trust`](../commands/trust.md) as `homenv.yaml joins the group 'shop' as the project 'upload'. Who may call this project's services from their containers: ...`. `homenv up` stops until you approved, for each environment |
| A git worktree | Only calls: it joins where the project itself is let in, and offers nothing. It needs its own approval |
| Overlap | A group cannot have the name of a project on the machine: `shop.localhost` and `web.shop.localhost` overlap, and the second to start is refused |

See [Groups and links](../guides/groups-and-links.md) and
[Several repositories, one system](../reference/polyrepo.md).

## allow

```yaml
project: upload
group: shop
allow:
  - api
```

| | |
|---|---|
| Form | A list of project names |
| Needs | `group`. Without it homenv stops with `'allow' in ... needs a 'group'` |
| Without it | Every project of the same group that names this one under `links:` may call it |
| With it | Only the projects it names, when they are in the group and link to this one |
| Approval | Part of the group line. A change needs a new `homenv trust` |

## private

```yaml
project: upload
group: shop
private:
  - app:3000
```

| | |
|---|---|
| Form | A list of `service:port`. The port is the one the process listens on inside its container |
| Needs | `group`. Without it homenv stops with `'private' in ... needs a 'group'` |
| Not allowed | A service that is also under `routes`: `'app' is under both 'routes' and 'private'` |
| Address for browsers | None. The service is not in the proxy |
| Address for projects that link to this one and are let in | `http://<service>.<project>.<group>.internal:<port>`, for example `http://app.upload.shop.internal:3000` |
| The project's own name | A project with no `routes` and no `main` that offers exactly one service also answers as `<project>.<group>.internal`: `http://upload.shop.internal:3000` |
| Variables in the linking project | `HOMENV_LINK_<PROJECT>_<SERVICE>_INTERNAL_URL`, and `HOMENV_LINK_<PROJECT>_INTERNAL_URL` for the main one. No `..._URL` |
| Approval | Part of the group line. A change needs a new `homenv trust` |

Inside one project no setting is needed: a service that is not under `routes` has no address
and is reached by its service name. See
[A service with no address](../reference/monorepo.md#a-service-with-no-address).

## links

```yaml
links:
  - api
  - upload
```

| | |
|---|---|
| Form | A list of project names: the `project:` of other homenv projects on this machine. Not paths, and not this project's own name |
| Gives | For the same environment: `HOMENV_LINK_<PROJECT>_URL`, the public address of that project's main service. Inside one group, when the linked project lets this one in, also `HOMENV_LINK_<PROJECT>_INTERNAL_URL`, the address a container uses. And both for each offered service, as `HOMENV_LINK_<PROJECT>_<SERVICE>_URL` and `..._INTERNAL_URL`. A private service has no `..._URL` |
| Network path | Inside a group, a link also asks for a path to the linked project. It exists when that project is in the same group and lets this one in. Either project's `homenv up` sets it up |
| Names | Upper case, with a dash turned into an underscore: `my-api` gives `HOMENV_LINK_MY_API_URL` |
| Filled | At `homenv up`, from a record the other project's `homenv up` left. If the other project is not running in that environment, the public addresses it had at its last start are set, and no `..._INTERNAL_URL`. If it was never started on this machine, no variable is set. `homenv up` then tells you to start it and run `homenv up` here again |
| Approval | None without a group: a link then passes addresses and opens no network path. In a project with a group, the links are part of the group line |
| See them | [`homenv env`](../commands/env.md) |

See [Settings and variables](environment-variables.md#addresses-of-other-projects) and
[Groups and links](../guides/groups-and-links.md).

## egress

```yaml
egress: none
```

| Value | Meaning |
|---|---|
| `open` (default) | Containers can reach the internet |
| `none` | The project's network is internal. Containers cannot reach the internet or your machine, so a command run in them cannot send anything out |

With `egress: none`:

| | |
|---|---|
| How you reach the apps | By domain name through the proxy only. `routing` must be `domains` or `both`; with `ports` homenv stops with `'egress: none' needs 'routing: domains' or 'both'` |
| Localhost ports | Not published. Docker cannot publish ports on a closed network |
| Images | Still pulled and built as usual. Pulls and builds do not run on the project's network |
| Inside containers | Services reach each other by service name as before. An install that downloads at run time, such as `homenv run app npm install`, fails |
| Dependencies | Install them when the image is built, not when the container starts. See below |
| In a group | Calls to and from linked projects still work. The networks between projects are closed too |

Use it for a project whose code you do not fully trust, or when a coding agent runs commands in
containers that hold secrets. See [Security](../guides/security.md).

### Dependencies on a closed network

The Node templates install packages when the dev container starts, and only when they are
missing. So a project whose packages are in place starts on a closed network as it is: start
it once with `egress: open`, then set `egress: none`. A start with the packages missing waits
for the internet and never ends, and the app does not answer. `homenv validate` warns then:

```text
  warning: 'egress: none', and the packages of Dockerfile are not installed yet. Its start command installs them when they are missing, and that needs the internet. Start once with 'egress: open', or install them in the image (a RUN line in the Dockerfile)
```

A start command that installs at every start, such as `npm ci && npm run dev`, cannot work on
a closed network at all, and `npm ci` empties `node_modules` first. `homenv validate` warns
about that too:

```text
  warning: 'egress: none', and Dockerfile (line 6) installs packages when the container starts. That container has no internet, so the install hangs and the app never answers. Install them in the image instead (a RUN line in the Dockerfile: builds keep the network) and mount only your source folders
```

To add or update a package on a closed project, set `egress: open`, run
`homenv run app npm install`, and close it again. Or move the install into the image, where
the network is always open, and mount only the source:

```dockerfile
FROM base AS dev
COPY package*.json ./
RUN npm ci
CMD ["npm", "run", "dev"]
```

```yaml
# compose.dev.yaml
services:
  app:
    build:
      target: dev
    volumes:
      - ./src:/app/src
```

After a change to `package.json`, run `homenv up dev` again: it rebuilds the image. The
`check:` line of the templates installs only when the packages are missing or older than
`package.json`. A `check:` or `seed:` command of your own that always installs cannot work on
a closed network.

## Format

The file is a small subset of YAML: top-level `key: value` pairs, simple lists (`routes`,
`check`, `seed`, `pass_env`, `links`, `allow`, `private`), the `branches:`
map (one level) and the `config:` section (two levels). Nothing else is nested. Quote a list item that contains a colon followed by a space.

## Editor help

The first line points at a schema, so editors complete the keys, show this documentation on
hover and flag mistakes. In VS Code, install the Red Hat YAML extension. homenv keeps the schema
at `.homenv/homenv.schema.json` and refreshes it on every command, so it works offline and
always matches the installed version.

## Where defaults come from

A key left out of `homenv.yaml` takes the machine-wide value from
[`homenv setup`](../commands/setup.md), and failing that the built-in default.

---

[← Configuration](index.md) &nbsp;·&nbsp; [Home](../index.md) &nbsp;·&nbsp; [Settings and variables →](environment-variables.md)
