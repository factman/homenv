---
title: homenv.yaml
parent: Configuration
nav_order: 1
---

# homenv.yaml

The project's settings file. It sits at the project root and is tracked in git, so **it holds
no secrets** and no variables for your app: those go in `.env` files. [`homenv validate`](../commands/validate.md)
refuses keys that look like secrets.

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

branches:
  prod: main
  staging: staging

registry: docker.io/yourname

check:
  - homenv run api npm test
  - homenv build prod --working-tree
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
| `memory` | size | machine setting | Budget for the sum of one environment's service limits. `0` for none |
| `default_memory` | size | machine setting | Limit for a service with no `mem_limit` |
| `named_volumes` | true/false | `false` | Allow Docker named volumes. See [Data and volumes](../guides/data-and-volumes.md) |
| `config` | sections | none | Settings for the environments (memory, CPUs, commands), in a `default` section and one per environment. Compose files use them as `${NAME}`; they are not passed into containers. See [Settings and variables](environment-variables.md) |
| `inject_env` | true/false | `true` | Pass the variables from the `.env` files into every container |
| `env_files` | true/false | `true` | Read the project's `.env` files |
| `branches` | map | `prod: main` | Which git branch each environment is built from, as `environment: branch`. An environment not listed runs the working tree. See [Branches and environments](../guides/branching.md) |
| `registry` | text | none | Where [`homenv deploy --push`](../commands/deploy.md) sends images, such as `docker.io/yourname` |
| `publish_via` | `cloudflare`, `ngrok` | `cloudflare` | The tunnel [`homenv publish`](../commands/publish.md) uses |
| `check` | list | none | Commands for [`homenv check`](../commands/check.md), run in order |

Sizes are written like `512m` or `2g`. Files written before 0.6 may use `prod_branch` and
`snapshot_envs` instead of `branches`; they still work.

## Format

The file is a small subset of YAML: top-level `key: value` pairs, simple lists, the `branches:`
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
