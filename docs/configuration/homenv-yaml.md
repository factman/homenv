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
| `routes` | list | none | Services reachable from your machine, as `service:port`. The port is what the process listens on inside its container. A third part asks for a specific localhost port: `web:3000:8000` |
| `main` | text | the only route | The routed service that also answers on the bare name `myapp-dev.localhost` |
| `routing` | `ports`, `domains`, `both` | machine setting | How routed services are reached. See [Routing](../guides/routing.md) |
| `domain` | text | machine setting | Domain suffix for hostnames |
| `memory` | size | machine setting | Memory budget: the `mem_limit`s of one environment's services must add up to no more than this. `0` for none. `BUDGET_MEMORY` in an environment's `config:` section overrides it for that environment |
| `cpus` | number | none | CPU budget: the `cpus` of one environment's services must add up to no more than this. `0` or absent for none. `BUDGET_CPUS` in an environment's `config:` section overrides it for that environment |
| `default_memory` | size | machine setting | Limit for a service with no `mem_limit` |
| `named_volumes` | true/false | `false` | Allow Docker named volumes. See [Data and volumes](../guides/data-and-volumes.md) |
| `config` | sections | none | Settings for the environments (memory, CPUs, commands), in a `default` section and one per environment. Compose files use them as `${NAME}`; they are not passed into containers. See [Settings and variables](environment-variables.md) |
| `inject_env` | true/false | `true` | Pass the variables from the `.env` files into the containers of your services. A service labelled `homenv.inject_env: "false"` in a compose file is always left out; every service from `homenv add` carries that label |
| `env_files` | true/false | `true` | Read the project's `.env` files |
| `branches` | map | `prod: main` | Which git branch each environment is built from, as `environment: branch`. An environment not listed runs the working tree. See [Branches and environments](../guides/branching.md) |
| `registry` | text | none | Where [`homenv package --push`](../commands/package.md) sends images, such as `docker.io/yourname` |
| `publish_via` | `cloudflare`, `ngrok` | `cloudflare` | The tunnel [`homenv publish`](../commands/publish.md) uses |
| `check` | list | none | Commands for [`homenv check`](../commands/check.md), run in order |
| `seed` | list | none | Commands that fill a new environment with starting data. Run in order, once per environment, after its first successful `homenv up`; [`homenv seed`](../commands/seed.md) runs them again. No secrets in them |

Sizes are written like `512m` or `2g`.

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
