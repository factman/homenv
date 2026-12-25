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
| `project` | text | required | Project name: lowercase letters, digits, dashes. Part of container names, hostnames and paths |
| `routes` | list | none | Services reachable from your machine, as `service:port`. The port is what the process listens on inside its container. A third part asks for a specific localhost port: `web:3000:8000`. Ports are digits only; anything else is refused |
| `main` | text | the only route | The routed service that also answers on the bare name `myapp-dev.localhost`. Must be a service name |
| `routing` | `ports`, `domains`, `both` | machine setting | How routed services are reached. See [Routing](../guides/routing.md) |
| `domain` | text | machine setting | Domain suffix for hostnames. A plain domain name: lowercase letters, digits, dots and dashes, such as `localhost` or `test`. Anything else is refused |
| `memory` | size | machine setting | Memory budget: the `mem_limit`s of one environment's services must add up to no more than this. `0` for none. `BUDGET_MEMORY` in an environment's `config:` section overrides it for that environment |
| `cpus` | number | none | CPU budget: the `cpus` of one environment's services must add up to no more than this. `0` or absent for none. `BUDGET_CPUS` in an environment's `config:` section overrides it for that environment |
| `default_memory` | size | machine setting | Limit for a service with no `mem_limit` |
| `named_volumes` | true/false | `false` | Allow Docker named volumes. See [Data and volumes](../guides/data-and-volumes.md) |
| `no_new_privileges` | true/false | `true` | Start every service with Docker's `no-new-privileges` option, so a process in a container cannot gain more rights than it started with. Set `false` only for an image that needs setuid programs such as `sudo` |
| `protect_repo` | true/false | `true` | When a service mounts the project folder, mount `.git`, `.claude` and `.homenv` read-only inside it, so code in a container cannot plant git hooks, change agent permissions or alter homenv's files. Set `false` only if a tool in the container must write to `.git`. See the `protect_repo` section below |
| `config` | sections | none | Settings for the environments (memory, CPUs, commands), in a `default` section and one per environment. Compose files use them as `${NAME}`; they are not passed into containers. See [Settings and variables](environment-variables.md) |
| `inject_env` | true/false | `true` | Pass the variables from the `.env` files into the containers of your services. A service labelled `homenv.inject_env: "false"` in a compose file is always left out; every service from `homenv add` carries that label |
| `env_files` | true/false | `true` | Read the project's `.env` files |
| `branches` | map | `prod: main` | Which git branch each environment is built from, as `environment: branch`. A plain branch name: letters, digits, dots, dashes, underscores and slashes, and it cannot start with `-`. An environment not listed runs the working tree. See [Branches and environments](../guides/branching.md) |
| `registry` | text | none | Where [`homenv package --push`](../commands/package.md) sends images, such as `docker.io/yourname` |
| `publish_via` | `cloudflare`, `ngrok` | `cloudflare` | The tunnel [`homenv publish`](../commands/publish.md) uses |
| `check` | list | none | Commands for [`homenv check`](../commands/check.md), run in order. They run on your machine, after you approved them with [`homenv trust`](../commands/trust.md) |
| `seed` | list | none | Commands that fill a new environment with starting data. Run in order, once per environment, after its first successful `homenv up`; [`homenv seed`](../commands/seed.md) runs them again. No secrets in them. They run on your machine, after you approved them with [`homenv trust`](../commands/trust.md) |

Sizes are written like `512m` or `2g`. homenv checks `project`, `routes`, `branches`, `domain`,
`main`, `memory` and `default_memory` before it uses them, and stops with an error on a value of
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

## Commands that need approval

`seed` and `check` are the two keys whose values run as shell commands on your machine, as you.
homenv runs them only after you approved them, and asks again whenever those lines change:

| | |
|---|---|
| Approve | [`homenv trust`](../commands/trust.md) shows the lines and asks, in your own terminal |
| Stored | Outside the project, in `~/.config/homenv/trust/`, as a hash of the exact lines. A project cannot approve itself |
| Covers | The lines as written, not the scripts they call |
| New project | One made with `homenv new` from one of homenv's own templates starts approved. One made from your own templates folder does not |
| Not approved | `homenv up` starts the environment and skips seeding with a warning. `homenv seed` and `homenv check` refuse |
| Refused | A line that holds control characters |

Compose settings that reach outside the project need the same kind of approval, per
environment. See [Rules](rules.md).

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
writable. Running as another user is the Dockerfile's job (`USER`). The bundle from
[`homenv package`](../commands/package.md) sets the option on every service whatever this key
says.

## protect_repo

By default, when a service mounts the project folder, homenv mounts three of its folders
read-only on top:

| Folder | Why it is read-only in the container |
|---|---|
| `.git` | Git runs hook files from it on your machine. Code in a container could plant one |
| `.claude` | It holds the permissions of a coding agent |
| `.homenv` | It holds homenv's own files |

Reading still works, so tools that only look at the repository are not affected. A write fails
with `Read-only file system`. Run git on your machine, not in the container. For a tool in the
container that must write to `.git`:

```yaml
protect_repo: false
```

The key applies to the whole project. It only has an effect when the environment runs the
working tree, as `dev` does. An environment built from a branch mounts an exported copy of the
committed files, not your repository.

## Format

The file is a small subset of YAML: top-level `key: value` pairs, simple lists (`routes`,
`check`, `seed`), the `branches:`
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
